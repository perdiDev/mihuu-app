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
