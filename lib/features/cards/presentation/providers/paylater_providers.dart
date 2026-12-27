import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../data/datasources/paylater_local_datasource.dart';
import '../../data/repositories/paylater_repository_impl.dart';
import '../../domain/entities/paylater_entities.dart';
import '../../domain/repositories/paylater_repository.dart';
import '../../domain/usecases/paylater_billing_calculator.dart';
import 'card_providers.dart';

final paylaterLocalDataSourceProvider = Provider<PaylaterLocalDataSource>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return PaylaterLocalDataSource(db);
});

final paylaterRepositoryProvider = Provider<PaylaterRepository>((ref) {
  return PaylaterRepositoryImpl(ref.watch(paylaterLocalDataSourceProvider));
});

final paylaterEntriesStreamProvider =
    StreamProvider<List<PaylaterEntryEntity>>((ref) {
  return ref.watch(paylaterRepositoryProvider).watchAllActiveEntries();
});

final paylaterPaymentsStreamProvider =
    StreamProvider<List<PaylaterPaymentEntity>>((ref) {
  return ref.watch(paylaterRepositoryProvider).watchAllActivePayments();
});

final paylaterAccountSummariesProvider =
    Provider<List<PaylaterAccountSummary>>((ref) {
  final cards = ref.watch(cardsListProvider).value ?? const [];
  final entries = ref.watch(paylaterEntriesStreamProvider).value ?? const [];
  final payments = ref.watch(paylaterPaymentsStreamProvider).value ?? const [];

  final paylaterCards = cards.where((c) => c.isPaylater).toList();
  if (paylaterCards.isEmpty) return const [];

  final entriesByCard = <int, List<PaylaterEntryEntity>>{};
  for (final e in entries) {
    entriesByCard.putIfAbsent(e.cardId, () => []).add(e);
  }
  final paymentsByCard = <int, List<PaylaterPaymentEntity>>{};
  for (final p in payments) {
    paymentsByCard.putIfAbsent(p.cardId, () => []).add(p);
  }

  return paylaterCards
      .map(
        (card) => PaylaterBillingCalculator.buildAccountSummary(
          card: card,
          entries: entriesByCard[card.id] ?? const [],
          payments: paymentsByCard[card.id] ?? const [],
        ),
      )
      .toList();
});

final paylaterAccountByCardIdProvider =
    Provider.family<PaylaterAccountSummary?, int>((ref, cardId) {
  final summaries = ref.watch(paylaterAccountSummariesProvider);
  for (final s in summaries) {
    if (s.cardId == cardId) return s;
  }
  return null;
});

final totalPaylaterUsedLimitProvider = Provider<int>((ref) {
  final summaries = ref.watch(paylaterAccountSummariesProvider);
  var total = 0;
  for (final s in summaries) {
    total += s.usedLimit;
  }
  return total;
});
