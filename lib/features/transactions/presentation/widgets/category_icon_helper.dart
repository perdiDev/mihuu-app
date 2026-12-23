import 'package:material_ui/material_ui.dart';

IconData categoryIconFromKey(String? key) {
  return switch (key) {
    'restaurant' => Icons.restaurant_rounded,
    'cookie' => Icons.cookie_rounded,
    'directions_bus' => Icons.directions_bus_rounded,
    'shopping_bag' => Icons.shopping_bag_rounded,
    'receipt_long' => Icons.receipt_long_rounded,
    'account_balance_wallet' => Icons.account_balance_wallet_rounded,
    'star' => Icons.star_rounded,
    'card_giftcard' => Icons.card_giftcard_rounded,
    _ => Icons.more_horiz_rounded,
  };
}
