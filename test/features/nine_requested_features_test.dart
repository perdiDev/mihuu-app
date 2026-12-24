import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/core/theme/theme_preset.dart';
import 'package:mihuu/core/utils/icon_keyword_search.dart';
import 'package:mihuu/features/dashboard/domain/entities/calendar_heatmap_data.dart';
import 'package:mihuu/features/receipt_scanner/domain/usecases/receipt_image_quality.dart';
import 'package:mihuu/features/savings/presentation/widgets/savings_icon_helper.dart';
import 'package:mihuu/features/weekly_report/domain/weekly_report_calculator.dart';

void main() {
  group('Icon keyword search (Bahasa Indonesia)', () {
    test('finds matching icons for kopi, skincare, motor, and kado', () {
      expect(
        filterIconOptions(kMihuuIconCatalog, 'kopi').map((e) => e.key),
        contains('coffee'),
      );
      expect(
        filterIconOptions(kMihuuIconCatalog, 'skincare').map((e) => e.key),
        contains('sparkles'),
      );
      expect(
        filterIconOptions(kMihuuIconCatalog, 'motor').map((e) => e.key),
        contains('fuel'),
      );
      expect(
        filterIconOptions(kMihuuIconCatalog, 'kado').map((e) => e.key),
        contains('card_giftcard'),
      );
    });

    test('filters savings icon choices by Indonesian keywords', () {
      final result = filterSavingsIconChoices(savingsIconChoices, 'kado');
      expect(result.map((e) => e.key), contains('heart'));

      final skincare =
          filterSavingsIconChoices(savingsIconChoices, 'skincare');
      expect(skincare.map((e) => e.key), contains('sparkles'));
    });
  });

  group('Receipt image quality evaluation', () {
    test('flags dark and blurry uniform sample', () {
      final report = evaluateReceiptLumaSamples(List<int>.filled(64, 20));
      expect(report.isTooDark, isTrue);
      expect(report.isTooBlurry, isTrue);
      expect(report.warningMessage, isNotNull);
    });

    test('flags dark image with sharp contrast', () {
      final samples = List<int>.generate(64, (i) => i.isEven ? 10 : 70);
      final report = evaluateReceiptLumaSamples(samples);
      expect(report.isTooDark, isTrue);
      expect(report.isTooBlurry, isFalse);
      expect(report.warningMessage, contains('gelap'));
    });

    test('passes bright high-contrast receipt sample', () {
      final samples = List<int>.generate(64, (i) => i.isEven ? 240 : 40);
      final report = evaluateReceiptLumaSamples(samples);
      expect(report.hasIssue, isFalse);
      expect(report.warningMessage, isNull);
    });
  });

  group('Custom week start (Senin vs Minggu)', () {
    test('calendar heatmap computes offset for Monday vs Sunday start', () {
      // 2026-11-01 is a Sunday (weekday == 7).
      final mondayStart = buildCalendarHeatmap(
        year: 2026,
        month: 11,
        transactions: const [],
        today: DateTime(2026, 11, 10),
        weekStartsOnMonday: true,
      );
      final sundayStart = buildCalendarHeatmap(
        year: 2026,
        month: 11,
        transactions: const [],
        today: DateTime(2026, 11, 10),
        weekStartsOnMonday: false,
      );
      expect(mondayStart.firstWeekdayOffset, 6);
      expect(sundayStart.firstWeekdayOffset, 0);
    });

    test('weekly report aligns range to Monday or Sunday when specified', () {
      // Wednesday, 2026-12-23
      final wednesday = DateTime(2026, 12, 23);
      final monReport = WeeklyReportCalculator.compute(
        allTransactions: const [],
        now: wednesday,
        weekStartsOnMonday: true,
      );
      final sunReport = WeeklyReportCalculator.compute(
        allTransactions: const [],
        now: wednesday,
        weekStartsOnMonday: false,
      );

      expect(monReport.startDate, DateTime(2026, 12, 21));
      expect(monReport.endDate, DateTime(2026, 12, 27));
      expect(sunReport.startDate, DateTime(2026, 12, 20));
      expect(sunReport.endDate, DateTime(2026, 12, 26));
    });
  });

  group('Typography switcher presets', () {
    test('exposes three bundled offline style labels and preserves fromName', () {
      expect(MihuuFontFamily.dmSans.displayName, 'Rounded Imut');
      expect(MihuuFontFamily.plusJakartaSans.displayName, 'Modern Bersih');
      expect(MihuuFontFamily.inter.displayName, 'Jurnal Hangat');
      expect(
        MihuuFontFamily.fromName('plusJakartaSans'),
        MihuuFontFamily.plusJakartaSans,
      );
      expect(MihuuFontFamily.fromName('dmSans'), MihuuFontFamily.dmSans);
      expect(MihuuFontFamily.fromName('inter'), MihuuFontFamily.inter);
    });
  });
}
