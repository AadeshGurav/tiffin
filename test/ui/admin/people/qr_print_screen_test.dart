import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tiffin/app/providers.dart';
import 'package:tiffin/domain/member.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tiffin/l10n/app_localizations.dart';
import 'package:tiffin/ui/admin/people/qr_print_screen.dart';
import 'package:tiffin/ui/admin/people/qr_print_preview_screen.dart';
import 'package:tiffin/ui/admin/people/qr_print_settings_provider.dart';
import 'package:tiffin/ui/admin/menu/menu_categories_screen.dart';
import 'package:tiffin/ui/theme/category_palette.dart';
import 'package:tiffin/app/canteen_book.dart';
import 'package:tiffin/ui/admin/people/members_screen.dart';

import 'package:tiffin/ui/theme/app_theme.dart';
import 'package:tiffin/ui/theme/theme_catalog.dart';

import '../../../support/fake_backend.dart';

void main() {
  test('colour choices persist per canteen and can be cleared', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    ProviderContainer open(String code) {
      final container = ProviderContainer(overrides: [
        activeCanteenProvider.overrideWithValue(code),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ]);
      addTearDown(container.dispose);
      return container;
    }

    await open('one')
        .read(qrTypeColorsProvider.notifier)
        .save('staff', CategoryColor.red);
    expect(open('two').read(qrTypeColorsProvider), isEmpty);
    final reopened = open('one');
    expect(reopened.read(qrTypeColorsProvider), {'staff': CategoryColor.red});
    await reopened.read(qrTypeColorsProvider.notifier).save('staff', null);
    expect(open('one').read(qrTypeColorsProvider), isEmpty);
  });

  testWidgets('categories can be searched by description and sorted by name',
      (tester) async {
    final (:backend, db: _) = await fakeBackend();
    await signInAdmin(backend);
    await backend.createMenuCategory('Zed', 'Extra spicy');
    await backend.createMenuCategory('Apple', 'Mild');
    await tester.pumpWidget(ProviderScope(
      overrides: [backendProvider.overrideWithValue(backend)],
      child: MaterialApp(
        localizationsDelegates: AppText.localizationsDelegates,
        supportedLocales: AppText.supportedLocales,
        theme: buildTiffinTheme(TiffinThemeId.defaultTheme, Brightness.light),
        home: const MenuCategoriesScreen(),
      ),
    ));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Apple')).dy,
        lessThan(tester.getTopLeft(find.text('Zed')).dy));
    await tester.enterText(find.byType(TextField), 'spicy');
    await tester.pumpAndSettle();
    expect(find.text('Zed'), findsOneWidget);
    expect(find.text('Apple'), findsNothing);
  });

  testWidgets('bulk selection searches the same fields as Members',
      (tester) async {
    final (:backend, db: _) = await fakeBackend();
    await signInAdmin(backend);
    for (final name in ['Šima', 'Asha']) {
      await backend
          .createMember(MemberDraft(type: 'staff', name: name, staffId: name));
    }
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        backendProvider.overrideWithValue(backend),
        activeCanteenProvider.overrideWithValue('test'),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: MaterialApp(
        localizationsDelegates: AppText.localizationsDelegates,
        supportedLocales: AppText.supportedLocales,
        theme: buildTiffinTheme(TiffinThemeId.defaultTheme, Brightness.light),
        home: const MembersScreen(),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.print_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(QrPrintScreen), findsOneWidget);
    final text = AppText.of(tester.element(find.byType(QrPrintScreen)));
    await tester.enterText(find.byType(TextField), 'normal sima');
    await tester.pumpAndSettle();
    expect(find.text('Šima'), findsOneWidget);
    expect(find.text('Asha'), findsNothing);
    await tester.tap(find.text(text.qrPrintSelectAllShown(1)));
    await tester.tap(find.text(text.qrPrintTabLayout));
    await tester.pumpAndSettle();
    final blue = find.byTooltip('Blue').last;
    await tester.drag(find.byType(ListView).last, const Offset(0, -800));
    await tester.pumpAndSettle();
    await tester.ensureVisible(blue);
    await tester.pumpAndSettle();
    await tester.tap(blue);
    await tester.pumpAndSettle();
    await tester.tap(find.text(text.qrPrintPreviewButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final preview =
        tester.widget<QrPrintPreviewScreen>(find.byType(QrPrintPreviewScreen));
    expect(preview.cards.single.categoryName, 'Staff · Normal');
    expect(preview.cards.single.color, CategoryColor.blue.color);
  });
}
