// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'card_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(cardRepository)
final cardRepositoryProvider = CardRepositoryProvider._();

final class CardRepositoryProvider
    extends $FunctionalProvider<CardRepository, CardRepository, CardRepository>
    with $Provider<CardRepository> {
  CardRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cardRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cardRepositoryHash();

  @$internal
  @override
  $ProviderElement<CardRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CardRepository create(Ref ref) {
    return cardRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CardRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CardRepository>(value),
    );
  }
}

String _$cardRepositoryHash() => r'f8e5fa9e009a624dfc4f0e214ed20d4d964239d3';

@ProviderFor(computeCardBalancesUseCase)
final computeCardBalancesUseCaseProvider =
    ComputeCardBalancesUseCaseProvider._();

final class ComputeCardBalancesUseCaseProvider
    extends
        $FunctionalProvider<
          ComputeCardBalancesUseCase,
          ComputeCardBalancesUseCase,
          ComputeCardBalancesUseCase
        >
    with $Provider<ComputeCardBalancesUseCase> {
  ComputeCardBalancesUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'computeCardBalancesUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$computeCardBalancesUseCaseHash();

  @$internal
  @override
  $ProviderElement<ComputeCardBalancesUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ComputeCardBalancesUseCase create(Ref ref) {
    return computeCardBalancesUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ComputeCardBalancesUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ComputeCardBalancesUseCase>(value),
    );
  }
}

String _$computeCardBalancesUseCaseHash() =>
    r'f97cca4900447ed3e0861fd9e122a438ed0154c8';

@ProviderFor(saveCardUseCase)
final saveCardUseCaseProvider = SaveCardUseCaseProvider._();

final class SaveCardUseCaseProvider
    extends
        $FunctionalProvider<SaveCardUseCase, SaveCardUseCase, SaveCardUseCase>
    with $Provider<SaveCardUseCase> {
  SaveCardUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'saveCardUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$saveCardUseCaseHash();

  @$internal
  @override
  $ProviderElement<SaveCardUseCase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SaveCardUseCase create(Ref ref) {
    return saveCardUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SaveCardUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SaveCardUseCase>(value),
    );
  }
}

String _$saveCardUseCaseHash() => r'5cf3f930862fb81d15c1dfa1a7fc122a5c3ecbbc';

@ProviderFor(executeWalletTransferUseCase)
final executeWalletTransferUseCaseProvider =
    ExecuteWalletTransferUseCaseProvider._();

final class ExecuteWalletTransferUseCaseProvider
    extends
        $FunctionalProvider<
          ExecuteWalletTransferUseCase,
          ExecuteWalletTransferUseCase,
          ExecuteWalletTransferUseCase
        >
    with $Provider<ExecuteWalletTransferUseCase> {
  ExecuteWalletTransferUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'executeWalletTransferUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$executeWalletTransferUseCaseHash();

  @$internal
  @override
  $ProviderElement<ExecuteWalletTransferUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ExecuteWalletTransferUseCase create(Ref ref) {
    return executeWalletTransferUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ExecuteWalletTransferUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ExecuteWalletTransferUseCase>(value),
    );
  }
}

String _$executeWalletTransferUseCaseHash() =>
    r'f80685a5af30ec4db1904a13f26a04f3f9eb1761';

@ProviderFor(TransferFavoriteRoutes)
final transferFavoriteRoutesProvider = TransferFavoriteRoutesProvider._();

final class TransferFavoriteRoutesProvider
    extends
        $AsyncNotifierProvider<
          TransferFavoriteRoutes,
          List<TransferFavoriteRoute>
        > {
  TransferFavoriteRoutesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'transferFavoriteRoutesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$transferFavoriteRoutesHash();

  @$internal
  @override
  TransferFavoriteRoutes create() => TransferFavoriteRoutes();
}

String _$transferFavoriteRoutesHash() =>
    r'ff2563018f26788546cee297feb7df9c8c6edd43';

abstract class _$TransferFavoriteRoutes
    extends $AsyncNotifier<List<TransferFavoriteRoute>> {
  FutureOr<List<TransferFavoriteRoute>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<List<TransferFavoriteRoute>>,
              List<TransferFavoriteRoute>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<List<TransferFavoriteRoute>>,
                List<TransferFavoriteRoute>
              >,
              AsyncValue<List<TransferFavoriteRoute>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(cardsList)
final cardsListProvider = CardsListProvider._();

final class CardsListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CardEntity>>,
          List<CardEntity>,
          Stream<List<CardEntity>>
        >
    with $FutureModifier<List<CardEntity>>, $StreamProvider<List<CardEntity>> {
  CardsListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cardsListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cardsListHash();

  @$internal
  @override
  $StreamProviderElement<List<CardEntity>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<CardEntity>> create(Ref ref) {
    return cardsList(ref);
  }
}

String _$cardsListHash() => r'5270ab5d7f9be89c3ba90ccffa34918ed269442c';

@ProviderFor(cardTransactionTotals)
final cardTransactionTotalsProvider = CardTransactionTotalsProvider._();

final class CardTransactionTotalsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CardTransactionTotals>>,
          List<CardTransactionTotals>,
          Stream<List<CardTransactionTotals>>
        >
    with
        $FutureModifier<List<CardTransactionTotals>>,
        $StreamProvider<List<CardTransactionTotals>> {
  CardTransactionTotalsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cardTransactionTotalsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cardTransactionTotalsHash();

  @$internal
  @override
  $StreamProviderElement<List<CardTransactionTotals>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<CardTransactionTotals>> create(Ref ref) {
    return cardTransactionTotals(ref);
  }
}

String _$cardTransactionTotalsHash() =>
    r'3e8bdf8b6b513f230f13a5691f59c4069ae2f3e7';

@ProviderFor(cardBalanceSummaries)
final cardBalanceSummariesProvider = CardBalanceSummariesProvider._();

final class CardBalanceSummariesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CardBalanceSummary>>,
          AsyncValue<List<CardBalanceSummary>>,
          AsyncValue<List<CardBalanceSummary>>
        >
    with $Provider<AsyncValue<List<CardBalanceSummary>>> {
  CardBalanceSummariesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cardBalanceSummariesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cardBalanceSummariesHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<CardBalanceSummary>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<CardBalanceSummary>> create(Ref ref) {
    return cardBalanceSummaries(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<CardBalanceSummary>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<AsyncValue<List<CardBalanceSummary>>>(value),
    );
  }
}

String _$cardBalanceSummariesHash() =>
    r'935e409d24614f27c6976b37c2f0f4f8d7984293';
