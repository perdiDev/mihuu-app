import '../entities/debt_entity.dart';
import '../entities/payoff_simulation.dart';

class _SimDebtState {
  _SimDebtState({
    required this.id,
    required this.name,
    required this.balance,
    required this.minimumPayment,
    required this.interestRateBps,
  });

  final int id;
  final String name;
  int balance;
  final int minimumPayment;
  final int interestRateBps;
  int interestPaid = 0;
  int? payoffMonth;
}

class SimulateDebtPayoff {
  const SimulateDebtPayoff();

  static const int maxMonths = 600;

  PayoffComparisonResult compare({
    required List<DebtEntity> debts,
    required int extraMonthlyPayment,
  }) {
    final activeDebts = debts
        .where(
          (d) =>
              d.type == DebtType.debt && !d.isSettled && d.remainingAmount > 0,
        )
        .toList();

    final safeExtra = extraMonthlyPayment < 0 ? 0 : extraMonthlyPayment;
    final snowball = simulate(
      debts: activeDebts,
      extraMonthlyPayment: safeExtra,
      strategy: PayoffStrategy.snowball,
    );
    final avalanche = simulate(
      debts: activeDebts,
      extraMonthlyPayment: safeExtra,
      strategy: PayoffStrategy.avalanche,
    );

    return PayoffComparisonResult(
      snowball: snowball,
      avalanche: avalanche,
    );
  }

  PayoffPlanResult simulate({
    required List<DebtEntity> debts,
    required int extraMonthlyPayment,
    required PayoffStrategy strategy,
  }) {
    if (debts.isEmpty) {
      return PayoffPlanResult(
        strategy: strategy,
        monthsToPayoff: 0,
        totalInterestPaid: 0,
        totalPaid: 0,
        steps: const [],
        isCompleted: true,
      );
    }

    final states = debts
        .map(
          (d) => _SimDebtState(
            id: d.id,
            name: d.name,
            balance: d.remainingAmount,
            minimumPayment: d.minimumPayment < 0 ? 0 : d.minimumPayment,
            interestRateBps: d.interestRateBps < 0 ? 0 : d.interestRateBps,
          ),
        )
        .toList();

    int month = 0;
    int totalPaid = 0;
    final steps = <PayoffDebtStep>[];

    while (states.any((s) => s.balance > 0) && month < maxMonths) {
      month++;

      // 1. Accrue monthly interest using integer rounding.
      for (final s in states) {
        if (s.balance <= 0 || s.interestRateBps <= 0) continue;
        final monthlyInterest = (s.balance * s.interestRateBps + 60000) ~/ 120000;
        s.balance += monthlyInterest;
        s.interestPaid += monthlyInterest;
      }

      int availableExtra = extraMonthlyPayment < 0 ? 0 : extraMonthlyPayment;

      // 2. Pay minimums first; roll freed minimums into the extra pool.
      for (final s in states) {
        if (s.balance <= 0) {
          availableExtra += s.minimumPayment;
          continue;
        }
        final minPay = s.minimumPayment;
        final payment = minPay > s.balance ? s.balance : minPay;
        s.balance -= payment;
        totalPaid += payment;
        if (payment < minPay) {
          availableExtra += minPay - payment;
        }
        if (s.balance == 0 && s.payoffMonth == null) {
          s.payoffMonth = month;
          steps.add(
            PayoffDebtStep(
              debtId: s.id,
              name: s.name,
              payoffMonth: month,
              interestPaid: s.interestPaid,
            ),
          );
        }
      }

      // 3. Apply extra pool to prioritized active debts.
      if (availableExtra > 0) {
        final ordered = states.where((s) => s.balance > 0).toList()
          ..sort((a, b) => _compareByStrategy(a, b, strategy));

        for (final s in ordered) {
          if (availableExtra <= 0) break;
          final payment = availableExtra > s.balance ? s.balance : availableExtra;
          s.balance -= payment;
          availableExtra -= payment;
          totalPaid += payment;
          if (s.balance == 0 && s.payoffMonth == null) {
            s.payoffMonth = month;
            steps.add(
              PayoffDebtStep(
                debtId: s.id,
                name: s.name,
                payoffMonth: month,
                interestPaid: s.interestPaid,
              ),
            );
          }
        }
      }
    }

    final totalInterestPaid =
        states.fold<int>(0, (sum, s) => sum + s.interestPaid);
    final isCompleted = states.every((s) => s.balance == 0);

    return PayoffPlanResult(
      strategy: strategy,
      monthsToPayoff: month,
      totalInterestPaid: totalInterestPaid,
      totalPaid: totalPaid,
      steps: steps,
      isCompleted: isCompleted,
    );
  }

  int _compareByStrategy(
    _SimDebtState a,
    _SimDebtState b,
    PayoffStrategy strategy,
  ) {
    if (strategy == PayoffStrategy.snowball) {
      final byBalance = a.balance.compareTo(b.balance);
      if (byBalance != 0) return byBalance;
      return b.interestRateBps.compareTo(a.interestRateBps);
    } else {
      final byRate = b.interestRateBps.compareTo(a.interestRateBps);
      if (byRate != 0) return byRate;
      return a.balance.compareTo(b.balance);
    }
  }
}
