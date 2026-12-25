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
  });

  final Color accentColor;
  final Widget child;
  final bool isHidden;
  final EdgeInsetsGeometry padding;
  final double? borderRadius;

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

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: const [0.0, 0.55, 1.0],
          colors: walletCardGradientColors(accentColor, isHidden: isHidden),
        ),
        borderRadius: radius,
        border: Border.all(
          color: Colors.white.withValues(alpha: isHidden ? 0.12 : 0.18),
          width: 1,
        ),
        boxShadow: shadows,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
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
        ),
      ),
    );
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
