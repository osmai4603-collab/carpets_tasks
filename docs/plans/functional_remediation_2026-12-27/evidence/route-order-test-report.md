# P3-09 Route Ordering Test Report

- **Date:** 2026-12-28
- **Evidence:** `E-ROUTE-001`
- **Acceptance criteria:** AC-113, AC-114
- **Result:** 10 tests passed, 0 failed
- **Environment:** Local Flutter test environment with SQLite fixtures; no Android device was used.

## Command

```text
flutter test test/core/database/sqlite_service_route_order_migration_test.dart test/features/execution/data/mission_task_route_order_integration_test.dart test/features/execution/presentation/widgets/route_order_section_test.dart test/features/execution/presentation/pages/mission_task_form_dialog_test.dart
```

## Verified behavior

- Reordering persists after closing and reopening the SQLite service, and order changes remain isolated to the selected campaign.
- Active visits are numbered contiguously after insertion, physical deletion, and soft deletion; an invalid reorder leaves the stored order unchanged.
- The v15-to-v16 upgrade preserves existing visits and assigns contiguous route numbers.
- The legacy v13 migration fixture preserves task records, while an invalid fixture exercises the migration rollback path.
- Widget and form tests cover the route-order UI and task form used by the workflow.

The integration suite also includes AC-019 task CRUD/status/quantity checks; those are recorded separately as P3-03 evidence `E-TEST-013`.

## Limitations

These automated tests do not constitute Android device-level verification. AC-105 was subsequently verified by the complete P5-02 run documented in [p5-02-test-report.md](p5-02-test-report.md); no Android device-level verification is claimed.

The latest focused `flutter analyze --no-fatal-infos` run completed successfully with no errors or warnings. It reported three informational `dispose` deprecation notices in `sqlite_service.dart`; the earlier four `void_checks` notices in `execution_repository_impl.dart` no longer reproduce.
