import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../domain/usecases/compute_period_comparison_usecase.dart';

/// Displays period-over-period deltas for income, expense, and net balance.
class PeriodComparisonCard extends StatelessWidget {
  const PeriodComparisonCard({
    super.key,
    required this.comparison,
    required this.previousPeriodLabel,
    this.hideAmount = false,
  });

  final PeriodComparisonResult comparison;
  final String previousPeriodLabel;
  final bool hideAmount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return MihuuSurfaceCard(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Perbandingan Periode',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                'vs $previousPeriodLabel',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (!comparison.hasPreviousData)
            Text(
              'Belum ada transaksi pada periode sebelumnya untuk dibandingkan.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          else
            Row(
              children: [
                Expanded(
                  child: _DeltaMetricTile(
                    label: 'Pemasukan',
                    delta: comparison.incomeDelta,
                    percentChange: comparison.incomePercentChange,
                    higherIsBetter: true,
                    hideAmount: hideAmount,
                    positiveColor: ds.incomeColor,
                    negativeColor: ds.expenseColor,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _DeltaMetricTile(
                    label: 'Pengeluaran',
                    delta: comparison.expenseDelta,
                    percentChange: comparison.expensePercentChange,
                    higherIsBetter: false,
                    hideAmount: hideAmount,
                    positiveColor: ds.incomeColor,
                    negativeColor: ds.expenseColor,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _DeltaMetricTile(
                    label: 'Selisih',
                    delta: comparison.netDelta,
                    percentChange: comparison.netPercentChange,
                    higherIsBetter: true,
                    hideAmount: hideAmount,
                    positiveColor: ds.incomeColor,
                    negativeColor: ds.expenseColor,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _DeltaMetricTile extends StatelessWidget {
  const _DeltaMetricTile({
    required this.label,
    required this.delta,
    required this.percentChange,
    required this.higherIsBetter,
    required this.hideAmount,
    required this.positiveColor,
    required this.negativeColor,
  });

  final String label;
  final int delta;
  final int? percentChange;
  final bool higherIsBetter;
  final bool hideAmount;
  final Color positiveColor;
  final Color negativeColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isZero = delta == 0;
    final isGood = isZero ? true : (higherIsBetter ? delta > 0 : delta < 0);
    final accentColor = isZero
        ? theme.colorScheme.onSurfaceVariant
        : (isGood ? positiveColor : negativeColor);
    final arrowIcon = isZero
        ? LucideIcons.minus
        : (delta > 0 ? LucideIcons.trendingUp : LucideIcons.trendingDown);
    final sign = delta > 0 ? '+' : (delta < 0 ? '-' : '');
    final formattedDelta = hideAmount
        ? '•••'
        : '$sign${CurrencyFormatter.formatWithStyle(delta.abs(), AmountDisplayStyle.compact)}';
    final percentLabel = percentChange == null
        ? '—'
        : '${percentChange! > 0 ? '+' : ''}$percentChange%';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(arrowIcon, size: 13, color: accentColor),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  percentLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: accentColor,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            formattedDelta,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
