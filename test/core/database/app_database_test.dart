import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/core/database/app_database.dart';
import 'package:mihuu/core/theme/currency_formatter.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('seeds default Indonesian categories on first creation', () async {
    final allCategories = await db.select(db.categories).get();
    final expenses = allCategories
        .where((c) => c.type == TransactionType.expense)
        .map((c) => c.name)
        .toList();
    final incomes = allCategories
        .where((c) => c.type == TransactionType.income)
        .map((c) => c.name)
        .toList();

    expect(allCategories.every((c) => c.isDefault), isTrue);
    expect(expenses, [
      'Makan & Minum',
      'Jajan',
      'Transport',
      'Belanja',
      'Tagihan',
      'Lainnya',
    ]);
    expect(incomes, ['Gaji', 'Bonus', 'Hadiah', 'Lainnya']);
  });

  test(
    'inserts and queries transaction with exact integer Rupiah amount',
    () async {
      final foodCategory =
          await (db.select(db.categories)..where(
                (t) =>
                    t.name.equals('Makan & Minum') &
                    t.type.equalsValue(TransactionType.expense),
              ))
              .getSingle();

      final occurredAt = DateTime.utc(2026, 12, 23, 12, 0);
      final insertedId = await db
          .into(db.transactions)
          .insert(
            TransactionsCompanion.insert(
              title: 'Kopi susu',
              amount: 25000,
              type: TransactionType.expense,
              categoryId: foodCategory.id,
              occurredAt: occurredAt,
              note: const Value('Di dekat kantor'),
            ),
          );

      final saved = await (db.select(
        db.transactions,
      )..where((t) => t.id.equals(insertedId))).getSingle();

      expect(saved.title, 'Kopi susu');
      expect(saved.amount, 25000);
      expect(saved.type, TransactionType.expense);
      expect(saved.categoryId, foodCategory.id);
      expect(saved.note, 'Di dekat kantor');
      expect(CurrencyFormatter.format(saved.amount), 'Rp25.000');
    },
  );

  test('rejects non-positive transaction amount', () async {
    final category = await db.select(db.categories).get();
    final occurredAt = DateTime.utc(2026, 12, 23, 12, 0);

    await expectLater(
      db
          .into(db.transactions)
          .insert(
            TransactionsCompanion.insert(
              title: 'Transaksi nol',
              amount: 0,
              type: TransactionType.expense,
              categoryId: category.first.id,
              occurredAt: occurredAt,
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
  });

  test('enforces foreign key constraint on categoryId', () async {
    final occurredAt = DateTime.utc(2026, 12, 23, 12, 0);

    await expectLater(
      db
          .into(db.transactions)
          .insert(
            TransactionsCompanion.insert(
              title: 'Kategori tidak ada',
              amount: 10000,
              type: TransactionType.expense,
              categoryId: 9999,
              occurredAt: occurredAt,
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
  });
}
