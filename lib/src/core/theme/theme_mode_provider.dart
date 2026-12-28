import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'theme_mode_provider.g.dart';

/// Controls the active [ThemeMode] across the application.
@Riverpod(keepAlive: true)
class ThemeModeController extends _$ThemeModeController {
  @override
  ThemeMode build() => ThemeMode.system;

  /// Updates the active [ThemeMode] when [mode] differs from the current value.
  void select(ThemeMode mode) {
    if (state != mode) {
      state = mode;
    }
  }
}
