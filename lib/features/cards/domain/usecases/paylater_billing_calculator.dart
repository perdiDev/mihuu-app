import '../entities/card_entity.dart';
import '../entities/paylater_entities.dart';

class PaylaterInstallmentDraft {
  const PaylaterInstallmentDraft({
    required this.cycle,
    required this.amount,
    int? principalAmount,
    this.interestFeeAmount = 0,
    required this.entryType,
    this.installmentIndex,
    this.installmentTotal,
  }) : principalAmount = principalAmount ?? amount;

  final PaylaterBillingCycle cycle;
  final int amount;
  final int principalAmount;
  final int interestFeeAmount;
  final PaylaterEntryType entryType;
  final int? installmentIndex;
  final int? installmentTotal;
}

class PaylaterBillingCalculator {
  const PaylaterBillingCalculator();

  /// Clamps [targetDay] (1..31) to the last valid calendar day of [year]-[month].
  static int clampDayToMonth(int year, int month, int targetDay) {
    final normalizedDay = targetDay.clamp(1, 31);
    final lastDayOfMonth = DateTime(year, month + 1, 0).day;
    return normalizedDay > lastDayOfMonth ? lastDayOfMonth : normalizedDay;
  }

  /// Returns the cutoff date for billing cycle ([billingYear], [billingMonth]).
  static DateTime cutoffDateForCycle({
    required int billingYear,
    required int billingMonth,
    required int billingDay,
  }) {
    final day = clampDayToMonth(billingYear, billingMonth, billingDay);
    return DateTime(billingYear, billingMonth, day);
  }

  /// Returns the due date for billing cycle ([billingYear], [billingMonth]).
  ///
  /// When `dueDay <= billingDay`, the due date falls in the following month.
  static DateTime dueDateForCycle({
    required int billingYear,
    required int billingMonth,
    required int billingDay,
    required int dueDay,
  }) {
    final clampedBilling = billingDay.clamp(1, 31);
    final clampedDue = dueDay.clamp(1, 31);
    final targetCycle = clampedDue <= clampedBilling
        ? PaylaterBillingCycle(year: billingYear, month: billingMonth)
            .addMonths(1)
        : PaylaterBillingCycle(year: billingYear, month: billingMonth);
    final day = clampDayToMonth(targetCycle.year, targetCycle.month, clampedDue);
    return DateTime(targetCycle.year, targetCycle.month, day);
  }

  /// Auto-routes a transaction date to its billing cycle.
  ///
  /// - `day <= effectiveBillingDay` -> current month cycle
  /// - `day > effectiveBillingDay` -> next month cycle
  static PaylaterBillingCycle routeTransactionToCycle({
    required DateTime occurredAt,
    required int billingDay,
  }) {
    final local = occurredAt.toLocal();
    final effectiveBillingDay =
        clampDayToMonth(local.year, local.month, billingDay);
    final baseCycle = PaylaterBillingCycle(
      year: local.year,
      month: local.month,
    );
    if (local.day <= effectiveBillingDay) {
      return baseCycle;
    }
    return baseCycle.addMonths(1);
  }

  /// Computes integer-safe installment fee in whole Rupiah.
  static int computeInstallmentFee({
    required int principalAmount,
    required PaylaterFeeMode feeMode,
    required int feeValue,
    required int tenureMonths,
  }) {
    if (principalAmount <= 0 || feeValue <= 0 || tenureMonths <= 0) return 0;
    if (feeMode == PaylaterFeeMode.flat) {
      return feeValue;
    }
    // feeValue is percent scaled by 100 (e.g. 2.50% -> 250 bps / hundredths)
    // total fee = round(principal * feeValue / 10000)
    return (principalAmount * feeValue + 5000) ~/ 10000;
  }

  /// Allocates principal and interest proportionally across opening-balance
  /// months based on the user's current remaining limit (`Sisa Limit Saat Ini`).
  ///
  /// - `openingUsedLimit = max(0, creditLimit - remainingLimit)`
  /// - `openingTotalBills = sum(item.amount)`
  /// - `openingInterest = max(0, openingTotalBills - openingUsedLimit)`
  /// - Any rounding remainder is placed in the last month so totals are exact.
  static List<PaylaterOpeningBalanceInput> allocateOpeningBalances({
    required int creditLimit,
    required int? remainingLimit,
    required List<PaylaterOpeningBalanceInput> items,
  }) {
    final valid = items.where((i) => i.amount > 0).toList();
    if (valid.isEmpty) return const [];
    if (remainingLimit == null || creditLimit <= 0) {
      return valid
          .map(
            (i) => PaylaterOpeningBalanceInput(
              billingYear: i.billingYear,
              billingMonth: i.billingMonth,
              amount: i.amount,
              principalAmount: i.amount,
              interestFeeAmount: 0,
              note: i.note,
            ),
          )
          .toList();
    }

    final totalBills = valid.fold<int>(0, (sum, i) => sum + i.amount);
    final rawUsed = creditLimit - remainingLimit;
    final openingUsed = rawUsed < 0 ? 0 : rawUsed;
    final totalInterest =
        totalBills > openingUsed ? totalBills - openingUsed : 0;

    if (totalInterest <= 0 || totalBills <= 0) {
      return valid
          .map(
            (i) => PaylaterOpeningBalanceInput(
              billingYear: i.billingYear,
              billingMonth: i.billingMonth,
              amount: i.amount,
              principalAmount: i.amount,
              interestFeeAmount: 0,
              note: i.note,
            ),
          )
          .toList();
    }

    var allocatedInterest = 0;
    final result = <PaylaterOpeningBalanceInput>[];
    for (var idx = 0; idx < valid.length; idx++) {
      final item = valid[idx];
      final isLast = idx == valid.length - 1;
      int interest;
      if (isLast) {
        interest = totalInterest - allocatedInterest;
      } else {
        // Integer-safe rounding: (item.amount * totalInterest) / totalBills
        interest =
            (item.amount * totalInterest + (totalBills ~/ 2)) ~/ totalBills;
      }
      if (interest < 0) interest = 0;
      if (interest > item.amount) interest = item.amount;
      allocatedInterest += interest;
      final principal = item.amount - interest;
      result.add(
        PaylaterOpeningBalanceInput(
          billingYear: item.billingYear,
          billingMonth: item.billingMonth,
          amount: item.amount,
          principalAmount: principal,
          interestFeeAmount: interest,
          note: item.note,
        ),
      );
    }
    return result;
  }

  /// Splits a payment amount into principal and interest portions using
  /// integer-safe proportional math.
  static ({int principalPaid, int interestPaid}) splitPaymentPrincipalInterest({
    required int paymentAmount,
    required int remainingPrincipal,
    required int remainingInterest,
  }) {
    if (paymentAmount <= 0) return (principalPaid: 0, interestPaid: 0);
    final safePrincipal = remainingPrincipal > 0 ? remainingPrincipal : 0;
    final safeInterest = remainingInterest > 0 ? remainingInterest : 0;
    final totalRemaining = safePrincipal + safeInterest;

    if (totalRemaining <= 0) {
      return (principalPaid: paymentAmount, interestPaid: 0);
    }
    if (paymentAmount >= totalRemaining) {
      // Full payment (or overpayment): credit the exact remaining principal &
      // interest first, any excess counts as principal.
      final excess = paymentAmount - totalRemaining;
      return (
        principalPaid: safePrincipal + excess,
        interestPaid: safeInterest,
      );
    }
    if (safeInterest == 0) {
      return (principalPaid: paymentAmount, interestPaid: 0);
    }
    if (safePrincipal == 0) {
      return (principalPaid: 0, interestPaid: paymentAmount);
    }

    final principal = (paymentAmount * safePrincipal + (totalRemaining ~/ 2)) ~/
        totalRemaining;
    final clampedPrincipal = principal.clamp(0, safePrincipal);
    final interest = paymentAmount - clampedPrincipal;
    return (principalPaid: clampedPrincipal, interestPaid: interest);
  }

  /// Builds 1x or N-month installment schedule entries using integer math.
  /// Principal and interest are split separately; any division remainder is
  /// added to the final installment so the sums are exact.
  static List<PaylaterInstallmentDraft> buildSchedule({
    required DateTime occurredAt,
    required int billingDay,
    required int principalAmount,
    required PaylaterPaymentScheme scheme,
    int tenureMonths = 1,
    int installmentFee = 0,
  }) {
    if (principalAmount <= 0) return const [];
    final safeFee = installmentFee > 0 ? installmentFee : 0;
    final firstCycle = routeTransactionToCycle(
      occurredAt: occurredAt,
      billingDay: billingDay,
    );

    if (scheme == PaylaterPaymentScheme.single || tenureMonths <= 1) {
      return [
        PaylaterInstallmentDraft(
          cycle: firstCycle,
          amount: principalAmount + safeFee,
          principalAmount: principalAmount,
          interestFeeAmount: safeFee,
          entryType: PaylaterEntryType.purchase,
        ),
      ];
    }

    final count = tenureMonths;
    final basePrincipal = principalAmount ~/ count;
    final remPrincipal = principalAmount - (basePrincipal * count);
    final baseFee = safeFee ~/ count;
    final remFee = safeFee - (baseFee * count);

    return List<PaylaterInstallmentDraft>.generate(count, (index) {
      final isLast = index == count - 1;
      final p = isLast ? basePrincipal + remPrincipal : basePrincipal;
      final f = isLast ? baseFee + remFee : baseFee;
      return PaylaterInstallmentDraft(
        cycle: firstCycle.addMonths(index),
        amount: p + f,
        principalAmount: p,
        interestFeeAmount: f,
        entryType: PaylaterEntryType.installment,
        installmentIndex: index + 1,
        installmentTotal: count,
      );
    });
  }

  /// Resolves statement status based on remaining amount and reference date.
  static PaylaterStatementStatus resolveStatus({
    required int remainingAmount,
    required DateTime cutoffDate,
    required DateTime dueDate,
    required DateTime referenceDate,
  }) {
    if (remainingAmount <= 0) return PaylaterStatementStatus.paid;
    final today = DateTime(
      referenceDate.year,
      referenceDate.month,
      referenceDate.day,
    );
    final dueDay = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final cutoffDay = DateTime(
      cutoffDate.year,
      cutoffDate.month,
      cutoffDate.day,
    );
    if (today.isAfter(dueDay)) return PaylaterStatementStatus.overdue;
    if (today.isAfter(cutoffDay)) return PaylaterStatementStatus.billed;
    return PaylaterStatementStatus.upcoming;
  }

  /// Aggregates entries and payments into chronological monthly statements
  /// and an account-level limit summary.
  static PaylaterAccountSummary buildAccountSummary({
    required CardEntity card,
    required List<PaylaterEntryEntity> entries,
    required List<PaylaterPaymentEntity> payments,
    DateTime? referenceDate,
  }) {
    final now = referenceDate ?? DateTime.now();
    final billingDay = (card.billingDay ?? 1).clamp(1, 31);
    final dueDay = (card.dueDay ?? billingDay).clamp(1, 31);

    final entriesByCycle = <PaylaterBillingCycle, List<PaylaterEntryEntity>>{};
    final paymentsByCycle =
        <PaylaterBillingCycle, List<PaylaterPaymentEntity>>{};
    final allCycles = <PaylaterBillingCycle>{};

    for (final entry in entries) {
      final cycle = entry.cycle;
      allCycles.add(cycle);
      entriesByCycle.putIfAbsent(cycle, () => []).add(entry);
    }
    for (final payment in payments) {
      final cycle = payment.cycle;
      allCycles.add(cycle);
      paymentsByCycle.putIfAbsent(cycle, () => []).add(payment);
    }

    final sortedCycles = allCycles.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    var totalUsedPrincipal = 0;
    var totalUnpaidBill = 0;
    var totalUnpaidInterest = 0;
    final statements = <PaylaterMonthlyStatement>[];

    for (final cycle in sortedCycles) {
      final cycleEntries = entriesByCycle[cycle] ?? const [];
      final cyclePayments = paymentsByCycle[cycle] ?? const [];

      var openingBalanceTotal = 0;
      var chargesTotal = 0;
      var refundsTotal = 0;
      var principalCharges = 0;
      var interestCharges = 0;
      var principalRefunds = 0;
      var interestRefunds = 0;

      for (final e in cycleEntries) {
        final hasSplit = (e.principalAmount + e.interestFeeAmount) > 0;
        final entryPrincipal = hasSplit ? e.principalAmount : e.amount;
        final entryInterest = hasSplit ? e.interestFeeAmount : 0;

        switch (e.entryType) {
          case PaylaterEntryType.openingBalance:
            openingBalanceTotal += e.amount;
            principalCharges += entryPrincipal;
            interestCharges += entryInterest;
          case PaylaterEntryType.purchase:
          case PaylaterEntryType.installment:
          case PaylaterEntryType.fee:
            chargesTotal += e.amount;
            principalCharges += entryPrincipal;
            interestCharges += entryInterest;
          case PaylaterEntryType.refund:
            refundsTotal += e.amount;
            principalRefunds += entryPrincipal;
            interestRefunds += entryInterest;
        }
      }

      var paidTotal = 0;
      var principalPaidTotal = 0;
      var interestPaidTotal = 0;
      for (final p in cyclePayments) {
        paidTotal += p.amount;
        final hasSplit = (p.principalPaid + p.interestPaid) > 0;
        principalPaidTotal += hasSplit ? p.principalPaid : p.amount;
        interestPaidTotal += hasSplit ? p.interestPaid : 0;
      }

      final cutoffDate = cutoffDateForCycle(
        billingYear: cycle.year,
        billingMonth: cycle.month,
        billingDay: billingDay,
      );
      final dueDate = dueDateForCycle(
        billingYear: cycle.year,
        billingMonth: cycle.month,
        billingDay: billingDay,
        dueDay: dueDay,
      );

      final grossNet = openingBalanceTotal + chargesTotal - refundsTotal;
      final grossBill = grossNet > 0 ? grossNet : 0;
      final remaining = grossBill - paidTotal > 0 ? grossBill - paidTotal : 0;

      final principalBill =
          principalCharges - principalRefunds > 0
              ? principalCharges - principalRefunds
              : 0;
      final interestBill =
          interestCharges - interestRefunds > 0
              ? interestCharges - interestRefunds
              : 0;

      final remainingPrincipalRaw = principalBill - principalPaidTotal;
      final remainingPrincipal = remainingPrincipalRaw <= 0
          ? 0
          : (remainingPrincipalRaw > remaining
              ? remaining
              : remainingPrincipalRaw);
      final remainingInterest = remaining - remainingPrincipal > 0
          ? remaining - remainingPrincipal
          : 0;

      final status = resolveStatus(
        remainingAmount: remaining,
        cutoffDate: cutoffDate,
        dueDate: dueDate,
        referenceDate: now,
      );

      totalUsedPrincipal += remainingPrincipal;
      totalUnpaidBill += remaining;
      totalUnpaidInterest += remainingInterest;
      statements.add(
        PaylaterMonthlyStatement(
          cardId: card.id,
          billingYear: cycle.year,
          billingMonth: cycle.month,
          cutoffDate: cutoffDate,
          dueDate: dueDate,
          entries: cycleEntries,
          payments: cyclePayments,
          openingBalanceTotal: openingBalanceTotal,
          chargesTotal: chargesTotal,
          refundsTotal: refundsTotal,
          paidTotal: paidTotal,
          principalBillTotal: principalBill,
          interestBillTotal: interestBill,
          principalPaidTotal: principalPaidTotal,
          interestPaidTotal: interestPaidTotal,
          status: status,
        ),
      );
    }

    return PaylaterAccountSummary(
      cardId: card.id,
      cardName: card.name,
      colorHex: card.colorHex,
      iconKey: card.iconKey,
      creditLimit: card.creditLimit,
      billingDay: billingDay,
      dueDay: dueDay,
      usedLimit: totalUsedPrincipal,
      totalUnpaidBill: totalUnpaidBill,
      totalUnpaidInterest: totalUnpaidInterest,
      statements: statements,
    );
  }
}
