// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_preferences.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides device-local [AppPreferences].
///
/// Overridden in `main()` with a pre-loaded [SharedPreferencesWithCache]
/// instance so the saved theme applies before the first frame.

@ProviderFor(appPreferences)
final appPreferencesProvider = AppPreferencesProvider._();

/// Provides device-local [AppPreferences].
///
/// Overridden in `main()` with a pre-loaded [SharedPreferencesWithCache]
/// instance so the saved theme applies before the first frame.

final class AppPreferencesProvider
    extends $FunctionalProvider<AppPreferences, AppPreferences, AppPreferences>
    with $Provider<AppPreferences> {
  /// Provides device-local [AppPreferences].
  ///
  /// Overridden in `main()` with a pre-loaded [SharedPreferencesWithCache]
  /// instance so the saved theme applies before the first frame.
  AppPreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appPreferencesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appPreferencesHash();

  @$internal
  @override
  $ProviderElement<AppPreferences> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppPreferences create(Ref ref) {
    return appPreferences(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppPreferences value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppPreferences>(value),
    );
  }
}

String _$appPreferencesHash() => r'22ffbe6788f70cf4aaf0ef2b489ae780848b6013';
