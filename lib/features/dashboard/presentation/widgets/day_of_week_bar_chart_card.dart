import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../../domain/usecases/compute_cashflow_series_usecase.dart';

/// Interactive 7-day vertical bar chart highlighting peak spending weekdays.
class DayOfWeekBarChartCard extends ConsumerStatefulWidget {
  const DayOfWeekBarChartCard({
    super.key,
    required this.transactions,
    this.hideAmount = false,
  });

  final List<TransactionEntity> transactions;
  final bool hideAmount;

  @override
  ConsumerState<DayOfWeekBarChartCard> createState() =>
      _DayOfWeekBarChartCardState();
}

class _DayOfWeekBarChartCardState extends ConsumerState<DayOfWeekBarChartCard> {
  int? _selectedWeekdayIndex;

  static const _shortDaysId = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
  static const _shortDaysEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _fullDaysId = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];
  static const _fullDaysEn = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final language = ref.watch(userProfileProvider.select((p) => p.language));
    final isEn = language == AppLanguage.en;
    final shortDays = isEn ? _shortDaysEn : _shortDaysId;
    final fullDays = isEn ? _fullDaysEn : _fullDaysId;

    final points = const ComputeCashflowSeriesUseCase()
        .computeDayOfWeekBreakdown(widget.transactions);
    final maxAmount = points.fold<int>(
      0,
      (prev, pt) => math.max(prev, pt.totalExpense),
    );
    var peakIndex = 0;
    for (var i = 1; i < points.length; i++) {
      if (points[i].totalExpense > points[peakIndex].totalExpense) {
        peakIndex = i;
      }
    }

    final activeIdx = _selectedWeekdayIndex ?? peakIndex;
    final activePoint = points[activeIdx];
    final hasData = maxAmount > 0;

    final subtitle = !hasData
        ? (isEn ? 'No expenses yet' : 'Belum ada pengeluaran')
        : _selectedWeekdayIndex != null
            ? '${fullDays[activeIdx]} · ${activePoint.transactionCount}x · ${activePoint.sharePercent}%'
            : (isEn
                ? 'Peak: ${fullDays[peakIndex]}'
                : 'Paling tinggi: ${fullDays[peakIndex]}');

    return MihuuSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEn ? 'Spending by Day' : 'Pengeluaran per Hari',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: _selectedWeekdayIndex != null
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (hasData)
                Text(
                  widget.hideAmount
                      ? 'Rp ••••'
                      : CurrencyFormatter.format(activePoint.totalExpense),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: activeIdx == peakIndex
                        ? ds.expenseColor
                        : theme.colorScheme.onSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (!hasData)
            Text(
              isEn
                  ? 'No expense data in this period.'
                  : 'Belum ada pengeluaran pada periode ini.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          else
            SizedBox(
              height: 120,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < points.length; i++)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            _selectedWeekdayIndex =
                                _selectedWeekdayIndex == i ? null : i;
                          });
                        },
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (_selectedWeekdayIndex == i || i == peakIndex)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                  '${points[i].sharePercent}%',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    color: i == peakIndex
                                        ? ds.expenseColor
                                        : theme.colorScheme.primary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            Expanded(
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: FractionallySizedBox(
                                  heightFactor: maxAmount <= 0
                                      ? 0.0
                                      : (points[i].totalExpense / maxAmount)
                                          .clamp(0.06, 1.0),
                                  widthFactor: 0.56,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 220),
                                    curve: Curves.easeOutCubic,
                                    decoration: BoxDecoration(
                                      color: i == peakIndex
                                          ? ds.expenseColor.withValues(
                                              alpha: _selectedWeekdayIndex == null ||
                                                      _selectedWeekdayIndex == i
                                                  ? 1.0
                                                  : 0.45,
                                            )
                                          : theme.colorScheme.primary.withValues(
                                              alpha: _selectedWeekdayIndex == i
                                                  ? 0.9
                                                  : 0.38,
                                            ),
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(6),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              shortDays[i],
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: (i == _selectedWeekdayIndex ||
                                        i == peakIndex)
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                                color: (i == _selectedWeekdayIndex ||
                                        i == peakIndex)
                                    ? theme.colorScheme.onSurface
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
