import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../mihuu_design_system.dart';

class MihuuPatternPainter extends CustomPainter {
  const MihuuPatternPainter({
    required this.pattern,
    required this.color,
    required this.accentColor,
  });

  final MihuuBackgroundPattern pattern;
  final Color color;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    switch (pattern) {
      case MihuuBackgroundPattern.none:
        return;
      case MihuuBackgroundPattern.pixelGrid:
        _paintPixelGrid(canvas, size);
      case MihuuBackgroundPattern.pawWatermark:
        _paintPawWatermark(canvas, size);
      case MihuuBackgroundPattern.softClouds:
        _paintSoftClouds(canvas, size);
      case MihuuBackgroundPattern.dotGrid:
        _paintDotGrid(canvas, size);
      case MihuuBackgroundPattern.softBokeh:
        _paintSoftBokeh(canvas, size);
      case MihuuBackgroundPattern.nightStars:
        _paintNightStars(canvas, size);
    }
  }

  void _paintPixelGrid(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = color.withValues(alpha: 0.24)
      ..strokeWidth = 1.0;
    const step = 20.0;
    for (var x = 0.0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }
    for (var y = 0.0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }
  }

  void _paintPawWatermark(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withValues(alpha: 0.13);
    const stepX = 116.0;
    const stepY = 124.0;

    for (var row = 0; row * stepY < size.height + stepY; row++) {
      final offsetX = row.isOdd ? stepX * 0.5 : 0.0;
      for (var col = -1; col * stepX < size.width + stepX; col++) {
        final cx = col * stepX + offsetX + 36;
        final cy = row * stepY + 42;
        final angle = ((row + col) % 3 - 1) * 0.22;
        canvas.save();
        canvas.translate(cx, cy);
        canvas.rotate(angle);
        _drawPaw(canvas, paint, 8.5);
        canvas.restore();
      }
    }
  }

  void _drawPaw(Canvas canvas, Paint paint, double radius) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, radius * 0.35),
        width: radius * 1.45,
        height: radius * 1.15,
      ),
      paint,
    );
    const toeOffsets = [
      Offset(-0.78, -0.45),
      Offset(-0.28, -0.85),
      Offset(0.28, -0.85),
      Offset(0.78, -0.45),
    ];
    for (final toe in toeOffsets) {
      canvas.drawCircle(
        Offset(toe.dx * radius, toe.dy * radius),
        radius * 0.34,
        paint,
      );
    }
  }

  void _paintSoftClouds(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withValues(alpha: 0.52);
    final puffOffsets = [
      Offset(size.width * 0.16, size.height * 0.12),
      Offset(size.width * 0.84, size.height * 0.20),
      Offset(size.width * 0.12, size.height * 0.54),
      Offset(size.width * 0.88, size.height * 0.68),
      Offset(size.width * 0.42, size.height * 0.88),
    ];
    for (var i = 0; i < puffOffsets.length; i++) {
      final scale = i.isEven ? 1.0 : 0.78;
      _drawCloud(canvas, puffOffsets[i], 34 * scale, paint);
    }
  }

  void _drawCloud(Canvas canvas, Offset origin, double r, Paint paint) {
    canvas.drawCircle(origin, r * 0.72, paint);
    canvas.drawCircle(origin.translate(r * 0.62, -r * 0.24), r * 0.82, paint);
    canvas.drawCircle(origin.translate(r * 1.32, r * 0.04), r * 0.66, paint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          origin.dx - r * 0.7,
          origin.dy - r * 0.08,
          r * 2.68,
          r * 0.80,
        ),
        Radius.circular(r * 0.42),
      ),
      paint,
    );
  }

  void _paintDotGrid(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withValues(alpha: 0.34);
    const spacing = 24.0;
    for (var y = 16.0; y < size.height; y += spacing) {
      for (var x = 16.0; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), 1.1, paint);
      }
    }
  }

  void _paintSoftBokeh(Canvas canvas, Size size) {
    final orbs = [
      (Offset(size.width * 0.15, size.height * 0.14), 86.0, color, 0.34),
      (Offset(size.width * 0.88, size.height * 0.22), 104.0, accentColor, 0.22),
      (Offset(size.width * 0.22, size.height * 0.68), 96.0, accentColor, 0.18),
      (Offset(size.width * 0.82, size.height * 0.82), 82.0, color, 0.28),
    ];

    for (final (center, radius, orbColor, alpha) in orbs) {
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            orbColor.withValues(alpha: alpha),
            orbColor.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }
  }

  void _paintNightStars(Canvas canvas, Size size) {
    final starPaint = Paint()..color = color.withValues(alpha: 0.48);
    final softStarPaint = Paint()..color = accentColor.withValues(alpha: 0.34);

    // Deterministic pseudo-random stars so paints never flicker across frames.
    for (var i = 0; i < 28; i++) {
      final x = ((math.sin(i * 12.9898) * 43758.5453).abs() % 1.0) * size.width;
      final y = ((math.sin(i * 78.233) * 19341.123).abs() % 1.0) * size.height;
      if (i % 5 == 0) {
        _drawSparkle(canvas, Offset(x, y), 4.5, starPaint);
      } else {
        canvas.drawCircle(
          Offset(x, y),
          i.isEven ? 1.5 : 1.0,
          i % 3 == 0 ? softStarPaint : starPaint,
        );
      }
    }
  }

  void _drawSparkle(Canvas canvas, Offset center, double r, Paint paint) {
    final path = Path()
      ..moveTo(center.dx, center.dy - r)
      ..quadraticBezierTo(center.dx, center.dy, center.dx + r, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + r)
      ..quadraticBezierTo(center.dx, center.dy, center.dx - r, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - r)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant MihuuPatternPainter oldDelegate) {
    return oldDelegate.pattern != pattern ||
        oldDelegate.color != color ||
        oldDelegate.accentColor != accentColor;
  }
}
