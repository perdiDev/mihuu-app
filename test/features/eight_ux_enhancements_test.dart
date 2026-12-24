import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mihuu/core/theme/app_theme_provider.dart';
import 'package:mihuu/core/theme/mihuu_theme.dart';
import 'package:mihuu/core/theme/theme_preset.dart';
import 'package:mihuu/core/widgets/detent_budget_slider.dart';
import 'package:mihuu/core/widgets/mihuu_skeleton.dart';
import 'package:mihuu/core/widgets/safe_currency_text.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_filter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TransactionEntity makeTx({
    required int id,
    required int cardId,
    required String title,
    String? tag,
  }) {
    return TransactionEntity(
      id: id,
      title: title,
      amount: 50000,
      type: TransactionKind.expense,
      categoryId: 1,
      cardId: cardId,
      occurredAt: DateTime(2026, 12, 24),
      createdAt: DateTime(2026, 12, 24),
      tag: tag,
    );
  }

  group('TransactionFilter cross-linking', () {
    test('filters by cardId and counts it as active filter', () {
      const filter = TransactionFilter(cardId: 2);
      final txs = [
        makeTx(id: 1, cardId: 1, title: 'Kopi'),
        makeTx(id: 2, cardId: 2, title: 'Makan siang'),
      ];

      expect(filter.isEmpty, isFalse);
      expect(filter.activeFilterCount, 1);
      final result = filter.apply(txs);
      expect(result.length, 1);
      expect(result.first.title, 'Makan siang');
    });

    test('filters by #tag query', () {
      const filter = TransactionFilter(query: '#liburan');
      final txs = [
        makeTx(id: 1, cardId: 1, title: 'Hotel', tag: '#liburan'),
        makeTx(id: 2, cardId: 1, title: 'Bensin', tag: '#harian'),
      ];

      final result = filter.apply(txs);
      expect(result.length, 1);
      expect(result.first.title, 'Hotel');
    });

    test('clearCardId resets cardId filter', () {
      const filter = TransactionFilter(cardId: 3);
      final cleared = filter.copyWith(clearCardId: true);
      expect(cleared.cardId, isNull);
      expect(cleared.isEmpty, isTrue);
    });
  });

  group('Reusable UX widgets', () {
    testWidgets('SafeCurrencyText handles huge amount and large font scale',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: MihuuTheme.buildTheme(MihuuThemePreset.values.first),
          home: const MediaQuery(
            data: MediaQueryData(
              textScaler: TextScaler.linear(2.5),
            ),
            child: Scaffold(
              body: SizedBox(
                width: 140,
                child: SafeCurrencyText(
                  'Rp999.999.999',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Rp999.999.999'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('DetentBudgetSlider renders min, max, and step labels',
        (tester) async {
      var current = 500000;
      await tester.pumpWidget(
        MaterialApp(
          theme: MihuuTheme.buildTheme(MihuuThemePreset.values.first),
          home: Scaffold(
            body: DetentBudgetSlider(
              value: current,
              min: 50000,
              max: 5000000,
              step: 50000,
              onChanged: (v) => current = v,
            ),
          ),
        ),
      );

      expect(find.byType(Slider), findsOneWidget);
      expect(find.text('Rp50.000'), findsOneWidget);
      expect(find.text('Langkah Rp50.000'), findsOneWidget);
      expect(find.text('Rp5.000.000'), findsOneWidget);
    });

    testWidgets('MihuuAnalyticsSkeleton renders without error', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            theme: MihuuTheme.buildTheme(MihuuThemePreset.values.first),
            home: const Scaffold(body: MihuuAnalyticsSkeleton()),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(MihuuSkeletonBox), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });
}
