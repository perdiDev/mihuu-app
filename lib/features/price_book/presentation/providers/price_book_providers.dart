import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../data/repositories/price_book_repository.dart';
import '../../domain/entities/price_book_entry_entity.dart';

final priceBookRepositoryProvider = Provider<PriceBookRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return PriceBookRepository(db);
});

final priceBookEntriesProvider = StreamProvider<List<PriceBookEntryEntity>>((ref) {
  return ref.watch(priceBookRepositoryProvider).watchAll();
});
