class PromoResult {
  const PromoResult({
    required this.originalPrice,
    required this.finalPrice,
    required this.totalDiscount,
  });

  final int originalPrice;
  final int finalPrice;
  final int totalDiscount;
}

class UnitPriceComparison {
  const UnitPriceComparison({
    required this.pricePerUnitA,
    required this.pricePerUnitB,
    required this.cheaperOption,
    required this.savingsPercent,
  });

  /// Rounded Rupiah per 100 units (for readability on small gram/ml items).
  final int pricePerUnitA;
  final int pricePerUnitB;
  /// 'A', 'B', or 'equal'
  final String cheaperOption;
  final int savingsPercent;
}

class PromoCalculator {
  const PromoCalculator._();

  /// Applies stacked percentage discounts (e.g. 20% + 10%) plus optional flat deduction.
  static PromoResult calculateStacked({
    required int originalPrice,
    int firstPercent = 0,
    int secondPercent = 0,
    int flatDiscount = 0,
  }) {
    if (originalPrice <= 0) {
      return const PromoResult(
        originalPrice: 0,
        finalPrice: 0,
        totalDiscount: 0,
      );
    }

    var current = originalPrice;
    final p1 = firstPercent.clamp(0, 100);
    final p2 = secondPercent.clamp(0, 100);

    if (p1 > 0) {
      final d1 = (current * p1 + 50) ~/ 100;
      current -= d1;
    }
    if (p2 > 0) {
      final d2 = (current * p2 + 50) ~/ 100;
      current -= d2;
    }
    if (flatDiscount > 0) {
      current -= flatDiscount;
    }
    if (current < 0) current = 0;

    return PromoResult(
      originalPrice: originalPrice,
      finalPrice: current,
      totalDiscount: originalPrice - current,
    );
  }

  /// Compares price per 100 units using integer-safe math.
  static UnitPriceComparison compareUnitPrice({
    required int priceA,
    required int sizeA,
    required int priceB,
    required int sizeB,
  }) {
    if (priceA <= 0 || sizeA <= 0 || priceB <= 0 || sizeB <= 0) {
      return const UnitPriceComparison(
        pricePerUnitA: 0,
        pricePerUnitB: 0,
        cheaperOption: 'equal',
        savingsPercent: 0,
      );
    }

    // Compare cross-multiplied BigInt values to prevent 64-bit integer overflow.
    final bPriceA = BigInt.from(priceA);
    final bSizeA = BigInt.from(sizeA);
    final bPriceB = BigInt.from(priceB);
    final bSizeB = BigInt.from(sizeB);
    final b100 = BigInt.from(100);
    final b2 = BigInt.from(2);

    final crossA = bPriceA * bSizeB;
    final crossB = bPriceB * bSizeA;

    final per100A = ((bPriceA * b100 + (bSizeA ~/ b2)) ~/ bSizeA).toInt();
    final per100B = ((bPriceB * b100 + (bSizeB ~/ b2)) ~/ bSizeB).toInt();

    if (crossA < crossB) {
      final pct = (((crossB - crossA) * b100 + (crossB ~/ b2)) ~/ crossB)
          .toInt()
          .clamp(0, 100);
      return UnitPriceComparison(
        pricePerUnitA: per100A,
        pricePerUnitB: per100B,
        cheaperOption: 'A',
        savingsPercent: pct,
      );
    } else if (crossB < crossA) {
      final pct = (((crossA - crossB) * b100 + (crossA ~/ b2)) ~/ crossA)
          .toInt()
          .clamp(0, 100);
      return UnitPriceComparison(
        pricePerUnitA: per100A,
        pricePerUnitB: per100B,
        cheaperOption: 'B',
        savingsPercent: pct,
      );
    }

    return UnitPriceComparison(
      pricePerUnitA: per100A,
      pricePerUnitB: per100B,
      cheaperOption: 'equal',
      savingsPercent: 0,
    );
  }
}
