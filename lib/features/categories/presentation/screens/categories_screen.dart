import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/presentation/widgets/category_icon_helper.dart';
import '../../domain/repositories/category_repository.dart';
import '../providers/category_providers.dart';
import '../widgets/category_form_sheet.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  TransactionKind _selectedType = TransactionKind.expense;

  Future<void> _confirmDelete(CategoryEntity category, AppStrings s) async {
    final confirmed = await showMihuuConfirmDialog(
      context,
      title: s.categoriesDeleteTitle(category.name),
      message: s.categoriesDeleteMessage,
      confirmLabel: s.categoriesDeleteConfirm,
    );
    if (!confirmed || !mounted) return;

    try {
      await ref.read(categoryRepositoryProvider).deleteCategory(category.id);
      if (!mounted) return;
      showMihuuToast(context, s.categoriesDeletedToast(category.name));
    } on CategoryFailure catch (e) {
      if (!mounted) return;
      showMihuuToast(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profile = ref.watch(userProfileProvider);
    final s = AppStrings.of(profile.language);
    final categoriesAsync =
        ref.watch(managedCategoriesByTypeProvider(_selectedType));

    return Scaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: s.categoriesScreenTitle,
            subtitle: s.categoriesScreenSubtitle,
            showBack: true,
            trailing: MihuuIconButton(
              icon: LucideIcons.plus,
              tooltip: s.categoriesAddTooltip,
              onPressed: () => showCategoryFormSheet(
                context,
                initialType: _selectedType,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
            child: Row(
              children: [
                MihuuChip(
                  label: s.categoriesExpenseTab,
                  selected: _selectedType == TransactionKind.expense,
                  onTap: () =>
                      setState(() => _selectedType = TransactionKind.expense),
                ),
                const SizedBox(width: 8),
                MihuuChip(
                  label: s.categoriesIncomeTab,
                  selected: _selectedType == TransactionKind.income,
                  onTap: () =>
                      setState(() => _selectedType = TransactionKind.income),
                ),
              ],
            ),
          ),
          Expanded(
            child: categoriesAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (_, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    s.categoriesLoadError,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              data: (categories) {
                if (categories.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            s.categoriesEmpty,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          MihuuButton(
                            label: s.categoriesAddButton,
                            icon: LucideIcons.plus,
                            onPressed: () => showCategoryFormSheet(
                              context,
                              initialType: _selectedType,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    6,
                    20,
                    28 + MediaQuery.viewPaddingOf(context).bottom,
                  ),
                  itemCount: categories.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return _CategoryTile(
                      category: category,
                      strings: s,
                      onEdit: () => showCategoryFormSheet(
                        context,
                        existing: category,
                      ),
                      onDelete: category.isDefault
                          ? null
                          : () => _confirmDelete(category, s),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.strings,
    required this.onEdit,
    this.onDelete,
  });

  final CategoryEntity category;
  final AppStrings strings;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final hasDescription =
        category.description != null && category.description!.trim().isNotEmpty;

    return MihuuPressable(
      onTap: onEdit,
      borderRadius: BorderRadius.circular(ds.cardRadius),
      child: MihuuSurfaceCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Color(category.colorHex).withValues(alpha: 0.28),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: Color(category.colorHex).withValues(alpha: 0.55),
                ),
              ),
              child: Icon(
                categoryIconFromKey(category.iconKey),
                size: 19,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          category.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (category.isDefault) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            strings.categoriesDefaultBadge,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasDescription
                        ? category.description!
                        : strings.categoriesTapToAddDesc,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            if (onDelete != null)
              MihuuIconButton(
                icon: LucideIcons.trash2,
                size: 34,
                iconSize: 16,
                tooltip: strings.categoriesDeleteTooltip,
                onPressed: onDelete,
              )
            else
              Icon(
                LucideIcons.pencil,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
          ],
        ),
      ),
    );
  }
}
