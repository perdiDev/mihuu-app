import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../data/repositories/cooling_off_repository.dart';
import '../../domain/entities/cooling_off_item.dart';

final coolingOffRepositoryProvider = Provider<CoolingOffRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return CoolingOffRepository(db);
});

final coolingOffItemsProvider =
    StreamProvider<List<CoolingOffItemEntity>>((ref) {
  return ref.watch(coolingOffRepositoryProvider).watchAll();
});

final coolingOffSavedTotalProvider = Provider<int>((ref) {
  final items = ref.watch(coolingOffItemsProvider).value ?? const [];
  var total = 0;
  for (final item in items) {
    if (item.status == CoolingOffStatus.resisted) {
      total += item.price;
    }
  }
  return total;
});
