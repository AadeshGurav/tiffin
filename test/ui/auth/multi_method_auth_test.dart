import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tiffin/app/providers.dart';
import 'package:tiffin/data/canteens.dart';
import 'package:tiffin/l10n/app_localizations.dart';
import 'package:tiffin/ui/auth/provider_buttons.dart';
import 'package:tiffin/ui/auth/sign_in_methods_sheet.dart';
import 'package:tiffin/ui/theme/app_theme.dart';
import 'package:tiffin/ui/theme/theme_catalog.dart';

void main() {
  testWidgets(
      'ProviderButtons guides linking when account exists with another method',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final pendingCred = _FakeCredential('google.com');
    final existingUser = _FakeUser(
      uid: 'u-existing',
      email: 'alice@example.com',
      providers: [
        _FakeUserInfo(providerId: 'password', email: 'alice@example.com'),
      ],
    );
    final auth = _FakeAuth(
      existingEmailUser: existingUser,
      onProviderSignIn: (_) => throw FirebaseAuthException(
        code: 'account-exists-with-different-credential',
        email: 'alice@example.com',
        credential: pendingCred,
      ),
    );
    final service = CanteenService(FakeFirebaseFirestore(), auth);
    var completed = false;

    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        identityProvider.overrideWithValue(auth),
        identityChangesProvider.overrideWith((_) => auth.userChanges()),
        canteenServiceProvider.overrideWithValue(service),
      ],
      child: MaterialApp(
        localizationsDelegates: AppText.localizationsDelegates,
        supportedLocales: AppText.supportedLocales,
        theme: buildTiffinTheme(TiffinThemeId.defaultTheme, Brightness.light),
        home: Scaffold(
          body: ProviderButtons(onSignedIn: () async => completed = true),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    final text = AppText.of(tester.element(find.byType(ProviderButtons)));
    await tester.tap(find.text(text.signInGoogle));
    await tester.pumpAndSettle();

    expect(find.text(text.linkAccountTitle), findsOneWidget);
    expect(find.textContaining('alice@example.com'), findsWidgets);

    await tester.enterText(find.byType(TextField).last, 'secret12');
    await tester.tap(find.text(text.linkAccountSubmit));
    await tester.pumpAndSettle();

    expect(completed, isTrue);
    expect(auth.currentUser?.uid, 'u-existing');
    expect(existingUser.providerIds, ['password', 'google.com']);
  });

  testWidgets(
      'SignInMethodsSheet shows linked methods and links email/password',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final user = _FakeUser(
      uid: 'u1',
      email: 'alice@example.com',
      providers: [
        _FakeUserInfo(providerId: 'google.com', email: 'alice@example.com'),
      ],
    );
    final auth = _FakeAuth(initialUser: user);
    final service = CanteenService(FakeFirebaseFirestore(), auth);

    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        identityProvider.overrideWithValue(auth),
        identityChangesProvider.overrideWith((_) => auth.userChanges()),
        canteenServiceProvider.overrideWithValue(service),
      ],
      child: MaterialApp(
        localizationsDelegates: AppText.localizationsDelegates,
        supportedLocales: AppText.supportedLocales,
        theme: buildTiffinTheme(TiffinThemeId.defaultTheme, Brightness.light),
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showSignInMethodsSheet(context),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    final text = AppText.of(tester.element(find.text('Open')));
    expect(find.text(text.signInMethodsLinkedGroup), findsOneWidget);
    expect(find.text(text.signInMethodLabel('google')), findsOneWidget);
    expect(find.text(text.addMethodEmail), findsOneWidget);

    await tester.tap(find.text(text.addMethodEmail));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'secret12');
    await tester.enterText(fields.at(1), 'secret12');
    await tester.tap(find.text(text.addMethodEmail).last);
    await tester.pumpAndSettle();

    expect(user.providerIds, ['google.com', 'password']);
    expect(find.text(text.signInMethodLabel('password')), findsOneWidget);
    expect(find.byTooltip(text.methodUnlinkTooltip), findsNWidgets(2));
  });
}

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
    List<UserInfo>? providers,
  }) : providerData = providers ?? [];

  @override
  final String uid;

  @override
  String? email;

  @override
  bool get isAnonymous => false;

  @override
  final List<UserInfo> providerData;

  List<String> get providerIds => [for (final p in providerData) p.providerId];

  @override
  Future<UserCredential> linkWithCredential(AuthCredential credential) async {
    if (!providerIds.contains(credential.providerId)) {
      providerData
          .add(_FakeUserInfo(providerId: credential.providerId, email: email));
    }
    return _FakeUserCredential(this);
  }

  @override
  Future<void> reload() async {}

  @override
  Future<String?> getIdToken([bool forceRefresh = false]) async => 'fake-token';
}

class _FakeAuth extends Fake implements FirebaseAuth {
  _FakeAuth({
    User? initialUser,
    this.existingEmailUser,
    this.onProviderSignIn,
  }) : _currentUser = initialUser {
    _controller.add(_currentUser);
  }

  User? _currentUser;
  final User? existingEmailUser;
  final User Function(AuthProvider)? onProviderSignIn;
  final _controller = StreamController<User?>.broadcast();

  @override
  User? get currentUser => _currentUser;

  @override
  Stream<User?> userChanges() async* {
    yield _currentUser;
    yield* _controller.stream;
  }

  @override
  Future<UserCredential> signInWithProvider(AuthProvider provider) async {
    final u = onProviderSignIn!(provider);
    _currentUser = u;
    _controller.add(u);
    return _FakeUserCredential(u);
  }

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final u = existingEmailUser!;
    _currentUser = u;
    _controller.add(u);
    return _FakeUserCredential(u);
  }
}
