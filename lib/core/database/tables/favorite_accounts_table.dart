import 'package:drift/drift.dart';

class FavoriteAccounts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get label => text().withLength(min: 1, max: 100)();
  TextColumn get category => text().withDefault(const Constant('bank'))();
  TextColumn get providerName => text().withLength(min: 1, max: 80)();
  TextColumn get accountNumber => text().withLength(min: 1, max: 80)();
  TextColumn get accountHolder => text().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
