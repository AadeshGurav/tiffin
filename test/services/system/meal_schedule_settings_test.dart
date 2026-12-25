import 'package:flutter_test/flutter_test.dart';
import 'package:tiffin/core/errors.dart';
import 'package:tiffin/core/role.dart';
import 'package:tiffin/core/time/meal_window.dart';
import 'package:tiffin/data/backend.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;

import '../../support/fake_backend.dart';

void main() {
  setUpAll(tzdata.initializeTimeZones);
  late Backend admin;
  late Backend other;
  final today = DateTime.now().toUtc();
  final nextWeek = today.add(const Duration(days: 7));
  final saturday =
      nextWeek.add(Duration(days: (DateTime.saturday - nextWeek.weekday) % 7));
  final monday = saturday.add(const Duration(days: 2));

  setUp(() async {
    final f = await fakeBackend();
    admin = f.backend..adoptOnline('admin@example.test', Role.admin);
    other = (await fakeBackend(db: f.db)).backend;
  });

  Matcher code(ErrorCode expected) =>
      throwsA(isA<AppException>().having((e) => e.code, 'code', expected));

  test('two admins can change and restore one date without losing another',
      () async {
    other.adoptOnline('other@example.test', Role.admin);
    await admin.setMealSchedule(saturday, MealSchedule.lunchOnly);
    expect((await other.getSettings()).scheduleFor(saturday),
        MealSchedule.lunchOnly);
    await other.setMealSchedule(monday, MealSchedule.brunch);
    expect((await admin.getSettings()).mealScheduleOverrides, {
      ymd(saturday): MealSchedule.lunchOnly,
      ymd(monday): MealSchedule.brunch,
    });
    await admin.updateSettings(const SettingsPatch(appName: 'Kitchen'));
    await admin.setMealSchedule(saturday, MealSchedule.breakfastOnly);
    expect((await admin.getSettings()).scheduleFor(saturday),
        MealSchedule.breakfastOnly);
    await admin.setMealSchedule(saturday, MealSchedule.brunch);
    final saved = await other.getSettings();
    expect(saved.scheduleFor(saturday), MealSchedule.brunch);
    expect(saved.mealScheduleOverrides, {ymd(monday): MealSchedule.brunch});
    expect(saved.appName, 'Kitchen');
    await other.setMealSchedule(monday, MealSchedule.breakfastAndLunch);
    expect((await admin.getSettings()).mealScheduleOverrides, isEmpty);
  });

  test('the same calendar day locks when it begins in the canteen zone',
      () async {
    // These zones are 25 hours apart, so the eastern date is always ahead.
    final east = toLocal(DateTime.now(), 'Pacific/Kiritimati');
    final day = DateTime.utc(east.year, east.month, east.day, 23, 59);
    await admin.updateSettings(
        const SettingsPatch(localTimezone: 'Pacific/Pago_Pago'));
    await admin.setMealSchedule(day, MealSchedule.lunchOnly);
    await admin.updateSettings(
        const SettingsPatch(localTimezone: 'Pacific/Kiritimati'));
    for (final date in [day, day.subtract(const Duration(days: 1))]) {
      await expectLater(admin.setMealSchedule(date, MealSchedule.breakfastOnly),
          code(ErrorCode.mealScheduleLocked));
    }
    expect(
        (await admin.getSettings()).scheduleFor(day), MealSchedule.lunchOnly);
  });

  test('a counter, scanner or signed-out operator cannot edit service',
      () async {
    await expectLater(other.setMealSchedule(saturday, MealSchedule.lunchOnly),
        code(ErrorCode.notSignedIn));
    for (final role in [Role.counter, Role.scanner]) {
      other.adoptOnline('other@example.test', role);
      await expectLater(other.setMealSchedule(saturday, MealSchedule.lunchOnly),
          code(ErrorCode.permissionDenied));
    }
    expect((await admin.getSettings()).mealScheduleOverrides, isEmpty);
  });

  test('a phone with a slow clock cannot reopen a day the server has reached',
      () async {
    final slow = (await fakeBackend(
            serverTime: () async => saturday.add(const Duration(days: 1))))
        .backend
      ..adoptOnline('admin@example.test', Role.admin);
    await expectLater(slow.setMealSchedule(saturday, MealSchedule.lunchOnly),
        code(ErrorCode.mealScheduleLocked));
  });

  test('offline edits are refused instead of queued past the cutoff', () async {
    admin.store.online = false;
    await expectLater(admin.setMealSchedule(saturday, MealSchedule.lunchOnly),
        code(ErrorCode.needsInternet));
    expect((await other.getSettings()).mealScheduleOverrides, isEmpty);
  });
}
