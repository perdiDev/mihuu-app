import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

IconData savingsIconFromKey(String? key) {
  return switch (key) {
    'plane' => LucideIcons.plane,
    'sparkles' => LucideIcons.sparkles,
    'music' => LucideIcons.music,
    'gem' => LucideIcons.gem,
    'smartphone' => LucideIcons.smartphone,
    'heart' => LucideIcons.heart,
    'house' => LucideIcons.house,
    'piggy_bank' => LucideIcons.piggyBank,
    _ => LucideIcons.piggyBank,
  };
}

const List<({String key, String label})> savingsIconChoices = [
  (key: 'piggy_bank', label: 'Celengan'),
  (key: 'plane', label: 'Liburan'),
  (key: 'sparkles', label: 'Skincare'),
  (key: 'music', label: 'Konser'),
  (key: 'smartphone', label: 'Gadget'),
  (key: 'gem', label: 'Wishlist'),
  (key: 'house', label: 'Rumah'),
  (key: 'heart', label: 'Hadiah'),
];

const List<int> savingsColorChoices = [
  0xFF2E6F4E,
  0xFF3B6EA5,
  0xFF8C6FB8,
  0xFFC94A6A,
  0xFFD9822B,
  0xFF2F7E82,
  0xFF52525B,
];
