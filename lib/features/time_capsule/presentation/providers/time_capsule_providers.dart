import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../data/repositories/time_capsule_repository.dart';
import '../../domain/entities/time_capsule_entity.dart';

final timeCapsuleRepositoryProvider = Provider<TimeCapsuleRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return TimeCapsuleRepository(db);
});

final timeCapsulesProvider = StreamProvider<List<TimeCapsuleEntity>>((ref) {
  return ref.watch(timeCapsuleRepositoryProvider).watchAll();
});
