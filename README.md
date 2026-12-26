# Soco

**Soco** (*The Social Coffee app*) is an offline-first home barista app for managing coffee equipment with custom user-defined settings, coffee beans, and dial-in recipes across Android, iOS, Web, and Linux.

## Stack

- **Flutter** (Android, iOS, Web, Linux)
- **Riverpod** (`@riverpod` codegen) for state management and dependency injection
- **go_router** for URL-based navigation
- **Drift** (SQLite) for local-first persistence on mobile and desktop
- **Freezed** + **json_serializable** for immutable domain models and JSON export/import
- **Supabase** (EU Frankfurt) for optional cloud sync and Web support

## Local Development

1. Install dependencies:
   ```bash
   flutter pub get
   ```
2. (Optional) Copy `env.example.json` to `env.json` and fill in your public `SUPABASE_URL` and `SUPABASE_ANON_KEY`. Never commit `env.json` or use a `service_role` key in client code.
   - Without `env.json`, mobile and desktop run smoothly in local-only guest mode.
3. Run locally:
   ```bash
   flutter run
   # Or with Supabase environment configuration:
   flutter run --dart-define-from-file=env.json
   ```

## Verification

```bash
dart run build_runner build --delete-conflicting-outputs
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build web --release
```
