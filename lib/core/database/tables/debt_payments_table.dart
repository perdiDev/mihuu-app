import 'package:drift/drift.dart';

import 'cards_table.dart';
import 'debts_table.dart';
import 'transactions_table.dart';

class DebtPayments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get debtId =>
      integer().references(Debts, #id, onDelete: KeyAction.cascade)();
  IntColumn get amount => integer()();
  IntColumn get lateFee => integer().withDefault(const Constant(0))();
  /// Optional 1-based installment period index associated with this payment.
  IntColumn get installmentIndex => integer().nullable()();
  DateTimeColumn get paidAt => dateTime()();
  IntColumn get cardId => integer()
      .nullable()
      .references(Cards, #id, onDelete: KeyAction.setNull)();
  IntColumn get transactionId => integer()
      .nullable()
      .references(Transactions, #id, onDelete: KeyAction.setNull)();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => [
    'CHECK (amount > 0)',
    'CHECK (late_fee >= 0)',
  ];
}
