import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tiffin/app/providers.dart';
import 'package:tiffin/domain/member.dart';
import 'package:tiffin/domain/settings.dart';
import 'package:tiffin/l10n/app_localizations.dart';
import 'package:tiffin/services/system/settings_service.dart';
import 'package:tiffin/ui/admin/people/refunds_screen.dart';
import 'package:tiffin/ui/shared_widgets/nb_text_field.dart';
import 'package:tiffin/ui/theme/app_theme.dart';
import 'package:tiffin/ui/theme/theme_catalog.dart';

import '../../../support/fake_backend.dart';

void main() {
  Finder fieldFor(String label) => find.descendant(
        of: find.widgetWithText(NbTextField, label),
        matching: find.byType(TextField),
      );

  testWidgets(
      'reopening New refund after saving reflects updated lower member balances',
      (tester) async {
    final (:backend, db: _) = await fakeBackend();
    await signInAdmin(backend);
    const tea = AnytimeMeal(id: 'mtea00001', name: 'Tea', price: 10);
    const juice =
        AnytimeMeal(id: 'mjuice001', name: 'Juice', price: 25, group: 'Drinks');
    await backend.updateSettings(
      const SettingsPatch(anytimeMeals: [juice, tea]),
    );
    await backend.createMember(
      const MemberDraft(
        type: 'staff',
        name: 'Asha',
        balances: UnitCounts(
          lunch: 5,
          breakfast: 2,
          brunch: 1,
          anytime: {'mjuice001': 3, 'mtea00001': 4},
        ),
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [backendProvider.overrideWithValue(backend)],
        child: MaterialApp(
          localizationsDelegates: AppText.localizationsDelegates,
          supportedLocales: AppText.supportedLocales,
          theme: buildTiffinTheme(TiffinThemeId.defaultTheme, Brightness.light),
          home: const RefundsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final text = AppText.of(tester.element(find.byType(RefundsScreen)));

    // Open New refund dialog from empty state or FAB.
    await tester.tap(find.text(text.refundsScreenNewButton));
    await tester.pumpAndSettle();

    // Ungrouped Tea appears before grouped Drinks (Juice).
    final teaField = fieldFor(text.refundsScreenAnytimeUnitsLabel('Tea'));
    final juiceField = fieldFor(text.refundsScreenAnytimeUnitsLabel('Juice'));
    expect(teaField, findsOneWidget);
    expect(juiceField, findsOneWidget);
    expect(
      tester.getTopLeft(teaField).dy,
      lessThan(tester.getTopLeft(juiceField).dy),
    );

    // Pre-filled with initial balances.
    final lunchField = fieldFor(text.refundsScreenLunchUnitsLabel);
    expect(tester.widget<TextField>(lunchField).controller!.text, '5');
    expect(tester.widget<TextField>(teaField).controller!.text, '4');

    // Refund 3 lunch and 2 Tea, leaving 0 for breakfast/brunch/juice.
    await tester.enterText(lunchField, '3');
    await tester.enterText(
      fieldFor(text.refundsScreenBreakfastUnitsLabel),
      '0',
    );
    await tester.enterText(fieldFor(text.refundsScreenBrunchUnitsLabel), '0');
    await tester.enterText(teaField, '2');
    await tester.enterText(juiceField, '0');
    await tester.tap(find.text(text.refundsScreenProcessConfirmButton));
    await tester.pumpAndSettle();

    // Reopen New refund immediately without leaving RefundsScreen.
    await tester.tap(find.text(text.refundsScreenNewButton));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<TextField>(fieldFor(text.refundsScreenLunchUnitsLabel))
          .controller!
          .text,
      '2',
    );
    expect(
      tester
          .widget<TextField>(
            fieldFor(text.refundsScreenAnytimeUnitsLabel('Tea')),
          )
          .controller!
          .text,
      '2',
    );
    expect(
      tester
          .widget<TextField>(
            fieldFor(text.refundsScreenAnytimeUnitsLabel('Juice')),
          )
          .controller!
          .text,
      '3',
    );

    await tester.tap(find.text(text.refundsScreenCancelButton));
    await tester.pumpAndSettle();
  });
}
