import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_split_entity.dart';
import 'package:mihuu/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:mihuu/features/transactions/domain/usecases/save_transaction_usecase.dart';

class _FakeTransactionRepository implements TransactionRepository {
  int? lastSavedAmount;
  String? lastSavedTitle;
  String? lastSavedNote;
  String? lastSavedTag;
  String? lastSavedImagePath;
  int? lastUpdatedId;

  @override
  Stream<List<TransactionEntity>> watchTransactionsByMonth({
    required int year,
    required int month,
  }) => const Stream.empty();

  @override
  Stream<List<CategoryEntity>> watchCategoriesByType(TransactionKind type) =>
      const Stream.empty();

  @override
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
    List<PaylaterEntryDraft>? paylaterEntries,
  }) async {
    lastSavedTitle = title;
    lastSavedAmount = amount;
    lastSavedNote = note;
    lastSavedTag = tag;
    lastSavedImagePath = imagePath;
    return 1;
  }

  @override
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
    List<PaylaterEntryDraft>? paylaterEntries,
    bool clearPaylaterEntries = false,
  }) async {
    lastUpdatedId = id;
    lastSavedTitle = title;
    lastSavedAmount = amount;
    lastSavedNote = note;
    lastSavedTag = tag;
    lastSavedImagePath = imagePath;
  }

  @override
  Future<void> setWorthIt(int id, {required bool isWorthIt}) async {}

  @override
  Future<void> setPinned(int id, {required bool isPinned}) async {}

  @override
  Future<void> setPostPurchaseRating(int id, {required String rating}) async {}

  @override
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
  }) async =>
      'tr_fake';

  @override
  Future<WalletTransferRecord?> getWalletTransferByGroupId(
    String transferGroupId,
  ) async =>
      null;

  @override
  Future<void> updateWalletTransfer({
    required String transferGroupId,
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
  }) async {}

  @override
  Future<void> deleteTransaction(int id) async {}

  @override
  Stream<List<TransactionEntity>> watchTransactionsInRange({
    required DateTime start,
    required DateTime end,
  }) => const Stream.empty();

  @override
  Stream<List<TransactionEntity>> watchTrashTransactions() =>
      const Stream.empty();

  @override
  Future<void> restoreTransaction(int id) async {}

  @override
  Future<void> permanentlyDeleteTransaction(int id) async {}

  @override
  Future<int> purgeExpiredTrash({int retentionDays = 30}) async => 0;

  @override
  Future<List<TransactionEntity>> findRecentDuplicates({
    required int amount,
    required int categoryId,
    required DateTime referenceTime,
    int withinMinutes = 15,
  }) async => const [];

  @override
  Future<int> mergeCategories({
    required int sourceCategoryId,
    required int targetCategoryId,
  }) async => 0;
}

void main() {
  late _FakeTransactionRepository repository;
  late SaveTransactionUseCase useCase;

  setUp(() {
    repository = _FakeTransactionRepository();
    useCase = SaveTransactionUseCase(repository);
  });

  test('allows empty title and trims whitespace', () async {
    final id = await useCase(
      title: '   ',
      amount: 25000,
      type: TransactionKind.expense,
      categoryId: 1,
      cardId: 1,
      occurredAt: DateTime(2026, 12, 23),
    );

    expect(id, 1);
    expect(repository.lastSavedTitle, '');
  });

  test('rejects non-positive amount', () async {
    await expectLater(
      () => useCase(
        title: 'Kopi susu',
        amount: 0,
        type: TransactionKind.expense,
        categoryId: 1,
        cardId: 1,
        occurredAt: DateTime(2026, 12, 23),
      ),
      throwsA(isA<TransactionFailure>()),
    );
  });

  test('rejects invalid categoryId', () async {
    await expectLater(
      () => useCase(
        title: 'Kopi susu',
        amount: 25000,
        type: TransactionKind.expense,
        categoryId: 0,
        cardId: 1,
        occurredAt: DateTime(2026, 12, 23),
      ),
      throwsA(isA<TransactionFailure>()),
    );
  });

  test('trims title, tag, and normalizes blank fields to null when saving', () async {
    final id = await useCase(
      title: '  Kopi susu  ',
      amount: 25000,
      type: TransactionKind.expense,
      categoryId: 1,
      cardId: 1,
      occurredAt: DateTime(2026, 12, 23),
      note: '   ',
      tag: '  Event - Jalan ke Malino  ',
      imagePath: '  /docs/receipt.jpg  ',
    );

    expect(id, 1);
    expect(repository.lastSavedTitle, 'Kopi susu');
    expect(repository.lastSavedAmount, 25000);
    expect(repository.lastSavedNote, isNull);
    expect(repository.lastSavedTag, 'Event - Jalan ke Malino');
    expect(repository.lastSavedImagePath, '/docs/receipt.jpg');
  });

  test('routes to updateTransaction when id is provided', () async {
    final id = await useCase(
      id: 42,
      title: 'Gaji',
      amount: 5000000,
      type: TransactionKind.income,
      categoryId: 7,
      cardId: 1,
      occurredAt: DateTime(2026, 12, 25),
    );

    expect(id, 42);
    expect(repository.lastUpdatedId, 42);
    expect(repository.lastSavedAmount, 5000000);
  });
}
