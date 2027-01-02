import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme_provider.dart';

class ClaimedVouchersNotifier extends Notifier<Map<String, DateTime>> {
  static const _kStorageKey = 'mihuu_claimed_vouchers';

  @override
  Map<String, DateTime> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(_kStorageKey);
    if (raw == null || raw.isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return const {};
      final map = <String, DateTime>{};
      for (final entry in decoded.entries) {
        final rawVal = entry.value;
        if (rawVal is! String) continue;
        final parsed = DateTime.tryParse(rawVal);
        if (parsed != null) {
          map[entry.key] = parsed.toUtc();
        }
      }
      return map;
    } on Object {
      return const {};
    }
  }

  Future<void> claim(String voucherId) async {
    final now = DateTime.now().toUtc();
    final updated = Map<String, DateTime>.from(state)..[voucherId] = now;
    state = updated;
    final prefs = ref.read(sharedPreferencesProvider);
    final encoded = jsonEncode(
      updated.map((k, v) => MapEntry(k, v.toIso8601String())),
    );
    await prefs.setString(_kStorageKey, encoded);
  }
}

final claimedVouchersProvider =
    NotifierProvider<ClaimedVouchersNotifier, Map<String, DateTime>>(
  ClaimedVouchersNotifier.new,
);
