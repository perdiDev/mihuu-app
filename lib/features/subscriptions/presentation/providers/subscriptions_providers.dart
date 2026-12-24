import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../data/repositories/subscriptions_repository.dart';
import '../../domain/entities/subscription_entity.dart';

final subscriptionsRepositoryProvider = Provider<SubscriptionsRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return SubscriptionsRepository(db);
});

final subscriptionsProvider = StreamProvider<List<SubscriptionEntity>>((ref) {
  return ref.watch(subscriptionsRepositoryProvider).watchAll();
});

final endingSoonTrialsProvider = Provider<List<SubscriptionEntity>>((ref) {
  final asyncSubs = ref.watch(subscriptionsProvider);
  final now = DateTime.now();
  return asyncSubs.maybeWhen(
    data: (items) => items.where((s) => s.isTrialEndingSoon(now)).toList(),
    orElse: () => const [],
  );
});
