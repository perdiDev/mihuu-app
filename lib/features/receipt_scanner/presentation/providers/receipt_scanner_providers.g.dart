// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'receipt_scanner_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(receiptParser)
final receiptParserProvider = ReceiptParserProvider._();

final class ReceiptParserProvider
    extends $FunctionalProvider<ReceiptParser, ReceiptParser, ReceiptParser>
    with $Provider<ReceiptParser> {
  ReceiptParserProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'receiptParserProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$receiptParserHash();

  @$internal
  @override
  $ProviderElement<ReceiptParser> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ReceiptParser create(Ref ref) {
    return receiptParser(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReceiptParser value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReceiptParser>(value),
    );
  }
}

String _$receiptParserHash() => r'8526a0953c6fbda43d80ef625caad4adf7ef94a3';

@ProviderFor(receiptScannerDatasource)
final receiptScannerDatasourceProvider = ReceiptScannerDatasourceProvider._();

final class ReceiptScannerDatasourceProvider
    extends
        $FunctionalProvider<
          ReceiptScannerDatasource,
          ReceiptScannerDatasource,
          ReceiptScannerDatasource
        >
    with $Provider<ReceiptScannerDatasource> {
  ReceiptScannerDatasourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'receiptScannerDatasourceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$receiptScannerDatasourceHash();

  @$internal
  @override
  $ProviderElement<ReceiptScannerDatasource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ReceiptScannerDatasource create(Ref ref) {
    return receiptScannerDatasource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReceiptScannerDatasource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReceiptScannerDatasource>(value),
    );
  }
}

String _$receiptScannerDatasourceHash() =>
    r'ce11525593779948eca726675b314bad3b3412b2';

@ProviderFor(receiptScannerRepository)
final receiptScannerRepositoryProvider = ReceiptScannerRepositoryProvider._();

final class ReceiptScannerRepositoryProvider
    extends
        $FunctionalProvider<
          ReceiptScannerRepository,
          ReceiptScannerRepository,
          ReceiptScannerRepository
        >
    with $Provider<ReceiptScannerRepository> {
  ReceiptScannerRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'receiptScannerRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$receiptScannerRepositoryHash();

  @$internal
  @override
  $ProviderElement<ReceiptScannerRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ReceiptScannerRepository create(Ref ref) {
    return receiptScannerRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReceiptScannerRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReceiptScannerRepository>(value),
    );
  }
}

String _$receiptScannerRepositoryHash() =>
    r'6c4d8e8e45f08ff0f2c0a33190b7b3b7b1afbd6b';
