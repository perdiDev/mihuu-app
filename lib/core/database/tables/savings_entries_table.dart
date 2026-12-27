import 'package:drift/drift.dart';

import '../../../features/savings/domain/entities/savings_entry_type.dart';
import 'cards_table.dart';
import 'savings_goals_table.dart';
import 'transactions_table.dart';

@TableIndex(name: 'idx_savings_entries_goal_id', columns: {#goalId})
@TableIndex(name: 'idx_savings_entries_card_id', columns: {#cardId})
@TableIndex(name: 'idx_savings_entries_occurred_at', columns: {#occurredAt})
class SavingsEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get goalId =>
      integer().references(SavingsGoals, #id, onDelete: KeyAction.cascade)();
  IntColumn get amount => integer()();
  TextColumn get type => textEnum<SavingsEntryType>()();
  IntColumn get cardId => integer()
      .nullable()
      .references(Cards, #id, onDelete: KeyAction.setNull)();
  IntColumn get transactionId => integer()
      .nullable()
      .references(Transactions, #id, onDelete: KeyAction.setNull)();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => ['CHECK (amount > 0)'];
}
