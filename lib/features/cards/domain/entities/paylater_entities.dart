import '../usecases/paylater_billing_calculator.dart';

enum PaylaterEntryType {
  openingBalance('opening_balance'),
  purchase('purchase'),
  installment('installment'),
  fee('fee'),
  refund('refund');

  const PaylaterEntryType(this.storageKey);
  final String storageKey;

  static PaylaterEntryType fromStorageKey(String key) {
    for (final value in values) {
      if (value.storageKey == key) return value;
    }
    return PaylaterEntryType.purchase;
  }

  /// Whether this entry reduces the billed balance instead of adding to it.
  bool get isCredit => this == PaylaterEntryType.refund;
}

enum PaylaterStatementStatus {
  overdue('Terlewat'),
  billed('Telah Terbit'),
  upcoming('Belum Terbit'),
  paid('Lunas');

  const PaylaterStatementStatus(this.label);
  final String label;
}

enum PaylaterPaymentScheme {
  single,
  installment,
}

enum PaylaterFeeMode {
  flat,
  percent,
}

class PaylaterBillingCycle {
  const PaylaterBillingCycle({
    required this.year,
    required this.month,
  });

  final int year;
  final int month;

  /// Numeric sort key (e.g. 202612).
  int get key => year * 100 + month;

  PaylaterBillingCycle addMonths(int offset) {
    final totalMonths = (year * 12) + (month - 1) + offset;
    final nextYear = totalMonths ~/ 12;
    final nextMonth = (totalMonths % 12) + 1;
    return PaylaterBillingCycle(year: nextYear, month: nextMonth);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is PaylaterBillingCycle &&
            other.year == year &&
            other.month == month);
  }

  @override
  int get hashCode => Object.hash(year, month);
}

class PaylaterOpeningBalanceInput {
  const PaylaterOpeningBalanceInput({
    required this.billingYear,
    required this.billingMonth,
    required this.amount,
    int? principalAmount,
    this.interestFeeAmount = 0,
    this.note,
  }) : principalAmount = principalAmount ?? amount;

  final int billingYear;
  final int billingMonth;
  final int amount;
  final int principalAmount;
  final int interestFeeAmount;
  final String? note;
}

class PaylaterEntryEntity {
  const PaylaterEntryEntity({
    required this.id,
    required this.cardId,
    this.transactionId,
    required this.entryType,
    required this.amount,
    int? principalAmount,
    this.interestFeeAmount = 0,
    required this.billingYear,
    required this.billingMonth,
    this.installmentIndex,
    this.installmentTotal,
    required this.title,
    this.note,
    required this.createdAt,
    required this.updatedAt,
  }) : principalAmount = principalAmount ?? amount;

  final int id;
  final int cardId;
  final int? transactionId;
  final PaylaterEntryType entryType;
  final int amount;
  final int principalAmount;
  final int interestFeeAmount;
  final int billingYear;
  final int billingMonth;
  final int? installmentIndex;
  final int? installmentTotal;
  final String title;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;

  PaylaterBillingCycle get cycle =>
      PaylaterBillingCycle(year: billingYear, month: billingMonth);

  int get signedAmount => entryType.isCredit ? -amount : amount;
}

class PaylaterPaymentEntity {
  const PaylaterPaymentEntity({
    required this.id,
    required this.cardId,
    this.sourceCardId,
    required this.billingYear,
    required this.billingMonth,
    required this.amount,
    int? principalPaid,
    this.interestPaid = 0,
    this.lateFee = 0,
    required this.paidAt,
    this.transferGroupId,
    this.interestTransactionId,
    this.lateFeeTransactionId,
    this.note,
    required this.createdAt,
  }) : principalPaid = principalPaid ?? amount;

  final int id;
  final int cardId;
  final int? sourceCardId;
  final int billingYear;
  final int billingMonth;
  final int amount;
  final int principalPaid;
  final int interestPaid;
  final int lateFee;
  final DateTime paidAt;
  final String? transferGroupId;
  final int? interestTransactionId;
  final int? lateFeeTransactionId;
  final String? note;
  final DateTime createdAt;

  PaylaterBillingCycle get cycle =>
      PaylaterBillingCycle(year: billingYear, month: billingMonth);
}

class PaylaterMonthlyStatement {
  const PaylaterMonthlyStatement({
    required this.cardId,
    required this.billingYear,
    required this.billingMonth,
    required this.cutoffDate,
    required this.dueDate,
    required this.entries,
    required this.payments,
    required this.openingBalanceTotal,
    required this.chargesTotal,
    required this.refundsTotal,
    required this.paidTotal,
    int? principalBillTotal,
    this.interestBillTotal = 0,
    int? principalPaidTotal,
    this.interestPaidTotal = 0,
    required this.status,
  })  : principalBillTotal = principalBillTotal ??
            (openingBalanceTotal + chargesTotal - refundsTotal > 0
                ? openingBalanceTotal + chargesTotal - refundsTotal
                : 0),
        principalPaidTotal = principalPaidTotal ?? paidTotal;

  final int cardId;
  final int billingYear;
  final int billingMonth;
  final DateTime cutoffDate;
  final DateTime dueDate;
  final List<PaylaterEntryEntity> entries;
  final List<PaylaterPaymentEntity> payments;
  final int openingBalanceTotal;
  final int chargesTotal;
  final int refundsTotal;
  final int paidTotal;
  final int principalBillTotal;
  final int interestBillTotal;
  final int principalPaidTotal;
  final int interestPaidTotal;
  final PaylaterStatementStatus status;

  PaylaterBillingCycle get cycle =>
      PaylaterBillingCycle(year: billingYear, month: billingMonth);

  int get grossBillAmount {
    final net = openingBalanceTotal + chargesTotal - refundsTotal;
    return net > 0 ? net : 0;
  }

  int get remainingAmount {
    final diff = grossBillAmount - paidTotal;
    return diff > 0 ? diff : 0;
  }

  int get remainingPrincipal {
    final diff = principalBillTotal - principalPaidTotal;
    if (diff < 0) return 0;
    return diff > remainingAmount ? remainingAmount : diff;
  }

  int get remainingInterest {
    final diff = remainingAmount - remainingPrincipal;
    return diff > 0 ? diff : 0;
  }
}

class PaylaterAccountSummary {
  const PaylaterAccountSummary({
    required this.cardId,
    required this.cardName,
    required this.colorHex,
    required this.iconKey,
    required this.creditLimit,
    required this.billingDay,
    required this.dueDay,
    required this.usedLimit,
    int? totalUnpaidBill,
    this.totalUnpaidInterest = 0,
    required this.statements,
  }) : totalUnpaidBill = totalUnpaidBill ?? usedLimit;

  final int cardId;
  final String cardName;
  final int colorHex;
  final String iconKey;
  final int creditLimit;
  final int billingDay;
  final int dueDay;
  /// Principal-only unpaid amount that consumes credit limit.
  final int usedLimit;
  /// Full unpaid obligation (principal + interest/fees) shown in total debt.
  final int totalUnpaidBill;
  /// Unpaid interest/installment fee portion (does not consume credit limit).
  final int totalUnpaidInterest;
  final List<PaylaterMonthlyStatement> statements;

  int get availableLimit => creditLimit - usedLimit;

  /// Ratio for visual progress bar only (never for currency math).
  double get utilizationRatio {
    if (creditLimit <= 0) return usedLimit > 0 ? 1.0 : 0.0;
    final ratio = usedLimit / creditLimit;
    if (ratio < 0) return 0.0;
    if (ratio > 1) return 1.0;
    return ratio;
  }

  /// Nearest unpaid statement sorted chronologically (overdue first).
  PaylaterMonthlyStatement? get nearestUnpaidStatement {
    for (final s in statements) {
      if (s.remainingAmount > 0) return s;
    }
    return null;
  }

  /// Statement for the active billing cycle (respecting [card.billingDay]).
  PaylaterMonthlyStatement? currentCycleStatement(DateTime referenceDate) {
    final cycle = PaylaterBillingCalculator.routeTransactionToCycle(
      occurredAt: referenceDate.toLocal(),
      billingDay: billingDay,
    );
    for (final s in statements) {
      if (s.billingYear == cycle.year && s.billingMonth == cycle.month) {
        return s;
      }
    }
    return null;
  }
}
