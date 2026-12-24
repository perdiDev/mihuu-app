import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class CategoryIconOption {
  const CategoryIconOption({
    required this.key,
    required this.label,
    required this.icon,
  });

  final String key;
  final String label;
  final IconData icon;
}

const List<CategoryIconOption> kCategoryIconOptions = [
  CategoryIconOption(key: 'restaurant', label: 'Makan', icon: LucideIcons.utensils),
  CategoryIconOption(key: 'cookie', label: 'Jajan', icon: LucideIcons.cookie),
  CategoryIconOption(key: 'coffee', label: 'Kopi', icon: LucideIcons.coffee),
  CategoryIconOption(key: 'directions_bus', label: 'Transport', icon: LucideIcons.bus),
  CategoryIconOption(key: 'fuel', label: 'Bensin', icon: LucideIcons.fuel),
  CategoryIconOption(key: 'parking', label: 'Parkir', icon: LucideIcons.circleParking),
  CategoryIconOption(key: 'shopping_bag', label: 'Belanja', icon: LucideIcons.shoppingBag),
  CategoryIconOption(key: 'shopping_cart', label: 'Groceries', icon: LucideIcons.shoppingCart),
  CategoryIconOption(key: 'receipt_long', label: 'Tagihan', icon: LucideIcons.receipt),
  CategoryIconOption(key: 'wifi', label: 'Internet', icon: LucideIcons.wifi),
  CategoryIconOption(key: 'home', label: 'Rumah', icon: LucideIcons.house),
  CategoryIconOption(key: 'health', label: 'Kesehatan', icon: LucideIcons.heartPulse),
  CategoryIconOption(key: 'sparkles', label: 'Perawatan', icon: LucideIcons.sparkles),
  CategoryIconOption(key: 'music', label: 'Hiburan', icon: LucideIcons.music),
  CategoryIconOption(key: 'tv', label: 'Streaming', icon: LucideIcons.tv),
  CategoryIconOption(key: 'book', label: 'Belajar', icon: LucideIcons.bookOpen),
  CategoryIconOption(key: 'heart', label: 'Donasi', icon: LucideIcons.heart),
  CategoryIconOption(key: 'plane', label: 'Travel', icon: LucideIcons.plane),
  CategoryIconOption(key: 'account_balance_wallet', label: 'Gaji', icon: LucideIcons.wallet),
  CategoryIconOption(key: 'star', label: 'Bonus', icon: LucideIcons.star),
  CategoryIconOption(key: 'briefcase', label: 'Freelance', icon: LucideIcons.briefcase),
  CategoryIconOption(key: 'store', label: 'Usaha', icon: LucideIcons.store),
  CategoryIconOption(key: 'trending_up', label: 'Investasi', icon: LucideIcons.trendingUp),
  CategoryIconOption(key: 'coins', label: 'Cashback', icon: LucideIcons.coins),
  CategoryIconOption(key: 'card_giftcard', label: 'Hadiah', icon: LucideIcons.gift),
  CategoryIconOption(key: 'more_horiz', label: 'Lainnya', icon: LucideIcons.ellipsis),
];

IconData categoryIconFromKey(String? key) {
  return switch (key) {
    'restaurant' => LucideIcons.utensils,
    'cookie' => LucideIcons.cookie,
    'directions_bus' => LucideIcons.bus,
    'shopping_bag' => LucideIcons.shoppingBag,
    'shopping_cart' => LucideIcons.shoppingCart,
    'receipt_long' => LucideIcons.receipt,
    'account_balance_wallet' => LucideIcons.wallet,
    'star' => LucideIcons.star,
    'card_giftcard' => LucideIcons.gift,
    'coffee' => LucideIcons.coffee,
    'fuel' => LucideIcons.fuel,
    'parking' => LucideIcons.circleParking,
    'home' => LucideIcons.house,
    'wifi' => LucideIcons.wifi,
    'health' => LucideIcons.heartPulse,
    'sparkles' => LucideIcons.sparkles,
    'music' => LucideIcons.music,
    'tv' => LucideIcons.tv,
    'book' => LucideIcons.bookOpen,
    'heart' => LucideIcons.heart,
    'plane' => LucideIcons.plane,
    'briefcase' => LucideIcons.briefcase,
    'store' => LucideIcons.store,
    'trending_up' => LucideIcons.trendingUp,
    'coins' => LucideIcons.coins,
    _ => LucideIcons.ellipsis,
  };
}
