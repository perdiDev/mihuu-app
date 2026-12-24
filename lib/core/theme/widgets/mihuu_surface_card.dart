import 'dart:ui' show PathMetric;

import 'package:material_ui/material_ui.dart';

import '../mihuu_design_system.dart';

class MihuuSurfaceCard extends StatelessWidget {
  const MihuuSurfaceCard({
    super.key,
    required this.child,
    this.margin,
    this.padding = const EdgeInsets.all(16),
    this.backgroundColor,
    this.borderColor,
    this.gradient,
  });

  final Widget child;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final ds = MihuuDesignSystem.of(context);
    final borderRadius = BorderRadius.circular(ds.cardRadius);
    final effectiveBg = backgroundColor ?? ds.cardBackground;

    final effectiveGradient =
        gradient ??
        (ds.useGlassSheen
            ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                effectiveBg,
                Color.lerp(effectiveBg, ds.decorationPrimary, 0.14)!,
              ],
            )
            : null);

    final isHardOffset = ds.shadowStyle == MihuuShadowStyle.hardOffset;
    final effectiveBorderColor =
        borderColor ??
        (isHardOffset || ds.useDashedBorder
            ? ds.cardBorder
            : ds.cardBorder.withValues(alpha: 0.72));

    final content = Container(
      decoration: BoxDecoration(
        color: effectiveGradient == null ? effectiveBg : null,
        gradient: effectiveGradient,
        borderRadius: borderRadius,
        border: ds.useDashedBorder
            ? null
            : Border.all(
                color: effectiveBorderColor,
                width: ds.borderWidth,
              ),
        boxShadow: ds.cardShadows,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Padding(padding: padding, child: child),
      ),
    );

    return Container(
      margin: margin,
      child:
          ds.useDashedBorder
              ? CustomPaint(
                foregroundPainter: _DashedBorderPainter(
                  radius: ds.cardRadius,
                  color: ds.cardBorder,
                  strokeWidth: ds.borderWidth,
                ),
                child: content,
              )
              : content,
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({
    required this.radius,
    required this.color,
    required this.strokeWidth,
  });

  final double radius;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(strokeWidth / 2),
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    const dashLength = 7.0;
    const gapLength = 4.5;

    for (final PathMetric metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashLength).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.radius != radius ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
