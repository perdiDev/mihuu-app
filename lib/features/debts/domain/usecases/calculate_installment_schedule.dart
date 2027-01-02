import '../entities/debt_entity.dart';

enum InstallmentInterestMode {
  flatFee,
  annualRateBps,
  fixedMonthly,
}

enum InstallmentStatus {
  paid,
  overdue,
  upcoming,
}

class InstallmentScheduleItem {
  const InstallmentScheduleItem({
    required this.index,
    required this.totalCount,
    required this.amount,
    this.lateFee = 0,
    required this.dueDate,
    required this.status,
  });

  final int index;
  final int totalCount;
  final int amount;
  final int lateFee;
  final DateTime? dueDate;
  final InstallmentStatus status;
}

class InstallmentScheduleResult {
  const InstallmentScheduleResult({
    required this.principalAmount,
    required this.upfrontFee,
    required this.totalInterestOrFee,
    required this.totalPayable,
    required this.monthlyAmount,
    required this.tenureMonths,
    required this.items,
  });

  final int principalAmount;
  final int upfrontFee;
  final int totalInterestOrFee;
  final int totalPayable;
  final int monthlyAmount;
  final int tenureMonths;
  final List<InstallmentScheduleItem> items;
}

class CalculateInstallmentSchedule {
  const CalculateInstallmentSchedule();

  InstallmentScheduleResult calculate({
    required int principalAmount,
    required int tenureMonths,
    int upfrontFee = 0,
    int flatFee = 0,
    int annualRateBps = 0,
    int fixedMonthly = 0,
    InstallmentInterestMode mode = InstallmentInterestMode.flatFee,
    DateTime? firstDueDate,
    int totalPaid = 0,
    Map<int, int> periodLateFees = const {},
    DateTime? now,
  }) {
    final safePrincipal = principalAmount < 0 ? 0 : principalAmount;
    final safeUpfront = upfrontFee < 0 ? 0 : upfrontFee;
    final safeFixedMonthly = fixedMonthly < 0 ? 0 : fixedMonthly;
    final safeFlatFee = flatFee < 0 ? 0 : flatFee;

    final int safeTenure;
    if (mode == InstallmentInterestMode.fixedMonthly &&
        safeFixedMonthly > 0) {
      final base = safePrincipal + safeUpfront + safeFlatFee;
      safeTenure = base > 0
          ? ((base + safeFixedMonthly - 1) ~/ safeFixedMonthly)
          : (tenureMonths <= 0 ? 1 : tenureMonths);
    } else {
      safeTenure = tenureMonths <= 0 ? 1 : tenureMonths;
    }

    final int totalInterestOrFee;
    switch (mode) {
      case InstallmentInterestMode.flatFee:
        totalInterestOrFee = safeFlatFee;
      case InstallmentInterestMode.annualRateBps:
        final safeRate = annualRateBps < 0 ? 0 : annualRateBps;
        // Flat equivalent over tenureMonths using integer rounding:
        // principal * (rateBps / 10000) * (tenureMonths / 12)
        totalInterestOrFee =
            (safePrincipal * safeRate * safeTenure + 60000) ~/ 120000;
      case InstallmentInterestMode.fixedMonthly:
        totalInterestOrFee = safeFlatFee;
    }

    final totalPayable = safePrincipal + safeUpfront + totalInterestOrFee;

    final baseMonthly =
        mode == InstallmentInterestMode.fixedMonthly && safeFixedMonthly > 0
            ? safeFixedMonthly
            : (totalPayable + safeTenure - 1) ~/ safeTenure;

    final todayRef = now ?? DateTime.now();
    final today = DateTime(todayRef.year, todayRef.month, todayRef.day);

    int remainingToAllocate = totalPayable;
    int cumulativeScheduled = 0;
    final items = <InstallmentScheduleItem>[];

    for (var i = 1; i <= safeTenure; i++) {
      final isLast = i == safeTenure;
      final amount = isLast
          ? remainingToAllocate
          : (baseMonthly > remainingToAllocate
              ? remainingToAllocate
              : baseMonthly);
      remainingToAllocate -= amount;
      cumulativeScheduled += amount;

      final dueDate =
          firstDueDate == null ? null : _addMonths(firstDueDate, i - 1);

      final InstallmentStatus status;
      if (totalPaid >= cumulativeScheduled && cumulativeScheduled > 0) {
        status = InstallmentStatus.paid;
      } else if (dueDate != null &&
          DateTime(dueDate.year, dueDate.month, dueDate.day).isBefore(today)) {
        status = InstallmentStatus.overdue;
      } else {
        status = InstallmentStatus.upcoming;
      }

      items.add(
        InstallmentScheduleItem(
          index: i,
          totalCount: safeTenure,
          amount: amount,
          lateFee: periodLateFees[i] ?? 0,
          dueDate: dueDate,
          status: status,
        ),
      );
    }

    return InstallmentScheduleResult(
      principalAmount: safePrincipal,
      upfrontFee: safeUpfront,
      totalInterestOrFee: totalInterestOrFee,
      totalPayable: totalPayable,
      monthlyAmount: items.isEmpty ? 0 : items.first.amount,
      tenureMonths: safeTenure,
      items: items,
    );
  }

  /// Builds a schedule directly from a saved [DebtEntity] when it has a tenure.
  InstallmentScheduleResult? fromDebt(DebtEntity debt, {DateTime? now}) {
    final tenure = debt.tenureMonths;
    if (tenure == null || tenure <= 0) return null;

    final mode = debt.installmentFee > 0
        ? InstallmentInterestMode.flatFee
        : debt.interestRateBps > 0
            ? InstallmentInterestMode.annualRateBps
            : debt.minimumPayment > 0
                ? InstallmentInterestMode.fixedMonthly
                : InstallmentInterestMode.flatFee;

    final periodLateFees = <int, int>{};
    for (final p in debt.payments) {
      final idx = p.installmentIndex;
      if (idx != null && p.lateFee > 0) {
        periodLateFees[idx] = (periodLateFees[idx] ?? 0) + p.lateFee;
      }
    }

    return calculate(
      principalAmount: debt.principalAmount,
      tenureMonths: tenure,
      upfrontFee: debt.upfrontFeeInTotal,
      flatFee: debt.installmentFee,
      annualRateBps: debt.interestRateBps,
      fixedMonthly: debt.minimumPayment,
      mode: mode,
      firstDueDate: debt.dueDate,
      totalPaid: debt.totalPrincipalPaid,
      periodLateFees: periodLateFees,
      now: now,
    );
  }

  DateTime _addMonths(DateTime date, int months) {
    final totalMonths = (date.year * 12 + (date.month - 1)) + months;
    final targetYear = totalMonths ~/ 12;
    final targetMonth = (totalMonths % 12) + 1;
    final lastDayOfMonth = DateTime(targetYear, targetMonth + 1, 0).day;
    final targetDay = date.day > lastDayOfMonth ? lastDayOfMonth : date.day;
    return DateTime(targetYear, targetMonth, targetDay);
  }
}
