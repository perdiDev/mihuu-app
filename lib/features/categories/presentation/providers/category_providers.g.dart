// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(categoryRepository)
final categoryRepositoryProvider = CategoryRepositoryProvider._();

final class CategoryRepositoryProvider
    extends
        $FunctionalProvider<
          CategoryRepository,
          CategoryRepository,
          CategoryRepository
        >
    with $Provider<CategoryRepository> {
  CategoryRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'categoryRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$categoryRepositoryHash();

  @$internal
  @override
  $ProviderElement<CategoryRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CategoryRepository create(Ref ref) {
    return categoryRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CategoryRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CategoryRepository>(value),
    );
  }
}

String _$categoryRepositoryHash() =>
    r'755810ae4784a81aed40d4821fa54496c651e43d';

@ProviderFor(managedCategoriesByType)
final managedCategoriesByTypeProvider = ManagedCategoriesByTypeFamily._();

final class ManagedCategoriesByTypeProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CategoryEntity>>,
          List<CategoryEntity>,
          Stream<List<CategoryEntity>>
        >
    with
        $FutureModifier<List<CategoryEntity>>,
        $StreamProvider<List<CategoryEntity>> {
  ManagedCategoriesByTypeProvider._({
    required ManagedCategoriesByTypeFamily super.from,
    required TransactionKind super.argument,
  }) : super(
         retry: null,
         name: r'managedCategoriesByTypeProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$managedCategoriesByTypeHash();

  @override
  String toString() {
    return r'managedCategoriesByTypeProvider'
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
    return managedCategoriesByType(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ManagedCategoriesByTypeProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$managedCategoriesByTypeHash() =>
    r'c4c61f44cc13d9815a0146439a2ce9d684c98363';

final class ManagedCategoriesByTypeFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<CategoryEntity>>,
          TransactionKind
        > {
  ManagedCategoriesByTypeFamily._()
    : super(
        retry: null,
        name: r'managedCategoriesByTypeProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ManagedCategoriesByTypeProvider call(TransactionKind type) =>
      ManagedCategoriesByTypeProvider._(argument: type, from: this);

  @override
  String toString() => r'managedCategoriesByTypeProvider';
}
