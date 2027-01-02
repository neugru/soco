import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:soco/src/core/preferences/app_preferences.dart';

part 'theme_mode_provider.g.dart';

/// Controls and persists the active [ThemeMode] across the application.
@Riverpod(keepAlive: true)
class ThemeModeController extends _$ThemeModeController {
  @override
  ThemeMode build() => ref.watch(appPreferencesProvider).loadThemeMode();

  /// Updates the active [ThemeMode] and persists it locally.
  void select(ThemeMode mode) {
    if (state != mode) {
      state = mode;
      unawaited(ref.read(appPreferencesProvider).saveThemeMode(mode));
    }
  }
}
