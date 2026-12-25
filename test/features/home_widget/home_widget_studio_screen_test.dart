import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mihuu/core/theme/mihuu_theme.dart';
import 'package:mihuu/core/theme/theme_preset.dart';
import 'package:mihuu/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:mihuu/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:mihuu/features/home_widget/presentation/screens/home_widget_studio_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('HomeWidgetStudioScreen shows grid first and opens customization',
      (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentMonthDashboardSummaryProvider.overrideWithValue(
            const AsyncValue.data(
              DashboardSummary(
                balance: 1500000,
                totalIncome: 3000000,
                totalExpense: 1500000,
                recentTransactions: [],
              ),
            ),
          ),
        ],
        child: MaterialApp(
          theme: MihuuTheme.buildTheme(MihuuThemePreset.minimal),
          home: const HomeWidgetStudioScreen(),
        ),
      ),
    );
    await tester.pump();

    // Opens on the widget grid gallery with previews first.
    expect(find.text('Widget Layar Utama'), findsOneWidget);
    expect(find.text('Utama'), findsWidgets);
    expect(find.text('Mini'), findsOneWidget);
    expect(find.text('Aksi Harian'), findsOneWidget);
    expect(find.text('Teman Belanja'), findsWidgets);
    expect(find.text('Tampilan'), findsNothing);

    // Selecting a widget opens its customization screen.
    await tester.tap(find.text('Utama').first);
    await tester.pump();

    expect(find.text('Widget Utama · 4×2'), findsOneWidget);
    expect(find.text('Tampilan'), findsOneWidget);
    expect(find.text('Karakter'), findsOneWidget);
    expect(find.text('Fungsi'), findsOneWidget);
    expect(find.text('Pasang Widget'), findsOneWidget);
    expect(find.text('Terapkan'), findsOneWidget);

    await tester.tap(find.text('Karakter'));
    await tester.pump();
    expect(find.text('Tampilkan Karakter'), findsOneWidget);
    expect(find.text('Animasi Bergerak'), findsOneWidget);

    await tester.tap(find.text('Fungsi'));
    await tester.pump();
    expect(find.text('Mode Widget'), findsOneWidget);
    expect(find.text('Penghitung Nominal'), findsOneWidget);

    // Back button returns to the grid gallery.
    await tester.tap(find.byTooltip('Kembali'));
    await tester.pump();
    expect(find.text('Widget Layar Utama'), findsOneWidget);
    expect(find.text('Tampilan'), findsNothing);
  });
}
