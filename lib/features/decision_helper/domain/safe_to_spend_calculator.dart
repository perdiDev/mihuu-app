/// Pure Dart integer-safe Safe-to-Spend calculator used by Mihuu Coin Flip.
class SafeToSpendCalculator {
  const SafeToSpendCalculator._();

  /// Computes today's safe-to-spend Rupiah amount using remaining monthly budget
  /// (when set) or falling back to current monthly balance.
  static int computeDailySafeToSpend({
    required int budgetRemaining,
    required bool hasBudget,
    required int monthlyBalance,
    required DateTime now,
  }) {
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final remainingDays = (daysInMonth - now.day + 1).clamp(1, daysInMonth);
    final pool = hasBudget ? budgetRemaining : monthlyBalance;
    if (pool <= 0) return 0;
    return pool ~/ remainingDays;
  }

  /// Returns a playful verdict string based on [buy] result and [safeToSpend].
  static String coinVerdict({
    required bool buy,
    required int safeToSpend,
    required int desiredPrice,
  }) {
    if (safeToSpend <= 0) {
      return buy
          ? 'Koin bilang boleh, tapi Safe-to-Spend hari ini Rp0. Mending tahan dulu ya!'
          : 'Tahan dulu! Safe-to-Spend hari ini lagi habis, besok kita evaluasi lagi.';
    }
    if (desiredPrice > 0 && desiredPrice > safeToSpend) {
      return buy
          ? 'Agak mepet nih! Harganya melewati sisa jatah aman hari ini. Yakin mau lanjut?'
          : 'Keputusan bijak! Tahan dulu biar jatah harianmu tetap aman.';
    }
    return buy
        ? 'Gas tipis-tipis! Masih aman di dalam jatah hari ini.'
        : 'Tahan dulu yuk! Uangnya bisa langsung masuk ke Celengan Target.';
  }
}
