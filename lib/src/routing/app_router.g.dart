// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Declarative URL-driven router for Soco.
///
/// All parameters are encoded in route paths or query parameters; domain
/// objects are never passed through `state.extra`.

@ProviderFor(appRouter)
final appRouterProvider = AppRouterProvider._();

/// Declarative URL-driven router for Soco.
///
/// All parameters are encoded in route paths or query parameters; domain
/// objects are never passed through `state.extra`.

final class AppRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// Declarative URL-driven router for Soco.
  ///
  /// All parameters are encoded in route paths or query parameters; domain
  /// objects are never passed through `state.extra`.
  AppRouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appRouterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appRouterHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return appRouter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$appRouterHash() => r'150402bd287ae8d972841d9f4cbda0c993cbdd7f';
