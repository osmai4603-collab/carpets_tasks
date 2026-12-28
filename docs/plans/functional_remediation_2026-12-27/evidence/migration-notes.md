# P6-02 — Database migration and recovery notes

**Date:** 2026-12-28
**Current SQLite schema version:** 16
**Database file:** `carpets_tasks.db` in the app documents directory

## Normal startup upgrades

`SqliteService` creates the current schema on first launch and runs its
versioned upgrade path when it opens an older database. The app does not
provide a manual migration command. Preserve an external copy before an app
upgrade and do not edit `PRAGMA user_version` yourself.

An empty/new database has `user_version` 0 and is created directly at the
current schema. Existing databases at versions 1–8 pass through legacy
migrations that drop and recreate `missions`; campaign rows in those older
databases can be lost. Do not upgrade one of these databases without first
preserving it and consulting the maintainer.

Known recent migration steps:

| Upgrade | Behavior |
| --- | --- |
| v13 → v14 | Normalizes recognized Arabic and English purchase material values to canonical values. An unmapped value aborts this migration; it is not silently coerced. |
| v14 → v15 | Rebuilds the campaign table for the approved workflow status values and preserves existing rows, including the supported legacy `canceled` state. |
| v15 → v16 | Migrates and normalizes manual mosque-visit order, then installs route-order maintenance rules. |

The versioned implementation is in
[`sqlite_service.dart`](../../../../lib/core/database/sqlite_service.dart).
Migration fixtures and regression tests are under
[`test/core/database`](../../../../test/core/database).

## Backup and restore compatibility

- An app-generated backup is a SQLite database file copied through SQLite's
  backup API and checked for integrity.
- Restore validates SQLite integrity, the exact current `user_version` (16),
  and the expected current schema before replacing the database.
- Restore does **not** run the startup migration chain. A v13, v14, v15, or
  newer-version backup is not accepted by a version-16 app.
- Before restore, the app creates a safety backup in its private documents
  directory, stages the candidate, and replaces the database atomically. If
  restore fails, the error includes the retained safety-backup location; the
  database service also attempts to roll back the replacement.
- These internal copies are not encrypted or automatically exported. Save an
  external copy before clearing app storage or uninstalling.

## Recovery when an upgrade fails

Migration code includes both guarded and transactional steps; do not assume
that an interrupted or failed migration leaves every older schema untouched.
Keep the original database and backup files unchanged. Stop repeated launch or
restore attempts, record the app/device versions and exact error, and ask the
maintainer to inspect a copy. Never manually bump the schema version or repair
the only database file.

The local lock password is stored in shared preferences, separately from the
SQLite database. Android's **Clear storage** action removes both; follow the
[password-reset warning](../../../password-reset.md) and
[operator runbook](../../../runbook.md) before resetting or restoring.
