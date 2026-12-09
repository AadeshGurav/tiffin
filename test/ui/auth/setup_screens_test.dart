import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tiffin/app/app_gate.dart';
import 'package:tiffin/app/canteen_book.dart';
import 'package:tiffin/app/providers.dart';
import 'package:tiffin/core/error_report.dart';
import 'package:tiffin/core/errors.dart';
import 'package:tiffin/core/role.dart';
import 'package:tiffin/data/access.dart';
import 'package:tiffin/l10n/app_localizations.dart';
import 'package:tiffin/ui/auth/device_setup_screen.dart';
import 'package:tiffin/ui/auth/waiting_screen.dart';
import 'package:tiffin/ui/auth/welcome_screen.dart';
import 'package:tiffin/ui/theme/app_theme.dart';
import 'package:tiffin/ui/theme/theme_catalog.dart';

/// The screens a phone sees before it may read anything — the first thing
/// every new canteen and every new phone meets — in each language, at the
/// 320px reflow floor (CLAUDE.md §11.6.9). Text expansion in Hindi/Marathi is
/// what overflows first.
void main() {
  const device = Device(
      uid: 'abcdef123456',
      name: 'Counter 1',
      status: 'pending',
      role: Role.scanner);

  final screens = <String, Widget>{
    'welcome': const WelcomeScreen(),
    'join': const DeviceSetupScreen(),
    'waiting': const WaitingScreen(device: device),
    'waiting, not sent': const WaitingScreen(device: device, delivered: false),
    'removed': const WaitingScreen(device: device, removed: true),
    'online refused': const WaitingScreen.onlineRefused(email: 'a@b.c'),
    'online pending':
        const WaitingScreen.onlineRefused(email: 'a@b.c', pending: true),
  };

  for (final locale in AppText.supportedLocales) {
    for (final MapEntry(key: name, value: screen) in screens.entries) {
      testWidgets('$name renders in ${locale.languageCode} at 320px',
          (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();

        await tester.pumpWidget(ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            locale: locale,
            localizationsDelegates: const [
              AppText.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppText.supportedLocales,
            theme:
                buildTiffinTheme(TiffinThemeId.defaultTheme, Brightness.light),
            home: screen,
          ),
        ));
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('the waiting screen shows the code the admin matches',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        localizationsDelegates: AppText.localizationsDelegates,
        supportedLocales: AppText.supportedLocales,
        theme: buildTiffinTheme(TiffinThemeId.defaultTheme, Brightness.light),
        home: const WaitingScreen(device: device),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('ABCDEF'), findsOneWidget);
  });

  Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        localizationsDelegates: AppText.localizationsDelegates,
        supportedLocales: AppText.supportedLocales,
        theme: buildTiffinTheme(TiffinThemeId.defaultTheme, Brightness.light),
        home: screen,
      ),
    ));
    await tester.pump(const Duration(milliseconds: 500));
  }

  // Regression: a request still queued on the phone looked exactly like one
  // the admin could see, so the phone waited for an admin who saw nothing.
  testWidgets('a request that has not reached the admin says so',
      (tester) async {
    await pumpScreen(
        tester, const WaitingScreen(device: device, delivered: false));
    final text = AppText.of(tester.element(find.byType(WaitingScreen)));
    expect(find.textContaining(text.waitingNotSent), findsOneWidget);
  });

  testWidgets('a delivered request does not claim it is unsent',
      (tester) async {
    await pumpScreen(tester, const WaitingScreen(device: device));
    final text = AppText.of(tester.element(find.byType(WaitingScreen)));
    expect(find.textContaining(text.waitingNotSent), findsNothing);
  });

  // Regression: a refused request was rolled back and the phone landed on a
  // fresh setup screen with no word of why.
  testWidgets('the setup screen shows a refusal that came after it left',
      (tester) async {
    await pumpScreen(tester, const DeviceSetupScreen());
    ProviderScope.containerOf(tester.element(find.byType(DeviceSetupScreen)))
        .read(setupErrorProvider.notifier)
        .set(const ErrorNotice('Refused by the server'));
    await tester.pump();
    expect(find.text('Refused by the server'), findsOneWidget);
  });

  // Regression: a removed device re-requesting approval used to drop server
  // rejections when AppGate switched to PendingApproval and rolled back.
  testWidgets(
      'a late rejection when re-requesting from Removed shows on Removed',
      (tester) async {
    final access = _FakeAccessService(const Removed(device));
    addTearDown(access.dispose);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        firebaseAppProvider.overrideWith((_) async => _FakeFirebaseApp()),
        activeCanteenProvider.overrideWithValue('GATE2345'),
        accessServiceProvider.overrideWithValue(access),
      ],
      child: MaterialApp(
        localizationsDelegates: AppText.localizationsDelegates,
        supportedLocales: AppText.supportedLocales,
        theme: buildTiffinTheme(TiffinThemeId.defaultTheme, Brightness.light),
        home: const AppGate(),
      ),
    ));
    await tester.pumpAndSettle();

    final text = AppText.of(tester.element(find.byType(WaitingScreen)));
    expect(find.text(text.waitingRequestAgain), findsOneWidget);

    await tester.tap(find.text(text.waitingRequestAgain));
    await tester.pump();
    // Local batch moves AppGate into PendingApproval while server decides.
    expect(find.text(text.waitingTitle), findsOneWidget);

    // Server refuses after sync and Firestore rolls back to Removed.
    access.rejectLate(FirebaseException(
        plugin: 'cloud_firestore', code: 'permission-denied'));
    await tester.pumpAndSettle();

    expect(find.text(text.waitingRequestAgain), findsOneWidget);
    expect(find.text(text.errPermissionDenied), findsOneWidget);
  });

  testWidgets(
      'a fast rejection when re-requesting from Removed shows on Removed',
      (tester) async {
    final access = _FakeAccessService(const Removed(device), failFast: true);
    addTearDown(access.dispose);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        firebaseAppProvider.overrideWith((_) async => _FakeFirebaseApp()),
        activeCanteenProvider.overrideWithValue('GATE2345'),
        accessServiceProvider.overrideWithValue(access),
      ],
      child: MaterialApp(
        localizationsDelegates: AppText.localizationsDelegates,
        supportedLocales: AppText.supportedLocales,
        theme: buildTiffinTheme(TiffinThemeId.defaultTheme, Brightness.light),
        home: const AppGate(),
      ),
    ));
    await tester.pumpAndSettle();

    final text = AppText.of(tester.element(find.byType(WaitingScreen)));
    await tester.tap(find.text(text.waitingRequestAgain));
    await tester.pumpAndSettle();

    expect(find.text(text.waitingRequestAgain), findsOneWidget);
    expect(find.text(text.errPermissionDenied), findsWidgets);
  });
}

class _FakeFirebaseApp extends Fake implements FirebaseApp {}

class _FakeAccessService extends Fake implements AccessService {
  _FakeAccessService(this._initial, {this.failFast = false}) {
    _controller.add(_initial);
  }

  final Access _initial;
  final bool failFast;
  final _controller = StreamController<Access>.broadcast();
  void Function(Object error)? _pendingOnRejected;
  Device get _device => (_initial as Removed).device;

  @override
  Stream<Access> watch() async* {
    yield _initial;
    yield* _controller.stream;
  }

  @override
  Future<void> requestApproval(String name,
      {void Function(Object error)? onRejected}) async {
    _controller.add(PendingApproval(_device, delivered: false));
    if (failFast) {
      await Future<void>.delayed(Duration.zero);
      _controller.add(Removed(_device));
      throw const ForbiddenException(ErrorCode.permissionDenied);
    }
    _pendingOnRejected = onRejected;
  }

  void rejectLate(Object error) {
    _pendingOnRejected?.call(error);
    _pendingOnRejected = null;
    _controller.add(Removed(_device));
  }

  Future<void> dispose() => _controller.close();
}
