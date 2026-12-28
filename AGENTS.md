# soco — Agent Rules

soco ("The Social Coffee app") is a home barista app for managing equipment (with user-defined settings), beans, and recipes. Roadmap items, future features, and manual setup tasks are tracked in GitHub Issues (`neugru/soco`).

## Git & Safety Rules (Mandatory)

- **Local feature branch only:** Never commit directly to `main`. Create or stay on a local feature branch (e.g., `feat/soco-mvp`).
- **Explicit staging & local scratch hygiene:** `AGENTS.md`, `DESIGN.md`, and `.agents/` are shared project docs tracked in Git for collaborators. Still avoid blind `git add .` / `git add -A` — always stage explicit paths so local scratch/audit files (`anti-slop/`), secrets (`.env`, `env.json`, `*.pem`, keystores), and temporary artifacts are never committed.
- **Never push, open PRs, publish, or deploy on your own (Hard Rule):**
  - Do **not** run `git push`, open pull requests, merge PRs, tag releases, or publish GitHub Releases unless the user **explicitly asks in that turn** (never push directly to `main` or force-push shared branches).
  - Do **not** build-and-upload, submit, or publish any app/binary/container to the **Apple App Store, TestFlight, Google Play Store, F-Droid, pub.dev, Docker registries, Cloudflare Pages, GitHub Pages, Netlify**, or any other distribution channel unless the user **explicitly asks in that turn**.
  - Do **not** run commands that deploy to or modify remote cloud services (e.g., `supabase db push`, `supabase functions deploy`, `fastlane`, store CLIs, hosting CLIs) unless the user **explicitly asks in that turn**.
  - Local build checks (e.g., `flutter build web --release`, `flutter build apk --debug`) are always allowed for verification. Publishing and release decisions belong strictly to the user.
- **Logical local commits:** Small, descriptive local commits on the feature branch are encouraged to separate completed phases/steps (using Conventional Commits style, e.g., `feat(beans): add drift schema and repository`).
- **Automatic Versioning (`0.x.x` during development via `release-please`):**
  - `pubspec.yaml` stays in `0.x.x` until the user explicitly decides to promote to `1.0.0`.
  - Do **not** manually edit `version:` in `pubspec.yaml`, `.release-please-manifest.json`, or `CHANGELOG.md` on feature branches (unless the user explicitly asks). Merges to `main` are verified by `.github/workflows/verify.yml` and versioned automatically via `.github/workflows/release.yml` (`bump-minor-pre-major: true`: `feat`/breaking -> minor while `< 1.0.0`, `fix`/`perf` -> patch), which uses the organization's private GitHub App (`RELEASE_APP_CLIENT_ID` / `RELEASE_APP_PRIVATE_KEY`, `permissions: {}` on `GITHUB_TOKEN`) to maintain a rolling Release PR and tag/release `vX.Y.Z` on merge.
  - Always use accurate Conventional Commit prefixes (`feat`, `fix`, `perf`, `refactor`, `style`, `docs`, `chore`, etc.) because they drive the automatic SemVer bump and `CHANGELOG.md` on `main`.
  - Store release builds supply monotonic build numbers via `--build-number` at build time rather than storing `+N` in `pubspec.yaml`.
  - **Brand casing:** Always write the app name in lowercase (`soco`) in user-facing UI copy, titles, metadata, and docs (Dart class/type identifiers keep PascalCase, e.g. `SocoApp`, `SocoSelectField`).
- **Never rewrite history on shared branches** or force-push.
- **Never claim checks passed without running them.** If a tool or SDK is missing (e.g., `flutter`, `docker`, `supabase`), stop that step and report the blocker clearly to the user.

## Architecture Rules

- **Stack:** Flutter (Dart), Riverpod (`@riverpod` codegen), `go_router`, Drift (SQLite, mobile/desktop only), Freezed + `json_serializable`, Supabase (EU Frankfurt). Currently generated platforms: `android/`, `ios/`, `linux/`, `web/` (`windows/` and `macos/` are not generated yet).
- **Do not introduce** Rust, PowerSync, React Native, photo/media uploads, BLE hardware integrations, home-screen widgets, smartwatch apps, or ad/tracking SDKs unless explicitly requested.
- **Feature-first structure:** Place feature code under `lib/src/features/<feature>/{data,domain,presentation}` (with `core/`, `routing/`, `database/`, and `sync/` under `lib/src/`).
- **Strict layer boundary:**
  - UI widgets (`presentation/`) **never** import or call Drift or Supabase directly. Always go through Riverpod providers and abstract repository interfaces (`domain/`).
  - Mobile & desktop repositories read/write Drift (SQLite) atomically with `sync_outbox`.
  - Web repositories talk to Supabase directly (online-only) behind the same domain repository interface.
- **Synced entity contract:** Every synced table/model must include:
  - `id`: client-generated UUID (never DB auto-increment integer IDs)
  - `user_id`: nullable on guest/local-only rows, required UUID matching `auth.uid()` once signed in / on Supabase
  - `created_at` & `updated_at`: UTC timestamps
  - `deleted_at`: nullable UTC timestamp (soft delete tombstone; do not hard-delete synced rows during normal user actions)
- **Canonical units:** Store dose/yield/weight in grams (`double`), water volume in milliliters (`double`), and time in seconds (`int`). Equipment-specific settings store user-defined values/units without forced shared defaults. Format for display only in the presentation layer.
- **Domain invariants:**
  - Do **not** add brew logs / shot journals unless explicitly requested.
  - Equipment types are `espresso_machine`, `grinder`, `all_in_one`, and `brewer`. Each equipment item starts with **zero** forced/shared settings; users define, reorder, edit, and soft-delete custom settings per item (`equipment_settings`).
  - `dose_g`, `yield_g`, and `target_time_s` live permanently on `recipes` (nullable, never removable by users). Recipes also support lightweight freeform `recipe_extra_fields` (`label` + `value` + `sort_order`) for non-machine details (e.g., WDT, paper filter, bloom, milk).
  - Inside a single recipe, enforce equipment compatibility blocking (unlimited items allowed in the Equipment list itself): `all_in_one` is **mutually exclusive** with every other item; without `all_in_one`, allow at most one brew device (`espresso_machine` **or** `brewer`) and at most one `grinder`; never allow the same `equipment_id` twice.
- **Routing:** Use `go_router` path/query parameters for navigation. Avoid passing domain objects through `state.extra` so Web reloads and deep links stay reliable.
- **State management:** Prefer `@riverpod` code generation and exhaustive `AsyncValue` handling (`when` / pattern matching) for loading, error, and data states.
- **Generated files:** Never edit `*.g.dart` or `*.freezed.dart` by hand.
- **UI/UX Design System (Swiss / Industrial Minimal — see [DESIGN.md](DESIGN.md)):**
  - Follow a crisp, precision-tool aesthetic inspired by Swiss typography and industrial coffee hardware (Braun / Fellow): strict grid alignment, monochrome surfaces with a single restrained accent (e.g., crema amber / burnt orange), `1px` hairline borders instead of heavy drop shadows, and `tabularFigures` (`FontFeature.tabularFigures()`) for all numerical barista metrics (dose, yield, ratio, time, setting values).
  - Use design tokens from `lib/src/core/theme/` (`AppColors`, `AppSpacing`, `AppRadius`, `AppTypography`) — never scatter raw hex colors, magic padding numbers, or ad-hoc text styles inside feature widgets.
  - Reuse shared components from `lib/src/core/widgets/widgets.dart` (e.g., `SocoSelectField`, `HairlineCard`, `PageContainer`, `ArchiveFilterButton`, `EmptyStateView`, `ErrorStateView`, `ConfirmDialog`, `AsyncValueWidget`, `SyncStatusBadge`, `WebConfigNotice`) instead of raw Material defaults or duplicate wrappers.
  - Enforce UI/UX best practices on every screen: consistent 4pt/8pt spacing grid, minimum `48×48dp` interactive touch targets, WCAG AA contrast (`≥ 4.5:1` for body text) in both light and dark modes, `SafeArea` & keyboard inset handling, clear focus/hover states on Web/Desktop, text-scale tolerance (no clipped layouts), semantic accessibility labels on icon buttons, inline form validation, explicit loading/empty/error states, and confirmation dialogs for destructive actions.
- **Code Quality & Scalability (Industry Standards):**
  - Keep files, classes, and widgets small, focused, and single-responsibility (extract sub-widgets and pure helpers instead of building giant `build()` methods or god-classes).
  - Use strict typing and explicit failure/error handling (no silent empty `catch {}` blocks, no raw stack traces shown to users).
  - Maintain consistent naming, clean imports, and clear doc comments on domain contracts and non-obvious invariants. Keep business logic in `domain/` (pure Dart, unit-testable), never duplicated across UI screens or repositories.
  - Avoid speculative over-abstraction, dead code, unused dependencies, and duplicate logic.

## Security & GDPR Rules

- **No secrets in Git:** Never commit `.env`, `env.json`, keystores, signing certificates, or real API keys. Commit only `.env.example` / `env.example.json`.
- **Client key restriction:** Only ever pass the public Supabase `anon` / publishable key to Flutter via `--dart-define-from-file`. **Never** reference or bundle a `service_role` key in client code.
- **Row Level Security (RLS):** Every table in `supabase/migrations/*.sql` MUST enable RLS (`ALTER TABLE ... ENABLE ROW LEVEL SECURITY;`) and define explicit per-operation policies scoped to `auth.uid() = user_id`.
- **Guest/local-only mode:** Keep mobile usable offline without forcing account creation (data minimization).
- **Privacy & deletion:** Never add third-party analytics/ad SDKs. Support full JSON data export and complete account/data deletion.
- **Missing cloud config:** If `SUPABASE_URL` or `SUPABASE_ANON_KEY` is not provided at runtime, degrade gracefully into local-only mode on mobile/desktop and show a clear configuration notice on Web instead of crashing.

## Code Quality & Verification

- Enforce strict linting via `very_good_analysis`.
- Follow the project skills in `.agents/skills/` when running verification, adding features, changing database schemas, or modifying sync logic.
- Before finishing any code change step (when Flutter/Dart is installed), run:
  1. `dart run build_runner build --delete-conflicting-outputs` (if codegen annotations changed)
  2. `dart format --output=none --set-exit-if-changed .`
  3. `flutter analyze`
  4. `flutter test`
