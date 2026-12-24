import 'package:drift/drift.dart';

import 'categories_table.dart';
import 'transactions_table.dart';

@TableIndex(
  name: 'idx_transaction_splits_tx_id',
  columns: {#transactionId},
)
@TableIndex(
  name: 'idx_transaction_splits_category_id',
  columns: {#categoryId},
)
class TransactionSplits extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get transactionId => integer().references(
        Transactions,
        #id,
        onDelete: KeyAction.cascade,
      )();
  IntColumn get categoryId => integer().references(Categories, #id)();
  IntColumn get amount => integer()();
  TextColumn get note => text().nullable()();

  @override
  List<String> get customConstraints => ['CHECK (amount > 0)'];
}
