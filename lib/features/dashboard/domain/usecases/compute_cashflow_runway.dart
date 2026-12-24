import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';

class CashflowRunwayResult {
  const CashflowRunwayResult({
    required this.currentBalance,
    required this.totalExpenseInWindow,
    required this.dailyAverageExpense,
    required this.windowDays,
    required this.daysRemaining,
    required this.estimatedEmptyDate,
    required this.message,
    required this.hasData,
  });

  final int currentBalance;
  final int totalExpenseInWindow;
  final int dailyAverageExpense;
  final int windowDays;
  final int? daysRemaining;
  final DateTime? estimatedEmptyDate;
  final String message;
  final bool hasData;
}

class CashflowRunwayCalculator {
  const CashflowRunwayCalculator._();

  static const List<String> _monthsId = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const List<String> _monthsEn = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  /// Computes how many days [currentBalance] can last based on average daily
  /// expense over the last [windowDays] (typically 14-30 days).
  static CashflowRunwayResult compute({
    required int currentBalance,
    required List<TransactionEntity> recentTransactions,
    required DateTime now,
    int windowDays = 30,
    bool isEn = false,
  }) {
    final safeWindow = windowDays.clamp(14, 30);
    final todayStart = DateTime(now.year, now.month, now.day);
    final windowStart = todayStart.subtract(Duration(days: safeWindow - 1));

    var totalExpense = 0;
    final activeDays = <DateTime>{};

    for (final tx in recentTransactions) {
      if (tx.type != TransactionKind.expense) continue;
      final local = tx.occurredAt.toLocal();
      final txDay = DateTime(local.year, local.month, local.day);
      if (txDay.isBefore(windowStart) || txDay.isAfter(todayStart)) continue;
      totalExpense += tx.amount;
      activeDays.add(txDay);
    }

    if (totalExpense <= 0) {
      return CashflowRunwayResult(
        currentBalance: currentBalance,
        totalExpenseInWindow: 0,
        dailyAverageExpense: 0,
        windowDays: safeWindow,
        daysRemaining: null,
        estimatedEmptyDate: null,
        hasData: false,
        message: isEn
            ? 'Not enough spending in the last $safeWindow days to estimate your balance runway.'
            : 'Belum ada cukup pengeluaran $safeWindow hari terakhir untuk hitung umur saldo.',
      );
    }

    // Use span of at least 14 days once data spans a week, or actual active span
    // so new users still get an honest estimate without artificially tiny averages.
    final earliestDay = activeDays.reduce((a, b) => a.isBefore(b) ? a : b);
    final spanDays = (todayStart.difference(earliestDay).inDays + 1)
        .clamp(1, safeWindow);
    final effectiveDivisor = spanDays < 14 ? spanDays : safeWindow;
    final dailyAvg = (totalExpense + effectiveDivisor ~/ 2) ~/ effectiveDivisor;

    if (currentBalance <= 0) {
      return CashflowRunwayResult(
        currentBalance: currentBalance,
        totalExpenseInWindow: totalExpense,
        dailyAverageExpense: dailyAvg,
        windowDays: effectiveDivisor,
        daysRemaining: 0,
        estimatedEmptyDate: todayStart,
        hasData: true,
        message: isEn
            ? 'Your balance is empty or negative. Time to pause spending for a bit.'
            : 'Saldo sudah habis atau minus nih. Saatnya rem jajan dulu ya.',
      );
    }

    if (dailyAvg <= 0) {
      return CashflowRunwayResult(
        currentBalance: currentBalance,
        totalExpenseInWindow: totalExpense,
        dailyAverageExpense: 0,
        windowDays: effectiveDivisor,
        daysRemaining: null,
        estimatedEmptyDate: null,
        hasData: false,
        message: isEn
            ? 'Spending is still very low — your balance is super safe!'
            : 'Pengeluaran masih sangat kecil, saldo aman banget!',
      );
    }

    final daysLeft = currentBalance ~/ dailyAvg;
    final cappedDateDays = daysLeft.clamp(0, 3650);
    final emptyDate = todayStart.add(Duration(days: cappedDateDays));
    final months = isEn ? _monthsEn : _monthsId;
    final dateLabel = '${emptyDate.day} ${months[emptyDate.month - 1]}';

    final String msg;
    if (daysLeft <= 0) {
      msg = isEn
          ? 'At your current spending pace, your balance may run out today.'
          : 'Dengan ritme jajan sekarang, saldo kemungkinan habis hari ini.';
    } else if (daysLeft > 365) {
      msg = isEn
          ? 'At your current spending pace, your balance will last over 1 year.'
          : 'Dengan ritme jajan sekarang, saldo cukup untuk lebih dari 1 tahun lagi.';
    } else {
      msg = isEn
          ? 'At your current spending pace, your balance should last $daysLeft more days (until $dateLabel).'
          : 'Dengan ritme jajan sekarang, saldo cukup untuk $daysLeft hari lagi (sampai $dateLabel).';
    }

    return CashflowRunwayResult(
      currentBalance: currentBalance,
      totalExpenseInWindow: totalExpense,
      dailyAverageExpense: dailyAvg,
      windowDays: effectiveDivisor,
      daysRemaining: daysLeft,
      estimatedEmptyDate: emptyDate,
      hasData: true,
      message: msg,
    );
  }
}
