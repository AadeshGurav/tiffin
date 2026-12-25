import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../../../app/providers.dart';
import '../../../app/canteen_book.dart';
import '../../theme/category_palette.dart';
import '../../../core/print_layout.dart';

final _log = Logger('QrPrintSettings');

/// The paper/card layout last used for printing QR cards, remembered on this
/// device so the admin sets up their printer once.
class QrPrintSettingsController extends Notifier<PrintSettings> {
  static const _key = 'qr_print_settings';

  @override
  PrintSettings build() {
    final stored = ref.read(sharedPreferencesProvider).getString(_key);
    if (stored == null) return const PrintSettings();
    try {
      return PrintSettings.fromJson(jsonDecode(stored) as Map<String, dynamic>);
    } on FormatException catch (e) {
      // A corrupt value must not lock the screen: start from the defaults.
      _log.warning('ignoring unreadable saved print layout', e);
      return const PrintSettings();
    }
  }

  Future<void> save(PrintSettings settings) async {
    state = settings;
    await ref
        .read(sharedPreferencesProvider)
        .setString(_key, jsonEncode(settings.toJson()));
  }
}

final qrPrintSettingsProvider =
    NotifierProvider<QrPrintSettingsController, PrintSettings>(
        QrPrintSettingsController.new);

/// Unlike printer dimensions, the meaning of each colour belongs to one canteen.
class QrTypeColors extends Notifier<Map<String, CategoryColor>> {
  late String _key;

  @override
  Map<String, CategoryColor> build() {
    final code = ref.watch(activeCanteenProvider);
    if (code == null) return {};
    _key = 'qr_type_colors_$code';
    final prefs = ref.read(sharedPreferencesProvider);
    final colors = <String, CategoryColor>{};
    for (final type in ['student', 'staff']) {
      final color = CategoryColor.fromArgb(prefs.getInt('${_key}_$type'));
      if (color != null) colors[type] = color;
    }
    return colors;
  }

  Future<void> save(String type, CategoryColor? color) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final key = '${_key}_$type';
    if (color == null) {
      state = {...state}..remove(type);
      await prefs.remove(key);
    } else {
      state = {...state, type: color};
      await prefs.setInt(key, color.argb);
    }
  }
}

final qrTypeColorsProvider =
    NotifierProvider<QrTypeColors, Map<String, CategoryColor>>(
        QrTypeColors.new);
