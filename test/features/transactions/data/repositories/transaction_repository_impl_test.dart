import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/core/database/app_database.dart';
import 'package:mihuu/features/transactions/data/datasources/transaction_local_datasource.dart';
import 'package:mihuu/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';

void main() {
  late AppDatabase db;
  late TransactionRepositoryImpl repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = TransactionRepositoryImpl(TransactionLocalDataSource(db));
  });

  tearDown(() async {
    await db.close();
  });

  test('watchCategoriesByType returns seeded categories per type', () async {
    final expenses =
        await repository.watchCategoriesByType(TransactionKind.expense).first;
    final incomes =
        await repository.watchCategoriesByType(TransactionKind.income).first;

    expect(expenses.length, 6);
    expect(incomes.length, 4);
    expect(expenses.every((c) => c.type == TransactionKind.expense), isTrue);
    expect(incomes.every((c) => c.type == TransactionKind.income), isTrue);
  });

  test('CRUD and monthly stream filter work correctly', () async {
    final expenseCategories =
        await repository.watchCategoriesByType(TransactionKind.expense).first;
    final categoryId = expenseCategories.first.id;

    final decId = await repository.saveTransaction(
      title: 'Makan siang',
      amount: 25000,
      type: TransactionKind.expense,
      categoryId: categoryId,
      occurredAt: DateTime(2026, 12, 10),
      note: 'Nasi padang',
    );
    await repository.saveTransaction(
      title: 'Kopi November',
      amount: 18000,
      type: TransactionKind.expense,
      categoryId: categoryId,
      occurredAt: DateTime(2026, 11, 20),
    );

    final decList = await repository
        .watchTransactionsByMonth(year: 2026, month: 12)
        .first;
    expect(decList.length, 1);
    expect(decList.first.title, 'Makan siang');
    expect(decList.first.categoryName, isNotNull);

    await repository.updateTransaction(
      id: decId,
      title: 'Makan malam',
      amount: 35000,
      type: TransactionKind.expense,
      categoryId: categoryId,
      occurredAt: DateTime(2026, 12, 10),
      note: 'Sate ayam',
    );

    final afterUpdate = await repository
        .watchTransactionsByMonth(year: 2026, month: 12)
        .first;
    expect(afterUpdate.first.title, 'Makan malam');
    expect(afterUpdate.first.amount, 35000);

    await repository.deleteTransaction(decId);
    final afterDelete = await repository
        .watchTransactionsByMonth(year: 2026, month: 12)
        .first;
    expect(afterDelete, isEmpty);
  });
}
