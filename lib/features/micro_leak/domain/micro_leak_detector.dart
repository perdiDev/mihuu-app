import '../../transactions/domain/entities/category_entity.dart';
import '../../transactions/domain/entities/transaction_entity.dart';

class MicroLeakCategorySummary {
  const MicroLeakCategorySummary({
    required this.categoryName,
    required this.count,
    required this.totalAmount,
  });

  final String categoryName;
  final int count;
  final int totalAmount;
}

class MicroLeakReport {
  const MicroLeakReport({
    required this.thresholdAmount,
    required this.totalAmount,
    required this.transactionCount,
    required this.categories,
    required this.transactions,
    this.minCount = MicroLeakDetector.defaultMinCount,
  });

  final int thresholdAmount;
  final int totalAmount;
  final int transactionCount;
  final List<MicroLeakCategorySummary> categories;
  final List<TransactionEntity> transactions;
  final int minCount;

  bool get hasLeak => transactionCount >= minCount && totalAmount > 0;

  String buildSummaryMessage(String formattedTotal, {bool isEn = false}) {
    if (!hasLeak) {
      return isEn
          ? 'No notable micro-leaks this month. Nice!'
          : 'Tidak ada kebocoran kecil yang mencolok bulan ini. Mantap!';
    }
    final names = categories.take(3).map((c) => c.categoryName.toLowerCase()).toList();
    if (isEn) {
      final label = switch (names.length) {
        0 => 'Small expenses',
        1 => '${_cap(names[0])} spending',
        2 => '${_cap(names[0])} and ${names[1]}',
        _ => '${_cap(names[0])}, ${names[1]}, and ${names[2]}',
      };
      return '$label reached $formattedTotal this month ($transactionCount× small transactions).';
    }
    final label = switch (names.length) {
      0 => 'Pengeluaran kecil',
      1 => 'Pengeluaran ${names[0]}',
      2 => '${_cap(names[0])} dan ${names[1]}',
      _ => '${_cap(names[0])}, ${names[1]}, dan ${names[2]}',
    };
    return '$label bulan ini ternyata tembus $formattedTotal ($transactionCount× transaksi kecil).';
  }

  static String _cap(String s) {
    if (s.isEmpty) return s;
    return '${s[0].toUpperCase()}${s.substring(1)}';
  }
}

class MicroLeakDetector {
  const MicroLeakDetector._();

  static const int defaultThreshold = 25000;
  static const int defaultMinCount = 3;

  static MicroLeakReport detect(
    List<TransactionEntity> transactions, {
    int maxAmount = defaultThreshold,
    int minCount = defaultMinCount,
  }) {
    final smallExpenses = transactions
        .where(
          (tx) =>
              tx.nature.countsAsSpending &&
              tx.type == TransactionKind.expense &&
              tx.amount > 0 &&
              tx.amount < maxAmount,
        )
        .toList();

    if (smallExpenses.length < minCount) {
      return MicroLeakReport(
        thresholdAmount: maxAmount,
        totalAmount: 0,
        transactionCount: smallExpenses.length,
        categories: const [],
        transactions: smallExpenses,
        minCount: minCount,
      );
    }

    final byCategory = <String, _CatAcc>{};
    var total = 0;

    for (final tx in smallExpenses) {
      total += tx.amount;
      final name = (tx.categoryName?.trim().isNotEmpty ?? false)
          ? tx.categoryName!.trim()
          : 'Lainnya';
      final acc = byCategory.putIfAbsent(name, () => _CatAcc());
      acc.count += 1;
      acc.total += tx.amount;
    }

    final categories = byCategory.entries
        .map(
          (e) => MicroLeakCategorySummary(
            categoryName: e.key,
            count: e.value.count,
            totalAmount: e.value.total,
          ),
        )
        .toList()
      ..sort((a, b) => b.totalAmount.compareTo(a.totalAmount));

    return MicroLeakReport(
      thresholdAmount: maxAmount,
      totalAmount: total,
      transactionCount: smallExpenses.length,
      categories: categories,
      transactions: smallExpenses,
      minCount: minCount,
    );
  }
}

class _CatAcc {
  int count = 0;
  int total = 0;
}
