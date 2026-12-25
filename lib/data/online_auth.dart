import 'dart:io' show Platform;

import 'package:firebase_auth/firebase_auth.dart';

import '../core/errors.dart';
import '../core/logging.dart';

/// External OAuth providers a person can use to prove who they are.
enum SignInProvider {
  google('google.com'),
  apple('apple.com'),
  microsoft('microsoft.com');

  const SignInProvider(this.providerId);

  /// Firebase Auth provider id stored in `User.providerData`.
  final String providerId;
}

/// Sign in with Apple needs the iOS capability and a paid developer team, so
/// it appears only in builds made with `--dart-define=APPLE_SIGN_IN=true`.
const appleSignInEnabled = bool.fromEnvironment('APPLE_SIGN_IN');

/// Microsoft sign-in needs an Azure app registration wired into Firebase Auth,
/// so it is opt-in too: `--dart-define=MICROSOFT_SIGN_IN=true`.
const microsoftSignInEnabled = bool.fromEnvironment('MICROSOFT_SIGN_IN');

/// Providers available on this platform and build configuration.
List<SignInProvider> get enabledSignInProviders => [
      SignInProvider.google,
      if (microsoftSignInEnabled) SignInProvider.microsoft,
      if (appleSignInEnabled && Platform.isIOS) SignInProvider.apple,
    ];

/// Thrown when signing in with [provider] collides with an existing account
/// that uses a different sign-in method (`account-exists-with-different-credential`).
/// Carrying [credential] and [email] lets the UI guide the person to verify
/// their existing method and link [credential] to the same Firebase user.
class PendingCredentialLinkException implements Exception {
  const PendingCredentialLinkException({
    required this.provider,
    this.email,
    this.credential,
  });

  final SignInProvider provider;
  final String? email;
  final AuthCredential? credential;
}

AuthProvider oauthProviderFor(SignInProvider which) => switch (which) {
      SignInProvider.google => GoogleAuthProvider(),
      SignInProvider.apple => AppleAuthProvider()..addScope('email'),
      SignInProvider.microsoft => OAuthProvider('microsoft.com')
        ..setCustomParameters({'prompt': 'select_account'}),
    };

bool wasAuthCancelled(String code) => const {
      'web-context-canceled',
      'web-context-cancelled',
      'user-cancelled',
      'canceled',
      'popup-closed-by-user',
    }.contains(code);

/// Signs in with email and password, or creates a new user if none exists.
/// Upgrades an anonymous session in place so its uid carries over.
Future<User> signInOrCreateWithEmail(
    FirebaseAuth auth, String email, String password) async {
  final address = email.trim();
  if (address.isEmpty) {
    throw FirebaseAuthException(code: 'invalid-email');
  }
  if (password.length < 6) {
    throw const ValidationException(ErrorCode.passwordTooShort, {'min': 6});
  }
  final logAuth = log('canteens');
  final current = auth.currentUser;
  if (current != null && current.isAnonymous) {
    try {
      final cred = await current.linkWithCredential(
          EmailAuthProvider.credential(email: address, password: password));
      await (cred.user ?? auth.currentUser)?.getIdToken(true);
      logAuth.info('online_sign_in provider=password upgraded=true');
      return cred.user ?? auth.currentUser!;
    } on FirebaseAuthException catch (e) {
      if (e.code != 'email-already-in-use' &&
          e.code != 'credential-already-in-use') {
        rethrow;
      }
      final cred = await auth.signInWithEmailAndPassword(
          email: address, password: password);
      logAuth.info('online_sign_in provider=password existing=true');
      return cred.user!;
    }
  }
  try {
    final cred = await auth.createUserWithEmailAndPassword(
        email: address, password: password);
    logAuth.info('online_sign_in provider=password created=true');
    return cred.user!;
  } on FirebaseAuthException catch (e) {
    if (e.code != 'email-already-in-use') rethrow;
    final cred = await auth.signInWithEmailAndPassword(
        email: address, password: password);
    logAuth.info('online_sign_in provider=password existing=true');
    return cred.user!;
  }
}

/// Signs in with [which], upgrading an anonymous identity in place when safe.
/// Throws [PendingCredentialLinkException] when the email already belongs to an
/// account using another sign-in method.
Future<void> signInWithOAuthProvider(
    FirebaseAuth auth, SignInProvider which) async {
  final provider = oauthProviderFor(which);
  final logAuth = log('canteens');
  final current = auth.currentUser;
  try {
    if (current != null && current.isAnonymous) {
      try {
        await current.linkWithProvider(provider);
        await auth.currentUser?.getIdToken(true);
        logAuth.info('online_sign_in provider=${which.name} upgraded=true');
        return;
      } on FirebaseAuthException catch (e) {
        if (wasAuthCancelled(e.code)) return;
        if (e.code == 'credential-already-in-use') {
          if (e.credential != null) {
            await auth.signInWithCredential(e.credential!);
          } else {
            await auth.signInWithProvider(provider);
          }
          logAuth.info('online_sign_in provider=${which.name} existing=true');
          return;
        }
        if (e.code == 'email-already-in-use') {
          if (e.credential != null) {
            throw PendingCredentialLinkException(
                provider: which, email: e.email, credential: e.credential);
          }
          await auth.signInWithProvider(provider);
          logAuth.info('online_sign_in provider=${which.name}');
          return;
        }
        rethrow;
      }
    }
    await auth.signInWithProvider(provider);
    logAuth.info('online_sign_in provider=${which.name}');
  } on FirebaseAuthException catch (e) {
    if (wasAuthCancelled(e.code)) return;
    if (e.code == 'account-exists-with-different-credential' ||
        e.code == 'email-already-in-use') {
      throw PendingCredentialLinkException(
          provider: which, email: e.email, credential: e.credential);
    }
    rethrow;
  }
}

/// Links [pending] onto the currently signed-in non-anonymous user.
Future<void> completePendingCredentialLink(
    FirebaseAuth auth, PendingCredentialLinkException pending) async {
  final user = auth.currentUser;
  if (user == null || user.isAnonymous) {
    throw const ValidationException(ErrorCode.signInRequired);
  }
  // Verifying some other account would hand this sign-in method to it.
  final expected = pending.email?.trim().toLowerCase() ?? '';
  if (expected.isNotEmpty && userEmailLabel(user).toLowerCase() != expected) {
    await auth.signOut();
    throw const ValidationException(ErrorCode.linkWrongAccount);
  }
  try {
    if (pending.credential != null) {
      await user.linkWithCredential(pending.credential!);
    } else {
      await user.linkWithProvider(oauthProviderFor(pending.provider));
    }
    await user.reload();
    await auth.currentUser?.getIdToken(true);
    log('canteens').info('linked_method provider=${pending.provider.name}');
  } on FirebaseAuthException catch (e) {
    if (e.code == 'provider-already-linked' || wasAuthCancelled(e.code)) {
      return;
    }
    rethrow;
  }
}

/// Best display email for a Firebase user across `email` and `providerData`.
String userEmailLabel(User? user) {
  if (user == null) return '';
  final primary = user.email?.trim() ?? '';
  if (primary.isNotEmpty) return primary;
  for (final info in user.providerData) {
    final mail = info.email?.trim() ?? '';
    if (mail.isNotEmpty) return mail;
  }
  return '';
}
