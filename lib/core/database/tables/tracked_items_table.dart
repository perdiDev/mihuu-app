import 'package:drift/drift.dart';

import 'transactions_table.dart';

@TableIndex(name: 'idx_tracked_items_expiry_date', columns: {#expiryDate})
class TrackedItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get transactionId =>
      integer().nullable().references(Transactions, #id, onDelete: KeyAction.setNull)();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  /// 'warranty' or 'restock'
  TextColumn get itemKind => text().withDefault(const Constant('warranty'))();
  DateTimeColumn get purchaseDate => dateTime()();
  DateTimeColumn get expiryDate => dateTime()();
  TextColumn get imagePath => text().nullable()();
  TextColumn get note => text().nullable()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
