enum DebtType {
  debt('debt'),
  receivable('receivable');

  const DebtType(this.storageKey);
  final String storageKey;

  static DebtType fromStorageKey(String key) {
    return key == receivable.storageKey ? receivable : debt;
  }
}

enum DebtInterestMode {
  none('none'),
  percentMonthly('percent_monthly'),
  percentAnnual('percent_annual'),
  flatNominal('flat_nominal');

  const DebtInterestMode(this.storageKey);
  final String storageKey;

  static DebtInterestMode fromStorageKey(String key) {
    for (final mode in values) {
      if (mode.storageKey == key) return mode;
    }
    return DebtInterestMode.none;
  }
}

enum DebtPaymentFrequency {
  once('once'),
  monthly('monthly');

  const DebtPaymentFrequency(this.storageKey);
  final String storageKey;

  static DebtPaymentFrequency fromStorageKey(String key) {
    return key == monthly.storageKey ? monthly : once;
  }
}

enum DebtUpfrontFeeMode {
  deduct('deduct'),
  addToTotal('add_to_total');

  const DebtUpfrontFeeMode(this.storageKey);
  final String storageKey;

  static DebtUpfrontFeeMode fromStorageKey(String key) {
    return key == addToTotal.storageKey ? addToTotal : deduct;
  }
}

class DebtPaymentEntity {
  const DebtPaymentEntity({
    required this.id,
    required this.debtId,
    required this.amount,
    this.lateFee = 0,
    this.installmentIndex,
    required this.paidAt,
    this.cardId,
    this.note,
    required this.createdAt,
  });

  final int id;
  final int debtId;
  final int amount;
  final int lateFee;
  final int? installmentIndex;
  final DateTime paidAt;
  final int? cardId;
  final String? note;
  final DateTime createdAt;
}

class DebtEntity {
  const DebtEntity({
    required this.id,
    required this.name,
    required this.counterparty,
    required this.type,
    required this.principalAmount,
    required this.minimumPayment,
    required this.interestRateBps,
    this.tenureMonths,
    this.upfrontFee = 0,
    this.upfrontFeeMode = DebtUpfrontFeeMode.deduct,
    this.installmentFee = 0,
    this.lateFee = 0,
    this.referenceId,
    this.startDate,
    this.interestMode = DebtInterestMode.none,
    this.paymentFrequency = DebtPaymentFrequency.once,
    this.reminderEnabled = false,
    this.reminderDaysBefore,
    this.cardId,
    this.dueDate,
    this.note,
    required this.isSettled,
    required this.createdAt,
    required this.updatedAt,
    this.payments = const [],
  });

  final int id;
  final String name;
  final String counterparty;
  final DebtType type;
  final int principalAmount;
  final int minimumPayment;

  /// Annual interest rate in basis points (e.g. 12% = 1200).
  final int interestRateBps;
  final int? tenureMonths;
  final int upfrontFee;
  final DebtUpfrontFeeMode upfrontFeeMode;
  final int installmentFee;
  final int lateFee;
  final String? referenceId;
  final DateTime? startDate;
  final DebtInterestMode interestMode;
  final DebtPaymentFrequency paymentFrequency;
  final bool reminderEnabled;
  final int? reminderDaysBefore;
  final int? cardId;
  final DateTime? dueDate;
  final String? note;
  final bool isSettled;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<DebtPaymentEntity> payments;

  int get totalLateFee =>
      lateFee + payments.fold<int>(0, (sum, p) => sum + p.lateFee);

  int get upfrontFeeInTotal =>
      upfrontFeeMode == DebtUpfrontFeeMode.addToTotal ? upfrontFee : 0;

  /// Effective interest/fee included in the scheduled payable total.
  /// Uses explicit [installmentFee] when present; otherwise computes flat
  /// equivalent interest from [interestRateBps] and [tenureMonths] to stay
  /// consistent with [CalculateInstallmentSchedule].
  int get effectiveInterestFee {
    if (installmentFee > 0) return installmentFee;
    final tenure = tenureMonths;
    if (interestRateBps > 0 && tenure != null && tenure > 0) {
      return (principalAmount * interestRateBps * tenure + 60000) ~/ 120000;
    }
    return 0;
  }

  /// Base scheduled bill before late charges.
  int get basePayableAmount =>
      principalAmount + upfrontFeeInTotal + effectiveInterestFee;

  int get totalPayableAmount => basePayableAmount + totalLateFee;

  /// Sum of base payment amounts applied toward the scheduled debt obligation.
  int get totalPrincipalPaid =>
      payments.fold<int>(0, (sum, p) => sum + p.amount);

  /// Total cash paid including any payment-level late fees.
  int get totalPaid =>
      payments.fold<int>(0, (sum, p) => sum + p.amount + p.lateFee);

  int get remainingAmount {
    final diff = totalPayableAmount - totalPaid;
    return diff > 0 ? diff : 0;
  }

  /// Ratio for visual progress indicators only (never for currency math).
  double get progressRatio {
    final total = totalPayableAmount;
    if (total <= 0) return 1;
    final raw = totalPaid / total;
    if (raw < 0) return 0;
    if (raw > 1) return 1;
    return raw;
  }

  bool get isOverdue {
    if (isSettled || dueDate == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
    return due.isBefore(today);
  }
}
