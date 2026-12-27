import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../domain/usecases/compute_cashflow_series_usecase.dart';

/// Interactive 6-month grouped bar chart comparing income and expense.
class CashflowBarChartCard extends ConsumerStatefulWidget {
  const CashflowBarChartCard({
    super.key,
    required this.anchorMonth,
    this.selectedCardId,
    this.hideAmount = false,
    this.margin = EdgeInsets.zero,
  });

  final DateTime anchorMonth;
  final int? selectedCardId;
  final bool hideAmount;
  final EdgeInsetsGeometry margin;

  @override
  ConsumerState<CashflowBarChartCard> createState() =>
      _CashflowBarChartCardState();
}

class _CashflowBarChartCardState extends ConsumerState<CashflowBarChartCard> {
  static const int _monthCount = 6;
  int? _selectedIndex;

  void _selectIndexFromLocalX(double localX, double width) {
    if (width <= 0) return;
    final colWidth = width / _monthCount;
    final idx = (localX / colWidth).floor().clamp(0, _monthCount - 1);
    if (_selectedIndex != idx) {
      HapticFeedback.selectionClick();
      setState(() => _selectedIndex = idx);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final language = ref.watch(userProfileProvider.select((p) => p.language));
    final outdoorMode = ref.watch(
      userProfileProvider.select((p) => p.outdoorContrastMode),
    );
    final isEn = language == AppLanguage.en;
    final shortMonthFmt = DateFormat('MMM', language.localeCode);
    final longMonthFmt = DateFormat('MMMM yyyy', language.localeCode);

    final start =
        DateTime(widget.anchorMonth.year, widget.anchorMonth.month - 5, 1);
    final end =
        DateTime(widget.anchorMonth.year, widget.anchorMonth.month + 1, 1);

    final txAsync = ref.watch(
      transactionsInRangeProvider(start: start, end: end),
    );

    final series = txAsync.value == null
        ? const <MonthlyCashflowPoint>[]
        : const ComputeCashflowSeriesUseCase().computeMonthlyCashflow(
            transactions: txAsync.value!,
            anchorMonth: widget.anchorMonth,
            monthCount: _monthCount,
            cardId: widget.selectedCardId,
          );

    final activeIdx =
        (_selectedIndex != null && _selectedIndex! < series.length)
            ? _selectedIndex!
            : (series.isEmpty ? 0 : series.length - 1);
    final activePoint = series.isEmpty ? null : series[activeIdx];
    final maxValue = series.fold<int>(
      0,
      (prev, pt) => math.max(prev, math.max(pt.income, pt.expense)),
    );

    final title = isEn ? '6-Month Cashflow' : 'Arus Kas 6 Bulan';
    final subtitle = activePoint != null
        ? longMonthFmt.format(DateTime(activePoint.year, activePoint.month))
        : (isEn ? 'Tap a bar for details' : 'Ketuk batang untuk detail');

    return MihuuSurfaceCard(
      margin: widget.margin,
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
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _LegendDot(
                    color: ds.incomeColor,
                    label: isEn ? 'In' : 'Masuk',
                  ),
                  const SizedBox(width: 10),
                  _LegendDot(
                    color: ds.expenseColor,
                    label: isEn ? 'Out' : 'Keluar',
                  ),
                ],
              ),
            ],
          ),
          if (txAsync.isLoading && series.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(child: MihuuLoader()),
            )
          else if (series.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text(
                  isEn
                      ? 'No cashflow data for this range.'
                      : 'Belum ada data arus kas pada rentang ini.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _CashflowSummaryPill(
                    label: isEn ? 'Income' : 'Pemasukan',
                    value: widget.hideAmount
                        ? '•••'
                        : CurrencyFormatter.formatWithStyle(
                            activePoint!.income,
                            AmountDisplayStyle.compact,
                          ),
                    accentColor: ds.incomeColor,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _CashflowSummaryPill(
                    label: isEn ? 'Expense' : 'Pengeluaran',
                    value: widget.hideAmount
                        ? '•••'
                        : CurrencyFormatter.formatWithStyle(
                            activePoint!.expense,
                            AmountDisplayStyle.compact,
                          ),
                    accentColor: ds.expenseColor,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _CashflowSummaryPill(
                    label: isEn ? 'Net' : 'Selisih',
                    value: widget.hideAmount
                        ? '•••'
                        : '${activePoint!.net >= 0 ? '+' : '-'}${CurrencyFormatter.formatWithStyle(activePoint.net.abs(), AmountDisplayStyle.compact)}',
                    accentColor: activePoint!.net >= 0
                        ? ds.incomeColor
                        : ds.expenseColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 152,
              width: double.infinity,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!widget.hideAmount && maxValue > 0)
                    Padding(
                      padding: const EdgeInsets.only(right: 8, bottom: 2),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            CurrencyFormatter.formatWithStyle(
                              maxValue,
                              AmountDisplayStyle.compact,
                            ),
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              color: theme.colorScheme.onSurfaceVariant,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          Text(
                            CurrencyFormatter.formatWithStyle(
                              maxValue ~/ 2,
                              AmountDisplayStyle.compact,
                            ),
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              color: theme.colorScheme.onSurfaceVariant,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          Text(
                            '0',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              color: theme.colorScheme.onSurfaceVariant,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final chartWidth = constraints.maxWidth;
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTapUp: (details) => _selectIndexFromLocalX(
                            details.localPosition.dx,
                            chartWidth,
                          ),
                          onHorizontalDragUpdate: (details) =>
                              _selectIndexFromLocalX(
                            details.localPosition.dx,
                            chartWidth,
                          ),
                          child: CustomPaint(
                            size: Size(
                              constraints.maxWidth,
                              constraints.maxHeight,
                            ),
                            painter: _CashflowGroupedBarPainter(
                              points: series,
                              maxValue: maxValue,
                              selectedIndex: activeIdx,
                              incomeColor: ds.incomeColor,
                              expenseColor: ds.expenseColor,
                              gridColor: ds.cardBorder.withValues(
                                alpha: outdoorMode ? 0.85 : 0.45,
                              ),
                              highlightColor: theme.colorScheme.primary
                                  .withValues(alpha: outdoorMode ? 0.14 : 0.08),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: EdgeInsets.only(
                left: (!widget.hideAmount && maxValue > 0) ? 42 : 0,
              ),
              child: Row(
                children: [
                  for (var i = 0; i < series.length; i++)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          if (_selectedIndex != i) {
                            HapticFeedback.selectionClick();
                            setState(() => _selectedIndex = i);
                          }
                        },
                        child: Text(
                          shortMonthFmt.format(
                            DateTime(series[i].year, series[i].month),
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight:
                                i == activeIdx ? FontWeight.w800 : FontWeight.w500,
                            color: i == activeIdx
                                ? theme.colorScheme.onSurface
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _CashflowSummaryPill extends StatelessWidget {
  const _CashflowSummaryPill({
    required this.label,
    required this.value,
    required this.accentColor,
  });

  final String label;
  final String value;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              fontSize: 10,
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(
              color: accentColor,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _CashflowGroupedBarPainter extends CustomPainter {
  const _CashflowGroupedBarPainter({
    required this.points,
    required this.maxValue,
    required this.selectedIndex,
    required this.incomeColor,
    required this.expenseColor,
    required this.gridColor,
    required this.highlightColor,
  });

  final List<MonthlyCashflowPoint> points;
  final int maxValue;
  final int selectedIndex;
  final Color incomeColor;
  final Color expenseColor;
  final Color gridColor;
  final Color highlightColor;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    final usableHeight = size.height - 6;
    for (final factor in [0.0, 0.5, 1.0]) {
      final y = 4 + usableHeight * factor;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (points.isEmpty) return;
    final effectiveMax = maxValue <= 0 ? 1 : maxValue;
    final colWidth = size.width / points.length;
    final barWidth = math.min(13.0, math.max(5.0, colWidth * 0.24));
    final gap = math.min(4.0, colWidth * 0.08);
    final baseY = 4 + usableHeight;

    for (var i = 0; i < points.length; i++) {
      final pt = points[i];
      final isSelected = i == selectedIndex;
      final colLeft = i * colWidth;

      if (isSelected) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(colLeft + 2, 0, colWidth - 4, size.height),
            const Radius.circular(10),
          ),
          Paint()..color = highlightColor,
        );
      }

      final centerX = colLeft + colWidth / 2;
      final incomeHeight =
          pt.income <= 0 ? 0.0 : math.max(3.0, (pt.income / effectiveMax) * usableHeight);
      final expenseHeight =
          pt.expense <= 0 ? 0.0 : math.max(3.0, (pt.expense / effectiveMax) * usableHeight);

      final incomeAlpha = isSelected ? 1.0 : 0.45;
      final expenseAlpha = isSelected ? 1.0 : 0.45;

      if (incomeHeight > 0) {
        final rect = Rect.fromLTWH(
          centerX - gap / 2 - barWidth,
          baseY - incomeHeight,
          barWidth,
          incomeHeight,
        );
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            rect,
            topLeft: const Radius.circular(4),
            topRight: const Radius.circular(4),
          ),
          Paint()..color = incomeColor.withValues(alpha: incomeAlpha),
        );
      }

      if (expenseHeight > 0) {
        final rect = Rect.fromLTWH(
          centerX + gap / 2,
          baseY - expenseHeight,
          barWidth,
          expenseHeight,
        );
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            rect,
            topLeft: const Radius.circular(4),
            topRight: const Radius.circular(4),
          ),
          Paint()..color = expenseColor.withValues(alpha: expenseAlpha),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CashflowGroupedBarPainter oldDelegate) {
    return oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.maxValue != maxValue ||
        oldDelegate.points != points;
  }
}
