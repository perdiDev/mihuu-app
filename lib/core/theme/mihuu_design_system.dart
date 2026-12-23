import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

enum MihuuShadowStyle { softDiffused, hardOffset, subtleGlow, flat }

enum MihuuHeroDecoration {
  catEars,
  comicSticker,
  fluffyCloud,
  washiTape,
  crystalSparkle,
  sleepingMoonCat,
}

enum MihuuBackgroundPattern {
  pawWatermark,
  none,
  softClouds,
  dotGrid,
  softBokeh,
  nightStars,
}

@immutable
class MihuuDesignSystem extends ThemeExtension<MihuuDesignSystem> {
  const MihuuDesignSystem({
    required this.cardRadius,
    required this.buttonRadius,
    required this.borderWidth,
    required this.useDashedBorder,
    required this.shadowStyle,
    required this.heroDecoration,
    required this.backgroundPattern,
    required this.cardBackground,
    required this.cardBorder,
    required this.incomeColor,
    required this.incomeSurface,
    required this.expenseColor,
    required this.expenseSurface,
    required this.onPrimarySafe,
    required this.decorationPrimary,
    required this.decorationAccent,
    required this.patternColor,
    required this.shadowColor,
    required this.heroGradientStart,
    required this.heroGradientEnd,
    required this.useGlassSheen,
  });

  final double cardRadius;
  final double buttonRadius;
  final double borderWidth;
  final bool useDashedBorder;
  final MihuuShadowStyle shadowStyle;
  final MihuuHeroDecoration heroDecoration;
  final MihuuBackgroundPattern backgroundPattern;
  final Color cardBackground;
  final Color cardBorder;
  final Color incomeColor;
  final Color incomeSurface;
  final Color expenseColor;
  final Color expenseSurface;
  final Color onPrimarySafe;
  final Color decorationPrimary;
  final Color decorationAccent;
  final Color patternColor;
  final Color shadowColor;
  final Color heroGradientStart;
  final Color heroGradientEnd;
  final bool useGlassSheen;

  static const MihuuDesignSystem fallback = MihuuDesignSystem(
    cardRadius: 24,
    buttonRadius: 16,
    borderWidth: 1,
    useDashedBorder: false,
    shadowStyle: MihuuShadowStyle.softDiffused,
    heroDecoration: MihuuHeroDecoration.catEars,
    backgroundPattern: MihuuBackgroundPattern.pawWatermark,
    cardBackground: Color(0xFFFFF8F5),
    cardBorder: Color(0xFFEAD5CD),
    incomeColor: Color(0xFF2E6F4E),
    incomeSurface: Color(0xFFE3F2E8),
    expenseColor: Color(0xFFA63D4E),
    expenseSurface: Color(0xFFFBE6E9),
    onPrimarySafe: Color(0xFFFFFFFF),
    decorationPrimary: Color(0xFFF4B6C2),
    decorationAccent: Color(0xFFB85D72),
    patternColor: Color(0xFFEAD5CD),
    shadowColor: Color(0x1FB85D72),
    heroGradientStart: Color(0xFFFCE2E7),
    heroGradientEnd: Color(0xFFFFF4EF),
    useGlassSheen: false,
  );

  static MihuuDesignSystem of(BuildContext context) {
    return Theme.of(context).extension<MihuuDesignSystem>() ?? fallback;
  }

  List<BoxShadow> get cardShadows {
    switch (shadowStyle) {
      case MihuuShadowStyle.softDiffused:
        return [
          BoxShadow(
            color: shadowColor,
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ];
      case MihuuShadowStyle.hardOffset:
        return [
          BoxShadow(
            color: shadowColor,
            blurRadius: 0,
            offset: const Offset(4, 4),
          ),
        ];
      case MihuuShadowStyle.subtleGlow:
        return [
          BoxShadow(
            color: shadowColor,
            blurRadius: 22,
            spreadRadius: 1,
            offset: const Offset(0, 4),
          ),
        ];
      case MihuuShadowStyle.flat:
        return const [];
    }
  }

  @override
  MihuuDesignSystem copyWith({
    double? cardRadius,
    double? buttonRadius,
    double? borderWidth,
    bool? useDashedBorder,
    MihuuShadowStyle? shadowStyle,
    MihuuHeroDecoration? heroDecoration,
    MihuuBackgroundPattern? backgroundPattern,
    Color? cardBackground,
    Color? cardBorder,
    Color? incomeColor,
    Color? incomeSurface,
    Color? expenseColor,
    Color? expenseSurface,
    Color? onPrimarySafe,
    Color? decorationPrimary,
    Color? decorationAccent,
    Color? patternColor,
    Color? shadowColor,
    Color? heroGradientStart,
    Color? heroGradientEnd,
    bool? useGlassSheen,
  }) {
    return MihuuDesignSystem(
      cardRadius: cardRadius ?? this.cardRadius,
      buttonRadius: buttonRadius ?? this.buttonRadius,
      borderWidth: borderWidth ?? this.borderWidth,
      useDashedBorder: useDashedBorder ?? this.useDashedBorder,
      shadowStyle: shadowStyle ?? this.shadowStyle,
      heroDecoration: heroDecoration ?? this.heroDecoration,
      backgroundPattern: backgroundPattern ?? this.backgroundPattern,
      cardBackground: cardBackground ?? this.cardBackground,
      cardBorder: cardBorder ?? this.cardBorder,
      incomeColor: incomeColor ?? this.incomeColor,
      incomeSurface: incomeSurface ?? this.incomeSurface,
      expenseColor: expenseColor ?? this.expenseColor,
      expenseSurface: expenseSurface ?? this.expenseSurface,
      onPrimarySafe: onPrimarySafe ?? this.onPrimarySafe,
      decorationPrimary: decorationPrimary ?? this.decorationPrimary,
      decorationAccent: decorationAccent ?? this.decorationAccent,
      patternColor: patternColor ?? this.patternColor,
      shadowColor: shadowColor ?? this.shadowColor,
      heroGradientStart: heroGradientStart ?? this.heroGradientStart,
      heroGradientEnd: heroGradientEnd ?? this.heroGradientEnd,
      useGlassSheen: useGlassSheen ?? this.useGlassSheen,
    );
  }

  @override
  MihuuDesignSystem lerp(ThemeExtension<MihuuDesignSystem>? other, double t) {
    if (other is! MihuuDesignSystem) return this;
    return MihuuDesignSystem(
      cardRadius: lerpDouble(cardRadius, other.cardRadius, t) ?? cardRadius,
      buttonRadius:
          lerpDouble(buttonRadius, other.buttonRadius, t) ?? buttonRadius,
      borderWidth: lerpDouble(borderWidth, other.borderWidth, t) ?? borderWidth,
      useDashedBorder: t < 0.5 ? useDashedBorder : other.useDashedBorder,
      shadowStyle: t < 0.5 ? shadowStyle : other.shadowStyle,
      heroDecoration: t < 0.5 ? heroDecoration : other.heroDecoration,
      backgroundPattern:
          t < 0.5 ? backgroundPattern : other.backgroundPattern,
      cardBackground:
          Color.lerp(cardBackground, other.cardBackground, t) ?? cardBackground,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t) ?? cardBorder,
      incomeColor: Color.lerp(incomeColor, other.incomeColor, t) ?? incomeColor,
      incomeSurface:
          Color.lerp(incomeSurface, other.incomeSurface, t) ?? incomeSurface,
      expenseColor:
          Color.lerp(expenseColor, other.expenseColor, t) ?? expenseColor,
      expenseSurface:
          Color.lerp(expenseSurface, other.expenseSurface, t) ?? expenseSurface,
      onPrimarySafe:
          Color.lerp(onPrimarySafe, other.onPrimarySafe, t) ?? onPrimarySafe,
      decorationPrimary:
          Color.lerp(decorationPrimary, other.decorationPrimary, t) ??
          decorationPrimary,
      decorationAccent:
          Color.lerp(decorationAccent, other.decorationAccent, t) ??
          decorationAccent,
      patternColor:
          Color.lerp(patternColor, other.patternColor, t) ?? patternColor,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t) ?? shadowColor,
      heroGradientStart:
          Color.lerp(heroGradientStart, other.heroGradientStart, t) ??
          heroGradientStart,
      heroGradientEnd:
          Color.lerp(heroGradientEnd, other.heroGradientEnd, t) ??
          heroGradientEnd,
      useGlassSheen: t < 0.5 ? useGlassSheen : other.useGlassSheen,
    );
  }
}
