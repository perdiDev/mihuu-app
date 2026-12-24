import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/core/database/app_database.dart';
import 'package:mihuu/features/categories/data/datasources/category_local_datasource.dart';
import 'package:mihuu/features/categories/data/repositories/category_repository_impl.dart';
import 'package:mihuu/features/categories/domain/repositories/category_repository.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';

void main() {
  late AppDatabase db;
  late CategoryRepositoryImpl repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = CategoryRepositoryImpl(CategoryLocalDataSource(db));
  });

  tearDown(() async {
    await db.close();
  });

  test('seeds rich default expense and income categories with descriptions',
      () async {
    final expenses =
        await repository.watchByType(TransactionKind.expense).first;
    final incomes = await repository.watchByType(TransactionKind.income).first;

    expect(expenses.length, greaterThanOrEqualTo(15));
    expect(incomes.length, greaterThanOrEqualTo(8));
    expect(expenses.every((c) => (c.description ?? '').isNotEmpty), isTrue);
    expect(incomes.every((c) => (c.description ?? '').isNotEmpty), isTrue);
    expect(expenses.every((c) => c.iconKey.isNotEmpty), isTrue);
    expect(incomes.every((c) => c.iconKey.isNotEmpty), isTrue);
  });

  test('creates, updates, and deletes a custom category with description',
      () async {
    final createdId = await repository.createCategory(
      name: 'Hewan Peliharaan',
      description: 'Makanan kucing, pasir, dan dokter hewan',
      type: TransactionKind.expense,
      iconKey: 'heart',
      colorHex: 0xFFF4A8B8,
    );

    var expenses = await repository.watchByType(TransactionKind.expense).first;
    final created = expenses.firstWhere((c) => c.id == createdId);
    expect(created.name, 'Hewan Peliharaan');
    expect(created.description, 'Makanan kucing, pasir, dan dokter hewan');
    expect(created.iconKey, 'heart');
    expect(created.isDefault, isFalse);

    await repository.updateCategory(
      id: createdId,
      name: 'Kucing',
      description: 'Pakan & vitamin kucing',
      type: TransactionKind.expense,
      iconKey: 'sparkles',
      colorHex: 0xFF9AC5DB,
    );

    expenses = await repository.watchByType(TransactionKind.expense).first;
    final updated = expenses.firstWhere((c) => c.id == createdId);
    expect(updated.name, 'Kucing');
    expect(updated.description, 'Pakan & vitamin kucing');
    expect(updated.iconKey, 'sparkles');
    expect(updated.colorHex, 0xFF9AC5DB);

    await repository.deleteCategory(createdId);
    expenses = await repository.watchByType(TransactionKind.expense).first;
    expect(expenses.any((c) => c.id == createdId), isFalse);
  });

  test('rejects duplicate category names within the same type', () async {
    expect(
      () => repository.createCategory(
        name: 'makan & minum',
        description: 'Duplikat',
        type: TransactionKind.expense,
        iconKey: 'restaurant',
        colorHex: 0xFFF2A7A0,
      ),
      throwsA(isA<CategoryFailure>()),
    );
  });

  test('prevents deleting default categories', () async {
    final expenses =
        await repository.watchByType(TransactionKind.expense).first;
    final defaultCategory = expenses.firstWhere((c) => c.isDefault);

    expect(
      () => repository.deleteCategory(defaultCategory.id),
      throwsA(isA<CategoryFailure>()),
    );
  });

  test('prevents deleting custom category that is referenced by a transaction',
      () async {
    final categoryId = await repository.createCategory(
      name: 'Hobi Fotografi',
      description: 'Lensa dan cetak foto',
      type: TransactionKind.expense,
      iconKey: 'sparkles',
      colorHex: 0xFFC5B4E3,
    );
    final card = await (db.select(db.cards)..limit(1)).getSingle();

    await db.into(db.transactions).insert(
          TransactionsCompanion.insert(
            title: 'Cetak foto',
            amount: 50000,
            type: TransactionType.expense,
            categoryId: categoryId,
            cardId: card.id,
            occurredAt: DateTime.now().toUtc(),
          ),
        );

    expect(
      () => repository.deleteCategory(categoryId),
      throwsA(isA<CategoryFailure>()),
    );
  });
}
