/// Pure Dart period model for dynamic dashboard analytics filtering.
enum AnalyticsPeriodPreset {
  month,
  week,
  last7Days,
  last30Days,
  quarter,
  year,
  allTime,
  custom,
}

class AnalyticsPeriod {
  const AnalyticsPeriod({
    required this.preset,
    required this.anchorDate,
    this.customStart,
    this.customEnd,
  });

  factory AnalyticsPeriod.month(DateTime date) {
    return AnalyticsPeriod(
      preset: AnalyticsPeriodPreset.month,
      anchorDate: DateTime(date.year, date.month),
    );
  }

  factory AnalyticsPeriod.week(DateTime date) {
    final dayOnly = DateTime(date.year, date.month, date.day);
    final monday = dayOnly.subtract(Duration(days: dayOnly.weekday - 1));
    return AnalyticsPeriod(
      preset: AnalyticsPeriodPreset.week,
      anchorDate: monday,
    );
  }

  factory AnalyticsPeriod.last7Days([DateTime? now]) {
    final ref = now ?? DateTime.now();
    return AnalyticsPeriod(
      preset: AnalyticsPeriodPreset.last7Days,
      anchorDate: DateTime(ref.year, ref.month, ref.day),
    );
  }

  factory AnalyticsPeriod.last30Days([DateTime? now]) {
    final ref = now ?? DateTime.now();
    return AnalyticsPeriod(
      preset: AnalyticsPeriodPreset.last30Days,
      anchorDate: DateTime(ref.year, ref.month, ref.day),
    );
  }

  factory AnalyticsPeriod.quarter(DateTime date) {
    final qStartMonth = ((date.month - 1) ~/ 3) * 3 + 1;
    return AnalyticsPeriod(
      preset: AnalyticsPeriodPreset.quarter,
      anchorDate: DateTime(date.year, qStartMonth),
    );
  }

  factory AnalyticsPeriod.year(int year) {
    return AnalyticsPeriod(
      preset: AnalyticsPeriodPreset.year,
      anchorDate: DateTime(year),
    );
  }

  factory AnalyticsPeriod.allTime([DateTime? now]) {
    final ref = now ?? DateTime.now();
    return AnalyticsPeriod(
      preset: AnalyticsPeriodPreset.allTime,
      anchorDate: DateTime(ref.year, ref.month, ref.day),
    );
  }

  factory AnalyticsPeriod.custom({
    required DateTime start,
    required DateTime end,
  }) {
    final startDay = DateTime(start.year, start.month, start.day);
    final endDay = DateTime(end.year, end.month, end.day);
    final orderedStart = startDay.isAfter(endDay) ? endDay : startDay;
    final orderedEnd = startDay.isAfter(endDay) ? startDay : endDay;
    return AnalyticsPeriod(
      preset: AnalyticsPeriodPreset.custom,
      anchorDate: orderedStart,
      customStart: orderedStart,
      customEnd: orderedEnd,
    );
  }

  final AnalyticsPeriodPreset preset;
  final DateTime anchorDate;
  final DateTime? customStart;
  final DateTime? customEnd;

  /// Inclusive local calendar start boundary.
  DateTime startDate([DateTime? now]) {
    final ref = now ?? DateTime.now();
    return switch (preset) {
      AnalyticsPeriodPreset.month =>
        DateTime(anchorDate.year, anchorDate.month, 1),
      AnalyticsPeriodPreset.week => DateTime(
          anchorDate.year,
          anchorDate.month,
          anchorDate.day,
        ).subtract(Duration(days: anchorDate.weekday - 1)),
      AnalyticsPeriodPreset.last7Days =>
        DateTime(ref.year, ref.month, ref.day).subtract(
          const Duration(days: 6),
        ),
      AnalyticsPeriodPreset.last30Days =>
        DateTime(ref.year, ref.month, ref.day).subtract(
          const Duration(days: 29),
        ),
      AnalyticsPeriodPreset.quarter => DateTime(
          anchorDate.year,
          ((anchorDate.month - 1) ~/ 3) * 3 + 1,
          1,
        ),
      AnalyticsPeriodPreset.year => DateTime(anchorDate.year, 1, 1),
      AnalyticsPeriodPreset.allTime => DateTime(2000, 1, 1),
      AnalyticsPeriodPreset.custom => customStart ??
          DateTime(anchorDate.year, anchorDate.month, anchorDate.day),
    };
  }

  /// Inclusive local calendar end boundary.
  DateTime endDateInclusive([DateTime? now]) {
    final ref = now ?? DateTime.now();
    return switch (preset) {
      AnalyticsPeriodPreset.month =>
        DateTime(anchorDate.year, anchorDate.month + 1, 0),
      AnalyticsPeriodPreset.week => startDate(ref).add(const Duration(days: 6)),
      AnalyticsPeriodPreset.last7Days => DateTime(ref.year, ref.month, ref.day),
      AnalyticsPeriodPreset.last30Days => DateTime(ref.year, ref.month, ref.day),
      AnalyticsPeriodPreset.quarter => DateTime(
          anchorDate.year,
          ((anchorDate.month - 1) ~/ 3) * 3 + 4,
          0,
        ),
      AnalyticsPeriodPreset.year => DateTime(anchorDate.year, 12, 31),
      AnalyticsPeriodPreset.allTime => DateTime(ref.year + 1, 12, 31),
      AnalyticsPeriodPreset.custom => customEnd ??
          DateTime(anchorDate.year, anchorDate.month, anchorDate.day),
    };
  }

  /// Exclusive local boundary suitable for `[start, endExclusive)` range queries.
  DateTime endExclusive([DateTime? now]) {
    final end = endDateInclusive(now);
    return DateTime(end.year, end.month, end.day + 1);
  }

  bool get isSingleMonth => preset == AnalyticsPeriodPreset.month;

  bool get canStep => switch (preset) {
        AnalyticsPeriodPreset.month ||
        AnalyticsPeriodPreset.week ||
        AnalyticsPeriodPreset.quarter ||
        AnalyticsPeriodPreset.year =>
          true,
        AnalyticsPeriodPreset.last7Days ||
        AnalyticsPeriodPreset.last30Days ||
        AnalyticsPeriodPreset.allTime ||
        AnalyticsPeriodPreset.custom =>
          false,
      };

  int get quarterNumber => ((anchorDate.month - 1) ~/ 3) + 1;

  bool isCurrentPeriod([DateTime? now]) {
    final ref = now ?? DateTime.now();
    return switch (preset) {
      AnalyticsPeriodPreset.month =>
        anchorDate.year == ref.year && anchorDate.month == ref.month,
      AnalyticsPeriodPreset.week => () {
          final currentMonday = DateTime(ref.year, ref.month, ref.day)
              .subtract(Duration(days: ref.weekday - 1));
          final start = startDate(ref);
          return start.year == currentMonday.year &&
              start.month == currentMonday.month &&
              start.day == currentMonday.day;
        }(),
      AnalyticsPeriodPreset.quarter => anchorDate.year == ref.year &&
          quarterNumber == (((ref.month - 1) ~/ 3) + 1),
      AnalyticsPeriodPreset.year => anchorDate.year == ref.year,
      AnalyticsPeriodPreset.last7Days ||
      AnalyticsPeriodPreset.last30Days ||
      AnalyticsPeriodPreset.allTime =>
        true,
      AnalyticsPeriodPreset.custom => false,
    };
  }

  AnalyticsPeriod previous() {
    return switch (preset) {
      AnalyticsPeriodPreset.month =>
        AnalyticsPeriod.month(DateTime(anchorDate.year, anchorDate.month - 1)),
      AnalyticsPeriodPreset.week =>
        AnalyticsPeriod.week(startDate().subtract(const Duration(days: 7))),
      AnalyticsPeriodPreset.quarter => AnalyticsPeriod.quarter(
          DateTime(anchorDate.year, anchorDate.month - 3),
        ),
      AnalyticsPeriodPreset.year => AnalyticsPeriod.year(anchorDate.year - 1),
      _ => this,
    };
  }

  AnalyticsPeriod next() {
    return switch (preset) {
      AnalyticsPeriodPreset.month =>
        AnalyticsPeriod.month(DateTime(anchorDate.year, anchorDate.month + 1)),
      AnalyticsPeriodPreset.week =>
        AnalyticsPeriod.week(startDate().add(const Duration(days: 7))),
      AnalyticsPeriodPreset.quarter => AnalyticsPeriod.quarter(
          DateTime(anchorDate.year, anchorDate.month + 3),
        ),
      AnalyticsPeriodPreset.year => AnalyticsPeriod.year(anchorDate.year + 1),
      _ => this,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AnalyticsPeriod &&
        other.preset == preset &&
        other.anchorDate == anchorDate &&
        other.customStart == customStart &&
        other.customEnd == customEnd;
  }

  @override
  int get hashCode => Object.hash(preset, anchorDate, customStart, customEnd);
}
