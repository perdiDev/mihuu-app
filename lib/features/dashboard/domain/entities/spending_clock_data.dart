class SpendingTimeBucket {
  const SpendingTimeBucket({
    required this.label,
    required this.rangeLabel,
    required this.totalAmount,
    required this.count,
  });

  final String label;
  final String rangeLabel;
  final int totalAmount;
  final int count;
}

class SpendingClockData {
  const SpendingClockData({
    required this.hourlyAmounts,
    required this.hourlyCounts,
    required this.buckets,
    required this.totalTransactions,
    required this.totalExpense,
    this.peakBucket,
    this.peakHour,
    required this.insightMessage,
  });

  final List<int> hourlyAmounts;
  final List<int> hourlyCounts;
  final List<SpendingTimeBucket> buckets;
  final int totalTransactions;
  final int totalExpense;
  final SpendingTimeBucket? peakBucket;
  final int? peakHour;
  final String insightMessage;
}
