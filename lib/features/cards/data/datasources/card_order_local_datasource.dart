import 'package:shared_preferences/shared_preferences.dart';

class CardOrderLocalDataSource {
  const CardOrderLocalDataSource();

  static const String _prefsKey = 'mihuu_cards_custom_order';

  Future<List<int>> loadOrder() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_prefsKey);
    if (raw == null || raw.isEmpty) return const <int>[];
    final result = <int>[];
    for (final entry in raw) {
      final id = int.tryParse(entry);
      if (id != null && !result.contains(id)) {
        result.add(id);
      }
    }
    return result;
  }

  Future<void> saveOrder(List<int> cardIds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _prefsKey,
      cardIds.map((id) => id.toString()).toList(growable: false),
    );
  }
}
