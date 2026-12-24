import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme_provider.dart';

const _kBudgetMetadataPrefix = 'mihuu_budget_meta_v1_';

class BudgetMetadata {
  const BudgetMetadata({
    required this.title,
    this.note,
    this.categoryIds = const [],
    this.iconKey,
  });

  final String title;
  final String? note;
  final List<int> categoryIds;
  final String? iconKey;

  Map<String, dynamic> toJson() => {
        'title': title,
        'note': note,
        'categoryIds': categoryIds,
        'iconKey': iconKey,
      };

  static BudgetMetadata? fromJson(Map<String, dynamic> map) {
    final title = (map['title'] as String?)?.trim() ?? '';
    if (title.isEmpty) return null;
    final rawIds = map['categoryIds'];
    final categoryIds = rawIds is List
        ? rawIds.whereType<int>().toList()
        : const <int>[];
    final note = (map['note'] as String?)?.trim();
    return BudgetMetadata(
      title: title,
      note: (note == null || note.isEmpty) ? null : note,
      categoryIds: categoryIds,
      iconKey: map['iconKey'] as String?,
    );
  }
}

final budgetMetadataProvider =
    NotifierProvider<BudgetMetadataNotifier, Map<int, BudgetMetadata>>(
  BudgetMetadataNotifier.new,
);

class BudgetMetadataNotifier extends Notifier<Map<int, BudgetMetadata>> {
  @override
  Map<int, BudgetMetadata> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final result = <int, BudgetMetadata>{};
    for (final key in prefs.getKeys()) {
      if (!key.startsWith(_kBudgetMetadataPrefix)) continue;
      final idStr = key.substring(_kBudgetMetadataPrefix.length);
      final categoryId = int.tryParse(idStr);
      final raw = prefs.getString(key);
      if (categoryId == null || raw == null || raw.isEmpty) continue;
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        final meta = BudgetMetadata.fromJson(decoded);
        if (meta != null) {
          result[categoryId] = meta;
        }
      } catch (_) {
        // Ignore malformed legacy entry.
      }
    }
    return result;
  }

  Future<void> setMetadata(int categoryId, BudgetMetadata metadata) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(
      '$_kBudgetMetadataPrefix$categoryId',
      jsonEncode(metadata.toJson()),
    );
    state = {...state, categoryId: metadata};
  }

  Future<void> removeMetadata(int categoryId) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove('$_kBudgetMetadataPrefix$categoryId');
    final next = Map<int, BudgetMetadata>.from(state)..remove(categoryId);
    state = next;
  }
}
