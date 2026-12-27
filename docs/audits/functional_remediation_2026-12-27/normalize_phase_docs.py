import re
from pathlib import Path

phase_root = Path('/home/osm/StudioProjects/carpets_tasks/docs/plans/functional_remediation_2026-12-27/phases')
for path in sorted(phase_root.glob('P*.md')):
    text = path.read_text(encoding='utf-8')
    text = text.replace('PLAN-CARPETS-FUNCTIONAL-REMEDIATION` v1.1.0', 'PLAN-CARPETS-FUNCTIONAL-REMEDIATION` v1.2.0')
    text = re.sub(
        r'(?m)^- Risk: impact=.*$',
        '- Risk details, calibrated factors, owner, contingency, and residual risk are maintained in the canonical `execution-plan.json` risk register; use the linked RISK IDs below.',
        text,
    )
    text = text.replace('- Evidence refs: لا يوجد (لم يبدأ التنفيذ)', '- Evidence: implementation evidence is pending; planned evidence is not a test result.')
    path.write_text(text, encoding='utf-8')
print('Normalized version references and legacy task-risk shorthand in phase documents.')
