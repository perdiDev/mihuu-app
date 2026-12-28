import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/contrast_helper.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';

/// Compact 7-day expense bar chart highlighting the highest-spending day.
class WeeklyExpenseChart extends StatelessWidget {
  const WeeklyExpenseChart({
    super.key,
    required this.dailyExpenses,
    required this.peakDayIndex,
    required this.weekStartsOnMonday,
    required this.isEn,
    required this.secondaryTextColor,
  });

  final List<int> dailyExpenses;
  final int peakDayIndex;
  final bool weekStartsOnMonday;
  final bool isEn;
  final Color secondaryTextColor;

  static const _daysIdMon = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
  static const _daysIdSun = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
  static const _daysEnMon = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _daysEnSun = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final labels = isEn
        ? (weekStartsOnMonday ? _daysEnMon : _daysEnSun)
        : (weekStartsOnMonday ? _daysIdMon : _daysIdSun);

    final maxAmount = dailyExpenses.fold<int>(0, math.max);
    final hasPeak = peakDayIndex >= 0 && peakDayIndex < dailyExpenses.length && maxAmount > 0;
    final peakAmount = hasPeak ? dailyExpenses[peakDayIndex] : 0;
    final peakLabel = hasPeak ? labels[peakDayIndex] : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                isEn ? 'Daily spending' : 'Pengeluaran harian',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (hasPeak)
              Flexible(
                child: Text(
                  isEn
                      ? 'Peak $peakLabel ${CurrencyFormatter.format(peakAmount)}'
                      : 'Terboros $peakLabel ${CurrencyFormatter.format(peakAmount)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: ContrastHelper.ensureReadable(
                      background: theme.colorScheme.surface,
                      preferred: ds.expenseColor,
                    ),
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 108,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(7, (index) {
              final amount = index < dailyExpenses.length ? dailyExpenses[index] : 0;
              final isPeak = hasPeak && index == peakDayIndex;
              final ratio = maxAmount > 0 ? amount / maxAmount : 0.0;
              final barHeight = amount > 0 ? math.max(8.0, ratio * 68.0) : 4.0;
              final barColor = isPeak
                  ? ds.expenseColor
                  : amount > 0
                      ? theme.colorScheme.primary.withValues(alpha: 0.42)
                      : theme.colorScheme.outlineVariant.withValues(alpha: 0.55);

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (isPeak)
                        Container(
                          width: 5,
                          height: 5,
                          margin: const EdgeInsets.only(bottom: 4),
                          decoration: BoxDecoration(
                            color: ds.expenseColor,
                            shape: BoxShape.circle,
                          ),
                        )
                      else
                        const SizedBox(height: 9),
                      Container(
                        height: barHeight,
                        width: double.infinity,
                        constraints: const BoxConstraints(maxWidth: 28),
                        decoration: BoxDecoration(
                          color: barColor,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6),
                            bottom: Radius.circular(3),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        labels[index],
                        maxLines: 1,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: isPeak
                              ? theme.colorScheme.onSurface
                              : secondaryTextColor,
                          fontWeight:
                              isPeak ? FontWeight.w800 : FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}
