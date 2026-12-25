import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../mihuu_design_system.dart';

class MihuuHeroDecorationPainter extends CustomPainter {
  const MihuuHeroDecorationPainter({
    required this.decoration,
    required this.primaryColor,
    required this.accentColor,
    required this.borderColor,
    required this.borderWidth,
  });

  final MihuuHeroDecoration decoration;
  final Color primaryColor;
  final Color accentColor;
  final Color borderColor;
  final double borderWidth;

  @override
  void paint(Canvas canvas, Size size) {
    switch (decoration) {
      case MihuuHeroDecoration.none:
        return;
      case MihuuHeroDecoration.brutalistStamp:
        _paintBrutalistStamp(canvas, size);
      case MihuuHeroDecoration.pillCapsule:
        _paintPillCapsule(canvas, size);
      case MihuuHeroDecoration.pixelCorner:
        _paintPixelCorner(canvas, size);
      case MihuuHeroDecoration.catEars:
        _paintCatEars(canvas, size);
      case MihuuHeroDecoration.bearEars:
        _paintBearEars(canvas, size);
      case MihuuHeroDecoration.comicSticker:
        _paintComicSticker(canvas, size);
      case MihuuHeroDecoration.fluffyCloud:
        _paintFluffyCloud(canvas, size);
      case MihuuHeroDecoration.washiTape:
        _paintWashiTape(canvas, size);
      case MihuuHeroDecoration.crystalSparkle:
        _paintCrystalSparkle(canvas, size);
      case MihuuHeroDecoration.sleepingMoonCat:
        _paintSleepingMoonCat(canvas, size);
    }
  }

  void _paintBrutalistStamp(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(size.width - 42, 4, 28, 12);
    canvas.drawRect(rect.shift(const Offset(2, 2)), Paint()..color = borderColor);
    canvas.drawRect(rect, Paint()..color = primaryColor);
    canvas.drawRect(
      rect,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = borderWidth.clamp(1.5, 2.5),
    );
  }

  void _paintPillCapsule(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(size.width * 0.5, 10), width: 46, height: 8),
      const Radius.circular(999),
    );
    canvas.drawRRect(
      rrect,
      Paint()..color = primaryColor.withValues(alpha: 0.72),
    );
  }

  void _paintPixelCorner(Canvas canvas, Size size) {
    final main = Paint()..color = accentColor;
    final sub = Paint()..color = primaryColor;
    const p = 5.0;
    final ox = size.width - 32;
    const oy = 6.0;
    canvas.drawRect(Rect.fromLTWH(ox, oy + p, p, p), sub);
    canvas.drawRect(Rect.fromLTWH(ox + p, oy, p, p), main);
    canvas.drawRect(Rect.fromLTWH(ox + p * 2, oy, p, p), main);
    canvas.drawRect(Rect.fromLTWH(ox + p * 2, oy + p, p, p), main);
    canvas.drawRect(Rect.fromLTWH(ox + p * 3, oy + p, p, p), sub);
  }

  void _paintCatEars(Canvas canvas, Size size) {
    final outerPaint = Paint()..color = primaryColor;
    final innerPaint = Paint()..color = accentColor.withValues(alpha: 0.32);

    _drawEar(
      canvas,
      baseCenter: Offset(size.width * 0.24, size.height),
      width: 24,
      height: 18,
      tilt: -0.18,
      outerPaint: outerPaint,
      innerPaint: innerPaint,
    );
    _drawEar(
      canvas,
      baseCenter: Offset(size.width * 0.76, size.height),
      width: 24,
      height: 18,
      tilt: 0.18,
      outerPaint: outerPaint,
      innerPaint: innerPaint,
    );
  }

  void _drawEar(
    Canvas canvas, {
    required Offset baseCenter,
    required double width,
    required double height,
    required double tilt,
    required Paint outerPaint,
    required Paint innerPaint,
  }) {
    canvas.save();
    canvas.translate(baseCenter.dx, baseCenter.dy);
    canvas.rotate(tilt);

    final outer = Path()
      ..moveTo(-width / 2, 0)
      ..quadraticBezierTo(-width * 0.16, -height * 1.15, 0, -height)
      ..quadraticBezierTo(width * 0.16, -height * 1.15, width / 2, 0)
      ..close();
    canvas.drawPath(outer, outerPaint);

    final inner = Path()
      ..moveTo(-width * 0.26, -1)
      ..lineTo(0, -height * 0.66)
      ..lineTo(width * 0.26, -1)
      ..close();
    canvas.drawPath(inner, innerPaint);

    canvas.restore();
  }

  void _paintBearEars(Canvas canvas, Size size) {
    final outerPaint = Paint()..color = primaryColor;
    final innerPaint = Paint()..color = accentColor.withValues(alpha: 0.48);

    for (final fx in [0.24, 0.76]) {
      final center = Offset(size.width * fx, size.height - 2);
      canvas.drawCircle(center, 12.5, outerPaint);
      canvas.drawCircle(center.translate(0, 1.0), 7.2, innerPaint);
    }
  }

  void _paintComicSticker(Canvas canvas, Size size) {
    final center = Offset(size.width - 28, 12);
    final burst = Path();
    const points = 10;
    const outerR = 14.0;
    const innerR = 8.0;
    for (var i = 0; i < points * 2; i++) {
      final r = i.isEven ? outerR : innerR;
      final angle = (math.pi / points) * i - math.pi / 2;
      final x = center.dx + math.cos(angle) * r;
      final y = center.dy + math.sin(angle) * r;
      if (i == 0) {
        burst.moveTo(x, y);
      } else {
        burst.lineTo(x, y);
      }
    }
    burst.close();

    canvas.drawPath(burst, Paint()..color = primaryColor);
    canvas.drawPath(
      burst,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = borderWidth.clamp(1.5, 2.5),
    );
  }

  void _paintFluffyCloud(Canvas canvas, Size size) {
    final fill = Paint()..color = Colors.white.withValues(alpha: 0.88);
    final stroke = Paint()
      ..color = primaryColor.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final base = Offset(size.width - 52, 18);
    final path = Path()
      ..addOval(Rect.fromCircle(center: base, radius: 11))
      ..addOval(Rect.fromCircle(center: base.translate(11, -5), radius: 13))
      ..addOval(Rect.fromCircle(center: base.translate(23, 0), radius: 10));

    canvas.drawPath(path, fill);
    canvas.drawPath(path, stroke);
  }

  void _paintWashiTape(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width * 0.5, 11);
    canvas.rotate(-0.045);

    final rect = Rect.fromCenter(center: Offset.zero, width: 78, height: 18);
    final tapePaint = Paint()..color = primaryColor.withValues(alpha: 0.72);
    canvas.drawRect(rect, tapePaint);

    final stripePaint = Paint()
      ..color = accentColor.withValues(alpha: 0.35)
      ..strokeWidth = 3;
    for (var x = -32.0; x <= 32.0; x += 12) {
      canvas.drawLine(Offset(x - 4, -8), Offset(x + 4, 8), stripePaint);
    }

    canvas.restore();
  }

  void _paintCrystalSparkle(Canvas canvas, Size size) {
    final mainPaint = Paint()..color = accentColor.withValues(alpha: 0.90);
    final subPaint = Paint()..color = primaryColor.withValues(alpha: 0.85);

    _drawFourPointStar(canvas, Offset(size.width - 26, 14), 10, mainPaint);
    _drawFourPointStar(canvas, Offset(size.width - 42, 22), 5.5, subPaint);
    _drawFourPointStar(canvas, Offset(size.width - 14, 24), 4.0, subPaint);
  }

  void _drawFourPointStar(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(center.dx, center.dy, center.dx + radius, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + radius)
      ..quadraticBezierTo(center.dx, center.dy, center.dx - radius, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - radius)
      ..close();
    canvas.drawPath(path, paint);
  }

  void _paintSleepingMoonCat(Canvas canvas, Size size) {
    final moonCenter = Offset(size.width - 30, 14);
    final moonPaint = Paint()..color = accentColor;
    final starPaint = Paint()..color = accentColor.withValues(alpha: 0.72);

    canvas.saveLayer(
      Rect.fromCenter(center: moonCenter, width: 32, height: 32),
      Paint(),
    );
    canvas.drawCircle(moonCenter, 12, moonPaint);
    canvas.drawCircle(
      moonCenter.translate(5, -4),
      10,
      Paint()..blendMode = BlendMode.clear,
    );
    canvas.restore();

    _drawFourPointStar(canvas, moonCenter.translate(-16, -4), 4.0, starPaint);
    _drawFourPointStar(canvas, moonCenter.translate(-22, 7), 2.8, starPaint);
  }

  @override
  bool shouldRepaint(covariant MihuuHeroDecorationPainter oldDelegate) {
    return oldDelegate.decoration != decoration ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.borderWidth != borderWidth;
  }
}
