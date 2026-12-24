// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(transactionRepository)
final transactionRepositoryProvider = TransactionRepositoryProvider._();

final class TransactionRepositoryProvider
    extends
        $FunctionalProvider<
          TransactionRepository,
          TransactionRepository,
          TransactionRepository
        >
    with $Provider<TransactionRepository> {
  TransactionRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'transactionRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$transactionRepositoryHash();

  @$internal
  @override
  $ProviderElement<TransactionRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TransactionRepository create(Ref ref) {
    return transactionRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TransactionRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TransactionRepository>(value),
    );
  }
}

String _$transactionRepositoryHash() =>
    r'64a4c540cf321bf02b5084b7e6b47e4c0b202820';

@ProviderFor(transactionImageDataSource)
final transactionImageDataSourceProvider =
    TransactionImageDataSourceProvider._();

final class TransactionImageDataSourceProvider
    extends
        $FunctionalProvider<
          TransactionImageDataSource,
          TransactionImageDataSource,
          TransactionImageDataSource
        >
    with $Provider<TransactionImageDataSource> {
  TransactionImageDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'transactionImageDataSourceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$transactionImageDataSourceHash();

  @$internal
  @override
  $ProviderElement<TransactionImageDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TransactionImageDataSource create(Ref ref) {
    return transactionImageDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TransactionImageDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TransactionImageDataSource>(value),
    );
  }
}

String _$transactionImageDataSourceHash() =>
    r'd1a791815a0c81a3115fae68a57becc6655e1c73';

@ProviderFor(saveTransactionUseCase)
final saveTransactionUseCaseProvider = SaveTransactionUseCaseProvider._();

final class SaveTransactionUseCaseProvider
    extends
        $FunctionalProvider<
          SaveTransactionUseCase,
          SaveTransactionUseCase,
          SaveTransactionUseCase
        >
    with $Provider<SaveTransactionUseCase> {
  SaveTransactionUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'saveTransactionUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$saveTransactionUseCaseHash();

  @$internal
  @override
  $ProviderElement<SaveTransactionUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SaveTransactionUseCase create(Ref ref) {
    return saveTransactionUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SaveTransactionUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SaveTransactionUseCase>(value),
    );
  }
}

String _$saveTransactionUseCaseHash() =>
    r'0d02ed474e89ba13f7a20e193b4536517d20ca72';

@ProviderFor(SelectedMonth)
final selectedMonthProvider = SelectedMonthProvider._();

final class SelectedMonthProvider
    extends $NotifierProvider<SelectedMonth, DateTime> {
  SelectedMonthProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedMonthProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedMonthHash();

  @$internal
  @override
  SelectedMonth create() => SelectedMonth();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime>(value),
    );
  }
}

String _$selectedMonthHash() => r'f8dc1170ed72a47b362d723c58b162f33b1fe03f';

abstract class _$SelectedMonth extends $Notifier<DateTime> {
  DateTime build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DateTime, DateTime>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DateTime, DateTime>,
              DateTime,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(monthlyTransactions)
final monthlyTransactionsProvider = MonthlyTransactionsFamily._();

final class MonthlyTransactionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TransactionEntity>>,
          List<TransactionEntity>,
          Stream<List<TransactionEntity>>
        >
    with
        $FutureModifier<List<TransactionEntity>>,
        $StreamProvider<List<TransactionEntity>> {
  MonthlyTransactionsProvider._({
    required MonthlyTransactionsFamily super.from,
    required ({int year, int month}) super.argument,
  }) : super(
         retry: null,
         name: r'monthlyTransactionsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$monthlyTransactionsHash();

  @override
  String toString() {
    return r'monthlyTransactionsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<TransactionEntity>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TransactionEntity>> create(Ref ref) {
    final argument = this.argument as ({int year, int month});
    return monthlyTransactions(ref, year: argument.year, month: argument.month);
  }

  @override
  bool operator ==(Object other) {
    return other is MonthlyTransactionsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$monthlyTransactionsHash() =>
    r'a8894385b1282964d617acb4fa9bf0d0e9f4fca4';

final class MonthlyTransactionsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<TransactionEntity>>,
          ({int year, int month})
        > {
  MonthlyTransactionsFamily._()
    : super(
        retry: null,
        name: r'monthlyTransactionsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MonthlyTransactionsProvider call({required int year, required int month}) =>
      MonthlyTransactionsProvider._(
        argument: (year: year, month: month),
        from: this,
      );

  @override
  String toString() => r'monthlyTransactionsProvider';
}

@ProviderFor(categoriesByType)
final categoriesByTypeProvider = CategoriesByTypeFamily._();

final class CategoriesByTypeProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CategoryEntity>>,
          List<CategoryEntity>,
          Stream<List<CategoryEntity>>
        >
    with
        $FutureModifier<List<CategoryEntity>>,
        $StreamProvider<List<CategoryEntity>> {
  CategoriesByTypeProvider._({
    required CategoriesByTypeFamily super.from,
    required TransactionKind super.argument,
  }) : super(
         retry: null,
         name: r'categoriesByTypeProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$categoriesByTypeHash();

  @override
  String toString() {
    return r'categoriesByTypeProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<CategoryEntity>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<CategoryEntity>> create(Ref ref) {
    final argument = this.argument as TransactionKind;
    return categoriesByType(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is CategoriesByTypeProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$categoriesByTypeHash() => r'7c063bb6155e97ebfab83a2e4a01a6bbb099c416';

final class CategoriesByTypeFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<CategoryEntity>>,
          TransactionKind
        > {
  CategoriesByTypeFamily._()
    : super(
        retry: null,
        name: r'categoriesByTypeProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CategoriesByTypeProvider call(TransactionKind type) =>
      CategoriesByTypeProvider._(argument: type, from: this);

  @override
  String toString() => r'categoriesByTypeProvider';
}

@ProviderFor(trashTransactions)
final trashTransactionsProvider = TrashTransactionsProvider._();

final class TrashTransactionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TransactionEntity>>,
          List<TransactionEntity>,
          Stream<List<TransactionEntity>>
        >
    with
        $FutureModifier<List<TransactionEntity>>,
        $StreamProvider<List<TransactionEntity>> {
  TrashTransactionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'trashTransactionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$trashTransactionsHash();

  @$internal
  @override
  $StreamProviderElement<List<TransactionEntity>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TransactionEntity>> create(Ref ref) {
    return trashTransactions(ref);
  }
}

String _$trashTransactionsHash() => r'5448806060090a8af13b2c59aa5e1958c10bf1a7';

@ProviderFor(transactionsInRange)
final transactionsInRangeProvider = TransactionsInRangeFamily._();

final class TransactionsInRangeProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TransactionEntity>>,
          List<TransactionEntity>,
          Stream<List<TransactionEntity>>
        >
    with
        $FutureModifier<List<TransactionEntity>>,
        $StreamProvider<List<TransactionEntity>> {
  TransactionsInRangeProvider._({
    required TransactionsInRangeFamily super.from,
    required ({DateTime start, DateTime end}) super.argument,
  }) : super(
         retry: null,
         name: r'transactionsInRangeProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$transactionsInRangeHash();

  @override
  String toString() {
    return r'transactionsInRangeProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<TransactionEntity>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TransactionEntity>> create(Ref ref) {
    final argument = this.argument as ({DateTime start, DateTime end});
    return transactionsInRange(ref, start: argument.start, end: argument.end);
  }

  @override
  bool operator ==(Object other) {
    return other is TransactionsInRangeProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$transactionsInRangeHash() =>
    r'7da7784f614cc01e8d4d2db1799e0ab13568b115';

final class TransactionsInRangeFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<TransactionEntity>>,
          ({DateTime start, DateTime end})
        > {
  TransactionsInRangeFamily._()
    : super(
        retry: null,
        name: r'transactionsInRangeProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  TransactionsInRangeProvider call({
    required DateTime start,
    required DateTime end,
  }) => TransactionsInRangeProvider._(
    argument: (start: start, end: end),
    from: this,
  );

  @override
  String toString() => r'transactionsInRangeProvider';
}

@ProviderFor(HistoryFilter)
final historyFilterProvider = HistoryFilterProvider._();

final class HistoryFilterProvider
    extends $NotifierProvider<HistoryFilter, TransactionFilter> {
  HistoryFilterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'historyFilterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$historyFilterHash();

  @$internal
  @override
  HistoryFilter create() => HistoryFilter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TransactionFilter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TransactionFilter>(value),
    );
  }
}

String _$historyFilterHash() => r'f015919a1bad8926f45f4d78e96654fc51686c6d';

abstract class _$HistoryFilter extends $Notifier<TransactionFilter> {
  TransactionFilter build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TransactionFilter, TransactionFilter>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TransactionFilter, TransactionFilter>,
              TransactionFilter,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(HistoryScrollOffset)
final historyScrollOffsetProvider = HistoryScrollOffsetProvider._();

final class HistoryScrollOffsetProvider
    extends $NotifierProvider<HistoryScrollOffset, double> {
  HistoryScrollOffsetProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'historyScrollOffsetProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$historyScrollOffsetHash();

  @$internal
  @override
  HistoryScrollOffset create() => HistoryScrollOffset();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(double value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<double>(value),
    );
  }
}

String _$historyScrollOffsetHash() =>
    r'56ff9e9f236491fc6b31723da1e57d1912b397dc';

abstract class _$HistoryScrollOffset extends $Notifier<double> {
  double build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<double, double>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<double, double>,
              double,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
