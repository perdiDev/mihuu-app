import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';

/// 2x2 grid of integer-safe financial metrics for the active analytics period.
class KeyMetricsGrid extends StatelessWidget {
  const KeyMetricsGrid({
    super.key,
    required this.totalIncome,
    required this.totalExpense,
    required this.transactions,
    required this.periodStart,
    required this.periodEndInclusive,
    this.hideAmount = false,
  });

  final int totalIncome;
  final int totalExpense;
  final List<TransactionEntity> transactions;
  final DateTime periodStart;
  final DateTime periodEndInclusive;
  final bool hideAmount;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final startDay =
        DateTime(periodStart.year, periodStart.month, periodStart.day);
    final endDay = DateTime(
      periodEndInclusive.year,
      periodEndInclusive.month,
      periodEndInclusive.day,
    );
    final effectiveEnd = endDay.isAfter(today) ? today : endDay;
    final elapsedDays = effectiveEnd.isBefore(startDay)
        ? 1
        : effectiveEnd.difference(startDay).inDays + 1;

    final expenseDays = <int>{};
    TransactionEntity? largestExpense;
    for (final tx in transactions) {
      if (tx.type != TransactionKind.expense) continue;
      if (!tx.nature.countsAsSpending) continue;
      final d = tx.occurredAt;
      expenseDays.add(d.year * 10000 + d.month * 100 + d.day);
      if (largestExpense == null || tx.amount > largestExpense.amount) {
        largestExpense = tx;
      }
    }

    final savingsRate = totalIncome > 0
        ? (((totalIncome - totalExpense) * 100) + totalIncome ~/ 2) ~/
            totalIncome
        : null;
    final avgDailySpend = (totalExpense + elapsedDays ~/ 2) ~/ elapsedDays;
    final noSpendDays = (elapsedDays - expenseDays.length).clamp(0, elapsedDays);

    final ds = MihuuDesignSystem.of(context);
    final theme = Theme.of(context);

    final savingsValue = savingsRate == null ? '—' : '$savingsRate%';
    final savingsColor = savingsRate == null
        ? theme.colorScheme.onSurfaceVariant
        : (savingsRate >= 0 ? ds.incomeColor : ds.expenseColor);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  icon: LucideIcons.piggyBank,
                  iconColor: savingsColor,
                  label: 'Rasio Tabungan',
                  value: savingsValue,
                  valueColor: savingsColor,
                  subtitle: totalIncome > 0
                      ? 'dari pemasukan'
                      : 'belum ada pemasukan',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MetricTile(
                  icon: LucideIcons.calendarDays,
                  iconColor: theme.colorScheme.primary,
                  label: 'Rata-rata / Hari',
                  value: hideAmount
                      ? '•••'
                      : CurrencyFormatter.formatWithStyle(
                          avgDailySpend,
                          AmountDisplayStyle.compact,
                        ),
                  subtitle: '$elapsedDays hari berjalan',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  icon: LucideIcons.leaf,
                  iconColor: ds.incomeColor,
                  label: 'Hari Tanpa Belanja',
                  value: '$noSpendDays hari',
                  subtitle: 'dari $elapsedDays hari',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MetricTile(
                  icon: LucideIcons.flame,
                  iconColor: ds.expenseColor,
                  label: 'Pengeluaran Terbesar',
                  value: largestExpense == null
                      ? '—'
                      : (hideAmount
                          ? '•••'
                          : CurrencyFormatter.formatWithStyle(
                              largestExpense.amount,
                              AmountDisplayStyle.compact,
                            )),
                  subtitle: largestExpense?.title ?? 'belum ada data',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.subtitle,
    this.valueColor,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final String subtitle;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MihuuSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: iconColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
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
              color: valueColor,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
