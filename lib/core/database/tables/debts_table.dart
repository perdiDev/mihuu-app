import 'package:drift/drift.dart';

import 'cards_table.dart';
import 'transactions_table.dart';

class Debts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get counterparty => text().withLength(min: 1, max: 120)();

  /// `'debt'` (money owed by user) or `'receivable'` (money owed to user).
  TextColumn get type => text().withLength(min: 1, max: 20)();
  IntColumn get principalAmount => integer()();
  IntColumn get minimumPayment => integer().withDefault(const Constant(0))();

  /// Annual interest rate in basis points (e.g. 12% = 1200).
  IntColumn get interestRateBps => integer().withDefault(const Constant(0))();

  /// Optional loan tenure in months (e.g. 3, 6, 12).
  IntColumn get tenureMonths => integer().nullable()();

  /// Optional upfront/admin fee in whole Rupiah.
  IntColumn get upfrontFee => integer().withDefault(const Constant(0))();

  /// `'deduct'` (default, deducted from disbursement) or `'add_to_total'`.
  TextColumn get upfrontFeeMode =>
      text().withDefault(const Constant('deduct'))();

  /// Optional total flat installment fee/interest in whole Rupiah.
  IntColumn get installmentFee => integer().withDefault(const Constant(0))();

  /// Optional accumulated late charge in whole Rupiah.
  IntColumn get lateFee => integer().withDefault(const Constant(0))();

  /// Optional external loan/contract reference ID (kept for backward compatibility).
  TextColumn get referenceId => text().nullable()();

  /// Transaction / loan start date.
  DateTimeColumn get startDate => dateTime().nullable()();

  /// Mutually exclusive interest scheme:
  /// `'none'`, `'percent_monthly'`, `'percent_annual'`, `'flat_nominal'`.
  TextColumn get interestMode => text().withDefault(const Constant('none'))();

  /// `'once'` or `'monthly'`.
  TextColumn get paymentFrequency =>
      text().withDefault(const Constant('once'))();

  BoolColumn get reminderEnabled =>
      boolean().withDefault(const Constant(false))();
  IntColumn get reminderDaysBefore => integer().nullable()();

  /// Optional wallet/card id linked when balance adjustment is enabled.
  IntColumn get cardId => integer()
      .nullable()
      .references(Cards, #id, onDelete: KeyAction.setNull)();

  /// Optional linked `debtTransfer` transaction for initial disbursement/lending.
  IntColumn get transactionId => integer()
      .nullable()
      .references(Transactions, #id, onDelete: KeyAction.setNull)();

  DateTimeColumn get dueDate => dateTime().nullable()();
  TextColumn get note => text().nullable()();
  BoolColumn get isSettled => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => [
    'CHECK (principal_amount > 0)',
    'CHECK (minimum_payment >= 0)',
    'CHECK (interest_rate_bps >= 0)',
    'CHECK (tenure_months IS NULL OR tenure_months > 0)',
    'CHECK (upfront_fee >= 0)',
    'CHECK (installment_fee >= 0)',
    'CHECK (late_fee >= 0)',
  ];
}
