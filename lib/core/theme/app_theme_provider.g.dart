// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_theme_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(sharedPreferences)
final sharedPreferencesProvider = SharedPreferencesProvider._();

final class SharedPreferencesProvider
    extends
        $FunctionalProvider<
          SharedPreferences,
          SharedPreferences,
          SharedPreferences
        >
    with $Provider<SharedPreferences> {
  SharedPreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sharedPreferencesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sharedPreferencesHash();

  @$internal
  @override
  $ProviderElement<SharedPreferences> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SharedPreferences create(Ref ref) {
    return sharedPreferences(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SharedPreferences value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SharedPreferences>(value),
    );
  }
}

String _$sharedPreferencesHash() => r'8f44e4a008235fefa53056de2a24a77a76ecdbcf';

@ProviderFor(themeStorage)
final themeStorageProvider = ThemeStorageProvider._();

final class ThemeStorageProvider
    extends $FunctionalProvider<ThemeStorage, ThemeStorage, ThemeStorage>
    with $Provider<ThemeStorage> {
  ThemeStorageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'themeStorageProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$themeStorageHash();

  @$internal
  @override
  $ProviderElement<ThemeStorage> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ThemeStorage create(Ref ref) {
    return themeStorage(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThemeStorage value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThemeStorage>(value),
    );
  }
}

String _$themeStorageHash() => r'038c516282f5f710a72d408a1d0824c408b767df';

@ProviderFor(AppThemeNotifier)
final appThemeProvider = AppThemeNotifierProvider._();

final class AppThemeNotifierProvider
    extends $NotifierProvider<AppThemeNotifier, AppThemeState> {
  AppThemeNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appThemeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appThemeNotifierHash();

  @$internal
  @override
  AppThemeNotifier create() => AppThemeNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppThemeState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppThemeState>(value),
    );
  }
}

String _$appThemeNotifierHash() => r'09842fa6e0929fc85c08bdf60b70a3860cc58129';

abstract class _$AppThemeNotifier extends $Notifier<AppThemeState> {
  AppThemeState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AppThemeState, AppThemeState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AppThemeState, AppThemeState>,
              AppThemeState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
