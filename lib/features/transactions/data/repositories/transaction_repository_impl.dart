import '../../../../core/database/app_database.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/transaction_local_datasource.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  const TransactionRepositoryImpl(this._dataSource);

  final TransactionLocalDataSource _dataSource;

  @override
  Stream<List<TransactionEntity>> watchTransactionsByMonth({
    required int year,
    required int month,
  }) {
    return _dataSource
        .watchTransactionsByMonth(year: year, month: month)
        .map((rows) => rows.map(_mapTransactionRow).toList());
  }

  @override
  Stream<List<CategoryEntity>> watchCategoriesByType(TransactionKind type) {
    return _dataSource
        .watchCategoriesByType(_toDbType(type))
        .map((rows) => rows.map(_mapCategory).toList());
  }

  @override
  Future<int> saveTransaction({
    required String title,
    required int amount,
    required TransactionKind type,
    required int categoryId,
    required DateTime occurredAt,
    String? note,
  }) async {
    try {
      return await _dataSource.insertTransaction(
        title: title,
        amount: amount,
        type: _toDbType(type),
        categoryId: categoryId,
        occurredAt: occurredAt,
        note: note,
      );
    } on Exception catch (_) {
      throw const TransactionFailure(
        'Gagal menyimpan transaksi. Coba lagi sebentar ya.',
      );
    }
  }

  @override
  Future<void> updateTransaction({
    required int id,
    required String title,
    required int amount,
    required TransactionKind type,
    required int categoryId,
    required DateTime occurredAt,
    String? note,
  }) async {
    try {
      final updatedCount = await _dataSource.updateTransaction(
        id: id,
        title: title,
        amount: amount,
        type: _toDbType(type),
        categoryId: categoryId,
        occurredAt: occurredAt,
        note: note,
      );
      if (updatedCount == 0) {
        throw const TransactionFailure('Transaksi tidak ditemukan.');
      }
    } on TransactionFailure {
      rethrow;
    } on Exception catch (_) {
      throw const TransactionFailure(
        'Gagal memperbarui transaksi. Coba lagi sebentar ya.',
      );
    }
  }

  @override
  Future<void> deleteTransaction(int id) async {
    try {
      final deletedCount = await _dataSource.deleteTransaction(id);
      if (deletedCount == 0) {
        throw const TransactionFailure('Transaksi tidak ditemukan.');
      }
    } on TransactionFailure {
      rethrow;
    } on Exception catch (_) {
      throw const TransactionFailure(
        'Gagal menghapus transaksi. Coba lagi sebentar ya.',
      );
    }
  }

  TransactionEntity _mapTransactionRow(TransactionWithCategoryRow row) {
    final t = row.transaction;
    final c = row.category;
    return TransactionEntity(
      id: t.id,
      title: t.title,
      amount: t.amount,
      type: _toDomainType(t.type),
      categoryId: t.categoryId,
      occurredAt: t.occurredAt,
      note: t.note,
      createdAt: t.createdAt,
      categoryName: c.name,
      categoryIconKey: c.iconKey,
      categoryColorHex: c.colorHex,
    );
  }

  CategoryEntity _mapCategory(Category c) {
    return CategoryEntity(
      id: c.id,
      name: c.name,
      type: _toDomainType(c.type),
      iconKey: c.iconKey,
      colorHex: c.colorHex,
      isDefault: c.isDefault,
    );
  }

  TransactionType _toDbType(TransactionKind type) {
    return switch (type) {
      TransactionKind.income => TransactionType.income,
      TransactionKind.expense => TransactionType.expense,
    };
  }

  TransactionKind _toDomainType(TransactionType type) {
    return switch (type) {
      TransactionType.income => TransactionKind.income,
      TransactionType.expense => TransactionKind.expense,
    };
  }
}
