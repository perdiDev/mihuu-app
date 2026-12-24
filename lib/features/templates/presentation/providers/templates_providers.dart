import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../data/repositories/templates_repository.dart';
import '../../domain/entities/template_entity.dart';

final templatesRepositoryProvider = Provider<TemplatesRepository>((ref) {
  return TemplatesRepository(ref.watch(appDatabaseProvider));
});

final templatesListProvider =
    StreamProvider<List<TransactionTemplateEntity>>((ref) {
  return ref.watch(templatesRepositoryProvider).watchAll();
});
