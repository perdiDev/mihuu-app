import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../domain/usecases/compute_spend_projection_usecase.dart';

class SpendProjectionCard extends StatelessWidget {
  const SpendProjectionCard({
    super.key,
    required this.projection,
    this.hideAmount = false,
  });

  final SpendProjection projection;
  final bool hideAmount;

  String _formatAmount(int amount) {
    return hideAmount ? 'Rp •••••' : CurrencyFormatter.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final isWarning = projection.isOverBudgetProjected;
    final accent = isWarning ? ds.expenseColor : theme.colorScheme.primary;

    return MihuuSurfaceCard(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isWarning
                      ? LucideIcons.triangleAlert
                      : LucideIcons.trendingUp,
                  size: 18,
                  color: accent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            'Proyeksi Pengeluaran',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (projection.usedSmartForecast) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  LucideIcons.sparkles,
                                  size: 10,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  'Pintar',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      'Hari ${projection.elapsedDays} dari ${projection.totalDays} • sisa ${projection.remainingDays} hari',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            _formatAmount(projection.projectedExpense),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: isWarning ? ds.expenseColor : theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Estimasi akhir periode (rata-rata ${_formatAmount(projection.dailyAverageExpense)}/hari)',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 6,
              color: theme.colorScheme.surfaceContainerHighest,
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: (projection.progressPercent / 100).clamp(0.0, 1.0),
                child: Container(color: accent),
              ),
            ),
          ),
          if (projection.upcomingBillsAmount > 0 ||
              projection.upcomingIncomeAmount > 0) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (projection.upcomingBillsAmount > 0)
                    Row(
                      children: [
                        Icon(
                          LucideIcons.calendarClock,
                          size: 13,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Tagihan rutin (${projection.billCount} item)',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        Text(
                          _formatAmount(projection.upcomingBillsAmount),
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: ds.expenseColor,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  if (projection.upcomingBillsAmount > 0 &&
                      projection.upcomingIncomeAmount > 0)
                    const SizedBox(height: 4),
                  if (projection.upcomingIncomeAmount > 0)
                    Row(
                      children: [
                        Icon(
                          LucideIcons.arrowDownLeft,
                          size: 13,
                          color: ds.incomeColor,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Pemasukan rutin terjadwal',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        Text(
                          '+${_formatAmount(projection.upcomingIncomeAmount)}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: ds.incomeColor,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
          if (projection.hasBudgetLimit &&
              projection.projectedBudgetDelta != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: (isWarning ? ds.expenseColor : ds.incomeColor)
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                isWarning
                    ? 'Berpotensi melebihi budget sebesar ${_formatAmount(projection.projectedBudgetDelta!)}'
                    : 'Masih aman ${_formatAmount(projection.projectedBudgetDelta!.abs())} di bawah budget',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isWarning ? ds.expenseColor : ds.incomeColor,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
