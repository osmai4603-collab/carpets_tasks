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

plan['plan_version'] = '1.3.0'
plan['updated_at'] = now
plan['status'] = 'READY_WITH_OPEN_ITEMS'

req = next(item for item in plan['requirements'] if item['requirement_id'] == 'REQ-024')
req.update({
    'statement': 'تمكين ترتيب يدوي لمساجد/زيارات الحملة مع حفظ الترتيب وترقيم الزيارات تلقائيًا؛ تكامل الخرائط وGPS خارج النطاق الحالي.',
    'scope': 'IN_SCOPE',
    'status': 'CAPTURED',
    'task_ids': ['P0-02', 'P3-09'],
    'acceptance_criterion_ids': ['AC-111', 'AC-113', 'AC-114'],
    'disposition_reason': 'DEC-007 approved: manual ordering and numbering are included; map/GPS integration is deferred.',
    'approval_reference': 'docs/plans/functional_remediation_2026-12-27/decisions.md#DEC-007',
})

p002 = next(task for task in plan['tasks'] if task['task_id'] == 'P0-02')
p002['prerequisites'] = ['P0-01 baseline reviewed; DEC-001..007 and Q-001..003 decisions are recorded.']
p002['completion_condition'] = 'AC-030 and AC-111 pass; all product scope decisions are captured in the local decision record.'
p002['acceptance_criteria'] = [
    ac for ac in p002['acceptance_criteria'] if ac['criterion_id'] != 'AC-111'
] + [{
    'criterion_id': 'AC-111',
    'statement': 'قرار Product Owner المعتمد يدرج الترتيب اليدوي وترقيم الزيارات في MVP ويستبعد تكامل الخرائط/GPS.',
    'requirement_ids': ['REQ-024'],
    'verification_method': 'review',
    'verification_procedure': 'تحقق من DEC-007 وQ-003 في decisions.md ومن انعكاسهما في نطاق REQ-024 والمهمة P3-09.',
    'evidence_artifacts': ['E-PLAN-002'],
    'pass_criteria': 'DEC-007 APPROVED وQ-003 RESOLVED، مع task وACs وموجة تنفيذ قابلة للتتبع.',
    'expected_evidence': 'قرار محلي مؤرخ وموقع بالمالك؛ manifest ومصفوفة التتبع متوافقة.',
}]

p309 = {
    'task_id': 'P3-09',
    'phase_id': 'P3',
    'title': 'Manual mosque route ordering and visit numbering',
    'problem': 'Feature 08 declares manual route ordering and automatic numbering, but no persisted route-order workflow is planned.',
    'objective': 'Allow a user to order mosque visits within a campaign and persist contiguous visit numbers without map/GPS integration.',
    'deliverables': [
        'Route-order control in the campaign mosque-task list with persisted order.',
        'SQLite migration and rollback behavior for route sequence data.',
        'Widget/integration tests for reorder, insertion, deletion, reload, and migration.',
    ],
    'scope': {
        'included': ['Manual drag/reorder of mosque visits within one campaign', 'Stable persistence and automatic contiguous numbering', 'Migration from current SQLite v13 schema'],
        'excluded': ['Google Maps, GPS navigation, route optimization, external map APIs'],
    },
    'requirement_ids': ['REQ-024', 'REQ-015'],
    'acceptance_criteria': [
        {
            'criterion_id': 'AC-113',
            'statement': 'يمكن إعادة ترتيب زيارات المساجد يدويًا داخل الحملة ويحفظ الترتيب بعد إعادة فتح التطبيق.',
            'requirement_ids': ['REQ-024'],
            'verification_method': 'integration',
            'verification_procedure': 'أنشئ ثلاث زيارات، أعد ترتيبها، أعد تحميل الشاشة والتطبيق، ثم تحقق من بقاء نفس الترتيب.',
            'evidence_artifacts': ['E-ROUTE-001'],
            'pass_criteria': 'الترتيب محفوظ لكل حملة ولا يتسرب إلى حملة أخرى.',
            'expected_evidence': 'اختبار integration مع ترتيب قبل/بعد وسجل قاعدة بيانات fixture.',
        },
        {
            'criterion_id': 'AC-114',
            'statement': 'تظل أرقام الزيارة متصلة وفريدة بعد الإضافة والحذف وإعادة الترتيب؛ migration من v13 لا يفقد سجلات المهام.',
            'requirement_ids': ['REQ-024', 'REQ-015'],
            'verification_method': 'integration',
            'verification_procedure': 'اختبر insertion/deletion/reorder وmigration على v13 fixture مع مقارنة عدد السجلات وrollback.',
            'evidence_artifacts': ['E-ROUTE-001'],
            'pass_criteria': 'الأرقام 1..N فريدة لكل حملة، وسجلات v13 محفوظة؛ يفشل الترحيل بأمان عند fixture غير صالح.',
            'expected_evidence': 'Migration and route-order test report مع نتائج المقارنة والrollback.',
        },
    ],
    'depends_on': [
        {'task_id': 'P0-02', 'type': 'APPROVAL', 'reason': 'DEC-007 approves route ordering in MVP.', 'completion_condition': 'DEC-007 is APPROVED and Q-003 is RESOLVED.'},
        {'task_id': 'P3-03', 'type': 'TECHNICAL', 'reason': 'Route order is applied to persisted mosque visits.', 'completion_condition': 'P3-03 task creation contract is accepted.'},
        {'task_id': 'P3-05', 'type': 'TECHNICAL', 'reason': 'The route selects existing mosque records.', 'completion_condition': 'P3-05 mosque CRUD contract is accepted.'},
    ],
    'parallel_classification': 'SEQUENTIAL_REQUIRED',
    'parallel_conditions': [],
    'completion_evidence_refs': [],
    'verified_acceptance_criterion_ids': [],
    'conflict_domains': ['mission-task-data', 'route-order-ui', 'sqlite-schema'],
    'owned_paths': [
        'lib/features/execution/presentation/pages/mission_tasks_page.dart',
        'lib/features/execution/presentation/widgets/route_order_section.dart',
        'lib/features/execution/data/**',
        'lib/features/execution/domain/**',
        'lib/core/database/sqlite_service.dart',
        'test/features/execution/**',
    ],
    'owner_role': 'Flutter Engineer',
    'exclusions': ['Google Maps/GPS integration', 'Automated route optimization'],
    'inputs': ['REQ-024', 'REQ-015', 'DEC-007', 'P3-03 task flow', 'P3-05 mosque data', 'SQLite v13 schema'],
    'prerequisites': ['P0-02 is complete', 'P3-03 and P3-05 are accepted', 'Migration fixture from v13 is available.'],
    'completion_condition': 'AC-113 and AC-114 pass for isolated campaigns, contiguous numbering, v13 migration, and rollback behavior.',
    'effort': {'size': 'M', 'estimated_range': '3-5 engineer-days', 'confidence': 'LOW', 'basis': 'Relative estimate; current mission-task schema and UI interactions need implementation discovery.'},
    'risk_ids': ['RISK-001'],
    'status': 'NOT_STARTED',
    'size': 'M',
}
if not any(task['task_id'] == 'P3-09' for task in plan['tasks']):
    insert_at = next(i + 1 for i, task in enumerate(plan['tasks']) if task['task_id'] == 'P3-08')
    plan['tasks'].insert(insert_at, p309)
else:
    existing = next(task for task in plan['tasks'] if task['task_id'] == 'P3-09')
    existing.update(p309)

# Rebuild the wave index from task membership so rerunning this transformation is safe.
wave_plan = [
    ('WAVE-000', ['P0-01'], 'Baseline code study'),
    ('WAVE-001', ['P0-02'], 'Product decisions'),
    ('WAVE-002', ['P1-01', 'P1-03', 'P2-01', 'P3-05', 'P3-06'], 'Independent starters'),
    ('WAVE-003', ['P1-02', 'P1-04', 'P2-02'], 'Dependent safety and purchase fixes'),
    ('WAVE-004', ['P2-03', 'P3-01'], 'Settings and dashboard'),
    ('WAVE-005', ['P3-02'], 'Mission CRUD'),
    ('WAVE-006', ['P3-03'], 'Mission task creation'),
    ('WAVE-007', ['P3-09'], 'Persisted route ordering and visit numbering'),
    ('WAVE-008', ['P3-07', 'P3-08'], 'Assignments and task validation'),
    ('WAVE-009', ['P5-01', 'P5-02'], 'Automated regression verification'),
    ('WAVE-010', ['P5-03'], 'Device verification for backup and settings'),
    ('WAVE-011', ['P6-01'], 'Static analysis and release checklist'),
    ('WAVE-012', ['P6-02'], 'README and runbook'),
]
existing_by_members = {}
for wave in plan['schedule_waves']:
    members = frozenset(wave.get('task_ids', []))
    if members and members not in existing_by_members:
        existing_by_members[members] = wave
canonical_waves = []
for wave_id, task_ids, objective in wave_plan:
    members = frozenset(task_ids)
    wave = existing_by_members.get(members, {
        'entry_criteria': [],
        'exit_criteria': [],
        'execution_mode': 'SINGLE' if len(task_ids) == 1 else 'PARALLEL',
    })
    wave['wave_id'] = wave_id
    wave['task_ids'] = task_ids
    wave['objective'] = objective
    canonical_waves.append(wave)
route_wave = next(wave for wave in canonical_waves if wave['wave_id'] == 'WAVE-007')
route_wave.update({
    'execution_mode': 'SINGLE',
    'max_concurrency': 1,
    'integration_owner': 'Tech Lead',
    'entry_criteria': ['P3-03 and P3-05 accepted', 'DEC-007 approved'],
    'exit_criteria': ['AC-113 and AC-114 pass, including v13 migration and rollback checks'],
})
plan['schedule_waves'] = canonical_waves

p502 = next(task for task in plan['tasks'] if task['task_id'] == 'P5-02')
p502['requirement_ids'] = sorted(set(p502['requirement_ids'] + ['REQ-024', 'REQ-015']))
p502['depends_on'] = [dep for dep in p502['depends_on'] if dep['task_id'] != 'P3-09'] + [
    {'task_id': 'P3-09', 'type': 'TECHNICAL', 'reason': 'Route ordering is part of the in-scope mosque execution flow.', 'completion_condition': 'P3-09 AC-113 and AC-114 are accepted.'},
]
ac105 = next(ac for ac in p502['acceptance_criteria'] if ac['criterion_id'] == 'AC-105')
ac105['requirement_ids'] = sorted(set(ac105['requirement_ids'] + ['REQ-024', 'REQ-015']))
ac105['statement'] = 'اختبارات CRUD/التنفيذ الأساسية، بما فيها ترتيب زيارات المساجد وترقيمها، تمر.'
ac105['verification_procedure'] = 'شغّل suites للحملات والمساجد والمهام وترتيب المسار والمشتريات والموارد.'
ac105['pass_criteria'] = 'نجاح كل suites المرتبطة بالمعايير AC-010..AC-114 دون فقد بيانات أو تكرار ترتيب.'
ac105['expected_evidence'] = 'Test run log linked to each in-scope acceptance criterion, including route-order migration tests.'
p303 = next(task for task in plan['tasks'] if task['task_id'] == 'P3-03')
p303['exclusions'] = ['Route reordering is delivered separately by P3-09', 'Google Maps and GPS integration']
p503 = next(task for task in plan['tasks'] if task['task_id'] == 'P5-03')
p503['exclusions'] = ['Media capture and automatic notifications (DEC-005)', 'Map/GPS integration; route ordering is covered by P5-02']

# Resolve the decision and question from the user's explicit direction.
decision = next(item for item in plan['decisions'] if item['decision_id'] == 'DEC-007')
decision.update({
    'status': 'APPROVED',
    'statement': 'إدراج ترتيب المساجد/الزيارات يدويًا وترقيمها تلقائيًا ضمن MVP؛ تكامل الخرائط وGPS يبقيان خارج النطاق الحالي.',
    'impact': 'REQ-024, P3-09, P5-02, WAVE-007.',
    'owner_role': 'Product Owner',
    'approval_reference': 'docs/plans/functional_remediation_2026-12-27/decisions.md#DEC-007',
})
question = next(item for item in plan['open_questions'] if item['question_id'] == 'Q-003')
question.update({
    'question': 'هل يشمل MVP ترتيبًا يدويًا للمساجد/الزيارات وترقيم المسار أم يؤجل؟',
    'status': 'RESOLVED',
    'decision_trigger': 'Resolved before route-order task execution.',
    'answer': 'يشمل MVP ترتيب المساجد/الزيارات يدويًا وترقيمها تلقائيًا؛ لا يشمل تكامل الخرائط أو GPS.',
    'approval_reference': 'docs/plans/functional_remediation_2026-12-27/decisions.md#Q-003',
})
for source in plan['sources']:
    if source['source_id'] == 'SRC-002':
        source['limitations'] = ['Conflicts on currency, status, and language are recorded in decisions.md; feature 08 route ordering is approved for MVP, map/GPS integration is excluded.']

if not any(item['evidence_id'] == 'E-ROUTE-001' for item in plan['evidence_registry']):
    plan['evidence_registry'].append({
        'evidence_id': 'E-ROUTE-001',
        'evidence_type': 'TEST_REPORT',
        'locator': 'evidence/route-order-test-report.md',
        'command': None,
        'created_at': now,
        'produced_by': 'P3-09 / P5-02 (planned)',
        'environment': 'Android/SQLite integration test (planned)',
        'code_revision': None,
        'status': 'INCOMPLETE',
        'result': 'NOT_RUN',
        'requirement_ids': ['REQ-024', 'REQ-015'],
        'acceptance_criterion_ids': ['AC-113', 'AC-114', 'AC-105'],
        'task_ids': ['P3-09', 'P5-02'],
        'planning_gate_ids': ['PG6', 'PG7'],
        'limitations': ['Planned evidence only; it is not a passed test result.'],
    })

# Recompute phase and requirement links from task/acceptance records.
for phase in plan['phases']:
    phase['task_ids'] = [task['task_id'] for task in plan['tasks'] if task['phase_id'] == phase['phase_id']]
    phase['requirement_ids'] = sorted({rid for task in plan['tasks'] if task['phase_id'] == phase['phase_id'] for rid in task['requirement_ids']})
for requirement in plan['requirements']:
    linked = [task for task in plan['tasks'] if requirement['requirement_id'] in task['requirement_ids']]
    requirement['task_ids'] = [task['task_id'] for task in linked]
    requirement['acceptance_criterion_ids'] = sorted({
        ac['criterion_id'] for task in linked for ac in task['acceptance_criteria']
        if requirement['requirement_id'] in ac['requirement_ids']
    })

# Product decisions are closed, but baseline gates still require independent review.
for gate in plan['planning_readiness_gates']:
    gate['status'] = 'NOT_RUN'
    gate['checked_at'] = None
    gate['reviewer'] = None
    gate['evidence_refs'] = []
    gate['blockers'] = []
    gate['decision_basis'] = 'Product scope decisions are resolved; this gate must be independently re-evaluated against v1.3.0 before baseline approval.'

plan['plan_version'] = '1.3.0'
plan['updated_at'] = now
plan['status'] = 'READY_WITH_OPEN_ITEMS'
for evidence in plan['evidence_registry']:
    if evidence['evidence_id'] == 'E-PLAN-002':
        evidence['code_revision'] = hashlib.sha256((PLAN_ROOT / evidence['locator']).read_bytes()).hexdigest()
        evidence['acceptance_criterion_ids'] = ['AC-030', 'AC-111']
        evidence['limitations'] = ['Decision record inspected; implementation and independent baseline-gate review remain pending.']

if not any(change.get('version') == '1.3.0' for change in plan['change_log']):
    plan['change_log'].append({
        'version': '1.3.0',
        'date': now[:10],
        'summary': 'Product Owner decision: include manual route ordering and numbering in MVP; add P3-09, migration acceptance, and verification wave.',
        'impacted_ids': ['REQ-024', 'DEC-007', 'Q-003', 'P3-09', 'P5-02', 'WAVE-007..WAVE-012', 'PG0-PG8'],
    })

PLAN_PATH.write_text(json.dumps(plan, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
result = subprocess.run(['python3', str(VALIDATOR), str(PLAN_PATH)], cwd=ROOT, text=True, capture_output=True)
print(result.stdout)
print(result.stderr)
raise SystemExit(result.returncode)
