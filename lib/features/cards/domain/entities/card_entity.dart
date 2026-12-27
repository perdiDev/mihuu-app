enum CardType {
  cash(label: 'Cash', defaultIconKey: 'payments'),
  savings(label: 'Tabungan', defaultIconKey: 'savings'),
  bank(label: 'Bank', defaultIconKey: 'account_balance'),
  ewallet(label: 'E-Wallet', defaultIconKey: 'account_balance_wallet'),
  paylater(label: 'PayLater / Kredit', defaultIconKey: 'credit_card'),
  other(label: 'Lainnya', defaultIconKey: 'credit_card');

  const CardType({
    required this.label,
    required this.defaultIconKey,
  });

  final String label;
  final String defaultIconKey;

  bool get isPaylater => this == CardType.paylater;
}

class CardEntity {
  const CardEntity({
    required this.id,
    required this.name,
    required this.kind,
    required this.initialBalance,
    this.creditLimit = 0,
    this.billingDay,
    this.dueDay,
    required this.colorHex,
    required this.iconKey,
    required this.isDefault,
    this.isHidden = false,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String name;
  final CardType kind;
  final int initialBalance;
  final int creditLimit;
  final int? billingDay;
  final int? dueDay;
  final int colorHex;
  final String iconKey;
  final bool isDefault;
  final bool isHidden;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isPaylater => kind == CardType.paylater;
}

class CardBalanceSummary {
  const CardBalanceSummary({
    required this.card,
    required this.totalIncome,
    required this.totalExpense,
  });

  final CardEntity card;
  final int totalIncome;
  final int totalExpense;

  int get currentBalance => card.initialBalance + totalIncome - totalExpense;
}

class CardTransactionTotals {
  const CardTransactionTotals({
    required this.cardId,
    required this.totalIncome,
    required this.totalExpense,
  });

  final int cardId;
  final int totalIncome;
  final int totalExpense;
}
