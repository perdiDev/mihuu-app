import 'package:drift/drift.dart';

import 'cards_table.dart';
import 'categories_table.dart';

enum RecurringFrequency { daily, weekly, monthly, yearly }

@TableIndex(name: 'idx_recurring_next_due_date', columns: {#nextDueDate})
class RecurringTransactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 200)();
  IntColumn get amount => integer()();
  TextColumn get type => textEnum<TransactionType>()();
  IntColumn get categoryId => integer().references(Categories, #id)();
  IntColumn get cardId => integer().references(Cards, #id)();
  TextColumn get frequency => textEnum<RecurringFrequency>()();
  DateTimeColumn get nextDueDate => dateTime()();
  DateTimeColumn get lastRunDate => dateTime().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => ['CHECK (amount > 0)'];
}
