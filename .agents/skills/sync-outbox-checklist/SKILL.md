---
name: sync-outbox-checklist
description: >-
  Guides implementing, modifying, or auditing soco's offline-first Drift outbox
  sync engine, soft-delete tombstones, LWW conflict resolution, retries, and
  guest-to-account transitions. Use whenever touching lib/src/sync/ or write
  paths in Drift repositories.
---

# Sync Outbox Checklist

Use this checklist whenever writing or reviewing offline-first sync code.

## Core Invariants

1. **Atomic local write + outbox enqueue:** Every create, update, or soft delete on a synced entity happens in a single SQLite transaction (`db.transaction(...)`) that writes both the entity table and `sync_outbox`.
2. **Idempotent operations:** Use client-generated UUIDs and Postgres `upsert` (on `id`) so retrying a timed-out push never creates duplicate records.
3. **Tombstones instead of hard deletes:** User deletions set `deleted_at` and `updated_at` and enqueue an upsert. Hard deletion only happens on full local wipe/account deletion or optional future compaction after confirmed sync.
4. **Last-write-wins (LWW) conflict resolution:**
   - On push: only overwrite remote if the incoming `updated_at` is newer or equal (prevent a stale offline edit from silently clobbering a newer remote edit, or handle server conflict check explicitly).
   - On pull: compare remote `updated_at` vs local `updated_at`; apply remote only if remote is strictly newer (or if no pending unsynced outbox entry exists for the same `id` with a newer timestamp).
1. **Single-flight sync loop:** Guard sync runs with a mutex/in-flight flag so rapid connectivity changes or double-taps cannot race two sync passes simultaneously.
2. **Cursor discipline:** Advance `last_synced_at` per table only _after_ a full pull page succeeds and is committed to Drift. Never advance the cursor on partial/failed fetches.
3. **Retry & backoff:** Failed outbox items increment `attempts`, record `last_error` (sanitized — no tokens/PII), and wait with exponential backoff. Permanent errors (e.g., validation 4xx) must surface gracefully instead of infinite tight-loop retries.
4. **Guest → Account migration:**
   - On first sign-in with existing local rows where `user_id IS NULL`: stamp `user_id = auth.uid()`, keep original UUIDs, enqueue all rows into `sync_outbox`, and trigger sync.
   - Do **not** silently drop local guest data on sign-in.
1. **Sign-out safety:**
   - Warn the user if `sync_outbox` has unsynced items before signing out.
   - Clear user-scoped local data and `last_synced_at` cursors on confirmed sign-out so a second account on the same device never sees the previous user's data.

## Required Test Cases

- Offline create + update + soft delete → outbox contains expected entries, rows survive app restart.
- Duplicate push retry is idempotent (no duplicate rows).
- Remote row with newer `updated_at` overwrites local row on pull.
- Local pending row with newer `updated_at` is NOT overwritten by older remote pull.
- Soft-deleted remote row hides the row locally while keeping tombstone.
- Pull failure does NOT advance `last_synced_at`.
- Guest rows migrate cleanly to `user_id` and enqueue for push on sign-in.
- Sign-out clears user data and sync cursors.
