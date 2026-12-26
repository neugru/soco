import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_providers.g.dart';

/// Monotonic tick incremented whenever authentication state changes so
/// `go_router` can refresh guards via `ref.listen` without rebuilding the
/// router instance.
@Riverpod(keepAlive: true)
class AuthRefreshTick extends _$AuthRefreshTick {
  @override
  int build() => 0;

  /// Signals listeners that authentication state changed.
  void notifyChanged() {
    state++;
  }
}
