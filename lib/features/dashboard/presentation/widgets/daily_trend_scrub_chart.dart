import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';

/// Interactive daily expense trend chart supporting touch scrubbing with
/// subtle haptic feedback as the finger crosses each day's data point.
class DailyTrendScrubChart extends StatefulWidget {
  const DailyTrendScrubChart({
    super.key,
    required this.year,
    required this.month,
    required this.transactions,
    this.hideAmount = false,
  });

  final int year;
  final int month;
  final List<TransactionEntity> transactions;
  final bool hideAmount;

  @override
  State<DailyTrendScrubChart> createState() => _DailyTrendScrubChartState();
}

class _DailyTrendScrubChartState extends State<DailyTrendScrubChart> {
  static final _dateFmt = DateFormat('d MMM', 'id_ID');
  int? _activeDayIndex;

  List<int> _buildDailyExpenses() {
    final daysInMonth = DateUtils.getDaysInMonth(widget.year, widget.month);
    final totals = List<int>.filled(daysInMonth, 0);
    for (final tx in widget.transactions) {
      if (tx.type != TransactionKind.expense) continue;
      final local = tx.occurredAt.toLocal();
      if (local.year != widget.year || local.month != widget.month) continue;
      final idx = local.day - 1;
      if (idx >= 0 && idx < daysInMonth) {
        totals[idx] += tx.amount;
      }
    }
    return totals;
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
    final daily = _buildDailyExpenses();
    final maxVal = daily.fold<int>(0, math.max);
    final total = daily.fold<int>(0, (sum, v) => sum + v);
    final activeIdx = _activeDayIndex;
    final activeDate = activeIdx != null
        ? DateTime(widget.year, widget.month, activeIdx + 1)
        : null;
    final activeAmount = activeIdx != null ? daily[activeIdx] : null;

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
                      'Tren Pengeluaran Harian',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      activeDate != null
                          ? _dateFmt.format(activeDate)
                          : 'Geser jari pada grafik untuk cek tiap hari',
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
                    : CurrencyFormatter.format(activeAmount ?? total),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: activeAmount != null
                      ? ds.expenseColor
                      : theme.colorScheme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 112,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragStart: (d) =>
                      _updateScrub(d.localPosition.dx, width, daily.length),
                  onHorizontalDragUpdate: (d) =>
                      _updateScrub(d.localPosition.dx, width, daily.length),
                  onTapDown: (d) =>
                      _updateScrub(d.localPosition.dx, width, daily.length),
                  onHorizontalDragEnd: (_) =>
                      setState(() => _activeDayIndex = null),
                  onHorizontalDragCancel: () =>
                      setState(() => _activeDayIndex = null),
                  child: CustomPaint(
                    painter: _TrendLinePainter(
                      values: daily,
                      maxValue: maxVal,
                      activeIndex: activeIdx,
                      lineColor: ds.expenseColor,
                      fillColor: ds.expenseColor.withValues(alpha: 0.14),
                      gridColor: ds.cardBorder.withValues(alpha: 0.45),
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
                '1',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                '${daily.length ~/ 2}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                '${daily.length}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TrendLinePainter extends CustomPainter {
  const _TrendLinePainter({
    required this.values,
    required this.maxValue,
    required this.activeIndex,
    required this.lineColor,
    required this.fillColor,
    required this.gridColor,
    required this.dotBorderColor,
  });

  final List<int> values;
  final int maxValue;
  final int? activeIndex;
  final Color lineColor;
  final Color fillColor;
  final Color gridColor;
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

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final prev = points[i - 1];
      final curr = points[i];
      final midX = (prev.dx + curr.dx) * 0.5;
      path.cubicTo(midX, prev.dy, midX, curr.dy, curr.dx, curr.dy);
    }

    final fillPath = Path.from(path)
      ..lineTo(points.last.dx, size.height - 1)
      ..lineTo(points.first.dx, size.height - 1)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..color = fillColor
        ..style = PaintingStyle.fill,
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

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
    }
  }

  @override
  bool shouldRepaint(covariant _TrendLinePainter oldDelegate) {
    return oldDelegate.activeIndex != activeIndex ||
        oldDelegate.maxValue != maxValue ||
        oldDelegate.values.length != values.length;
  }
}
