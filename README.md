# Carpets Tasks

A local-first Flutter app for managing mosque carpet-installation campaigns and
their field work. The app stores its operational data in SQLite on the device;
there is no backend or cloud synchronization.

## Quick start

Requirements:

- Flutter stable (the Android CI workflow uses Flutter 3.44.6).
- Dart SDK `^3.11.5` (provided by Flutter).
- Java 17 and the Android SDK to build or run on Android.

```sh
flutter doctor -v
flutter pub get
flutter devices
flutter run
```

On first launch, set an app password. The password is stored as a local
PBKDF2-SHA256 verifier in shared preferences; it does not encrypt the SQLite
database. See the [operator runbook](docs/runbook.md) for development,
backup/restore, password-reset, migration, and recovery procedures.

## Checks and Android builds

```sh
flutter analyze
flutter test
flutter build apk --debug
```

For a release-mode APK:

```sh
flutter build apk --release
```

The repository's **Build Android Release APK** workflow runs on pushes and pull
requests to `main` and can also be started manually from GitHub Actions. It
uploads `carpets-tasks-release-apk` for 14 days. The current Android Gradle
configuration signs release builds with the debug key; do not distribute those
builds as production releases. See the runbook for the release limitation and
readiness status.

## Current workflows and scope

The app provides local workflows for campaigns, mosques, workers and
transporters, mosque-task execution, purchase records, settings, and database
backup/restore. Dashboard, campaigns, mosques, resources, and notifications
are available from the main navigation; Settings is opened from the dashboard.
Some database entities are present without a corresponding in-scope user
workflow.

This is an Android, single-device, offline-first MVP. Cloud sync, maps/GPS,
advanced finance and donor workflows, automatic notification generation,
reports/exports, and advanced media documentation are not part of the current
release scope. See [the runbook](docs/runbook.md) for the operational
limitations and recovery guidance.

## Plan and verification records

The functional-remediation plan and current verification evidence are in
[`docs/plans/functional_remediation_2026-12-27/`](docs/plans/functional_remediation_2026-12-27/).
The [P6-02 documentation review](docs/plans/functional_remediation_2026-12-27/evidence/p6-02-documentation-review.md)
records the documentation evidence and the remaining task dependency.
