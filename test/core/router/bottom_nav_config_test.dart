import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mihuu/core/router/bottom_nav_config.dart';
import 'package:mihuu/core/theme/app_theme_provider.dart';
import 'package:mihuu/core/theme/mihuu_theme.dart';
import 'package:mihuu/features/settings/presentation/providers/user_profile_provider.dart';
import 'package:mihuu/features/settings/presentation/screens/navbar_customizer_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('BottomNavConfig', () {
    test('defaults to 5 items including Beranda, Riwayat, Pengaturan', () {
      expect(BottomNavConfig.defaultIds.length, 5);
      expect(BottomNavConfig.defaultIds, [
        'beranda',
        'riwayat',
        'budget',
        'dashboard',
        'pengaturan',
      ]);
      expect(BottomNavConfig.allItems.length, 10);
      expect(BottomNavConfig.minItems, 3);
      expect(BottomNavConfig.maxItems, 6);
    });

    test('normalizeIds preserves custom order and locked items', () {
      final result = BottomNavConfig.normalizeIds([
        'kartu',
        'pengaturan',
        'tabungan',
        'beranda',
      ]);
      expect(result, ['kartu', 'pengaturan', 'tabungan', 'beranda']);
    });

    test('normalizeIds restores locked items when missing', () {
      final result = BottomNavConfig.normalizeIds(['kartu', 'tabungan', 'belanja']);
      expect(result, contains('beranda'));
      expect(result, contains('pengaturan'));
      expect(result.length, inInclusiveRange(3, 6));
    });

    test('normalizeIds deduplicates and removes unknown ids', () {
      final result = BottomNavConfig.normalizeIds([
        'beranda',
        'beranda',
        'unknown_tab',
        'riwayat',
        'riwayat',
        'pengaturan',
      ]);
      expect(result, ['beranda', 'riwayat', 'pengaturan']);
    });

    test('normalizeIds clamps to maxItems without dropping locked items', () {
      final result = BottomNavConfig.normalizeIds([
        'kartu',
        'tabungan',
        'langganan',
        'belanja',
        'antrean',
        'budget',
        'dashboard',
        'riwayat',
      ]);
      expect(result.length, 6);
      expect(result, contains('beranda'));
      expect(result, contains('pengaturan'));
    });

    test('normalizeIds fills to minItems when input is too short', () {
      final result = BottomNavConfig.normalizeIds(['beranda']);
      expect(result.length, 3);
      expect(result, contains('beranda'));
      expect(result, contains('pengaturan'));
    });
  });

  group('NavbarCustomizerScreen', () {
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    Widget buildSubject() {
      return ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          theme: MihuuTheme.light,
          home: const NavbarCustomizerScreen(),
        ),
      );
    }

    testWidgets('shows 5 active items by default and supports add/remove/reset',
        (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      expect(find.text('Aktif di Navbar (5/6)'), findsOneWidget);
      expect(find.text('Opsi Tambahan (5)'), findsOneWidget);
      expect(find.byIcon(LucideIcons.lock), findsNWidgets(2));

      // Add one optional item -> 6/6 active
      await tester.scrollUntilVisible(
        find.text('Kartu'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byIcon(LucideIcons.plus).first);
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Aktif di Navbar (6/6)'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Aktif di Navbar (6/6)'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Opsi Tambahan (4)'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Opsi Tambahan (4)'), findsOneWidget);

      // Trying to add a 7th item shows max limit toast
      await tester.scrollUntilVisible(
        find.text('Tabungan'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byIcon(LucideIcons.plus).first);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Aktif di Navbar (6/6)'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Aktif di Navbar (6/6)'), findsOneWidget);

      // Reset returns to default 5/6
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();
      expect(find.text('Aktif di Navbar (5/6)'), findsOneWidget);
    });

    testWidgets('enforces minimum 3 items when removing', (tester) async {
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      await container.read(userProfileProvider.notifier).setBottomNavItemIds([
        'beranda',
        'riwayat',
        'pengaturan',
      ]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: MihuuTheme.light,
            home: const NavbarCustomizerScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Aktif di Navbar (3/6)'), findsOneWidget);
      await tester.tap(find.byIcon(LucideIcons.minus).first);
      await tester.pumpAndSettle();
      expect(find.text('Aktif di Navbar (3/6)'), findsOneWidget);
    });
  });
}
