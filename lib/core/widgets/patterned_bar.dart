import 'package:material_ui/material_ui.dart';

/// Paints subtle diagonal hatch stripes inside a bar so progress and chart
/// fills stay distinguishable under bright outdoor sunlight.
class DiagonalHatchOverlay extends StatelessWidget {
  const DiagonalHatchOverlay({
    super.key,
    required this.enabled,
    this.stripeColor,
    this.spacing = 6.0,
    this.strokeWidth = 1.4,
  });

  final bool enabled;
  final Color? stripeColor;
  final double spacing;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return const SizedBox.shrink();
    return CustomPaint(
      painter: _DiagonalHatchPainter(
        color: stripeColor ?? Colors.white.withValues(alpha: 0.38),
        spacing: spacing,
        strokeWidth: strokeWidth,
      ),
    );
  }
}

class _DiagonalHatchPainter extends CustomPainter {
  const _DiagonalHatchPainter({
    required this.color,
    required this.spacing,
    required this.strokeWidth,
  });

  final Color color;
  final double spacing;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (double x = -size.height; x < size.width + size.height; x += spacing) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DiagonalHatchPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.spacing != spacing ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
