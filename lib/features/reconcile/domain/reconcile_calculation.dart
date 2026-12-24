class ReconcileCalculation {
  const ReconcileCalculation({
    required this.recordedBalance,
    required this.actualBalance,
    required this.difference,
  });

  final int recordedBalance;
  final int actualBalance;

  /// Positive means actual money is higher than recorded (record income adjustment).
  /// Negative means actual money is lower than recorded (record expense adjustment).
  final int difference;

  bool get isBalanced => difference == 0;
  bool get isSurplus => difference > 0;
  bool get isShortage => difference < 0;
  int get absoluteDifference => difference.abs();

  factory ReconcileCalculation.compute({
    required int recordedBalance,
    required int actualBalance,
  }) {
    return ReconcileCalculation(
      recordedBalance: recordedBalance,
      actualBalance: actualBalance,
      difference: actualBalance - recordedBalance,
    );
  }
}
