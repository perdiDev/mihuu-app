import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_entity.dart';
import 'package:mihuu/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:mihuu/features/transactions/domain/usecases/save_transaction_usecase.dart';

class _FakeTransactionRepository implements TransactionRepository {
  int? lastSavedAmount;
  String? lastSavedTitle;
  String? lastSavedNote;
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
    required DateTime occurredAt,
    String? note,
  }) async {
    lastSavedTitle = title;
    lastSavedAmount = amount;
    lastSavedNote = note;
    return 1;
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
    lastUpdatedId = id;
    lastSavedTitle = title;
    lastSavedAmount = amount;
    lastSavedNote = note;
  }

  @override
  Future<void> deleteTransaction(int id) async {}
}

void main() {
  late _FakeTransactionRepository repository;
  late SaveTransactionUseCase useCase;

  setUp(() {
    repository = _FakeTransactionRepository();
    useCase = SaveTransactionUseCase(repository);
  });

  test('rejects empty title', () async {
    await expectLater(
      () => useCase(
        title: '   ',
        amount: 25000,
        type: TransactionKind.expense,
        categoryId: 1,
        occurredAt: DateTime(2026, 12, 23),
      ),
      throwsA(isA<TransactionFailure>()),
    );
  });

  test('rejects non-positive amount', () async {
    await expectLater(
      () => useCase(
        title: 'Kopi susu',
        amount: 0,
        type: TransactionKind.expense,
        categoryId: 1,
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
        occurredAt: DateTime(2026, 12, 23),
      ),
      throwsA(isA<TransactionFailure>()),
    );
  });

  test('trims title and normalizes blank note to null when saving', () async {
    final id = await useCase(
      title: '  Kopi susu  ',
      amount: 25000,
      type: TransactionKind.expense,
      categoryId: 1,
      occurredAt: DateTime(2026, 12, 23),
      note: '   ',
    );

    expect(id, 1);
    expect(repository.lastSavedTitle, 'Kopi susu');
    expect(repository.lastSavedAmount, 25000);
    expect(repository.lastSavedNote, isNull);
  });

  test('routes to updateTransaction when id is provided', () async {
    final id = await useCase(
      id: 42,
      title: 'Gaji',
      amount: 5000000,
      type: TransactionKind.income,
      categoryId: 7,
      occurredAt: DateTime(2026, 12, 25),
    );

    expect(id, 42);
    expect(repository.lastUpdatedId, 42);
    expect(repository.lastSavedAmount, 5000000);
  });
}
