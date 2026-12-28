// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Monotonic tick incremented whenever authentication state changes so
/// `go_router` can refresh guards via `ref.listen` without rebuilding the
/// router instance.

@ProviderFor(AuthRefreshTick)
final authRefreshTickProvider = AuthRefreshTickProvider._();

/// Monotonic tick incremented whenever authentication state changes so
/// `go_router` can refresh guards via `ref.listen` without rebuilding the
/// router instance.
final class AuthRefreshTickProvider
    extends $NotifierProvider<AuthRefreshTick, int> {
  /// Monotonic tick incremented whenever authentication state changes so
  /// `go_router` can refresh guards via `ref.listen` without rebuilding the
  /// router instance.
  AuthRefreshTickProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authRefreshTickProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authRefreshTickHash();

  @$internal
  @override
  AuthRefreshTick create() => AuthRefreshTick();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$authRefreshTickHash() => r'00cb3e82ebf92e829b67392db4b650023e193543';

/// Monotonic tick incremented whenever authentication state changes so
/// `go_router` can refresh guards via `ref.listen` without rebuilding the
/// router instance.

abstract class _$AuthRefreshTick extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
