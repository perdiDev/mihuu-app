import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../data/repositories/shopping_list_repository.dart';
import '../../domain/entities/shopping_item_entity.dart';

final shoppingListRepositoryProvider = Provider<ShoppingListRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return ShoppingListRepository(db);
});

final shoppingItemsProvider = StreamProvider<List<ShoppingItemEntity>>((ref) {
  return ref.watch(shoppingListRepositoryProvider).watchAll();
});
