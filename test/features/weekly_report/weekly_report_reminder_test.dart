import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mihuu/core/theme/app_theme_provider.dart';
import 'package:mihuu/core/theme/mihuu_theme.dart';
import 'package:mihuu/core/theme/theme_preset.dart';
import 'package:mihuu/core/theme/mihuu_design_system.dart';
import 'package:mihuu/core/widgets/mihuu_reminder_owl.dart';
import 'package:mihuu/core/widgets/mihuu_ui.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mihuu/features/weekly_report/domain/weekly_report_calculator.dart';
import 'package:mihuu/features/weekly_report/presentation/providers/weekly_report_reminder_provider.dart';
import 'package:mihuu/features/weekly_report/presentation/screens/report_notifications_screen.dart';
import 'package:mihuu/features/weekly_report/presentation/widgets/weekly_report_intro_overlay.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
    await initializeDateFormatting('en_US', null);
  });
  group('WeeklyReportCalculator.reportWindowKey', () {
    test('returns null outside the weekly report window', () {
      // Wednesday 12:00
      final wed = DateTime(2026, 12, 30, 12, 0);
      expect(
        WeeklyReportCalculator.reportWindowKey(wed, weekStartsOnMonday: true),
        isNull,
      );
      expect(
        WeeklyReportCalculator.reportWindowKey(wed, weekStartsOnMonday: false),
        isNull,
      );
    });

    test('Sunday evening and Monday morning share the same key (Mon start)', () {
      final sunEvening = DateTime(2026, 12, 27, 19, 0); // Sunday
      final monMorning = DateTime(2026, 12, 28, 9, 0); // Monday
      final keySun = WeeklyReportCalculator.reportWindowKey(
        sunEvening,
        weekStartsOnMonday: true,
      );
      final keyMon = WeeklyReportCalculator.reportWindowKey(
        monMorning,
        weekStartsOnMonday: true,
      );
      expect(keySun, '2026-12-27');
      expect(keyMon, '2026-12-27');
    });

    test('Saturday evening and Sunday morning share the same key (Sun start)', () {
      final satEvening = DateTime(2026, 12, 26, 20, 0); // Saturday
      final sunMorning = DateTime(2026, 12, 27, 10, 0); // Sunday
      expect(
        WeeklyReportCalculator.reportWindowKey(
          satEvening,
          weekStartsOnMonday: false,
        ),
        '2026-12-26',
      );
      expect(
        WeeklyReportCalculator.reportWindowKey(
          sunMorning,
          weekStartsOnMonday: false,
        ),
        '2026-12-26',
      );
    });
  });

  group('weeklyReportReminderProvider', () {
    test('transitions from unseen navbar indicator to top-right badge on markSeen', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          weeklyReportClockProvider.overrideWithValue(
            () => DateTime(2026, 12, 28, 9, 0), // Monday morning
          ),
        ],
      );
      addTearDown(container.dispose);

      final initial = container.read(weeklyReportReminderProvider);
      expect(initial.isAvailable, isTrue);
      expect(initial.hasUnseenReport, isTrue);
      expect(initial.showTopRightBadge, isTrue);
      expect(initial.hasAnyUnread, isTrue);

      await container.read(weeklyReportReminderProvider.notifier).markSeen();

      final afterSeen = container.read(weeklyReportReminderProvider);
      expect(afterSeen.isAvailable, isTrue);
      expect(afterSeen.hasUnseenReport, isFalse);
      expect(afterSeen.showTopRightBadge, isTrue);
      expect(afterSeen.hasAnyUnread, isFalse);
      expect(afterSeen.savedWeeklyKeys, contains('2026-12-27'));
      expect(prefs.getString('mihuu_last_seen_weekly_report_key'), '2026-12-27');
    });

    test('hides both indicators outside the weekly and monthly report windows', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          weeklyReportClockProvider.overrideWithValue(
            () => DateTime(2026, 11, 18, 12, 0), // Mid-November Wednesday
          ),
        ],
      );
      addTearDown(container.dispose);

      final state = container.read(weeklyReportReminderProvider);
      expect(state.isAvailable, isFalse);
      expect(state.hasUnseenReport, isFalse);
      expect(state.showTopRightBadge, isFalse);
    });

    test('parses archived weekly report keys and keeps bell visible with saved history', () async {
      final parsed = WeeklyReportCalculator.parseReportWindowKey('2026-12-27');
      expect(parsed, DateTime(2026, 12, 27));
      expect(WeeklyReportCalculator.parseReportWindowKey('bad-key'), isNull);
      final range = WeeklyReportCalculator.weekRangeForEndDate(parsed!);
      expect(range.startDate, DateTime(2026, 12, 21));
      expect(range.endDate, DateTime(2026, 12, 27));

      SharedPreferences.setMockInitialValues({
        'mihuu_saved_weekly_report_keys': ['2026-12-20', '2026-12-27'],
        'mihuu_seen_weekly_report_keys': ['2026-12-20'],
        'mihuu_saved_monthly_wrapped_keys': ['2026-11'],
        'mihuu_seen_monthly_wrapped_keys': ['2026-11'],
      });
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          weeklyReportClockProvider.overrideWithValue(
            () => DateTime(2026, 12, 30, 12, 0), // Late December Wednesday
          ),
        ],
      );
      addTearDown(container.dispose);

      final state = container.read(weeklyReportReminderProvider);
      expect(state.isAvailable, isFalse);
      expect(state.showTopRightBadge, isTrue);
      expect(state.hasAnyUnread, isTrue);
      expect(state.savedWeeklyKeys, ['2026-12-27', '2026-12-20']);
      expect(state.savedMonthlyWrappedKeys, ['2026-12', '2026-11']);

      await container
          .read(weeklyReportReminderProvider.notifier)
          .markWeeklyReportSeen('2026-12-27');
      await container
          .read(weeklyReportReminderProvider.notifier)
          .markMonthlyWrappedSeen('2026-12');

      final updated = container.read(weeklyReportReminderProvider);
      expect(updated.hasAnyUnread, isFalse);
      expect(updated.showTopRightBadge, isTrue);
    });
  });

  group('ReportNotificationsScreen', () {
    testWidgets('shows weekly reports and monthly wrapped in one unified list with distinct icons', (tester) async {
      SharedPreferences.setMockInitialValues({
        'mihuu_saved_weekly_report_keys': ['2026-12-27'],
        'mihuu_seen_weekly_report_keys': ['2026-12-27'],
        'mihuu_saved_monthly_wrapped_keys': ['2026-11'],
        'mihuu_seen_monthly_wrapped_keys': ['2026-11'],
      });
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            weeklyReportClockProvider.overrideWithValue(
              () => DateTime(2026, 12, 28, 9, 0),
            ),
          ],
          child: MaterialApp(
            theme: MihuuTheme.buildTheme(MihuuThemePreset.minimal),
            home: const ReportNotificationsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Notifikasi'), findsOneWidget);
      expect(find.text('Rapor Mingguan · Terbaru'), findsOneWidget);
      expect(find.text('Monthly Wrapped'), findsOneWidget);
      expect(find.byIcon(LucideIcons.fileText), findsOneWidget);
      expect(find.byIcon(LucideIcons.sparkles), findsOneWidget);
      expect(find.text('Semua'), findsNothing);
      expect(find.text('Mingguan'), findsNothing);
      expect(find.text('Bulanan'), findsNothing);
    });
  });

  group('MihuuBottomNav reminder character', () {
    testWidgets('shows mini owl reminder only when hasReminder is true', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: MihuuTheme.buildTheme(MihuuThemePreset.minimal),
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Scaffold(
              bottomNavigationBar: MihuuBottomNav(
                currentIndex: 0,
                onTap: (_) {},
                items: const [
                  MihuuNavItem(
                    label: 'Beranda',
                    icon: LucideIcons.house,
                    activeIcon: LucideIcons.house,
                  ),
                  MihuuNavItem(
                    label: 'Analitik',
                    icon: LucideIcons.chartColumn,
                    activeIcon: LucideIcons.chartColumn,
                    hasReminder: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(find.byType(MihuuReminderOwl), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          theme: MihuuTheme.buildTheme(MihuuThemePreset.minimal),
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Scaffold(
              bottomNavigationBar: MihuuBottomNav(
                currentIndex: 0,
                onTap: (_) {},
                items: const [
                  MihuuNavItem(
                    label: 'Beranda',
                    icon: LucideIcons.house,
                    activeIcon: LucideIcons.house,
                  ),
                  MihuuNavItem(
                    label: 'Analitik',
                    icon: LucideIcons.chartColumn,
                    activeIcon: LucideIcons.chartColumn,
                    hasReminder: false,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(find.byType(MihuuReminderOwl), findsNothing);
    });

    testWidgets('intro modal plays smooth behind-to-front owl jump and closes cleanly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: MihuuTheme.buildTheme(MihuuThemePreset.minimal),
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () {
                    showWeeklyReportIntroOverlay(
                      context,
                      character: MihuuMascotCharacter.pastelCat,
                      isEn: false,
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
            bottomNavigationBar: MihuuBottomNav(
              currentIndex: 0,
              onTap: (_) {},
              items: const [
                MihuuNavItem(
                  label: 'Beranda',
                  icon: LucideIcons.house,
                  activeIcon: LucideIcons.house,
                ),
                MihuuNavItem(
                  label: 'Analitik',
                  icon: LucideIcons.chartColumn,
                  activeIcon: LucideIcons.chartColumn,
                  hasReminder: true,
                ),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pump();
      // Rising behind modal.
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Rapor Mingguan sudah siap!'), findsOneWidget);
      // Crossing apex & dropping in front of modal.
      await tester.pump(const Duration(milliseconds: 450));
      // Impact dust, squash-bounce, and settle.
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pump(const Duration(milliseconds: 350));

      // Dismiss modal cleanly.
      await tester.tap(find.text('Nanti dulu'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Rapor Mingguan sudah siap!'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
