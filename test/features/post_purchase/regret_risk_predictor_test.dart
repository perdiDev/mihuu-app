import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/post_purchase/domain/regret_risk_predictor.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_entity.dart';

TransactionEntity _tx({
  required int id,
  required int amount,
  required int categoryId,
  required DateTime occurredAt,
  String? postPurchaseRating,
  bool isWorthIt = false,
  TransactionKind type = TransactionKind.expense,
  DateTime? deletedAt,
}) {
  return TransactionEntity(
    id: id,
    title: 'Tx $id',
    amount: amount,
    type: type,
    categoryId: categoryId,
    cardId: 1,
    occurredAt: occurredAt,
    createdAt: occurredAt,
    postPurchaseRating: postPurchaseRating,
    isWorthIt: isWorthIt,
    deletedAt: deletedAt,
  );
}

void main() {
  group('RegretRiskPredictor', () {
    test('returns cold-start hint when fewer than 3 evaluated transactions exist', () {
      final result = RegretRiskPredictor.assess(
        transactions: [
          _tx(
            id: 1,
            amount: 100000,
            categoryId: 1,
            occurredAt: DateTime(2026, 12, 10, 22),
            postPurchaseRating: 'regret',
          ),
          _tx(
            id: 2,
            amount: 80000,
            categoryId: 1,
            occurredAt: DateTime(2026, 12, 11, 23),
            isWorthIt: true,
          ),
        ],
        amount: 120000,
        atTime: DateTime(2026, 12, 12, 22),
        categoryId: 1,
      );

      expect(result.hasEnoughData, isFalse);
      expect(result.sampleCount, 2);
      expect(result.worthItScorePercent, 100);
      expect(result.summaryId, contains('minimal 3'));
    });

    test('detects high regret risk for late-night large purchases in risky category', () {
      final history = [
        _tx(
          id: 1,
          amount: 200000,
          categoryId: 5,
          occurredAt: DateTime(2026, 12, 1, 22),
          postPurchaseRating: 'regret',
        ),
        _tx(
          id: 2,
          amount: 250000,
          categoryId: 5,
          occurredAt: DateTime(2026, 12, 2, 23),
          postPurchaseRating: 'regret',
        ),
        _tx(
          id: 3,
          amount: 180000,
          categoryId: 5,
          occurredAt: DateTime(2026, 12, 3, 21),
          postPurchaseRating: 'regret',
        ),
        _tx(
          id: 4,
          amount: 30000,
          categoryId: 2,
          occurredAt: DateTime(2026, 12, 4, 12),
          isWorthIt: true,
        ),
      ];

      final result = RegretRiskPredictor.assess(
        transactions: history,
        amount: 220000,
        atTime: DateTime(2026, 12, 15, 22),
        categoryId: 5,
        categoryName: 'Hiburan',
      );

      expect(result.hasEnoughData, isTrue);
      expect(result.level, RegretRiskLevel.high);
      expect(result.regretRiskPercent, greaterThanOrEqualTo(65));
      expect(
        result.regretRiskPercent + result.worthItScorePercent,
        equals(100),
      );
      expect(result.riskFactorsId, isNotEmpty);
      expect(result.riskFactorsEn, isNotEmpty);
    });

    test('detects low regret risk for worth-it pattern and ignores income/deleted', () {
      final history = [
        _tx(
          id: 1,
          amount: 35000,
          categoryId: 1,
          occurredAt: DateTime(2026, 12, 1, 9),
          postPurchaseRating: 'loved',
        ),
        _tx(
          id: 2,
          amount: 40000,
          categoryId: 1,
          occurredAt: DateTime(2026, 12, 2, 10),
          isWorthIt: true,
        ),
        _tx(
          id: 3,
          amount: 25000,
          categoryId: 1,
          occurredAt: DateTime(2026, 12, 3, 8),
          postPurchaseRating: 'loved',
        ),
        _tx(
          id: 4,
          amount: 500000,
          categoryId: 1,
          occurredAt: DateTime(2026, 12, 4, 9),
          postPurchaseRating: 'regret',
          deletedAt: DateTime(2026, 12, 5),
        ),
        _tx(
          id: 5,
          amount: 5000000,
          categoryId: 1,
          occurredAt: DateTime(2026, 12, 4, 9),
          postPurchaseRating: 'regret',
          type: TransactionKind.income,
        ),
      ];

      final result = RegretRiskPredictor.assess(
        transactions: history,
        amount: 30000,
        atTime: DateTime(2026, 12, 15, 9),
        categoryId: 1,
      );

      expect(result.hasEnoughData, isTrue);
      expect(result.sampleCount, 3);
      expect(result.level, RegretRiskLevel.low);
      expect(result.worthItScorePercent, equals(100));
      expect(result.regretRiskPercent, equals(0));
    });

    test('handles neutral rating as moderate regret score within bounds', () {
      final history = [
        _tx(
          id: 1,
          amount: 75000,
          categoryId: 3,
          occurredAt: DateTime(2026, 12, 1, 13),
          postPurchaseRating: 'neutral',
        ),
        _tx(
          id: 2,
          amount: 80000,
          categoryId: 3,
          occurredAt: DateTime(2026, 12, 2, 14),
          postPurchaseRating: 'neutral',
        ),
        _tx(
          id: 3,
          amount: 90000,
          categoryId: 3,
          occurredAt: DateTime(2026, 12, 3, 15),
          postPurchaseRating: 'neutral',
        ),
      ];

      final result = RegretRiskPredictor.assess(
        transactions: history,
        amount: 85000,
        atTime: DateTime(2026, 12, 10, 14),
        categoryId: 3,
      );

      expect(result.hasEnoughData, isTrue);
      expect(result.regretRiskPercent, equals(35));
      expect(result.worthItScorePercent, equals(65));
      expect(result.level, RegretRiskLevel.medium);
    });
  });
}
