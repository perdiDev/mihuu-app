enum PayoffStrategy { snowball, avalanche }

class PayoffDebtStep {
  const PayoffDebtStep({
    required this.debtId,
    required this.name,
    required this.payoffMonth,
    required this.interestPaid,
  });

  final int debtId;
  final String name;
  final int payoffMonth;
  final int interestPaid;
}

class PayoffPlanResult {
  const PayoffPlanResult({
    required this.strategy,
    required this.monthsToPayoff,
    required this.totalInterestPaid,
    required this.totalPaid,
    required this.steps,
    required this.isCompleted,
  });

  final PayoffStrategy strategy;
  final int monthsToPayoff;
  final int totalInterestPaid;
  final int totalPaid;
  final List<PayoffDebtStep> steps;
  final bool isCompleted;
}

class PayoffComparisonResult {
  const PayoffComparisonResult({
    required this.snowball,
    required this.avalanche,
  });

  final PayoffPlanResult snowball;
  final PayoffPlanResult avalanche;

  /// Positive value means Avalanche saves this much Rupiah in interest vs Snowball.
  int get interestSaved =>
      snowball.totalInterestPaid - avalanche.totalInterestPaid;

  PayoffStrategy get recommendedStrategy {
    if (interestSaved > 0) return PayoffStrategy.avalanche;
    if (interestSaved < 0) return PayoffStrategy.snowball;
    return snowball.monthsToPayoff <= avalanche.monthsToPayoff
        ? PayoffStrategy.snowball
        : PayoffStrategy.avalanche;
  }
}
