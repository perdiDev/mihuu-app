import 'package:material_ui/material_ui.dart';

enum ThemeColorSlot {
  primary(label: 'Warna Utama'),
  accent(label: 'Warna Aksen'),
  surfaceBg(label: 'Nuansa Latar');

  const ThemeColorSlot({required this.label});

  final String label;
}

class ThemePaletteCatalog {
  const ThemePaletteCatalog._();

  static const List<Color> lightPrimary = [
    Color(0xFFB85D72),
    Color(0xFFD96B70),
    Color(0xFFE07A5F),
    Color(0xFFD89B2B),
    Color(0xFFFFD84D),
    Color(0xFF5D9B74),
    Color(0xFF4F88B8),
    Color(0xFF7B6BB8),
    Color(0xFF9F639E),
    Color(0xFF4A5759),
  ];

  static const List<Color> lightAccent = [
    Color(0xFFF4B6C2),
    Color(0xFFF9C8B8),
    Color(0xFFFBE19D),
    Color(0xFFB9E7C9),
    Color(0xFF7AE5C2),
    Color(0xFFB8E1F7),
    Color(0xFFCBBFF5),
    Color(0xFFF0B7CE),
    Color(0xFFD8CCB4),
    Color(0xFFD6DCE5),
  ];

  static const List<Color> lightSurfaceBg = [
    Color(0xFFFCEAE3),
    Color(0xFFFDF0F3),
    Color(0xFFFFF9E2),
    Color(0xFFF6F1E5),
    Color(0xFFEFF7F1),
    Color(0xFFEEF5FD),
    Color(0xFFF3EFFA),
    Color(0xFFF8F1F6),
    Color(0xFFF4F6F8),
    Color(0xFFFFFAF5),
  ];

  static const List<Color> darkPrimary = [
    Color(0xFFE8C56B),
    Color(0xFFF29E8B),
    Color(0xFFE69AB8),
    Color(0xFFC5A3F7),
    Color(0xFF8FB4FF),
    Color(0xFF7BE0C9),
    Color(0xFF8AD88E),
    Color(0xFFF5D58E),
    Color(0xFFFFB27D),
    Color(0xFFD8DCEB),
  ];

  static const List<Color> darkAccent = [
    Color(0xFF6D76B8),
    Color(0xFF556B9A),
    Color(0xFF4E7A7C),
    Color(0xFF7A639E),
    Color(0xFF9A6680),
    Color(0xFF8C7252),
    Color(0xFF5B7A5E),
    Color(0xFF4C5B85),
    Color(0xFF685B8E),
    Color(0xFF3E4B63),
  ];

  static const List<Color> darkSurfaceBg = [
    Color(0xFF171A2E),
    Color(0xFF121524),
    Color(0xFF1B1930),
    Color(0xFF1F1B2E),
    Color(0xFF14222B),
    Color(0xFF142420),
    Color(0xFF1C2026),
    Color(0xFF231D24),
    Color(0xFF1E1C1A),
    Color(0xFF0F1320),
  ];

  static List<Color> swatchesFor({
    required ThemeColorSlot slot,
    required bool isDark,
  }) {
    switch (slot) {
      case ThemeColorSlot.primary:
        return isDark ? darkPrimary : lightPrimary;
      case ThemeColorSlot.accent:
        return isDark ? darkAccent : lightAccent;
      case ThemeColorSlot.surfaceBg:
        return isDark ? darkSurfaceBg : lightSurfaceBg;
    }
  }
}
