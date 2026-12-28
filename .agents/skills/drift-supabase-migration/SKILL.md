---
name: drift-supabase-migration
description: >-
  Safely adds or evolves a synced table across both Drift (local SQLite on
  mobile/desktop) and Supabase Postgres (versioned SQL migrations with strict
  RLS). Use whenever creating or altering a persisted data table, column,
  index, or enum in soco.
---

# Drift + Supabase Schema Migration

Keep local SQLite (Drift) and remote Postgres (Supabase) schemas compatible and secure at every change.

## Required Columns for Every Synced Table

- `id` — UUID string (client-generated primary key; `uuid PRIMARY KEY` in Postgres, `TEXT PRIMARY KEY` in SQLite).
- `user_id` — Owner UUID (`uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE` in Postgres; **nullable** `TEXT` in SQLite to allow guest/local-only mode before sign-in).
- `created_at` — UTC timestamp (`timestamptz NOT NULL DEFAULT now()` in Postgres; UTC ISO-8601/DateTime in Drift).
- `updated_at` — UTC timestamp (`timestamptz NOT NULL DEFAULT now()` in Postgres; updated automatically via trigger on remote updates and explicitly on local writes).
- `deleted_at` — Nullable UTC timestamp (soft-delete tombstone).

## Steps

1. **Create a new Supabase migration file:**
   - Path: `supabase/migrations/YYYYMMDDHHMMSS_<description>.sql`.
   - Never edit an already-applied migration — always add a new forward migration.
   - Include:
     - Table/column changes with clear constraints (e.g., positive dose/yield/time, valid enum values matching Dart enums).
     - Index on `(user_id, updated_at)` for fast incremental sync pulls.
     - `updated_at` trigger reusing `public.set_updated_at()`.
     - **Row Level Security:**
       ```sql
       ALTER TABLE public.<table_name> ENABLE ROW LEVEL SECURITY;

       CREATE POLICY "<table_name>_select_own" ON public.<table_name>
         FOR SELECT USING (auth.uid() = user_id);
       CREATE POLICY "<table_name>_insert_own" ON public.<table_name>
         FOR INSERT WITH CHECK (auth.uid() = user_id);
       CREATE POLICY "<table_name>_update_own" ON public.<table_name>
         FOR UPDATE USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);
       CREATE POLICY "<table_name>_delete_own" ON public.<table_name>
         FOR DELETE USING (auth.uid() = user_id);
       ```
     - Never grant `anon` read/write access to user tables.
1. **Update Drift schema:**
   - Update table definition(s) under `lib/src/database/tables/`.
   - Increment `schemaVersion` in `AppDatabase`.
   - Add an explicit `MigrationStrategy.onUpgrade` step (do **not** drop user data with destructive resets!).
   - Keep `snake_case` JSON/remote column mapping explicit and tested.
1. **Check `sync_outbox` and JSON export/import compatibility:**
   - Confirm the entity type name and payload serializer cover the new table/columns.
   - Ensure older exported JSON files degrade safely (sensible defaults for newly added nullable/optional columns).
1. **Write tests:**
   - Add a Drift in-memory migration test upgrading from the previous schema version (when `schemaVersion > 1`).
   - Add a round-trip serialization test between domain model ↔ Drift row ↔ Supabase JSON map.
1. **Security & SQL sanity check:**
   - Verify every `CREATE TABLE` in `supabase/migrations/` has a matching `ENABLE ROW LEVEL SECURITY` and all 4 policies (`SELECT`, `INSERT`, `UPDATE`, `DELETE`) — no `USING (true)` policies on private user data.
   - If the `supabase` CLI is installed locally with Docker, remind/run local check only when available; otherwise note the exact migration filename in your summary so the user can apply it (tracked in the Supabase GitHub Issue).
   - Run the `flutter-verify` skill.
