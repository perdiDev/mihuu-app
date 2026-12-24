/// Pure Dart integer-safe converter that expresses a Rupiah amount
/// in terms of a user's favorite everyday item (e.g. "12 gelas es kopi").
class RealityCheckHelper {
  const RealityCheckHelper._();

  static const String defaultLabel = 'gelas es kopi';
  static const int defaultUnitPrice = 20000;

  static const List<({String label, int price})> presets = [
    (label: 'gelas es kopi', price: 20000),
    (label: 'porsi ayam geprek', price: 25000),
    (label: 'cup boba', price: 28000),
    (label: 'bungkus mie instan', price: 4000),
    (label: 'mangkok seblak', price: 18000),
    (label: 'tiket bioskop', price: 45000),
  ];

  /// Returns a cute Indonesian comparison string, or `null` when
  /// [amount] is smaller than one unit or [unitPrice] is invalid.
  static String? formatEquivalent({
    required int amount,
    required String label,
    required int unitPrice,
  }) {
    final trimmed = label.trim();
    if (trimmed.isEmpty || unitPrice <= 0 || amount < unitPrice) {
      return null;
    }
    final count = amount ~/ unitPrice;
    if (count <= 0) return null;
    return 'Setara $count $trimmed';
  }
}
