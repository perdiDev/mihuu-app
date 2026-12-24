import 'package:drift/drift.dart';

enum TransactionType { income, expense }

class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get description => text().withLength(min: 0, max: 200).nullable()();
  TextColumn get type => textEnum<TransactionType>()();
  TextColumn get iconKey => text().withLength(min: 1, max: 64)();
  IntColumn get colorHex => integer()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
}
