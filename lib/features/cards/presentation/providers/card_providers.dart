import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/database/app_database.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../data/datasources/card_local_datasource.dart';
import '../../data/datasources/transfer_favorite_local_datasource.dart';
import '../../data/repositories/card_repository_impl.dart';
import '../../domain/entities/card_entity.dart';
import '../../domain/entities/transfer_favorite_route.dart';
import '../../domain/repositories/card_repository.dart';
import '../../domain/usecases/compute_card_balances_usecase.dart';
import '../../domain/usecases/execute_wallet_transfer_usecase.dart';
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
ExecuteWalletTransferUseCase executeWalletTransferUseCase(Ref ref) {
  return ExecuteWalletTransferUseCase(
    ref.watch(transactionRepositoryProvider),
  );
}

@riverpod
class TransferFavoriteRoutes extends _$TransferFavoriteRoutes {
  static const _dataSource = TransferFavoriteLocalDataSource();

  @override
  Future<List<TransferFavoriteRoute>> build() {
    return _dataSource.loadRoutes();
  }

  Future<bool> toggleFavorite({
    required int fromCardId,
    required int toCardId,
    required int defaultAdminFee,
  }) async {
    final current = List<TransferFavoriteRoute>.of(
      state.value ?? const <TransferFavoriteRoute>[],
    );
    final routeId = '${fromCardId}_$toCardId';
    final existingIndex = current.indexWhere((r) => r.id == routeId);
    final bool saved;
    if (existingIndex >= 0) {
      current.removeAt(existingIndex);
      saved = false;
    } else {
      current.insert(
        0,
        TransferFavoriteRoute(
          id: routeId,
          fromCardId: fromCardId,
          toCardId: toCardId,
          defaultAdminFee: defaultAdminFee >= 0 ? defaultAdminFee : 0,
        ),
      );
      saved = true;
    }
    state = AsyncData(List.unmodifiable(current));
    await _dataSource.saveRoutes(current);
    return saved;
  }

  Future<void> removeFavorite(String routeId) async {
    final current = List<TransferFavoriteRoute>.of(
      state.value ?? const <TransferFavoriteRoute>[],
    )..removeWhere((r) => r.id == routeId);
    state = AsyncData(List.unmodifiable(current));
    await _dataSource.saveRoutes(current);
  }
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
