import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/transfer_favorite_route.dart';

class TransferFavoriteLocalDataSource {
  const TransferFavoriteLocalDataSource();

  static const _storageKey = 'mihuu_transfer_favorite_routes_v1';

  Future<List<TransferFavoriteRoute>> loadRoutes() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .map(TransferFavoriteRoute.fromJson)
          .whereType<TransferFavoriteRoute>()
          .toList(growable: false);
    } on FormatException {
      return const [];
    }
  }

  Future<void> saveRoutes(List<TransferFavoriteRoute> routes) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(routes.map((r) => r.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }
}
