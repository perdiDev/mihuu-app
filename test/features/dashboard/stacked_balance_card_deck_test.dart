import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mihuu/core/theme/app_theme_provider.dart';
import 'package:mihuu/core/theme/mihuu_theme.dart';
import 'package:mihuu/features/dashboard/presentation/widgets/stacked_balance_card_deck.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;

  final sampleItems = <BalanceDeckItem>[
    const BalanceDeckItem(
      id: null,
      title: 'Saldo Bulan Ini',
      monthLabel: 'Desember 2026',
      balance: 600000,
      totalIncome: 1000000,
      totalExpense: 400000,
      badgeIcon: LucideIcons.layers,
    ),
    const BalanceDeckItem(
      id: 1,
      title: 'Cash',
      monthLabel: 'Desember 2026',
      balance: 150000,
      totalIncome: 250000,
      totalExpense: 100000,
      badgeIcon: LucideIcons.banknote,
      accentColor: Color(0xFF2E6F4E),
    ),
    const BalanceDeckItem(
      id: 2,
      title: 'Tabungan',
      monthLabel: 'Desember 2026',
      balance: 450000,
      totalIncome: 750000,
      totalExpense: 300000,
      badgeIcon: LucideIcons.coins,
      accentColor: Color(0xFF3B6EA5),
    ),
  ];

  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  Widget buildHarness({
    required List<BalanceDeckItem> items,
    required int selectedIndex,
    required ValueChanged<int> onChanged,
    bool reduceMotion = false,
  }) {
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: MaterialApp(
        theme: MihuuTheme.light,
        home: Scaffold(
          body: SizedBox(
            width: 390,
            child: StackedBalanceCardDeck(
              items: items,
              selectedIndex: selectedIndex,
              onSelectedIndexChanged: onChanged,
              reduceMotion: reduceMotion,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('swiping left moves to the next card in the stack', (
    tester,
  ) async {
    var currentIndex = 0;

    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => buildHarness(
          items: sampleItems,
          selectedIndex: currentIndex,
          onChanged: (idx) => setState(() => currentIndex = idx),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Saldo Bulan Ini'), findsOneWidget);

    await tester.drag(find.byType(StackedBalanceCardDeck), const Offset(-180, 0));
    await tester.pumpAndSettle();

    expect(currentIndex, 1);
    expect(find.text('Cash'), findsOneWidget);
  });

  testWidgets('swiping right sends front card to back and shows next card', (
    tester,
  ) async {
    var currentIndex = 1;

    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => buildHarness(
          items: sampleItems,
          selectedIndex: currentIndex,
          onChanged: (idx) => setState(() => currentIndex = idx),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(StackedBalanceCardDeck), const Offset(180, 0));
    await tester.pumpAndSettle();

    expect(currentIndex, 2);
  });

  testWidgets('swiping right on the first card sends it to back cleanly', (
    tester,
  ) async {
    var currentIndex = 0;

    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => buildHarness(
          items: sampleItems,
          selectedIndex: currentIndex,
          onChanged: (idx) => setState(() => currentIndex = idx),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(StackedBalanceCardDeck), const Offset(200, 0));
    await tester.pumpAndSettle();

    expect(currentIndex, 1);
  });

  testWidgets('swiping left on the last card loops back to the first card', (
    tester,
  ) async {
    var currentIndex = sampleItems.length - 1;

    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => buildHarness(
          items: sampleItems,
          selectedIndex: currentIndex,
          onChanged: (idx) => setState(() => currentIndex = idx),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(StackedBalanceCardDeck), const Offset(-200, 0));
    await tester.pumpAndSettle();

    expect(currentIndex, 0);
  });

  testWidgets('reduceMotion switches card immediately without crashing', (
    tester,
  ) async {
    var currentIndex = 0;

    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => buildHarness(
          items: sampleItems,
          selectedIndex: currentIndex,
          onChanged: (idx) => setState(() => currentIndex = idx),
          reduceMotion: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(StackedBalanceCardDeck), const Offset(-180, 0));
    await tester.pumpAndSettle();

    expect(currentIndex, 1);
  });

  testWidgets('renders single card cleanly when only one item exists', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildHarness(
        items: [sampleItems.first],
        selectedIndex: 0,
        onChanged: (_) {},
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Saldo Bulan Ini'), findsOneWidget);
  });

  testWidgets('does not overflow when front card has zero cashflow', (
    tester,
  ) async {
    const zeroFrontItems = <BalanceDeckItem>[
      BalanceDeckItem(
        id: 1,
        title: 'Tabungan',
        monthLabel: 'Desember 2026',
        balance: 0,
        totalIncome: 0,
        totalExpense: 0,
        badgeIcon: LucideIcons.coins,
        accentColor: Color(0xFF3B6EA5),
      ),
      BalanceDeckItem(
        id: null,
        title: 'Saldo Bulan Ini',
        monthLabel: 'Desember 2026',
        balance: 600000,
        totalIncome: 1000000,
        totalExpense: 400000,
        badgeIcon: LucideIcons.layers,
      ),
    ];

    await tester.pumpWidget(
      buildHarness(
        items: zeroFrontItems,
        selectedIndex: 0,
        onChanged: (_) {},
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Tabungan'), findsOneWidget);
  });
}
