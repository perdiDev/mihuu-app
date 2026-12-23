import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mihuu/core/theme/app_theme_provider.dart';
import 'package:mihuu/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:mihuu/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:mihuu/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;

  setUpAll(() async {
    await initializeDateFormatting('id_ID');
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  testWidgets('MihuuApp renders bottom navigation tabs', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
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
        ],
        child: const MihuuApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Beranda'), findsWidgets);
    expect(find.text('Riwayat'), findsOneWidget);
    expect(find.text('Pengaturan'), findsOneWidget);
    expect(find.text('Bulan ini masih kosong nih~'), findsOneWidget);
  });

  testWidgets('Catat Manual sheet and Riwayat tab render with id_ID locale', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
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

    await tester.tap(find.text('Catat Manual'));
    await tester.pumpAndSettle();
    expect(find.text('Catat transaksi'), findsOneWidget);
    expect(find.textContaining('Tanggal:'), findsOneWidget);

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada catatan bulan ini'), findsOneWidget);
  });
}
