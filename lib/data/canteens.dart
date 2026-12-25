import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/errors.dart';
import '../core/logging.dart';
import 'online_auth.dart';
import 'store.dart';

export 'online_auth.dart';

/// Creating and finding canteens — the operations that happen before a phone
/// has an active canteen, so they cannot go through [Store] (ADR 0006).
class CanteenService {
  CanteenService(this._db, this._auth, {Random? random})
      : _random = random ?? Random.secure();

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;
  final Random _random;
  final _log = log('canteens');

  /// No 0/O/1/I: the code is read aloud and typed from a screen.
  static const _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  static const codeLength = 8;

  String newCode() => String.fromCharCodes([
        for (var i = 0; i < codeLength; i++)
          _alphabet.codeUnitAt(_random.nextInt(_alphabet.length)),
      ]);

  /// Liberal in what people type: case, spaces and dashes don't matter.
  static String normalise(String typed) =>
      typed.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

  /// The canteen's name, or [NotFoundException]. Asks the server: joining
  /// needs the network anyway and a stale cached answer would mislead.
  Future<String> nameOf(String typedCode) async {
    final code = normalise(typedCode);
    if (code.length != codeLength) {
      throw const NotFoundException(ErrorCode.canteenNotFound);
    }
    // The rules let only a signed-in phone read a canteen by its code, and a
    // new phone has no identity yet: without this its first join is refused.
    if (_auth.currentUser == null) await _auth.signInAnonymously();
    try {
      final snap = await Store.rootDoc(_db, code)
          .get(const GetOptions(source: Source.server));
      if (!snap.exists) {
        throw const NotFoundException(ErrorCode.canteenNotFound);
      }
      return snap.data()?['name'] as String? ?? code;
    } on FirebaseException catch (e) {
      throw mapFirebaseError(e);
    }
  }

  /// Email sign-in before any canteen is active: one path for new and
  /// returning people. A known address signs in with the same password (a
  /// wrong one still fails there), so nobody has to say which they are.
  Future<void> signInWithEmail(String email, String password) async {
    await signInOrCreateWithEmail(_auth, email, password);
  }

  /// Signs in strictly against an existing email/password account (used when
  /// verifying ownership of an existing account to link another method).
  Future<void> signInWithExistingEmail(String email, String password) async {
    final address = email.trim();
    if (address.isEmpty) {
      throw FirebaseAuthException(code: 'invalid-email');
    }
    await _auth.signInWithEmailAndPassword(email: address, password: password);
    _log.info('online_sign_in provider=password existing=true');
  }

  /// Signs in with a provider. A phone's anonymous identity is *upgraded* in
  /// place (`linkWithProvider`), so its uid — and any canteen join it already
  /// made — carries over. A cancelled sheet is not an error.
  Future<void> signInWith(SignInProvider which) =>
      signInWithOAuthProvider(_auth, which);

  /// Completes a deferred link after the person signs in with their existing
  /// method following [PendingCredentialLinkException].
  Future<void> completePendingLink(PendingCredentialLinkException pending) =>
      completePendingCredentialLink(_auth, pending);

  /// Adds another OAuth provider to the current account, so the same person
  /// can use Google on one phone and Microsoft/Apple/email on another.
  Future<void> addSignInMethod(SignInProvider which) async {
    final user = _auth.currentUser;
    if (user == null || user.isAnonymous) {
      throw const ValidationException(ErrorCode.signInRequired);
    }
    try {
      await user.linkWithProvider(oauthProviderFor(which));
      await user.reload();
      await user.getIdToken(true);
      _log.info('linked_method provider=${which.name}');
    } on FirebaseAuthException catch (e) {
      if (!wasAuthCancelled(e.code)) rethrow;
    }
  }

  /// Adds email + password sign-in to the current online account.
  Future<void> addEmailSignInMethod(String email, String password) async {
    final user = _auth.currentUser;
    if (user == null || user.isAnonymous) {
      throw const ValidationException(ErrorCode.signInRequired);
    }
    final address = email.trim();
    if (address.isEmpty) {
      throw FirebaseAuthException(code: 'invalid-email');
    }
    if (password.length < 6) {
      throw const ValidationException(ErrorCode.passwordTooShort, {'min': 6});
    }
    await user.linkWithCredential(
        EmailAuthProvider.credential(email: address, password: password));
    await user.reload();
    await user.getIdToken(true);
    _log.info('linked_method provider=password');
  }

  /// Removes a linked sign-in method as long as at least one remains.
  Future<void> unlinkSignInMethod(String providerId) async {
    final user = _auth.currentUser;
    if (user == null || user.isAnonymous) {
      throw const ValidationException(ErrorCode.signInRequired);
    }
    if (user.providerData.length <= 1) {
      throw const ValidationException(ErrorCode.cannotRemoveLastSignInMethod);
    }
    await user.unlink(providerId);
    await user.reload();
    await user.getIdToken(true);
    _log.info('unlinked_method provider=$providerId');
  }

  /// Creates a canteen owned by the signed-in person, who becomes its admin.
  /// A transaction on purpose: it needs the network anyway, and two people
  /// drawing the same code must not both win.
  Future<({String code, String name})> create(String name) async {
    final user = _auth.currentUser;
    if (user == null || user.isAnonymous) {
      throw const ValidationException(ErrorCode.signInRequired);
    }
    final now = DateTime.now().toUtc().toIso8601String();
    final clean = name.trim();
    try {
      for (var attempt = 0; attempt < 5; attempt++) {
        final code = newCode();
        final root = Store.rootDoc(_db, code);
        final created = await _db.runTransaction((tx) async {
          if ((await tx.get(root)).exists) return false;
          tx
            ..set(root, {'name': clean, 'ownerUid': user.uid, 'createdAt': now})
            ..set(root.collection(Col.onlineUsers).doc(user.uid), {
              'email': userEmailLabel(user),
              'role': 'admin',
              'status': 'active',
              'createdAt': now,
            });
          return true;
        });
        if (created) {
          _log.warning('canteen_created code=$code uid=${user.uid}');
          return (code: code, name: clean);
        }
      }
    } on FirebaseException catch (e) {
      throw mapFirebaseError(e);
    }
    throw const InternalException(); // five collisions in 32^8: not luck
  }
}
