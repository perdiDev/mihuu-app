import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

IconData categoryIconFromKey(String? key) {
  return switch (key) {
    'restaurant' => LucideIcons.utensils,
    'cookie' => LucideIcons.cookie,
    'directions_bus' => LucideIcons.bus,
    'shopping_bag' => LucideIcons.shoppingBag,
    'receipt_long' => LucideIcons.receipt,
    'account_balance_wallet' => LucideIcons.wallet,
    'star' => LucideIcons.star,
    'card_giftcard' => LucideIcons.gift,
    'coffee' => LucideIcons.coffee,
    'fuel' => LucideIcons.fuel,
    'parking' => LucideIcons.circleParking,
    'home' => LucideIcons.house,
    'wifi' => LucideIcons.wifi,
    'music' => LucideIcons.music,
    'tv' => LucideIcons.tv,
    _ => LucideIcons.ellipsis,
  };
}
