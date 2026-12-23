import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/receipt_scanner/domain/entities/ocr_text_block.dart';
import 'package:mihuu/features/receipt_scanner/domain/usecases/receipt_parser.dart';

OcrTextLine _line(
  String text, {
  required double left,
  required double top,
  double right = 200,
  double height = 20,
}) {
  return OcrTextLine(
    text: text,
    boundingBox: OcrBoundingBox(
      left: left,
      top: top,
      right: right,
      bottom: top + height,
    ),
  );
}

void main() {
  const parser = ReceiptParser();

  group('ReceiptParser', () {
    test('parses minimarket receipt with split left/right columns', () {
      final result = parser.parse([
        _line('INDOMARET POINT', left: 20, top: 10),
        _line('12/05/2026', left: 20, top: 40),
        // Separate ML Kit blocks on the same visual row (slight y offset)
        _line('Air Mineral 600ml', left: 20, top: 80),
        _line('5.000', left: 260, top: 84),
        _line('Roti Tawar', left: 20, top: 112),
        _line('16.500', left: 260, top: 110),
        _line('SUBTOTAL', left: 20, top: 150),
        _line('21.500', left: 260, top: 151),
        _line('TOTAL BELANJA', left: 20, top: 182),
        _line('Rp 21.500', left: 240, top: 183),
      ]);

      expect(result.merchantName, 'INDOMARET POINT');
      expect(result.totalAmount, 21500);
      expect(result.occurredAt, DateTime(2026, 5, 12));
      expect(result.hasTotal, isTrue);
      expect(result.confidenceNote, contains('TOTAL BELANJA'));
    });

    test('parses cafe receipt preferring GRAND TOTAL and comma thousands', () {
      final result = parser.parse([
        _line('Kopi Senja', left: 20, top: 10),
        _line('Latte Aren', left: 20, top: 50),
        _line('25,000', left: 250, top: 52),
        _line('Croissant', left: 20, top: 80),
        _line('22,000', left: 250, top: 81),
        _line('SUBTOTAL 47,000', left: 20, top: 120),
        _line('GRAND TOTAL', left: 20, top: 150),
        _line('Rp 47,000.00', left: 230, top: 152),
        _line('QRIS 47,000', left: 20, top: 185),
      ]);

      expect(result.merchantName, 'Kopi Senja');
      expect(result.totalAmount, 47000);
      expect(result.confidenceNote, contains('GRAND TOTAL'));
    });

    test('ignores KEMBALI and TUNAI when extracting total', () {
      final result = parser.parse([
        _line('Warung Makan Bahagia', left: 20, top: 10),
        _line('Nasi Goreng', left: 20, top: 50),
        _line('18.000', left: 250, top: 50),
        _line('TOTAL', left: 20, top: 90),
        _line('18.000', left: 250, top: 92),
        _line('TUNAI', left: 20, top: 125),
        _line('50.000', left: 250, top: 126),
        _line('KEMBALI', left: 20, top: 160),
        _line('32.000', left: 250, top: 160),
      ]);

      expect(result.merchantName, 'Warung Makan Bahagia');
      expect(result.totalAmount, 18000);
    });

    test('fixes OCR digit typos like O->0 and l/I->1 in price tokens', () {
      final result = parser.parse([
        _line('Toko Buku Ceria', left: 20, top: 10),
        _line('Buku Tulis', left: 20, top: 50),
        _line('Rp 15.O00', left: 240, top: 50),
        _line('QRIS', left: 20, top: 90),
        _line('Rp l5.O00', left: 240, top: 90),
      ]);

      expect(result.merchantName, 'Toko Buku Ceria');
      expect(result.totalAmount, 15000);
      expect(result.confidenceNote, contains('QRIS'));
    });

    test('returns null total and friendly note when no clear total exists', () {
      final result = parser.parse([
        _line('Struk Buram', left: 20, top: 10),
        _line('Terima kasih telah berbelanja', left: 20, top: 50),
      ]);

      expect(result.totalAmount, isNull);
      expect(result.hasTotal, isFalse);
      expect(result.confidenceNote, contains('belum terdeteksi'));
    });

    test('handles empty OCR result gracefully', () {
      final result = parser.parse(const []);

      expect(result.merchantName, isNull);
      expect(result.totalAmount, isNull);
      expect(result.items, isEmpty);
      expect(result.rawText, isEmpty);
    });
  });
}
