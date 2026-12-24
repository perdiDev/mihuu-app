import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../../core/widgets/patterned_bar.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../../transactions/presentation/widgets/category_icon_helper.dart';
import '../../domain/entities/budget_entity.dart';
import '../providers/budget_color_provider.dart';
import '../screens/budget_form_screen.dart';

Future<void> showBudgetDetailSheet(
  BuildContext context, {
  required BudgetProgressItem item,
  required int year,
  required int month,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _BudgetDetailSheet(
      item: item,
      year: year,
      month: month,
    ),
  );
}

class _BudgetDetailSheet extends ConsumerWidget {
  const _BudgetDetailSheet({
    required this.item,
    required this.year,
    required this.month,
  });

  final BudgetProgressItem item;
  final int year;
  final int month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final profile = ref.watch(userProfileProvider);
    final s = AppStrings.of(profile.language);
    final monthFormat = DateFormat('MMMM yyyy', profile.language.localeCode);
    final dateFormat = DateFormat('d MMM', profile.language.localeCode);
    final outdoorMode = profile.outdoorContrastMode;
    final transactionsAsync = ref.watch(
      monthlyTransactionsProvider(year: year, month: month),
    );

    final category = item.budget.category;
    final colorOverride = ref.watch(
      budgetColorProvider.select((m) => m[category.id]),
    );
    final categoryColor = Color(colorOverride ?? category.colorHex);
    final isOver = item.isOverBudget;
    final barColor = isOver
        ? ds.expenseColor
        : (item.usagePercent >= 80
            ? ds.expenseColor.withValues(alpha: 0.78)
            : categoryColor);
    final factor = (item.usagePercent.clamp(0, 100)) / 100.0;
    final monthLabel = monthFormat.format(DateTime(year, month));

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      decoration: BoxDecoration(
        color: ds.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(
          color: ds.cardBorder.withValues(alpha: 0.7),
          width: 1,
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: categoryColor.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    categoryIconFromKey(category.iconKey),
                    size: 22,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      Text(
                        monthLabel,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                MihuuIconButton(
                  icon: LucideIcons.x,
                  tooltip: s.close,
                  size: 36,
                  iconSize: 18,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.035),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: ds.cardBorder.withValues(alpha: 0.55),
                  width: ds.borderWidth,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        s.budgetUsage,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: (isOver
                                  ? ds.expenseColor
                                  : theme.colorScheme.primary)
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${item.usagePercent}%',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isOver
                                ? ds.expenseColor
                                : theme.colorScheme.primary,
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      height: outdoorMode ? 12 : 9,
                      width: double.infinity,
                      color: theme.colorScheme.onSurface.withValues(
                        alpha: outdoorMode ? 0.16 : 0.08,
                      ),
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: factor,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ColoredBox(color: barColor),
                            DiagonalHatchOverlay(enabled: outdoorMode),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _StatColumn(
                          label: s.budgetSpent,
                          value: CurrencyFormatter.format(item.spentAmount),
                          valueColor: isOver ? ds.expenseColor : null,
                        ),
                      ),
                      Expanded(
                        child: _StatColumn(
                          label: s.budgetLimitLabel,
                          value: CurrencyFormatter.format(
                            item.budget.limitAmount,
                          ),
                        ),
                      ),
                      Expanded(
                        child: _StatColumn(
                          label: isOver ? s.budgetOverLabel : s.budgetLeftLabel,
                          value: CurrencyFormatter.format(
                            item.remainingAmount.abs(),
                          ),
                          valueColor:
                              isOver ? ds.expenseColor : ds.incomeColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            transactionsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: MihuuLoader(size: 20)),
              ),
              error: (_, _) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  s.budgetTxLoadError,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: ds.expenseColor,
                  ),
                ),
              ),
              data: (allTransactions) {
                final categoryTx = allTransactions
                    .where(
                      (t) =>
                          t.type == TransactionKind.expense &&
                          t.categoryId == category.id,
                    )
                    .toList(growable: false);
                final avgAmount = categoryTx.isEmpty
                    ? 0
                    : (item.spentAmount / categoryTx.length).round();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _MiniMetricTile(
                            label: s.budgetTxCount,
                            value: '${categoryTx.length}x',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _MiniMetricTile(
                            label: s.budgetTxAverage,
                            value: CurrencyFormatter.format(avgAmount),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      s.budgetTxThisMonth,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (categoryTx.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          s.budgetTxEmpty,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    else
                      ...categoryTx.take(5).map(
                            (tx) => _TransactionRow(
                              tx: tx,
                              dateLabel: dateFormat.format(tx.occurredAt),
                            ),
                          ),
                  ],
                );
              },
            ),
            const SizedBox(height: 22),
            MihuuButton(
              label: s.editBudget,
              icon: LucideIcons.pencil,
              expand: true,
              onPressed: () {
                Navigator.of(context).pop();
                context.push(
                  '/budget-form',
                  extra: BudgetFormRouteArgs(
                    year: year,
                    month: month,
                    existing: item.budget,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: valueColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _MiniMetricTile extends StatelessWidget {
  const _MiniMetricTile({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.onSurface.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: ds.cardBorder.withValues(alpha: 0.5),
          width: ds.borderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({
    required this.tx,
    required this.dateLabel,
  });

  final TransactionEntity tx;
  final String dateLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  dateLabel,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '-${CurrencyFormatter.format(tx.amount)}',
            style: theme.textTheme.labelMedium?.copyWith(
              color: ds.expenseColor,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
