// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(computeDashboardSummaryUseCase)
final computeDashboardSummaryUseCaseProvider =
    ComputeDashboardSummaryUseCaseProvider._();

final class ComputeDashboardSummaryUseCaseProvider
    extends
        $FunctionalProvider<
          ComputeDashboardSummaryUseCase,
          ComputeDashboardSummaryUseCase,
          ComputeDashboardSummaryUseCase
        >
    with $Provider<ComputeDashboardSummaryUseCase> {
  ComputeDashboardSummaryUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'computeDashboardSummaryUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$computeDashboardSummaryUseCaseHash();

  @$internal
  @override
  $ProviderElement<ComputeDashboardSummaryUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ComputeDashboardSummaryUseCase create(Ref ref) {
    return computeDashboardSummaryUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ComputeDashboardSummaryUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ComputeDashboardSummaryUseCase>(
        value,
      ),
    );
  }
}

String _$computeDashboardSummaryUseCaseHash() =>
    r'b0db5dedcb4c80df3e44b6c873be2bea7702555b';

@ProviderFor(computeDashboardAnalyticsUseCase)
final computeDashboardAnalyticsUseCaseProvider =
    ComputeDashboardAnalyticsUseCaseProvider._();

final class ComputeDashboardAnalyticsUseCaseProvider
    extends
        $FunctionalProvider<
          ComputeDashboardAnalyticsUseCase,
          ComputeDashboardAnalyticsUseCase,
          ComputeDashboardAnalyticsUseCase
        >
    with $Provider<ComputeDashboardAnalyticsUseCase> {
  ComputeDashboardAnalyticsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'computeDashboardAnalyticsUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$computeDashboardAnalyticsUseCaseHash();

  @$internal
  @override
  $ProviderElement<ComputeDashboardAnalyticsUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ComputeDashboardAnalyticsUseCase create(Ref ref) {
    return computeDashboardAnalyticsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ComputeDashboardAnalyticsUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ComputeDashboardAnalyticsUseCase>(
        value,
      ),
    );
  }
}

String _$computeDashboardAnalyticsUseCaseHash() =>
    r'7171b880bcef9aeeec2574d0816a45ef882f92ff';

@ProviderFor(SelectedDashboardCard)
final selectedDashboardCardProvider = SelectedDashboardCardProvider._();

final class SelectedDashboardCardProvider
    extends $NotifierProvider<SelectedDashboardCard, int?> {
  SelectedDashboardCardProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedDashboardCardProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedDashboardCardHash();

  @$internal
  @override
  SelectedDashboardCard create() => SelectedDashboardCard();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int?>(value),
    );
  }
}

String _$selectedDashboardCardHash() =>
    r'fb74582a0c5da13df32b15f86a3395cc1b65b44a';

abstract class _$SelectedDashboardCard extends $Notifier<int?> {
  int? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int?, int?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int?, int?>,
              int?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(SelectedAnalyticsCard)
final selectedAnalyticsCardProvider = SelectedAnalyticsCardProvider._();

final class SelectedAnalyticsCardProvider
    extends $NotifierProvider<SelectedAnalyticsCard, int?> {
  SelectedAnalyticsCardProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedAnalyticsCardProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedAnalyticsCardHash();

  @$internal
  @override
  SelectedAnalyticsCard create() => SelectedAnalyticsCard();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int?>(value),
    );
  }
}

String _$selectedAnalyticsCardHash() =>
    r'86b4f6132fb1a5656ed11604430542e874ad48dd';

abstract class _$SelectedAnalyticsCard extends $Notifier<int?> {
  int? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int?, int?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int?, int?>,
              int?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(AnalyticsPeriodFilter)
final analyticsPeriodFilterProvider = AnalyticsPeriodFilterProvider._();

final class AnalyticsPeriodFilterProvider
    extends $NotifierProvider<AnalyticsPeriodFilter, AnalyticsPeriod> {
  AnalyticsPeriodFilterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'analyticsPeriodFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$analyticsPeriodFilterHash();

  @$internal
  @override
  AnalyticsPeriodFilter create() => AnalyticsPeriodFilter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AnalyticsPeriod value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AnalyticsPeriod>(value),
    );
  }
}

String _$analyticsPeriodFilterHash() =>
    r'77cd807cbddcd2639fc5add800607e188b7f5d81';

abstract class _$AnalyticsPeriodFilter extends $Notifier<AnalyticsPeriod> {
  AnalyticsPeriod build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AnalyticsPeriod, AnalyticsPeriod>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AnalyticsPeriod, AnalyticsPeriod>,
              AnalyticsPeriod,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(currentMonthDashboardSummary)
final currentMonthDashboardSummaryProvider =
    CurrentMonthDashboardSummaryProvider._();

final class CurrentMonthDashboardSummaryProvider
    extends
        $FunctionalProvider<
          AsyncValue<DashboardSummary>,
          AsyncValue<DashboardSummary>,
          AsyncValue<DashboardSummary>
        >
    with $Provider<AsyncValue<DashboardSummary>> {
  CurrentMonthDashboardSummaryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentMonthDashboardSummaryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentMonthDashboardSummaryHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<DashboardSummary>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<DashboardSummary> create(Ref ref) {
    return currentMonthDashboardSummary(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<DashboardSummary> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<DashboardSummary>>(value),
    );
  }
}

String _$currentMonthDashboardSummaryHash() =>
    r'571c098391a6992fc1017ee8973085ade84dae78';

@ProviderFor(monthlyDashboardAnalytics)
final monthlyDashboardAnalyticsProvider = MonthlyDashboardAnalyticsFamily._();

final class MonthlyDashboardAnalyticsProvider
    extends
        $FunctionalProvider<
          AsyncValue<DashboardAnalytics>,
          AsyncValue<DashboardAnalytics>,
          AsyncValue<DashboardAnalytics>
        >
    with $Provider<AsyncValue<DashboardAnalytics>> {
  MonthlyDashboardAnalyticsProvider._({
    required MonthlyDashboardAnalyticsFamily super.from,
    required ({int year, int month}) super.argument,
  }) : super(
         retry: null,
         name: r'monthlyDashboardAnalyticsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$monthlyDashboardAnalyticsHash();

  @override
  String toString() {
    return r'monthlyDashboardAnalyticsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<DashboardAnalytics>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<DashboardAnalytics> create(Ref ref) {
    final argument = this.argument as ({int year, int month});
    return monthlyDashboardAnalytics(
      ref,
      year: argument.year,
      month: argument.month,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<DashboardAnalytics> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<DashboardAnalytics>>(
        value,
      ),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is MonthlyDashboardAnalyticsProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$monthlyDashboardAnalyticsHash() =>
    r'e90facfe9f1b1fbfc59fcb700d8eac39c4d7f543';

final class MonthlyDashboardAnalyticsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          AsyncValue<DashboardAnalytics>,
          ({int year, int month})
        > {
  MonthlyDashboardAnalyticsFamily._()
    : super(
        retry: null,
        name: r'monthlyDashboardAnalyticsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MonthlyDashboardAnalyticsProvider call({
    required int year,
    required int month,
  }) => MonthlyDashboardAnalyticsProvider._(
    argument: (year: year, month: month),
    from: this,
  );

  @override
  String toString() => r'monthlyDashboardAnalyticsProvider';
}

@ProviderFor(dashboardFilteredTransactions)
final dashboardFilteredTransactionsProvider =
    DashboardFilteredTransactionsProvider._();

final class DashboardFilteredTransactionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TransactionEntity>>,
          AsyncValue<List<TransactionEntity>>,
          AsyncValue<List<TransactionEntity>>
        >
    with $Provider<AsyncValue<List<TransactionEntity>>> {
  DashboardFilteredTransactionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dashboardFilteredTransactionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dashboardFilteredTransactionsHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<TransactionEntity>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<TransactionEntity>> create(Ref ref) {
    return dashboardFilteredTransactions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<TransactionEntity>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<TransactionEntity>>>(
        value,
      ),
    );
  }
}

String _$dashboardFilteredTransactionsHash() =>
    r'712a9614e4de5cf8a2c8e446e914c89925f68690';

@ProviderFor(dashboardFilteredAnalytics)
final dashboardFilteredAnalyticsProvider =
    DashboardFilteredAnalyticsProvider._();

final class DashboardFilteredAnalyticsProvider
    extends
        $FunctionalProvider<
          AsyncValue<DashboardAnalytics>,
          AsyncValue<DashboardAnalytics>,
          AsyncValue<DashboardAnalytics>
        >
    with $Provider<AsyncValue<DashboardAnalytics>> {
  DashboardFilteredAnalyticsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dashboardFilteredAnalyticsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dashboardFilteredAnalyticsHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<DashboardAnalytics>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<DashboardAnalytics> create(Ref ref) {
    return dashboardFilteredAnalytics(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<DashboardAnalytics> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<DashboardAnalytics>>(
        value,
      ),
    );
  }
}

String _$dashboardFilteredAnalyticsHash() =>
    r'0f696d790973fbd3bea6ae938707a5ff3bc995ed';
