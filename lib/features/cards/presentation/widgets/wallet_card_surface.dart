import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/mihuu_design_system.dart';

/// Builds a refined three-stop gradient from [base] that keeps white card
/// typography readable across all wallet colors and hidden states.
List<Color> walletCardGradientColors(Color base, {required bool isHidden}) {
  final hsl = HSLColor.fromColor(base);

  if (isHidden) {
    final mutedSat = (hsl.saturation * 0.35).clamp(0.0, 0.25);
    return [
      hsl.withSaturation(mutedSat).withLightness(0.32).toColor(),
      hsl.withSaturation(mutedSat).withLightness(0.26).toColor(),
      hsl.withSaturation(mutedSat).withLightness(0.20).toColor(),
    ];
  }

  if (hsl.lightness < 0.14) {
    final topL = (hsl.lightness + 0.10).clamp(0.08, 0.22);
    final midL = (hsl.lightness + 0.03).clamp(0.05, 0.16);
    final botL = (hsl.lightness - 0.02).clamp(0.04, 0.12);
    return [
      hsl.withLightness(topL).toColor(),
      hsl.withLightness(midL).toColor(),
      hsl.withLightness(botL).toColor(),
    ];
  }

  final refinedSat = hsl.saturation.clamp(0.0, 0.62);
  final topL = (hsl.lightness + 0.04).clamp(0.24, 0.42);
  final midL = hsl.lightness.clamp(0.22, 0.36);
  final botL = (hsl.lightness - 0.08).clamp(0.14, 0.27);
  return [
    hsl.withSaturation(refinedSat).withLightness(topL).toColor(),
    hsl.withSaturation(refinedSat).withLightness(midL).toColor(),
    hsl.withSaturation(refinedSat).withLightness(botL).toColor(),
  ];
}

class WalletCardSurface extends StatelessWidget {
  const WalletCardSurface({
    super.key,
    required this.accentColor,
    required this.child,
    this.isHidden = false,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius,
    this.topRightNotchSize,
  });

  final Color accentColor;
  final Widget child;
  final bool isHidden;
  final EdgeInsetsGeometry padding;
  final double? borderRadius;
  final double? topRightNotchSize;

  @override
  Widget build(BuildContext context) {
    final ds = MihuuDesignSystem.of(context);
    final effectiveRadius = borderRadius ?? ds.cardRadius.clamp(18.0, 24.0);
    final radius = BorderRadius.circular(effectiveRadius);

    final shadows = switch (ds.shadowStyle) {
      MihuuShadowStyle.flat => const <BoxShadow>[],
      MihuuShadowStyle.hardOffset => ds.cardShadows,
      MihuuShadowStyle.softDiffused || MihuuShadowStyle.subtleGlow => [
          BoxShadow(
            color: accentColor.withValues(alpha: isHidden ? 0.14 : 0.26),
            blurRadius: 18,
            spreadRadius: -4,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
    };

    final gradientColors = walletCardGradientColors(
      accentColor,
      isHidden: isHidden,
    );
    final borderColor = Colors.white.withValues(alpha: isHidden ? 0.12 : 0.18);
    final notchSize = topRightNotchSize;

    final innerContent = Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _WalletCardPatternPainter(isHidden: isHidden),
            ),
          ),
        ),
        Padding(
          padding: padding,
          child: child,
        ),
      ],
    );

    if (notchSize != null && notchSize > 0) {
      final clipper = _NotchedWalletCardClipper(
        radius: effectiveRadius,
        notchSize: notchSize,
      );
      return CustomPaint(
        painter: _NotchedWalletCardPainter(
          radius: effectiveRadius,
          notchSize: notchSize,
          gradientColors: gradientColors,
          borderColor: borderColor,
          shadows: shadows,
        ),
        child: ClipPath(
          clipper: clipper,
          child: innerContent,
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: const [0.0, 0.55, 1.0],
          colors: gradientColors,
        ),
        borderRadius: radius,
        border: Border.all(
          color: borderColor,
          width: 1,
        ),
        boxShadow: shadows,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: innerContent,
      ),
    );
  }
}

Path _buildNotchedWalletCardPath(
  Size size, {
  required double radius,
  required double notchSize,
}) {
  final w = size.width;
  final h = size.height;
  final r = radius.clamp(8.0, h * 0.4);
  final n = notchSize.clamp(36.0, h * 0.65);
  final shoulder = (n * 0.38).clamp(16.0, 26.0);
  final innerR = n - shoulder;

  return Path()
    ..moveTo(r, 0)
    ..lineTo(w - n - shoulder, 0)
    ..quadraticBezierTo(w - n, 0, w - n, shoulder)
    ..arcToPoint(
      Offset(w - shoulder, n),
      radius: Radius.circular(innerR),
      clockwise: false,
    )
    ..quadraticBezierTo(w, n, w, n + shoulder)
    ..lineTo(w, h - r)
    ..quadraticBezierTo(w, h, w - r, h)
    ..lineTo(r, h)
    ..quadraticBezierTo(0, h, 0, h - r)
    ..lineTo(0, r)
    ..quadraticBezierTo(0, 0, r, 0)
    ..close();
}

class _NotchedWalletCardClipper extends CustomClipper<Path> {
  const _NotchedWalletCardClipper({
    required this.radius,
    required this.notchSize,
  });

  final double radius;
  final double notchSize;

  @override
  Path getClip(Size size) {
    return _buildNotchedWalletCardPath(
      size,
      radius: radius,
      notchSize: notchSize,
    );
  }

  @override
  bool shouldReclip(covariant _NotchedWalletCardClipper oldClipper) {
    return oldClipper.radius != radius || oldClipper.notchSize != notchSize;
  }
}

class _NotchedWalletCardPainter extends CustomPainter {
  const _NotchedWalletCardPainter({
    required this.radius,
    required this.notchSize,
    required this.gradientColors,
    required this.borderColor,
    required this.shadows,
  });

  final double radius;
  final double notchSize;
  final List<Color> gradientColors;
  final Color borderColor;
  final List<BoxShadow> shadows;

  @override
  void paint(Canvas canvas, Size size) {
    final path = _buildNotchedWalletCardPath(
      size,
      radius: radius,
      notchSize: notchSize,
    );

    for (final shadow in shadows) {
      final shadowPaint = shadow.toPaint();
      canvas.save();
      canvas.translate(shadow.offset.dx, shadow.offset.dy);
      canvas.drawPath(path, shadowPaint);
      canvas.restore();
    }

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: const [0.0, 0.55, 1.0],
        colors: gradientColors,
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, fillPaint);

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _NotchedWalletCardPainter oldDelegate) {
    return oldDelegate.radius != radius ||
        oldDelegate.notchSize != notchSize ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.gradientColors != gradientColors ||
        oldDelegate.shadows != shadows;
  }
}

class _WalletCardPatternPainter extends CustomPainter {
  const _WalletCardPatternPainter({required this.isHidden});

  final bool isHidden;

  @override
  void paint(Canvas canvas, Size size) {
    final topCirclePaint = Paint()
      ..color = Colors.white.withValues(alpha: isHidden ? 0.045 : 0.07)
      ..style = PaintingStyle.fill;
    final bottomCirclePaint = Paint()
      ..color = Colors.white.withValues(alpha: isHidden ? 0.03 : 0.045)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(size.width * 0.92, size.height * 0.08),
      size.height * 0.62,
      topCirclePaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.78, size.height * 0.96),
      size.height * 0.48,
      bottomCirclePaint,
    );

    final sheenPath = Path()
      ..moveTo(size.width * 0.18, 0)
      ..lineTo(size.width * 0.46, 0)
      ..lineTo(size.width * 0.22, size.height)
      ..lineTo(-size.width * 0.06, size.height)
      ..close();

    final sheenPaint = Paint()
      ..color = Colors.white.withValues(alpha: isHidden ? 0.02 : 0.035)
      ..style = PaintingStyle.fill;
    canvas.drawPath(sheenPath, sheenPaint);
  }

  @override
  bool shouldRepaint(covariant _WalletCardPatternPainter oldDelegate) {
    return oldDelegate.isHidden != isHidden;
  }
}
