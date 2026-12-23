import 'package:material_ui/material_ui.dart';

class ContrastHelper {
  const ContrastHelper._();

  static const Color darkInk = Color(0xFF261E1C);
  static const Color lightInk = Color(0xFFFFFBF8);

  /// Picks dark or light ink with the higher WCAG contrast ratio against [background].
  static Color onColor(
    Color background, {
    Color dark = darkInk,
    Color light = lightInk,
  }) {
    final contrastWithDark = contrastRatio(background, dark);
    final contrastWithLight = contrastRatio(background, light);
    return contrastWithDark >= contrastWithLight ? dark : light;
  }

  /// Returns a readable text color on [background], preserving [preferred] when
  /// its contrast ratio meets [minRatio].
  static Color ensureReadable({
    required Color background,
    required Color preferred,
    double minRatio = 4.5,
  }) {
    if (contrastRatio(background, preferred) >= minRatio) {
      return preferred;
    }
    return onColor(background);
  }

  /// Computes WCAG 2.1 contrast ratio in the range [1.0, 21.0].
  static double contrastRatio(Color first, Color second) {
    final lumA = first.computeLuminance();
    final lumB = second.computeLuminance();
    final lighter = lumA > lumB ? lumA : lumB;
    final darker = lumA > lumB ? lumB : lumA;
    return (lighter + 0.05) / (darker + 0.05);
  }

  /// Adjusts [color] slightly darker (light theme) or lighter (dark theme)
  /// to derive subtle surface/accent variations without losing hue.
  static Color shiftLightness(Color color, double delta) {
    final hsl = HSLColor.fromColor(color);
    final nextLightness = (hsl.lightness + delta).clamp(0.0, 1.0);
    return hsl.withLightness(nextLightness).toColor();
  }
}
