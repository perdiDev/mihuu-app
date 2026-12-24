import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/spending_mood.dart';

IconData spendingMoodIcon(SpendingMood mood) {
  return switch (mood) {
    SpendingMood.happy => LucideIcons.smile,
    SpendingMood.hungry => LucideIcons.utensils,
    SpendingMood.impulsive => LucideIcons.sparkles,
    SpendingMood.needed => LucideIcons.circleCheck,
  };
}

Color spendingMoodColor(SpendingMood mood) {
  return switch (mood) {
    SpendingMood.happy => const Color(0xFF2E9A68),
    SpendingMood.hungry => const Color(0xFFD9822B),
    SpendingMood.impulsive => const Color(0xFFC94A6A),
    SpendingMood.needed => const Color(0xFF3B6EA5),
  };
}
