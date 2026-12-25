import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:tiffin/app/providers.dart';
import 'package:tiffin/core/role.dart';
import 'package:tiffin/core/time/meal_window.dart';
import 'package:tiffin/domain/menu.dart';
import 'package:tiffin/l10n/app_localizations.dart';
import 'package:tiffin/ui/admin/menu/menu_screen.dart';
import 'package:tiffin/ui/theme/app_theme.dart';
import 'package:tiffin/ui/theme/theme_catalog.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;

import '../../../support/fake_backend.dart';

void main() {
  setUpAll(tzdata.initializeTimeZones);

  testWidgets(
      'Menu locks today, supports cancel, save and restore on a small screen',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final (:backend, :db) = await fakeBackend();
    await signInAdmin(backend);
    final today =
        toLocal(DateTime.now(), (await backend.getSettings()).localTimezone);
    final first = DateTime(today.year, today.month + 1);
    final date = DateTime(
        first.year, first.month, 1 + (DateTime.saturday - first.weekday) % 7);
    await backend.createMenuCategory('Normal', null);
    await backend.addMenuEntry(MenuEntryDraft(
        date: date,
        meal: 'brunch',
        category: 'Normal',
        headcount: 10,
        items: const ['Poha'],
        createdBy: ''));

    await tester.pumpWidget(ProviderScope(
      overrides: [backendProvider.overrideWithValue(backend)],
      child: MaterialApp(
        localizationsDelegates: AppText.localizationsDelegates,
        supportedLocales: AppText.supportedLocales,
        theme: buildTiffinTheme(TiffinThemeId.defaultTheme, Brightness.light),
        home: const MenuScreen(),
      ),
    ));
    await tester.pumpAndSettle();
    final text = AppText.of(tester.element(find.byType(MenuScreen)));
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    expect(find.text(text.errMealScheduleLocked), findsOneWidget);
    expect(find.byTooltip(text.menuChangeSchedule), findsNothing);
    await tap(find.byTooltip(text.tooltipNextMonth));
    final dateLabel = DateFormat.yMMMMEEEEd().format(date);
    await tap(find.bySemanticsLabel(RegExp(RegExp.escape(dateLabel))));
    final edit = find.byTooltip(text.menuChangeSchedule);
    await tap(edit);
    await tap(find.text(text.menuLunchOnly));
    await tap(find.text(text.menuScreenCancel));
    expect((await backend.getSettings()).mealScheduleOverrides, isEmpty);
    backend.store.online = false;
    await tap(edit);
    await tap(find.text(text.menuBreakfastOnly));
    await tap(find.text(text.menuScreenSave));
    expect(find.text(text.errNeedsInternet), findsOneWidget);
    expect((await backend.getSettings()).mealScheduleOverrides, isEmpty);
    backend.store.online = true;
    await tap(edit);
    await tap(find.text(text.menuLunchOnly));
    await tap(find.text(text.menuScreenSave));
    expect((await backend.getSettings()).scheduleFor(date),
        MealSchedule.lunchOnly);
    expect(find.text(text.menuMealMismatch), findsOneWidget);
    expect(find.text('Poha'), findsOneWidget);
    await tap(find.byType(FloatingActionButton));
    expect(
        tester
            .widget<DropdownButton<String>>(
                find.byType(DropdownButton<String>).first)
            .value,
        'lunch');
    await tap(find.text(text.menuScreenCancel));
    await tap(edit);
    await tap(find.text(text.mealBrunch));
    await tap(find.text(text.menuScreenSave));
    expect((await backend.getSettings()).mealScheduleOverrides, isEmpty);
    expect(find.text(text.menuMealMismatch), findsNothing);
    expect(find.text('Poha'), findsOneWidget);

    // A change from another admin must reach this open calendar too.
    final other = (await fakeBackend(db: db)).backend
      ..adoptOnline('second@example.test', Role.admin);
    await other.setMealSchedule(date, MealSchedule.breakfastOnly);
    await tester.pumpAndSettle();
    expect(find.text(text.menuBreakfastOnly), findsOneWidget);
    expect(find.text(text.menuMealMismatch), findsOneWidget);

    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
