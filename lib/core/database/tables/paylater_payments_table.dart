import 'package:drift/drift.dart';

import 'cards_table.dart';
import 'transactions_table.dart';

@TableIndex(name: 'idx_paylater_payments_card_id', columns: {#cardId})
@TableIndex(
  name: 'idx_paylater_payments_cycle',
  columns: {#billingYear, #billingMonth},
)
@TableIndex(
  name: 'idx_paylater_payments_transfer_group',
  columns: {#transferGroupId},
)
class PaylaterPayments extends Table {
  IntColumn get id => integer().autoIncrement()();
  @ReferenceName('paylaterPayments')
  IntColumn get cardId =>
      integer().references(Cards, #id, onDelete: KeyAction.cascade)();
  @ReferenceName('sourcePaylaterPayments')
  IntColumn get sourceCardId => integer()
      .nullable()
      .references(Cards, #id, onDelete: KeyAction.setNull)();
  IntColumn get billingYear => integer()();
  IntColumn get billingMonth => integer()();
  IntColumn get amount => integer()();
  IntColumn get principalPaid => integer().withDefault(const Constant(0))();
  IntColumn get interestPaid => integer().withDefault(const Constant(0))();
  IntColumn get lateFee => integer().withDefault(const Constant(0))();
  DateTimeColumn get paidAt => dateTime()();
  TextColumn get transferGroupId => text().nullable()();
  @ReferenceName('paylaterInterestPayments')
  IntColumn get interestTransactionId => integer()
      .nullable()
      .references(Transactions, #id, onDelete: KeyAction.setNull)();
  @ReferenceName('paylaterLateFeePayments')
  IntColumn get lateFeeTransactionId => integer()
      .nullable()
      .references(Transactions, #id, onDelete: KeyAction.setNull)();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => [
    'CHECK (amount > 0)',
    'CHECK (late_fee >= 0)',
    'CHECK (billing_month >= 1 AND billing_month <= 12)',
  ];
}
