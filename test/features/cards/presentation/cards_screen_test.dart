import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mihuu/core/theme/app_theme_provider.dart';
import 'package:mihuu/core/theme/mihuu_theme.dart';
import 'package:mihuu/core/theme/theme_preset.dart';
import 'package:mihuu/core/widgets/mihuu_ui.dart';
import 'package:mihuu/features/cards/domain/entities/card_entity.dart';
import 'package:mihuu/features/cards/presentation/providers/card_providers.dart';
import 'package:mihuu/features/cards/presentation/screens/cards_screen.dart';
import 'package:mihuu/features/cards/presentation/widgets/card_visual_tile.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;

  final now = DateTime.utc(2026, 12, 25);
  final sampleSummaries = [
    CardBalanceSummary(
      card: CardEntity(
        id: 1,
        name: 'BCA Utama',
        kind: CardType.bank,
        initialBalance: 1000000,
        colorHex: 0xFF3B6EA5,
        iconKey: 'account_balance',
        isDefault: true,
        createdAt: now,
        updatedAt: now,
      ),
      totalIncome: 500000,
      totalExpense: 250000,
    ),
    CardBalanceSummary(
      card: CardEntity(
        id: 2,
        name: 'Tunai',
        kind: CardType.cash,
        initialBalance: 250000,
        colorHex: 0xFF2E6F4E,
        iconKey: 'payments',
        isDefault: false,
        createdAt: now,
        updatedAt: now,
      ),
      totalIncome: 0,
      totalExpense: 0,
    ),
    CardBalanceSummary(
      card: CardEntity(
        id: 3,
        name: 'Dana Darurat',
        kind: CardType.savings,
        initialBalance: 2000000,
        colorHex: 0xFF8C6FB8,
        iconKey: 'savings',
        isDefault: false,
        isHidden: true,
        createdAt: now,
        updatedAt: now,
      ),
      totalIncome: 0,
      totalExpense: 0,
    ),
  ];

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  setUp(() async {
    await prefs.clear();
  });

  Widget wrap(Widget child) {
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        cardBalanceSummariesProvider.overrideWithValue(
          AsyncData(sampleSummaries),
        ),
      ],
      child: MaterialApp(
        theme: MihuuTheme.buildTheme(MihuuThemePreset.minimal),
        home: child,
      ),
    );
  }

  testWidgets('renders hero total balance and toggles privacy masking',
      (tester) async {
    await tester.pumpWidget(wrap(const CardsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Total Saldo Utama'), findsOneWidget);
    expect(find.text('Rp1.500.000'), findsOneWidget);
    expect(find.text('Saldo tersembunyi: Rp2.000.000'), findsOneWidget);

    await tester.tap(find.byIcon(LucideIcons.eye));
    await tester.pumpAndSettle();

    expect(find.text('Rp1.500.000'), findsNothing);
    expect(find.text('Rp••••••'), findsWidgets);
    expect(find.text('Saldo tersembunyi: Rp••••••'), findsOneWidget);
  });

  testWidgets('filter chips filter wallets by type and hidden state',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(wrap(const CardsScreen()));
    await tester.pumpAndSettle();

    Finder tileText(String name) => find.descendant(
          of: find.byType(CardVisualTile),
          matching: find.text(name),
        );

    expect(tileText('BCA Utama'), findsOneWidget);
    expect(tileText('Tunai'), findsOneWidget);

    await tester.tap(find.widgetWithText(MihuuChip, 'Cash'));
    await tester.pumpAndSettle();

    expect(tileText('Tunai'), findsOneWidget);
    expect(tileText('BCA Utama'), findsNothing);
    expect(tileText('Dana Darurat'), findsNothing);

    await tester.tap(find.widgetWithText(MihuuChip, 'Tersembunyi'));
    await tester.pumpAndSettle();

    expect(tileText('Dana Darurat'), findsOneWidget);
    expect(tileText('Tunai'), findsNothing);
    expect(tileText('BCA Utama'), findsNothing);
  });

  testWidgets('tapping a wallet opens action sheet with contextual actions',
      (tester) async {
    await tester.pumpWidget(wrap(const CardsScreen()));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(CardVisualTile),
        matching: find.text('BCA Utama'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Riwayat'), findsOneWidget);
    expect(find.text('Transfer'), findsWidgets);
    expect(find.text('Cek Selisih'), findsWidgets);
    expect(find.text('Edit Kartu'), findsOneWidget);
    expect(find.text('Hapus Kartu'), findsOneWidget);
  });
}
