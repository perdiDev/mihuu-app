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

/// Listens to vertical scroll updates and hides/shows the bottom navigation bar.
class MihuuHideOnScrollListener extends ConsumerWidget {
  const MihuuHideOnScrollListener({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return NotificationListener<UserScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.axis != Axis.vertical) return false;
        if (notification.metrics.pixels <= 16) {
          ref.read(bottomNavVisibleProvider.notifier).show();
          return false;
        }
        final direction = notification.direction;
        if (direction == ScrollDirection.reverse) {
          ref.read(bottomNavVisibleProvider.notifier).hide();
        } else if (direction == ScrollDirection.forward) {
          ref.read(bottomNavVisibleProvider.notifier).show();
        }
        return false;
      },
      child: child,
    );
  }
}
