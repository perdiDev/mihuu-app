import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme_provider.dart';
import '../../domain/entities/quick_draft_entity.dart';

class QuickInboxNotifier extends Notifier<List<QuickDraftEntity>> {
  static const _kStorageKey = 'mihuu_quick_inbox_drafts';

  @override
  List<QuickDraftEntity> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(_kStorageKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(QuickDraftEntity.fromJson)
          .where((e) => e.id.isNotEmpty)
          .toList(growable: false);
    } on Object catch (_) {
      return const [];
    }
  }

  Future<void> _persist(List<QuickDraftEntity> items) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(
      _kStorageKey,
      jsonEncode(items.map((e) => e.toJson()).toList(growable: false)),
    );
    state = items;
  }

  Future<QuickDraftEntity> addDraft({
    required int amount,
    String? note,
    String? imagePath,
  }) async {
    final now = DateTime.now().toUtc();
    final draft = QuickDraftEntity(
      id: '${now.microsecondsSinceEpoch}',
      amount: amount,
      createdAtUtc: now,
      note: note?.trim().isEmpty ?? true ? null : note!.trim(),
      imagePath: imagePath,
    );
    await _persist([draft, ...state]);
    return draft;
  }

  Future<void> restoreDraft(QuickDraftEntity draft) async {
    if (state.any((e) => e.id == draft.id)) return;
    final next = [draft, ...state]
      ..sort((a, b) => b.createdAtUtc.compareTo(a.createdAtUtc));
    await _persist(next);
  }

  Future<void> removeDraft(String id) async {
    await _persist(state.where((e) => e.id != id).toList(growable: false));
  }

  Future<void> clearAll() async {
    await _persist(const []);
  }
}

final quickInboxProvider =
    NotifierProvider<QuickInboxNotifier, List<QuickDraftEntity>>(
  QuickInboxNotifier.new,
);
