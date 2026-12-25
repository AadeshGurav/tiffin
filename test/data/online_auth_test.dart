import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tiffin/core/errors.dart';
import 'package:tiffin/core/role.dart';
import 'package:tiffin/data/access.dart';
import 'package:tiffin/data/canteens.dart';
import 'package:tiffin/data/store.dart';

void main() {
  group('email signup and sign-in', () {
    test('creates a new user when the email is unknown', () async {
      final auth = _FakeAuth();
      final service = CanteenService(FakeFirebaseFirestore(), auth);

      await service.signInWithEmail('  alice@example.com ', 'secret12');

      expect(auth.currentUser, isNotNull);
      expect(auth.currentUser!.email, 'alice@example.com');
      expect(auth.currentUser!.isAnonymous, isFalse);
      expect(auth.calls, ['createUserWithEmailAndPassword']);
    });

    test('falls back to sign-in when email-already-in-use', () async {
      final auth = _FakeAuth()
        ..onCreateEmail = (email, password) =>
            throw FirebaseAuthException(code: 'email-already-in-use');
      final service = CanteenService(FakeFirebaseFirestore(), auth);

      await service.signInWithEmail('alice@example.com', 'secret12');

      expect(auth.currentUser, isNotNull);
      expect(auth.calls, [
        'createUserWithEmailAndPassword',
        'signInWithEmailAndPassword',
      ]);
    });

    test('upgrades an anonymous user in place, keeping the uid', () async {
      final anon = _FakeUser(uid: 'anon-1', isAnonymous: true);
      final auth = _FakeAuth(initialUser: anon);
      final service = CanteenService(FakeFirebaseFirestore(), auth);

      await service.signInWithEmail('alice@example.com', 'secret12');

      expect(auth.currentUser!.uid, 'anon-1');
      expect(auth.currentUser!.isAnonymous, isFalse);
      expect(anon.providerIds, ['password']);
      expect(anon.calls, ['linkWithCredential']);
    });

    test(
        'falls back to sign-in when anonymous email link hits existing account',
        () async {
      final anon = _FakeUser(uid: 'anon-1', isAnonymous: true)
        ..onLinkCredential =
            (_) => throw FirebaseAuthException(code: 'email-already-in-use');
      final auth = _FakeAuth(initialUser: anon);
      final service = CanteenService(FakeFirebaseFirestore(), auth);

      await service.signInWithEmail('alice@example.com', 'secret12');

      expect(auth.currentUser!.uid, isNot('anon-1'));
      expect(auth.calls, ['signInWithEmailAndPassword']);
    });

    test('rejects short passwords before calling Firebase', () async {
      final auth = _FakeAuth();
      final service = CanteenService(FakeFirebaseFirestore(), auth);

      await expectLater(
        service.signInWithEmail('alice@example.com', '12345'),
        throwsA(isA<ValidationException>()
            .having((e) => e.code, 'code', ErrorCode.passwordTooShort)),
      );
      expect(auth.calls, isEmpty);
    });
  });

  group('OAuth sign-in and pending credential linking', () {
    test('upgrades an anonymous session via linkWithProvider', () async {
      final anon = _FakeUser(uid: 'anon-9', isAnonymous: true);
      final auth = _FakeAuth(initialUser: anon);
      final service = CanteenService(FakeFirebaseFirestore(), auth);

      await service.signInWith(SignInProvider.google);

      expect(auth.currentUser!.uid, 'anon-9');
      expect(auth.currentUser!.isAnonymous, isFalse);
      expect(anon.providerIds, ['google.com']);
    });

    test('signs in with existing credential when anonymous link says in-use',
        () async {
      final pendingCred = _FakeCredential('google.com');
      final anon = _FakeUser(uid: 'anon-9', isAnonymous: true)
        ..onLinkProvider = (_) => throw FirebaseAuthException(
              code: 'credential-already-in-use',
              credential: pendingCred,
            );
      final existing = _FakeUser(
        uid: 'real-user',
        email: 'alice@example.com',
        providers: [_FakeUserInfo(providerId: 'google.com')],
      );
      final auth = _FakeAuth(initialUser: anon)
        ..onSignInCredential = (_) => existing;
      final service = CanteenService(FakeFirebaseFirestore(), auth);

      await service.signInWith(SignInProvider.google);

      expect(auth.currentUser!.uid, 'real-user');
      expect(auth.calls, ['signInWithCredential']);
    });

    test(
        'throws PendingCredentialLinkException with email and credential on collision',
        () async {
      final pendingCred = _FakeCredential('google.com');
      final auth = _FakeAuth()
        ..onSignInProvider = (_) => throw FirebaseAuthException(
              code: 'account-exists-with-different-credential',
              email: 'alice@example.com',
              credential: pendingCred,
            );
      final service = CanteenService(FakeFirebaseFirestore(), auth);

      await expectLater(
        service.signInWith(SignInProvider.google),
        throwsA(isA<PendingCredentialLinkException>()
            .having((e) => e.provider, 'provider', SignInProvider.google)
            .having((e) => e.email, 'email', 'alice@example.com')
            .having((e) => e.credential, 'credential', pendingCred)),
      );
    });

    test('completePendingLink attaches the deferred credential to the user',
        () async {
      final existing = _FakeUser(
        uid: 'u1',
        email: 'alice@example.com',
        providers: [
          _FakeUserInfo(providerId: 'password', email: 'alice@example.com')
        ],
      );
      final auth = _FakeAuth(initialUser: existing);
      final service = CanteenService(FakeFirebaseFirestore(), auth);
      final pendingCred = _FakeCredential('google.com');

      await service.completePendingLink(PendingCredentialLinkException(
        provider: SignInProvider.google,
        email: 'alice@example.com',
        credential: pendingCred,
      ));

      expect(existing.providerIds, ['password', 'google.com']);
      expect(existing.calls, ['linkWithCredential', 'reload']);
    });

    test('refuses to link onto an account with a different email', () async {
      final other = _FakeUser(uid: 'u2', email: 'bob@example.com');
      final auth = _FakeAuth(initialUser: other);
      final service = CanteenService(FakeFirebaseFirestore(), auth);

      await expectLater(
        service.completePendingLink(PendingCredentialLinkException(
          provider: SignInProvider.google,
          email: 'alice@example.com',
          credential: _FakeCredential('google.com'),
        )),
        throwsA(isA<ValidationException>()
            .having((e) => e.code, 'code', ErrorCode.linkWrongAccount)),
      );
      expect(other.providerIds, isEmpty);
      expect(auth.currentUser, isNull);
    });

    test('cancelled OAuth sheet returns silently without error', () async {
      final auth = _FakeAuth()
        ..onSignInProvider =
            (_) => throw FirebaseAuthException(code: 'popup-closed-by-user');
      final service = CanteenService(FakeFirebaseFirestore(), auth);

      await service.signInWith(SignInProvider.google);
      expect(auth.currentUser, isNull);
    });
  });

  group('managing linked sign-in methods', () {
    test('adds email/password to a Google user and allows unlinking a method',
        () async {
      final googleUser = _FakeUser(
        uid: 'u1',
        email: 'alice@example.com',
        providers: [
          _FakeUserInfo(providerId: 'google.com', email: 'alice@example.com'),
        ],
      );
      final auth = _FakeAuth(initialUser: googleUser);
      final service = CanteenService(FakeFirebaseFirestore(), auth);

      await service.addEmailSignInMethod('alice@example.com', 'secret12');
      expect(googleUser.providerIds, ['google.com', 'password']);

      await service.unlinkSignInMethod('google.com');
      expect(googleUser.providerIds, ['password']);

      await expectLater(
        service.unlinkSignInMethod('password'),
        throwsA(isA<ValidationException>().having(
            (e) => e.code, 'code', ErrorCode.cannotRemoveLastSignInMethod)),
      );
    });
  });

  group('joining a canteen online with email/password', () {
    test('new user signs up and creates a pending onlineUsers request',
        () async {
      final db = FakeFirebaseFirestore();
      await db.collection('canteens').doc('GATE2345').set({
        'name': 'Main Gate',
        'ownerUid': 'owner-1',
      });
      final auth = _FakeAuth();
      final access = AccessService(_FakeApp(), auth, Store(db, 'GATE2345'));

      final account = await access.signInOnline('newstaff@b.c', 'secret12');

      expect(account.email, 'newstaff@b.c');
      expect(account.status, 'pending');
      expect(account.role, Role.scanner);
      expect(auth.calls, ['createUserWithEmailAndPassword']);
    });
  });
}

class _FakeApp extends Fake implements FirebaseApp {}

class _FakeCredential extends Fake implements AuthCredential {
  _FakeCredential(this.providerId);

  @override
  final String providerId;
}

class _FakeUserInfo extends Fake implements UserInfo {
  _FakeUserInfo({required this.providerId, this.email});

  @override
  final String providerId;

  @override
  final String? email;
}

class _FakeUserCredential extends Fake implements UserCredential {
  _FakeUserCredential(this.user);

  @override
  final User? user;
}

class _FakeUser extends Fake implements User {
  _FakeUser({
    required this.uid,
    this.email,
    this.isAnonymous = false,
    List<UserInfo>? providers,
  }) : providerData = providers ?? [];

  @override
  final String uid;

  @override
  String? email;

  @override
  bool isAnonymous;

  @override
  final List<UserInfo> providerData;

  final List<String> calls = [];
  Future<UserCredential> Function(AuthCredential)? onLinkCredential;
  Future<UserCredential> Function(AuthProvider)? onLinkProvider;

  List<String> get providerIds => [for (final p in providerData) p.providerId];

  @override
  Future<UserCredential> linkWithCredential(AuthCredential credential) async {
    calls.add('linkWithCredential');
    if (onLinkCredential != null) return onLinkCredential!(credential);
    isAnonymous = false;
    if (credential is EmailAuthCredential) {
      email ??= credential.email;
    }
    if (!providerIds.contains(credential.providerId)) {
      providerData
          .add(_FakeUserInfo(providerId: credential.providerId, email: email));
    }
    return _FakeUserCredential(this);
  }

  @override
  Future<UserCredential> linkWithProvider(AuthProvider provider) async {
    calls.add('linkWithProvider');
    if (onLinkProvider != null) return onLinkProvider!(provider);
    if (providerIds.contains(provider.providerId)) {
      throw FirebaseAuthException(code: 'provider-already-linked');
    }
    isAnonymous = false;
    providerData
        .add(_FakeUserInfo(providerId: provider.providerId, email: email));
    return _FakeUserCredential(this);
  }

  @override
  Future<User> unlink(String providerId) async {
    calls.add('unlink');
    providerData.removeWhere((p) => p.providerId == providerId);
    return this;
  }

  @override
  Future<void> reload() async {
    calls.add('reload');
  }

  @override
  Future<String?> getIdToken([bool forceRefresh = false]) async => 'fake-token';
}

class _FakeAuth extends Fake implements FirebaseAuth {
  _FakeAuth({User? initialUser}) : _currentUser = initialUser {
    _controller.add(_currentUser);
  }

  User? _currentUser;
  final _controller = StreamController<User?>.broadcast();
  final List<String> calls = [];

  User Function(String email, String password)? onCreateEmail;
  User Function(String email, String password)? onSignInEmail;
  User Function(AuthProvider provider)? onSignInProvider;
  User Function(AuthCredential credential)? onSignInCredential;

  @override
  User? get currentUser => _currentUser;

  @override
  Future<void> signOut() async => _setUser(null);

  @override
  Stream<User?> userChanges() async* {
    yield _currentUser;
    yield* _controller.stream;
  }

  void _setUser(User? u) {
    _currentUser = u;
    _controller.add(u);
  }

  @override
  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    calls.add('createUserWithEmailAndPassword');
    final u = onCreateEmail != null
        ? onCreateEmail!(email, password)
        : _FakeUser(
            uid: 'email-${email.hashCode}',
            email: email,
            providers: [_FakeUserInfo(providerId: 'password', email: email)],
          );
    _setUser(u);
    return _FakeUserCredential(u);
  }

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    calls.add('signInWithEmailAndPassword');
    final u = onSignInEmail != null
        ? onSignInEmail!(email, password)
        : _FakeUser(
            uid: 'existing-${email.hashCode}',
            email: email,
            providers: [_FakeUserInfo(providerId: 'password', email: email)],
          );
    _setUser(u);
    return _FakeUserCredential(u);
  }

  @override
  Future<UserCredential> signInWithProvider(AuthProvider provider) async {
    calls.add('signInWithProvider');
    final u = onSignInProvider != null
        ? onSignInProvider!(provider)
        : _FakeUser(
            uid: 'oauth-${provider.providerId}',
            email: 'user@example.com',
            providers: [_FakeUserInfo(providerId: provider.providerId)],
          );
    _setUser(u);
    return _FakeUserCredential(u);
  }

  @override
  Future<UserCredential> signInWithCredential(AuthCredential credential) async {
    calls.add('signInWithCredential');
    final u = onSignInCredential != null
        ? onSignInCredential!(credential)
        : _FakeUser(
            uid: 'cred-${credential.providerId}',
            email: 'user@example.com',
            providers: [_FakeUserInfo(providerId: credential.providerId)],
          );
    _setUser(u);
    return _FakeUserCredential(u);
  }
}
