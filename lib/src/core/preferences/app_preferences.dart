import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'app_preferences.g.dart';

/// Device-local UI preference storage backed by [SharedPreferencesWithCache].
///
/// Works consistently across Android, iOS, Linux, Windows, macOS, and Web
/// (`localStorage`) without polluting synced Drift tables or the outbox.
class AppPreferences {
  new _(this._prefs, {this._memoryStore});

  /// Creates an [AppPreferences] instance backed by [prefs].
  factory fromPrefs(SharedPreferencesWithCache prefs) =>
      AppPreferences._(prefs);

  /// Creates an ephemeral in-memory [AppPreferences] instance for tests.
  factory memory([Map<String, Object>? initialValues]) => AppPreferences._(
    null,
    memoryStore: initialValues == null
        ? <String, Object>{}
        : Map<String, Object>.of(initialValues),
  );

  /// Preference key storing the selected [ThemeMode] name.
  static const String themeModeKey = 'theme_mode';

  /// Preference key storing whether bean list cards show extended details.
  static const String beansCardDetailedKey = 'beans_card_detailed';

  /// Keys cached by [SharedPreferencesWithCache].
  static const Set<String> allowedKeys = <String>{
    themeModeKey,
    beansCardDetailedKey,
  };

  final SharedPreferencesWithCache? _prefs;
  final Map<String, Object>? _memoryStore;

  /// Loads and returns the stored [SharedPreferencesWithCache]-backed
  /// preferences instance.
  static Future<AppPreferences> load() async {
    final prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: allowedKeys,
      ),
    );
    return AppPreferences.fromPrefs(prefs);
  }

  /// Reads the persisted [ThemeMode], defaulting to [ThemeMode.system].
  ThemeMode loadThemeMode() {
    final raw = _prefs != null
        ? _prefs.getString(themeModeKey)
        : _memoryStore?[themeModeKey] as String?;
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.system,
    };
  }

  /// Persists the selected [mode].
  Future<void> saveThemeMode(ThemeMode mode) async {
    final value = mode.name;
    final prefs = _prefs;
    if (prefs != null) {
      await prefs.setString(themeModeKey, value);
    } else {
      _memoryStore?[themeModeKey] = value;
    }
  }

  /// Reads whether bean list cards display extended details (defaults `true`).
  bool loadBeansCardDetailed() {
    final prefs = _prefs;
    if (prefs != null) {
      return prefs.getBool(beansCardDetailedKey) ?? true;
    }
    return (_memoryStore?[beansCardDetailedKey] as bool?) ?? true;
  }

  /// Persists whether bean list cards display extended details.
  Future<void> saveBeansCardDetailed({required bool detailed}) async {
    final prefs = _prefs;
    if (prefs != null) {
      await prefs.setBool(beansCardDetailedKey, detailed);
    } else {
      _memoryStore?[beansCardDetailedKey] = detailed;
    }
  }
}

/// Provides device-local [AppPreferences].
///
/// Overridden in `main()` with a pre-loaded [SharedPreferencesWithCache]
/// instance so the saved theme applies before the first frame.
@Riverpod(keepAlive: true)
AppPreferences appPreferences(Ref ref) => AppPreferences.memory();
