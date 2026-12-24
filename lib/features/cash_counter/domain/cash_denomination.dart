class CashDenomination {
  const CashDenomination({
    required this.value,
    required this.label,
    required this.isCoin,
  });

  final int value;
  final String label;
  final bool isCoin;

  static const List<CashDenomination> rupiahDenominations = [
    CashDenomination(value: 100000, label: 'Rp100.000', isCoin: false),
    CashDenomination(value: 50000, label: 'Rp50.000', isCoin: false),
    CashDenomination(value: 20000, label: 'Rp20.000', isCoin: false),
    CashDenomination(value: 10000, label: 'Rp10.000', isCoin: false),
    CashDenomination(value: 5000, label: 'Rp5.000', isCoin: false),
    CashDenomination(value: 2000, label: 'Rp2.000', isCoin: false),
    CashDenomination(value: 1000, label: 'Rp1.000', isCoin: false),
    CashDenomination(value: 500, label: 'Rp500', isCoin: true),
    CashDenomination(value: 200, label: 'Rp200', isCoin: true),
    CashDenomination(value: 100, label: 'Rp100', isCoin: true),
  ];

  static int computeTotal(Map<int, int> counts) {
    var total = 0;
    for (final entry in counts.entries) {
      if (entry.value > 0 && entry.key > 0) {
        total += entry.key * entry.value;
      }
    }
    return total;
  }

  static int computePieceCount(Map<int, int> counts) {
    var total = 0;
    for (final count in counts.values) {
      if (count > 0) total += count;
    }
    return total;
  }

  static String formatBreakdownSummary(
    Map<int, int> counts, {
    bool isEn = false,
  }) {
    final parts = <String>[];
    for (final denom in rupiahDenominations) {
      final qty = counts[denom.value] ?? 0;
      if (qty > 0) {
        parts.add('$qty× ${denom.label}');
      }
    }
    return parts.isEmpty
        ? (isEn ? 'No cash counted yet' : 'Belum ada uang yang dihitung')
        : parts.join(', ');
  }
}
