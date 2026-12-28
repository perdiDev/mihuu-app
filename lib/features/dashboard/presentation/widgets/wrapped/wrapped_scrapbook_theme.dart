import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Dedicated scrapbook palette for the Mihuu Wrapped experience.
abstract final class WrappedPalette {
  static const Color pageBg = Color(0xFFFFF7F2);
  static const Color bodyInk = Color(0xFF4A2C2A);
  static const Color softSurface = Color(0xFFFFFCFA);

  static const Color roseBg = Color(0xFFFFD6E0);
  static const Color roseTitle = Color(0xFFA8324F);

  static const Color peachBg = Color(0xFFFFE0C7);
  static const Color peachTitle = Color(0xFF9A4E1F);

  static const Color mintBg = Color(0xFFCDEFE0);
  static const Color mintTitle = Color(0xFF1F6B52);

  static const Color lilacBg = Color(0xFFE5DBFF);
  static const Color lilacTitle = Color(0xFF4B3590);

  static const String handwritingFont = 'Caveat';

  static TextStyle handwritten({
    required Color color,
    double fontSize = 18,
    FontWeight fontWeight = FontWeight.w600,
    double height = 1.2,
  }) {
    return TextStyle(
      fontFamily: handwritingFont,
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
    );
  }

  /// Resolves a Lucide icon matching common Indonesian/English category names.
  static IconData iconForCategory(String categoryName) {
    final lower = categoryName.toLowerCase();
    if (lower.contains('makan') ||
        lower.contains('food') ||
        lower.contains('kuliner') ||
        lower.contains('kopi') ||
        lower.contains('jajan')) {
      return LucideIcons.utensils;
    }
    if (lower.contains('transport') ||
        lower.contains('bensin') ||
        lower.contains('ojek') ||
        lower.contains('parkir')) {
      return LucideIcons.car;
    }
    if (lower.contains('belanja') ||
        lower.contains('shop') ||
        lower.contains('skincare') ||
        lower.contains('fashion')) {
      return LucideIcons.shoppingBag;
    }
    if (lower.contains('hiburan') ||
        lower.contains('nonton') ||
        lower.contains('game') ||
        lower.contains('entertain')) {
      return LucideIcons.sparkles;
    }
    if (lower.contains('tagihan') ||
        lower.contains('listrik') ||
        lower.contains('internet') ||
        lower.contains('kos') ||
        lower.contains('bill')) {
      return LucideIcons.receipt;
    }
    if (lower.contains('sehat') ||
        lower.contains('obat') ||
        lower.contains('health')) {
      return LucideIcons.heartPulse;
    }
    if (lower.contains('tabung') || lower.contains('saving')) {
      return LucideIcons.piggyBank;
    }
    if (lower.contains('hadiah') ||
        lower.contains('gift') ||
        lower.contains('sedekah')) {
      return LucideIcons.gift;
    }
    if (lower.contains('belajar') ||
        lower.contains('buku') ||
        lower.contains('edu')) {
      return LucideIcons.bookOpen;
    }
    return LucideIcons.tag;
  }
}
