// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(budgetRepository)
final budgetRepositoryProvider = BudgetRepositoryProvider._();

final class BudgetRepositoryProvider
    extends
        $FunctionalProvider<
          BudgetRepository,
          BudgetRepository,
          BudgetRepository
        >
    with $Provider<BudgetRepository> {
  BudgetRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'budgetRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$budgetRepositoryHash();

  @$internal
  @override
  $ProviderElement<BudgetRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BudgetRepository create(Ref ref) {
    return budgetRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BudgetRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BudgetRepository>(value),
    );
  }
}

String _$budgetRepositoryHash() => r'6f4c38274b3cfe06c875c1c039979d7c6b47ae60';

@ProviderFor(legacyBudgetPrefsMigrator)
final legacyBudgetPrefsMigratorProvider = LegacyBudgetPrefsMigratorProvider._();

final class LegacyBudgetPrefsMigratorProvider
    extends
        $FunctionalProvider<
          LegacyBudgetPrefsMigrator,
          LegacyBudgetPrefsMigrator,
          LegacyBudgetPrefsMigrator
        >
    with $Provider<LegacyBudgetPrefsMigrator> {
  LegacyBudgetPrefsMigratorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'legacyBudgetPrefsMigratorProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$legacyBudgetPrefsMigratorHash();

  @$internal
  @override
  $ProviderElement<LegacyBudgetPrefsMigrator> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LegacyBudgetPrefsMigrator create(Ref ref) {
    return legacyBudgetPrefsMigrator(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LegacyBudgetPrefsMigrator value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LegacyBudgetPrefsMigrator>(value),
    );
  }
}

String _$legacyBudgetPrefsMigratorHash() =>
    r'a4dd08ee745a4c505a1a500eedefa98323b6438b';

@ProviderFor(saveBudgetUseCase)
final saveBudgetUseCaseProvider = SaveBudgetUseCaseProvider._();

final class SaveBudgetUseCaseProvider
    extends
        $FunctionalProvider<
          SaveBudgetUseCase,
          SaveBudgetUseCase,
          SaveBudgetUseCase
        >
    with $Provider<SaveBudgetUseCase> {
  SaveBudgetUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'saveBudgetUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$saveBudgetUseCaseHash();

  @$internal
  @override
  $ProviderElement<SaveBudgetUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SaveBudgetUseCase create(Ref ref) {
    return saveBudgetUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SaveBudgetUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SaveBudgetUseCase>(value),
    );
  }
}

String _$saveBudgetUseCaseHash() => r'cf0b5dcf86ae96e4bc91a52568bf096f0fdd8186';

@ProviderFor(computeBudgetSummaryUseCase)
final computeBudgetSummaryUseCaseProvider =
    ComputeBudgetSummaryUseCaseProvider._();

final class ComputeBudgetSummaryUseCaseProvider
    extends
        $FunctionalProvider<
          ComputeBudgetSummaryUseCase,
          ComputeBudgetSummaryUseCase,
          ComputeBudgetSummaryUseCase
        >
    with $Provider<ComputeBudgetSummaryUseCase> {
  ComputeBudgetSummaryUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'computeBudgetSummaryUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$computeBudgetSummaryUseCaseHash();

  @$internal
  @override
  $ProviderElement<ComputeBudgetSummaryUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ComputeBudgetSummaryUseCase create(Ref ref) {
    return computeBudgetSummaryUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ComputeBudgetSummaryUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ComputeBudgetSummaryUseCase>(value),
    );
  }
}

String _$computeBudgetSummaryUseCaseHash() =>
    r'ce7fa1a5a1716b996e11914756d95949e8a84b8e';

@ProviderFor(computeAdaptiveBudgetRecommendationsUseCase)
final computeAdaptiveBudgetRecommendationsUseCaseProvider =
    ComputeAdaptiveBudgetRecommendationsUseCaseProvider._();

final class ComputeAdaptiveBudgetRecommendationsUseCaseProvider
    extends
        $FunctionalProvider<
          ComputeAdaptiveBudgetRecommendationsUseCase,
          ComputeAdaptiveBudgetRecommendationsUseCase,
          ComputeAdaptiveBudgetRecommendationsUseCase
        >
    with $Provider<ComputeAdaptiveBudgetRecommendationsUseCase> {
  ComputeAdaptiveBudgetRecommendationsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'computeAdaptiveBudgetRecommendationsUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() =>
      _$computeAdaptiveBudgetRecommendationsUseCaseHash();

  @$internal
  @override
  $ProviderElement<ComputeAdaptiveBudgetRecommendationsUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ComputeAdaptiveBudgetRecommendationsUseCase create(Ref ref) {
    return computeAdaptiveBudgetRecommendationsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(
    ComputeAdaptiveBudgetRecommendationsUseCase value,
  ) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<ComputeAdaptiveBudgetRecommendationsUseCase>(
            value,
          ),
    );
  }
}

String _$computeAdaptiveBudgetRecommendationsUseCaseHash() =>
    r'245105cc2407f60b83de34a6f035440e68540312';

@ProviderFor(adaptiveBudgetRecommendations)
final adaptiveBudgetRecommendationsProvider =
    AdaptiveBudgetRecommendationsProvider._();

final class AdaptiveBudgetRecommendationsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AdaptiveBudgetRecommendation>>,
          AsyncValue<List<AdaptiveBudgetRecommendation>>,
          AsyncValue<List<AdaptiveBudgetRecommendation>>
        >
    with $Provider<AsyncValue<List<AdaptiveBudgetRecommendation>>> {
  AdaptiveBudgetRecommendationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adaptiveBudgetRecommendationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adaptiveBudgetRecommendationsHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<AdaptiveBudgetRecommendation>>>
  $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  AsyncValue<List<AdaptiveBudgetRecommendation>> create(Ref ref) {
    return adaptiveBudgetRecommendations(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(
    AsyncValue<List<AdaptiveBudgetRecommendation>> value,
  ) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<AsyncValue<List<AdaptiveBudgetRecommendation>>>(
            value,
          ),
    );
  }
}

String _$adaptiveBudgetRecommendationsHash() =>
    r'218b981b6794dfbef34ec8213739467186ec06dc';

@ProviderFor(budgetAlertService)
final budgetAlertServiceProvider = BudgetAlertServiceProvider._();

final class BudgetAlertServiceProvider
    extends
        $FunctionalProvider<
          BudgetAlertService,
          BudgetAlertService,
          BudgetAlertService
        >
    with $Provider<BudgetAlertService> {
  BudgetAlertServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'budgetAlertServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$budgetAlertServiceHash();

  @$internal
  @override
  $ProviderElement<BudgetAlertService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  BudgetAlertService create(Ref ref) {
    return budgetAlertService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BudgetAlertService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BudgetAlertService>(value),
    );
  }
}

String _$budgetAlertServiceHash() =>
    r'a1f6200238aaedf4e9dbc4f246c10b67d4faa195';

@ProviderFor(allBudgets)
final allBudgetsProvider = AllBudgetsProvider._();

final class AllBudgetsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<BudgetEntity>>,
          List<BudgetEntity>,
          Stream<List<BudgetEntity>>
        >
    with
        $FutureModifier<List<BudgetEntity>>,
        $StreamProvider<List<BudgetEntity>> {
  AllBudgetsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'allBudgetsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$allBudgetsHash();

  @$internal
  @override
  $StreamProviderElement<List<BudgetEntity>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<BudgetEntity>> create(Ref ref) {
    return allBudgets(ref);
  }
}

String _$allBudgetsHash() => r'ed592007ce83858edacbc288b465f62979dd41c3';

@ProviderFor(budgetById)
final budgetByIdProvider = BudgetByIdFamily._();

final class BudgetByIdProvider
    extends
        $FunctionalProvider<
          AsyncValue<BudgetEntity?>,
          BudgetEntity?,
          Stream<BudgetEntity?>
        >
    with $FutureModifier<BudgetEntity?>, $StreamProvider<BudgetEntity?> {
  BudgetByIdProvider._({
    required BudgetByIdFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'budgetByIdProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$budgetByIdHash();

  @override
  String toString() {
    return r'budgetByIdProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<BudgetEntity?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<BudgetEntity?> create(Ref ref) {
    final argument = this.argument as int;
    return budgetById(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is BudgetByIdProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$budgetByIdHash() => r'221d101cacc9dba18b4f675b2c5182ef8c529404';

final class BudgetByIdFamily extends $Family
    with $FunctionalFamilyOverride<Stream<BudgetEntity?>, int> {
  BudgetByIdFamily._()
    : super(
        retry: null,
        name: r'budgetByIdProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  BudgetByIdProvider call(int budgetId) =>
      BudgetByIdProvider._(argument: budgetId, from: this);

  @override
  String toString() => r'budgetByIdProvider';
}

@ProviderFor(evaluatedBudgets)
final evaluatedBudgetsProvider = EvaluatedBudgetsProvider._();

final class EvaluatedBudgetsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<BudgetProgressItem>>,
          AsyncValue<List<BudgetProgressItem>>,
          AsyncValue<List<BudgetProgressItem>>
        >
    with $Provider<AsyncValue<List<BudgetProgressItem>>> {
  EvaluatedBudgetsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'evaluatedBudgetsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$evaluatedBudgetsHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<BudgetProgressItem>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<BudgetProgressItem>> create(Ref ref) {
    return evaluatedBudgets(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<BudgetProgressItem>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<AsyncValue<List<BudgetProgressItem>>>(value),
    );
  }
}

String _$evaluatedBudgetsHash() => r'64ee4136bb3210e45569a336dd31e72569a0a466';

@ProviderFor(budgetDetailProgress)
final budgetDetailProgressProvider = BudgetDetailProgressFamily._();

final class BudgetDetailProgressProvider
    extends
        $FunctionalProvider<
          AsyncValue<BudgetProgressItem?>,
          AsyncValue<BudgetProgressItem?>,
          AsyncValue<BudgetProgressItem?>
        >
    with $Provider<AsyncValue<BudgetProgressItem?>> {
  BudgetDetailProgressProvider._({
    required BudgetDetailProgressFamily super.from,
    required ({int budgetId, int periodOffset}) super.argument,
  }) : super(
         retry: null,
         name: r'budgetDetailProgressProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$budgetDetailProgressHash();

  @override
  String toString() {
    return r'budgetDetailProgressProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<BudgetProgressItem?>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<BudgetProgressItem?> create(Ref ref) {
    final argument = this.argument as ({int budgetId, int periodOffset});
    return budgetDetailProgress(
      ref,
      budgetId: argument.budgetId,
      periodOffset: argument.periodOffset,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<BudgetProgressItem?> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<BudgetProgressItem?>>(
        value,
      ),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BudgetDetailProgressProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$budgetDetailProgressHash() =>
    r'26af35a481669490efc3bb53c43b786a0497085c';

final class BudgetDetailProgressFamily extends $Family
    with
        $FunctionalFamilyOverride<
          AsyncValue<BudgetProgressItem?>,
          ({int budgetId, int periodOffset})
        > {
  BudgetDetailProgressFamily._()
    : super(
        retry: null,
        name: r'budgetDetailProgressProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  BudgetDetailProgressProvider call({
    required int budgetId,
    required int periodOffset,
  }) => BudgetDetailProgressProvider._(
    argument: (budgetId: budgetId, periodOffset: periodOffset),
    from: this,
  );

  @override
  String toString() => r'budgetDetailProgressProvider';
}

@ProviderFor(analyticsBudgetSummary)
final analyticsBudgetSummaryProvider = AnalyticsBudgetSummaryFamily._();

final class AnalyticsBudgetSummaryProvider
    extends
        $FunctionalProvider<
          AsyncValue<BudgetSummary>,
          AsyncValue<BudgetSummary>,
          AsyncValue<BudgetSummary>
        >
    with $Provider<AsyncValue<BudgetSummary>> {
  AnalyticsBudgetSummaryProvider._({
    required AnalyticsBudgetSummaryFamily super.from,
    required ({int year, int month}) super.argument,
  }) : super(
         retry: null,
         name: r'analyticsBudgetSummaryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$analyticsBudgetSummaryHash();

  @override
  String toString() {
    return r'analyticsBudgetSummaryProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<BudgetSummary>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<BudgetSummary> create(Ref ref) {
    final argument = this.argument as ({int year, int month});
    return analyticsBudgetSummary(
      ref,
      year: argument.year,
      month: argument.month,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<BudgetSummary> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<BudgetSummary>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AnalyticsBudgetSummaryProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$analyticsBudgetSummaryHash() =>
    r'4af4a2c7c6e0dcba8914ff42f4f8ef033ce6c815';

final class AnalyticsBudgetSummaryFamily extends $Family
    with
        $FunctionalFamilyOverride<
          AsyncValue<BudgetSummary>,
          ({int year, int month})
        > {
  AnalyticsBudgetSummaryFamily._()
    : super(
        retry: null,
        name: r'analyticsBudgetSummaryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  AnalyticsBudgetSummaryProvider call({
    required int year,
    required int month,
  }) => AnalyticsBudgetSummaryProvider._(
    argument: (year: year, month: month),
    from: this,
  );

  @override
  String toString() => r'analyticsBudgetSummaryProvider';
}
