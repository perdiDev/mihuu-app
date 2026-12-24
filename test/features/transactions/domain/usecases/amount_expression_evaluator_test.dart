import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/transactions/domain/usecases/amount_expression_evaluator.dart';

void main() {
  group('AmountExpressionEvaluator.evaluate', () {
    test('evaluates plain integer values with or without separators', () {
      expect(AmountExpressionEvaluator.evaluate('25000'), 25000);
      expect(AmountExpressionEvaluator.evaluate('25.000'), 25000);
      expect(AmountExpressionEvaluator.evaluate('0'), 0);
    });

    test('supports basic arithmetic operators', () {
      expect(AmountExpressionEvaluator.evaluate('15000+25000'), 40000);
      expect(AmountExpressionEvaluator.evaluate('50000-12500'), 37500);
      expect(AmountExpressionEvaluator.evaluate('3×15000'), 45000);
      expect(AmountExpressionEvaluator.evaluate('3*15000'), 45000);
      expect(AmountExpressionEvaluator.evaluate('100000÷4'), 25000);
      expect(AmountExpressionEvaluator.evaluate('100000/4'), 25000);
    });

    test('respects operator precedence', () {
      expect(AmountExpressionEvaluator.evaluate('10000+2×15000'), 40000);
      expect(AmountExpressionEvaluator.evaluate('50000-30000÷3'), 40000);
      expect(AmountExpressionEvaluator.evaluate('2×10000+3×5000'), 35000);
    });

    test('rounds integer division deterministically', () {
      expect(AmountExpressionEvaluator.evaluate('100÷3'), 33);
      expect(AmountExpressionEvaluator.evaluate('200÷3'), 67);
    });

    test('returns null for division by zero or invalid expressions', () {
      expect(AmountExpressionEvaluator.evaluate(''), isNull);
      expect(AmountExpressionEvaluator.evaluate('10000÷0'), isNull);
      expect(AmountExpressionEvaluator.evaluate('10000+'), isNull);
      expect(AmountExpressionEvaluator.evaluate('+10000'), isNull);
      expect(AmountExpressionEvaluator.evaluate('10000++5000'), isNull);
    });
  });

  group('AmountExpressionEvaluator.evaluatePreview', () {
    test('ignores trailing operator when previewing live input', () {
      expect(AmountExpressionEvaluator.evaluatePreview('25000+'), 25000);
      expect(AmountExpressionEvaluator.evaluatePreview('10000+5000×'), 15000);
    });
  });

  group('AmountExpressionEvaluator.formatExpression', () {
    test('formats operands with Indonesian thousands separators', () {
      expect(
        AmountExpressionEvaluator.formatExpression('15000+2500×2'),
        '15.000 + 2.500 × 2',
      );
      expect(
        AmountExpressionEvaluator.formatExpression('125000-'),
        '125.000 - ',
      );
      expect(AmountExpressionEvaluator.formatExpression(''), '');
    });
  });
}
