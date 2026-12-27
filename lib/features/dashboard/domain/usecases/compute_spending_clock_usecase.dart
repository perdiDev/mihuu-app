import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../entities/spending_clock_data.dart';

class ComputeSpendingClockUseCase {
  const ComputeSpendingClockUseCase();

  SpendingClockData call(List<TransactionEntity> transactions) {
    final hourlyAmounts = List<int>.filled(24, 0);
    final hourlyCounts = List<int>.filled(24, 0);

    var totalExpense = 0;
    var totalCount = 0;

    for (final tx in transactions) {
      if (!tx.nature.countsAsSpending || tx.type != TransactionKind.expense) {
        continue;
      }
      final hour = tx.occurredAt.toLocal().hour;
      hourlyAmounts[hour] += tx.amount;
      hourlyCounts[hour] += 1;
      totalExpense += tx.amount;
      totalCount += 1;
    }

    int sumRange(List<int> list, List<int> hours) {
      var total = 0;
      for (final h in hours) {
        total += list[h];
      }
      return total;
    }

    const pagiHours = [5, 6, 7, 8, 9, 10];
    const siangHours = [11, 12, 13, 14];
    const soreHours = [15, 16, 17];
    const malamHours = [18, 19, 20, 21];
    const larutHours = [22, 23, 0, 1, 2, 3, 4];

    final buckets = <SpendingTimeBucket>[
      SpendingTimeBucket(
        label: 'Pagi',
        rangeLabel: '05.00–10.59',
        totalAmount: sumRange(hourlyAmounts, pagiHours),
        count: sumRange(hourlyCounts, pagiHours),
      ),
      SpendingTimeBucket(
        label: 'Siang',
        rangeLabel: '11.00–14.59',
        totalAmount: sumRange(hourlyAmounts, siangHours),
        count: sumRange(hourlyCounts, siangHours),
      ),
      SpendingTimeBucket(
        label: 'Sore',
        rangeLabel: '15.00–17.59',
        totalAmount: sumRange(hourlyAmounts, soreHours),
        count: sumRange(hourlyCounts, soreHours),
      ),
      SpendingTimeBucket(
        label: 'Malam',
        rangeLabel: '18.00–21.59',
        totalAmount: sumRange(hourlyAmounts, malamHours),
        count: sumRange(hourlyCounts, malamHours),
      ),
      SpendingTimeBucket(
        label: 'Larut',
        rangeLabel: '22.00–04.59',
        totalAmount: sumRange(hourlyAmounts, larutHours),
        count: sumRange(hourlyCounts, larutHours),
      ),
    ];

    if (totalCount == 0) {
      return SpendingClockData(
        hourlyAmounts: hourlyAmounts,
        hourlyCounts: hourlyCounts,
        buckets: buckets,
        totalTransactions: 0,
        totalExpense: 0,
        insightMessage: 'Catat beberapa pengeluaran dulu untuk melihat jam rawan jajanmu.',
      );
    }

    SpendingTimeBucket peakBucket = buckets.first;
    for (final b in buckets.skip(1)) {
      if (b.totalAmount > peakBucket.totalAmount ||
          (b.totalAmount == peakBucket.totalAmount && b.count > peakBucket.count)) {
        peakBucket = b;
      }
    }

    var peakHour = 0;
    for (var h = 1; h < 24; h++) {
      if (hourlyAmounts[h] > hourlyAmounts[peakHour] ||
          (hourlyAmounts[h] == hourlyAmounts[peakHour] &&
              hourlyCounts[h] > hourlyCounts[peakHour])) {
        peakHour = h;
      }
    }

    final String insight;
    if (peakBucket.label == 'Larut') {
      insight = 'Rawan belanja lewat jam 10 malam nih (${peakBucket.rangeLabel}).';
    } else if (peakBucket.label == 'Sore') {
      insight = 'Paling sering jajan pukul 15.00–17.59. Coba siapkan camilan hemat ya.';
    } else {
      final hh = peakHour.toString().padLeft(2, '0');
      insight = 'Puncak pengeluaranmu di waktu ${peakBucket.label} (sekitar pukul $hh.00).';
    }

    return SpendingClockData(
      hourlyAmounts: hourlyAmounts,
      hourlyCounts: hourlyCounts,
      buckets: buckets,
      totalTransactions: totalCount,
      totalExpense: totalExpense,
      peakBucket: peakBucket,
      peakHour: peakHour,
      insightMessage: insight,
    );
  }
}
