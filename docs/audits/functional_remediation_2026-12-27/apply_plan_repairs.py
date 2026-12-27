from __future__ import annotations

import hashlib
import json
import subprocess
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path('/home/osm/StudioProjects/carpets_tasks')
PLAN_ROOT = ROOT / 'docs/plans/functional_remediation_2026-12-27'
PLAN_PATH = PLAN_ROOT / 'execution-plan.json'
VALIDATOR = ROOT / '.agent/skills/execution-plan-engineering-v3.2.0/execution-plan-engineering/validation/validate_plan.py'
plan = json.loads(PLAN_PATH.read_text(encoding='utf-8'))
now = datetime.now(timezone.utc).isoformat(timespec='seconds').replace('+00:00', 'Z')

# Each task owns only its implementation or planning outputs; shared integration is explicit.
metadata = {
    'P0-01': {
        'owned_paths': ['docs/plans/functional_remediation_2026-12-27/code-baseline.md'],
        'exclusions': ['Behavioral code changes', 'Unrelated refactors'],
        'inputs': ['docs/features.md', 'docs/functional_audit_2026-12-27/functional_audit_report.md', 'lib/', 'test/'],
        'prerequisites': ['Source tree and functional audit report are available.'],
        'completion_condition': 'AC-100 and AC-101 are reviewed and the baseline artifact links every FND to owning code paths.',
    },
    'P0-02': {
        'owner_role': 'Product Owner',
        'owned_paths': ['docs/plans/functional_remediation_2026-12-27/decisions.md', 'docs/plans/functional_remediation_2026-12-27/execution-plan.json', 'docs/plans/functional_remediation_2026-12-27/README.md'],
        'exclusions': ['Implementation work', 'Unrelated refactors'],
        'inputs': ['P0-01 code baseline', 'docs/features.md', 'DEC-001..DEC-007'],
        'prerequisites': ['P0-01 baseline reviewed', 'Product Owner resolves route-planning scope in DEC-007.'],
        'completion_condition': 'AC-030 and AC-111 are reviewed; every decision has an owner, date, disposition, impact, and local approval reference.',
    },
    'P1-01': {
        'owned_paths': ['lib/features/auth/**', 'lib/core/constants/app_prefs.dart', 'lib/core/utils/prefs_service.dart'],
        'exclusions': ['Cloud authentication', 'Multi-user authorization', 'Biometrics'],
        'inputs': ['REQ-001', 'Q-001 decision log', 'existing preferences service'],
        'prerequisites': ['P0-01 and P0-02 are complete; password setup/reset policy is recorded.'],
        'completion_condition': 'AC-001 and AC-002 pass; security review confirms a salted, versioned password KDF and no plaintext verifier.',
    },
    'P1-02': {
        'owned_paths': ['lib/app.dart', 'lib/features/auth/presentation/**', 'lib/features/control/presentation/pages/settings_page.dart'],
        'exclusions': ['Biometric unlock', 'Unrelated navigation refactor'],
        'inputs': ['P1-01 auth service', 'REQ-002', 'REQ-018', 'approved auto-lock duration setting'],
        'prerequisites': ['P1-01 authentication contract is implemented and reviewed.'],
        'completion_condition': 'AC-003 passes for launch, background/foreground, idle timeout, disabled setting, and repeated lock/unlock transitions.',
        'parallel_conditions': ['P1-04 must not edit settings_page.dart; restore UI is isolated behind a widget and integrated by the Tech Lead after both tasks.'],
    },
    'P1-03': {
        'owned_paths': ['lib/features/control/data/datasources/backup_local_data_source_impl.dart', 'lib/features/control/presentation/pages/settings_page.dart', 'pubspec.yaml'],
        'exclusions': ['Cloud backup', 'Automatic background upload'],
        'inputs': ['REQ-004', 'REQ-016', 'Q-002 decision', 'SQLite database path and lifecycle'],
        'prerequisites': ['P0-02 confirms the approved file picker and share mechanisms.'],
        'completion_condition': 'AC-004 and AC-005 pass for a valid timestamped SQLite export and a user-accessible save/share flow.',
    },
    'P1-04': {
        'owned_paths': ['lib/features/control/data/datasources/backup_local_data_source_impl.dart', 'lib/features/control/presentation/cubit/**', 'lib/features/control/presentation/widgets/restore_picker_widget.dart', 'lib/core/database/sqlite_service.dart'],
        'exclusions': ['Database merge', 'Cloud restore'],
        'inputs': ['REQ-004', 'REQ-015', 'DEC-006', 'P1-03 backup contract'],
        'prerequisites': ['P1-03 export/file access contract is complete', 'DEC-006 restore policy is approved.'],
        'completion_condition': 'AC-006 and AC-009 pass for valid, corrupt, incompatible, and inaccessible files; failures preserve the active database and can restore the safety copy.',
        'parallel_conditions': ['Do not edit settings_page.dart; expose a restore picker widget for Tech Lead integration to avoid a shared-file race with P1-02.'],
    },
    'P2-01': {
        'owned_paths': ['lib/core/enums/**', 'lib/features/finances/data/**', 'lib/features/finances/domain/**', 'lib/features/finances/presentation/pages/purchase_form_page.dart', 'lib/core/database/sqlite_service.dart'],
        'exclusions': ['Unrelated finance redesign', 'Deleting or silently coercing unrecognized legacy values'],
        'inputs': ['REQ-005', 'REQ-014', 'REQ-015', 'purchase CHECK constraint', 'representative v13 database fixture'],
        'prerequisites': ['P0-01 schema baseline is reviewed', 'Migration mapping is approved before implementation.'],
        'completion_condition': 'AC-007 and AC-008 pass for every UI material type and for migration from representative v13 data without lost or unmapped rows.',
    },
    'P2-02': {
        'owned_paths': ['lib/features/finances/presentation/pages/purchases_list_page.dart', 'lib/features/finances/presentation/pages/purchase_form_page.dart', 'lib/features/finances/presentation/cubit/**'],
        'exclusions': ['Accounting ledger redesign', 'Advanced reports'],
        'inputs': ['P2-01 material contract', 'DEC-001 currency policy', 'REQ-005', 'REQ-017'],
        'prerequisites': ['P2-01 contract and migration are accepted.'],
        'completion_condition': 'AC-102 passes for create, edit, delete, reload, and totals in the approved currency.',
    },
    'P2-03': {
        'owned_paths': ['lib/app.dart', 'lib/features/control/presentation/cubit/settings_cubit.dart', 'lib/features/control/presentation/pages/settings_page.dart', 'lib/l10n/**'],
        'exclusions': ['Adding unapproved locales', 'Unrelated app-shell refactor'],
        'inputs': ['DEC-001 currency', 'DEC-002 locale', 'REQ-002', 'REQ-017', 'REQ-018'],
        'prerequisites': ['P0-02 settings decisions are recorded', 'P1-02 auto-lock behavior is complete.'],
        'completion_condition': 'AC-023, AC-024, and AC-108 pass after restart and live setting changes; unsupported controls are not presented as effective.',
    },
    'P3-01': {
        'owned_paths': ['lib/features/execution/presentation/pages/dashboard_page.dart', 'lib/features/control/presentation/pages/dashboard_page.dart', 'lib/features/control/data/datasources/statistics_local_data_source_impl.dart', 'test/features/control/**'],
        'exclusions': ['New KPI not defined by an approved source', 'Unrelated dashboard redesign'],
        'inputs': ['REQ-003', 'REQ-017', 'DEC-004', 'P0-01 dashboard baseline'],
        'prerequisites': ['P0-01 is reviewed', 'DEC-004 definition is approved.'],
        'completion_condition': 'AC-010 and AC-011 pass against seeded database cases for each displayed state and total.',
    },
    'P3-02': {
        'owned_paths': ['lib/features/campaigns/presentation/**', 'lib/core/enums/mission_status_enum.dart', 'lib/core/database/sqlite_service.dart', 'test/features/campaigns/**'],
        'exclusions': ['Donor linkage', 'Cost estimates', 'Unrelated campaign redesign'],
        'inputs': ['REQ-006', 'REQ-007', 'DEC-003 status model', 'P0-01 campaign baseline'],
        'prerequisites': ['DEC-003 is approved', 'P3-01 identifies the canonical dashboard and campaign entry point.'],
        'completion_condition': 'AC-012, AC-013, and AC-109 pass for all eight statuses and supported create/edit/delete transitions, including migration compatibility.',
    },
    'P3-03': {
        'owned_paths': ['lib/features/execution/presentation/pages/mission_tasks_page.dart', 'lib/features/execution/presentation/pages/task_details_page.dart', 'lib/features/execution/data/**', 'test/features/execution/**'],
        'exclusions': ['Route planning pending DEC-007', 'Advanced worker payments'],
        'inputs': ['REQ-006', 'REQ-011', 'P3-02 campaign flow', 'P3-05 mosque selector'],
        'prerequisites': ['P3-02 and P3-05 are accepted; route-planning decision does not change task creation contract.'],
        'completion_condition': 'AC-019 passes for task creation, required quantities, status updates, and invalid boundary values against a seeded database.',
    },
    'P3-05': {
        'owned_paths': ['lib/features/human_resources/presentation/pages/mosques_page.dart', 'lib/features/human_resources/presentation/cubit/**', 'lib/features/human_resources/data/**', 'test/features/human_resources/**'],
        'exclusions': ['Route planning UI', 'Unrelated mosque schema changes'],
        'inputs': ['REQ-008', 'P0-01 mosque model baseline', 'existing mosque use cases'],
        'prerequisites': ['P0-01 identifies the active mosque repository and existing data constraints.'],
        'completion_condition': 'AC-015 passes add, edit, delete, search, and constraint-error cases without orphaning linked mission tasks.',
    },
    'P3-06': {
        'owned_paths': ['lib/features/human_resources/presentation/pages/resources_page.dart', 'lib/features/human_resources/presentation/pages/**worker*', 'lib/features/human_resources/presentation/pages/**transporter*', 'lib/features/human_resources/data/**', 'test/features/human_resources/**'],
        'exclusions': ['Donor CRUD', 'Worker/transporter accounting ledger'],
        'inputs': ['REQ-009', 'P0-01 resource schema and repository baseline'],
        'prerequisites': ['P0-01 verifies supported worker/transporter fields and delete constraints.'],
        'completion_condition': 'AC-016 passes add, edit, delete, list, and validation cases for both workers and transporters.',
    },
    'P3-07': {
        'owned_paths': ['lib/features/execution/presentation/pages/assign_workers_page.dart', 'lib/features/execution/presentation/widgets/task_workers_section.dart', 'lib/features/execution/presentation/cubit/**', 'lib/features/execution/data/**', 'test/features/execution/**'],
        'exclusions': ['Advances and transaction ledger', 'Automatic wage calculation unless separately approved'],
        'inputs': ['REQ-010', 'P3-03 mission task flow', 'P3-06 worker CRUD', 'assignment schema constraints'],
        'prerequisites': ['P3-03 and P3-06 are accepted; basic area and earned-amount semantics are defined.'],
        'completion_condition': 'AC-017 and AC-103 pass assignment, editing/removal, duplicate rejection, and persistence after reload.',
        'parallel_conditions': ['Do not edit task_details_page.dart; provide task_workers_section.dart for Tech Lead integration after P3-08.'],
    },
    'P3-08': {
        'owned_paths': ['lib/features/execution/presentation/pages/task_details_page.dart', 'lib/features/execution/presentation/cubit/**', 'lib/features/execution/domain/usecases/**', 'test/features/execution/**'],
        'exclusions': ['New task states beyond DEC-003', 'Unrelated execution redesign'],
        'inputs': ['REQ-011', 'REQ-015', 'P3-03 task creation contract', 'current quantity constraints'],
        'prerequisites': ['P3-03 task flow and accepted quantity semantics are available.'],
        'completion_condition': 'AC-104 passes zero, negative, over-delivery, malformed, and valid boundary cases with actionable errors.',
    },
    'P5-01': {
        'owned_paths': ['test/features/auth/**', 'test/features/control/**', 'docs/plans/functional_remediation_2026-12-27/evidence/**'],
        'exclusions': ['Unimplemented or formally deferred features', 'Performance/load testing'],
        'inputs': ['REQ-001', 'REQ-002', 'REQ-004', 'REQ-016', 'REQ-021', 'P1-01..P1-04', 'P2-03'],
        'prerequisites': ['The covered implementation tasks are accepted and test fixtures are isolated.'],
        'completion_condition': 'AC-027 and AC-028 pass with command logs and a signed device checklist for the approved in-scope security and backup flows.',
    },
    'P5-02': {
        'owned_paths': ['test/features/campaigns/**', 'test/features/human_resources/**', 'test/features/execution/**', 'test/features/finances/**', 'test/features/control/**'],
        'exclusions': ['Deferred P4 flows', 'Unrelated test framework migration'],
        'inputs': ['REQ-003', 'REQ-005', 'REQ-006', 'REQ-008', 'REQ-009', 'REQ-010', 'REQ-011', 'P2-01..P3-08'],
        'prerequisites': ['All implementation tasks referenced by this regression suite are accepted.'],
        'completion_condition': 'AC-105 passes in a clean test run and the report enumerates each covered criterion and any excluded deferred flow.',
    },
    'P5-03': {
        'title': 'Device verification for backup and settings',
        'owned_paths': ['docs/plans/functional_remediation_2026-12-27/evidence/android-device-checklist.md', 'docs/plans/functional_remediation_2026-12-27/evidence/device-logs/**'],
        'exclusions': ['Media capture', 'Automatic notifications', 'Unresolved route planning'],
        'inputs': ['REQ-001', 'REQ-002', 'REQ-016', 'REQ-017', 'REQ-021', 'P1-02', 'P1-03', 'P2-03'],
        'prerequisites': ['P1-02, P1-03, and P2-03 are accepted; supported Android device/emulator is available.'],
        'completion_condition': 'AC-106 and AC-110 pass with device model, OS version, build revision, steps, results, and failure logs recorded.',
    },
    'P6-01': {
        'owned_paths': ['docs/plans/functional_remediation_2026-12-27/evidence/verification-log.md', 'docs/plans/functional_remediation_2026-12-27/evidence/release-checklist.md'],
        'exclusions': ['Store publication', 'Unrelated CI/CD changes'],
        'inputs': ['REQ-015', 'REQ-021', 'P5-01', 'P5-02', 'P5-03'],
        'prerequisites': ['All in-scope implementation and verification tasks are accepted; migration fixture is available.'],
        'completion_condition': 'AC-107 passes and verification-log.md records exact command, tool version, exit code, and any environment limitation.',
    },
    'P6-02': {
        'owned_paths': ['README.md', 'docs/runbook.md', 'docs/plans/functional_remediation_2026-12-27/evidence/migration-notes.md'],
        'exclusions': ['User-facing feature implementation', 'Store release operations'],
        'inputs': ['REQ-022', 'P6-01 verification results', 'approved backup/restore behavior', 'migration notes'],
        'prerequisites': ['P6-01 results and all release limitations are available.'],
        'completion_condition': 'AC-029 passes a cold-start review by a developer unfamiliar with the repository, including backup, restore, reset, and migration recovery steps.',
    },
}

deliverables = {
    'P0-01': ['code-baseline.md with module state, ownership paths, and FND mapping.'],
    'P0-02': ['decision log with durable references and explicit Q-003 status.', 'manifest and README scope/traceability update.'],
    'P1-01': ['Local authentication service and first-run/change-password flows.', 'documented password KDF parameters and reset procedure.'],
    'P1-02': ['Lock screen and lifecycle auto-lock integration.', 'automated launch, resume, timeout, and disabled-setting tests.'],
    'P1-03': ['Timestamped, readable SQLite backup export.', 'user-accessible save/share flow and device evidence.'],
    'P1-04': ['Restore picker widget and validated atomic restore/rollback service.', 'integration tests for corrupt, incompatible, and failed restore cases.'],
    'P2-01': ['Single material-type mapping across UI/domain/database.', 'v13 migration fixture, preservation comparison, and rollback result.'],
    'P2-02': ['Purchase list/form totals that update after CRUD in the approved currency.', 'focused widget or cubit tests.'],
    'P2-03': ['Applied theme/locale/settings state across the app shell.', 'tests for restart and live setting changes.'],
    'P3-01': ['One canonical dashboard and data-derived KPI definitions.', 'statistics and dashboard regression tests.'],
    'P3-02': ['Mission create/edit/delete and approved eight-state workflow.', 'migration and UI tests for persisted state transitions.'],
    'P3-03': ['Mission-task creation flow linked to campaign and mosque.', 'integration tests for valid and invalid quantities.'],
    'P3-05': ['Mosque create/read/update/delete flows with linked-record policy.', 'mosque CRUD tests.'],
    'P3-06': ['Worker and transporter CRUD flows.', 'CRUD and validation tests for both entity types.'],
    'P3-07': ['Worker assignment panel with edit/remove and duplicate handling.', 'assignment persistence tests.'],
    'P3-08': ['Task quantity/status validation with actionable errors.', 'boundary and regression tests.'],
    'P5-01': ['Automated security/backup suites and signed manual checklist.', 'current command and scenario evidence.'],
    'P5-02': ['CRUD regression suites linked to the in-scope acceptance criteria.', 'test run report with deferred cases listed separately.'],
    'P5-03': ['Android backup/settings device checklist and run log.', 'device/OS/build identity and observed results.'],
    'P6-01': ['Static-analysis/test verification log and release checklist.', 'explicit residual blockers and release decision.'],
    'P6-02': ['Current README and operator runbook.', 'migration and backup/restore recovery notes.'],
}

for task in plan['tasks']:
    fields = metadata[task['task_id']]
    task.update(fields)
    task['deliverables'] = deliverables[task['task_id']]
    size = task.get('size', 'M')
    ranges = {'S': '1-2 engineer-days', 'M': '2-4 engineer-days', 'L': '4-7 engineer-days'}
    task['effort'] = {
        'estimated_range': ranges.get(size, '2-4 engineer-days'),
        'confidence': 'LOW',
        'basis': 'Relative estimate only; team velocity, capacity, and external wait times are not yet known.',
    }
    task.pop('risk_assessment', None)

# Keep one canonical product decision record and capture the unresolved source requirement explicitly.
plan['plan_version'] = '1.2.0'
plan['updated_at'] = now
plan['status'] = 'READY_WITH_OPEN_ITEMS'
for source in plan['sources']:
    if source['source_id'] == 'SRC-002':
        source['limitations'] = ['Conflicts on currency, status, and language are recorded in decisions.md; feature 08 route-planning scope remains open as DEC-007.']

req007 = next(item for item in plan['requirements'] if item['requirement_id'] == 'REQ-007')
req007['statement'] = 'دعم حقول الحملة الأساسية (الاسم/الوصف/الميزانية/الحالة) ضمن MVP؛ ربط المتبرعين متطلب منفصل مؤجل في REQ-012.'
req007['disposition_reason'] = 'حقول الحملة الأساسية داخل MVP؛ ربط المتبرعين مشمول في REQ-012 المؤجل وفق DEC-005.'
req007['approval_reference'] = 'docs/plans/functional_remediation_2026-12-27/decisions.md#DEC-005'

for req in plan['requirements']:
    if req['requirement_id'] in {'REQ-012', 'REQ-013', 'REQ-019', 'REQ-020'}:
        req['scope'] = 'OUT_OF_SCOPE_APPROVED'
        req['status'] = 'OUT_OF_SCOPE_APPROVED'
        req['approval_reference'] = 'docs/plans/functional_remediation_2026-12-27/decisions.md#DEC-005'

new_req = {
    'requirement_id': 'REQ-024',
    'parent_requirement_id': None,
    'original_text': 'ميزة 08: ترتيب يدوي للمساجد/الزيارات وترقيم المسار؛ تكامل الخرائط لاحق.',
    'source_locator': 'docs/features.md feature 08; docs/functional_audit_2026-12-27/functional_audit_report.md FR-036',
    'statement': 'إصدار قرار موثق يحدد إدراج ترتيب المساجد اليدوي وترقيم الزيارات في MVP أو تأجيلهما بموافقة صريحة.',
    'type': 'FUNCTIONAL',
    'priority': 'SHOULD',
    'scope': 'IN_SCOPE',
    'status': 'IN_SCOPE',
    'source_ids': ['SRC-001', 'SRC-002'],
    'task_ids': ['P0-02'],
    'acceptance_criterion_ids': ['AC-111'],
    'disposition_reason': 'المطلوب في هذه الخطة هو حسم النطاق وتوثيقه؛ تنفيذ ميزة تخطيط المسار لا يبدأ قبل قرار DEC-007.',
    'approval_reference': None,
}
existing_req = next((req for req in plan['requirements'] if req['requirement_id'] == 'REQ-024'), None)
if existing_req is None:
    plan['requirements'].append(new_req)
else:
    existing_req.update(new_req)

p002 = next(task for task in plan['tasks'] if task['task_id'] == 'P0-02')
p002['requirement_ids'] = sorted(set(p002['requirement_ids'] + ['REQ-024']))
if not any(ac['criterion_id'] == 'AC-111' for ac in p002['acceptance_criteria']):
    p002['acceptance_criteria'].append({
        'criterion_id': 'AC-111',
        'statement': 'DEC-007 يحسم نطاق تخطيط المسار؛ إن أُجل، يسجل المالك والسبب والأثر وموعد إعادة النظر دون إسقاط REQ-024.',
        'requirement_ids': ['REQ-024'],
        'verification_method': 'review',
        'verification_procedure': 'تحقق من قرار Product Owner المعتمد في decisions.md وأن التتبع يعكس include أو approved deferral.',
        'evidence_artifacts': ['E-PLAN-002'],
        'pass_criteria': 'قرار واحد واضح ومعتمد، وتحديث scope/status/acceptance mapping ومراحل الخطة تبعًا له.',
        'expected_evidence': 'قرار DEC-007 مؤرخ بمالك وموافقة محلية قابلة للفحص، مع تحديث manifest ومصفوفة التتبع.',
    })

p201 = next(task for task in plan['tasks'] if task['task_id'] == 'P2-01')
p201['completion_condition'] = 'AC-007, AC-008, and AC-112 pass for every UI material type, CRUD updates, and migration from representative v13 data without lost or unmapped rows.'
if not any(ac['criterion_id'] == 'AC-112' for ac in p201['acceptance_criteria']):
    p201['acceptance_criteria'].append({
        'criterion_id': 'AC-112',
        'statement': 'ترحيل قاعدة v13 ببيانات مشتريات ممثلة يحافظ على عدد السجلات والقيم والمعرّفات؛ القيم غير المعروفة توقف الترحيل دون فقد.',
        'requirement_ids': ['REQ-015'],
        'verification_method': 'integration',
        'verification_procedure': 'شغّل migration على fixture v13 قبل/بعد، وقارن عدد السجلات والقيم، واختبر قيمة material غير معروفة ومسار rollback.',
        'evidence_artifacts': ['E-CODE-005'],
        'pass_criteria': 'لا حذف/إسقاط صامت؛ الترحيل الناجح يحافظ على السجلات، والفشل يعيد النسخة السابقة أو يوقف العملية بأمان.',
        'expected_evidence': 'Migration test report مع بصمات fixture والنتائج وبيان rollback.',
    })

for phase in plan['phases']:
    phase['requirement_ids'] = sorted({rid for task in plan['tasks'] if task['phase_id'] == phase['phase_id'] for rid in task['requirement_ids']})
if 'REQ-024' not in next(p for p in plan['phases'] if p['phase_id'] == 'P0')['requirement_ids']:
    next(p for p in plan['phases'] if p['phase_id'] == 'P0')['requirement_ids'].append('REQ-024')
p4 = next(p for p in plan['phases'] if p['phase_id'] == 'P4')
p4['requirement_ids'] = ['REQ-012', 'REQ-013', 'REQ-019', 'REQ-020']

# Derive requirement links from task and acceptance-criterion records, avoiding stale IDs.
all_task_ids = {task['task_id'] for task in plan['tasks']}
for req in plan['requirements']:
    if req['requirement_id'] == 'REQ-024':
        continue
    linked_tasks = [task for task in plan['tasks'] if req['requirement_id'] in task['requirement_ids']]
    req['task_ids'] = [task['task_id'] for task in linked_tasks]
    req['acceptance_criterion_ids'] = sorted({
        ac['criterion_id']
        for task in linked_tasks
        for ac in task['acceptance_criteria']
        if req['requirement_id'] in ac['requirement_ids']
    })

# Align decision references with the durable in-plan decision record.
for decision in plan['decisions']:
    decision['approval_reference'] = f"docs/plans/functional_remediation_2026-12-27/decisions.md#{decision['decision_id']}"
for question in plan['open_questions']:
    question['approval_reference'] = f"docs/plans/functional_remediation_2026-12-27/decisions.md#{question['question_id']}"
if not any(d['decision_id'] == 'DEC-007' for d in plan['decisions']):
    plan['decisions'].append({
        'decision_id': 'DEC-007',
        'status': 'OPEN',
        'statement': 'حسم إدراج الترتيب اليدوي للمساجد وترقيم المسار في MVP أو تأجيله بموافقة صريحة؛ تكامل الخرائط مؤجل.',
        'impact': 'REQ-024, P3 mosque/task flows, schedule and acceptance criteria.',
        'owner_role': 'Product Owner',
        'approval_reference': None,
    })
if not any(q['question_id'] == 'Q-003' for q in plan['open_questions']):
    plan['open_questions'].append({
        'question_id': 'Q-003',
        'question': 'هل يشمل MVP ترتيبًا يدويًا للمساجد/الزيارات وترقيم المسار أم يؤجل؟',
        'impact': 'يحدد نطاق REQ-024 ومرحلة التنفيذ والموجة ومعيار القبول.',
        'owner_role': 'Product Owner',
        'status': 'OPEN',
        'decision_trigger': 'قبل اعتماد baseline وقبل بدء أي تنفيذ لتخطيط المسار.',
        'answer': None,
        'approval_reference': None,
    })

# Do not claim gates passed merely because their status was present in an older draft.
blocked_gate_notes = {
    'PG1': 'REQ-024 route-planning scope is unresolved; source-to-requirement disposition is not complete.',
    'PG6': 'Acceptance trace for REQ-024 depends on approved DEC-007.',
    'PG8': 'A product decision remains open; baseline approval is not permitted yet.',
}
for gate in plan['planning_readiness_gates']:
    gate['checked_at'] = None
    gate['reviewer'] = None
    gate['evidence_refs'] = []
    if gate['gate_id'] in blocked_gate_notes:
        gate['status'] = 'BLOCKED'
        gate['blockers'] = [blocked_gate_notes[gate['gate_id']]]
        gate['decision_basis'] = 'Readiness review after remediation; awaiting the named product decision.'
    else:
        gate['status'] = 'NOT_RUN'
        gate['blockers'] = []
        gate['decision_basis'] = 'Must be independently re-evaluated against the revised plan before baseline approval.'

risk_controls = {
    'RISK-001': ('Stop restore/migration on any validation, backup, swap, or reopen failure; preserve the active database and recover from the verified safety copy before resuming.', 'HIGH until a representative restore and rollback have passed independent verification.'),
    'RISK-002': ('Abort migration on an unmapped material value; preserve the v13 database and restore the pre-migration copy.', 'MEDIUM after mapping tests and a successful rollback test.'),
    'RISK-003': ('Freeze only tasks dependent on the unresolved decision; proceed with independent tasks and escalate to Product Owner at the decision trigger.', 'LOW after DEC-007 is recorded and dependent scope is replanned.'),
    'RISK-004': ('Keep one canonical dashboard entry point; revert the integration change and rerun navigation tests if regression appears.', 'MEDIUM until the consolidated dashboard passes regression tests.'),
    'RISK-005': ('Do not claim the device flow succeeded; block the affected platform path and document supported alternatives until permission behavior is fixed.', 'MEDIUM until device checks pass on the supported Android matrix.'),
    'RISK-006': ('Stop merge/release on a failed required suite; retain the exact test log and require the task owner to fix or explicitly disposition it.', 'MEDIUM until critical workflow regression coverage is stable.'),
}
for risk in plan['risks']:
    risk['contingency'], risk['residual_risk'] = risk_controls[risk['risk_id']]
    risk['factor_rationale'] = {
        'impact': 'Assessed against the stated user/workflow consequence.',
        'reversibility': 'Assessed against the documented backup, rollback, or forward-fix path.',
        'data_sensitivity': 'Assessed against local operational and financial records stored by the app.',
        'scope': 'Assessed against the number of affected modules and platform boundaries.',
        'uncertainty': 'Assessed against unverified code paths, decisions, and runtime behavior.',
        'concurrency_external_effects': 'Assessed against shared files, database writes, and external/device effects.',
    }
if 'production_data_deletion' in next(r for r in plan['risks'] if r['risk_id'] == 'RISK-002').get('hard_escalation_triggers', []):
    next(r for r in plan['risks'] if r['risk_id'] == 'RISK-002')['hard_escalation_triggers'].remove('production_data_deletion')
risk_002 = next(r for r in plan['risks'] if r['risk_id'] == 'RISK-002')
risk_002['weighted_score'] = 3.0
risk_002['level'] = 'HIGH'

for evidence in plan['evidence_registry']:
    if evidence['evidence_id'] in {'E-PLAN-001', 'E-PLAN-002'}:
        evidence['code_revision'] = hashlib.sha256((PLAN_ROOT / evidence['locator']).read_bytes()).hexdigest()
        evidence['limitations'] = ['Current planning artifact; static review only; not runtime or migration verification.']
        if evidence['evidence_id'] == 'E-PLAN-001':
            evidence['acceptance_criterion_ids'] = ['AC-100', 'AC-101']
        else:
            evidence['acceptance_criterion_ids'] = ['AC-030', 'AC-111']

if not any(entry.get('version') == '1.2.0' for entry in plan['change_log']):
    plan['change_log'].append({
        'version': '1.2.0',
        'date': now[:10],
        'summary': 'Audit remediation: clarified canonical status, task contracts, evidence links, risk controls, and explicit unresolved route-planning scope.',
        'impacted_ids': ['ALL', 'REQ-024', 'DEC-007', 'Q-003', 'PG0-PG8'],
    })

# Keep only task-level references to the calibrated, centrally owned risk records.
for task in plan['tasks']:
    task.pop('risk_assessment', None)

PLAN_PATH.write_text(json.dumps(plan, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
result = subprocess.run(['python3', str(VALIDATOR), str(PLAN_PATH)], cwd=ROOT, text=True, capture_output=True)
print(result.stdout)
print(result.stderr)
raise SystemExit(result.returncode)
