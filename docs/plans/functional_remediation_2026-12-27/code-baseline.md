# Code Baseline — carpets_tasks (2026-12-27)

## Scope and evidence

This is a static inventory for `PLAN-CARPETS-FUNCTIONAL-REMEDIATION` v1.3.0, based on the functional audit and inspection of the source tree. The inspected source revision is `8fca5c482cbb599d94377099b8ad9d9d220933b8`. No application runtime, migration, or device behavior was tested for this baseline.

The audit findings are documented in [the functional audit report](../../functional_audit_2026-12-27/functional_audit_report.md). This inventory records current ownership and architecture; it does not authorize behavioral implementation.

## Architecture map

| Layer/module | State | Main code paths | Baseline observation |
| --- | --- | --- | --- |
| Bootstrap and app shell | Active | `lib/main.dart`, `lib/app.dart`, `lib/init_dependencies.dart` | Startup initializes preferences, dependency injection, then SQLite. `MaterialApp.home` is the execution dashboard. Arabic is the only supported locale; light theme is selected. |
| Core services | Active | `lib/core/database/sqlite_service.dart`, `lib/core/tables/`, `lib/core/localization/`, `lib/core/routing/` | Local SQLite service and shared table definitions are active. `app_router.dart` is entirely commented out and is not the active router. |
| Campaigns | Partial | `lib/features/campaigns/{data,domain,presentation}` | The visible page is the missions page. Mission, donor, mission-donor, and cost-estimate data/domain operations exist, but their full user workflows are not exposed. |
| Human resources | Partial | `lib/features/human_resources/{data,domain,presentation}` | Mosque, worker, and transporter data/use cases exist. The visible UI covers mosques, adding a worker, and the resources list; full CRUD coverage is incomplete. |
| Execution | Partial | `lib/features/execution/{data,domain,presentation}` | Dashboard, mission tasks, task details, worker assignment, and media gallery pages exist. Visit ordering/numbering is not implemented in this baseline. |
| Finances | Partial | `lib/features/finances/{data,domain,presentation}` | Purchase list/form UI exists. Worker/transporter transactions and financial summaries have data/domain operations without corresponding full UI flows. |
| Control | Partial | `lib/features/control/{data,domain,presentation}` | Dashboard, settings, notifications, backup/restore, statistics, and their supporting layers exist. Several settings and notification behaviors are incomplete per the audit. |

Only these five feature directories exist under `lib/features/`: `campaigns`, `control`, `execution`, `finances`, and `human_resources`. There is no active auth, route-planning, reports, donors-only, or purchases-only feature directory.

## Visible page inventory

| Feature | Pages |
| --- | --- |
| Campaigns | `campaigns/presentation/pages/missions_page.dart` |
| Execution | `execution/presentation/pages/dashboard_page.dart`, `mission_tasks_page.dart`, `task_details_page.dart`, `assign_workers_page.dart`, `media_gallery_page.dart` |
| Human resources | `human_resources/presentation/pages/mosques_page.dart`, `add_worker_page.dart`, `resources_page.dart` |
| Finances | `finances/presentation/pages/purchases_list_page.dart`, `purchase_form_page.dart` |
| Control | `control/presentation/pages/dashboard_page.dart`, `notifications_page.dart`, `settings_page.dart` |

The page inventory is based on the files under `lib/features/*/presentation/pages/`; it does not imply that every declared capability is complete.

## Dependency injection

`lib/init_dependencies.dart` registers the core `SqliteService` singleton and initializes five feature containers:

| Registration call | Feature container | Registered responsibilities |
| --- | --- | --- |
| `initHrDependencies()` | `human_resources/hr_injection.dart` | HR datasource, repository, use cases, cubits |
| `initCampaignsDependencies()` | `campaigns/campaigns_injection.dart` | Campaigns datasource, repository, use cases, cubits |
| `initExecutionDependencies()` | `execution/execution_injection.dart` | Execution datasource, repository, use cases, cubits |
| `initFinances()` | `finances/finances_injection.dart` | Finance datasource, repository, use cases, cubits |
| `initControlDependencies()` | `control/control_injection.dart` | Control datasources, repositories, use cases, cubits, shared preferences |

Other injection imports and calls in `init_dependencies.dart` are commented out. They are not active registrations.

## SQLite schema

`SqliteService` owns database initialization, creation, and upgrades. The current schema version is **13**; foreign-key enforcement is enabled when opening the database. `onCreate` creates these 14 tables:

| Data area | Tables |
| --- | --- |
| Campaigns and giving | `missions`, `donors`, `mission_donors`, `cost_estimates` |
| Field resources and execution | `mosques`, `workers`, `transporters`, `mission_tasks`, `mission_task_workers`, `media` |
| Finance | `purchases`, `worker_transactions`, `transporter_transactions` |
| Operations | `notifications` |

The schema defines foreign keys and checks for several relationships and constrained values; upgrades are handled by `_onUpgrade`. Migration behavior has not been runtime-tested. There is no schema table for authentication credentials or ordered/numbered mosque visits in the current baseline.

## Routing and dead paths

- `lib/app.dart` sets `home` directly to `Execution DashboardPage`; it does not configure named `routes`, `onGenerateRoute`, or the `AppRoute.navigatorKey`.
- Active page transitions use Flutter `Navigator` calls with `MaterialPageRoute`.
- `lib/core/routing/app_router.dart` contains only commented-out imports, helpers, and legacy routes. Its referenced legacy feature folders are not present under `lib/features/`.
- No route-planning/visit-order implementation is present. The approved product scope is manual ordering and automatic visit numbering in MVP, tracked as `REQ-024` → `P3-09` (`WAVE-007`) and verified in `P5-02`; maps/GPS are excluded. See [DEC-007](decisions.md#dec-007) and [Q-003](decisions.md#q-003).

## FND ownership map

The paths below identify the primary existing code owners; where the capability does not yet exist, the missing/next owner is explicitly identified rather than presented as implemented.

| Finding | Gap summarized from audit | Primary owner paths |
| --- | --- | --- |
| FND-001 | No login/automatic lock | `lib/main.dart`, `lib/app.dart`, `lib/core/utils/prefs_service.dart`; auth/lock module to be added |
| FND-002 | Restore uses a fixed path without file selection | `lib/features/control/presentation/pages/settings_page.dart`, `lib/features/control/data/datasources/backup_local_data_source_impl.dart`, `lib/features/control/domain/use_cases/restore_database_use_case.dart` |
| FND-003 | Purchase material values conflict with database checks | `lib/features/finances/presentation/pages/purchase_form_page.dart`, `lib/features/finances/data/`, `lib/core/tables/purchases_table.dart`, `lib/core/database/sqlite_service.dart` |
| FND-004 | Critical CRUD flows are missing from UI | `lib/features/campaigns/presentation/pages/missions_page.dart`, `lib/features/human_resources/presentation/pages/{mosques_page,add_worker_page,resources_page}.dart`, corresponding feature cubits/use cases |
| FND-005 | Saved settings do not consistently affect app behavior | `lib/app.dart`, `lib/core/localization/app_locale.dart`, `lib/features/control/presentation/pages/settings_page.dart`, `lib/features/control/presentation/cubit/settings_cubit.dart`, settings datasource |
| FND-006 | Backup export/share/file-selection behavior is missing | `lib/features/control/data/datasources/backup_local_data_source_impl.dart`, backup repository/use cases, `settings_page.dart` |
| FND-007 | Notifications are displayed but not generated/scheduled | `lib/features/control/data/datasources/notifications_local_data_source_impl.dart`, notifications repository/cubit/page |
| FND-008 | Media flow lacks full camera/gallery/watermark behavior | `lib/features/execution/presentation/pages/media_gallery_page.dart`, `lib/features/execution/presentation/cubit/media_cubit.dart`, execution media datasource, `lib/core/tables/media_table.dart` |
| FND-009 | Dashboard/list values can be fixed or misleading | `lib/features/control/presentation/pages/dashboard_page.dart`, `lib/features/execution/presentation/pages/dashboard_page.dart`, `lib/features/control/data/datasources/statistics_local_data_source_impl.dart`, dashboard cubit |
| FND-010 | Reports/costs/donations/transactions lack full user workflows | `lib/features/campaigns/domain/usecases/`, `lib/features/finances/domain/`, corresponding data layers; no full report UI module exists |
| FND-011 | Test coverage is very limited | `test/features/campaigns/presentation/pages/missions_page_test.dart`, `test/features/control/presentation/cubit/dashboard_cubit_test.dart` |
| FND-012 | Product and operational documentation is incomplete | root `README.md` |
| FND-013 | Currency and language behavior is inconsistent with requirements | `lib/core/localization/app_locale.dart`, `lib/core/constants/app_defaults.dart`, control settings, affected purchase/dashboard pages |
| FND-014 | `inProgress` is counted as delayed | `lib/features/control/data/datasources/statistics_local_data_source_impl.dart`, `lib/features/control/data/models/statistics_model.dart` |
| FND-015 | Dead/inactive routes and unconnected use cases remain | `lib/core/routing/app_router.dart`, `lib/init_dependencies.dart`, inactive registrations and presentation gaps across `lib/features/` |

## Test baseline and limits

The source tree contains two Dart test files: the missions-page test and dashboard-cubit test listed above. Their existence is not evidence that tests pass; no tests were run as part of this documentation-only P0 baseline. Runtime, migration, device, and performance behavior remain unverified.
