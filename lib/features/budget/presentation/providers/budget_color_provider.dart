import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme_provider.dart';

const _kBudgetColorPrefix = 'mihuu_budget_color_v1_';

final budgetColorProvider =
    NotifierProvider<BudgetColorNotifier, Map<int, int>>(
  BudgetColorNotifier.new,
);

class BudgetColorNotifier extends Notifier<Map<int, int>> {
  @override
  Map<int, int> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final result = <int, int>{};
    for (final key in prefs.getKeys()) {
      if (!key.startsWith(_kBudgetColorPrefix)) continue;
      final idStr = key.substring(_kBudgetColorPrefix.length);
      final categoryId = int.tryParse(idStr);
      final colorHex = prefs.getInt(key);
      if (categoryId != null && colorHex != null) {
        result[categoryId] = colorHex;
      }
    }
    return result;
  }

  Future<void> setColor(int categoryId, int? colorHex) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final key = '$_kBudgetColorPrefix$categoryId';
    if (colorHex == null) {
      await prefs.remove(key);
      final next = Map<int, int>.from(state)..remove(categoryId);
      state = next;
    } else {
      await prefs.setInt(key, colorHex);
      state = {...state, categoryId: colorHex};
    }
  }
}
