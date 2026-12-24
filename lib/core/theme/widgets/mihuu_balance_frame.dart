import 'package:material_ui/material_ui.dart';

import '../mihuu_design_system.dart';
import 'mihuu_decoration_painter.dart';
import 'mihuu_surface_card.dart';

class MihuuBalanceFrame extends StatelessWidget {
  const MihuuBalanceFrame({
    super.key,
    required this.child,
    this.margin = const EdgeInsets.symmetric(horizontal: 16),
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final ds = MihuuDesignSystem.of(context);
    final hasTopEarSpace = ds.heroDecoration == MihuuHeroDecoration.catEars;
    final hasDecoration = ds.heroDecoration != MihuuHeroDecoration.none;

    return Padding(
      padding: margin,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: EdgeInsets.only(
              top: hasTopEarSpace ? 14 : (hasDecoration ? 6 : 0),
            ),
            child: MihuuSurfaceCard(
              padding: padding,
              gradient: ds.heroGradientStart == ds.heroGradientEnd
                  ? null
                  : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [ds.heroGradientStart, ds.heroGradientEnd],
                    ),
              child: child,
            ),
          ),
          if (hasDecoration)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: hasTopEarSpace ? 26 : 24,
              child: IgnorePointer(
                child: CustomPaint(
                  painter: MihuuHeroDecorationPainter(
                    decoration: ds.heroDecoration,
                    primaryColor: ds.decorationPrimary,
                    accentColor: ds.decorationAccent,
                    borderColor: ds.cardBorder,
                    borderWidth: ds.borderWidth,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
