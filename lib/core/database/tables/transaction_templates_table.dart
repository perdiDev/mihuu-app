import 'package:drift/drift.dart';

import 'cards_table.dart';
import 'categories_table.dart';

class TransactionTemplates extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 120)();
  IntColumn get amount => integer()();
  TextColumn get type => textEnum<TransactionType>()();
  IntColumn get categoryId => integer().references(Categories, #id)();
  IntColumn get cardId => integer().references(Cards, #id)();
  TextColumn get iconKey => text().withLength(min: 1, max: 50)();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => ['CHECK (amount > 0)'];
}
