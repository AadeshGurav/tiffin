import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/list_search.dart';
import '../../shared_widgets/search_sort_list.dart';
import '../../../domain/menu.dart';
import '../../shared_widgets/nb_button.dart';
import '../../shared_widgets/nb_feedback.dart';
import '../../shared_widgets/nb_group.dart';
import '../../shared_widgets/nb_text_field.dart';
import '../../theme/category_palette.dart';
import 'category_color_picker.dart';
import '../../theme/tokens.dart';
import '../../../l10n/app_localizations.dart';

final _categoriesProvider = FutureProvider.autoDispose<List<MenuCategory>>(
    (ref) => ref.watch(backendProvider).listMenuCategories());

/// Editable menu category list (PRD §6.5) — not a fixed enum.
class MenuCategoriesScreen extends ConsumerWidget {
  const MenuCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final categories = ref.watch(_categoriesProvider);
    return Scaffold(
      appBar:
          AppBar(title: Text(AppText.of(context).menuCategoriesScreenTitle)),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: t.color.accent,
        foregroundColor: t.color.onAccent,
        icon: const Icon(Icons.add),
        label: Text(AppText.of(context).menuCategoriesScreenNew),
        onPressed: () => _form(context, ref, null),
      ),
      body: AsyncView<List<MenuCategory>>(
        value: categories,
        onRetry: () => ref.invalidate(_categoriesProvider),
        loadingLabel: AppText.of(context).menuCategoriesScreenLoading,
        empty: NbEmpty(
          icon: Icons.category_outlined,
          title: AppText.of(context).menuCategoriesScreenEmptyTitle,
          quips: EmptyQuips.categories(context),
          actionLabel: AppText.of(context).menuCategoriesScreenEmptyAction,
          onAction: () => _form(context, ref, null),
        ),
        builder: (all) => SearchSortList<MenuCategory>(
          items: all,
          searchLabel: AppText.of(context).memberPickerSearchLabel,
          searchFields: (c) => [c.name, c.description],
          sorts: [
            SortOption(AppText.of(context).searchSortNameAz,
                (a, b) => compareNames(a.name, b.name)),
            SortOption(AppText.of(context).searchSortNewest,
                (a, b) => b.createdAt.compareTo(a.createdAt)),
          ],
          builder: (context, list) => ListView.separated(
            itemCount: list.length,
            separatorBuilder: nbRowSeparator,
            itemBuilder: (_, i) {
              final c = list[i];
              return NbRow(
                onTap: () => _form(context, ref, c),
                child: Row(
                  children: [
                    if (c.color != null) ...[
                      Icon(Icons.circle, color: Color(c.color!), size: 20),
                      const SizedBox(width: NbSpace.sm),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.name, style: t.text.body),
                          if (c.description != null)
                            Text(c.description!, style: t.text.label),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: AppText.of(context).tooltipDelete,
                      onPressed: () async {
                        final ok = await runGuarded(
                          context,
                          () => ref
                              .read(backendProvider)
                              .deleteMenuCategory(c.id),
                          successMessage: AppText.of(context)
                              .menuCategoriesScreenDeleteSuccess,
                        );
                        if (ok) ref.invalidate(_categoriesProvider);
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _form(
      BuildContext context, WidgetRef ref, MenuCategory? existing) async {
    final t = context.tokens;
    final name = TextEditingController(text: existing?.name ?? '');
    final desc = TextEditingController(text: existing?.description ?? '');
    var color = CategoryColor.fromArgb(existing?.color);
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(
              existing == null
                  ? AppText.of(context).menuCategoriesScreenNewCategoryTitle
                  : existing.name,
              style: t.text.heading),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                NbTextField(
                    label: AppText.of(context).menuCategoriesScreenNameLabel,
                    controller: name),
                const SizedBox(height: NbSpace.sm),
                NbTextField(
                    label: AppText.of(context)
                        .menuCategoriesScreenDescriptionLabel,
                    controller: desc),
                const SizedBox(height: NbSpace.md),
                CategoryColorPicker(
                    selected: color,
                    onChanged: (c) => setState(() => color = c)),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(AppText.of(context).menuCategoriesScreenCancel)),
            NbButton(
                label: AppText.of(context).menuCategoriesScreenSave,
                onPressed: () => Navigator.pop(context, true)),
          ],
        ),
      ),
    );
    if (ok != true || !context.mounted) return;
    final saved = await runGuarded(context, () async {
      final backend = ref.read(backendProvider);
      final d = desc.text.trim().isEmpty ? null : desc.text.trim();
      if (existing == null) {
        await backend.createMenuCategory(name.text.trim(), d,
            color: color?.argb);
      } else {
        await backend.updateMenuCategory(existing.id,
            name: name.text.trim(), description: d, color: color?.argb);
      }
    }, successMessage: AppText.of(context).menuCategoriesScreenSaveSuccess);
    if (saved) ref.invalidate(_categoriesProvider);
  }
}
