---
name: new-soco-feature
description: >-
  Guides adding or modifying a feature slice in soco using its feature-first
  clean architecture, Riverpod codegen, Drift offline-first + outbox mobile
  repository, online-only Supabase Web repository, go_router routes, and tests.
  Use when implementing a new domain feature such as beans, equipment, recipes,
  or settings.
---

# New soco Feature

Follow this order so layer boundaries stay clean and every platform compiles.

## Directory Layout

```
lib/src/features/<feature>/
├── domain/
│   ├── <entity>.dart               # Freezed immutable model (+ JSON)
│   └── <feature>_repository.dart   # Abstract repository interface
├── data/
│   ├── drift_<feature>_repository.dart     # Mobile/Desktop (Drift + outbox)
│   └── supabase_<feature>_repository.dart  # Web (online-only Supabase)
# Reusable test fakes live in test/fakes/fake_repositories.dart (backed by
# lib/src/core/data/in_memory_soco_store.dart).
└── presentation/
    ├── <feature>_providers.dart    # @riverpod providers & controllers
    ├── <feature>_list_screen.dart
    ├── <feature>_detail_screen.dart
    └── <feature>_form_screen.dart
```

## Steps

1. **Domain first:**
   - Define immutable Freezed model(s) with canonical units (grams, ml, seconds) and sync metadata (`id`, `userId`, `createdAt`, `updatedAt`, `deletedAt`). Equipment-specific units (e.g., `°C`, `bar`, `clicks`) are user-defined display labels stored on `equipment_settings`.
   - Define an abstract `<Feature>Repository` returning `Stream<List<T>>` / `Future<T?>` / `Future<void>` (soft-delete via `deletedAt`).
   - Do **not** import Flutter widgets, Drift, or Supabase in `domain/`.
2. **Schema & migrations (if persisted/synced):**
   - Activate the `drift-supabase-migration` skill to keep Drift and `supabase/migrations/*.sql` in lockstep.
3. **Data implementations:**
   - **Mobile/Desktop (`Drift<Feature>Repository`):** All writes happen inside a single Drift transaction that updates the local row _and_ enqueues a `sync_outbox` operation (see `sync-outbox-checklist`). Filter queries with `deletedAt.isNull()`.
   - **Web (`Supabase<Feature>Repository`):** Talk directly to Supabase with explicit `eq('user_id', ...)` / `.isFilter('deleted_at', null)` filters (RLS still enforces ownership server-side).
   - Wire platform selection cleanly in the DI provider (never check `kIsWeb` inside widgets!).
4. **Riverpod providers & controllers:**
   - Use `@riverpod` annotations.
   - Expose reactive streams for lists/details and `AsyncNotifier` controllers for mutations (create, update, archive, soft delete).
5. **Responsive presentation & routing (Swiss / Industrial Minimal + UI/UX standards):**
   - Reuse shared core widgets from `lib/src/core/widgets/widgets.dart` (`SocoSelectField`, `HairlineCard`, `PageContainer`, `ArchiveFilterButton`, `EmptyStateView`, `ErrorStateView`, `ConfirmDialog`, `AsyncValueWidget`, `SyncStatusBadge`, `WebConfigNotice`) instead of raw Material defaults or duplicate wrappers.
   - Use only `lib/src/core/theme/` tokens (`AppColors`, `AppSpacing`, `AppRadius`, `AppTypography`) — zero raw hex colors or magic padding numbers.
   - Style cards/panels with `1px` hairline borders and zero heavy shadows; use `tabularFigures` for all numerical values.
   - Enforce UX fundamentals: `≥ 48×48dp` tap targets, `SafeArea` & keyboard inset handling, accessible `tooltip`/`Semantics` labels on icon buttons, inline form validation, confirmation dialogs on destructive actions, hover/focus states on Web/Desktop, and text-scale safety.
   - Keep widgets small and composable (extract sub-widgets into `presentation/widgets/` when a screen grows beyond a clean readable size).
   - Handle `loading`, `error`, and empty states explicitly (never ignore `AsyncValue` states).
   - Use URL-safe `go_router` paths (e.g., `/beans`, `/beans/new`, `/beans/:id`, `/beans/:id/edit`). Never pass domain objects via `state.extra`.
   - Ensure layouts adapt cleanly from narrow phone (~360px) to wide web/desktop (>900px).
6. **Tests:**
   - Unit tests for domain helpers, validation, and serialization (`fromJson` / `toJson`).
   - Repository tests against in-memory Drift (verifying CRUD, soft delete, and `sync_outbox` enqueue in the same transaction).
   - Widget tests for list (populated + empty + error), form validation, and key user action.
7. **Verify:**
   - Run the `flutter-verify` skill before finishing.
