import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mihuu/core/theme/app_theme_provider.dart';
import 'package:mihuu/core/theme/mihuu_theme.dart';
import 'package:mihuu/core/theme/theme_preset.dart';
import 'package:mihuu/core/widgets/mihuu_ui.dart';
import 'package:mihuu/features/settings/presentation/screens/theme_studio_screen.dart';
import 'package:mihuu/features/settings/presentation/widgets/theme_palette_catalog.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _createTestContainer() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  return ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
}

Widget _buildHarness(ProviderContainer container) {
  return UncontrolledProviderScope(
    container: container,
    child: Consumer(
      builder: (context, ref, _) {
        final themeState = ref.watch(appThemeProvider);
        return MaterialApp(
          theme: MihuuTheme.buildTheme(
            themeState.activePreset,
            customization: themeState.activeCustomization,
          ),
          home: const ThemeStudioScreen(),
        );
      },
    ),
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  testWidgets('selects preset and keeps custom colors isolated per theme', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = await _createTestContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(_buildHarness(container));
    await tester.pumpAndSettle();

    // Initially Minimal is active and Reset button is disabled.
    expect(
      container.read(appThemeProvider).activePreset,
      MihuuThemePreset.minimal,
    );
    await tester.scrollUntilVisible(
      find.text('Reset Warna Asli'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    final resetButtonBefore = tester.widget<MihuuButton>(
      find.ancestor(
        of: find.text('Reset Warna Asli'),
        matching: find.byType(MihuuButton),
      ),
    );
    expect(resetButtonBefore.onPressed, isNull);

    // Select Pop Komik from the 2-column gallery.
    await tester.scrollUntilVisible(
      find.text('Pop Komik'),
      -250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pop Komik').first);
    await tester.pumpAndSettle();
    expect(
      container.read(appThemeProvider).activePreset,
      MihuuThemePreset.popKomik,
    );

    // Scroll down to the customizer panel and apply a custom primary swatch.
    await tester.scrollUntilVisible(
      find.text('Sesuaikan Warna'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    final chosenSwatch = ThemePaletteCatalog.lightPrimary[2];
    final swatchFinder = find.byWidgetPredicate(
      (widget) =>
          widget is AnimatedContainer &&
          widget.decoration is BoxDecoration &&
          (widget.decoration as BoxDecoration).shape == BoxShape.circle &&
          (widget.decoration as BoxDecoration).color == chosenSwatch,
    );
    await tester.ensureVisible(swatchFinder.first);
    await tester.pumpAndSettle();
    await tester.tap(swatchFinder.first);
    await tester.pumpAndSettle();

    expect(
      container
          .read(appThemeProvider)
          .customizationFor(MihuuThemePreset.popKomik)
          .primaryHex,
      chosenSwatch.toARGB32(),
    );

    // Switch to Kucing Malam and verify its override is still empty.
    await tester.scrollUntilVisible(
      find.text('Kucing Malam'),
      -250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kucing Malam').first);
    await tester.pumpAndSettle();
    expect(
      container.read(appThemeProvider).activePreset,
      MihuuThemePreset.kucingMalam,
    );
    expect(
      container
          .read(appThemeProvider)
          .customizationFor(MihuuThemePreset.kucingMalam)
          .isEmpty,
      isTrue,
    );

    // Switch back to Pop Komik and verify custom color persisted.
    await tester.scrollUntilVisible(
      find.text('Pop Komik'),
      -250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pop Komik').first);
    await tester.pumpAndSettle();
    expect(
      container
          .read(appThemeProvider)
          .customizationFor(MihuuThemePreset.popKomik)
          .primaryHex,
      chosenSwatch.toARGB32(),
    );

    // Reset button is now enabled and shows snackbar when tapped.
    final resetFinder = find.text('Reset Warna Asli');
    await tester.scrollUntilVisible(
      resetFinder,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    final resetButtonAfter = tester.widget<MihuuButton>(
      find.ancestor(
        of: resetFinder,
        matching: find.byType(MihuuButton),
      ),
    );
    expect(resetButtonAfter.onPressed, isNotNull);

    await tester.tap(resetFinder);
    await tester.pumpAndSettle();

    expect(
      container
          .read(appThemeProvider)
          .customizationFor(MihuuThemePreset.popKomik)
          .isEmpty,
      isTrue,
    );
    expect(
      find.text('Warna asli Pop Komik sudah dikembalikan.'),
      findsOneWidget,
    );
  });

  testWidgets('opens pure-Flutter HSL picker and renders cleanly on 320px width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 760);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = await _createTestContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(_buildHarness(container));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    // Scroll to customizer panel and open "Pilih Bebas".
    final pilihBebasFinder = find.text('Pilih Bebas');
    await tester.scrollUntilVisible(
      pilihBebasFinder,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(pilihBebasFinder);
    await tester.pumpAndSettle();

    expect(find.text('Corak (Hue)'), findsOneWidget);
    expect(find.text('Kepekatan'), findsOneWidget);
    expect(find.text('Kecerahan'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Pakai Warna'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
