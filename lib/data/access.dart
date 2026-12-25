import 'dart:async';
import 'dart:io' show Platform;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../core/errors.dart';
import '../core/logging.dart';
import '../core/role.dart';
import 'access_models.dart';
import 'online_auth.dart';
import 'store.dart';

export 'access_models.dart';

/// Phones, online accounts, and the first-owner claim. Every rule here is
/// also enforced by `firestore.rules`; this class only decides what to ask.
class AccessService {
  AccessService(this._app, this._auth, this._store);

  final FirebaseApp _app;
  final FirebaseAuth _auth;
  final Store _store;
  final _log = log('access');

  DocumentReference<Json> _device(String uid) => _store.doc(Col.devices, uid);

  User? get user => _auth.currentUser;

  Stream<Access> watch() => _switchMap(_auth.userChanges(), (User? u) {
        if (u == null) return Stream.value(const SignedOut());
        if (u.isAnonymous) return _watchDevice(u.uid);
        return _watchOnline(u);
      });

  // Metadata changes too, so the moment the request reaches the server is an
  // event of its own (see [PendingApproval.delivered]).
  Stream<Access> _watchDevice(String uid) =>
      _device(uid).snapshots(includeMetadataChanges: true).map((device) {
        if (!device.exists) return const NotJoined();
        final d = Device.fromJson(Store.withId(device));
        return switch (d.status) {
          'approved' => ApprovedDevice(d),
          'removed' => Removed(d),
          _ => PendingApproval(d, delivered: !device.metadata.hasPendingWrites),
        };
      });

  Stream<Access> _watchOnline(User u) {
    var asked = false;
    return _store
        .doc(Col.onlineUsers, u.uid)
        .snapshots(includeMetadataChanges: true)
        .map((s) {
      // Signed in but never asked (the screen that should have sent the
      // request was replaced first, or it failed): file it here, or the admin
      // has nothing to approve. Only once the server says the row is missing.
      if (!s.exists && !s.metadata.isFromCache && !asked) {
        asked = true;
        unawaited(requestOnlineAccess(u).then((_) {},
            onError: (Object e, StackTrace st) {
          asked = false;
          _log.warning('join request failed', e, st);
        }));
      }
      final account = s.exists ? OnlineAccount.fromJson(Store.withId(s)) : null;
      final email = account != null && account.email.isNotEmpty
          ? account.email
          : userEmailLabel(u);
      return account != null && account.isActive
          ? OnlineAccess(account)
          : OnlineRefused(email,
              pending: account == null || account.status == 'pending',
              delivered: s.exists && !s.metadata.hasPendingWrites);
    });
  }

  // ---- this phone ------------------------------------------------------

  /// Gets this phone a Firebase identity. Needs the network once; Firebase
  /// keeps the identity across restarts and offline.
  Future<void> ensureIdentity() async {
    if (_auth.currentUser != null) return;
    try {
      await _auth.signInAnonymously();
    } on FirebaseAuthException catch (e) {
      _log.warning('anonymous sign-in failed', e);
      // Only a network failure is "connect and retry"; a refusal (e.g. the
      // Anonymous provider switched off) must not be reported as offline.
      if (e.code == 'network-request-failed') {
        throw const ValidationException(ErrorCode.needsInternet);
      }
      rethrow;
    }
  }

  /// Asks the admin to approve this phone. [onRejected] hears of a refusal
  /// that arrives after this returns (the request was queued); Firestore then
  /// takes the request back off this phone by itself.
  Future<void> requestApproval(String name,
      {void Function(Object error)? onRejected}) async {
    await ensureIdentity();
    final b = _store.batch()
      ..set(_device(_auth.currentUser!.uid), {
        'name': name.trim(),
        'status': 'pending',
        'role': Role.scanner.wire,
        'platform': Platform.operatingSystem,
        'requestedAt': DateTime.now().toUtc().toIso8601String(),
      });
    await _store.commit(b, 'devices.request', onRejected: onRejected);
  }

  /// Forget this phone's identity and begin again from the setup screen.
  Future<void> startOver() => _auth.signOut();

  // ---- devices (admin) -----------------------------------------------------

  Stream<List<Device>> devices() =>
      _store.col(Col.devices).snapshots().map((s) => [
            for (final d in s.docs) Device.fromJson(Store.withId(d)),
          ]..sort((a, b) => a.name.compareTo(b.name)));

  Future<void> approve(String uid, Role role, {required String by}) =>
      _store.commit(
          _store.batch()
            ..update(_device(uid), {
              'status': 'approved',
              'role': role.wire,
              'approvedAt': DateTime.now().toUtc().toIso8601String(),
              'approvedBy': by,
            }),
          'devices.approve');

  Future<void> setRole(String uid, Role role) => _store.commit(
      _store.batch()..update(_device(uid), {'role': role.wire}),
      'devices.role');

  Future<void> remove(String uid) => _store.commit(
      _store.batch()..update(_device(uid), {'status': 'removed'}),
      'devices.remove');

  // ---- online accounts --------------------------------------------------------

  /// Signs in (or creates a new account if needed), and — for someone this
  /// canteen has not seen — asks to join as a pending scanner. An inactive or
  /// pending account stays signed in so the waiting screen can say so.
  Future<OnlineAccount> signInOnline(String email, String password) async {
    final user = await signInOrCreateWithEmail(_auth, email, password);
    return requestOnlineAccess(user);
  }

  /// The signed-in person's account in this canteen, creating the pending
  /// join request if there is none yet.
  Future<OnlineAccount> requestOnlineAccess(User user) =>
      // One write per person at a time: a second `set` of the same row is an
      // update, which the rules refuse to anyone but an admin.
      _requests[user.uid] ??= _fileRequest(user).whenComplete(() {
        _requests.remove(user.uid);
      });

  final _requests = <String, Future<OnlineAccount>>{};

  Future<OnlineAccount> _fileRequest(User user) async {
    final ref = _store.doc(Col.onlineUsers, user.uid);
    final row = await _store.freshDoc(ref);
    final owner = await _isOwner(user);
    if (row != null && !(owner && row['status'] != 'active')) {
      return OnlineAccount.fromJson(row);
    }
    final email = userEmailLabel(user);
    if (owner) {
      // The creator must never be locked out of their own canteen, whatever
      // happened to their row.
      await _store.commit(
          _store.batch()
            ..set(ref, {
              'email': email,
              'role': Role.admin.wire,
              'status': 'active',
              'createdAt': DateTime.now().toUtc().toIso8601String(),
            }),
          'onlineUsers.reclaim');
      return OnlineAccount(
          uid: user.uid, email: email, role: Role.admin, status: 'active');
    }
    await _store.commit(
        _store.batch()
          ..set(ref, {
            'email': email,
            'role': Role.scanner.wire,
            'status': 'pending',
            'requestedAt': DateTime.now().toUtc().toIso8601String(),
          }),
        'onlineUsers.request');
    return OnlineAccount(
        uid: user.uid, email: email, role: Role.scanner, status: 'pending');
  }

  Future<bool> _isOwner(User user) async {
    final root = await _store.canteenDoc.get();
    return root.data()?['ownerUid'] == user.uid;
  }

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  Stream<List<OnlineAccount>> onlineAccounts() =>
      _store.col(Col.onlineUsers).snapshots().map((s) => [
            for (final d in s.docs) OnlineAccount.fromJson(Store.withId(d)),
          ]..sort((a, b) => a.email.compareTo(b.email)));

  /// Creates the Firebase Auth user through a second app instance: on the
  /// default instance, creating a user signs the admin in as that user.
  Future<OnlineAccount> createOnlineAccount(
      String email, String password, Role role) async {
    final secondary = await Firebase.initializeApp(
        name: 'account-maker-${DateTime.now().microsecondsSinceEpoch}',
        options: _app.options);
    try {
      final cred = await FirebaseAuth.instanceFor(app: secondary)
          .createUserWithEmailAndPassword(
              email: email.trim(), password: password);
      final account = OnlineAccount(
        uid: cred.user!.uid,
        email: email.trim(),
        role: role,
        status: 'active',
      );
      await _store.commit(
          _store.batch()
            ..set(_store.doc(Col.onlineUsers, account.uid), {
              'email': account.email,
              'role': role.wire,
              'status': 'active',
              'createdAt': DateTime.now().toUtc().toIso8601String(),
            }),
          'onlineUsers.create');
      return account;
    } finally {
      await secondary.delete();
    }
  }

  Future<void> setOnlineAccount(String uid, {Role? role, String? status}) =>
      _store.commit(
          _store.batch()
            ..update(_store.doc(Col.onlineUsers, uid), {
              if (role != null) 'role': role.wire,
              if (status != null) 'status': status,
            }),
          'onlineUsers.update');
}

/// Like `asyncExpand`, but drops the previous inner stream when a new outer
/// event arrives — `asyncExpand` would wait forever on a live listener.
Stream<R> _switchMap<T, R>(Stream<T> source, Stream<R> Function(T) inner) {
  late final StreamController<R> out;
  StreamSubscription<T>? outerSub;
  StreamSubscription<R>? innerSub;
  out = StreamController<R>(
    onListen: () {
      outerSub = source.listen((value) async {
        await innerSub?.cancel();
        innerSub = inner(value).listen(out.add, onError: out.addError);
      }, onError: out.addError);
    },
    onCancel: () async {
      await innerSub?.cancel();
      await outerSub?.cancel();
    },
  );
  return out.stream;
}
