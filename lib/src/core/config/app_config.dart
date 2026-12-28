/// Compile-time application configuration injected via `--dart-define`.
///
/// Never bundle privileged server secret keys here; only the public Supabase
/// `anon` key is permitted in client builds.
abstract final class AppConfig {
  /// Public Supabase project URL (empty in local-only mode).
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  /// Public Supabase anon/publishable key (empty in local-only mode).
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  /// Runtime environment label (e.g. `development`, `staging`, `production`).
  static const String appEnv = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  /// Whether both Supabase URL and public anon key are provided at runtime.
  static bool get isSupabaseConfigured =>
      supabaseUrl.trim().isNotEmpty && supabaseAnonKey.trim().isNotEmpty;
}
