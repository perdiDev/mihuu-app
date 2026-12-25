import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../domain/usecases/generate_dashboard_insights_usecase.dart';

/// Compares weekday (Mon–Fri) vs. weekend (Sat–Sun) spending share.
class WeekdayWeekendCard extends StatelessWidget {
  const WeekdayWeekendCard({
    super.key,
    required this.summary,
    this.hideAmount = false,
  });

  final WeekdayWeekendSummary summary;
  final bool hideAmount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final primary = theme.colorScheme.primary;
    final secondary = ds.expenseColor;

    return MihuuSurfaceCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hari Kerja vs Akhir Pekan',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          if (summary.totalExpense <= 0)
            Text(
              'Belum ada pengeluaran pada periode ini.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          else ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: SizedBox(
                height: 10,
                child: Row(
                  children: [
                    if (summary.weekdaySharePercent > 0)
                      Expanded(
                        flex: summary.weekdaySharePercent,
                        child: Container(color: primary),
                      ),
                    if (summary.weekendSharePercent > 0)
                      Expanded(
                        flex: summary.weekendSharePercent,
                        child: Container(color: secondary),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _SplitColumn(
                    dotColor: primary,
                    label: 'Hari Kerja',
                    percent: summary.weekdaySharePercent,
                    amount: summary.weekdayExpense,
                    count: summary.weekdayCount,
                    hideAmount: hideAmount,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SplitColumn(
                    dotColor: secondary,
                    label: 'Akhir Pekan',
                    percent: summary.weekendSharePercent,
                    amount: summary.weekendExpense,
                    count: summary.weekendCount,
                    hideAmount: hideAmount,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SplitColumn extends StatelessWidget {
  const _SplitColumn({
    required this.dotColor,
    required this.label,
    required this.percent,
    required this.amount,
    required this.count,
    required this.hideAmount,
  });

  final Color dotColor;
  final String label;
  final int percent;
  final int amount;
  final int count;
  final bool hideAmount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                '$label · $percent%',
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
        const SizedBox(height: 4),
        Text(
          hideAmount
              ? '•••'
              : CurrencyFormatter.formatWithStyle(
                  amount,
                  AmountDisplayStyle.compact,
                ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(
          '$count transaksi',
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
