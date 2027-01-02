import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mihuu/core/router/app_router.dart';
import 'package:mihuu/core/theme/app_theme_provider.dart';
import 'package:mihuu/core/theme/app_theme_state.dart';
import 'package:mihuu/core/theme/theme_preset.dart';
import 'package:mihuu/core/widgets/mihuu_ui.dart';
import 'package:mihuu/core/widgets/radial_swipe_fab.dart';
import 'package:mihuu/features/cards/domain/entities/card_entity.dart';
import 'package:mihuu/features/cards/presentation/providers/card_providers.dart';
import 'package:mihuu/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:mihuu/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:mihuu/features/gamification/domain/entities/streak_badge_summary.dart';
import 'package:mihuu/features/gamification/presentation/providers/gamification_providers.dart';
import 'package:mihuu/features/special_dates/presentation/providers/special_dates_providers.dart';
import 'package:mihuu/features/subscriptions/presentation/providers/subscriptions_providers.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:mihuu/features/weekly_report/presentation/providers/weekly_report_reminder_provider.dart';
import 'package:mihuu/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;

  final now = DateTime.utc(2026, 12, 23);
  final sampleCards = [
    CardEntity(
      id: 1,
      name: 'Cash',
      kind: CardType.cash,
      initialBalance: 100000,
      colorHex: 0xFF2E6F4E,
      iconKey: 'payments',
      isDefault: true,
      createdAt: now,
      updatedAt: now,
    ),
    CardEntity(
      id: 2,
      name: 'Tabungan',
      kind: CardType.savings,
      initialBalance: 500000,
      colorHex: 0xFF3B6EA5,
      iconKey: 'savings',
      isDefault: true,
      createdAt: now,
      updatedAt: now,
    ),
  ];
  final sampleSummaries = sampleCards
      .map(
        (c) => CardBalanceSummary(card: c, totalIncome: 0, totalExpense: 0),
      )
      .toList();

  setUpAll(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    await initializeDateFormatting('id_ID');
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  setUp(() async {
    await prefs.clear();
    await prefs.setBool('mihuu_onboarding_completed', true);
  });

  test('AppThemeState defaults to Plus Jakarta Sans and hidden nav labels', () {
    const state = AppThemeState();
    expect(state.fontFamily, MihuuFontFamily.plusJakartaSans);
    expect(state.showNavLabels, isFalse);

    final restored = AppThemeState.fromJson(const {});
    expect(restored.fontFamily, MihuuFontFamily.plusJakartaSans);
    expect(restored.showNavLabels, isFalse);
  });

  testWidgets('MihuuApp hides bottom nav labels by default and shows default cards',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          weeklyReportClockProvider.overrideWithValue(
            () => DateTime(2026, 12, 23, 12),
          ),
          endingSoonTrialsProvider.overrideWithValue(const []),
          todaySpecialDatesProvider.overrideWithValue(const []),
          streakBadgeSummaryProvider.overrideWith(
            (ref) => Stream.value(
              const StreakBadgeSummary(
                currentStreak: 0,
                longestStreak: 0,
                totalTransactions: 0,
                receiptCount: 0,
                badges: [],
              ),
            ),
          ),
          currentMonthDashboardSummaryProvider.overrideWithValue(
            const AsyncData(
              DashboardSummary(
                balance: 0,
                totalIncome: 0,
                totalExpense: 0,
                recentTransactions: [],
              ),
            ),
          ),
          cardsListProvider.overrideWith((ref) => Stream.value(sampleCards)),
          cardBalanceSummariesProvider.overrideWithValue(
            AsyncData(sampleSummaries),
          ),
        ],
        child: const MihuuApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(MihuuBottomNav), findsOneWidget);
    // Labels are hidden under bottom navbar icons by default
    expect(find.text('Budget'), findsNothing);
    expect(find.text('Analitik'), findsNothing);
    expect(find.text('Pengaturan'), findsNothing);
    // Default cards appear on Beranda strip
    await tester.scrollUntilVisible(
      find.text('Cash'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Cash'), findsOneWidget);
    expect(find.text('Tabungan'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Bulan ini masih kosong nih~'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Bulan ini masih kosong nih~'), findsOneWidget);
  });

  testWidgets('MihuuApp shows bottom nav labels when enabled in settings',
      (tester) async {
    await ThemeStorage(prefs).save(const AppThemeState(showNavLabels: true));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          weeklyReportClockProvider.overrideWithValue(
            () => DateTime(2026, 12, 23, 12),
          ),
          endingSoonTrialsProvider.overrideWithValue(const []),
          todaySpecialDatesProvider.overrideWithValue(const []),
          streakBadgeSummaryProvider.overrideWith(
            (ref) => Stream.value(
              const StreakBadgeSummary(
                currentStreak: 0,
                longestStreak: 0,
                totalTransactions: 0,
                receiptCount: 0,
                badges: [],
              ),
            ),
          ),
          currentMonthDashboardSummaryProvider.overrideWithValue(
            const AsyncData(
              DashboardSummary(
                balance: 0,
                totalIncome: 0,
                totalExpense: 0,
                recentTransactions: [],
              ),
            ),
          ),
          cardsListProvider.overrideWith((ref) => Stream.value(sampleCards)),
          cardBalanceSummariesProvider.overrideWithValue(
            AsyncData(sampleSummaries),
          ),
        ],
        child: const MihuuApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Beranda'), findsWidgets);
    expect(find.text('Transaksi'), findsOneWidget);
    expect(find.text('Budget'), findsOneWidget);
    expect(find.text('Kartu'), findsOneWidget);
    expect(find.text('Analitik'), findsOneWidget);
  });

  testWidgets('Catat Manual sheet, Cards, and Riwayat routes work cleanly', (
    tester,
  ) async {
    appRouter.go('/beranda');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          weeklyReportClockProvider.overrideWithValue(
            () => DateTime(2026, 12, 23, 12),
          ),
          endingSoonTrialsProvider.overrideWithValue(const []),
          todaySpecialDatesProvider.overrideWithValue(const []),
          streakBadgeSummaryProvider.overrideWith(
            (ref) => Stream.value(
              const StreakBadgeSummary(
                currentStreak: 0,
                longestStreak: 0,
                totalTransactions: 0,
                receiptCount: 0,
                badges: [],
              ),
            ),
          ),
          currentMonthDashboardSummaryProvider.overrideWithValue(
            const AsyncData(
              DashboardSummary(
                balance: 0,
                totalIncome: 0,
                totalExpense: 0,
                recentTransactions: [],
              ),
            ),
          ),
          cardsListProvider.overrideWith((ref) => Stream.value(sampleCards)),
          cardBalanceSummariesProvider.overrideWithValue(
            AsyncData(sampleSummaries),
          ),
          categoriesByTypeProvider(TransactionKind.expense).overrideWith(
            (ref) => Stream.value(const [
              CategoryEntity(
                id: 1,
                name: 'Makan & Minum',
                type: TransactionKind.expense,
                iconKey: 'restaurant',
                colorHex: 0xFFFFCDD2,
                isDefault: true,
              ),
            ]),
          ),
          monthlyTransactionsProvider(
            year: DateTime.now().year,
            month: DateTime.now().month,
          ).overrideWith((ref) => Stream.value(const [])),
        ],
        child: const MihuuApp(),
      ),
    );
    await tester.pumpAndSettle();

    final fabBottom = tester.getBottomRight(find.byType(RadialSwipeFab)).dy;
    final navTop = tester.getTopRight(find.byType(MihuuBottomNav)).dy;
    expect(navTop - fabBottom, greaterThanOrEqualTo(0));

    await tester.tap(
      find.descendant(
        of: find.byType(RadialSwipeFab),
        matching: find.byIcon(LucideIcons.plus),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Catat transaksi'), findsOneWidget);
    expect(find.text('Dompet'), findsOneWidget);
    expect(find.byIcon(LucideIcons.calendar), findsWidgets);

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Kelola'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Kelola'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kelola'));
    await tester.pumpAndSettle();
    expect(find.text('Kartu & Dompet'), findsOneWidget);
    expect(find.byType(MihuuBottomNav), findsNothing);

    appRouter.go('/riwayat');
    await tester.pumpAndSettle();
    expect(find.text('Belum ada catatan bulan ini'), findsOneWidget);
    expect(find.byType(MihuuBottomNav), findsNothing);
    appRouter.go('/beranda');
  });

  testWidgets('ThemeStudioScreen hides MihuuBottomNav when opened from shell', (
    tester,
  ) async {
    appRouter.go('/beranda');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          weeklyReportClockProvider.overrideWithValue(
            () => DateTime(2026, 12, 23, 12),
          ),
          endingSoonTrialsProvider.overrideWithValue(const []),
          todaySpecialDatesProvider.overrideWithValue(const []),
          streakBadgeSummaryProvider.overrideWith(
            (ref) => Stream.value(
              const StreakBadgeSummary(
                currentStreak: 0,
                longestStreak: 0,
                totalTransactions: 0,
                receiptCount: 0,
                badges: [],
              ),
            ),
          ),
          currentMonthDashboardSummaryProvider.overrideWithValue(
            const AsyncData(
              DashboardSummary(
                balance: 0,
                totalIncome: 0,
                totalExpense: 0,
                recentTransactions: [],
              ),
            ),
          ),
          cardsListProvider.overrideWith((ref) => Stream.value(sampleCards)),
          cardBalanceSummariesProvider.overrideWithValue(
            AsyncData(sampleSummaries),
          ),
        ],
        child: const MihuuApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(MihuuBottomNav), findsOneWidget);

    appRouter.go('/pengaturan/tema');
    await tester.pumpAndSettle();

    expect(find.text('Studio Tema Mihuu'), findsOneWidget);
    expect(find.text('Font Aplikasi'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Label Bottom Navbar'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Label Bottom Navbar'), findsOneWidget);
    expect(find.byType(MihuuBottomNav), findsNothing);
    appRouter.go('/beranda');
  });
}
