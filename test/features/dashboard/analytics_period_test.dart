import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mihuu/features/dashboard/domain/entities/analytics_period.dart';
import 'package:mihuu/features/dashboard/presentation/widgets/analytics_period_sheet.dart';

void main() {
  group('AnalyticsPeriod', () {
    final now = DateTime(2026, 12, 25); // Friday

    test('month boundaries and stepping work accurately', () {
      final period = AnalyticsPeriod.month(DateTime(2026, 12));
      expect(period.startDate(now), DateTime(2026, 12, 1));
      expect(period.endDateInclusive(now), DateTime(2026, 12, 31));
      expect(period.endExclusive(now), DateTime(2027, 1, 1));
      expect(period.isSingleMonth, isTrue);
      expect(period.canStep, isTrue);
      expect(period.isCurrentPeriod(now), isTrue);

      final prev = period.previous();
      expect(prev.startDate(now), DateTime(2026, 11, 1));
      expect(prev.endDateInclusive(now), DateTime(2026, 11, 30));
      expect(prev.isCurrentPeriod(now), isFalse);

      final next = period.next();
      expect(next.startDate(now), DateTime(2027, 1, 1));
      expect(next.endDateInclusive(now), DateTime(2027, 1, 31));
    });

    test('week starts on Monday and steps by 7 days', () {
      final period = AnalyticsPeriod.week(now);
      expect(period.startDate(now), DateTime(2026, 12, 21));
      expect(period.endDateInclusive(now), DateTime(2026, 12, 27));
      expect(period.isSingleMonth, isFalse);
      expect(period.canStep, isTrue);
      expect(period.isCurrentPeriod(now), isTrue);

      final prev = period.previous();
      expect(prev.startDate(now), DateTime(2026, 12, 14));
      expect(prev.endDateInclusive(now), DateTime(2026, 12, 20));
    });

    test('last7Days and last30Days produce inclusive rolling ranges', () {
      final p7 = AnalyticsPeriod.last7Days(now);
      expect(p7.startDate(now), DateTime(2026, 12, 19));
      expect(p7.endDateInclusive(now), DateTime(2026, 12, 25));
      expect(p7.canStep, isFalse);

      final p30 = AnalyticsPeriod.last30Days(now);
      expect(p30.startDate(now), DateTime(2026, 11, 26));
      expect(p30.endDateInclusive(now), DateTime(2026, 12, 25));
    });

    test('quarter boundaries and stepping work across year boundary', () {
      final q4 = AnalyticsPeriod.quarter(now);
      expect(q4.quarterNumber, 4);
      expect(q4.startDate(now), DateTime(2026, 10, 1));
      expect(q4.endDateInclusive(now), DateTime(2026, 12, 31));
      expect(q4.isCurrentPeriod(now), isTrue);

      final q1Next = q4.next();
      expect(q1Next.quarterNumber, 1);
      expect(q1Next.startDate(now), DateTime(2027, 1, 1));
      expect(q1Next.endDateInclusive(now), DateTime(2027, 3, 31));
    });

    test('year boundaries and stepping work', () {
      final yr = AnalyticsPeriod.year(2026);
      expect(yr.startDate(now), DateTime(2026, 1, 1));
      expect(yr.endDateInclusive(now), DateTime(2026, 12, 31));
      expect(yr.isCurrentPeriod(now), isTrue);
      expect(yr.previous().anchorDate.year, 2025);
    });

    test('custom range orders reversed dates automatically', () {
      final custom = AnalyticsPeriod.custom(
        start: DateTime(2026, 12, 20),
        end: DateTime(2026, 12, 5),
      );
      expect(custom.startDate(now), DateTime(2026, 12, 5));
      expect(custom.endDateInclusive(now), DateTime(2026, 12, 20));
      expect(custom.endExclusive(now), DateTime(2026, 12, 21));
      expect(custom.isCurrentPeriod(now), isFalse);
      expect(custom.canStep, isFalse);
    });
  });

  group('formatAnalyticsPeriodRangeSubtitle', () {
    final now = DateTime(2026, 12, 25);

    setUpAll(() async {
      await initializeDateFormatting('en');
    });

    test('returns exact date span for quarter, last7Days, last30Days, and year',
        () {
      expect(
        formatAnalyticsPeriodRangeSubtitle(
          period: AnalyticsPeriod.quarter(now),
          localeCode: 'en',
          now: now,
        ),
        '1 Oct – 31 Dec 2026',
      );
      expect(
        formatAnalyticsPeriodRangeSubtitle(
          period: AnalyticsPeriod.last7Days(now),
          localeCode: 'en',
          now: now,
        ),
        '19 Dec – 25 Dec 2026',
      );
      expect(
        formatAnalyticsPeriodRangeSubtitle(
          period: AnalyticsPeriod.last30Days(now),
          localeCode: 'en',
          now: now,
        ),
        '26 Nov – 25 Dec 2026',
      );
      expect(
        formatAnalyticsPeriodRangeSubtitle(
          period: AnalyticsPeriod.year(2026),
          localeCode: 'en',
          now: now,
        ),
        '1 Jan – 31 Dec 2026',
      );
    });

    test('returns null for already-exact presets', () {
      expect(
        formatAnalyticsPeriodRangeSubtitle(
          period: AnalyticsPeriod.month(now),
          localeCode: 'en',
          now: now,
        ),
        isNull,
      );
      expect(
        formatAnalyticsPeriodRangeSubtitle(
          period: AnalyticsPeriod.week(now),
          localeCode: 'en',
          now: now,
        ),
        isNull,
      );
      expect(
        formatAnalyticsPeriodRangeSubtitle(
          period: AnalyticsPeriod.custom(
            start: DateTime(2026, 12, 1),
            end: DateTime(2026, 12, 10),
          ),
          localeCode: 'en',
          now: now,
        ),
        isNull,
      );
    });

    test('uses recorded date span for allTime when provided', () {
      expect(
        formatAnalyticsPeriodRangeSubtitle(
          period: AnalyticsPeriod.allTime(now),
          localeCode: 'en',
          now: now,
        ),
        isNull,
      );
      expect(
        formatAnalyticsPeriodRangeSubtitle(
          period: AnalyticsPeriod.allTime(now),
          localeCode: 'en',
          now: now,
          allTimeEarliest: DateTime(2025, 11, 2),
          allTimeLatest: DateTime(2026, 12, 25),
        ),
        '2 Nov 2025 – 25 Dec 2026',
      );
    });
  });
}
