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
    ),
  };

  static ThemeData get light => buildTheme(MihuuThemePreset.mihuuPastel);

  static ThemeData buildTheme(
    MihuuThemePreset preset, {
    ThemeCustomization? customization,
  }) {
    final spec = _specs[preset]!;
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
        isDark
            ? Color.lerp(cardBg, accent, 0.28)!
            : Color.lerp(cardBg, accent, 0.34)!;
    final heroGradientEnd =
        isDark
            ? Color.lerp(cardBg, primary, 0.14)!
            : Color.lerp(cardBg, primary, 0.12)!;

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
            .apply(bodyColor: onSurface, displayColor: onSurface);

    return ThemeData(
      useMaterial3: true,
      brightness: spec.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: surfaceBg,
      textTheme: baseTextTheme,
      extensions: [designSystem, legacyColors],
      appBarTheme: AppBarTheme(
        backgroundColor: surfaceBg.withValues(alpha: isDark ? 0.92 : 0.90),
        foregroundColor: onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: cardBg,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spec.cardRadius),
          side: BorderSide(color: cardBorder, width: spec.borderWidth),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimarySafe,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(spec.buttonRadius),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: onSurface,
          side: BorderSide(color: cardBorder, width: spec.borderWidth),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(spec.buttonRadius),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardBg,
        indicatorColor: accent.withValues(alpha: isDark ? 0.45 : 0.65),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? onSurface : onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(color: isSelected ? onSurface : onSurfaceVariant);
        }),
      ),
    );
  }
}
