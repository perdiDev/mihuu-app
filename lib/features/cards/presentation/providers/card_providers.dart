import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/database/app_database.dart';
import '../../data/datasources/card_local_datasource.dart';
import '../../data/repositories/card_repository_impl.dart';
import '../../domain/entities/card_entity.dart';
import '../../domain/repositories/card_repository.dart';
import '../../domain/usecases/compute_card_balances_usecase.dart';
import '../../domain/usecases/save_card_usecase.dart';

part 'card_providers.g.dart';

@riverpod
CardRepository cardRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  return CardRepositoryImpl(CardLocalDataSource(db));
}

@riverpod
ComputeCardBalancesUseCase computeCardBalancesUseCase(Ref ref) {
  return const ComputeCardBalancesUseCase();
}

@riverpod
SaveCardUseCase saveCardUseCase(Ref ref) {
  return SaveCardUseCase(ref.watch(cardRepositoryProvider));
}

@riverpod
Stream<List<CardEntity>> cardsList(Ref ref) {
  return ref.watch(cardRepositoryProvider).watchCards();
}

@riverpod
Stream<List<CardTransactionTotals>> cardTransactionTotals(Ref ref) {
  return ref.watch(cardRepositoryProvider).watchCardTransactionTotals();
}

@riverpod
AsyncValue<List<CardBalanceSummary>> cardBalanceSummaries(Ref ref) {
  final cardsAsync = ref.watch(cardsListProvider);
  final totalsAsync = ref.watch(cardTransactionTotalsProvider);
  final compute = ref.watch(computeCardBalancesUseCaseProvider);

  return cardsAsync.whenData(
    (cards) => compute(
      cards: cards,
      totals: totalsAsync.value ?? const [],
    ),
  );
}
