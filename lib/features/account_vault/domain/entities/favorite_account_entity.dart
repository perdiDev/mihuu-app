enum FavoriteAccountCategory {
  bank('bank', 'Bank'),
  ewallet('ewallet', 'E-Wallet'),
  pln('pln', 'Meteran PLN'),
  wifi('wifi', 'VA WiFi'),
  other('other', 'Lainnya');

  const FavoriteAccountCategory(this.key, this.label);

  final String key;
  final String label;

  static FavoriteAccountCategory fromKey(String key) {
    for (final v in values) {
      if (v.key == key) return v;
    }
    return FavoriteAccountCategory.other;
  }
}

class FavoriteAccountEntity {
  const FavoriteAccountEntity({
    required this.id,
    required this.label,
    required this.category,
    required this.providerName,
    required this.accountNumber,
    this.accountHolder,
    this.notes,
    required this.createdAt,
  });

  final int id;
  final String label;
  final FavoriteAccountCategory category;
  final String providerName;
  final String accountNumber;
  final String? accountHolder;
  final String? notes;
  final DateTime createdAt;
}
