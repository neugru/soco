---
name: flutter-verify
description: >-
  Verifies a Flutter/Dart step in soco by checking toolchain availability,
  running code generation, formatting, static analysis, tests, and optional
  Web build checks. Use after modifying Dart code, pubspec.yaml, Drift tables,
  Riverpod providers, or Freezed models.
---

# Flutter Verify

Run this verification workflow before marking any Dart/Flutter step complete.

## Steps

1. **Check toolchain availability:** Run `which flutter dart` and `flutter --version`.
   - If `flutter` or `dart` is missing, **stop**, report which command could not run, and ask the user to install or expose the SDK on `PATH`. Never pretend checks passed.
2. **Check dependencies (only when `pubspec.yaml` changed):**
   ```bash
   flutter pub get
   ```

3. **Regenerate code (when Drift, Riverpod, Freezed, or JSON annotations changed):**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. **Check formatting (read-only first; format if needed):**

   ```bash
   dart format --output=none --set-exit-if-changed lib test
   ```

   If unformatted files are reported, run `dart format lib test` and re-check.

5. **Run static analysis:**

   ```bash
   flutter analyze
   ```

   Fix all errors and warnings before moving on.

6. **Run automated tests:**
   ```bash
   flutter test
   ```

7. **Web compile check (run at the end of major UI/routing/repository phases):**
   ```bash
   flutter build web --release
   ```

## Validation Criteria

- Exit code `0` for formatting check, `flutter analyze`, and `flutter test` (plus `flutter build web` when invoked).
- No unintended edits to unrelated files or hand-edited `*.g.dart` / `*.freezed.dart` files.
- Report exact command results (pass count / failures / skipped checks) honestly in your summary.
