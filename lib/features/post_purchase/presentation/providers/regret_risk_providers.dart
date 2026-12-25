import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../transactions/domain/entities/transaction_entity.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';

part 'regret_risk_providers.g.dart';

/// Watches the last 180 days of transactions normalized to local midnight
/// so the family key stays stable across rebuilds.
@riverpod
AsyncValue<List<TransactionEntity>> regretRiskHistory(Ref ref) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final start = DateTime(today.year, today.month, today.day - 180);
  final end = DateTime(today.year, today.month, today.day + 1);
  return ref.watch(transactionsInRangeProvider(start: start, end: end));
}
