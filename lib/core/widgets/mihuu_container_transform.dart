import 'package:material_ui/material_ui.dart';

/// Opens a destination page with an organic container-transform animation that
/// expands smoothly from [sourceContext]'s widget bounds to fill the screen.
Future<T?> pushMihuuContainerTransform<T>(
  BuildContext sourceContext, {
  required WidgetBuilder builder,
  Color? surfaceColor,
  double startRadius = 20,
  Duration duration = const Duration(milliseconds: 340),
}) {
  Rect? sourceRect;
  final renderObject = sourceContext.findRenderObject();
  if (renderObject is RenderBox && renderObject.hasSize) {
    final offset = renderObject.localToGlobal(Offset.zero);
    sourceRect = offset & renderObject.size;
  }

  return Navigator.of(sourceContext, rootNavigator: true).push<T>(
    MihuuContainerTransformRoute<T>(
      builder: builder,
      sourceRect: sourceRect,
      surfaceColor: surfaceColor,
      startRadius: startRadius,
      transitionDuration: duration,
    ),
  );
}

class MihuuContainerTransformRoute<T> extends PageRoute<T> {
  MihuuContainerTransformRoute({
    required this.builder,
    this.sourceRect,
    this.surfaceColor,
    this.startRadius = 20,
    this.transitionDuration = const Duration(milliseconds: 340),
    super.settings,
  });

  final WidgetBuilder builder;
  final Rect? sourceRect;
  final Color? surfaceColor;
  final double startRadius;

  @override
  final Duration transitionDuration;

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 260);

  @override
  Color? get barrierColor => Colors.black.withValues(alpha: 0.14);

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return builder(context);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    final size = MediaQuery.sizeOf(context);
    final origin = sourceRect ??
        Rect.fromCenter(
          center: Offset(size.width / 2, size.height * 0.45),
          width: size.width * 0.85,
          height: 110,
        );

    final fullRect = Offset.zero & size;
    final currentRect = Rect.lerp(origin, fullRect, curved.value) ?? fullRect;
    final currentRadius = startRadius * (1.0 - curved.value);
    final bg = surfaceColor ?? Theme.of(context).scaffoldBackgroundColor;

    return Stack(
      children: [
        Positioned.fromRect(
          rect: currentRect,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(currentRadius),
            child: DecoratedBox(
              decoration: BoxDecoration(color: bg),
              child: OverflowBox(
                alignment: Alignment.topCenter,
                minWidth: size.width,
                maxWidth: size.width,
                minHeight: size.height,
                maxHeight: size.height,
                child: FadeTransition(
                  opacity: CurvedAnimation(
                    parent: animation,
                    curve: const Interval(0.18, 1.0, curve: Curves.easeOut),
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
