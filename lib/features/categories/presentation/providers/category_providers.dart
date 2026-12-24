import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/database/app_database.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../data/datasources/category_local_datasource.dart';
import '../../data/repositories/category_repository_impl.dart';
import '../../domain/repositories/category_repository.dart';

part 'category_providers.g.dart';

@riverpod
CategoryRepository categoryRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  return CategoryRepositoryImpl(CategoryLocalDataSource(db));
}

@riverpod
Stream<List<CategoryEntity>> managedCategoriesByType(
  Ref ref,
  TransactionKind type,
) {
  final repository = ref.watch(categoryRepositoryProvider);
  return repository.watchByType(type);
}
