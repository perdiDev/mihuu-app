import 'package:drift/drift.dart';

import '../../../features/transactions/domain/entities/transaction_nature.dart';
import 'cards_table.dart';
import 'categories_table.dart';

@TableIndex(name: 'idx_transactions_occurred_at', columns: {#occurredAt})
@TableIndex(name: 'idx_transactions_category_id', columns: {#categoryId})
@TableIndex(name: 'idx_transactions_card_id', columns: {#cardId})
@TableIndex(name: 'idx_transactions_type', columns: {#type})
@TableIndex(name: 'idx_transactions_nature', columns: {#nature})
@TableIndex(name: 'idx_transactions_deleted_at', columns: {#deletedAt})
@TableIndex(
  name: 'idx_transactions_transfer_group_id',
  columns: {#transferGroupId},
)
@TableIndex(
  name: 'idx_transactions_parent_transfer_group_id',
  columns: {#parentTransferGroupId},
)
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 200)();
  IntColumn get amount => integer()();
  TextColumn get type => textEnum<TransactionType>()();
  TextColumn get nature =>
      textEnum<TransactionNature>().withDefault(const Constant('regular'))();
  IntColumn get categoryId => integer().references(Categories, #id)();
  IntColumn get cardId => integer().references(Cards, #id)();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get note => text().nullable()();
  TextColumn get tag => text().nullable()();
  TextColumn get transferGroupId => text().nullable()();
  TextColumn get parentTransferGroupId => text().nullable()();
  TextColumn get imagePath => text().nullable()();
  TextColumn get mood => text().nullable()();
  BoolColumn get isWorthIt => boolean().withDefault(const Constant(false))();
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
  TextColumn get postPurchaseRating => text().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => ['CHECK (amount > 0)'];
}
