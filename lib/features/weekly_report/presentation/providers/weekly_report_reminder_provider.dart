import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme_provider.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/weekly_report_calculator.dart';

const String _kLastSeenWeeklyReportKey = 'mihuu_last_seen_weekly_report_key';
const String _kSavedWeeklyReportKeys = 'mihuu_saved_weekly_report_keys';
const String _kSeenWeeklyReportKeys = 'mihuu_seen_weekly_report_keys';
const String _kSavedMonthlyWrappedKeys = 'mihuu_saved_monthly_wrapped_keys';
const String _kSeenMonthlyWrappedKeys = 'mihuu_seen_monthly_wrapped_keys';

/// Tracks active and archived weekly reports and monthly wrapped summaries so
/// they remain permanently accessible from the Analytics notification list.
class WeeklyReportReminderState {
  const WeeklyReportReminderState({
    required this.activeReportKey,
    required this.lastSeenReportKey,
    this.savedWeeklyKeys = const [],
    this.seenWeeklyKeys = const {},
    this.savedMonthlyWrappedKeys = const [],
    this.seenMonthlyWrappedKeys = const {},
  });

  final String? activeReportKey;
  final String? lastSeenReportKey;

  /// Saved weekly report window keys (`YYYY-MM-DD`), sorted newest first.
  final List<String> savedWeeklyKeys;

  /// Weekly report keys that the user has opened/seen.
  final Set<String> seenWeeklyKeys;

  /// Saved monthly wrapped keys (`YYYY-MM`), sorted newest first.
  final List<String> savedMonthlyWrappedKeys;

  /// Monthly wrapped keys that the user has opened/seen.
  final Set<String> seenMonthlyWrappedKeys;

  bool get isAvailable => activeReportKey != null;

  bool get hasUnseenReport =>
      activeReportKey != null && activeReportKey != lastSeenReportKey;

  bool get hasAnyUnread {
    if (hasUnseenReport) return true;
    for (final key in savedWeeklyKeys) {
      if (!seenWeeklyKeys.contains(key)) return true;
    }
    for (final key in savedMonthlyWrappedKeys) {
      if (!seenMonthlyWrappedKeys.contains(key)) return true;
    }
    return false;
  }

  bool get hasAnySavedItems =>
      savedWeeklyKeys.isNotEmpty || savedMonthlyWrappedKeys.isNotEmpty;

  /// Show the top-right bell whenever the user has seen the active report or
  /// already has archived weekly/monthly reports to revisit.
  bool get showTopRightBadge =>
      (activeReportKey != null && activeReportKey == lastSeenReportKey) ||
      hasAnySavedItems;

  bool isWeeklyUnread(String key) => !seenWeeklyKeys.contains(key);

  bool isWrappedUnread(String key) => !seenMonthlyWrappedKeys.contains(key);

  WeeklyReportReminderState copyWith({
    String? activeReportKey,
    bool clearActiveReportKey = false,
    String? lastSeenReportKey,
    List<String>? savedWeeklyKeys,
    Set<String>? seenWeeklyKeys,
    List<String>? savedMonthlyWrappedKeys,
    Set<String>? seenMonthlyWrappedKeys,
  }) {
    return WeeklyReportReminderState(
      activeReportKey: clearActiveReportKey
          ? null
          : (activeReportKey ?? this.activeReportKey),
      lastSeenReportKey: lastSeenReportKey ?? this.lastSeenReportKey,
      savedWeeklyKeys: savedWeeklyKeys ?? this.savedWeeklyKeys,
      seenWeeklyKeys: seenWeeklyKeys ?? this.seenWeeklyKeys,
      savedMonthlyWrappedKeys:
          savedMonthlyWrappedKeys ?? this.savedMonthlyWrappedKeys,
      seenMonthlyWrappedKeys:
          seenMonthlyWrappedKeys ?? this.seenMonthlyWrappedKeys,
    );
  }
}

/// Optional clock override so unit and widget tests can control `DateTime.now()`.
final weeklyReportClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// Formats a year and month into a sortable `YYYY-MM` wrapped archive key.
String formatMonthlyWrappedKey(int year, int month) {
  final mm = month.toString().padLeft(2, '0');
  return '$year-$mm';
}

/// Parses a `YYYY-MM` wrapped archive key into a local first-of-month DateTime.
DateTime? parseMonthlyWrappedKey(String key) {
  final parts = key.split('-');
  if (parts.length != 2) return null;
  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  if (year == null || month == null || month < 1 || month > 12) return null;
  return DateTime(year, month, 1);
}

List<String> _sortNewestFirst(Iterable<String> keys) {
  final unique = keys.toSet().toList(growable: false);
  unique.sort((a, b) => b.compareTo(a));
  return unique;
}

class WeeklyReportReminderNotifier
    extends Notifier<WeeklyReportReminderState> {
  @override
  WeeklyReportReminderState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final weekStartsOnMonday = ref.watch(
      userProfileProvider.select((s) => s.weekStartsOnMonday),
    );
    final now = ref.watch(weeklyReportClockProvider)();
    final activeKey = WeeklyReportCalculator.reportWindowKey(
      now,
      weekStartsOnMonday: weekStartsOnMonday,
    );
    final lastSeen = prefs.getString(_kLastSeenWeeklyReportKey);

    final savedWeekly = <String>{
      ...?prefs.getStringList(_kSavedWeeklyReportKeys),
      ?lastSeen,
      ?activeKey,
    };
    final seenWeekly = <String>{
      ...?prefs.getStringList(_kSeenWeeklyReportKeys),
      ?lastSeen,
    };
    final savedWrapped = <String>{
      ...?prefs.getStringList(_kSavedMonthlyWrappedKeys),
      // Always include the previous calendar month when inside the start-of-month
      // or late-December wrapped window so it stays archived permanently.
      if (now.day >= 1 && now.day <= 3)
        formatMonthlyWrappedKey(
          DateTime(now.year, now.month - 1).year,
          DateTime(now.year, now.month - 1).month,
        ),
      if (now.month == DateTime.december && now.day >= 29)
        formatMonthlyWrappedKey(now.year, now.month),
    };
    final seenWrapped = <String>{
      ...?prefs.getStringList(_kSeenMonthlyWrappedKeys),
    };

    return WeeklyReportReminderState(
      activeReportKey: activeKey,
      lastSeenReportKey: lastSeen,
      savedWeeklyKeys: _sortNewestFirst(savedWeekly),
      seenWeeklyKeys: seenWeekly,
      savedMonthlyWrappedKeys: _sortNewestFirst(savedWrapped),
      seenMonthlyWrappedKeys: seenWrapped,
    );
  }

  /// Re-evaluates the active weekly report window against the current clock.
  void refresh() {
    final weekStartsOnMonday = ref.read(userProfileProvider).weekStartsOnMonday;
    final now = ref.read(weeklyReportClockProvider)();
    final activeKey = WeeklyReportCalculator.reportWindowKey(
      now,
      weekStartsOnMonday: weekStartsOnMonday,
    );
    final nextSavedWeekly = activeKey == null
        ? state.savedWeeklyKeys
        : _sortNewestFirst([...state.savedWeeklyKeys, activeKey]);
    if (activeKey == state.activeReportKey &&
        nextSavedWeekly.length == state.savedWeeklyKeys.length) {
      return;
    }
    state = state.copyWith(
      activeReportKey: activeKey,
      clearActiveReportKey: activeKey == null,
      savedWeeklyKeys: nextSavedWeekly,
    );
  }

  /// Persists the current report window as seen so the bottom navbar indicator
  /// clears and the report stays saved in the Analytics notification list.
  Future<void> markSeen() async {
    final key = state.activeReportKey;
    if (key == null) return;
    final nextSavedWeekly = _sortNewestFirst([...state.savedWeeklyKeys, key]);
    final nextSeenWeekly = {...state.seenWeeklyKeys, key};
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_kLastSeenWeeklyReportKey, key);
    await prefs.setStringList(_kSavedWeeklyReportKeys, nextSavedWeekly);
    await prefs.setStringList(_kSeenWeeklyReportKeys, nextSeenWeekly.toList());
    state = state.copyWith(
      lastSeenReportKey: key,
      savedWeeklyKeys: nextSavedWeekly,
      seenWeeklyKeys: nextSeenWeekly,
    );
  }

  /// Marks an archived weekly report as read and ensures it is saved.
  Future<void> markWeeklyReportSeen(String key) async {
    final nextSaved = _sortNewestFirst([...state.savedWeeklyKeys, key]);
    final nextSeen = {...state.seenWeeklyKeys, key};
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setStringList(_kSavedWeeklyReportKeys, nextSaved);
    await prefs.setStringList(_kSeenWeeklyReportKeys, nextSeen.toList());
    state = state.copyWith(
      savedWeeklyKeys: nextSaved,
      seenWeeklyKeys: nextSeen,
      lastSeenReportKey:
          key == state.activeReportKey ? key : state.lastSeenReportKey,
    );
  }

  /// Ensures a monthly wrapped key (`YYYY-MM`) is saved in the archive list.
  Future<void> archiveMonthlyWrapped(String key) async {
    if (state.savedMonthlyWrappedKeys.contains(key)) return;
    final nextSaved = _sortNewestFirst([...state.savedMonthlyWrappedKeys, key]);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setStringList(_kSavedMonthlyWrappedKeys, nextSaved);
    state = state.copyWith(savedMonthlyWrappedKeys: nextSaved);
  }

  /// Marks a monthly wrapped summary as opened/seen and keeps it archived.
  Future<void> markMonthlyWrappedSeen(String key) async {
    final nextSaved = _sortNewestFirst([...state.savedMonthlyWrappedKeys, key]);
    final nextSeen = {...state.seenMonthlyWrappedKeys, key};
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setStringList(_kSavedMonthlyWrappedKeys, nextSaved);
    await prefs.setStringList(_kSeenMonthlyWrappedKeys, nextSeen.toList());
    state = state.copyWith(
      savedMonthlyWrappedKeys: nextSaved,
      seenMonthlyWrappedKeys: nextSeen,
    );
  }

  /// Clears the seen marker so the navbar mini owl and intro overlay appear again.
  Future<void> resetSeen() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(_kLastSeenWeeklyReportKey);
    final nextSeen = {...state.seenWeeklyKeys};
    if (state.activeReportKey != null) {
      nextSeen.remove(state.activeReportKey);
      await prefs.setStringList(_kSeenWeeklyReportKeys, nextSeen.toList());
    }
    state = WeeklyReportReminderState(
      activeReportKey: state.activeReportKey,
      lastSeenReportKey: null,
      savedWeeklyKeys: state.savedWeeklyKeys,
      seenWeeklyKeys: nextSeen,
      savedMonthlyWrappedKeys: state.savedMonthlyWrappedKeys,
      seenMonthlyWrappedKeys: state.seenMonthlyWrappedKeys,
    );
  }
}

final weeklyReportReminderProvider =
    NotifierProvider<WeeklyReportReminderNotifier, WeeklyReportReminderState>(
  WeeklyReportReminderNotifier.new,
);
