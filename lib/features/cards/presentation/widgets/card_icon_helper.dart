import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

IconData cardIconFromKey(String? key) {
  return switch (key) {
    'payments' => LucideIcons.banknote,
    'savings' => LucideIcons.piggyBank,
    'account_balance' => LucideIcons.landmark,
    'account_balance_wallet' => LucideIcons.wallet,
    'credit_card' => LucideIcons.creditCard,
    'wallet' => LucideIcons.wallet,
    'star' => LucideIcons.star,
    _ => LucideIcons.creditCard,
  };
}

const List<({String key, String label})> cardIconChoices = [
  (key: 'payments', label: 'Cash'),
  (key: 'savings', label: 'Tabungan'),
  (key: 'account_balance', label: 'Bank'),
  (key: 'account_balance_wallet', label: 'E-Wallet'),
  (key: 'credit_card', label: 'Kartu'),
  (key: 'star', label: 'Target'),
];

const List<int> cardColorChoices = [
  0xFF2E6F4E,
  0xFF3B6EA5,
  0xFF8C6FB8,
  0xFFB85D72,
  0xFFC97B3A,
  0xFF2F7E82,
  0xFF475569,
  0xFF18181B,
];
