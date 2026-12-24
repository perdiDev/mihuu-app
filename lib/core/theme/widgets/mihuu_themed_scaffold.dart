import 'package:material_ui/material_ui.dart';

import '../mihuu_design_system.dart';
import 'mihuu_pattern_painter.dart';

class MihuuThemedScaffold extends StatelessWidget {
  const MihuuThemedScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.maxContentWidth = 600,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;

  /// Constrains main content width on large screens (tablets/foldables)
  /// so cards and charts remain proportional and comfortable to read.
  final double maxContentWidth;

  @override
  Widget build(BuildContext context) {
    final ds = MihuuDesignSystem.of(context);

    return Scaffold(
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (ds.backgroundPattern != MihuuBackgroundPattern.none)
            IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: MihuuPatternPainter(
                    pattern: ds.backgroundPattern,
                    color: ds.patternColor,
                    accentColor: ds.decorationPrimary,
                  ),
                ),
              ),
            ),
          Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxContentWidth),
              child: body,
            ),
          ),
        ],
      ),
    );
  }
}
