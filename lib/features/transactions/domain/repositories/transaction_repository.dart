import '../entities/category_entity.dart';
import '../entities/transaction_entity.dart';
import '../entities/transaction_split_entity.dart';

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
    required int cardId,
    required DateTime occurredAt,
    String? note,
    String? tag,
    String? imagePath,
    String? mood,
    bool isWorthIt = false,
    List<TransactionSplitEntity> splits = const [],
  });

  Future<void> updateTransaction({
    required int id,
    required String title,
    required int amount,
    required TransactionKind type,
    required int categoryId,
    required int cardId,
    required DateTime occurredAt,
    String? note,
    String? tag,
    String? imagePath,
    String? mood,
    bool? isWorthIt,
    List<TransactionSplitEntity> splits = const [],
  });

  Future<void> setWorthIt(int id, {required bool isWorthIt});

  Future<void> setPinned(int id, {required bool isPinned});

  Future<void> setPostPurchaseRating(int id, {required String rating});

  Future<String> saveWalletTransfer({
    required int fromCardId,
    required int toCardId,
    required int amount,
    required int expenseCategoryId,
    required int incomeCategoryId,
    required DateTime occurredAt,
    required String outgoingTitle,
    required String incomingTitle,
    String? outgoingNote,
    String? incomingNote,
    int adminFee = 0,
    int? adminFeeCategoryId,
    String? adminFeeTitle,
    String? adminFeeNote,
  });

  Future<void> deleteTransaction(int id);

  Stream<List<TransactionEntity>> watchTransactionsInRange({
    required DateTime start,
    required DateTime end,
  });

  Stream<List<TransactionEntity>> watchTrashTransactions();

  Future<void> restoreTransaction(int id);

  Future<void> permanentlyDeleteTransaction(int id);

  Future<int> purgeExpiredTrash({int retentionDays = 30});

  Future<List<TransactionEntity>> findRecentDuplicates({
    required int amount,
    required int categoryId,
    required DateTime referenceTime,
    int withinMinutes = 15,
  });

  /// Safely merges [sourceCategoryId] into [targetCategoryId], returning the
  /// number of transactions moved.
  Future<int> mergeCategories({
    required int sourceCategoryId,
    required int targetCategoryId,
  });
}
