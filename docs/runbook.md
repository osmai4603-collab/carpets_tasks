# Operator and developer runbook

## Scope and data location

Carpets Tasks is an Android, single-device, offline-first Flutter application.
Operational records are stored in a local SQLite database named
`carpets_tasks.db` in the app's documents directory. App preferences, including
the lock-password verifier, are stored separately. There is no account,
backend, or cloud synchronization.

The password lock is an access gate, not database encryption. SQLite database
and backup files are not encrypted by this application. Protect exported
backups as sensitive data and use a trusted storage destination.

## Set up and run locally

Install Flutter stable, Android SDK tools, and Java 17. The repository's
Android release workflow is pinned to Flutter 3.44.6; `pubspec.yaml` requires
Dart `^3.11.5`.

From the repository root:

```sh
flutter doctor -v
flutter pub get
flutter devices
flutter run
```

Select an Android device or emulator reported by `flutter devices`. On first
launch, set and confirm a password. Later launches open the app lock. The
dashboard provides access to campaign, mosque, resource, and notification
sections; Settings is opened from the dashboard. Campaign and mosque records
can be managed from their sections, while task execution and purchase records
are handled in their related campaign/task flows.

Useful local checks and builds:

```sh
flutter analyze
flutter test
flutter build apk --debug
flutter build apk --release
```

The debug APK is written to
`build/app/outputs/flutter-apk/app-debug.apk`; the release APK is written to
`build/app/outputs/flutter-apk/app-release.apk`. The repository's GitHub
Actions workflow builds a release APK on pushes and pull requests targeting
`main`, and on manual runs. It uploads the artifact
`carpets-tasks-release-apk` and retains it for 14 days.

**Release signing limitation:** `android/app/build.gradle.kts` currently signs
release builds with the debug signing key. Configure and protect a private
release key before distributing a production build. A successful CI build is
not itself a store-release approval. The latest recorded readiness decision
and outstanding verification items are in the [release checklist](plans/functional_remediation_2026-12-27/evidence/release-checklist.md).

## Back up the database

1. Open Settings from the dashboard.
2. Under **Data & Backup**, select **Backup now**.
3. Wait for the backup to finish. The app writes a SQLite backup in its
   documents directory using a name such as
   `carpets_backup_YYYY-MM-DD_HH-MM-SS_<timestamp>.db`.
4. Use the automatically opened share sheet to save or send the file to a
   trusted destination outside the app sandbox. Confirm that the destination
   contains the exported file before relying on it.

The app does not synchronize backups to the cloud or automatically copy them
off-device. A backup left in the app's private documents directory is still
inside the app sandbox and may be lost when app data is cleared or the app is
uninstalled. The app does not encrypt the file or automatically prune older
backups.

## Restore a database

**Restore replaces the current operational database.** First export and
preserve a copy of the current database outside the app. Then:

1. Open Settings and select **Restore data** under **Data & Backup**.
2. Choose a `.db`, `.sqlite`, or `.sqlite3` file from the system file picker.
3. Review the confirmation prompt and confirm only if the selected file is
   the intended backup.
4. Wait for the restore result. Reopen the relevant screens and check that the
   expected records are present.

Before replacement, the app creates a safety backup in its private documents
directory and stages and validates the selected database. Validation checks
SQLite integrity and requires the exact schema version currently supported
(version 16); a backup from an older or newer schema is rejected rather than
automatically upgraded during restore. The safety copy remains app-private and
is not a substitute for the external copy.

If restore reports an error, do not clear app data or repeatedly retry with
other files. Preserve the selected source file and any reported safety-backup
path, record the exact error, and ask the maintainer to assess recovery. A
failed restore may also report a retained rollback copy. Do not delete these
files until the database has been checked and a recovery decision has been
made.

## Password changes and reset

Change an existing password from Settings. There is no online account or
server-side password reset: this password protects only the local app lock.

For the local reset procedure and its data-loss warning, see
[Password reset](password-reset.md). Export the database to storage outside
the app before any reset. Android's standard **App info → Storage → Clear
storage** action clears the app sandbox, including the database and any
app-private backups; it is not a password-only reset. Do not uninstall or
clear storage if the only copy of the data is on the device.

## Database migrations and recovery

The database schema version is currently **16**. On normal startup,
`SqliteService` creates a fresh schema or attempts to upgrade an older schema
in place. No manual migration command is required. Keep an external backup
before installing an app version that may change the schema.

Migration highlights:

- Existing database versions 1–8 include legacy migration steps that drop and
  recreate the `missions` table. Those upgrades can lose existing campaign
  rows; do not treat a very old database as safe to upgrade without first
  preserving it and obtaining maintainer guidance.
- The v13→v14 migration normalizes supported Arabic and English purchase
  material values. An unmapped value aborts that migration rather than being
  silently converted.
- The v14→v15 migration applies the approved campaign-status workflow while
  retaining supported legacy `canceled` records.
- The v15→v16 migration adds and normalizes manual mosque-visit ordering.
- Database restore accepts only a structurally compatible database with
  `user_version` 16. Restoring an older backup does not run the normal startup
  migration chain.

If startup reports a migration error or the database is inaccessible:

1. Stop further attempts to upgrade, restore, clear, or reinstall the app.
2. Preserve a copy of the database file and all available backups without
   editing them.
3. Record the app version, device/Android version, database version if known,
   the exact error, and the operation that preceded it. Do not include
   passwords or personal records in a public issue.
4. Contact the maintainer for a recovery plan. Do not manually edit
   `user_version` or run SQL repairs against the only copy.

Migration behavior is implemented in
[`sqlite_service.dart`](../lib/core/database/sqlite_service.dart). The task's
version-by-version notes and known recovery constraints are in
[migration notes](plans/functional_remediation_2026-12-27/evidence/migration-notes.md).

## Product and verification limitations

The current release scope is the local MVP. Cloud synchronization,
maps/GPS, advanced donor and finance workflows, automatic notification
generation, reports/exports, and advanced media documentation are deferred.
Manual visit ordering is supported; map and GPS integration is not.

Automated tests and static analysis do not replace Android device verification.
Use the [release checklist](plans/functional_remediation_2026-12-27/evidence/release-checklist.md)
for the current go/no-go decision and outstanding manual checks. Do not infer
release readiness from a successful local build alone.
