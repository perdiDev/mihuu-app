class LowBalanceEncouragement {
  const LowBalanceEncouragement._();

  static const int defaultThreshold = 200000;

  static const List<String> _messages = [
    'Akhir bulan memang menantang, tapi kamu hebat udah bertahan sejauh ini!',
    'Saldo tipis bukan gagal—kamu cuma lagi melewati fase hemat level pro.',
    'Tarik napas dulu ya. Pelan-pelan sampai tanggal gajian, kamu pasti bisa!',
    'Kucing Mihuu bangga sama kamu yang tetap rapi mencatat meski saldo lagi kalem.',
  ];

  static bool shouldShow({
    required int balance,
    required DateTime now,
    int threshold = defaultThreshold,
    int paydayDay = 25,
  }) {
    if (balance >= threshold) return false;
    // Show whenever balance is low (especially comforting at end of month).
    return true;
  }

  static int daysUntilPayday({
    required DateTime now,
    required int paydayDay,
  }) {
    final safeDay = paydayDay.clamp(1, 28);
    final today = DateTime(now.year, now.month, now.day);
    var nextPayday = DateTime(now.year, now.month, safeDay);
    if (!nextPayday.isAfter(today)) {
      nextPayday = DateTime(now.year, now.month + 1, safeDay);
    }
    return nextPayday.difference(today).inDays;
  }

  static String messageFor(DateTime now) {
    final index = now.day % _messages.length;
    return _messages[index];
  }
}
