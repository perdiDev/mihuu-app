import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mihuu/core/theme/app_theme_provider.dart';
import 'package:mihuu/core/theme/mihuu_design_system.dart';
import 'package:mihuu/features/dashboard/domain/entities/dashboard_analytics.dart';
import 'package:mihuu/features/dashboard/presentation/widgets/category_breakdown_card.dart';
import 'package:mihuu/features/dashboard/presentation/widgets/daily_trend_scrub_chart.dart';
import 'package:mihuu/features/dashboard/presentation/widgets/day_of_week_bar_chart_card.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_split_entity.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrap(Widget child, SharedPreferences prefs) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
    ],
    child: MaterialApp(
      theme: ThemeData.light().copyWith(
        extensions: [MihuuDesignSystem.fallback],
      ),
      home: Scaffold(
        body: SingleChildScrollView(child: child),
      ),
    ),
  );
}

void main() {
  late SharedPreferences prefs;

  setUpAll(() async {
    await initializeDateFormatting('id_ID');
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  testWidgets('DailyTrendScrubChart switches between 3 modes cleanly', (
    tester,
  ) async {
    final txs = [
      TransactionEntity(
        id: 1,
        title: 'Gaji',
        amount: 5000000,
        type: TransactionKind.income,
        categoryId: 1,
        cardId: 1,
        occurredAt: DateTime(2026, 3, 1),
        createdAt: DateTime(2026, 3, 1),
      ),
      TransactionEntity(
        id: 2,
        title: 'Makan',
        amount: 150000,
        type: TransactionKind.expense,
        categoryId: 2,
        cardId: 1,
        occurredAt: DateTime(2026, 3, 2),
        createdAt: DateTime(2026, 3, 2),
      ),
    ];

    await tester.pumpWidget(
      _wrap(
        DailyTrendScrubChart(
          year: 2026,
          month: 3,
          transactions: txs,
        ),
        prefs,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pengeluaran'), findsOneWidget);
    expect(find.text('Pemasukan'), findsOneWidget);
    expect(find.text('Kumulatif'), findsOneWidget);

    await tester.tap(find.text('Pemasukan'));
    await tester.pumpAndSettle();
    expect(find.text('Rp5.000.000'), findsOneWidget);

    await tester.tap(find.text('Kumulatif'));
    await tester.pumpAndSettle();
    expect(find.text('+Rp4.850.000'), findsOneWidget);
  });

  testWidgets('DayOfWeekBarChartCard renders 7 days and handles tap selection', (
    tester,
  ) async {
    final txs = [
      TransactionEntity(
        id: 1,
        title: 'Kopi',
        amount: 50000,
        type: TransactionKind.expense,
        categoryId: 1,
        cardId: 1,
        occurredAt: DateTime(2026, 3, 2), // Monday
        createdAt: DateTime(2026, 3, 2),
      ),
      TransactionEntity(
        id: 2,
        title: 'Makan Malam',
        amount: 200000,
        type: TransactionKind.expense,
        categoryId: 1,
        cardId: 1,
        occurredAt: DateTime(2026, 3, 7), // Saturday
        createdAt: DateTime(2026, 3, 7),
      ),
    ];

    await tester.pumpWidget(
      _wrap(DayOfWeekBarChartCard(transactions: txs), prefs),
    );
    await tester.pumpAndSettle();

    for (final day in ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min']) {
      expect(find.text(day), findsOneWidget);
    }
    expect(find.text('Paling tinggi: Sabtu'), findsOneWidget);

    await tester.tap(find.text('Sen'));
    await tester.pumpAndSettle();
    expect(find.text('Senin · 1x · 20%'), findsOneWidget);
    expect(find.text('Rp50.000'), findsOneWidget);
  });

  testWidgets('CategoryBreakdownCard formats income with + and drills into splits', (
    tester,
  ) async {
    final splitTx = TransactionEntity(
      id: 10,
      title: 'Belanja Minimarket',
      amount: 100000,
      type: TransactionKind.expense,
      categoryId: 1,
      cardId: 1,
      occurredAt: DateTime(2026, 3, 5),
      createdAt: DateTime(2026, 3, 5),
      splits: const [
        TransactionSplitEntity(
          id: 1,
          categoryId: 1,
          categoryName: 'Makanan',
          amount: 60000,
        ),
        TransactionSplitEntity(
          id: 2,
          categoryId: 2,
          categoryName: 'Rumah',
          amount: 40000,
        ),
      ],
    );

    await tester.pumpWidget(
      _wrap(
        CategoryBreakdownCard(
          breakdown: const [
            CategoryExpenseBreakdown(
              categoryId: 1,
              categoryName: 'Makanan',
              categoryIconKey: 'utensils',
              categoryColorHex: 0xFFE57373,
              totalAmount: 60000,
              transactionCount: 1,
              sharePercent: 60,
            ),
            CategoryExpenseBreakdown(
              categoryId: 2,
              categoryName: 'Rumah',
              categoryIconKey: 'home',
              categoryColorHex: 0xFF64B5F6,
              totalAmount: 40000,
              transactionCount: 1,
              sharePercent: 40,
            ),
          ],
          incomeBreakdown: const [
            CategoryExpenseBreakdown(
              categoryId: 9,
              categoryName: 'Gaji',
              categoryIconKey: 'briefcase',
              categoryColorHex: 0xFF81C784,
              totalAmount: 3000000,
              transactionCount: 1,
              sharePercent: 100,
            ),
          ],
          transactions: [splitTx],
        ),
        prefs,
      ),
    );
    await tester.pumpAndSettle();

    // Drill into split-only category "Rumah"
    await tester.tap(find.text('Rumah'));
    await tester.pumpAndSettle();
    expect(find.text('Belanja Minimarket'), findsOneWidget);

    // Switch to Income tab and confirm '+' prefix
    await tester.tap(find.text('Pemasukan'));
    await tester.pumpAndSettle();
    expect(find.text('+Rp3.000.000'), findsOneWidget);
  });
}
