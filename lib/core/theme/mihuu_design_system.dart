import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

enum MihuuShadowStyle { softDiffused, hardOffset, subtleGlow, flat }

enum MihuuHeroDecoration {
  none,
  brutalistStamp,
  pillCapsule,
  pixelCorner,
  catEars,
  bearEars,
  comicSticker,
  fluffyCloud,
  washiTape,
  crystalSparkle,
  sleepingMoonCat,
}

enum MihuuMascotCharacter {
  none,
  pastelCat,
  moonCat,
  strawberryCat,
  bear,
}

enum MihuuBackgroundPattern {
  none,
  pixelGrid,
  pawWatermark,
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
    this.mascotCharacter = MihuuMascotCharacter.none,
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
  final MihuuMascotCharacter mascotCharacter;

  static const MihuuDesignSystem fallback = MihuuDesignSystem(
    cardRadius: 16,
    buttonRadius: 12,
    borderWidth: 1,
    useDashedBorder: false,
    shadowStyle: MihuuShadowStyle.flat,
    heroDecoration: MihuuHeroDecoration.none,
    backgroundPattern: MihuuBackgroundPattern.none,
    cardBackground: Color(0xFFFFFFFF),
    cardBorder: Color(0xFFE5E7EB),
    incomeColor: Color(0xFF1F6F4F),
    incomeSurface: Color(0xFFE7F5EE),
    expenseColor: Color(0xFFB4233D),
    expenseSurface: Color(0xFFFDECEE),
    onPrimarySafe: Color(0xFFFFFFFF),
    decorationPrimary: Color(0xFFE5E7EB),
    decorationAccent: Color(0xFF18181B),
    patternColor: Color(0xFFE5E7EB),
    shadowColor: Color(0x00000000),
    heroGradientStart: Color(0xFFFFFFFF),
    heroGradientEnd: Color(0xFFF8F9FA),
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
            color: shadowColor.withValues(alpha: shadowColor.a * 0.55),
            blurRadius: 24,
            spreadRadius: -4,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: shadowColor.withValues(alpha: shadowColor.a * 0.45),
            blurRadius: 6,
            offset: const Offset(0, 2),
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
            blurRadius: 28,
            spreadRadius: -2,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: shadowColor.withValues(alpha: shadowColor.a * 0.4),
            blurRadius: 8,
            offset: const Offset(0, 2),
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
    MihuuMascotCharacter? mascotCharacter,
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
      mascotCharacter: mascotCharacter ?? this.mascotCharacter,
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
      mascotCharacter: t < 0.5 ? mascotCharacter : other.mascotCharacter,
    );
  }
}
