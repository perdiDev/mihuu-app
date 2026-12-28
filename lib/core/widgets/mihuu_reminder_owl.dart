import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/mihuu_design_system.dart';

/// Hero tag shared between the navbar peeking owl and the reminder intro modal
/// so Kuki visibly leaps from the bottom navbar into the modal.
const String mihuuReminderOwlHeroTag = 'mihuu_reminder_owl';

/// Curved arc [RectTween] used when [MihuuReminderOwl] jumps between the
/// bottom navbar and the centered reminder modal.
RectTween mihuuReminderOwlRectTween(Rect? begin, Rect? end) {
  return _BezierOwlRectTween(begin: begin, end: end);
}

class _BezierOwlRectTween extends RectTween {
  _BezierOwlRectTween({super.begin, super.end});

  @override
  Rect? lerp(double t) {
    final b = begin;
    final e = end;
    if (b == null || e == null) return super.lerp(t);

    // Three-beat jump choreography:
    // 0.00-0.56: leap up from navbar past the modal's top edge.
    // 0.56-0.70: brief airy hang-time above the newly opened modal.
    // 0.70-1.00: smooth drop straight into the modal slot.
    final peakX = b.center.dx * 0.15 + e.center.dx * 0.85;
    final peakY = math.min(b.center.dy, e.center.dy) - 132.0;

    final double cx;
    final double cy;
    if (t <= 0.56) {
      final p = Curves.easeOutCubic.transform(t / 0.56);
      final inv = 1.0 - p;
      final ctrlX = (b.center.dx + peakX) * 0.5 + (b.center.dx - e.center.dx) * 0.25;
      final ctrlY = peakY - 22.0;
      cx = inv * inv * b.center.dx + 2 * inv * p * ctrlX + p * p * peakX;
      cy = inv * inv * b.center.dy + 2 * inv * p * ctrlY + p * p * peakY;
    } else if (t <= 0.70) {
      final p = (t - 0.56) / 0.14;
      final bob = math.sin(p * math.pi) * 10.0;
      cx = peakX + (e.center.dx - peakX) * p;
      cy = peakY - bob;
    } else {
      final p = Curves.easeInCubic.transform((t - 0.70) / 0.30);
      cx = e.center.dx;
      cy = peakY + (e.center.dy - peakY) * p;
    }

    final sizeT = Curves.easeOutCubic.transform((t / 0.62).clamp(0.0, 1.0));
    final w = b.width + (e.width - b.width) * sizeT;
    final h = b.height + (e.height - b.height) * sizeT;
    return Rect.fromCenter(center: Offset(cx, cy), width: w, height: h);
  }
}

/// Flight shuttle builder that gives [MihuuReminderOwl] a lively squash,
/// stretch, and tilt synchronized with the jump → hang above modal → drop arc.
Widget buildMihuuReminderOwlFlightShuttle({
  required Animation<double> animation,
  required HeroFlightDirection flightDirection,
}) {
  final isPush = flightDirection == HeroFlightDirection.push;
  return AnimatedBuilder(
    animation: animation,
    builder: (context, child) {
      final raw = animation.value.clamp(0.0, 1.0);
      final p = isPush ? raw : 1.0 - raw;

      double scaleX = 1.0;
      double scaleY = 1.0;
      double tilt = 0.0;

      if (p < 0.56) {
        // Ascending launch: stretched tall with slight playful lean.
        final arch = math.sin((p / 0.56) * math.pi);
        scaleX = 1.0 - 0.11 * arch;
        scaleY = 1.0 + 0.13 * arch;
        tilt = (isPush ? -1.0 : 1.0) * 0.20 * arch;
      } else if (p < 0.70) {
        // Hang-time above the modal: upright and slightly popped for clarity.
        final hang = math.sin(((p - 0.56) / 0.14) * math.pi);
        scaleX = 1.0 + 0.07 * hang;
        scaleY = 1.0 + 0.07 * hang;
        tilt = 0.0;
      } else {
        // Dropping into the modal slot: gentle downward stretch before landing.
        final drop = math.sin(((p - 0.70) / 0.30) * math.pi);
        scaleX = 1.0 - 0.09 * drop;
        scaleY = 1.0 + 0.12 * drop;
        tilt = (isPush ? 1.0 : -1.0) * 0.06 * drop;
      }

      return Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..rotateZ(tilt)
          ..multiply(Matrix4.diagonal3Values(scaleX, scaleY, 1.0)),
        child: child,
      );
    },
    child: const FittedBox(
      fit: BoxFit.contain,
      child: MihuuReminderOwl(
        size: 96,
        showScroll: true,
        animate: false,
        pose: MihuuReminderOwlPose.full,
      ),
    ),
  );
}

/// Visual pose for [MihuuReminderOwl].
enum MihuuReminderOwlPose {
  /// Full body standing with a rolled scroll (used inside intro overlays).
  full,

  /// Half body peeking from behind a navbar rim: one wing raised lifting a
  /// letter/envelope, the other wing reaching down to grip the rim.
  climbingPeek,
}

/// Dedicated custom-painted mini owl messenger ("Kuki") used exclusively for
/// reminder indicators on the bottom navbar and report intro overlays.
///
/// Harmonizes automatically with light/dark themes and respects reduced motion.
class MihuuReminderOwl extends StatefulWidget {
  const MihuuReminderOwl({
    super.key,
    this.size = 28,
    this.showScroll = true,
    this.animate = true,
    this.pose = MihuuReminderOwlPose.full,
  });

  final double size;
  final bool showScroll;
  final bool animate;
  final MihuuReminderOwlPose pose;

  @override
  State<MihuuReminderOwl> createState() => _MihuuReminderOwlState();
}

/// Tiny owl wing-tip / paw drawn on top of the navbar rim so [MihuuReminderOwl]
/// in [MihuuReminderOwlPose.climbingPeek] looks like it is holding onto the bar.
class MihuuReminderOwlGripPaw extends StatelessWidget {
  const MihuuReminderOwlGripPaw({super.key, this.width = 14, this.height = 8});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final wingColor =
        isDark ? const Color(0xFF635275) : const Color(0xFF70554B);
    final outlineColor =
        isDark ? const Color(0xFFD9CEE2) : const Color(0xFF4A3730);
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _GripPawPainter(
          wingColor: wingColor,
          outlineColor: outlineColor,
        ),
      ),
    );
  }
}

class _GripPawPainter extends CustomPainter {
  const _GripPawPainter({
    required this.wingColor,
    required this.outlineColor,
  });

  final Color wingColor;
  final Color outlineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(
      size.width * 0.08,
      size.height * 0.12,
      size.width * 0.84,
      size.height * 0.78,
    );
    final rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(size.height * 0.45),
    );
    canvas.drawRRect(rrect, Paint()..color = wingColor);
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = outlineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25,
    );
  }

  @override
  bool shouldRepaint(covariant _GripPawPainter oldDelegate) {
    return oldDelegate.wingColor != wingColor ||
        oldDelegate.outlineColor != outlineColor;
  }
}

class _MihuuReminderOwlState extends State<MihuuReminderOwl>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant MihuuReminderOwl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (!widget.animate || disableAnimations) {
      _controller.stop();
      _controller.value = 0.0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Warm owl palette that stays crisp on both light and dark surfaces.
    final bodyColor = isDark
        ? const Color(0xFF7D6B8E)
        : const Color(0xFF8C6E63);
    final wingColor = isDark
        ? const Color(0xFF635275)
        : const Color(0xFF70554B);
    final bellyColor = isDark
        ? const Color(0xFFF3ECE6)
        : const Color(0xFFFFF8F0);
    final outlineColor = isDark
        ? const Color(0xFFD9CEE2)
        : const Color(0xFF4A3730);
    final beakColor = const Color(0xFFF2B441);
    final glassColor = isDark
        ? const Color(0xFFF6D27C)
        : const Color(0xFFD6942A);
    final scrollColor = const Color(0xFFFFF5E1);
    final ribbonColor = ds.expenseColor;
    final blushColor = const Color(0xFFF4979C).withValues(alpha: 0.45);

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          // Smooth periodic blink near the end of each cycle.
          double blink = 0.0;
          if (t >= 0.78 && t <= 0.88) {
            final norm = (t - 0.78) / 0.10;
            blink = math.sin(norm * math.pi);
          }
          final breath = math.sin(t * math.pi * 2.0);
          final wingFlutter =
              math.sin(t * math.pi * 4.0) * 0.06;

          return CustomPaint(
            painter: _MiniOwlPainter(
              bodyColor: bodyColor,
              wingColor: wingColor,
              bellyColor: bellyColor,
              outlineColor: outlineColor,
              beakColor: beakColor,
              glassColor: glassColor,
              scrollColor: scrollColor,
              ribbonColor: ribbonColor,
              blushColor: blushColor,
              blink: blink,
              breath: breath,
              wingFlutter: wingFlutter,
              showScroll: widget.showScroll,
              pose: widget.pose,
            ),
          );
        },
      ),
    );
  }
}

class _MiniOwlPainter extends CustomPainter {
  const _MiniOwlPainter({
    required this.bodyColor,
    required this.wingColor,
    required this.bellyColor,
    required this.outlineColor,
    required this.beakColor,
    required this.glassColor,
    required this.scrollColor,
    required this.ribbonColor,
    required this.blushColor,
    required this.blink,
    required this.breath,
    required this.wingFlutter,
    required this.showScroll,
    required this.pose,
  });

  final Color bodyColor;
  final Color wingColor;
  final Color bellyColor;
  final Color outlineColor;
  final Color beakColor;
  final Color glassColor;
  final Color scrollColor;
  final Color ribbonColor;
  final Color blushColor;
  final double blink;
  final double breath;
  final double wingFlutter;
  final bool showScroll;
  final MihuuReminderOwlPose pose;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final strokeW = (w * 0.045).clamp(0.9, 2.6);

    final outlinePaint = Paint()
      ..color = outlineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final bodyPaint = Paint()..color = bodyColor;
    final wingPaint = Paint()..color = wingColor;
    final bellyPaint = Paint()..color = bellyColor;

    // Gentle vertical breathing offset.
    canvas.save();
    canvas.translate(0, breath * h * 0.015);
    if (pose == MihuuReminderOwlPose.climbingPeek) {
      // Curious slight lean while peeking from behind the navbar.
      canvas.translate(w * 0.5, h * 0.65);
      canvas.rotate(-0.08 + breath * 0.04);
      canvas.translate(-w * 0.5, -h * 0.65);
    }

    // Ear tufts.
    final leftEar = Path()
      ..moveTo(w * 0.24, h * 0.26)
      ..quadraticBezierTo(w * 0.16, h * 0.06, w * 0.34, h * 0.18)
      ..close();
    final rightEar = Path()
      ..moveTo(w * 0.76, h * 0.26)
      ..quadraticBezierTo(w * 0.84, h * 0.06, w * 0.66, h * 0.18)
      ..close();
    canvas.drawPath(leftEar, bodyPaint);
    canvas.drawPath(leftEar, outlinePaint);
    canvas.drawPath(rightEar, bodyPaint);
    canvas.drawPath(rightEar, outlinePaint);

    // Little perched feet (hidden when lower body is behind navbar).
    if (pose == MihuuReminderOwlPose.full) {
      final footPaint = Paint()
        ..color = beakColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = (w * 0.065).clamp(1.4, 4.2)
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(w * 0.38, h * 0.87), Offset(w * 0.35, h * 0.94), footPaint);
      canvas.drawLine(Offset(w * 0.42, h * 0.87), Offset(w * 0.42, h * 0.94), footPaint);
      canvas.drawLine(Offset(w * 0.58, h * 0.87), Offset(w * 0.58, h * 0.94), footPaint);
      canvas.drawLine(Offset(w * 0.62, h * 0.87), Offset(w * 0.65, h * 0.94), footPaint);
    }

    // Main plump body.
    final bodyRect = Rect.fromCenter(
      center: Offset(w * 0.50, h * 0.54),
      width: w * 0.68,
      height: h * 0.68,
    );
    final bodyRRect = RRect.fromRectAndRadius(
      bodyRect,
      Radius.circular(w * 0.34),
    );
    canvas.drawRRect(bodyRRect, bodyPaint);
    canvas.drawRRect(bodyRRect, outlinePaint);

    // Cream belly.
    final bellyRect = Rect.fromCenter(
      center: Offset(w * 0.50, h * 0.69),
      width: w * 0.40,
      height: h * 0.28,
    );
    canvas.drawOval(bellyRect, bellyPaint);

    // Subtle chest feather chevrons (visible cleanly at medium/large sizes).
    if (w >= 40) {
      final featherPaint = Paint()
        ..color = bodyColor.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = (w * 0.025).clamp(1.0, 2.0)
        ..strokeCap = StrokeCap.round;
      for (final fx in [0.43, 0.50, 0.57]) {
        final p = Path()
          ..moveTo(w * (fx - 0.025), h * 0.68)
          ..quadraticBezierTo(w * fx, h * 0.71, w * (fx + 0.025), h * 0.68);
        canvas.drawPath(p, featherPaint);
      }
      for (final fx in [0.465, 0.535]) {
        final p = Path()
          ..moveTo(w * (fx - 0.025), h * 0.74)
          ..quadraticBezierTo(w * fx, h * 0.77, w * (fx + 0.025), h * 0.74);
        canvas.drawPath(p, featherPaint);
      }
    }

    if (pose == MihuuReminderOwlPose.full) {
      // Left wing.
      canvas.save();
      canvas.translate(w * 0.19, h * 0.48);
      canvas.rotate(-wingFlutter);
      final leftWing = Rect.fromCenter(
        center: Offset(0, h * 0.10),
        width: w * 0.16,
        height: h * 0.30,
      );
      canvas.drawOval(leftWing, wingPaint);
      canvas.drawOval(leftWing, outlinePaint);
      canvas.restore();

      // Right wing (holding scroll when enabled).
      canvas.save();
      canvas.translate(w * 0.81, h * 0.48);
      canvas.rotate(wingFlutter);
      final rightWing = Rect.fromCenter(
        center: Offset(0, h * 0.10),
        width: w * 0.16,
        height: h * 0.30,
      );
      canvas.drawOval(rightWing, wingPaint);
      canvas.drawOval(rightWing, outlinePaint);
      canvas.restore();
    } else {
      // Left wing reaching forward to hold onto the navbar rim.
      canvas.save();
      canvas.translate(w * 0.21, h * 0.56);
      canvas.rotate(0.45);
      final gripWing = Rect.fromCenter(
        center: Offset(0, h * 0.09),
        width: w * 0.17,
        height: h * 0.26,
      );
      canvas.drawOval(gripWing, wingPaint);
      canvas.drawOval(gripWing, outlinePaint);
      canvas.restore();

      // Right wing raised high, waving/lifting a letter envelope!
      final waveAngle = -2.05 + wingFlutter * 2.2;
      canvas.save();
      canvas.translate(w * 0.79, h * 0.46);
      canvas.rotate(waveAngle);
      final raisedWing = Rect.fromCenter(
        center: Offset(0, h * 0.13),
        width: w * 0.17,
        height: h * 0.28,
      );
      canvas.drawOval(raisedWing, wingPaint);
      canvas.drawOval(raisedWing, outlinePaint);

      // Cute white envelope/letter held up at the tip of the raised wing.
      canvas.translate(0, h * 0.29);
      canvas.rotate(-waveAngle + 0.16);
      final envRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: w * 0.36,
          height: h * 0.26,
        ),
        Radius.circular(w * 0.04),
      );
      canvas.drawRRect(envRect, Paint()..color = const Color(0xFFFFFCF5));
      canvas.drawRRect(envRect, outlinePaint);
      // Envelope flap V-line.
      final flap = Path()
        ..moveTo(-w * 0.17, -h * 0.11)
        ..lineTo(0, h * 0.02)
        ..lineTo(w * 0.17, -h * 0.11);
      canvas.drawPath(
        flap,
        Paint()
          ..color = outlineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = (strokeW * 0.8).clamp(0.8, 1.8)
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      // Tiny wax seal dot on the envelope flap.
      canvas.drawCircle(
        Offset(0, h * 0.025),
        w * 0.048,
        Paint()..color = ribbonColor,
      );
      canvas.restore();
    }

    // Facial discs.
    final leftDiscCenter = Offset(w * 0.38, h * 0.44);
    final rightDiscCenter = Offset(w * 0.62, h * 0.44);
    final discRadius = w * 0.155;
    canvas.drawCircle(leftDiscCenter, discRadius, bellyPaint);
    canvas.drawCircle(rightDiscCenter, discRadius, bellyPaint);

    // Rosy cheek blushes.
    final blushPaint = Paint()..color = blushColor;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.29, h * 0.54),
        width: w * 0.10,
        height: h * 0.055,
      ),
      blushPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.71, h * 0.54),
        width: w * 0.10,
        height: h * 0.055,
      ),
      blushPaint,
    );

    // Expressive eyes with periodic blink.
    final eyePaint = Paint()..color = const Color(0xFF2B211E);
    final glintPaint = Paint()..color = const Color(0xFFFFFFFF);
    final eyeR = w * 0.068;
    if (blink > 0.55) {
      final closedPaint = Paint()
        ..color = const Color(0xFF2B211E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = (w * 0.048).clamp(1.2, 2.8)
        ..strokeCap = StrokeCap.round;
      for (final c in [leftDiscCenter, rightDiscCenter]) {
        final arc = Path()
          ..moveTo(c.dx - eyeR, c.dy + eyeR * 0.1)
          ..quadraticBezierTo(c.dx, c.dy + eyeR * 0.75, c.dx + eyeR, c.dy + eyeR * 0.1);
        canvas.drawPath(arc, closedPaint);
      }
    } else {
      for (final c in [leftDiscCenter, rightDiscCenter]) {
        canvas.drawCircle(c, eyeR, eyePaint);
        canvas.drawCircle(
          Offset(c.dx - eyeR * 0.3, c.dy - eyeR * 0.3),
          eyeR * 0.33,
          glintPaint,
        );
      }
    }

    // Thin round scholar glasses.
    final glassPaint = Paint()
      ..color = glassColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.036).clamp(1.0, 2.4)
      ..strokeCap = StrokeCap.round;
    final glassR = discRadius * 0.86;
    canvas.drawCircle(leftDiscCenter, glassR, glassPaint);
    canvas.drawCircle(rightDiscCenter, glassR, glassPaint);
    canvas.drawLine(
      Offset(leftDiscCenter.dx + glassR, leftDiscCenter.dy),
      Offset(rightDiscCenter.dx - glassR, rightDiscCenter.dy),
      glassPaint,
    );

    // Golden triangular beak.
    final beak = Path()
      ..moveTo(w * 0.46, h * 0.50)
      ..lineTo(w * 0.54, h * 0.50)
      ..lineTo(w * 0.50, h * 0.575)
      ..close();
    canvas.drawPath(beak, Paint()..color = beakColor);
    canvas.drawPath(beak, outlinePaint);

    // Mini rolled report scroll tucked at the right side (full pose only).
    if (showScroll && pose == MihuuReminderOwlPose.full) {
      canvas.save();
      canvas.translate(w * 0.82, h * 0.65);
      canvas.rotate(-0.42);
      final scrollRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: w * 0.18,
          height: h * 0.30,
        ),
        Radius.circular(w * 0.055),
      );
      canvas.drawRRect(scrollRect, Paint()..color = scrollColor);
      canvas.drawRRect(scrollRect, outlinePaint);
      // Ribbon tie around the scroll.
      final ribbonRect = Rect.fromCenter(
        center: Offset.zero,
        width: w * 0.19,
        height: h * 0.07,
      );
      canvas.drawRect(ribbonRect, Paint()..color = ribbonColor);
      canvas.restore();
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MiniOwlPainter oldDelegate) {
    return oldDelegate.blink != blink ||
        oldDelegate.breath != breath ||
        oldDelegate.wingFlutter != wingFlutter ||
        oldDelegate.bodyColor != bodyColor ||
        oldDelegate.outlineColor != outlineColor ||
        oldDelegate.ribbonColor != ribbonColor ||
        oldDelegate.showScroll != showScroll ||
        oldDelegate.pose != pose;
  }
}
