import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';

class TransactionWithCategoryRow {
  const TransactionWithCategoryRow({
    required this.transaction,
    required this.category,
  });

  final Transaction transaction;
  final Category category;
}

class TransactionLocalDataSource {
  const TransactionLocalDataSource(this._db);

  final AppDatabase _db;

  Stream<List<TransactionWithCategoryRow>> watchTransactionsByMonth({
    required int year,
    required int month,
  }) {
    final start = DateTime(year, month);
    final nextMonthStart = DateTime(year, month + 1);

    final query = _db.select(_db.transactions).join([
      innerJoin(
        _db.categories,
        _db.categories.id.equalsExp(_db.transactions.categoryId),
      ),
    ])
      ..where(
        _db.transactions.occurredAt.isBiggerOrEqualValue(start) &
            _db.transactions.occurredAt.isSmallerThanValue(nextMonthStart),
      )
      ..orderBy([
        OrderingTerm.desc(_db.transactions.occurredAt),
        OrderingTerm.desc(_db.transactions.id),
      ]);

    return query.watch().map((rows) {
      return rows
          .map(
            (row) => TransactionWithCategoryRow(
              transaction: row.readTable(_db.transactions),
              category: row.readTable(_db.categories),
            ),
          )
          .toList();
    });
  }

  Stream<List<Category>> watchCategoriesByType(TransactionType type) {
    final query = _db.select(_db.categories)
      ..where((c) => c.type.equalsValue(type))
      ..orderBy([(c) => OrderingTerm.asc(c.id)]);
    return query.watch();
  }

  Future<int> insertTransaction({
    required String title,
    required int amount,
    required TransactionType type,
    required int categoryId,
    required DateTime occurredAt,
    String? note,
  }) {
    return _db.into(_db.transactions).insert(
          TransactionsCompanion.insert(
            title: title,
            amount: amount,
            type: type,
            categoryId: categoryId,
            occurredAt: occurredAt,
            note: Value(note),
          ),
        );
  }

  Future<int> updateTransaction({
    required int id,
    required String title,
    required int amount,
    required TransactionType type,
    required int categoryId,
    required DateTime occurredAt,
    String? note,
  }) {
    final query = _db.update(_db.transactions)..where((t) => t.id.equals(id));
    return query.write(
      TransactionsCompanion(
        title: Value(title),
        amount: Value(amount),
        type: Value(type),
        categoryId: Value(categoryId),
        occurredAt: Value(occurredAt),
        note: Value(note),
      ),
    );
  }

  Future<int> deleteTransaction(int id) {
    final query = _db.delete(_db.transactions)..where((t) => t.id.equals(id));
    return query.go();
  }
}
