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

@ProviderFor(monthlyBudgets)
final monthlyBudgetsProvider = MonthlyBudgetsFamily._();

final class MonthlyBudgetsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<BudgetEntity>>,
          List<BudgetEntity>,
          Stream<List<BudgetEntity>>
        >
    with
        $FutureModifier<List<BudgetEntity>>,
        $StreamProvider<List<BudgetEntity>> {
  MonthlyBudgetsProvider._({
    required MonthlyBudgetsFamily super.from,
    required ({int year, int month}) super.argument,
  }) : super(
         retry: null,
         name: r'monthlyBudgetsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$monthlyBudgetsHash();

  @override
  String toString() {
    return r'monthlyBudgetsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<BudgetEntity>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<BudgetEntity>> create(Ref ref) {
    final argument = this.argument as ({int year, int month});
    return monthlyBudgets(ref, year: argument.year, month: argument.month);
  }

  @override
  bool operator ==(Object other) {
    return other is MonthlyBudgetsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$monthlyBudgetsHash() => r'266fe6f3a40aa2c8a3ceafb898496167a88dffbf';

final class MonthlyBudgetsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<BudgetEntity>>,
          ({int year, int month})
        > {
  MonthlyBudgetsFamily._()
    : super(
        retry: null,
        name: r'monthlyBudgetsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MonthlyBudgetsProvider call({required int year, required int month}) =>
      MonthlyBudgetsProvider._(
        argument: (year: year, month: month),
        from: this,
      );

  @override
  String toString() => r'monthlyBudgetsProvider';
}

@ProviderFor(monthlyBudgetSummary)
final monthlyBudgetSummaryProvider = MonthlyBudgetSummaryFamily._();

final class MonthlyBudgetSummaryProvider
    extends
        $FunctionalProvider<
          AsyncValue<BudgetSummary>,
          AsyncValue<BudgetSummary>,
          AsyncValue<BudgetSummary>
        >
    with $Provider<AsyncValue<BudgetSummary>> {
  MonthlyBudgetSummaryProvider._({
    required MonthlyBudgetSummaryFamily super.from,
    required ({int year, int month}) super.argument,
  }) : super(
         retry: null,
         name: r'monthlyBudgetSummaryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$monthlyBudgetSummaryHash();

  @override
  String toString() {
    return r'monthlyBudgetSummaryProvider'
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
    return monthlyBudgetSummary(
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
    return other is MonthlyBudgetSummaryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$monthlyBudgetSummaryHash() =>
    r'17b2bba0c9bd79a3b29d7188102cf93c27f733fd';

final class MonthlyBudgetSummaryFamily extends $Family
    with
        $FunctionalFamilyOverride<
          AsyncValue<BudgetSummary>,
          ({int year, int month})
        > {
  MonthlyBudgetSummaryFamily._()
    : super(
        retry: null,
        name: r'monthlyBudgetSummaryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MonthlyBudgetSummaryProvider call({required int year, required int month}) =>
      MonthlyBudgetSummaryProvider._(
        argument: (year: year, month: month),
        from: this,
      );

  @override
  String toString() => r'monthlyBudgetSummaryProvider';
}
