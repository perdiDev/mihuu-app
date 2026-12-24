import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../data/repositories/arisan_repository.dart';
import '../../domain/entities/arisan_group_entity.dart';

final arisanRepositoryProvider = Provider<ArisanRepository>((ref) {
  return ArisanRepository(ref.watch(appDatabaseProvider));
});

final arisanGroupsProvider = StreamProvider<List<ArisanGroupEntity>>((ref) {
  return ref.watch(arisanRepositoryProvider).watchGroups();
});
