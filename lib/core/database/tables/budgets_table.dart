import 'package:drift/drift.dart';

import 'categories_table.dart';

@TableIndex(name: 'idx_budgets_year_month', columns: {#year, #month})
class Budgets extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get categoryId => integer().references(Categories, #id)();
  IntColumn get year => integer()();
  IntColumn get month => integer()();
  IntColumn get limitAmount => integer()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {categoryId, year, month},
  ];

  @override
  List<String> get customConstraints => [
    'CHECK (limit_amount > 0)',
    'CHECK (month >= 1 AND month <= 12)',
  ];
}
