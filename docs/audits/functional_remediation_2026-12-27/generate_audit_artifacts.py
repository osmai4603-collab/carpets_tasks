from __future__ import annotations

import csv
import hashlib
import json
import subprocess
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path('/home/osm/StudioProjects/carpets_tasks')
PLAN_ROOT = ROOT / 'docs/plans/functional_remediation_2026-12-27'
AUDITOR = ROOT / '.agent/skills/execution-plan-auditor-v2.1.0'
PLANNER = ROOT / '.agent/skills/execution-plan-engineering-v3.2.0/execution-plan-engineering'
OUT = ROOT / 'docs/audits/functional_remediation_2026-12-27'
EVIDENCE_ROOT = OUT / 'evidence'
OUT.mkdir(parents=True, exist_ok=True)
EVIDENCE_ROOT.mkdir(parents=True, exist_ok=True)

now = datetime.now(timezone.utc).isoformat(timespec='seconds').replace('+00:00', 'Z')
plan_path = PLAN_ROOT / 'execution-plan.json'
plan = json.loads(plan_path.read_text(encoding='utf-8'))
if plan.get('plan_version') != '1.1.0' or hashlib.sha256(plan_path.read_bytes()).hexdigest() != '3a9d9cff334ec04fca85ecba7a23e8a3648b4d34c081447046188c194d8cadaf':
    raise SystemExit('This generator is pinned to the historical v1.1.0 audit snapshot; do not regenerate it for a changed plan.')
policy = json.loads((AUDITOR / 'profiles/profile-policy.json').read_text(encoding='utf-8'))
catalog = json.loads((AUDITOR / 'references/criteria-catalog.json').read_text(encoding='utf-8'))
criteria = sorted(catalog['criteria'], key=lambda item: item['criterion_id'])
criterion_ids = [item['criterion_id'] for item in criteria]
mandatory_ids = set(policy['profiles']['DRAFT_PLAN_REVIEW']['mandatory_criteria_ids'])

plan_validator = PLANNER / 'validation/validate_plan.py'
cmd = ['python3', str(plan_validator), str(plan_path)]
proc = subprocess.run(cmd, cwd=ROOT, capture_output=True, text=True, check=False)
validator_output = proc.stdout + proc.stderr
validator_output += f'\nEXIT_CODE={proc.returncode}\n'
validator_log = EVIDENCE_ROOT / 'plan-validator-output.txt'
validator_log.write_text(validator_output, encoding='utf-8')

status_overrides = {
    'EPA-007': 'NOT_ASSESSED',
    'EPA-049': 'NEEDS_VERIFICATION',
    'EPA-062': 'NEEDS_VERIFICATION',
}
findings = [
    {
        'finding_id': 'EPA-F-001',
        'title': 'تضارب النسخ والحالة بين ملفات الخطة',
        'description': 'البيان المنظم وملفات المراحل تعلن v1.1.0 وBASELINED، بينما execution-plan.md يعلن v1.0.0 وDRAFT ويقول READY_WITH_OPEN_ITEMS. المستند السردي يحتفظ كذلك بمهام P3-04 وP4-01..06 ومعايير وتبعيات لا تظهر في البيان المنظم أو ملفات المراحل. لا توجد إشارة واضحة داخل النسخة القديمة إلى أنها superseded.',
        'criterion_ids': ['EPA-001', 'EPA-017', 'EPA-027', 'EPA-043', 'EPA-074'],
        'location': 'docs/plans/functional_remediation_2026-12-27/execution-plan.json; execution-plan.md sections 9-18; phases/README.md',
        'evidence_refs': ['EV-PLAN-JSON', 'EV-PLAN-NARRATIVE', 'EV-PHASE-README'],
        'verification_status': 'PARTIALLY_VERIFIED',
        'severity': 'HIGH',
        'impact': 'قد ينفذ فريقان نطاقين مختلفين أو يعتمد أحدهما معرفات ومخرجات غير موجودة في النسخة المعيارية.',
        'confidence': 'HIGH',
        'priority': 'P1',
        'recommendation': 'اختر نسخة معيارية واحدة؛ حدّث execution-plan.md ليطابق v1.1.0 وملفات المراحل أو انقله صراحةً إلى سجل النسخ المؤرشفة، ثم تحقق آليًا من كل معرف وإحالة.',
        'owner_role': 'Plan Owner / Product Owner',
        'closure_evidence': 'تطابق plan_id/version/status وقائمة المهام والمعايير والتبعيات في البيان والوثائق، مع سجل تغيير يشرح حذف/تأجيل المعرفات القديمة.',
        'blocking': True,
        'blocking_rationale': 'تعارض مصدر الحقيقة والنسخة يمنع تحديد نطاق تنفيذ واحد يمكن مساءلة المنفذين عليه.',
    },
    {
        'finding_id': 'EPA-F-002',
        'title': 'فقد متطلب معلن وتعارض حالات التأجيل',
        'description': 'docs/features.md يعلن تخطيط المسار (الميزة 08)، كما يذكر functional_audit_report.md المتطلب FR-036، لكن لا يوجد REQ ذري أو مهمة/معيار قبول له. DEC-005 في decisions.md لا يسجل صراحةً قرار route planning. كذلك REQ-012/013/019/020 في JSON بنطاق OUT_OF_SCOPE_APPROVED لكن الحالة DEFERRED_APPROVAL_REQUIRED، مع أن decisions.md يصف التأجيل بأنه معتمد. توجد إحالات قديمة تربط REQ-010 بـP4-02 وREQ-007 بـP3-04/P4-01 رغم غياب هذه المهام من البيان/المراحل.',
        'criterion_ids': ['EPA-012', 'EPA-018', 'EPA-019', 'EPA-020', 'EPA-024', 'EPA-025', 'EPA-026', 'EPA-028', 'EPA-029', 'EPA-030'],
        'location': 'docs/features.md feature 08; docs/functional_audit_2026-12-27/functional_audit_report.md FR-036; execution-plan.json REQ-007/012/013/019/020; decisions.md DEC-005',
        'evidence_refs': ['EV-FEATURE-SPEC', 'EV-FUNCTIONAL-AUDIT', 'EV-PLAN-JSON', 'EV-DECISIONS', 'EV-PLAN-NARRATIVE'],
        'verification_status': 'PARTIALLY_VERIFIED',
        'severity': 'HIGH',
        'impact': 'قد يسقط مطلب تخطيط المسار بصمت، كما لا يمكن معرفة هل الميزات المؤجلة معتمدة نهائيًا أو ما زالت تتطلب موافقة.',
        'confidence': 'HIGH',
        'priority': 'P1',
        'recommendation': 'أضف REQ مستقلًا لـroute planning مع قرار نطاق/تأجيل واعتماد صريح، ووحّد scope/status/approval_reference للمتطلبات المؤجلة، ثم أصلح مصفوفة التتبع لإزالة المعرفات المحذوفة أو استعادتها.',
        'owner_role': 'Product Owner',
        'closure_evidence': 'مصفوفة مصدر-متطلب-مهمة-معيار قبول محدثة، وسجل قرار معتمد يصرح بنطاق route planning وبحالات التأجيل ومراجع الموافقة.',
        'blocking': True,
        'blocking_rationale': 'تغطية المتطلبات والتأجيلات غير محسومة في خطة تعلن أنها خط أساس معتمد.',
    },
    {
        'finding_id': 'EPA-F-003',
        'title': 'بوابات PASS وأدلة CURRENT غير مسنودة',
        'description': 'البيان يعلن PG0..PG8 كلها PASS، لكن مراجع E-PLAN-001/002 تستخدم مسارات تبدأ من docs/plans/... مع أن المدقق يحلها نسبةً إلى مجلد الخطة؛ أظهر المدقق أنها غير موجودة. ملفا code-baseline.md وdecisions.md موجودان بالفعل لكن الإحالات لا تصل إليهما. كذلك لا يثبت PG8 سلطة قرار أو مرجع موافقة قابل للفحص، وسجل الدليل يعلن CURRENT/PASS مع code_revision فارغ ولا يربط معايير قبول محددة.',
        'criterion_ids': ['EPA-006', 'EPA-007', 'EPA-012', 'EPA-016', 'EPA-029', 'EPA-066', 'EPA-067', 'EPA-075'],
        'location': 'docs/plans/functional_remediation_2026-12-27/execution-plan.json evidence_registry and planning_readiness_gates PG0-PG8',
        'evidence_refs': ['EV-PLAN-JSON', 'EV-PLAN-VALIDATOR', 'EV-DECISIONS'],
        'verification_status': 'PARTIALLY_VERIFIED',
        'severity': 'HIGH',
        'impact': 'تعطي البوابات PASS ثقة زائفة في صلاحية الأدلة واعتماد خط الأساس، ولا يمكن إعادة فحصها بشكل مستقل.',
        'confidence': 'HIGH',
        'priority': 'P0',
        'recommendation': 'صحح locators إلى مسارات صحيحة نسبةً إلى evidence root، وأرفق hash/revision وcriterion_refs/gate_refs الفعلية. أعد فتح PG0..PG8 إلى NOT_RUN/FAIL حتى تثبت أدلتها، واجعل PG8 يتضمن authority وdecision reference قابلين للفحص.',
        'owner_role': 'Plan Owner / Independent Reviewer',
        'closure_evidence': 'تشغيل validator ناجح مع أدلة حالية ذات بصمات وروابط معيار/بوابة صحيحة، وسجل قرار PG8 من صاحب الصلاحية.',
        'blocking': True,
        'blocking_rationale': 'كل بوابات الخطة معلنة PASS اعتمادًا على مراجع لا يمكن حلها، فلا يوجد أساس مستقل لاعتماد baseline.',
    },
    {
        'finding_id': 'EPA-F-004',
        'title': 'بطاقات المهام لا تحدد ملكية ومخرجات قابلة للتنفيذ',
        'description': 'أعاد validator 85 تحذيرًا: لكل المهام الـ21 تغيب من البيان حقول exclusions وinputs وprerequisites وcompletion_condition، وجميع المهام تشترك في owned_paths عام واحد. بالتالي لا تحدد النسخة المنظمة مالك مسارات أو تكاملًا مسؤولًا، ولا تكفي عبارة Updated code/docs لتحديد التسليم. شروط التوازي من نوع تنسيق عام لا تعالج فعليًا تعارض الملفات المشتركة أو ترتيب الدمج.',
        'criterion_ids': ['EPA-035', 'EPA-036', 'EPA-037', 'EPA-038', 'EPA-039', 'EPA-040', 'EPA-041', 'EPA-042', 'EPA-045', 'EPA-053', 'EPA-056', 'EPA-057', 'EPA-058', 'EPA-059', 'EPA-060'],
        'location': 'docs/plans/functional_remediation_2026-12-27/execution-plan.json tasks; plan validator output',
        'evidence_refs': ['EV-PLAN-JSON', 'EV-PHASES', 'EV-PLAN-VALIDATOR'],
        'verification_status': 'PARTIALLY_VERIFIED',
        'severity': 'HIGH',
        'impact': 'تزيد احتمالات اختلاف التنفيذ وتعارض تعديلات المهام الموازية، ولا يمكن تحديد متى تعتبر المهمة منجزة أو من يملك دمجها.',
        'confidence': 'HIGH',
        'priority': 'P1',
        'recommendation': 'أضف لكل مهمة owned_paths فعلية، مدخلات، استثناءات، شروط دخول/اكتمال، ومخرجًا محددًا يمكن مراجعته. أعد تقييم كل موجة على الملفات والعقود المشتركة وعيّن integration owner وآلية حل التعارض.',
        'owner_role': 'Tech Lead / Task Owners',
        'closure_evidence': 'إعادة تشغيل validator دون تحذيرات readiness، ومصفوفة موجات تربط كل مهمة بمالك/مسارات/اعتماديات وتوثق سلامة التوازي.',
        'blocking': True,
        'blocking_rationale': 'قصور تحديد الملكية والمخرجات والتبعيات يجعل التنفيذ متعدد المهام عرضة لاختلاف مادي وتعارض غير مضبوط.',
    },
    {
        'finding_id': 'EPA-F-005',
        'title': 'ضوابط استعادة البيانات والهجرة لا تغطي مسار الفشل كاملًا',
        'description': 'الخطة تطلب hash لكلمة المرور دون تحديد خوارزمية/إعدادات تخزين آمن، وتطلب backup قبل restore دون معيار تحقق كامل للنسخة/مخطط DB أو ضمان تبديل ذري واستعادة تلقائية عند فشل النسخ أو إعادة فتح القاعدة. كما لا يظهر اختبار migration واضح من قاعدة v13 ببيانات قديمة إلى المخطط الجديد. هذا غير كافٍ للمخاطر المصنفة CRITICAL في RISK-001/002.',
        'criterion_ids': ['EPA-046', 'EPA-048', 'EPA-050', 'EPA-063', 'EPA-065', 'EPA-070', 'EPA-073'],
        'location': 'phases/P1-data-safety-access-control.md P1-01/P1-04; phases/P2-data-model-settings-consistency.md P2-01; execution-plan.json RISK-001/RISK-002',
        'evidence_refs': ['EV-PHASES', 'EV-PLAN-JSON', 'EV-PLAN-NARRATIVE'],
        'verification_status': 'PARTIALLY_VERIFIED',
        'severity': 'HIGH',
        'impact': 'قد يؤدي فشل restore أو migration إلى فقد قاعدة المستخدم المحلية، أو تكون حماية كلمة المرور قابلة للتنفيذ بطرق متفاوتة وغير مأمونة.',
        'confidence': 'MEDIUM',
        'priority': 'P0',
        'recommendation': 'حدد مراجعة أمنية وآلية تخزين كلمة المرور المقبولة، وخطوات validate/close/backup/atomic swap/reopen/rollback مع اختبارات قاعدة تالفة وفشل النسخ. أضف ترحيلًا واختبارًا بقاعدة v13 ممثلة مع إثبات عدم فقد البيانات.',
        'owner_role': 'Tech Lead / Security Reviewer',
        'closure_evidence': 'تصميم restore/migration معتمد، اختبارات فشل وrollback وDB v13 ناجحة، وموافقة مراجع أمن/بيانات مستقل.',
        'blocking': True,
        'blocking_rationale': 'الخطة تعالج بيانات محلية حساسة ومخاطر حرجة دون تحديد أو اختبار مسار استرداد يمكن الاعتماد عليه.',
    },
    {
        'finding_id': 'EPA-F-006',
        'title': 'تقييم المخاطر غير مكتمل ومتعارض مع مصفوفة v1.0.0',
        'description': 'سجل المخاطر يحدد العوامل والمستوى لكن يترك score=null في المخاطر الستة، ولا يسجل contingency أو residual_risk. كما يضع production_data_deletion كتصعيد صلب في مخاطر migration/restore من دون بيان أن هذا الإجراء يطال بيانات إنتاج وفق تعريف المصفوفة. لا تعرض وثيقة execution-plan.md القديمة أساس العوامل أو ثقة التقديرات بصورة متوافقة مع سجل JSON.',
        'criterion_ids': ['EPA-068', 'EPA-069', 'EPA-070', 'EPA-071', 'EPA-072', 'EPA-073', 'EPA-074'],
        'location': 'docs/plans/functional_remediation_2026-12-27/execution-plan.json risks RISK-001..006; execution-plan.md section 14',
        'evidence_refs': ['EV-PLAN-JSON', 'EV-PLAN-NARRATIVE', 'EV-RISK-MATRIX'],
        'verification_status': 'PARTIALLY_VERIFIED',
        'severity': 'HIGH',
        'impact': 'لا يمكن إعادة حساب التصنيف أو معرفة المخاطر المتبقية والبدائل عند تعذر التخفيف؛ وتصعيد غير مبرر قد يضلل ترتيب العمل.',
        'confidence': 'HIGH',
        'priority': 'P1',
        'recommendation': 'احسب score حسب الأوزان المنشورة، سجل rationale لكل عامل، contingency/residual risk والمالك، وراجع انطباق hard escalation triggers. وحّد سجل المخاطر بين JSON والوثيقة السردية.',
        'owner_role': 'Tech Lead / Risk Owner',
        'closure_evidence': 'سجل مخاطر متطابق مع Risk Matrix 1.0.0 مع scores محسوبة ومبررات ومخاطر متبقية وخطط طوارئ معتمدة.',
        'blocking': True,
        'blocking_rationale': 'المخاطر الأعلى مرتبطة بفقد البيانات ولا تتضمن نتيجة حسابية أو خطة طوارئ/مخاطر متبقية قابلة للمراجعة.',
    },
]

finding_by_id = {item['finding_id']: item for item in findings}
criterion_findings: dict[str, list[str]] = {cid: [] for cid in criterion_ids}
for finding in findings:
    for cid in finding['criterion_ids']:
        criterion_findings[cid].append(finding['finding_id'])

source_specs = [
    ('EV-PLAN-JSON', 'PLAN_MANIFEST', 'docs/plans/functional_remediation_2026-12-27/execution-plan.json', [c for c in criterion_ids], 'INFORMATIONAL'),
    ('EV-PLAN-NARRATIVE', 'PLAN_NARRATIVE', 'docs/plans/functional_remediation_2026-12-27/execution-plan.md', [c for c in criterion_ids], 'FAIL'),
    ('EV-PHASE-README', 'PHASE_INDEX', 'docs/plans/functional_remediation_2026-12-27/phases/README.md', ['EPA-001', 'EPA-017', 'EPA-031', 'EPA-032', 'EPA-074'], 'FAIL'),
    ('EV-PHASES', 'PHASE_ARTIFACT_SET', 'docs/plans/functional_remediation_2026-12-27/phases/*.md', [c for c in criterion_ids], 'INFORMATIONAL'),
    ('EV-DECISIONS', 'DECISION_LOG', 'docs/plans/functional_remediation_2026-12-27/decisions.md', ['EPA-012', 'EPA-015', 'EPA-016', 'EPA-017', 'EPA-024', 'EPA-029', 'EPA-041', 'EPA-052', 'EPA-074'], 'INFORMATIONAL'),
    ('EV-FEATURE-SPEC', 'PRODUCT_SPECIFICATION', 'docs/features.md', ['EPA-003', 'EPA-005', 'EPA-018', 'EPA-019', 'EPA-020', 'EPA-022', 'EPA-024', 'EPA-028', 'EPA-029'], 'INFORMATIONAL'),
    ('EV-FUNCTIONAL-AUDIT', 'SOURCE_AUDIT', 'docs/functional_audit_2026-12-27/functional_audit_report.md', ['EPA-003', 'EPA-004', 'EPA-009', 'EPA-010', 'EPA-018', 'EPA-019', 'EPA-020', 'EPA-024', 'EPA-028', 'EPA-044', 'EPA-045', 'EPA-046', 'EPA-048'], 'INFORMATIONAL'),
    ('EV-RISK-MATRIX', 'RISK_STANDARD', '.agent/skills/execution-plan-engineering-v3.2.0/execution-plan-engineering/templates/risk-assessment-matrix.md', ['EPA-068', 'EPA-069', 'EPA-070', 'EPA-071', 'EPA-072', 'EPA-073'], 'INFORMATIONAL'),
]

evidence = []
for evidence_id, evidence_type, locator, refs, result in source_specs:
    if evidence_id == 'EV-PHASES':
        paths = sorted((PLAN_ROOT / 'phases').glob('*.md'))
        payload = b''.join(path.name.encode('utf-8') + b'\0' + path.read_bytes() for path in paths)
    else:
        path = ROOT / locator
        payload = path.read_bytes()
    digest = hashlib.sha256(payload).hexdigest()
    evidence.append({
        'evidence_id': evidence_id,
        'evidence_type': evidence_type,
        'locator': locator,
        'locator_type': 'ARTIFACT_ID',
        'status': 'CURRENT',
        'collected_at': now,
        'source_revision': digest,
        'sha256': digest,
        'result': result,
        'criterion_refs': refs,
        'gate_refs': [],
        'finding_refs': [f['finding_id'] for f in findings if evidence_id in f['evidence_refs']],
        'limitations': ['Read-only desk review; source bytes hashed at review time; no runtime validation.'],
        'producer': 'GitHub Copilot audit run',
        'environment': 'VS Code workspace on Linux',
    })

validator_digest = hashlib.sha256(validator_output.encode('utf-8')).hexdigest()
evidence.append({
    'evidence_id': 'EV-PLAN-VALIDATOR',
    'evidence_type': 'COMMAND_OUTPUT',
    'locator': 'plan-validator-output.txt',
    'locator_type': 'LOCAL_PATH',
    'status': 'CURRENT',
    'collected_at': now,
    'source_revision': validator_digest,
    'sha256': validator_digest,
    'result': 'FAIL',
    'criterion_refs': ['EPA-006', 'EPA-043', 'EPA-053', 'EPA-054', 'EPA-066', 'EPA-067'],
    'gate_refs': [],
    'finding_refs': ['EPA-F-003', 'EPA-F-004'],
    'limitations': ['Exact planner validator output; manifest validation only, not a semantic audit of source requirements.'],
    'producer': 'execution-plan-engineering@3.2.0 validate_plan.py',
    'environment': 'Python 3; jsonschema 4.26.0',
})

checks = []
for item in criteria:
    cid = item['criterion_id']
    state = status_overrides.get(cid, 'PARTIALLY_VERIFIED')
    finding_ids = criterion_findings[cid]
    assessments = {
        'EPA-007': 'لم تلتقط لقطة قبل فحص الخطة؛ لذلك لا يمكن تأكيد سلامة الشجرة بمقارنة baseline/current.',
        'EPA-049': 'تم فحص وثائق الخطة؛ لا يوجد حمل عمل/عتبة أداء محددة تسمح بالتحقق من هذا المعيار.',
        'EPA-062': 'تم فحص معايير القبول؛ المقاييس الكمية ذات الوحدات والعتبات وظروف القياس غير محددة.',
    }
    assessment = assessments.get(cid, 'تمت مراجعة مواد الخطة والمصادر المرتبطة بهذا المعيار؛ توجد تغطية جزئية فقط، ولا يكفي ذلك لإثبات المطابقة أو جاهزية التنفيذ.')
    if finding_ids:
        assessment += ' ترتبط النتيجة بـ' + ', '.join(finding_ids) + '.'
    refs = ['EV-PLAN-JSON', 'EV-PLAN-NARRATIVE', 'EV-PHASES']
    if cid in {'EPA-018', 'EPA-019', 'EPA-020', 'EPA-022', 'EPA-024', 'EPA-028', 'EPA-029'}:
        refs += ['EV-FEATURE-SPEC', 'EV-FUNCTIONAL-AUDIT']
    if cid in {'EPA-012', 'EPA-015', 'EPA-016', 'EPA-017', 'EPA-029', 'EPA-041', 'EPA-052', 'EPA-074'}:
        refs += ['EV-DECISIONS']
    if cid in {'EPA-043', 'EPA-053', 'EPA-054', 'EPA-066', 'EPA-067'}:
        refs += ['EV-PLAN-VALIDATOR']
    if cid in {'EPA-068', 'EPA-069', 'EPA-070', 'EPA-071', 'EPA-072', 'EPA-073'}:
        refs += ['EV-RISK-MATRIX']
    checks.append({
        'criterion_id': cid,
        'applicability': 'APPLICABLE',
        'applicability_rationale': 'ينطبق هذا المعيار على نطاق مراجعة الخطة التنفيذية ومخرجاتها المعلنة.',
        'mandatory': cid in mandatory_ids,
        'verification_status': state,
        'assessment': assessment,
        'evidence_refs': sorted(set(refs)),
        'finding_ids': finding_ids,
        'limitations': ['مراجعة مكتبية؛ لم تُنفذ اختبارات أو تغييرات مشروع.'],
    })

manifest_hash = hashlib.sha256(plan_path.read_bytes()).hexdigest()
report = {
    'schema_version': '2.0.0',
    'audit_id': 'EPA-AUDIT-PLAN-CARPETS-FUNCTIONAL-REMEDIATION-20261227-01',
    'created_at': now,
    'profile': 'DRAFT_PLAN_REVIEW',
    'profile_resolution': {
        'selected_by': 'INFERRED',
        'basis': 'لم يحدد المستخدم profile؛ سياسة الحزمة تجعل FULL_PLAN_AUDIT افتراضيًا، لكن execution-plan.md يصرح DRAFT وREADY_WITH_OPEN_ITEMS. اختيرت مراجعة مسودة صراحةً لتجنب ادعاء اعتماد لا تدعمه الملفات.',
        'constraints': ['البيان المنظم وملفات المراحل تقول BASELINED؛ هذا التعارض نفسه Finding.', 'لا يمكن إعلان PLAN_BASELINE_READY في هذا profile.'],
    },
    'audit_context': {
        'agent_identity': 'GitHub Copilot',
        'host': 'Visual Studio Code',
        'host_version': None,
        'execution_mode': 'ASSISTED_REVIEW',
        'reviewer': 'GitHub Copilot; no independent human reviewer attestation',
        'independent_review': False,
        'run_id': 'workspace-review-2026-12-27',
    },
    'target_plan': {
        'plan_id': plan['plan_id'],
        'plan_version': plan['plan_version'],
        'status': plan['status'],
        'manifest_schema_version': plan['schema_version'],
        'planner_skill_version': '3.2.0 (declared by installed planner SKILL.md; absent from manifest)',
        'planner_bundle_sha256': None,
        'root_reference': 'docs/plans/functional_remediation_2026-12-27',
        'manifest_sha256': manifest_hash,
    },
    'compatibility': {
        'manifest_schema': '1.1.0',
        'handoff_contract': '2.1.0',
        'risk_matrix': '1.0.0',
        'compatibility_status': 'PARTIALLY_COMPATIBLE',
        'notes': ['Schema version matches planner 3.2.0; exact planner bundle hash is unavailable.', 'Official validator reports two missing evidence artifact paths and 85 warnings.'],
    },
    'scope': {
        'audit_scope': 'DRAFT_PLAN_REVIEW لكل معايير EPA-001..EPA-075: مراجعة البيان، السرد، مراحل P0-P6، سجل القرارات، مصادر النطاق، الأدلة، الاعتماديات، المخاطر، القبول والتسليم. لم تُنفذ الخطة أو اختبارات التطبيق.',
        'sources_inspected': [
            'docs/plans/functional_remediation_2026-12-27/execution-plan.json',
            'docs/plans/functional_remediation_2026-12-27/execution-plan.md',
            'docs/plans/functional_remediation_2026-12-27/code-baseline.md',
            'docs/plans/functional_remediation_2026-12-27/decisions.md',
            'docs/plans/functional_remediation_2026-12-27/phases/*.md',
            'docs/features.md',
            'docs/functional_audit_2026-12-27/functional_audit_report.md (partial review)',
            '.agent/skills/execution-plan-engineering-v3.2.0/execution-plan-engineering/SKILL.md',
            '.agent/skills/execution-plan-engineering-v3.2.0/execution-plan-engineering/validation/validate_plan.py',
            '.agent/skills/execution-plan-engineering-v3.2.0/execution-plan-engineering/templates/risk-assessment-matrix.md',
            '.agent/skills/execution-plan-auditor-v2.1.0 policy, criteria, schema and validator',
        ],
        'sources_unavailable': ['No inspectable approval artifact for the user-answer-2026-12-27 references in the plan.', 'No cryptographic planner bundle digest was present in the installed planner package.'],
        'commands_run': [
            'sha256sum -c .agent/skills/execution-plan-auditor-v2.1.0/MANIFEST.sha256 (all entries OK)',
            'python3 .agent/skills/execution-plan-engineering-v3.2.0/execution-plan-engineering/validation/validate_plan.py docs/plans/functional_remediation_2026-12-27/execution-plan.json (FAILED: 2 errors, 85 warnings)',
            'git status --short --untracked-files=all (pre-audit worktree status recorded; pre-existing user changes present)',
        ],
        'areas_not_assessed': ['Full line-by-line review of the source functional audit report.', 'Re-audit of all implementation code against the baseline claims.', 'Flutter runtime, device behavior, tests, migrations, and deployment; intentionally not run in this audit.'],
        'read_only_preservation': 'NOT_CONFIRMED',
    },
    'evidence_index': evidence,
    'checks': checks,
    'findings': findings,
    'planning_gates': [
        {
            'gate_id': f'PG{i}',
            'status': 'FAIL',
            'evidence_refs': ['EV-PLAN-JSON', 'EV-PLAN-VALIDATOR', 'EV-DECISIONS'],
            'assessment': 'الخطة الأصلية تعلن PASS، لكن الدليل المشار إليه غير قابل للحل/لا يثبت gate وcriteria بروابط صالحة؛ لا يمكن تثبيت PASS استقلاليًا.',
            'limitations': ['DRAFT review؛ لم تُلتقط لقطة مصدر مسبقة ولم يُتحقق من قرارات المستخدم خارج سجل الخطة.'],
            'assessed_by': 'GitHub Copilot',
        }
        for i in range(9)
    ],
    'summary': {
        'criteria_total': len(checks),
        'criteria_verified': sum(c['verification_status'] == 'VERIFIED' for c in checks),
        'criteria_partial': sum(c['verification_status'] == 'PARTIALLY_VERIFIED' for c in checks),
        'criteria_unverified': sum(c['verification_status'] in {'NEEDS_VERIFICATION', 'NOT_ASSESSED', 'BLOCKED'} for c in checks),
        'findings_total': len(findings),
        'critical_findings': sum(f['severity'] == 'CRITICAL' for f in findings),
        'high_findings': sum(f['severity'] == 'HIGH' for f in findings),
        'medium_findings': sum(f['severity'] == 'MEDIUM' for f in findings),
        'low_findings': sum(f['severity'] == 'LOW' for f in findings),
        'observation_findings': sum(f['severity'] == 'OBSERVATION' for f in findings),
    },
    'verdict': 'DRAFT_REVIEW_COMPLETE',
    'readiness': 'DRAFT_REVIEW_ONLY',
    'execution_authorization': False,
    'limitations': ['هذه مراجعة مكتبية للخطة وليست اعتمادًا لخط أساس أو إذن تنفيذ.', 'عدم تأكيد read-only preservation سببه عدم أخذ snapshot قبل أول فحص؛ لا يوجد ادعاء بأن ملفات الخطة عُدلت أثناء التدقيق.', 'تقرير المصدر الوظيفي وبعض الكود لم يُراجع كاملًا؛ يلزم التحقق في مرحلة التخطيط التالية.'],
}

report_path = OUT / 'audit-report.json'
report_path.write_text(json.dumps(report, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')

with (OUT / 'findings.csv').open('w', encoding='utf-8', newline='') as stream:
    fields = ['finding_id', 'criterion_ids', 'title', 'description', 'location', 'evidence_refs', 'verification_status', 'severity', 'blocking', 'blocking_rationale', 'impact', 'confidence', 'priority', 'recommendation', 'owner_role', 'closure_evidence']
    writer = csv.DictWriter(stream, fieldnames=fields)
    writer.writeheader()
    for finding in findings:
        row = dict(finding)
        row['criterion_ids'] = ';'.join(row['criterion_ids'])
        row['evidence_refs'] = ';'.join(row['evidence_refs'])
        writer.writerow({key: row.get(key) for key in fields})

with (OUT / 'evidence-index.md').open('w', encoding='utf-8') as stream:
    stream.write('# فهرس الأدلة\n\n')
    stream.write('البصمات أدناه تخص ملفات المصدر التي فُحصت وقت المراجعة. الأدلة من نوع `ARTIFACT_ID` تشير إلى ملفات الخطة داخل مساحة العمل؛ سجل validator محفوظ محليًا تحت `evidence/`.\n\n')
    stream.write('| Evidence ID | المصدر | النوع | الحالة/النتيجة | SHA-256 / revision | Findings | حدود الدليل |\n')
    stream.write('|---|---|---|---|---|---|---|\n')
    for ev in evidence:
        stream.write(f"| {ev['evidence_id']} | `{ev['locator']}` | {ev['evidence_type']} | {ev['status']} / {ev['result']} | `{ev['sha256']}` | {', '.join(ev['finding_refs']) or '-'} | {ev['limitations'][0]} |\n")

with (OUT / 'audit-report.md').open('w', encoding='utf-8') as stream:
    stream.write('# تقرير تدقيق الخطة التنفيذية\n\n')
    stream.write(f"- **الخطة:** `{plan['plan_id']}`، manifest `{plan['plan_version']}` / `{plan['status']}`\n")
    stream.write('- **النطاق:** `DRAFT_PLAN_REVIEW`، مع حصر وتقييم المعايير الإلزامية الـ75.\n')
    stream.write('- **الحكم:** `DRAFT_REVIEW_COMPLETE`؛ **الجاهزية:** `DRAFT_REVIEW_ONLY`؛ **إذن التنفيذ:** `false`.\n')
    stream.write(f"- **بصمة manifest:** `{manifest_hash}`\n")
    stream.write('- **التحقق البنيوي:** فشل المدقق الرسمي بسبب خطأين و85 تحذيرًا؛ التفاصيل في `evidence/plan-validator-output.txt`.\n\n')
    stream.write('## الخلاصة\n\n')
    stream.write('الخطة ليست خالية من الأخطاء أو الفجوات، ولا أوصي ببدء التنفيذ على أساسها الحالي. أهم العوائق هي تضارب النسخ والحالة ومصدر الحقيقة، فقد متطلب معلن، بوابات PASS غير مدعومة بأدلة قابلة للحل، وعدم كفاية تفاصيل المهام والمخاطر الحرجة. لم أعدّل أي ملف داخل مجلد الخطة.\n\n')
    stream.write('## النتائج\n\n')
    for finding in findings:
        stream.write(f"### {finding['finding_id']} — {finding['title']}\n\n")
        stream.write(f"**الخطورة:** {finding['severity']} | **حاجب:** نعم | **الثقة:** {finding['confidence']} | **المعايير:** {', '.join(finding['criterion_ids'])}\n\n")
        stream.write(f"{finding['description']}\n\n**الأثر:** {finding['impact']}\n\n**المعالجة المطلوبة:** {finding['recommendation']}\n\n**دليل الإغلاق:** {finding['closure_evidence']}\n\n")
    stream.write('## القيود\n\n')
    stream.write('- لم يُطلب profile صراحة؛ اختيرت مراجعة المسودة لأن السرد يصرح DRAFT، مع تسجيل التعارض مع BASELINED في ملفات أخرى.\n')
    stream.write('- لا توجد لقطة مصدر قبل بدء الفحص؛ لذلك `read_only_preservation=NOT_CONFIRMED` ولا يوجد ادعاء جاهزية خط أساس.\n')
    stream.write('- لم تُشغل اختبارات التطبيق أو migrations أو deploy، ولم يُعاد فحص كامل كود Flutter؛ التدقيق للخطة والأدلة المتاحة فقط.\n')
    stream.write('- المرجع `user-answer-2026-12-27` مذكور في الخطة لكن لا يوجد له artifact موافقة مستقل قابل للفحص.\n\n')
    stream.write('## ملفات التقرير\n\n')
    stream.write('- `audit-report.json`: العقد المعياري و75 حالة معيار.\n- `findings.csv`: النتائج الست.\n- `evidence-index.md`: المصادر والبصمات والقيود.\n- `evidence/plan-validator-output.txt`: مخرجات validator الرسمي.\n')

report_validator = AUDITOR / 'validation/validate_audit_report.py'
validation = subprocess.run(
    ['python3', str(report_validator), str(report_path), '--evidence-root', str(EVIDENCE_ROOT)],
    cwd=ROOT, capture_output=True, text=True, check=False,
)
print(f'Plan validator exit: {proc.returncode}')
print(validator_output)
print('Audit report validator:')
print(validation.stdout)
print(validation.stderr)
if validation.returncode != 0:
    raise SystemExit(validation.returncode)
print(f'Generated audit artifacts under {OUT.relative_to(ROOT)}')
