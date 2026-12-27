import csv
import json
from pathlib import Path

root = Path(__file__).resolve().parent
report = json.loads((root / 'audit-report.json').read_text(encoding='utf-8'))
fields = ['finding_id', 'criterion_ids', 'title', 'description', 'location', 'evidence_refs', 'verification_status', 'severity', 'blocking', 'blocking_rationale', 'impact', 'confidence', 'priority', 'recommendation', 'owner_role', 'closure_evidence']
with (root / 'findings.csv').open('w', encoding='utf-8', newline='') as stream:
    writer = csv.DictWriter(stream, fieldnames=fields)
    writer.writeheader()
    for finding in report['findings']:
        row = dict(finding)
        row['criterion_ids'] = ';'.join(row['criterion_ids'])
        row['evidence_refs'] = ';'.join(row['evidence_refs'])
        writer.writerow({field: row.get(field) for field in fields})
print(f"Updated findings.csv from {len(report['findings'])} authoritative JSON findings.")
