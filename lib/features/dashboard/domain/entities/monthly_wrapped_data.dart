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
  String nickname = '',
}) {
  var totalIncome = 0;
  var totalExpense = 0;
  var impulsiveCount = 0;
  var impulsiveAmount = 0;
  final categoryTotals = <String, int>{};
  final expenseDays = <String>{};

  for (final tx in transactions) {
    if (tx.type == TransactionKind.income) {
      totalIncome += tx.amount;
    } else {
      totalExpense += tx.amount;
      final local = tx.occurredAt.toLocal();
      expenseDays.add('${local.year}-${local.month}-${local.day}');
      final catName = tx.categoryName ?? 'Lainnya';
      categoryTotals[catName] = (categoryTotals[catName] ?? 0) + tx.amount;
      if (SpendingMood.fromKey(tx.mood) == SpendingMood.impulsive) {
        impulsiveCount++;
        impulsiveAmount += tx.amount;
      }
    }
  }

  final now = DateTime.now();
  final elapsedDays = now.day.clamp(1, 31);
  final noSpendDays = (elapsedDays - expenseDays.length).clamp(0, elapsedDays);

  String topCategoryName = 'Belum ada';
  var topCategoryAmount = 0;
  for (final entry in categoryTotals.entries) {
    if (entry.value > topCategoryAmount) {
      topCategoryName = entry.key;
      topCategoryAmount = entry.value;
    }
  }

  final netSaved = totalIncome - totalExpense;
  final name = nickname.trim().isEmpty ? 'Kamu' : nickname.trim();

  final String appreciation;
  if (transactions.isEmpty) {
    appreciation =
        '$name, bulan ini masih kosong. Nggak apa-apa, kapan pun siap kita mulai bareng pelan-pelan ya!';
  } else if (netSaved > 0 && impulsiveCount <= 2) {
    appreciation =
        'Keren banget, $name! Bulan ini berhasil menyisihkan sisa saldo dan tetap kalem dari godaan lapar mata. Bangga sekali sama kamu!';
  } else if (netSaved > 0) {
    appreciation =
        'Hebat, $name! Meski ada sedikit jajan impulsif, kamu tetap berhasil menjaga saldo bulan ini tetap positif. Teruskan ya!';
  } else {
    appreciation =
        'Terima kasih sudah tetap jujur mencatat sepanjang bulan ini, $name. Nggak ada yang sempurna, bulan depan kita evaluasi pelan-pelan bareng ya!';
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
    totalTransactions: transactions.length,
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
