import 'package:drift/drift.dart';

import 'cards_table.dart';
import 'transactions_table.dart';

@TableIndex(name: 'idx_paylater_entries_card_id', columns: {#cardId})
@TableIndex(
  name: 'idx_paylater_entries_cycle',
  columns: {#billingYear, #billingMonth},
)
@TableIndex(
  name: 'idx_paylater_entries_transaction_id',
  columns: {#transactionId},
)
class PaylaterEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get cardId =>
      integer().references(Cards, #id, onDelete: KeyAction.cascade)();
  IntColumn get transactionId => integer()
      .nullable()
      .references(Transactions, #id, onDelete: KeyAction.cascade)();

  /// `'opening_balance'`, `'purchase'`, `'installment'`, `'fee'`, or `'refund'`.
  TextColumn get entryType => text().withLength(min: 1, max: 30)();
  IntColumn get amount => integer()();
  IntColumn get principalAmount => integer().withDefault(const Constant(0))();
  IntColumn get interestFeeAmount => integer().withDefault(const Constant(0))();
  IntColumn get billingYear => integer()();
  IntColumn get billingMonth => integer()();
  IntColumn get installmentIndex => integer().nullable()();
  IntColumn get installmentTotal => integer().nullable()();
  TextColumn get title => text().withLength(min: 1, max: 200)();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => [
    'CHECK (amount > 0)',
    'CHECK (billing_month >= 1 AND billing_month <= 12)',
    'CHECK (installment_index IS NULL OR installment_index > 0)',
    'CHECK (installment_total IS NULL OR installment_total > 0)',
  ];
}
