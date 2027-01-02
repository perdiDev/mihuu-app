import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';

/// Interactive daily expense trend chart supporting touch scrubbing with
/// subtle haptic feedback as the finger crosses each day's data point.
class DailyTrendScrubChart extends ConsumerStatefulWidget {
  const DailyTrendScrubChart({
    super.key,
    required this.year,
    required this.month,
    required this.transactions,
    this.startDate,
    this.endDate,
    this.hideAmount = false,
  });

  final int year;
  final int month;
  final List<TransactionEntity> transactions;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool hideAmount;

  @override
  ConsumerState<DailyTrendScrubChart> createState() =>
      _DailyTrendScrubChartState();
}

enum _DailyTrendMode { expense, income, cumulative }

class _DailyTrendScrubChartState extends ConsumerState<DailyTrendScrubChart> {
  int? _activeDayIndex;
  _DailyTrendMode _mode = _DailyTrendMode.expense;

  bool get _hasExplicitRange =>
      widget.startDate != null && widget.endDate != null;

  (DateTime, DateTime) _resolvedRange() {
    if (_hasExplicitRange) {
      final s = DateTime(
        widget.startDate!.year,
        widget.startDate!.month,
        widget.startDate!.day,
      );
      final e = DateTime(
        widget.endDate!.year,
        widget.endDate!.month,
        widget.endDate!.day,
      );
      return s.isAfter(e) ? (e, s) : (s, e);
    }
    final daysInMonth = DateUtils.getDaysInMonth(widget.year, widget.month);
    return (
      DateTime(widget.year, widget.month, 1),
      DateTime(widget.year, widget.month, daysInMonth),
    );
  }

  (List<int>, List<int>, List<int>, List<int>, List<DateTime>) _buildSeries() {
    final (start, end) = _resolvedRange();
    final totalDays = end.difference(start).inDays + 1;
    final safeTotalDays = totalDays < 1 ? 1 : totalDays;
    final bucketCount = safeTotalDays <= 62 ? safeTotalDays : 31;
    final bucketSpanDays =
        safeTotalDays <= 62 ? 1 : (safeTotalDays / bucketCount).ceil();

    final expenseTotals = List<int>.filled(bucketCount, 0);
    final incomeTotals = List<int>.filled(bucketCount, 0);
    final dates = <DateTime>[
      for (var i = 0; i < bucketCount; i++)
        start.add(Duration(days: i * bucketSpanDays)),
    ];

    for (final tx in widget.transactions) {
      if (!tx.nature.countsAsSpending && !tx.nature.countsAsIncome) continue;
      final local = tx.occurredAt.toLocal();
      final txDay = DateTime(local.year, local.month, local.day);
      final offsetDays = txDay.difference(start).inDays;
      if (offsetDays < 0 || offsetDays >= safeTotalDays) continue;
      final idx = (offsetDays ~/ bucketSpanDays).clamp(0, bucketCount - 1);
      if (tx.type == TransactionKind.income) {
        incomeTotals[idx] += tx.amount;
      } else {
        expenseTotals[idx] += tx.amount;
      }
    }

    final cumulativeExpense = List<int>.filled(bucketCount, 0);
    final cumulativeIncome = List<int>.filled(bucketCount, 0);
    var runningExp = 0;
    var runningInc = 0;
    for (var i = 0; i < bucketCount; i++) {
      runningExp += expenseTotals[i];
      runningInc += incomeTotals[i];
      cumulativeExpense[i] = runningExp;
      cumulativeIncome[i] = runningInc;
    }

    return (
      expenseTotals,
      incomeTotals,
      cumulativeExpense,
      cumulativeIncome,
      dates,
    );
  }

  void _switchMode(_DailyTrendMode nextMode) {
    if (_mode == nextMode) return;
    HapticFeedback.selectionClick();
    setState(() {
      _mode = nextMode;
      _activeDayIndex = null;
    });
  }

  void _updateScrub(double localX, double width, int count) {
    if (width <= 0 || count <= 1) return;
    final ratio = (localX / width).clamp(0.0, 1.0);
    final nextIdx = (ratio * (count - 1)).round().clamp(0, count - 1);
    if (nextIdx != _activeDayIndex) {
      HapticFeedback.selectionClick();
      setState(() => _activeDayIndex = nextIdx);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final language = ref.watch(userProfileProvider.select((s) => s.language));
    final s = AppStrings.of(language);
    final dateFmt = DateFormat('d MMM', language.localeCode);
    final outdoorMode = ref.watch(
      userProfileProvider.select((s) => s.outdoorContrastMode),
    );
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final isEn = language == AppLanguage.en;
    final (rangeStart, rangeEnd) = _resolvedRange();
    final (dailyExpense, dailyIncome, cumExpense, cumIncome, bucketDates) =
        _buildSeries();
    final isCumulative = _mode == _DailyTrendMode.cumulative;
    final isIncomeMode = _mode == _DailyTrendMode.income;
    final primarySeries = isCumulative
        ? cumExpense
        : (isIncomeMode ? dailyIncome : dailyExpense);
    final secondarySeries = isCumulative ? cumIncome : null;
    final primaryColor = isIncomeMode ? ds.incomeColor : ds.expenseColor;
    final secondaryColor = ds.incomeColor;

    final totalDays = rangeEnd.difference(rangeStart).inDays + 1;
    final bucketSpanDays =
        totalDays <= 62 ? 1 : (totalDays / primarySeries.length).ceil();
    final todayOffset = today.difference(rangeStart).inDays;
    final todayIndex = (todayOffset >= 0 && todayOffset < totalDays)
        ? (todayOffset ~/ bucketSpanDays).clamp(0, primarySeries.length - 1)
        : null;
    final maxPrimary = primarySeries.fold<int>(0, math.max);
    final maxSecondary = secondarySeries?.fold<int>(0, math.max) ?? 0;
    final maxVal = math.max(maxPrimary, maxSecondary);
    final total = isCumulative
        ? (cumIncome.isEmpty ? 0 : cumIncome.last - cumExpense.last)
        : primarySeries.fold<int>(0, (sum, v) => sum + v);
    final activeDays = primarySeries.where((v) => v > 0).length;
    final avgValue =
        (!isCumulative && activeDays > 0) ? total ~/ activeDays : 0;
    final activeIdx =
        (_activeDayIndex != null && _activeDayIndex! < bucketDates.length)
            ? _activeDayIndex
            : null;
    final activeDate = activeIdx != null ? bucketDates[activeIdx] : null;
    final activeAmount = activeIdx != null
        ? (isCumulative
            ? cumIncome[activeIdx] - cumExpense[activeIdx]
            : primarySeries[activeIdx])
        : null;
    final displayAmount = activeAmount ?? total;
    final displayColor = isCumulative
        ? (displayAmount >= 0 ? ds.incomeColor : ds.expenseColor)
        : (activeAmount != null ? primaryColor : theme.colorScheme.onSurface);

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
                      s.dailyTrendTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      activeDate != null
                          ? dateFmt.format(activeDate)
                          : s.dailyTrendHint,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: activeDate != null
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                        fontWeight: activeDate != null
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                widget.hideAmount
                    ? 'Rp ••••'
                    : isCumulative
                        ? CurrencyFormatter.formatSigned(
                            displayAmount.abs(),
                            isIncome: displayAmount >= 0,
                          )
                        : CurrencyFormatter.format(displayAmount),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: displayColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                MihuuChip(
                  label: isEn ? 'Expense' : 'Pengeluaran',
                  selected: _mode == _DailyTrendMode.expense,
                  onTap: () => _switchMode(_DailyTrendMode.expense),
                ),
                const SizedBox(width: 8),
                MihuuChip(
                  label: isEn ? 'Income' : 'Pemasukan',
                  selected: _mode == _DailyTrendMode.income,
                  onTap: () => _switchMode(_DailyTrendMode.income),
                ),
                const SizedBox(width: 8),
                MihuuChip(
                  label: isEn ? 'Cumulative' : 'Kumulatif',
                  selected: _mode == _DailyTrendMode.cumulative,
                  onTap: () => _switchMode(_DailyTrendMode.cumulative),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 112,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragStart: (d) =>
                      _updateScrub(d.localPosition.dx, width, primarySeries.length),
                  onHorizontalDragUpdate: (d) =>
                      _updateScrub(d.localPosition.dx, width, primarySeries.length),
                  onTapDown: (d) =>
                      _updateScrub(d.localPosition.dx, width, primarySeries.length),
                  onHorizontalDragEnd: (_) =>
                      setState(() => _activeDayIndex = null),
                  onHorizontalDragCancel: () =>
                      setState(() => _activeDayIndex = null),
                  child: CustomPaint(
                    painter: _TrendLinePainter(
                      values: primarySeries,
                      secondaryValues: secondarySeries,
                      maxValue: maxVal,
                      averageValue: avgValue,
                      activeIndex: activeIdx,
                      todayIndex: todayIndex,
                      outdoorMode: outdoorMode,
                      lineColor: primaryColor,
                      secondaryLineColor: secondaryColor,
                      fillColor: primaryColor.withValues(
                        alpha: outdoorMode ? 0.24 : 0.14,
                      ),
                      gridColor: ds.cardBorder.withValues(
                        alpha: outdoorMode ? 0.85 : 0.45,
                      ),
                      averageLineColor:
                          theme.colorScheme.primary.withValues(alpha: 0.65),
                      todayLineColor: theme.colorScheme.primary,
                      todayLabel: s.dailyTrendToday,
                      dotBorderColor: ds.cardBackground,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _hasExplicitRange ? dateFmt.format(rangeStart) : '1',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                _hasExplicitRange
                    ? dateFmt.format(bucketDates[bucketDates.length ~/ 2])
                    : '${primarySeries.length ~/ 2}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                _hasExplicitRange
                    ? dateFmt.format(rangeEnd)
                    : '${primarySeries.length}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          if (isCumulative) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: ds.incomeColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  widget.hideAmount
                      ? (isEn ? 'In: •••' : 'Masuk: •••')
                      : '${isEn ? 'In' : 'Masuk'}: ${CurrencyFormatter.formatWithStyle(activeIdx != null ? cumIncome[activeIdx] : (cumIncome.isEmpty ? 0 : cumIncome.last), AmountDisplayStyle.compact)}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: ds.expenseColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  widget.hideAmount
                      ? (isEn ? 'Out: •••' : 'Keluar: •••')
                      : '${isEn ? 'Out' : 'Keluar'}: ${CurrencyFormatter.formatWithStyle(activeIdx != null ? cumExpense[activeIdx] : (cumExpense.isEmpty ? 0 : cumExpense.last), AmountDisplayStyle.compact)}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ] else if (avgValue > 0) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  width: 14,
                  height: 2,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  widget.hideAmount
                      ? s.dailyTrendAvgHidden
                      : s.dailyTrendAvg(CurrencyFormatter.format(avgValue)),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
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

class _TrendLinePainter extends CustomPainter {
  const _TrendLinePainter({
    required this.values,
    required this.maxValue,
    required this.averageValue,
    required this.activeIndex,
    required this.todayIndex,
    required this.outdoorMode,
    required this.lineColor,
    required this.fillColor,
    required this.gridColor,
    required this.averageLineColor,
    required this.todayLineColor,
    required this.todayLabel,
    required this.dotBorderColor,
    this.secondaryValues,
    this.secondaryLineColor,
  });

  final List<int> values;
  final List<int>? secondaryValues;
  final int maxValue;
  final int averageValue;
  final int? activeIndex;
  final int? todayIndex;
  final bool outdoorMode;
  final Color lineColor;
  final Color? secondaryLineColor;
  final Color fillColor;
  final Color gridColor;
  final Color averageLineColor;
  final Color todayLineColor;
  final String todayLabel;
  final Color dotBorderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final basePaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(0, size.height - 1),
      Offset(size.width, size.height - 1),
      basePaint,
    );
    canvas.drawLine(
      Offset(0, size.height * 0.5),
      Offset(size.width, size.height * 0.5),
      basePaint..color = gridColor.withValues(alpha: 0.5),
    );

    if (values.isEmpty) return;
    final effectiveMax = maxValue <= 0 ? 1 : maxValue;
    final topPad = 10.0;
    final usableHeight = size.height - topPad - 2;
    final dx = values.length > 1 ? size.width / (values.length - 1) : 0.0;

    final points = <Offset>[
      for (var i = 0; i < values.length; i++)
        Offset(
          i * dx,
          topPad + usableHeight * (1 - (values[i] / effectiveMax)),
        ),
    ];

    final clampedToday = todayIndex?.clamp(0, values.length - 1);

    if (clampedToday != null && clampedToday < values.length - 1) {
      final todayX = points[clampedToday].dx;
      canvas.drawRect(
        Rect.fromLTRB(todayX, 0, size.width, size.height - 1),
        Paint()..color = todayLineColor.withValues(alpha: 0.05),
      );
    }

    final solidEnd = clampedToday ?? (points.length - 1);
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i <= solidEnd; i++) {
      final prev = points[i - 1];
      final curr = points[i];
      final midX = (prev.dx + curr.dx) * 0.5;
      path.cubicTo(midX, prev.dy, midX, curr.dy, curr.dx, curr.dy);
    }

    final fillPath = Path.from(path)
      ..lineTo(points[solidEnd].dx, size.height - 1)
      ..lineTo(points.first.dx, size.height - 1)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..color = fillColor
        ..style = PaintingStyle.fill,
    );

    if (outdoorMode) {
      canvas.save();
      canvas.clipPath(fillPath);
      final hatchPaint = Paint()
        ..color = lineColor.withValues(alpha: 0.25)
        ..strokeWidth = 1.2;
      for (double x = -size.height; x < size.width + size.height; x += 7) {
        canvas.drawLine(
          Offset(x, size.height),
          Offset(x + size.height, 0),
          hatchPaint,
        );
      }
      canvas.restore();
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = outdoorMode ? 3.2 : 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    if (secondaryValues != null &&
        secondaryLineColor != null &&
        secondaryValues!.length == values.length) {
      final secPoints = <Offset>[
        for (var i = 0; i < secondaryValues!.length; i++)
          Offset(
            i * dx,
            topPad + usableHeight * (1 - (secondaryValues![i] / effectiveMax)),
          ),
      ];
      final secPath = Path()..moveTo(secPoints.first.dx, secPoints.first.dy);
      for (var i = 1; i <= solidEnd; i++) {
        final prev = secPoints[i - 1];
        final curr = secPoints[i];
        final midX = (prev.dx + curr.dx) * 0.5;
        secPath.cubicTo(midX, prev.dy, midX, curr.dy, curr.dx, curr.dy);
      }
      canvas.drawPath(
        secPath,
        Paint()
          ..color = secondaryLineColor!
          ..style = PaintingStyle.stroke
          ..strokeWidth = outdoorMode ? 3.0 : 2.2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    if (clampedToday != null) {
      final todayX = points[clampedToday].dx;
      final todayPaint = Paint()
        ..color = todayLineColor.withValues(alpha: outdoorMode ? 0.95 : 0.7)
        ..strokeWidth = outdoorMode ? 1.8 : 1.3;
      for (double y = 0; y < size.height - 1; y += 6) {
        canvas.drawLine(
          Offset(todayX, y),
          Offset(todayX, math.min(y + 3.5, size.height - 1)),
          todayPaint,
        );
      }
      final tp = TextPainter(
        text: TextSpan(
          text: todayLabel,
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w800,
            color: todayLineColor,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final labelX = (todayX - tp.width / 2).clamp(0.0, size.width - tp.width);
      tp.paint(canvas, Offset(labelX, 0));
    }

    if (averageValue > 0 && maxValue > 0) {
      final avgY =
          topPad + usableHeight * (1 - (averageValue / effectiveMax));
      final dashPaint = Paint()
        ..color = averageLineColor
        ..strokeWidth = 1.3
        ..strokeCap = StrokeCap.round;
      const dashWidth = 5.0;
      const dashGap = 4.0;
      var x = 0.0;
      while (x < size.width) {
        final endX = math.min(x + dashWidth, size.width);
        canvas.drawLine(Offset(x, avgY), Offset(endX, avgY), dashPaint);
        x += dashWidth + dashGap;
      }
    }

    if (activeIndex != null && activeIndex! < points.length) {
      final pt = points[activeIndex!];
      canvas.drawLine(
        Offset(pt.dx, 0),
        Offset(pt.dx, size.height - 1),
        Paint()
          ..color = lineColor.withValues(alpha: 0.45)
          ..strokeWidth = 1.2,
      );
      canvas.drawCircle(pt, 6.5, Paint()..color = dotBorderColor);
      canvas.drawCircle(pt, 4.5, Paint()..color = lineColor);
      if (secondaryValues != null &&
          secondaryLineColor != null &&
          activeIndex! < secondaryValues!.length) {
        final secPt = Offset(
          pt.dx,
          topPad +
              usableHeight *
                  (1 - (secondaryValues![activeIndex!] / effectiveMax)),
        );
        canvas.drawCircle(secPt, 6.5, Paint()..color = dotBorderColor);
        canvas.drawCircle(secPt, 4.5, Paint()..color = secondaryLineColor!);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TrendLinePainter oldDelegate) {
    if (oldDelegate.activeIndex != activeIndex ||
        oldDelegate.maxValue != maxValue ||
        oldDelegate.averageValue != averageValue ||
        oldDelegate.todayIndex != todayIndex ||
        oldDelegate.outdoorMode != outdoorMode ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.secondaryValues != secondaryValues ||
        oldDelegate.values.length != values.length) {
      return true;
    }
    for (var i = 0; i < values.length; i++) {
      if (oldDelegate.values[i] != values[i]) return true;
    }
    return false;
  }
}
