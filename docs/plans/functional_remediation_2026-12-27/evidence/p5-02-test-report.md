# P5-02 CRUD/Flow Regression Test Report

- **Date:** 2026-12-28
- **Evidence:** `E-TEST-002`
- **Acceptance criterion:** AC-105
- **Result:** 85 tests passed, 0 failed, across all 31 Dart test files in `test/`
- **Environment:** Current worktree; Flutter test runner on Linux x64

## Command

```text
flutter test
```

## Requirement coverage

| Requirement | Covered behavior | Test suites |
| --- | --- | --- |
| REQ-003 | Dashboard statistics and KPI rendering/navigation | `test/features/control/data/datasources/statistics_local_data_source_impl_test.dart`, `test/features/control/presentation/cubit/dashboard_cubit_test.dart`, `test/features/control/presentation/pages/dashboard_navigation_test.dart`, `test/features/execution/presentation/widgets/dashboard_statistics_section_test.dart` |
| REQ-005 | Purchase model, persistence/CRUD, and legacy-data migration | `test/features/finances/data/purchase_model_test.dart`, `test/features/finances/data/purchase_persistence_integration_test.dart`, `test/core/database/sqlite_service_purchase_migration_test.dart` |
| REQ-006 | Campaign create/edit/delete, workflow status, and migration | `test/features/campaigns/data/mission_persistence_integration_test.dart`, `test/features/campaigns/presentation/pages/missions_page_test.dart`, `test/core/database/sqlite_service_mission_status_migration_test.dart` |
| REQ-008 | Mosque CRUD, search, persistence, and linked-task delete constraint | `test/features/human_resources/data/mosque_persistence_integration_test.dart`, `test/features/human_resources/presentation/cubit/mosques_cubit_test.dart`, `test/features/human_resources/presentation/pages/mosques_page_test.dart` |
| REQ-009 | Worker/transporter CRUD, forms, validation, and persistence | `test/features/human_resources/data/worker_transporter_persistence_integration_test.dart`, `test/features/human_resources/presentation/cubit/workers_cubit_test.dart`, `test/features/human_resources/presentation/cubit/transporters_cubit_test.dart`, `test/features/human_resources/presentation/pages/resource_forms_submission_test.dart`, `test/features/human_resources/presentation/pages/resources_crud_validation_test.dart` |
| REQ-010 | Task worker assignment, edit/removal, duplicate handling, and persistence | `test/features/execution/data/mission_task_worker_assignment_integration_test.dart`, `test/features/execution/data/mission_task_route_order_integration_test.dart` |
| REQ-011 | Mission-task form, delivered quantities, status updates, and validation | `test/features/execution/presentation/pages/mission_task_form_dialog_test.dart`, `test/features/execution/presentation/pages/delivered_quantities_dialog_test.dart`, `test/features/execution/data/mission_task_route_order_integration_test.dart` |
| REQ-015 | SQLite constraints, migrations, data preservation, and rollback | `test/core/database/sqlite_service_purchase_migration_test.dart`, `test/core/database/sqlite_service_mission_status_migration_test.dart`, `test/core/database/sqlite_service_route_order_migration_test.dart` |
| REQ-024 | Route ordering UI, campaign isolation, sequential visit numbering, and migration | `test/features/execution/presentation/widgets/route_order_section_test.dart`, `test/features/execution/data/mission_task_route_order_integration_test.dart`, `test/core/database/sqlite_service_route_order_migration_test.dart` |
| REQ-021 | Automated regression gate | Complete `flutter test` run over all 31 test files |

**AC-105: PASS.** The regression run includes the campaign, mosque, task, purchase, resource, dashboard, assignment, route-order, and migration suites. Route ordering remains covered by AC-113/114 integration and migration tests.

## Deferred and unverified cases

- No Android device-level verification was performed. Manual authentication/backup scenarios tracked by P5-01 and backup/settings device checks tracked by P5-03 are not established by this automated run.
- Deferred P4 flows remain excluded, including donations and advanced finance, advanced media/watermarking, generated notifications, and advanced reports/export, as defined by DEC-005.
- Performance/load testing is outside P5 scope.
