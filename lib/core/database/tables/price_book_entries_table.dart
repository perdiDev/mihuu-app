import 'package:drift/drift.dart';

@TableIndex(name: 'idx_price_book_item_name', columns: {#itemName})
class PriceBookEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get itemName => text().withLength(min: 1, max: 120)();
  TextColumn get storeName => text().withLength(min: 1, max: 120)();
  IntColumn get price => integer()();
  TextColumn get unitLabel => text().nullable()();
  DateTimeColumn get recordedAt => dateTime()();
  TextColumn get note => text().nullable()();

  @override
  List<String> get customConstraints => ['CHECK (price > 0)'];
}
