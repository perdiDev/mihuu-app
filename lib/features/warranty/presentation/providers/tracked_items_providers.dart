import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../data/repositories/tracked_items_repository.dart';
import '../../domain/entities/tracked_item_entity.dart';

final trackedItemsRepositoryProvider = Provider<TrackedItemsRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return TrackedItemsRepository(db);
});

final trackedItemsProvider = StreamProvider<List<TrackedItemEntity>>((ref) {
  return ref.watch(trackedItemsRepositoryProvider).watchAll();
});
