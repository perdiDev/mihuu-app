import '../entities/category_entity.dart';
import '../entities/transaction_entity.dart';

class TransactionFailure implements Exception {
  const TransactionFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract interface class TransactionRepository {
  Stream<List<TransactionEntity>> watchTransactionsByMonth({
    required int year,
    required int month,
  });

  Stream<List<CategoryEntity>> watchCategoriesByType(TransactionKind type);

  Future<int> saveTransaction({
    required String title,
    required int amount,
    required TransactionKind type,
    required int categoryId,
    required DateTime occurredAt,
    String? note,
  });

  Future<void> updateTransaction({
    required int id,
    required String title,
    required int amount,
    required TransactionKind type,
    required int categoryId,
    required DateTime occurredAt,
    String? note,
  });

  Future<void> deleteTransaction(int id);
}
