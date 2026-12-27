# Code Baseline — carpets_tasks (2026-12-27)

## Scope

Static code-level baseline for `PLAN-CARPETS-FUNCTIONAL-REMEDIATION`, based on audit report and source inspection.

## Module map

| Module | Status | Key paths | Notes |
| --- | --- | --- | --- |
| App bootstrap | Active | `lib/main.dart`, `lib/app.dart`, `lib/init_dependencies.dart` | No auth gate; MaterialApp fixed light/Arabic. |
| Core DB | Active | `lib/core/database/sqlite_service.dart`, `lib/core/tables/*` | SQLite v13, FK ON, CHECK constraints. |
| Routing | Dead/disabled | `lib/core/routing/app_router.dart` | Fully commented out. |
| Campaigns | Partial | `lib/features/campaigns/{data,domain,presentation}` | Read/filter UI; CRUD usecases exist. |
| Execution | Partial | `lib/features/execution/{data,domain,presentation}` | Dashboard/tasks/task details/assign/media. |
| Human resources | Partial | `lib/features/human_resources/{data,domain,presentation}` | Mosques/workers add/list; transporters list. |
| Finances | Partial | `lib/features/finances/{data,domain,presentation}` | Purchases UI; transactions usecases no UI. |
| Control | Partial | `lib/features/control/{data,domain,presentation}` | Settings/backup/notifications/dashboard duplicate. |

## Critical code findings

- Restore path hardcoded in `lib/features/control/presentation/pages/settings_page.dart` (`local_backup.db`).
- Backup copies DB in `lib/features/control/data/datasources/backup_local_data_source_impl.dart`.
- Purchase material UI values conflict with DB CHECK in `lib/features/finances/presentation/pages/purchase_form_page.dart` and `lib/core/database/sqlite_service.dart`.
- Notifications datasource read/update/delete only: `lib/features/control/data/datasources/notifications_local_data_source_impl.dart`.
- Statistics maps inProgress to delayed: `lib/features/control/data/datasources/statistics_local_data_source_impl.dart`.

## FND ownership map

| FND | Primary owner files |
| --- | --- |
| FND-001 | `lib/app.dart`, `lib/main.dart`, settings/auth files to be added |
| FND-002 | `lib/features/control/presentation/pages/settings_page.dart`, backup datasource/cubit/usecase |
| FND-003 | `lib/features/finances/presentation/pages/purchase_form_page.dart`, purchases datasource/model, `lib/core/database/sqlite_service.dart` |
| FND-004 | campaigns/HR/resources pages + cubits/usecases |
| FND-005 | `lib/app.dart`, settings cubit/datasource/page |
| FND-006 | backup datasource/settings page |
| FND-007 | notifications datasource/cubit/pages |
| FND-008 | `lib/features/execution/presentation/pages/media_gallery_page.dart` |
| FND-009/014 | dashboard pages, statistics datasource |
| FND-010 | campaigns/finances domain+data without UI |
| FND-011 | `test/` |
| FND-012 | `README.md` |
| FND-015 | router/init_dependencies/dead modules |

## Test baseline

- `test/features/campaigns/presentation/pages/missions_page_test.dart`
- `test/features/control/presentation/cubit/dashboard_cubit_test.dart`
- No execution evidence in this baseline.
