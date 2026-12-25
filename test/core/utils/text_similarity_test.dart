import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/core/utils/text_similarity.dart';

void main() {
  group('TextSimilarity', () {
    test('normalizeMerchantText strips noise tokens, punctuation, and codes', () {
      expect(
        TextSimilarity.normalizeMerchantText('PT. INDOMARET QRIS #982341'),
        'indomaret',
      );
      expect(
        TextSimilarity.normalizeMerchantText('  Kopi Kenangan - Cab. Sudirman  '),
        'kopi kenangan sudirman',
      );
    });

    test('tokenize splits meaningful tokens and drops single chars', () {
      expect(
        TextSimilarity.tokenize('Makan di Warung A 12345'),
        ['makan', 'warung'],
      );
    });

    test('similarityScore handles exact, OCR typo, and unrelated names', () {
      expect(
        TextSimilarity.similarityScore('INDOMARET', 'Indomaret Pt'),
        1.0,
      );
      expect(
        TextSimilarity.similarityScore('lndomaret', 'Indomaret'),
        greaterThan(0.8),
      );
      expect(
        TextSimilarity.similarityScore('Kopi Kenangan', 'PLN Token Listrik'),
        lessThan(0.3),
      );
    });
  });
}
