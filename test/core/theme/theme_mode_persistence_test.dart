import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/preferences/app_preferences.dart';
import 'package:soco/src/core/theme/theme_mode_provider.dart';

void main() {
  group('AppPreferences', () {
    test('defaults to ThemeMode.system when unset or invalid', () {
      expect(AppPreferences.memory().loadThemeMode(), ThemeMode.system);
      expect(
        AppPreferences.memory({AppPreferences.themeModeKey: 'sepia'})
            .loadThemeMode(),
        ThemeMode.system,
      );
    });

    test('reads and persists light, dark, and system theme modes', () async {
      final prefs = AppPreferences.memory();

      for (final mode in ThemeMode.values) {
        await prefs.saveThemeMode(mode);
        expect(prefs.loadThemeMode(), mode);
      }
    });
  });

  group('ThemeModeController persistence', () {
    test('loads initial theme mode from appPreferencesProvider', () {
      final prefs = AppPreferences.memory({
        AppPreferences.themeModeKey: 'dark',
      });
      final container = ProviderContainer(
        overrides: [appPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      expect(container.read(themeModeControllerProvider), ThemeMode.dark);
    });

    test(
      'persists theme mode updates through appPreferencesProvider',
      () async {
        final prefs = AppPreferences.memory();
        final container = ProviderContainer(
          overrides: [appPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(container.dispose);

        container
            .read(themeModeControllerProvider.notifier)
            .select(ThemeMode.dark);
        await Future<void>.delayed(Duration.zero);

        expect(container.read(themeModeControllerProvider), ThemeMode.dark);
        expect(prefs.loadThemeMode(), ThemeMode.dark);

        final restarted = ProviderContainer(
          overrides: [appPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(restarted.dispose);

        expect(restarted.read(themeModeControllerProvider), ThemeMode.dark);
      },
    );
  });
}
