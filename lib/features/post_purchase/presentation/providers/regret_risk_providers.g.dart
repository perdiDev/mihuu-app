// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'regret_risk_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Watches the last 180 days of transactions normalized to local midnight
/// so the family key stays stable across rebuilds.

@ProviderFor(regretRiskHistory)
final regretRiskHistoryProvider = RegretRiskHistoryProvider._();

/// Watches the last 180 days of transactions normalized to local midnight
/// so the family key stays stable across rebuilds.

final class RegretRiskHistoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TransactionEntity>>,
          AsyncValue<List<TransactionEntity>>,
          AsyncValue<List<TransactionEntity>>
        >
    with $Provider<AsyncValue<List<TransactionEntity>>> {
  /// Watches the last 180 days of transactions normalized to local midnight
  /// so the family key stays stable across rebuilds.
  RegretRiskHistoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'regretRiskHistoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$regretRiskHistoryHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<TransactionEntity>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<TransactionEntity>> create(Ref ref) {
    return regretRiskHistory(ref);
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

String _$regretRiskHistoryHash() => r'0cafe79e20d1e61b28d406d26aade3a95db33688';
