import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mihuu/core/theme/app_theme_provider.dart';
import 'package:mihuu/core/theme/app_theme_state.dart';
import 'package:mihuu/core/theme/contrast_helper.dart';
import 'package:mihuu/core/theme/mihuu_design_system.dart';
import 'package:mihuu/core/theme/mihuu_theme.dart';
import 'package:mihuu/core/theme/theme_preset.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ContrastHelper', () {
    test('picks dark ink on bright yellow background', () {
      const brightYellow = Color(0xFFFFEE58);
      final ink = ContrastHelper.onColor(brightYellow);

      expect(ink, equals(ContrastHelper.darkInk));
      expect(
        ContrastHelper.contrastRatio(brightYellow, ink),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('picks light ink on deep indigo background', () {
      const deepIndigo = Color(0xFF171A2E);
      final ink = ContrastHelper.onColor(deepIndigo);

      expect(ink, equals(ContrastHelper.lightInk));
      expect(
        ContrastHelper.contrastRatio(deepIndigo, ink),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('ensureReadable replaces low-contrast preferred text color', () {
      const brightYellow = Color(0xFFFFD84D);
      final result = ContrastHelper.ensureReadable(
        background: brightYellow,
        preferred: Colors.white,
      );

      expect(result, equals(ContrastHelper.darkInk));
    });
  });

  group('ThemeStorage and AppThemeNotifier', () {
    test('saves and reloads active preset and per-theme color overrides', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final containerA = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(containerA.dispose);

      final notifierA = containerA.read(appThemeProvider.notifier);
      await notifierA.selectPreset(MihuuThemePreset.popKomik);
      await notifierA.updatePresetColors(
        MihuuThemePreset.popKomik,
        primaryHex: 0xFFFFEE58,
        accentHex: 0xFF7AE5C2,
      );
      await notifierA.updatePresetColors(
        MihuuThemePreset.kucingMalam,
        surfaceBgHex: 0xFF121426,
      );

      // Re-create container from the same SharedPreferences to verify persistence.
      final containerB = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(containerB.dispose);

      final loaded = containerB.read(appThemeProvider);
      expect(loaded.activePreset, MihuuThemePreset.popKomik);
      expect(loaded.appearanceMode, MihuuAppearanceMode.system);
      expect(
        loaded.customizationFor(MihuuThemePreset.popKomik),
        const ThemeCustomization(primaryHex: 0xFFFFEE58, accentHex: 0xFF7AE5C2),
      );
      expect(
        loaded.customizationFor(MihuuThemePreset.kucingMalam),
        const ThemeCustomization(surfaceBgHex: 0xFF121426),
      );
      expect(
        loaded.customizationFor(MihuuThemePreset.mihuuPastel).isEmpty,
        isTrue,
      );
    });

    test('persists appearance mode selection', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final containerA = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(containerA.dispose);

      expect(
        containerA.read(appThemeProvider).activePreset,
        MihuuThemePreset.minimal,
      );
      await containerA
          .read(appThemeProvider.notifier)
          .selectAppearanceMode(MihuuAppearanceMode.dark);

      final containerB = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(containerB.dispose);

      expect(
        containerB.read(appThemeProvider).appearanceMode,
        MihuuAppearanceMode.dark,
      );
    });

    test('resets only the selected preset colors back to default', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      final notifier = container.read(appThemeProvider.notifier);
      await notifier.updatePresetColors(
        MihuuThemePreset.bukuJurnal,
        primaryHex: 0xFF4F7A54,
      );
      await notifier.updatePresetColors(
        MihuuThemePreset.awanKapas,
        accentHex: 0xFFB8A9F5,
      );

      await notifier.resetPresetColors(MihuuThemePreset.bukuJurnal);

      final afterReset = container.read(appThemeProvider);
      expect(
        afterReset.customizationFor(MihuuThemePreset.bukuJurnal).isEmpty,
        isTrue,
      );
      expect(
        afterReset.customizationFor(MihuuThemePreset.awanKapas),
        const ThemeCustomization(accentHex: 0xFFB8A9F5),
      );

      final persisted = ThemeStorage(prefs).load();
      expect(
        persisted.customizationFor(MihuuThemePreset.bukuJurnal).isEmpty,
        isTrue,
      );
      expect(
        persisted.customizationFor(MihuuThemePreset.awanKapas),
        const ThemeCustomization(accentHex: 0xFFB8A9F5),
      );
    });
  });

  group('MihuuTheme presets and MihuuDesignSystem', () {
    test('builds all 12 presets with distinct design tokens', () {
      final minimal = MihuuTheme.buildTheme(MihuuThemePreset.minimal);
      final brutalist = MihuuTheme.buildTheme(MihuuThemePreset.brutalist);
      final pill = MihuuTheme.buildTheme(MihuuThemePreset.pill);
      final pixel = MihuuTheme.buildTheme(MihuuThemePreset.pixel);
      final pastel = MihuuTheme.buildTheme(MihuuThemePreset.mihuuPastel);
      final pop = MihuuTheme.buildTheme(MihuuThemePreset.popKomik);
      final cloud = MihuuTheme.buildTheme(MihuuThemePreset.awanKapas);
      final journal = MihuuTheme.buildTheme(MihuuThemePreset.bukuJurnal);
      final crystal = MihuuTheme.buildTheme(MihuuThemePreset.kacaKristal);
      final night = MihuuTheme.buildTheme(MihuuThemePreset.kucingMalam);
      final cuteCat = MihuuTheme.buildTheme(MihuuThemePreset.kucingLucu);
      final honeyBear = MihuuTheme.buildTheme(MihuuThemePreset.beruangMadu);

      expect(
        MihuuTheme.light.extension<MihuuDesignSystem>()!.heroDecoration,
        MihuuHeroDecoration.none,
      );
      expect(
        minimal.extension<MihuuDesignSystem>()!.shadowStyle,
        MihuuShadowStyle.flat,
      );
      expect(
        brutalist.extension<MihuuDesignSystem>()!.shadowStyle,
        MihuuShadowStyle.hardOffset,
      );
      expect(
        brutalist.extension<MihuuDesignSystem>()!.cardRadius,
        2,
      );
      expect(
        pill.extension<MihuuDesignSystem>()!.buttonRadius,
        999,
      );
      expect(
        pixel.extension<MihuuDesignSystem>()!.backgroundPattern,
        MihuuBackgroundPattern.pixelGrid,
      );
      expect(
        pixel.extension<MihuuDesignSystem>()!.cardRadius,
        0,
      );
      expect(
        pastel.extension<MihuuDesignSystem>()!.heroDecoration,
        MihuuHeroDecoration.catEars,
      );
      expect(
        pastel.extension<MihuuDesignSystem>()!.backgroundPattern,
        MihuuBackgroundPattern.pawWatermark,
      );
      expect(pop.extension<MihuuDesignSystem>()!.borderWidth, 2.5);
      expect(
        pop.extension<MihuuDesignSystem>()!.shadowStyle,
        MihuuShadowStyle.hardOffset,
      );
      expect(
        pop.extension<MihuuDesignSystem>()!.cardShadows.single.offset,
        const Offset(4, 4),
      );
      expect(
        pop.extension<MihuuDesignSystem>()!.cardShadows.single.blurRadius,
        0,
      );
      expect(
        cloud.extension<MihuuDesignSystem>()!.cardRadius,
        28,
      );
      expect(
        journal.extension<MihuuDesignSystem>()!.useDashedBorder,
        isTrue,
      );
      expect(
        crystal.extension<MihuuDesignSystem>()!.useGlassSheen,
        isTrue,
      );
      expect(night.brightness, Brightness.dark);
      expect(
        night.extension<MihuuDesignSystem>()!.shadowStyle,
        MihuuShadowStyle.subtleGlow,
      );
      expect(
        pastel.extension<MihuuDesignSystem>()!.mascotCharacter,
        MihuuMascotCharacter.pastelCat,
      );
      expect(
        night.extension<MihuuDesignSystem>()!.mascotCharacter,
        MihuuMascotCharacter.moonCat,
      );
      expect(
        cuteCat.extension<MihuuDesignSystem>()!.mascotCharacter,
        MihuuMascotCharacter.strawberryCat,
      );
      expect(
        cuteCat.extension<MihuuDesignSystem>()!.heroDecoration,
        MihuuHeroDecoration.catEars,
      );
      expect(
        honeyBear.extension<MihuuDesignSystem>()!.mascotCharacter,
        MihuuMascotCharacter.bear,
      );
      expect(
        honeyBear.extension<MihuuDesignSystem>()!.heroDecoration,
        MihuuHeroDecoration.bearEars,
      );
      expect(
        minimal.extension<MihuuDesignSystem>()!.mascotCharacter,
        MihuuMascotCharacter.none,
      );

      final minimalDark = MihuuTheme.buildTheme(
        MihuuThemePreset.minimal,
        brightness: Brightness.dark,
      );
      expect(minimalDark.brightness, Brightness.dark);

      final nightLight = MihuuTheme.buildTheme(
        MihuuThemePreset.kucingMalam,
        brightness: Brightness.light,
      );
      expect(nightLight.brightness, Brightness.light);
    });

    test('lerp smoothly interpolates numeric and color tokens', () {
      final start = MihuuTheme.buildTheme(
        MihuuThemePreset.bukuJurnal,
      ).extension<MihuuDesignSystem>()!;
      final end = MihuuTheme.buildTheme(
        MihuuThemePreset.awanKapas,
      ).extension<MihuuDesignSystem>()!;

      final mid = start.lerp(end, 0.5);
      expect(mid.cardRadius, 18.0);
      expect(
        mid.cardBackground,
        Color.lerp(start.cardBackground, end.cardBackground, 0.5),
      );
    });
  });
}
