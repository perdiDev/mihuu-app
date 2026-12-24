import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class BottomNavVisibilityNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void show() {
    if (!state) state = true;
  }

  void hide() {
    if (state) state = false;
  }
}

final bottomNavVisibleProvider =
    NotifierProvider<BottomNavVisibilityNotifier, bool>(
  BottomNavVisibilityNotifier.new,
);

/// Listens to vertical scroll updates and hides/shows the bottom navigation bar
/// with immediate responsiveness to small scroll movements.
class MihuuHideOnScrollListener extends ConsumerWidget {
  const MihuuHideOnScrollListener({
    super.key,
    required this.child,
  });

  final Widget child;

  static const double _topRevealThreshold = 8.0;
  static const double _deltaSensitivity = 2.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.axis != Axis.vertical) return false;
        final notifier = ref.read(bottomNavVisibleProvider.notifier);

        if (notification.metrics.pixels <= _topRevealThreshold) {
          notifier.show();
          return false;
        }

        if (notification is ScrollUpdateNotification) {
          final delta = notification.scrollDelta;
          if (delta == null) return false;
          if (delta > _deltaSensitivity) {
            notifier.hide();
          } else if (delta < -_deltaSensitivity) {
            notifier.show();
          }
        } else if (notification is UserScrollNotification) {
          if (notification.direction == ScrollDirection.reverse) {
            notifier.hide();
          } else if (notification.direction == ScrollDirection.forward) {
            notifier.show();
          }
        }
        return false;
      },
      child: child,
    );
  }
}

/// Smoothly animates a floating action button vertically in sync with
/// [bottomNavVisibleProvider] so it drops down when the bottom nav hides.
class MihuuDynamicFabPosition extends ConsumerWidget {
  const MihuuDynamicFabPosition({
    super.key,
    required this.visibleBottom,
    required this.hiddenBottom,
    required this.child,
    this.right = 4.0,
    this.isShellTab = true,
  });

  final double visibleBottom;
  final double hiddenBottom;
  final double right;
  final bool isShellTab;
  final Widget child;

  static const Duration animationDuration = Duration(milliseconds: 260);
  static const Curve animationCurve = Curves.easeOutCubic;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final navVisible = isShellTab ? ref.watch(bottomNavVisibleProvider) : false;
    final targetBottom = navVisible ? visibleBottom : hiddenBottom;

    return AnimatedPadding(
      duration: animationDuration,
      curve: animationCurve,
      padding: EdgeInsets.only(right: right, bottom: targetBottom),
      child: child,
    );
  }
}
