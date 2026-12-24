import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../data/repositories/special_dates_repository.dart';
import '../../domain/entities/special_date_entity.dart';

final specialDatesRepositoryProvider = Provider<SpecialDatesRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return SpecialDatesRepository(db);
});

final specialDatesProvider = StreamProvider<List<SpecialDateEntity>>((ref) {
  return ref.watch(specialDatesRepositoryProvider).watchAll();
});

final todaySpecialDatesProvider = Provider<List<SpecialDateEntity>>((ref) {
  final asyncDates = ref.watch(specialDatesProvider);
  final now = DateTime.now();
  return asyncDates.maybeWhen(
    data: (items) => items.where((d) => d.matchesDate(now)).toList(),
    orElse: () => const [],
  );
});
