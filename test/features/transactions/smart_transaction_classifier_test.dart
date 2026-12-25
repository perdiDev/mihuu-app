import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_entity.dart';
import 'package:mihuu/features/transactions/domain/usecases/smart_transaction_classifier.dart';

void main() {
  final now = DateTime(2026, 12, 25, 10, 0);

  final categories = [
    const CategoryEntity(
      id: 1,
      name: 'Makan & Minum',
      iconKey: 'utensils',
      colorHex: 0xFFEF4444,
      type: TransactionKind.expense,
      isDefault: false,
    ),
    const CategoryEntity(
      id: 2,
      name: 'Belanja',
      iconKey: 'shopping_bag',
      colorHex: 0xFF3B82F6,
      type: TransactionKind.expense,
      isDefault: false,
    ),
    const CategoryEntity(
      id: 3,
      name: 'Transport',
      iconKey: 'car',
      colorHex: 0xFF10B981,
      type: TransactionKind.expense,
      isDefault: false,
    ),
    const CategoryEntity(
      id: 4,
      name: 'Gaji',
      iconKey: 'wallet',
      colorHex: 0xFF22C55E,
      type: TransactionKind.income,
      isDefault: false,
    ),
  ];

  TransactionEntity tx({
    required int id,
    required String title,
    required int categoryId,
    int cardId = 1,
    TransactionKind type = TransactionKind.expense,
    String? tag,
    DateTime? occurredAt,
  }) {
    final ts = occurredAt ?? now.subtract(const Duration(days: 2));
    return TransactionEntity(
      id: id,
      title: title,
      amount: 25000,
      type: type,
      categoryId: categoryId,
      cardId: cardId,
      occurredAt: ts,
      tag: tag,
      createdAt: ts,
    );
  }

  group('SmartTransactionClassifier', () {
    test('prefers exact/normalized history match with tags and card', () {
      final history = [
        tx(id: 1, title: 'Kopi Kenangan', categoryId: 1, cardId: 2, tag: 'kopi'),
        tx(id: 2, title: 'Kopi Kenangan', categoryId: 1, cardId: 2, tag: 'kopi'),
      ];

      final suggestion = SmartTransactionClassifier.suggest(
        title: 'kopi kenangan',
        type: TransactionKind.expense,
        categories: categories,
        history: history,
        now: now,
      );

      expect(suggestion, isNotNull);
      expect(suggestion!.categoryId, 1);
      expect(suggestion.suggestedCardId, 2);
      expect(suggestion.suggestedTags, contains('kopi'));
      expect(suggestion.confidence, greaterThanOrEqualTo(85));
    });

    test('matches OCR typos via fuzzy similarity and suggests canonical name', () {
      final history = [
        tx(id: 1, title: 'Indomaret', categoryId: 2, cardId: 3, tag: 'harian'),
      ];

      final suggestion = SmartTransactionClassifier.suggest(
        title: 'lndomaret PT',
        type: TransactionKind.expense,
        categories: categories,
        history: history,
        now: now,
      );

      expect(suggestion, isNotNull);
      expect(suggestion!.categoryId, 2);
      expect(suggestion.canonicalMerchantName, 'Indomaret');
      expect(suggestion.suggestedTags, contains('harian'));
    });

    test('falls back to Indonesian keywords on cold start', () {
      final suggestion = SmartTransactionClassifier.suggest(
        title: 'Pertamina Bensin',
        type: TransactionKind.expense,
        categories: categories,
        history: const [],
        now: now,
      );

      expect(suggestion, isNotNull);
      expect(suggestion!.categoryId, 3);
      expect(suggestion.reason, 'Kata kunci terdeteksi');
    });

    test('respects transaction kind and never suggests income for expense', () {
      final suggestion = SmartTransactionClassifier.suggest(
        title: 'Gaji Bulanan',
        type: TransactionKind.expense,
        categories: categories,
        history: const [],
        now: now,
      );

      expect(suggestion, isNotNull);
      expect(suggestion!.categoryId, isNot(4));
    });
  });
}
