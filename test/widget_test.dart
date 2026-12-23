import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:mihuu/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:mihuu/main.dart';

void main() {
  testWidgets('MihuuApp renders bottom navigation tabs', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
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
}
