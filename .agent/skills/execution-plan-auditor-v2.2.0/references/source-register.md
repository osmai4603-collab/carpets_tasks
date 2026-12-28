# Source Register

| Source ID | Source | Version/date | Type / authority | Application |
|---|---|---|---|---|
| EPA-SRC-001 | `execution-plan-engineering@3.2.0` package and its legacy manifest/handoff/risk artifacts | 3.2.0; manifest 1.1.0; handoff 2.1.0; risk matrix 1.0.0 | Legacy compatibility baseline | Legacy plan audits only; do not apply v4.1-only schema assumptions |
| EPA-SRC-002 | `SKL-STD-001-v1.2.0.md` | v1.2.0 | Skill development standard; stated governance status applies | Archetype, ownership, catalog, evidence, security, evaluation and package design |
| EPA-SRC-003 | Planner `RELEASE-QUALIFICATION-REPORT.md` | v3.2.0 historical release | Legacy planner qualification evidence | Interpret historical planner release limitations; not auditor qualification evidence |
| EPA-SRC-004 | `execution-plan-engineering-v4.1.0.zip`, SHA-256 `c739b879cdf3d542767fa0a051b4fb689bb85934f0339d8581a070cab6bc9019`, including SKILL, schemas, validators, migration and qualification reports | v4.1.0; Manifest 2.1.0; WorkPackage 1.1.0; EC/VC/records 1.0.0 | Primary target planner source | v4.1.0 contract compatibility, validator constraints, risk, gates, traceability, schedule, records and qualification limitations |
| EPA-SRC-005 | `TCA-SPEC-001-reference.md` bundled with the pinned planner package | v1.0.0; APPROVED; 2026-12-27 | Normative task-contract architecture | WorkPackage / Execution / Verification separation, records, references, acceptance and lifecycle |
| EPA-SRC-007 | `templates/risk-assessment-matrix.md` bundled with the pinned v4.1.0 archive; retained locally as `risk-assessment-matrix-v1.0.0.md` | v1.0.0 | Calibration cross-reference | Compare weights, score bands and escalation rules against the pinned v4.1.0 validator; do not assume the document alone proves current implementation behavior |
| EPA-SRC-006 | `MIGRATION-v4.0-to-v4.1.md`, `REPAIR-MATRIX-IMPLEMENTATION-v4.1.0.md`, `TCA-CONFORMANCE-TESTS.md` and planner release report | v4.1.0; 2026-12-28 | Change and qualification evidence | Identify deltas, required audit controls and what remains PARTIAL/PENDING |

## Source handling notes

- Exact source artifacts and versions must be recorded in every audit run; this register identifies design inputs for the Auditor package.
- The extracted source archive root name still contains `v4.0.0`; it is not version authority. Use the SKILL front matter and exact archive hash.
- If the pinned v4.1.0 archive, internal manifest or required schemas are unavailable, do not claim exact compatibility or that its validator was run.
- Run only verified, read-only upstream validators after package identity, dependencies, permission and scope are established. Never run arbitrary project code.
- Planner validator success is not behavioral qualification or evidence-truth verification.
- The skill standard and TCA specification guide package design; neither certifies the Auditor's behavior or release approval.

## v2.2.0 internal governance sources

- `profiles/profile-policy.json` — authoritative profile-mandatory matrix and readiness policy.
- `references/gate-criteria-map.json` — mapping for PG0–PG8.
- `references/criteria-catalog.json` — 86 criteria, including v4.1.0-specific controls EPA-076..EPA-086.
- `references/risk-assessment-matrix-v1.0.0.md` — calibration cross-reference; compare against the exact v4.1.0 validator implementation.
- `contracts/plan-audit-report.schema.json` — structured output contract 2.1.0.
- `evaluation/scenario-matrix.json` — 70 prior v3.2-era scenarios; not evidence of v4.1.0 behavioral qualification.
- `evaluation/v4.1-compatibility-scenarios.json` — supplemental v4.1.0 tests awaiting full fixture generation and independent gold adjudication.
