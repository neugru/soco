---
name: supabase-security-audit
description: >-
  Audits soco's Supabase migrations, Edge Functions, client configuration, GDPR
  export/deletion flows, secrets hygiene, and CI templates for security and
  privacy issues. Use during Phases 6 and 9, before creating Supabase/auth/sync
  commits, or whenever modifying supabase/, auth, export/import, or docker/.
---

# Supabase & Security Audit

Run this checklist whenever backend, auth, sync, export/delete, Docker, or CI files are added or changed.

## 1. Secrets & Client Key Hygiene

- Confirm no `.env`, `env.json`, keystores, `.p12`, `.mobileprovision`, real Supabase URLs, JWTs, or API keys are committed or staged.
- Confirm `.gitignore` covers `env.json`, `.env`, `.env.*` (except `env.example.json` / `.env.example`), signing files, and local DB artifacts.
- Search `lib/`, `test/`, `web/`, `docker/`, and `.github/` for `service_role`, `SUPABASE_SERVICE_ROLE`, or hardcoded tokens/passwords.
  - Client code may only ever use `SUPABASE_URL` and the public `SUPABASE_ANON_KEY` via `--dart-define-from-file`.
  - Any `service_role` usage is restricted strictly to server-side Edge Functions reading from runtime env secrets.

## 2. Postgres Schema & Row Level Security (RLS)

For every `CREATE TABLE` in `supabase/migrations/*.sql`:

- Table includes `user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE` (for user-owned tables), `created_at`, `updated_at`, and `deleted_at`.
- `ALTER TABLE public.<table> ENABLE ROW LEVEL SECURITY;` is present.
- All 4 policies exist and are strictly scoped to `auth.uid() = user_id`:
  - `SELECT` (`USING (auth.uid() = user_id)`)
  - `INSERT` (`WITH CHECK (auth.uid() = user_id)`)
  - `UPDATE` (`USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id)`)
  - `DELETE` (`USING (auth.uid() = user_id)`)
- No `USING (true)` / `WITH CHECK (true)` policies on private user tables and no `anon` read/write policies.
- Foreign keys and `CHECK` constraints match domain invariants (e.g., positive `dose_g`/`yield_g`/`target_time_s`, valid `equipment.type` and `equipment_settings.value_type`).

## 3. Edge Functions (`supabase/functions/`)

- `delete-account` (and any future user-scoped function):
  - Validates the caller's JWT explicitly using the incoming `Authorization` header (never trusts a `user_id` from the request body).
  - Returns clean HTTP status codes (`401` unauthenticated, `405` wrong method, generic `500` without leaking internal errors or stack traces).
  - Deletes only the authenticated user's own account so FK cascades remove all synced rows.

## 4. Auth, Error Handling & GDPR Compliance

- Auth errors map to safe, user-friendly messages (no raw exception strings, stack traces, or tokens logged/displayed).
- No third-party analytics, telemetry, or ad SDKs exist in `pubspec.yaml` or `web/index.html`.
- JSON export/import and account/local-data deletion cover all 7 synced tables (`equipment`, `equipment_settings`, `beans`, `recipes`, `recipe_equipment`, `recipe_setting_values`, `recipe_extra_fields`) plus `sync_outbox`/`sync_state` on local wipe.
- Sign-out warns when unsynced outbox items exist and wipes user-scoped local tables + sync cursors on confirmed sign-out.
- Missing `SUPABASE_URL` / `SUPABASE_ANON_KEY` degrades cleanly to local-only mode on mobile/desktop and shows a clear notice on Web (never crashes).

## 5. Repo, Docker & CI Safety

- `docker/nginx.conf` sets basic security headers (`X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`, sensible CSP starter) and SPA fallback for `go_router` routes.
- `.github/workflows/` has no automatic store/hosting upload steps (App Store, TestFlight, Google Play, Docker registries, web hosts) enabled by default (`release.yml` only maintains `release-please` Release PRs and tags on merge).
- Confirm git branch is a local feature branch, `main` is untouched, no local scratch/audit reports (`anti-slop/`) or secrets are staged/committed, and nothing was pushed or deployed without explicit user approval.

## Reporting

Report each section clearly as **Pass**, **Issue found** (with exact file/line), or **Not yet present** (e.g., before `supabase/` or `docker/` exists). Never mark a check passed without inspecting the relevant files.
