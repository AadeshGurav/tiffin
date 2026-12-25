import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:tiffin/core/meal_type.dart';
import 'package:tiffin/data/backend.dart';
import 'package:tiffin/data/store.dart';
import 'package:tiffin/domain/inventory.dart';
import 'package:tiffin/domain/ledger.dart';
import 'package:tiffin/domain/member.dart';
import 'package:tiffin/domain/menu.dart';
import 'package:tiffin/domain/settings.dart';
import 'package:tiffin/services/scanning/scan_service.dart';

import '../../support/fake_backend.dart';

void main() {
  setUpAll(tzdata.initializeTimeZones);
  late Backend b;
  final monday = DateTime.utc(2026, 10, 19);

  setUp(() async {
    final f = await fakeBackend();
    b = f.backend;
    await signInAdmin(b);
    await b.updateSettings(const SettingsPatch(localTimezone: 'Asia/Kolkata'));
    await b.store.doc(Col.meta, 'settings').update({
      'mealScheduleOverrides': {
        '2026-10-19': 'brunch',
        '2026-10-24': 'lunchOnly'
      },
    });
    await b.createMenuCategory('Normal', null);
    final milk = await b.createIngredient('Milk', 'l', stockQty: 10);
    await b.createRecipe(RecipeDraft(dishName: 'Tea', ingredients: [
      RecipeIngredient(ingredientId: milk.id, quantity: 0.1),
    ]));
    for (final meal in ['breakfast', 'brunch']) {
      await b.addMenuEntry(MenuEntryDraft(
        date: monday,
        meal: meal,
        category: 'Normal',
        headcount: 2,
        items: const ['tea'],
        createdBy: '',
      ));
    }
  });

  test('Monday brunch uses its own lock, balance and recipe', () async {
    final m = await b.createMember(const MemberDraft(
        type: 'staff',
        name: 'Asha',
        balances: UnitCounts(brunch: 2, breakfast: 1)));
    final scans = ScanService(b.store, b.settings, b.notifications,
        now: () => DateTime.utc(2026, 10, 19, 3, 45)); // 09:15 in Kolkata
    final first = await scans.processScan(m.qrCodeId);
    expect(first.scanId, '${m.id}_2026-10-19_brunch');
    expect((first.plannedCount, first.servedCount), (2, 1));
    expect((await scans.processScan(m.qrCodeId)).outcome,
        ScanOutcome.rejectedAlreadyScanned);
    expect((await b.getMember(m.id)).balances['brunch'], 1);
    expect((await b.listIngredients()).single.stockQty, closeTo(9.9, 1e-9));
    expect(
        (await scans.processScan(m.qrCodeId,
                mealTypeOverride: MealType.breakfast))
            .outcome,
        ScanOutcome.accepted);
  });

  test('Saturday lunch only closes brunch but allows anytime scans', () async {
    const tea = 'mtea00001';
    await b.updateSettings(const SettingsPatch(anytimeMeals: [
      AnytimeMeal(id: tea, name: 'Tea', price: 10),
    ]));
    final m = await b.createMember(const MemberDraft(
        type: 'staff',
        name: 'Asha',
        balances: UnitCounts(brunch: 1, lunch: 1, anytime: {tea: 2})));
    var now = DateTime.utc(2026, 10, 24, 5);
    final scans =
        ScanService(b.store, b.settings, b.notifications, now: () => now);
    expect((await scans.processScan(m.qrCodeId)).outcome,
        ScanOutcome.rejectedNoMealWindow);
    for (var i = 0; i < 2; i++) {
      expect((await scans.processScan(m.qrCodeId, anytimeMealId: tea)).outcome,
          ScanOutcome.accepted);
    }
    now = DateTime.utc(2026, 10, 24, 7);
    expect((await scans.processScan(m.qrCodeId)).meal, 'lunch');
    expect((await b.getMember(m.id)).balances['brunch'], 1);
  });

  test('prep follows the canteen clock and skips an unscheduled menu',
      () async {
    await b.notifications.generateDue(DateTime.utc(2026, 10, 19, 1));
    await b.notifications.generateDue(DateTime.utc(2026, 10, 19, 3));
    final reminders = await b.store.col(Col.notifications).get();
    expect(reminders.docs.single.id, 'prep_reminder_2026-10-19_brunch');
    expect(reminders.docs.single.data()['params']['minutes'], 30);
  });
}
