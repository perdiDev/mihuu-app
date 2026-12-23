import 'package:material_ui/material_ui.dart';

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

class MihuuTheme {
  const MihuuTheme._();

  static const Color creamBackground = Color(0xFFFCEAE3);
  static const Color cardSurface = Color(0xFFFFF8F5);
  static const Color softPink = Color(0xFFF4B6C2);
  static const Color primaryRose = Color(0xFFB85D72);
  static const Color warmBrown = Color(0xFF4A3531);
  static const Color mutedBrown = Color(0xFF7A615C);

  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: primaryRose,
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: softPink,
      onPrimaryContainer: warmBrown,
      secondary: Color(0xFFD99AA6),
      onSecondary: warmBrown,
      secondaryContainer: Color(0xFFF7DDE2),
      onSecondaryContainer: warmBrown,
      surface: creamBackground,
      onSurface: warmBrown,
      onSurfaceVariant: mutedBrown,
      error: Color(0xFFBA3C4A),
      onError: Color(0xFFFFFFFF),
      outline: Color(0xFFD9C0B7),
      outlineVariant: Color(0xFFEAD5CD),
      surfaceContainerLowest: Color(0xFFFFFFFF),
      surfaceContainerLow: cardSurface,
      surfaceContainer: Color(0xFFF9E1D8),
      surfaceContainerHigh: Color(0xFFF5D8CE),
      surfaceContainerHighest: Color(0xFFEFCCC0),
    );

    final baseTextTheme = ThemeData.light().textTheme.apply(
      bodyColor: warmBrown,
      displayColor: warmBrown,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: creamBackground,
      textTheme: baseTextTheme,
      extensions: const [MihuuColors.light],
      appBarTheme: const AppBarTheme(
        backgroundColor: creamBackground,
        foregroundColor: warmBrown,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: cardSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFEAD5CD)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardSurface,
        indicatorColor: softPink.withValues(alpha: 0.65),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? warmBrown : mutedBrown,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(color: isSelected ? warmBrown : mutedBrown);
        }),
      ),
    );
  }
}
