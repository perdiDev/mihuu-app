import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'bottom_nav_config.dart';

/// Maps pure-Dart [BottomNavTabId] values to presentation icons.
IconData iconForBottomNavTab(BottomNavTabId id) {
  return switch (id) {
    BottomNavTabId.beranda => LucideIcons.house,
    BottomNavTabId.riwayat => LucideIcons.arrowLeftRight,
    BottomNavTabId.budget => LucideIcons.chartPie,
    BottomNavTabId.dashboard => LucideIcons.chartColumn,
    BottomNavTabId.pengaturan => LucideIcons.slidersHorizontal,
    BottomNavTabId.kartu => LucideIcons.walletCards,
    BottomNavTabId.tabungan => LucideIcons.coins,
    BottomNavTabId.langganan => LucideIcons.calendarClock,
    BottomNavTabId.belanja => LucideIcons.shoppingBag,
    BottomNavTabId.antrean => LucideIcons.inbox,
  };
}
