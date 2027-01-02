import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../../core/widgets/patterned_bar.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../../transactions/presentation/widgets/category_icon_helper.dart';
import '../../domain/entities/budget_entity.dart';
import '../../domain/usecases/budget_math.dart';
import '../providers/budget_providers.dart';
import 'budget_form_screen.dart';

enum _TransactionSort { newest, oldest, highest, lowest }

class _PortionEntry {
  const _PortionEntry({
    required this.tx,
    required this.portion,
  });

  final TransactionEntity tx;
  final int portion;

  bool get isSplitPortion => tx.splits.isNotEmpty && portion != tx.amount;
}

class BudgetDetailScreen extends ConsumerStatefulWidget {
  const BudgetDetailScreen({
    super.key,
    required this.budgetId,
  });

  final int budgetId;

  @override
  ConsumerState<BudgetDetailScreen> createState() => _BudgetDetailScreenState();
}

class _BudgetDetailScreenState extends ConsumerState<BudgetDetailScreen> {
  _TransactionSort _sort = _TransactionSort.newest;
  int _periodOffset = 0;

  List<_PortionEntry> _applySort(List<_PortionEntry> source) {
    final sorted = List<_PortionEntry>.from(source);
    sorted.sort((a, b) {
      switch (_sort) {
        case _TransactionSort.newest:
          return b.tx.occurredAt.compareTo(a.tx.occurredAt);
        case _TransactionSort.oldest:
          return a.tx.occurredAt.compareTo(b.tx.occurredAt);
        case _TransactionSort.highest:
          return b.portion.compareTo(a.portion);
        case _TransactionSort.lowest:
          return a.portion.compareTo(b.portion);
      }
    });
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final profile = ref.watch(userProfileProvider);
    final s = AppStrings.of(profile.language);
    final monthFormat = DateFormat('MMMM yyyy', profile.language.localeCode);
    final dateFormat = DateFormat('d MMM yyyy', profile.language.localeCode);
    final shortDateFormat = DateFormat('d MMM', profile.language.localeCode);
    final isEn = profile.language.isEnglish;
    final outdoorMode = profile.outdoorContrastMode;
    final itemAsync = ref.watch(
      budgetDetailProgressProvider(
        budgetId: widget.budgetId,
        periodOffset: _periodOffset,
      ),
    );
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    final item = itemAsync.asData?.value;

    final subtitleLabel = () {
      if (item == null) return s.budgetDetailTitle;
      final b = item.budget;
      final w = item.window;
      if (b.periodKind == BudgetPeriodKind.daily) {
        return dateFormat.format(w.isEmpty ? w.start : w.effectiveStart);
      }
      if (b.periodKind == BudgetPeriodKind.weekly ||
          b.periodKind == BudgetPeriodKind.customDays ||
          b.isRange) {
        if (w.isEmpty) {
          final rawEnd = DateTime(w.end.year, w.end.month, w.end.day - 1);
          return '${shortDateFormat.format(w.start)} – ${dateFormat.format(rawEnd)}';
        }
        return '${shortDateFormat.format(w.effectiveStart)} – ${dateFormat.format(w.inclusiveEnd)}';
      }
      if (b.periodKind == BudgetPeriodKind.yearly) {
        return '${w.start.year}';
      }
      return monthFormat.format(w.start);
    }();

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: item?.budget.title ?? s.budgetDetailTitle,
            subtitle: subtitleLabel,
            leading: MihuuIconButton(
              icon: LucideIcons.arrowLeft,
              tooltip: s.back,
              onPressed: () => context.pop(),
            ),
          ),
          if (item != null && !item.budget.isRange)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: BoxDecoration(
                  color: ds.cardBackground,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: ds.cardBorder.withValues(alpha: 0.72),
                    width: ds.borderWidth,
                  ),
                ),
                child: Row(
                  children: [
                    MihuuIconButton(
                      tooltip: isEn ? 'Previous period' : 'Periode sebelumnya',
                      icon: LucideIcons.chevronLeft,
                      size: 32,
                      iconSize: 18,
                      bordered: false,
                      backgroundColor: Colors.transparent,
                      onPressed: () => setState(() => _periodOffset--),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          subtitleLabel,
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    MihuuIconButton(
                      tooltip: isEn ? 'Next period' : 'Periode berikutnya',
                      icon: LucideIcons.chevronRight,
                      size: 32,
                      iconSize: 18,
                      bordered: false,
                      backgroundColor: Colors.transparent,
                      onPressed: _periodOffset >= 0
                          ? null
                          : () => setState(() => _periodOffset++),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: itemAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (_, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    s.budgetDetailLoadError,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              data: (_) {
                if (item == null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            s.budgetDetailNotFound,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 16),
                          MihuuButton(
                            label: s.back,
                            variant: MihuuButtonVariant.soft,
                            onPressed: () => context.pop(),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final transactionsAsync = item.window.isEmpty
                    ? const AsyncData<List<TransactionEntity>>([])
                    : ref.watch(
                        transactionsInRangeProvider(
                          start: item.window.effectiveStart,
                          end: item.window.effectiveEnd,
                        ),
                      );

                return transactionsAsync.when(
                  loading: () => const Center(child: MihuuLoader()),
                  error: (_, _) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        s.budgetTxLoadError,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  data: (allTransactions) {
                    final budgetCatIds = item.budget.categoryIds;
                    final entries = <_PortionEntry>[];
                    for (final tx in allTransactions) {
                      if (tx.type != TransactionKind.expense) continue;
                      if (!isTransactionInWindow(
                        tx,
                        item.window.effectiveStart,
                        item.window.effectiveEnd,
                      )) {
                        continue;
                      }
                      final portion =
                          computeTransactionExpensePortion(tx, budgetCatIds);
                      if (portion > 0) {
                        entries.add(_PortionEntry(tx: tx, portion: portion));
                      }
                    }
                    final filtered = _applySort(entries);

                    final totalCount = entries.length;
                    final avgAmount = totalCount == 0
                        ? 0
                        : (item.spentAmount + totalCount ~/ 2) ~/ totalCount;
                    int maxAmount = 0;
                    int minAmount = 0;
                    if (totalCount > 0) {
                      maxAmount = entries.first.portion;
                      minAmount = entries.first.portion;
                      for (final entry in entries) {
                        if (entry.portion > maxAmount) maxAmount = entry.portion;
                        if (entry.portion < minAmount) minAmount = entry.portion;
                      }
                    }

                    return ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      children: [
                        _UsageOverviewCard(
                          item: item,
                          outdoorMode: outdoorMode,
                          strings: s,
                        ),
                        const SizedBox(height: 12),
                        _StatsGrid(
                          count: totalCount,
                          averageAmount: avgAmount,
                          maxAmount: maxAmount,
                          minAmount: minAmount,
                          strings: s,
                        ),
                        const SizedBox(height: 16),
                        _FilterPanel(
                          sort: _sort,
                          strings: s,
                          onSortChanged: (value) {
                            setState(() => _sort = value);
                          },
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              s.budgetCategoryTransactions,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.onSurface.withValues(
                                  alpha: 0.06,
                                ),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                s.budgetTxCountBadge(filtered.length),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (filtered.isEmpty)
                          MihuuSurfaceCard(
                            margin: EdgeInsets.zero,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 28,
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  LucideIcons.searchX,
                                  size: 28,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  entries.isEmpty
                                      ? s.budgetTxEmpty
                                      : s.budgetTxNoMatchFilter,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          MihuuSurfaceCard(
                            margin: EdgeInsets.zero,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: Column(
                              children: [
                                for (var i = 0; i < filtered.length; i++) ...[
                                  _TransactionListTile(
                                    tx: filtered[i].tx,
                                    displayAmount: filtered[i].portion,
                                    splitNote: filtered[i].isSplitPortion
                                        ? s.budgetSplitPortionOf(
                                            CurrencyFormatter.format(
                                              filtered[i].tx.amount,
                                            ),
                                          )
                                        : null,
                                    dateLabel: dateFormat.format(
                                      filtered[i].tx.occurredAt,
                                    ),
                                    accentColor: ds.expenseColor,
                                  ),
                                  if (i < filtered.length - 1)
                                    Divider(
                                      height: 1,
                                      color: ds.cardBorder.withValues(
                                        alpha: 0.45,
                                      ),
                                    ),
                                ],
                              ],
                            ),
                          ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          if (item != null)
            _StickyActionBar(
              bottomInset: bottomInset,
              strings: s,
              isActive: item.budget.isActive,
              isEn: isEn,
              onDelete: () => _confirmDelete(context, item.budget, s),
              onToggleActive: () async {
                final repo = ref.read(budgetRepositoryProvider);
                final next = !item.budget.isActive;
                await repo.setBudgetActive(id: item.budget.id, isActive: next);
                if (!context.mounted) return;
                showMihuuToast(
                  context,
                  next
                      ? (isEn ? 'Budget resumed.' : 'Budget diaktifkan lagi.')
                      : (isEn ? 'Budget paused.' : 'Budget dijeda.'),
                );
              },
              onEdit: () => context.push(
                '/budget-form',
                extra: BudgetFormRouteArgs(
                  existing: item.budget,
                ),
              ),
              onBack: () => context.pop(),
            ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    BudgetEntity budget,
    AppStrings s,
  ) async {
    final confirmed = await showMihuuConfirmDialog(
      context,
      title: s.budgetDeleteConfirmTitle,
      message: s.budgetDeleteConfirmMessage(budget.title),
    );
    if (!confirmed || !context.mounted) return;

    final repo = ref.read(budgetRepositoryProvider);
    await repo.deleteBudget(budget.id);

    if (!context.mounted) return;
    showMihuuToast(context, s.budgetDeletedToast(budget.title));
    context.pop();
  }
}

class _StickyActionBar extends StatelessWidget {
  const _StickyActionBar({
    required this.bottomInset,
    required this.strings,
    required this.isActive,
    required this.isEn,
    required this.onDelete,
    required this.onToggleActive,
    required this.onEdit,
    required this.onBack,
  });

  final double bottomInset;
  final AppStrings strings;
  final bool isActive;
  final bool isEn;
  final VoidCallback onDelete;
  final VoidCallback onToggleActive;
  final VoidCallback onEdit;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final ds = MihuuDesignSystem.of(context);
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, bottomInset > 0 ? bottomInset + 8 : 16),
      decoration: BoxDecoration(
        color: ds.cardBackground,
        border: Border(
          top: BorderSide(
            color: ds.cardBorder.withValues(alpha: 0.7),
            width: ds.borderWidth,
          ),
        ),
      ),
      child: Row(
        children: [
          Tooltip(
            message: strings.budgetDeleteTooltip,
            child: SizedBox(
              width: 46,
              height: 46,
              child: Material(
                color: ds.expenseColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: onDelete,
                  child: Icon(
                    LucideIcons.trash2,
                    size: 18,
                    color: ds.expenseColor,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Tooltip(
            message: isActive
                ? (isEn ? 'Pause budget' : 'Jeda budget')
                : (isEn ? 'Resume budget' : 'Aktifkan budget'),
            child: SizedBox(
              width: 46,
              height: 46,
              child: Material(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: onToggleActive,
                  child: Icon(
                    isActive ? LucideIcons.pause : LucideIcons.play,
                    size: 18,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: MihuuButton(
              label: strings.budgetEditShort,
              icon: LucideIcons.pencil,
              height: 46,
              expand: true,
              onPressed: onEdit,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: MihuuButton(
              label: strings.back,
              icon: LucideIcons.arrowLeft,
              variant: MihuuButtonVariant.soft,
              height: 46,
              expand: true,
              onPressed: onBack,
            ),
          ),
        ],
      ),
    );
  }
}

class _UsageOverviewCard extends StatelessWidget {
  const _UsageOverviewCard({
    required this.item,
    required this.outdoorMode,
    required this.strings,
  });

  final BudgetProgressItem item;
  final bool outdoorMode;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final budget = item.budget;
    final fallbackColor = budget.categories.isNotEmpty
        ? budget.categories.first.colorHex
        : theme.colorScheme.primary.toARGB32();
    final budgetColor = Color(budget.colorHex ?? fallbackColor);
    final isOver = item.isOverBudget;
    final barColor = isOver
        ? ds.expenseColor
        : (item.usagePercent >= 80
            ? ds.expenseColor.withValues(alpha: 0.78)
            : budgetColor);
    final factor = (item.usagePercent.clamp(0, 100)) / 100.0;

    return MihuuSurfaceCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: budgetColor.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  categoryIconFromKey(budget.iconKey),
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
                      strings.budgetUsage,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      CurrencyFormatter.format(item.spentAmount),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: isOver ? ds.expenseColor : null,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: (isOver ? ds.expenseColor : theme.colorScheme.primary)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${item.usagePercent}%',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: isOver ? ds.expenseColor : theme.colorScheme.primary,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: outdoorMode ? 12 : 10,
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
                child: _SummaryMetric(
                  label: strings.budgetLimitFullLabel,
                  value: CurrencyFormatter.format(item.budget.limitAmount),
                ),
              ),
              Expanded(
                child: _SummaryMetric(
                  label: isOver
                      ? strings.budgetExceededLabel
                      : strings.budgetRemainingLabel,
                  value: CurrencyFormatter.format(item.remainingAmount.abs()),
                  valueColor: isOver ? ds.expenseColor : ds.incomeColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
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

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({
    required this.count,
    required this.averageAmount,
    required this.maxAmount,
    required this.minAmount,
    required this.strings,
  });

  final int count;
  final int averageAmount;
  final int maxAmount;
  final int minAmount;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: strings.budgetTxCount,
                value: '${count}x',
                icon: LucideIcons.receipt,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                label: strings.budgetTxAverage,
                value: CurrencyFormatter.format(averageAmount),
                icon: LucideIcons.trendingUp,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: strings.budgetLargest,
                value: CurrencyFormatter.format(maxAmount),
                icon: LucideIcons.arrowUpRight,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                label: strings.budgetSmallest,
                value: CurrencyFormatter.format(minAmount),
                icon: LucideIcons.arrowDownRight,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MihuuSurfaceCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 14,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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

class _FilterPanel extends StatelessWidget {
  const _FilterPanel({
    required this.sort,
    required this.strings,
    required this.onSortChanged,
  });

  final _TransactionSort sort;
  final AppStrings strings;
  final ValueChanged<_TransactionSort> onSortChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return MihuuSurfaceCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.budgetSortLabel,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChip(
                  label: strings.budgetSortNewest,
                  selected: sort == _TransactionSort.newest,
                  onTap: () => onSortChanged(_TransactionSort.newest),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: strings.budgetSortOldest,
                  selected: sort == _TransactionSort.oldest,
                  onTap: () => onSortChanged(_TransactionSort.oldest),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: strings.budgetLargest,
                  selected: sort == _TransactionSort.highest,
                  onTap: () => onSortChanged(_TransactionSort.highest),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: strings.budgetSmallest,
                  selected: sort == _TransactionSort.lowest,
                  onTap: () => onSortChanged(_TransactionSort.lowest),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.primary.withValues(alpha: 0.14)
              : theme.colorScheme.onSurface.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? theme.colorScheme.primary.withValues(alpha: 0.65)
                : ds.cardBorder.withValues(alpha: 0.55),
            width: ds.borderWidth,
          ),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _TransactionListTile extends StatelessWidget {
  const _TransactionListTile({
    required this.tx,
    required this.displayAmount,
    required this.dateLabel,
    required this.accentColor,
    this.splitNote,
  });

  final TransactionEntity tx;
  final int displayAmount;
  final String dateLabel;
  final Color accentColor;
  final String? splitNote;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final note = tx.note?.trim();
    final parts = <String>[
      dateLabel,
      ?splitNote,
      if (note != null && note.isNotEmpty) note,
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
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
                const SizedBox(height: 2),
                Text(
                  parts.join(' • '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '-${CurrencyFormatter.format(displayAmount)}',
            style: theme.textTheme.labelMedium?.copyWith(
              color: accentColor,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
