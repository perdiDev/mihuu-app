import 'package:material_ui/material_ui.dart';

import 'app_theme_state.dart';
import 'contrast_helper.dart';
import 'mihuu_design_system.dart';
import 'theme_preset.dart';

@immutable
class MihuuColors extends ThemeExtension<MihuuColors> {
  const MihuuColors({
    required this.income,
    required this.incomeSurface,
    required this.expense,
    required this.expenseSurface,
    required this.warmBorder,
  });

  final Color income;
  final Color incomeSurface;
  final Color expense;
  final Color expenseSurface;
  final Color warmBorder;

  static const light = MihuuColors(
    income: Color(0xFF2E6F4E),
    incomeSurface: Color(0xFFE3F2E8),
    expense: Color(0xFFA63D4E),
    expenseSurface: Color(0xFFFBE6E9),
    warmBorder: Color(0xFFEAD5CD),
  );

  @override
  MihuuColors copyWith({
    Color? income,
    Color? incomeSurface,
    Color? expense,
    Color? expenseSurface,
    Color? warmBorder,
  }) {
    return MihuuColors(
      income: income ?? this.income,
      incomeSurface: incomeSurface ?? this.incomeSurface,
      expense: expense ?? this.expense,
      expenseSurface: expenseSurface ?? this.expenseSurface,
      warmBorder: warmBorder ?? this.warmBorder,
    );
  }

  @override
  MihuuColors lerp(ThemeExtension<MihuuColors>? other, double t) {
    if (other is! MihuuColors) return this;
    return MihuuColors(
      income: Color.lerp(income, other.income, t) ?? income,
      incomeSurface:
          Color.lerp(incomeSurface, other.incomeSurface, t) ?? incomeSurface,
      expense: Color.lerp(expense, other.expense, t) ?? expense,
      expenseSurface:
          Color.lerp(expenseSurface, other.expenseSurface, t) ?? expenseSurface,
      warmBorder: Color.lerp(warmBorder, other.warmBorder, t) ?? warmBorder,
    );
  }
}

class _PresetSpec {
  const _PresetSpec({
    required this.brightness,
    required this.primary,
    required this.accent,
    required this.surfaceBg,
    required this.cardBackground,
    required this.cardBorder,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.income,
    required this.incomeSurface,
    required this.expense,
    required this.expenseSurface,
    required this.cardRadius,
    required this.buttonRadius,
    required this.borderWidth,
    required this.useDashedBorder,
    required this.shadowStyle,
    required this.heroDecoration,
    required this.backgroundPattern,
    required this.patternColor,
    required this.shadowColor,
    required this.useGlassSheen,
    this.mascotCharacter = MihuuMascotCharacter.none,
  });

  final Brightness brightness;
  final Color primary;
  final Color accent;
  final Color surfaceBg;
  final Color cardBackground;
  final Color cardBorder;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color income;
  final Color incomeSurface;
  final Color expense;
  final Color expenseSurface;
  final double cardRadius;
  final double buttonRadius;
  final double borderWidth;
  final bool useDashedBorder;
  final MihuuShadowStyle shadowStyle;
  final MihuuHeroDecoration heroDecoration;
  final MihuuBackgroundPattern backgroundPattern;
  final Color patternColor;
  final Color shadowColor;
  final bool useGlassSheen;
  final MihuuMascotCharacter mascotCharacter;
}

class MihuuTheme {
  const MihuuTheme._();

  // Retained for widgets that still reference default pastel tokens directly.
  static const Color creamBackground = Color(0xFFFCEAE3);
  static const Color cardSurface = Color(0xFFFFF8F5);
  static const Color softPink = Color(0xFFF4B6C2);
  static const Color primaryRose = Color(0xFFB85D72);
  static const Color warmBrown = Color(0xFF4A3531);
  static const Color mutedBrown = Color(0xFF7A615C);

  static const Map<MihuuThemePreset, _PresetSpec> _specs = {
    MihuuThemePreset.minimal: _PresetSpec(
      brightness: Brightness.light,
      primary: Color(0xFF18181B),
      accent: Color(0xFFE4E4E7),
      surfaceBg: Color(0xFFFAFAFA),
      cardBackground: Color(0xFFFFFFFF),
      cardBorder: Color(0xFFE4E4E7),
      onSurface: Color(0xFF18181B),
      onSurfaceVariant: Color(0xFF71717A),
      income: Color(0xFF1F6F4F),
      incomeSurface: Color(0xFFE7F5EE),
      expense: Color(0xFFB4233D),
      expenseSurface: Color(0xFFFDECEE),
      cardRadius: 16,
      buttonRadius: 12,
      borderWidth: 1,
      useDashedBorder: false,
      shadowStyle: MihuuShadowStyle.flat,
      heroDecoration: MihuuHeroDecoration.none,
      backgroundPattern: MihuuBackgroundPattern.none,
      patternColor: Color(0xFFE4E4E7),
      shadowColor: Color(0x00000000),
      useGlassSheen: false,
    ),
    MihuuThemePreset.brutalist: _PresetSpec(
      brightness: Brightness.light,
      primary: Color(0xFFFF5A36),
      accent: Color(0xFF111111),
      surfaceBg: Color(0xFFF4F1EA),
      cardBackground: Color(0xFFFFFFFF),
      cardBorder: Color(0xFF111111),
      onSurface: Color(0xFF111111),
      onSurfaceVariant: Color(0xFF424242),
      income: Color(0xFF0E6B47),
      incomeSurface: Color(0xFFD5F5E3),
      expense: Color(0xFFB01E3A),
      expenseSurface: Color(0xFFFFD8DF),
      cardRadius: 2,
      buttonRadius: 2,
      borderWidth: 2.5,
      useDashedBorder: false,
      shadowStyle: MihuuShadowStyle.hardOffset,
      heroDecoration: MihuuHeroDecoration.brutalistStamp,
      backgroundPattern: MihuuBackgroundPattern.none,
      patternColor: Color(0xFF111111),
      shadowColor: Color(0xFF111111),
      useGlassSheen: false,
    ),
    MihuuThemePreset.pill: _PresetSpec(
      brightness: Brightness.light,
      primary: Color(0xFF2563EB),
      accent: Color(0xFFDBEAFE),
      surfaceBg: Color(0xFFF4F7FB),
      cardBackground: Color(0xFFFFFFFF),
      cardBorder: Color(0xFFDCE6F4),
      onSurface: Color(0xFF172033),
      onSurfaceVariant: Color(0xFF5B6B82),
      income: Color(0xFF17704B),
      incomeSurface: Color(0xFFE1F5EC),
      expense: Color(0xFFB8324E),
      expenseSurface: Color(0xFFFCE6EB),
      cardRadius: 28,
      buttonRadius: 999,
      borderWidth: 1,
      useDashedBorder: false,
      shadowStyle: MihuuShadowStyle.softDiffused,
      heroDecoration: MihuuHeroDecoration.pillCapsule,
      backgroundPattern: MihuuBackgroundPattern.none,
      patternColor: Color(0xFFDBEAFE),
      shadowColor: Color(0x1C2563EB),
      useGlassSheen: false,
    ),
    MihuuThemePreset.pixel: _PresetSpec(
      brightness: Brightness.light,
      primary: Color(0xFF2D8A68),
      accent: Color(0xFFF0C95A),
      surfaceBg: Color(0xFFEDEAE0),
      cardBackground: Color(0xFFFCFBF7),
      cardBorder: Color(0xFF232528),
      onSurface: Color(0xFF1B1D20),
      onSurfaceVariant: Color(0xFF50545A),
      income: Color(0xFF1B6B46),
      incomeSurface: Color(0xFFD8F0DF),
      expense: Color(0xFFA82E3B),
      expenseSurface: Color(0xFFF7DADF),
      cardRadius: 0,
      buttonRadius: 0,
      borderWidth: 2,
      useDashedBorder: false,
      shadowStyle: MihuuShadowStyle.hardOffset,
      heroDecoration: MihuuHeroDecoration.pixelCorner,
      backgroundPattern: MihuuBackgroundPattern.pixelGrid,
      patternColor: Color(0xFFB8B3A4),
      shadowColor: Color(0xFF232528),
      useGlassSheen: false,
    ),
    MihuuThemePreset.mihuuPastel: _PresetSpec(
      brightness: Brightness.light,
      primary: primaryRose,
      accent: softPink,
      surfaceBg: creamBackground,
      cardBackground: cardSurface,
      cardBorder: Color(0xFFEAD5CD),
      onSurface: warmBrown,
      onSurfaceVariant: mutedBrown,
      income: Color(0xFF2E6F4E),
      incomeSurface: Color(0xFFE3F2E8),
      expense: Color(0xFFA63D4E),
      expenseSurface: Color(0xFFFBE6E9),
      cardRadius: 24,
      buttonRadius: 16,
      borderWidth: 1,
      useDashedBorder: false,
      shadowStyle: MihuuShadowStyle.softDiffused,
      heroDecoration: MihuuHeroDecoration.catEars,
      backgroundPattern: MihuuBackgroundPattern.pawWatermark,
      patternColor: Color(0xFFE3C2B8),
      shadowColor: Color(0x22B85D72),
      useGlassSheen: false,
      mascotCharacter: MihuuMascotCharacter.pastelCat,
    ),
    MihuuThemePreset.popKomik: _PresetSpec(
      brightness: Brightness.light,
      primary: Color(0xFFFFD84D),
      accent: Color(0xFF7AE5C2),
      surfaceBg: Color(0xFFFFF9E2),
      cardBackground: Color(0xFFFFFFFF),
      cardBorder: Color(0xFF232129),
      onSurface: Color(0xFF1F1D24),
      onSurfaceVariant: Color(0xFF4D4958),
      income: Color(0xFF156B4E),
      incomeSurface: Color(0xFFD6F7E9),
      expense: Color(0xFFB42B4F),
      expenseSurface: Color(0xFFFFDCE5),
      cardRadius: 10,
      buttonRadius: 10,
      borderWidth: 2.5,
      useDashedBorder: false,
      shadowStyle: MihuuShadowStyle.hardOffset,
      heroDecoration: MihuuHeroDecoration.comicSticker,
      backgroundPattern: MihuuBackgroundPattern.none,
      patternColor: Color(0xFF232129),
      shadowColor: Color(0xFF232129),
      useGlassSheen: false,
    ),
    MihuuThemePreset.awanKapas: _PresetSpec(
      brightness: Brightness.light,
      primary: Color(0xFF5E88C7),
      accent: Color(0xFFCBBFF5),
      surfaceBg: Color(0xFFEEF5FD),
      cardBackground: Color(0xFFFAFDFE),
      cardBorder: Color(0xFFD3E1F4),
      onSurface: Color(0xFF27364F),
      onSurfaceVariant: Color(0xFF5A6D89),
      income: Color(0xFF286C61),
      incomeSurface: Color(0xFFDFF4EF),
      expense: Color(0xFF9C4768),
      expenseSurface: Color(0xFFF9E5ED),
      cardRadius: 28,
      buttonRadius: 22,
      borderWidth: 1,
      useDashedBorder: false,
      shadowStyle: MihuuShadowStyle.softDiffused,
      heroDecoration: MihuuHeroDecoration.fluffyCloud,
      backgroundPattern: MihuuBackgroundPattern.softClouds,
      patternColor: Color(0xFFFFFFFF),
      shadowColor: Color(0x1E5E88C7),
      useGlassSheen: false,
    ),
    MihuuThemePreset.bukuJurnal: _PresetSpec(
      brightness: Brightness.light,
      primary: Color(0xFF6B8A61),
      accent: Color(0xFFD8CCB4),
      surfaceBg: Color(0xFFF6F1E5),
      cardBackground: Color(0xFFFFFCF5),
      cardBorder: Color(0xFFB8AA90),
      onSurface: Color(0xFF3A3429),
      onSurfaceVariant: Color(0xFF6D6455),
      income: Color(0xFF3A6A3E),
      incomeSurface: Color(0xFFE6EFE2),
      expense: Color(0xFF9D4B3A),
      expenseSurface: Color(0xFFF6E6E1),
      cardRadius: 8,
      buttonRadius: 8,
      borderWidth: 1.5,
      useDashedBorder: true,
      shadowStyle: MihuuShadowStyle.flat,
      heroDecoration: MihuuHeroDecoration.washiTape,
      backgroundPattern: MihuuBackgroundPattern.dotGrid,
      patternColor: Color(0xFFCFC2A9),
      shadowColor: Color(0x00000000),
      useGlassSheen: false,
    ),
    MihuuThemePreset.kacaKristal: _PresetSpec(
      brightness: Brightness.light,
      primary: Color(0xFF8C6FB8),
      accent: Color(0xFFF0B7CE),
      surfaceBg: Color(0xFFF3EFFA),
      cardBackground: Color(0xC9FFFFFF),
      cardBorder: Color(0xFFE8DDFA),
      onSurface: Color(0xFF332944),
      onSurfaceVariant: Color(0xFF675A7B),
      income: Color(0xFF286E65),
      incomeSurface: Color(0xCCF0FAF7),
      expense: Color(0xFFA03E6D),
      expenseSurface: Color(0xCCFBEAF2),
      cardRadius: 20,
      buttonRadius: 18,
      borderWidth: 1.2,
      useDashedBorder: false,
      shadowStyle: MihuuShadowStyle.softDiffused,
      heroDecoration: MihuuHeroDecoration.crystalSparkle,
      backgroundPattern: MihuuBackgroundPattern.softBokeh,
      patternColor: Color(0xFFE6C8E8),
      shadowColor: Color(0x228C6FB8),
      useGlassSheen: true,
    ),
    MihuuThemePreset.kucingMalam: _PresetSpec(
      brightness: Brightness.dark,
      primary: Color(0xFFE8C56B),
      accent: Color(0xFF6D76B8),
      surfaceBg: Color(0xFF171A2E),
      cardBackground: Color(0xFF222642),
      cardBorder: Color(0xFF383F66),
      onSurface: Color(0xFFF4EFE4),
      onSurfaceVariant: Color(0xFFB6BDD6),
      income: Color(0xFF7BE0B2),
      incomeSurface: Color(0xFF1E3B39),
      expense: Color(0xFFFF96AC),
      expenseSurface: Color(0xFF422638),
      cardRadius: 18,
      buttonRadius: 16,
      borderWidth: 1.1,
      useDashedBorder: false,
      shadowStyle: MihuuShadowStyle.subtleGlow,
      heroDecoration: MihuuHeroDecoration.sleepingMoonCat,
      backgroundPattern: MihuuBackgroundPattern.nightStars,
      patternColor: Color(0xFFE8C56B),
      shadowColor: Color(0x3D9E85FF),
      useGlassSheen: false,
      mascotCharacter: MihuuMascotCharacter.moonCat,
    ),
    MihuuThemePreset.kucingLucu: _PresetSpec(
      brightness: Brightness.light,
      primary: Color(0xFFE26D8A),
      accent: Color(0xFFFFD0DC),
      surfaceBg: Color(0xFFFFF4F7),
      cardBackground: Color(0xFFFFFFFF),
      cardBorder: Color(0xFFF3CED8),
      onSurface: Color(0xFF472C35),
      onSurfaceVariant: Color(0xFF83606B),
      income: Color(0xFF287354),
      incomeSurface: Color(0xFFE4F6EE),
      expense: Color(0xFFB83254),
      expenseSurface: Color(0xFFFDE6EC),
      cardRadius: 26,
      buttonRadius: 18,
      borderWidth: 1.2,
      useDashedBorder: false,
      shadowStyle: MihuuShadowStyle.softDiffused,
      heroDecoration: MihuuHeroDecoration.catEars,
      backgroundPattern: MihuuBackgroundPattern.pawWatermark,
      patternColor: Color(0xFFF2B6C6),
      shadowColor: Color(0x28E26D8A),
      useGlassSheen: false,
      mascotCharacter: MihuuMascotCharacter.strawberryCat,
    ),
    MihuuThemePreset.beruangMadu: _PresetSpec(
      brightness: Brightness.light,
      primary: Color(0xFFB8743B),
      accent: Color(0xFFF4D5A6),
      surfaceBg: Color(0xFFFDF5EB),
      cardBackground: Color(0xFFFFFCF7),
      cardBorder: Color(0xFFE8D3BA),
      onSurface: Color(0xFF452E1E),
      onSurfaceVariant: Color(0xFF7D604A),
      income: Color(0xFF336E45),
      incomeSurface: Color(0xFFE6F3E7),
      expense: Color(0xFFA84238),
      expenseSurface: Color(0xFFFAE7E4),
      cardRadius: 26,
      buttonRadius: 18,
      borderWidth: 1.2,
      useDashedBorder: false,
      shadowStyle: MihuuShadowStyle.softDiffused,
      heroDecoration: MihuuHeroDecoration.bearEars,
      backgroundPattern: MihuuBackgroundPattern.dotGrid,
      patternColor: Color(0xFFE0C4A0),
      shadowColor: Color(0x26B8743B),
      useGlassSheen: false,
      mascotCharacter: MihuuMascotCharacter.bear,
    ),
  };

  static const Map<MihuuThemePreset, _PresetSpec> _darkOverrides = {
    MihuuThemePreset.minimal: _PresetSpec(
      brightness: Brightness.dark,
      primary: Color(0xFFF4F4F5),
      accent: Color(0xFF27272A),
      surfaceBg: Color(0xFF09090B),
      cardBackground: Color(0xFF141417),
      cardBorder: Color(0xFF27272A),
      onSurface: Color(0xFFF4F4F5),
      onSurfaceVariant: Color(0xFFA1A1AA),
      income: Color(0xFF6EE7B7),
      incomeSurface: Color(0xFF142C24),
      expense: Color(0xFFFDA4AF),
      expenseSurface: Color(0xFF33181F),
      cardRadius: 16,
      buttonRadius: 12,
      borderWidth: 1,
      useDashedBorder: false,
      shadowStyle: MihuuShadowStyle.flat,
      heroDecoration: MihuuHeroDecoration.none,
      backgroundPattern: MihuuBackgroundPattern.none,
      patternColor: Color(0xFF27272A),
      shadowColor: Color(0x00000000),
      useGlassSheen: false,
    ),
    MihuuThemePreset.brutalist: _PresetSpec(
      brightness: Brightness.dark,
      primary: Color(0xFFFF6E4A),
      accent: Color(0xFFF5F2EB),
      surfaceBg: Color(0xFF121212),
      cardBackground: Color(0xFF1C1C1E),
      cardBorder: Color(0xFFF5F2EB),
      onSurface: Color(0xFFF5F2EB),
      onSurfaceVariant: Color(0xFFC4C1B8),
      income: Color(0xFF5EEAA8),
      incomeSurface: Color(0xFF132E22),
      expense: Color(0xFFFF869C),
      expenseSurface: Color(0xFF381922),
      cardRadius: 2,
      buttonRadius: 2,
      borderWidth: 2.5,
      useDashedBorder: false,
      shadowStyle: MihuuShadowStyle.hardOffset,
      heroDecoration: MihuuHeroDecoration.brutalistStamp,
      backgroundPattern: MihuuBackgroundPattern.none,
      patternColor: Color(0xFFF5F2EB),
      shadowColor: Color(0xFFF5F2EB),
      useGlassSheen: false,
    ),
    MihuuThemePreset.pill: _PresetSpec(
      brightness: Brightness.dark,
      primary: Color(0xFF60A5FA),
      accent: Color(0xFF1E3A5F),
      surfaceBg: Color(0xFF0E1420),
      cardBackground: Color(0xFF172032),
      cardBorder: Color(0xFF26344D),
      onSurface: Color(0xFFF1F5F9),
      onSurfaceVariant: Color(0xFF9FB0C7),
      income: Color(0xFF6EE7B7),
      incomeSurface: Color(0xFF153029),
      expense: Color(0xFFFDA4AF),
      expenseSurface: Color(0xFF381B26),
      cardRadius: 28,
      buttonRadius: 999,
      borderWidth: 1,
      useDashedBorder: false,
      shadowStyle: MihuuShadowStyle.subtleGlow,
      heroDecoration: MihuuHeroDecoration.pillCapsule,
      backgroundPattern: MihuuBackgroundPattern.none,
      patternColor: Color(0xFF26344D),
      shadowColor: Color(0x2E60A5FA),
      useGlassSheen: false,
    ),
    MihuuThemePreset.pixel: _PresetSpec(
      brightness: Brightness.dark,
      primary: Color(0xFF4ADE80),
      accent: Color(0xFFFACC15),
      surfaceBg: Color(0xFF15181C),
      cardBackground: Color(0xFF1E2329),
      cardBorder: Color(0xFF9BA3AE),
      onSurface: Color(0xFFF3F4F6),
      onSurfaceVariant: Color(0xFFA7B0BC),
      income: Color(0xFF6EE7B7),
      incomeSurface: Color(0xFF163226),
      expense: Color(0xFFFCA5A5),
      expenseSurface: Color(0xFF381B1E),
      cardRadius: 0,
      buttonRadius: 0,
      borderWidth: 2,
      useDashedBorder: false,
      shadowStyle: MihuuShadowStyle.hardOffset,
      heroDecoration: MihuuHeroDecoration.pixelCorner,
      backgroundPattern: MihuuBackgroundPattern.pixelGrid,
      patternColor: Color(0xFF343B45),
      shadowColor: Color(0xFF0A0C0E),
      useGlassSheen: false,
    ),
  };

  static _PresetSpec _resolveSpec(
    MihuuThemePreset preset,
    Brightness? brightness,
  ) {
    final base = _specs[preset]!;
    if (brightness == null || brightness == base.brightness) {
      return base;
    }

    if (brightness == Brightness.dark) {
      final explicitDark = _darkOverrides[preset];
      if (explicitDark != null) return explicitDark;
      return _PresetSpec(
        brightness: Brightness.dark,
        primary: ContrastHelper.shiftLightness(base.primary, 0.18),
        accent: ContrastHelper.shiftLightness(base.accent, -0.35),
        surfaceBg: Color.lerp(const Color(0xFF121318), base.primary, 0.08)!,
        cardBackground:
            Color.lerp(const Color(0xFF1B1D26), base.primary, 0.08)!,
        cardBorder: base.shadowStyle == MihuuShadowStyle.hardOffset
            ? const Color(0xFFF1EEE8)
            : Color.lerp(const Color(0xFF2D3140), base.primary, 0.12)!,
        onSurface: const Color(0xFFF3F4F6),
        onSurfaceVariant: const Color(0xFFB4B9C6),
        income: const Color(0xFF6EE7B7),
        incomeSurface: const Color(0xFF173128),
        expense: const Color(0xFFFDA4AF),
        expenseSurface: const Color(0xFF361A22),
        cardRadius: base.cardRadius,
        buttonRadius: base.buttonRadius,
        borderWidth: base.borderWidth,
        useDashedBorder: base.useDashedBorder,
        shadowStyle: base.shadowStyle,
        heroDecoration: base.heroDecoration,
        backgroundPattern: base.backgroundPattern,
        patternColor: Color.lerp(const Color(0xFF2D3140), base.primary, 0.25)!,
        shadowColor: base.shadowStyle == MihuuShadowStyle.hardOffset
            ? const Color(0xFFF1EEE8)
            : base.primary.withValues(alpha: 0.22),
        useGlassSheen: base.useGlassSheen,
        mascotCharacter: base.mascotCharacter,
      );
    }

    // Light variant for dark-native preset (kucingMalam).
    return _PresetSpec(
      brightness: Brightness.light,
      primary: const Color(0xFF4B5699),
      accent: const Color(0xFFE8C56B),
      surfaceBg: const Color(0xFFF4F5FA),
      cardBackground: const Color(0xFFFFFFFF),
      cardBorder: const Color(0xFFD5D9EB),
      onSurface: const Color(0xFF1E2238),
      onSurfaceVariant: const Color(0xFF5A607F),
      income: const Color(0xFF1D6B4F),
      incomeSurface: const Color(0xFFE2F4EC),
      expense: const Color(0xFFA6344F),
      expenseSurface: const Color(0xFFFCE6EB),
      cardRadius: base.cardRadius,
      buttonRadius: base.buttonRadius,
      borderWidth: base.borderWidth,
      useDashedBorder: base.useDashedBorder,
      shadowStyle: MihuuShadowStyle.softDiffused,
      heroDecoration: base.heroDecoration,
      backgroundPattern: base.backgroundPattern,
      patternColor: const Color(0xFFC5CBE6),
      shadowColor: const Color(0x1C4B5699),
      useGlassSheen: base.useGlassSheen,
      mascotCharacter: base.mascotCharacter,
    );
  }

  static ThemeData get light => buildTheme(MihuuThemePreset.minimal);

  static ThemeData buildTheme(
    MihuuThemePreset preset, {
    ThemeCustomization? customization,
    Brightness? brightness,
    MihuuFontFamily fontFamily = MihuuFontFamily.plusJakartaSans,
  }) {
    final spec = _resolveSpec(preset, brightness);
    final isDark = spec.brightness == Brightness.dark;

    final primary =
        customization?.primaryHex != null
            ? Color(customization!.primaryHex!)
            : spec.primary;
    final accent =
        customization?.accentHex != null
            ? Color(customization!.accentHex!)
            : spec.accent;
    final surfaceBg =
        customization?.surfaceBgHex != null
            ? Color(customization!.surfaceBgHex!)
            : spec.surfaceBg;

    final onPrimarySafe = ContrastHelper.onColor(primary);
    final onSurface = ContrastHelper.ensureReadable(
      background: surfaceBg,
      preferred: spec.onSurface,
    );
    final onSurfaceVariant = ContrastHelper.ensureReadable(
      background: surfaceBg,
      preferred: spec.onSurfaceVariant,
      minRatio: 3.5,
    );
    final onAccent = ContrastHelper.onColor(accent);

    final cardBg =
        customization?.surfaceBgHex != null
            ? (spec.useGlassSheen
                ? Color.lerp(
                  surfaceBg,
                  Colors.white,
                  0.68,
                )!.withValues(alpha: 0.82)
                : ContrastHelper.shiftLightness(
                  surfaceBg,
                  isDark ? 0.06 : 0.04,
                ))
            : spec.cardBackground;

    final cardBorder =
        spec.shadowStyle == MihuuShadowStyle.hardOffset
            ? spec.cardBorder
            : (customization?.surfaceBgHex != null
                ? ContrastHelper.shiftLightness(
                  surfaceBg,
                  isDark ? 0.14 : -0.10,
                )
                : spec.cardBorder);

    final heroGradientStart =
        spec.shadowStyle == MihuuShadowStyle.flat
            ? cardBg
            : (isDark
                ? Color.lerp(cardBg, accent, 0.28)!
                : Color.lerp(cardBg, accent, 0.34)!);
    final heroGradientEnd =
        spec.shadowStyle == MihuuShadowStyle.flat
            ? cardBg
            : (isDark
                ? Color.lerp(cardBg, primary, 0.14)!
                : Color.lerp(cardBg, primary, 0.12)!);

    final designSystem = MihuuDesignSystem(
      cardRadius: spec.cardRadius,
      buttonRadius: spec.buttonRadius,
      borderWidth: spec.borderWidth,
      useDashedBorder: spec.useDashedBorder,
      shadowStyle: spec.shadowStyle,
      heroDecoration: spec.heroDecoration,
      backgroundPattern: spec.backgroundPattern,
      cardBackground: cardBg,
      cardBorder: cardBorder,
      incomeColor: spec.income,
      incomeSurface: spec.incomeSurface,
      expenseColor: spec.expense,
      expenseSurface: spec.expenseSurface,
      onPrimarySafe: onPrimarySafe,
      decorationPrimary: accent,
      decorationAccent: primary,
      patternColor:
          customization?.accentHex != null &&
                  spec.backgroundPattern != MihuuBackgroundPattern.nightStars
              ? Color.lerp(spec.patternColor, accent, 0.45)!
              : spec.patternColor,
      shadowColor:
          spec.shadowStyle == MihuuShadowStyle.hardOffset
              ? spec.shadowColor
              : (customization?.primaryHex != null
                  ? primary.withValues(alpha: isDark ? 0.26 : 0.16)
                  : spec.shadowColor),
      heroGradientStart: heroGradientStart,
      heroGradientEnd: heroGradientEnd,
      useGlassSheen: spec.useGlassSheen,
      mascotCharacter: spec.mascotCharacter,
    );

    final legacyColors = MihuuColors(
      income: spec.income,
      incomeSurface: spec.incomeSurface,
      expense: spec.expense,
      expenseSurface: spec.expenseSurface,
      warmBorder: cardBorder,
    );

    final surfaceContainer = ContrastHelper.shiftLightness(
      surfaceBg,
      isDark ? 0.05 : -0.03,
    );
    final surfaceContainerHigh = ContrastHelper.shiftLightness(
      surfaceBg,
      isDark ? 0.09 : -0.06,
    );
    final surfaceContainerHighest = ContrastHelper.shiftLightness(
      surfaceBg,
      isDark ? 0.13 : -0.09,
    );

    final colorScheme = ColorScheme(
      brightness: spec.brightness,
      primary: primary,
      onPrimary: onPrimarySafe,
      primaryContainer: accent,
      onPrimaryContainer: onAccent,
      secondary: accent,
      onSecondary: onAccent,
      secondaryContainer: Color.lerp(surfaceBg, accent, 0.35)!,
      onSecondaryContainer: onSurface,
      surface: surfaceBg,
      onSurface: onSurface,
      onSurfaceVariant: onSurfaceVariant,
      error: isDark ? const Color(0xFFFF8A9B) : const Color(0xFFBA3C4A),
      onError: isDark ? const Color(0xFF2B0F14) : const Color(0xFFFFFFFF),
      outline: cardBorder,
      outlineVariant: cardBorder.withValues(alpha: 0.72),
      surfaceContainerLowest: isDark ? const Color(0xFF111424) : Colors.white,
      surfaceContainerLow: cardBg,
      surfaceContainer: surfaceContainer,
      surfaceContainerHigh: surfaceContainerHigh,
      surfaceContainerHighest: surfaceContainerHighest,
    );

    final baseTextTheme =
        (isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme)
            .apply(
              fontFamily: fontFamily.familyName,
              bodyColor: onSurface,
              displayColor: onSurface,
            );

    final textTheme = baseTextTheme.copyWith(
      headlineLarge: baseTextTheme.headlineLarge?.copyWith(
        fontSize: 34,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.3,
        height: 1.12,
      ),
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.9,
        height: 1.15,
      ),
      headlineSmall: baseTextTheme.headlineSmall?.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      ),
      titleLarge: baseTextTheme.titleLarge?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
      ),
      titleMedium: baseTextTheme.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleSmall: baseTextTheme.titleSmall?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
      ),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(
        fontSize: 14,
        height: 1.4,
      ),
      bodySmall: baseTextTheme.bodySmall?.copyWith(
        fontSize: 12.5,
        height: 1.35,
      ),
      labelLarge: baseTextTheme.labelLarge?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.05,
      ),
      labelMedium: baseTextTheme.labelMedium?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.15,
      ),
      labelSmall: baseTextTheme.labelSmall?.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.25,
      ),
    );

    final inputRadius =
        spec.buttonRadius >= 99 ? 24.0 : spec.buttonRadius.clamp(0.0, 16.0);

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily.familyName,
      brightness: spec.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: surfaceBg,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
        },
      ),
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      focusColor: Colors.transparent,
      textTheme: textTheme,
      extensions: [designSystem, legacyColors],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 20,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: onSurface,
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardBg,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spec.cardRadius),
          side: BorderSide(
            color: cardBorder.withValues(alpha: 0.72),
            width: spec.borderWidth,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceContainer.withValues(alpha: isDark ? 0.55 : 0.65),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(inputRadius),
          borderSide: BorderSide(color: cardBorder.withValues(alpha: 0.65)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(inputRadius),
          borderSide: BorderSide(color: cardBorder.withValues(alpha: 0.65)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(inputRadius),
          borderSide: BorderSide(color: primary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(inputRadius),
          borderSide: BorderSide(color: colorScheme.error, width: 1.4),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimarySafe,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(spec.buttonRadius),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: onSurface,
          backgroundColor: cardBg.withValues(alpha: isDark ? 0.65 : 0.9),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          side: BorderSide(
            color: spec.shadowStyle == MihuuShadowStyle.hardOffset
                ? cardBorder
                : cardBorder.withValues(alpha: 0.85),
            width: spec.borderWidth,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(spec.buttonRadius),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: onPrimarySafe,
        elevation: isDark ? 2 : 3,
        extendedPadding: const EdgeInsets.symmetric(horizontal: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spec.buttonRadius + 2),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardBg,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spec.cardRadius.clamp(16.0, 28.0)),
          side: BorderSide(color: cardBorder, width: spec.borderWidth),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? surfaceContainerHighest : onSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: isDark ? onSurface : surfaceBg,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 70,
        backgroundColor: cardBg,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        indicatorColor: primary.withValues(alpha: isDark ? 0.24 : 0.14),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? onSurface : onSurfaceVariant,
            letterSpacing: isSelected ? 0.05 : 0.0,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: isSelected ? primary : onSurfaceVariant,
          );
        }),
      ),
    );
  }
}
