import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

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
import '../providers/budget_color_provider.dart';
import '../providers/budget_providers.dart';
import 'budget_form_screen.dart';

enum _TransactionSort { newest, oldest, highest, lowest }

class BudgetDetailScreen extends ConsumerStatefulWidget {
  const BudgetDetailScreen({
    super.key,
    required this.categoryId,
    required this.year,
    required this.month,
  });

  final int categoryId;
  final int year;
  final int month;

  @override
  ConsumerState<BudgetDetailScreen> createState() => _BudgetDetailScreenState();
}

class _BudgetDetailScreenState extends ConsumerState<BudgetDetailScreen> {
  static final _monthFormat = DateFormat('MMMM yyyy', 'id_ID');
  static final _dateFormat = DateFormat('d MMM yyyy', 'id_ID');

  _TransactionSort _sort = _TransactionSort.newest;

  List<TransactionEntity> _applyFilters(List<TransactionEntity> source) {
    final filtered = source.where((tx) {
      return tx.type == TransactionKind.expense &&
          tx.categoryId == widget.categoryId;
    }).toList(growable: false);

    filtered.sort((a, b) {
      switch (_sort) {
        case _TransactionSort.newest:
          return b.occurredAt.compareTo(a.occurredAt);
        case _TransactionSort.oldest:
          return a.occurredAt.compareTo(b.occurredAt);
        case _TransactionSort.highest:
          return b.amount.compareTo(a.amount);
        case _TransactionSort.lowest:
          return a.amount.compareTo(b.amount);
      }
    });

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final outdoorMode = ref.watch(
      userProfileProvider.select((s) => s.outdoorContrastMode),
    );
    final colorOverride = ref.watch(
      budgetColorProvider.select((m) => m[widget.categoryId]),
    );
    final summaryAsync = ref.watch(
      monthlyBudgetSummaryProvider(year: widget.year, month: widget.month),
    );
    final transactionsAsync = ref.watch(
      monthlyTransactionsProvider(year: widget.year, month: widget.month),
    );
    final monthLabel = _monthFormat.format(DateTime(widget.year, widget.month));
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    final item = summaryAsync.whenOrNull(
      data: (summary) {
        for (final entry in summary.items) {
          if (entry.budget.category.id == widget.categoryId) {
            return entry;
          }
        }
        return null;
      },
    );

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: item?.budget.category.name ?? 'Detail Budget',
            subtitle: monthLabel,
            leading: MihuuIconButton(
              icon: LucideIcons.arrowLeft,
              tooltip: 'Kembali',
              onPressed: () => context.pop(),
            ),
          ),
          Expanded(
            child: summaryAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (_, _) => const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Maaf, detail budget belum bisa dimuat. Coba lagi nanti ya.',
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
                            'Budget untuk kategori ini tidak ditemukan.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 16),
                          MihuuButton(
                            label: 'Kembali',
                            variant: MihuuButtonVariant.soft,
                            onPressed: () => context.pop(),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return transactionsAsync.when(
                  loading: () => const Center(child: MihuuLoader()),
                  error: (_, _) => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Riwayat transaksi belum bisa dimuat.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  data: (allTransactions) {
                    final categoryAll = allTransactions
                        .where(
                          (t) =>
                              t.type == TransactionKind.expense &&
                              t.categoryId == widget.categoryId,
                        )
                        .toList(growable: false);
                    final filtered = _applyFilters(allTransactions);

                    final totalCount = categoryAll.length;
                    final avgAmount = totalCount == 0
                        ? 0
                        : (item.spentAmount / totalCount).round();
                    int maxAmount = 0;
                    int minAmount = 0;
                    if (totalCount > 0) {
                      maxAmount = categoryAll.first.amount;
                      minAmount = categoryAll.first.amount;
                      for (final tx in categoryAll) {
                        if (tx.amount > maxAmount) maxAmount = tx.amount;
                        if (tx.amount < minAmount) minAmount = tx.amount;
                      }
                    }

                    return ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      children: [
                        _UsageOverviewCard(
                          item: item,
                          outdoorMode: outdoorMode,
                          colorOverride: colorOverride,
                        ),
                        const SizedBox(height: 12),
                        _StatsGrid(
                          count: totalCount,
                          averageAmount: avgAmount,
                          maxAmount: maxAmount,
                          minAmount: minAmount,
                        ),
                        const SizedBox(height: 16),
                        _FilterPanel(
                          sort: _sort,
                          onSortChanged: (value) {
                            setState(() => _sort = value);
                          },
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Transaksi Kategori',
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
                                '${filtered.length} transaksi',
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
                                  categoryAll.isEmpty
                                      ? 'Belum ada pengeluaran di kategori ini bulan ini.'
                                      : 'Tidak ada transaksi yang cocok dengan filter.',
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
                                    tx: filtered[i],
                                    dateLabel: _dateFormat.format(
                                      filtered[i].occurredAt,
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
              onDelete: () => _confirmDelete(context, item.budget),
              onEdit: () => context.push(
                '/budget-form',
                extra: BudgetFormRouteArgs(
                  year: widget.year,
                  month: widget.month,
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
  ) async {
    final confirmed = await showMihuuConfirmDialog(
      context,
      title: 'Hapus budget?',
      message: 'Batas budget untuk "${budget.category.name}" akan dihapus.',
    );
    if (!confirmed || !context.mounted) return;

    final repo = ref.read(budgetRepositoryProvider);
    await repo.deleteBudget(budget.id);

    if (!context.mounted) return;
    showMihuuToast(context, 'Budget "${budget.category.name}" dihapus.');
    context.pop();
  }
}

class _StickyActionBar extends StatelessWidget {
  const _StickyActionBar({
    required this.bottomInset,
    required this.onDelete,
    required this.onEdit,
    required this.onBack,
  });

  final double bottomInset;
  final VoidCallback onDelete;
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
          Expanded(
            flex: 20,
            child: Tooltip(
              message: 'Hapus Budget',
              child: SizedBox(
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
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 40,
            child: MihuuButton(
              label: 'Edit',
              icon: LucideIcons.pencil,
              height: 46,
              expand: true,
              onPressed: onEdit,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 40,
            child: MihuuButton(
              label: 'Kembali',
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
    this.colorOverride,
  });

  final BudgetProgressItem item;
  final bool outdoorMode;
  final int? colorOverride;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final category = item.budget.category;
    final categoryColor = Color(colorOverride ?? category.colorHex);
    final isOver = item.isOverBudget;
    final barColor = isOver
        ? ds.expenseColor
        : (item.usagePercent >= 80
            ? ds.expenseColor.withValues(alpha: 0.78)
            : categoryColor);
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
                      'Pemakaian Budget',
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
                  label: 'Batas Budget',
                  value: CurrencyFormatter.format(item.budget.limitAmount),
                ),
              ),
              Expanded(
                child: _SummaryMetric(
                  label: isOver ? 'Melebihi' : 'Sisa Budget',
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
  });

  final int count;
  final int averageAmount;
  final int maxAmount;
  final int minAmount;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Jumlah Transaksi',
                value: '${count}x',
                icon: LucideIcons.receipt,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                label: 'Rata-rata',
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
                label: 'Terbesar',
                value: CurrencyFormatter.format(maxAmount),
                icon: LucideIcons.arrowUpRight,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                label: 'Terkecil',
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
    required this.onSortChanged,
  });

  final _TransactionSort sort;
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
            'Urutkan',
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
                  label: 'Terbaru',
                  selected: sort == _TransactionSort.newest,
                  onTap: () => onSortChanged(_TransactionSort.newest),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Terlama',
                  selected: sort == _TransactionSort.oldest,
                  onTap: () => onSortChanged(_TransactionSort.oldest),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Terbesar',
                  selected: sort == _TransactionSort.highest,
                  onTap: () => onSortChanged(_TransactionSort.highest),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Terkecil',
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
    required this.dateLabel,
    required this.accentColor,
  });

  final TransactionEntity tx;
  final String dateLabel;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final note = tx.note?.trim();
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
                  note != null && note.isNotEmpty
                      ? '$dateLabel • $note'
                      : dateLabel,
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
            '-${CurrencyFormatter.format(tx.amount)}',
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
