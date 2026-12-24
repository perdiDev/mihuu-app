import 'package:drift/drift.dart';

class ShoppingItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get listName => text().withDefault(const Constant('Belanja'))();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  IntColumn get estimatedPrice => integer().withDefault(const Constant(0))();
  IntColumn get quantity => integer().withDefault(const Constant(1))();
  BoolColumn get isChecked => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => [
    'CHECK (estimated_price >= 0)',
    'CHECK (quantity >= 1)',
  ];
}
