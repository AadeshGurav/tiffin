import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:intl/intl.dart';

import '../../../core/number_input.dart';
import '../../../app/providers.dart';
import '../../../core/meal_type.dart';
import '../../../core/time/meal_window.dart';
import '../../../domain/menu.dart';
import '../../../domain/settings.dart';
import '../../shared_widgets/nb_button.dart';
import '../../shared_widgets/nb_feedback.dart';
import '../../shared_widgets/nb_surface.dart';
import '../../shared_widgets/nb_text_field.dart';
import '../../theme/tokens.dart';
import 'menu_categories_screen.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/labels.dart';

final _settingsProvider = StreamProvider.autoDispose<SettingsSnapshot>(
    (ref) => ref.watch(backendProvider).watchSettings());

DateTime _today(SettingsSnapshot settings) =>
    _dateOnly(toLocal(DateTime.now(), settings.localTimezone));

final _monthProvider = StateProvider.autoDispose<DateTime>((ref) {
  final today = _today(ref.read(_settingsProvider).requireValue);
  return DateTime(today.year, today.month);
});

final _selectedDayProvider = StateProvider.autoDispose<DateTime>(
    (ref) => _today(ref.read(_settingsProvider).requireValue));

final _menuProvider = FutureProvider.autoDispose<List<MenuEntry>>((ref) {
  final month = ref.watch(_monthProvider);
  final end = DateTime(month.year, month.month + 1, 0);
  return ref.watch(backendProvider).listMenu(start: month, end: end);
});
final _categoriesProvider = FutureProvider.autoDispose<List<MenuCategory>>(
    (ref) => ref.watch(backendProvider).listMenuCategories());

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Menu planning (PRD §6.5) — an interactive month **calendar grid** (as the v1
/// build had): prev/next month, today highlighted, each day shows its logged
/// meals as tags at a glance. Tap a day to select it; the panel below lists
/// that day's entries and lets you add or delete. Restrained neobrutalism —
/// this is a dense data surface.
class MenuScreen extends ConsumerWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncView<SettingsSnapshot>(
      value: ref.watch(_settingsProvider),
      onRetry: () => ref.invalidate(_settingsProvider),
      builder: (settings) => _Calendar(settings),
    );
  }
}

class _Calendar extends ConsumerWidget {
  const _Calendar(this.settings);
  final SettingsSnapshot settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final month = ref.watch(_monthProvider);
    final selected = ref.watch(_selectedDayProvider);
    final entries = ref.watch(_menuProvider);
    final meals = settings.anytimeMeals;
    final today = _today(settings);

    void moveMonth(int delta) {
      final next = DateTime(month.year, month.month + delta);
      ref.read(_monthProvider.notifier).state = next;
      ref.read(_selectedDayProvider.notifier).state = next;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(AppText.of(context).menuScreenTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.category),
            tooltip: AppText.of(context).menuScreenManageCategoriesTooltip,
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const MenuCategoriesScreen())),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(44),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                tooltip: AppText.of(context).tooltipPreviousMonth,
                onPressed: () => moveMonth(-1),
              ),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(DateFormat.yMMMM().format(month),
                      style: t.text.label),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                tooltip: AppText.of(context).tooltipNextMonth,
                onPressed: () => moveMonth(1),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: t.color.accent,
        foregroundColor: t.color.onAccent,
        icon: const Icon(Icons.add),
        label: Text(AppText.of(context)
            .menuScreenAddFab(DateFormat('MMM d').format(selected))),
        onPressed: () => _addEntry(context, ref, selected),
      ),
      body: AsyncView<List<MenuEntry>>(
        value: entries,
        onRetry: () => ref.invalidate(_menuProvider),
        loadingLabel: AppText.of(context).menuScreenLoading,
        builder: (list) {
          final byDay = <int, List<MenuEntry>>{};
          for (final e in list) {
            if (e.date.year == month.year && e.date.month == month.month) {
              byDay.putIfAbsent(e.date.day, () => []).add(e);
            }
          }
          final dayEntries = list
              .where((e) => _sameDay(e.date, selected))
              .toList()
            ..sort((a, b) {
              final byMeal = _mealOrder(a.meal).compareTo(_mealOrder(b.meal));
              return byMeal != 0 ? byMeal : a.category.compareTo(b.category);
            });

          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              _MonthGrid(
                today: today,
                month: month,
                selected: selected,
                entryCountByDay: {
                  for (final d in byDay.keys) d: byDay[d]!.length
                },
                mealsByDay: {
                  for (final d in byDay.keys)
                    d: byDay[d]!.map((e) => e.meal).toSet()
                },
                onSelect: (day) =>
                    ref.read(_selectedDayProvider.notifier).state = day,
              ),
              const Divider(height: 0),
              _DayPanel(
                settings: settings,
                onSchedule: selected.isAfter(today)
                    ? () => _changeSchedule(context, ref, selected)
                    : null,
                day: selected,
                entries: dayEntries,
                catalogue: meals,
                onEdit: (e) => _editEntry(context, ref, e, meals),
                onDelete: (id) async {
                  final ok = await runGuarded(
                    context,
                    () => ref.read(backendProvider).deleteMenuEntry(id),
                    successMessage: AppText.of(context).menuScreenRemoved,
                  );
                  if (ok) ref.invalidate(_menuProvider);
                },
                onAdd: () => _addEntry(context, ref, selected),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _changeSchedule(
      BuildContext context, WidgetRef ref, DateTime day) async {
    final text = AppText.of(context);
    final current = settings.scheduleFor(day);
    final usual = MealSchedule.usualFor(day);
    var choice = current;
    final selected = await showDialog<MealSchedule>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          insetPadding: const EdgeInsets.all(NbSpace.md),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(text.menuTimedMeals, style: context.tokens.text.heading),
              Text(DateFormat.yMMMEd().format(day),
                  style: context.tokens.text.body),
            ],
          ),
          scrollable: true,
          content: RadioGroup<MealSchedule>(
            groupValue: choice,
            onChanged: (value) => setLocal(() => choice = value ?? choice),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final option in MealSchedule.values)
                  RadioListTile<MealSchedule>(
                    contentPadding: EdgeInsets.zero,
                    value: option,
                    title: Text(_label(text, option)),
                    subtitle: option == usual ? Text(text.menuUsual) : null,
                  ),
                Text(text.menuSyncSchedule),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(text.menuScreenCancel)),
            NbButton(
                label: text.menuScreenSave,
                onPressed: choice == current
                    ? null
                    : () => Navigator.pop(context, choice)),
          ],
        ),
      ),
    );
    if (selected == null || !context.mounted) return;
    await runGuarded(
      context,
      () => ref.read(backendProvider).setMealSchedule(day, selected),
      successMessage: text.menuScheduleSaved,
    );
  }

  Future<void> _addEntry(
      BuildContext context, WidgetRef ref, DateTime day) async {
    final t = context.tokens;
    final categories = [...await ref.read(_categoriesProvider.future)];
    final anytime = groupMeals(settings.anytimeMeals.where((m) => m.active));
    if (!context.mounted) return;
    final date = day;
    final text = AppText.of(context);
    final schedule = settings.scheduleFor(day);
    var meal = schedule.meals.last.wire;
    String? category = categories.isEmpty ? null : categories.first.name;
    final headcount = TextEditingController();
    final items = TextEditingController();
    String? error;

    List<String> parseItems() => items.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: Text(
              AppText.of(context)
                  .menuScreenAddFab(DateFormat('EEE, MMM d').format(date)),
              style: t.text.heading),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${text.menuTimedMeals} · ${_label(text, schedule)}'),
                DropdownButton<String>(
                  value: meal,
                  isExpanded: true,
                  items: [
                    for (final m in MealType.values)
                      DropdownMenuItem(
                          value: m.wire,
                          child: Text(AppText.of(context).mealLabel(m))),
                    // Anytime meals can be planned on any day (no Saturday
                    // rule); the group, when set, says which kind it is.
                    for (final m in anytime)
                      DropdownMenuItem(
                          value: m.id,
                          child: Text(m.group == null
                              ? m.name
                              : AppText.of(context)
                                  .mealWithGroup(m.group!, m.name))),
                  ],
                  onChanged: (m) => setLocal(() => meal = m ?? meal),
                ),
                if (_mismatch(schedule, meal))
                  Text(text.menuMealMismatch,
                      style: t.text.label.copyWith(color: t.color.reject)),
                const SizedBox(height: NbSpace.sm),
                Text(AppText.of(context).menuScreenCategoryLabel,
                    style: t.text.label),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButton<String>(
                        value: category,
                        isExpanded: true,
                        hint: Text(AppText.of(context).menuScreenPickOrAddHint),
                        items: [
                          for (final c in categories)
                            DropdownMenuItem(
                                value: c.name, child: Text(c.name)),
                        ],
                        onChanged: (v) => setLocal(() => category = v),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add),
                      tooltip: AppText.of(context).menuScreenNewCategoryTooltip,
                      onPressed: () async {
                        final name = await _promptCategoryName(dialogContext);
                        if (name == null || !dialogContext.mounted) return;
                        final created = await runGuarded(
                          dialogContext,
                          () async {
                            final c = await ref
                                .read(backendProvider)
                                .createMenuCategory(name, null);
                            categories
                              ..add(c)
                              ..sort((a, b) => a.name.compareTo(b.name));
                          },
                          successMessage:
                              AppText.of(context).menuScreenCategoryAdded,
                        );
                        if (created) {
                          ref.invalidate(_categoriesProvider);
                          setLocal(() => category = name);
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: NbSpace.sm),
                NbTextField(
                  label: AppText.of(context).menuScreenApproxPlatesLabel,
                  controller: headcount,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: NbSpace.sm),
                NbTextField(
                  label: AppText.of(context).menuScreenItemsLabel,
                  controller: items,
                  onChanged: (_) {
                    if (error != null) setLocal(() => error = null);
                  },
                ),
                if (error != null) ...[
                  const SizedBox(height: NbSpace.xs),
                  Text(error!,
                      style: t.text.label.copyWith(color: t.color.reject)),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(AppText.of(context).menuScreenCancel)),
            NbButton(
              label: AppText.of(context).menuScreenAddButton,
              onPressed: () {
                if (category == null) {
                  setLocal(() =>
                      error = AppText.of(context).menuScreenErrorPickCategory);
                  return;
                }
                if (parseItems().isEmpty) {
                  setLocal(
                      () => error = AppText.of(context).menuScreenErrorAddItem);
                  return;
                }
                Navigator.pop(context, true);
              },
            ),
          ],
        ),
      ),
    );
    if (ok != true || !context.mounted) return;
    final saved = await runGuarded(
      context,
      () => ref.read(backendProvider).addMenuEntry(MenuEntryDraft(
            date: date,
            meal: meal,
            category: category!,
            headcount: parseWholeNumber(headcount.text),
            items: parseItems(),
            createdBy: '',
          )),
      successMessage: AppText.of(context).menuScreenEntryAdded,
    );
    if (saved) ref.invalidate(_menuProvider);
  }

  Future<void> _editEntry(BuildContext context, WidgetRef ref, MenuEntry entry,
      List<AnytimeMeal> catalogue) async {
    final t = context.tokens;
    final headcount = TextEditingController(text: '${entry.headcount}');
    final items = TextEditingController(text: entry.items.join(', '));

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
            '${AppText.of(context).mealName(entry.meal, catalogue)} · ${entry.category}',
            style: t.text.heading),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NbTextField(
                label: AppText.of(context).menuScreenApproxPlatesLabel,
                controller: headcount,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: NbSpace.sm),
              NbTextField(
                  label: AppText.of(context).menuScreenItemsLabel,
                  controller: items),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(AppText.of(context).menuScreenCancel)),
          NbButton(
              label: AppText.of(context).menuScreenSave,
              onPressed: () => Navigator.pop(context, true)),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final saved = await runGuarded(
      context,
      () => ref.read(backendProvider).updateMenuEntry(
            entry.id,
            headcount: parseWholeNumber(headcount.text),
            items: items.text
                .split(',')
                .map((s) => s.trim())
                .where((s) => s.isNotEmpty)
                .toList(),
          ),
      successMessage: AppText.of(context).menuScreenEntryUpdated,
    );
    if (saved) ref.invalidate(_menuProvider);
  }

  Future<String?> _promptCategoryName(BuildContext context) {
    final t = context.tokens;
    final name = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppText.of(dialogContext).menuScreenNewCategoryTitle,
            style: t.text.heading),
        content: NbTextField(
            label: AppText.of(dialogContext).menuScreenNameLabel,
            controller: name,
            autofocus: true),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(AppText.of(dialogContext).menuScreenCancel)),
          NbButton(
            label: AppText.of(dialogContext).menuScreenCreateButton,
            onPressed: () {
              final v = name.text.trim();
              if (v.isNotEmpty) Navigator.pop(dialogContext, v);
            },
          ),
        ],
      ),
    );
  }
}

bool _mismatch(MealSchedule schedule, String meal) {
  final type = MealType.tryWire(meal);
  return type != null && !schedule.meals.contains(type);
}

String _label(AppText text, MealSchedule schedule) => switch (schedule) {
      MealSchedule.brunch => text.mealBrunch,
      MealSchedule.breakfastAndLunch => text.menuBreakfastLunch,
      MealSchedule.lunchOnly => text.menuLunchOnly,
      MealSchedule.breakfastOnly => text.menuBreakfastOnly,
    };

/// A colour + a letter per meal — never colour alone (PRD §14.3).
/// Resolved from the palette rather than a const map, so it follows the theme.
Color _mealColor(TiffinPalette c, String meal) =>
    switch (MealType.tryWire(meal)) {
      MealType.breakfast => c.warn,
      MealType.lunch => c.accent,
      MealType.brunch => c.accept,
      null => c.inkMuted, // anytime meals share one neutral mark
    };

/// Built-ins in their fixed order, anytime meals after them.
int _mealOrder(String meal) =>
    MealType.tryWire(meal)?.index ?? MealType.values.length;

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.today,
    required this.month,
    required this.selected,
    required this.entryCountByDay,
    required this.mealsByDay,
    required this.onSelect,
  });

  final DateTime today;
  final DateTime month;
  final DateTime selected;
  final Map<int, int> entryCountByDay;
  final Map<int, Set<String>> mealsByDay;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final firstOfMonth = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    // Monday-first grid. weekday: Mon=1..Sun=7.
    final leadingBlanks = firstOfMonth.weekday - 1;
    final cells = leadingBlanks + daysInMonth;
    final rows = (cells / 7).ceil();

    return Padding(
      padding: const EdgeInsets.all(NbSpace.sm),
      child: Column(
        children: [
          Row(
            children: [
              // Narrow weekday names in the chosen language. 1 Jan 2024 was a
              // Monday, so these seven dates give Mon..Sun.
              for (final d in [
                for (var i = 1; i <= 7; i++)
                  DateFormat.EEEEE().format(DateTime(2024, 1, i)),
              ])
                Expanded(
                  child: Center(
                    child: Text(d, style: t.text.label),
                  ),
                ),
            ],
          ),
          const SizedBox(height: NbSpace.xs),
          for (var r = 0; r < rows; r++)
            Row(
              children: [
                for (var c = 0; c < 7; c++)
                  Expanded(
                    child: _cell(t, r * 7 + c - leadingBlanks + 1, today),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _cell(TiffinTokens t, int day, DateTime today) {
    if (day < 1 || day > DateTime(month.year, month.month + 1, 0).day) {
      return const SizedBox.shrink();
    }
    final date = DateTime(month.year, month.month, day);
    final isSelected = _sameDay(date, selected);
    final isToday = _sameDay(date, today);
    final meals = mealsByDay[day] ?? const <String>{};
    final markers = [
      for (final m in MealType.values)
        if (meals.contains(m.wire)) m.wire,
      if (meals.any((m) => MealType.tryWire(m) == null)) '',
    ];
    final count = entryCountByDay[day] ?? 0;

    return SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Semantics(
          button: true,
          selected: isSelected,
          child: InkWell(
            onTap: () => onSelect(date),
            child: Container(
              decoration: BoxDecoration(
                color: isSelected ? t.color.ink : t.color.surface,
                border: Border.all(
                  color: isToday ? t.color.accent : t.color.ink,
                  width: isSelected || isToday
                      ? t.shape.borderBold
                      : t.shape.borderHair,
                ),
                boxShadow: isSelected ? t.shape.shadowRestrained : null,
              ),
              padding: const EdgeInsets.all(3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: FittedBox(
                      alignment: Alignment.topLeft,
                      fit: BoxFit.scaleDown,
                      child: Text('$day',
                          semanticsLabel: DateFormat.yMMMMEEEEd().format(date),
                          style: t.text.label.copyWith(
                              color:
                                  isSelected ? t.color.surface : t.color.ink)),
                    ),
                  ),
                  if (count > 0)
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final meal in markers)
                            Container(
                              width: 6,
                              height: 6,
                              margin: const EdgeInsets.only(right: 2),
                              color: _mealColor(t.color, meal),
                            ),
                          Text('$count',
                              style: t.text.label.copyWith(
                                  fontSize: 10,
                                  color: isSelected
                                      ? t.color.surface
                                      : t.color.ink)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DayPanel extends StatelessWidget {
  const _DayPanel({
    required this.day,
    required this.settings,
    required this.onSchedule,
    required this.entries,
    required this.catalogue,
    required this.onEdit,
    required this.onDelete,
    required this.onAdd,
  });

  final DateTime day;
  final SettingsSnapshot settings;
  final VoidCallback? onSchedule;
  final List<MenuEntry> entries;
  final List<AnytimeMeal> catalogue;
  final ValueChanged<MenuEntry> onEdit;
  final ValueChanged<String> onDelete;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = AppText.of(context);
    final schedule = settings.scheduleFor(day);
    final usual = MealSchedule.usualFor(day);
    return Padding(
      padding: const EdgeInsets.all(NbSpace.md),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(DateFormat.yMMMMEEEEd().format(day).toUpperCase(),
            style: t.text.heading),
        const SizedBox(height: NbSpace.sm),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(text.menuTimedMeals, style: t.text.label),
          subtitle: Text(_label(text, schedule), style: t.text.body),
          trailing: onSchedule == null
              ? null
              : IconButton(
                  tooltip: text.menuChangeSchedule,
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: onSchedule,
                ),
          onTap: onSchedule,
        ),
        if (usual != schedule)
          Text('${text.menuUsual} · ${_label(text, usual)}'),
        if (onSchedule == null) Text(text.errMealScheduleLocked),
        const SizedBox(height: NbSpace.sm),
        if (entries.isEmpty)
          NbSurface(
            background: t.color.surfaceMuted,
            child: Row(
              children: [
                Icon(Icons.restaurant_menu, color: t.color.ink),
                const SizedBox(width: NbSpace.sm),
                Expanded(
                  child: Text(AppText.of(context).menuScreenNothingPlanned,
                      style: t.text.body),
                ),
              ],
            ),
          )
        else
          for (final e in entries)
            Padding(
              padding: const EdgeInsets.only(bottom: NbSpace.sm),
              child: NbSurface(
                onTap: () => onEdit(e),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 40,
                      color: _mealColor(t.color, e.meal),
                    ),
                    const SizedBox(width: NbSpace.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              AppText.of(context).menuScreenDayEntrySummary(
                                  AppText.of(context)
                                      .mealName(e.meal, catalogue),
                                  e.category,
                                  e.headcount),
                              style: t.text.label),
                          Text(e.items.join(', '), style: t.text.body),
                          if (_mismatch(schedule, e.meal))
                            Text(text.menuMealMismatch,
                                style: t.text.label
                                    .copyWith(color: t.color.reject)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: AppText.of(context).tooltipDelete,
                      onPressed: () => onDelete(e.id),
                    ),
                  ],
                ),
              ),
            ),
        const SizedBox(height: NbSpace.sm),
        NbButton.secondary(
            label: AppText.of(context).menuScreenAddEntryForDay,
            onPressed: onAdd),
      ]),
    );
  }
}
