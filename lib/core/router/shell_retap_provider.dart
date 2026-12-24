import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'bottom_nav_config.dart';

/// Incremented whenever the user re-taps an already-active shell tab so the
/// visible screen can smoothly scroll back to the top.
class ShellTabRetapNotifier
    extends Notifier<({BottomNavTabId? tabId, int count})> {
  @override
  ({BottomNavTabId? tabId, int count}) build() => (tabId: null, count: 0);

  void notifyRetap(BottomNavTabId tabId) {
    state = (tabId: tabId, count: state.count + 1);
  }
}

final shellTabRetapProvider =
    NotifierProvider<ShellTabRetapNotifier, ({BottomNavTabId? tabId, int count})>(
  ShellTabRetapNotifier.new,
);
