// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_widget_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(homeWidgetRepository)
final homeWidgetRepositoryProvider = HomeWidgetRepositoryProvider._();

final class HomeWidgetRepositoryProvider
    extends
        $FunctionalProvider<
          HomeWidgetRepository,
          HomeWidgetRepository,
          HomeWidgetRepository
        >
    with $Provider<HomeWidgetRepository> {
  HomeWidgetRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeWidgetRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeWidgetRepositoryHash();

  @$internal
  @override
  $ProviderElement<HomeWidgetRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  HomeWidgetRepository create(Ref ref) {
    return homeWidgetRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HomeWidgetRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HomeWidgetRepository>(value),
    );
  }
}

String _$homeWidgetRepositoryHash() =>
    r'7b36b11d81aa251a4fb0773d13d62adec80c4686';

@ProviderFor(HomeWidgetController)
final homeWidgetControllerProvider = HomeWidgetControllerProvider._();

final class HomeWidgetControllerProvider
    extends $NotifierProvider<HomeWidgetController, HomeWidgetConfig> {
  HomeWidgetControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeWidgetControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeWidgetControllerHash();

  @$internal
  @override
  HomeWidgetController create() => HomeWidgetController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HomeWidgetConfig value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HomeWidgetConfig>(value),
    );
  }
}

String _$homeWidgetControllerHash() =>
    r'df8c6e4261e67d4e1e2ee495535f98bec9e6f1c2';

abstract class _$HomeWidgetController extends $Notifier<HomeWidgetConfig> {
  HomeWidgetConfig build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<HomeWidgetConfig, HomeWidgetConfig>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<HomeWidgetConfig, HomeWidgetConfig>,
              HomeWidgetConfig,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ShortcutWidgetsController)
final shortcutWidgetsControllerProvider = ShortcutWidgetsControllerProvider._();

final class ShortcutWidgetsControllerProvider
    extends
        $NotifierProvider<ShortcutWidgetsController, AllShortcutWidgetsConfig> {
  ShortcutWidgetsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shortcutWidgetsControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shortcutWidgetsControllerHash();

  @$internal
  @override
  ShortcutWidgetsController create() => ShortcutWidgetsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AllShortcutWidgetsConfig value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AllShortcutWidgetsConfig>(value),
    );
  }
}

String _$shortcutWidgetsControllerHash() =>
    r'f7fff5627cea825035a0ab7312b5f11596bb5267';

abstract class _$ShortcutWidgetsController
    extends $Notifier<AllShortcutWidgetsConfig> {
  AllShortcutWidgetsConfig build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AllShortcutWidgetsConfig, AllShortcutWidgetsConfig>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AllShortcutWidgetsConfig, AllShortcutWidgetsConfig>,
              AllShortcutWidgetsConfig,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
