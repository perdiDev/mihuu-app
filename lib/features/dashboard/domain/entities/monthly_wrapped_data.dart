import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/spending_mood.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';

class MonthlyWrappedData {
  const MonthlyWrappedData({
    required this.monthLabel,
    required this.totalIncome,
    required this.totalExpense,
    required this.netSaved,
    required this.topCategoryName,
    required this.topCategoryAmount,
    required this.impulsiveCount,
    required this.impulsiveAmount,
    required this.totalTransactions,
    required this.noSpendDays,
    required this.appreciationMessage,
  });

  final String monthLabel;
  final int totalIncome;
  final int totalExpense;
  final int netSaved;
  final String topCategoryName;
  final int topCategoryAmount;
  final int impulsiveCount;
  final int impulsiveAmount;
  final int totalTransactions;
  final int noSpendDays;
  final String appreciationMessage;
}

MonthlyWrappedData buildMonthlyWrapped({
  required String monthLabel,
  required List<TransactionEntity> transactions,
  int? year,
  int? month,
  String nickname = '',
  bool isEn = false,
}) {
  var totalIncome = 0;
  var totalExpense = 0;
  var impulsiveCount = 0;
  var impulsiveAmount = 0;
  var countedTransactions = 0;
  final categoryTotals = <String, int>{};
  final expenseDays = <String>{};

  for (final tx in transactions) {
    if (!tx.nature.countsAsSpending && !tx.nature.countsAsIncome) continue;
    countedTransactions++;
    if (tx.type == TransactionKind.income) {
      totalIncome += tx.amount;
    } else {
      totalExpense += tx.amount;
      final local = tx.occurredAt.toLocal();
      expenseDays.add('${local.year}-${local.month}-${local.day}');
      final catName = tx.categoryName ?? (isEn ? 'Other' : 'Lainnya');
      categoryTotals[catName] = (categoryTotals[catName] ?? 0) + tx.amount;
      if (SpendingMood.fromKey(tx.mood) == SpendingMood.impulsive) {
        impulsiveCount++;
        impulsiveAmount += tx.amount;
      }
    }
  }

  final now = DateTime.now();
  final int elapsedDays;
  if (year != null && month != null) {
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final isCurrentMonth = year == now.year && month == now.month;
    final isFutureMonth =
        year > now.year || (year == now.year && month > now.month);
    if (isFutureMonth) {
      elapsedDays = 0;
    } else if (isCurrentMonth) {
      elapsedDays = now.day.clamp(1, daysInMonth);
    } else {
      elapsedDays = daysInMonth;
    }
  } else {
    elapsedDays = now.day.clamp(1, 31);
  }
  final noSpendDays = (elapsedDays - expenseDays.length).clamp(0, elapsedDays);

  String topCategoryName = isEn ? 'None yet' : 'Belum ada';
  var topCategoryAmount = 0;
  for (final entry in categoryTotals.entries) {
    if (entry.value > topCategoryAmount) {
      topCategoryName = entry.key;
      topCategoryAmount = entry.value;
    }
  }

  final netSaved = totalIncome - totalExpense;
  final name = nickname.trim().isEmpty
      ? (isEn ? 'You' : 'Kamu')
      : nickname.trim();

  final String appreciation;
  if (transactions.isEmpty) {
    appreciation = isEn
        ? '$name, this month is still empty. No worries—whenever you are ready, we can start slowly together!'
        : '$name, bulan ini masih kosong. Nggak apa-apa, kapan pun siap kita mulai bareng pelan-pelan ya!';
  } else if (netSaved > 0 && impulsiveCount <= 2) {
    appreciation = isEn
        ? 'Awesome, $name! You saved money this month and stayed calm against impulse buys. So proud of you!'
        : 'Keren banget, $name! Bulan ini berhasil menyisihkan sisa saldo dan tetap kalem dari godaan lapar mata. Bangga sekali sama kamu!';
  } else if (netSaved > 0) {
    appreciation = isEn
        ? 'Great job, $name! Even with a few impulse buys, you still kept your monthly balance positive. Keep it up!'
        : 'Hebat, $name! Meski ada sedikit jajan impulsif, kamu tetap berhasil menjaga saldo bulan ini tetap positif. Teruskan ya!';
  } else {
    appreciation = isEn
        ? 'Thank you for logging honestly all month, $name. Nobody is perfect—we will gently review next month together!'
        : 'Terima kasih sudah tetap jujur mencatat sepanjang bulan ini, $name. Nggak ada yang sempurna, bulan depan kita evaluasi pelan-pelan bareng ya!';
  }

  return MonthlyWrappedData(
    monthLabel: monthLabel,
    totalIncome: totalIncome,
    totalExpense: totalExpense,
    netSaved: netSaved,
    topCategoryName: topCategoryName,
    topCategoryAmount: topCategoryAmount,
    impulsiveCount: impulsiveCount,
    impulsiveAmount: impulsiveAmount,
    totalTransactions: countedTransactions,
    noSpendDays: noSpendDays,
    appreciationMessage: appreciation,
  );
}

/// Returns true during the seasonal Mihuu Wrapped banner window:
/// days 1–3 of each month (if the month being recapped has >= 5 transactions)
/// or late December (29–31) for the year-end recap.
bool shouldShowMonthlyWrappedBanner(
  DateTime now, {
  required int transactionCount,
}) {
  if (transactionCount < 5) return false;
  final isStartOfMonth = now.day >= 1 && now.day <= 3;
  final isLateDecember = now.month == DateTime.december && now.day >= 29;
  return isStartOfMonth || isLateDecember;
}
