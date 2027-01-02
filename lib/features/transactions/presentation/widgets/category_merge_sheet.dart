import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../providers/transaction_providers.dart';
import 'category_icon_helper.dart';

Future<void> showCategoryMergeSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _CategoryMergeSheet(),
  );
}

class _CategoryMergeSheet extends ConsumerStatefulWidget {
  const _CategoryMergeSheet();

  @override
  ConsumerState<_CategoryMergeSheet> createState() =>
      _CategoryMergeSheetState();
}

class _CategoryMergeSheetState extends ConsumerState<_CategoryMergeSheet> {
  TransactionKind _type = TransactionKind.expense;
  int? _sourceId;
  int? _targetId;
  bool _merging = false;

  Future<void> _confirmMerge(
    List<CategoryEntity> categories,
    AppStrings s,
  ) async {
    final source =
        categories.where((c) => c.id == _sourceId).firstOrNull;
    final target =
        categories.where((c) => c.id == _targetId).firstOrNull;
    if (source == null || target == null) return;
    if (source.id == target.id) {
      showMihuuToast(context, s.catMergeSameError);
      return;
    }

    final confirmed = await showMihuuConfirmDialog(
      context,
      title: s.catMergeConfirmTitle(source.name, target.name),
      message: s.catMergeConfirmMessage(source.name, target.name),
      confirmLabel: s.catMergeConfirmLabel,
    );
    if (!confirmed || !mounted) return;

    setState(() => _merging = true);
    try {
      final moved = await ref
          .read(transactionRepositoryProvider)
          .mergeCategories(
            sourceCategoryId: source.id,
            targetCategoryId: target.id,
          );
      if (!mounted) return;
      Navigator.of(context).pop();
      showMihuuToast(
        context,
        s.catMergeSuccess(moved, source.name, target.name),
      );
    } on TransactionFailure catch (e) {
      if (mounted) {
        setState(() => _merging = false);
        showMihuuToast(context, e.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final language = ref.watch(userProfileProvider.select((p) => p.language));
    final s = AppStrings.of(language);
    final categoriesAsync = ref.watch(categoriesByTypeProvider(_type));

    return Container(
      decoration: BoxDecoration(
        color: ds.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        18,
        20,
        24 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.catMergeTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              s.catMergeSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                MihuuChip(
                  label: s.filterExpense,
                  selected: _type == TransactionKind.expense,
                  onTap: () => setState(() {
                    _type = TransactionKind.expense;
                    _sourceId = null;
                    _targetId = null;
                  }),
                ),
                const SizedBox(width: 8),
                MihuuChip(
                  label: s.filterIncome,
                  selected: _type == TransactionKind.income,
                  onTap: () => setState(() {
                    _type = TransactionKind.income;
                    _sourceId = null;
                    _targetId = null;
                  }),
                ),
              ],
            ),
            const SizedBox(height: 16),
            categoriesAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: MihuuLoader()),
              ),
              error: (_, _) => Text(s.catMergeLoadError),
              data: (categories) {
                if (categories.length < 2) {
                  return Text(
                    s.catMergeNeedTwo,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      s.catMergeSourceLabel,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final cat in categories.where((c) => !c.isDefault))
                          MihuuChip(
                            label: cat.name,
                            icon: categoryIconFromKey(cat.iconKey),
                            selected: _sourceId == cat.id,
                            onTap: () => setState(() {
                              _sourceId = cat.id;
                              if (_targetId == cat.id) _targetId = null;
                            }),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      s.catMergeTargetLabel,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final cat in categories)
                          if (cat.id != _sourceId)
                            MihuuChip(
                              label: cat.name,
                              icon: categoryIconFromKey(cat.iconKey),
                              selected: _targetId == cat.id,
                              onTap: () =>
                                  setState(() => _targetId = cat.id),
                            ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    MihuuButton(
                      label: _merging ? s.catMergeMerging : s.catMergeNow,
                      icon: LucideIcons.merge,
                      expand: true,
                      height: 48,
                      onPressed: (_merging ||
                              _sourceId == null ||
                              _targetId == null)
                          ? null
                          : () => _confirmMerge(categories, s),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
