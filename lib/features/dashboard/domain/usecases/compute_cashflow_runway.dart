import '../../../recurring/domain/entities/recurring_entity.dart';
import '../../../subscriptions/domain/entities/subscription_entity.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import 'smart_cashflow_forecaster.dart';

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
    this.upcomingBillsTotal = 0,
    this.upcomingIncomeTotal = 0,
    this.billCount = 0,
    this.usedSmartForecast = false,
  });

  final int currentBalance;
  final int totalExpenseInWindow;
  final int dailyAverageExpense;
  final int windowDays;
  final int? daysRemaining;
  final DateTime? estimatedEmptyDate;
  final String message;
  final bool hasData;
  final int upcomingBillsTotal;
  final int upcomingIncomeTotal;
  final int billCount;
  final bool usedSmartForecast;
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
  /// expense over the last [windowDays] (typically 14-30 days), optionally
  /// simulating upcoming recurring transactions and active subscriptions.
  static CashflowRunwayResult compute({
    required int currentBalance,
    required List<TransactionEntity> recentTransactions,
    required DateTime now,
    int windowDays = 30,
    bool isEn = false,
    List<RecurringTransactionEntity> recurring = const [],
    List<SubscriptionEntity> subscriptions = const [],
  }) {
    final safeWindow = windowDays.clamp(14, 30);
    final todayStart = DateTime(now.year, now.month, now.day);
    final windowStart = todayStart.subtract(Duration(days: safeWindow - 1));

    var totalExpense = 0;
    final activeDays = <DateTime>{};

    for (final tx in recentTransactions) {
      if (!tx.nature.countsAsSpending || tx.type != TransactionKind.expense) {
        continue;
      }
      final local = tx.occurredAt.toLocal();
      final txDay = DateTime(local.year, local.month, local.day);
      if (txDay.isBefore(windowStart) || txDay.isAfter(todayStart)) continue;
      totalExpense += tx.amount;
      activeDays.add(txDay);
    }

    final hasRecurringInputs =
        recurring.any((r) => r.isActive && r.amount > 0) ||
        subscriptions.any((s) => s.isActive && !s.isFreeTrial && s.amount > 0);

    if (totalExpense <= 0 && !hasRecurringInputs) {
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
    final earliestDay = activeDays.isEmpty
        ? todayStart
        : activeDays.reduce((a, b) => a.isBefore(b) ? a : b);
    final spanDays = (todayStart.difference(earliestDay).inDays + 1)
        .clamp(1, safeWindow);
    final effectiveDivisor = spanDays < 14 ? spanDays : safeWindow;
    final dailyAvg = totalExpense <= 0
        ? 0
        : (totalExpense + effectiveDivisor ~/ 2) ~/ effectiveDivisor;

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

    if (dailyAvg <= 0 && !hasRecurringInputs) {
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

    final int daysLeft;
    final DateTime emptyDate;
    final int upcomingBillsTotal;
    final int upcomingIncomeTotal;
    final int billCount;
    final bool usedSmartForecast;

    if (hasRecurringInputs) {
      final sim = SmartCashflowForecaster.simulateRunway(
        currentBalance: currentBalance,
        today: todayStart,
        windowStart: windowStart,
        recentTransactions: recentTransactions,
        recurring: recurring,
        subscriptions: subscriptions,
      );
      daysLeft = sim.daysRemaining;
      emptyDate = sim.estimatedEmptyDate;
      upcomingBillsTotal = sim.upcomingBillsTotal;
      upcomingIncomeTotal = sim.upcomingIncomeTotal;
      billCount = sim.billCount;
      usedSmartForecast = sim.usedSmartForecast;
    } else {
      daysLeft = currentBalance ~/ dailyAvg;
      final cappedDateDays = daysLeft.clamp(0, 3650);
      emptyDate = todayStart.add(Duration(days: cappedDateDays));
      upcomingBillsTotal = 0;
      upcomingIncomeTotal = 0;
      billCount = 0;
      usedSmartForecast = false;
    }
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
      upcomingBillsTotal: upcomingBillsTotal,
      upcomingIncomeTotal: upcomingIncomeTotal,
      billCount: billCount,
      usedSmartForecast: usedSmartForecast,
    );
  }
}
