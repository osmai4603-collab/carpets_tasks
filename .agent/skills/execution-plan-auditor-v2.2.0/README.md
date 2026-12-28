# Execution Plan Auditor v2.2.0

**Primary planner target:** `execution-plan-engineering@4.1.0` (`V4_1_TCA`)  
**Legacy compatibility:** `execution-plan-engineering@3.2.0`  
**Normative contract architecture:** `TCA-SPEC-001@1.0.0`  
**Report contract:** `2.1.0`  
**Release state:** `DRAFT — IMPLEMENTED — TOOL TESTED — NOT BEHAVIORALLY QUALIFIED`

## What changed in v2.2.0

- Added exact v4.1.0 planner compatibility metadata and package-identity verification.
- Added 11 criteria (`EPA-076..EPA-086`) for TCA separation, DELIVERY/ENABLER purpose, bidirectional traceability, typed risk scoring, evidence-backed PG0-PG8, dependency-wave ordering, exact reference pins, multi-contract aggregation, reviewer independence, completion lifecycle and Execution Safety adapter limitations.
- Expanded the catalog from 75 to 86 criteria; updated profile policy, PG map and fail-closed report validation.
- Added report contract 2.1.0 with optional versioned compatibility and planner qualification fields.
- Preserved the v3.2.0 legacy profile and the historical 70-scenario v2.1.0 registry. That Gold Standard is not a qualification oracle for Auditor v2.2.0.
- Added 15 supplemental v4.1.0 behavioral scenario specifications. Fixtures and independent gold adjudication are still pending. A fresh v2.2.0-bound qualification campaign must cover the legacy regression and v4.1.0 cases before release qualification.

## Important qualification distinction

The pinned Planner v4.1.0 package is structurally/semantically hardened by automated tests, but its own release report states `DRAFT / NOT QUALIFIED`. The risk matrix is `1.0.0`; the risk-register assessment object belongs to Manifest `2.1.0`. Execution Safety adapter conformance, remaining TCA operational campaign cases, independent planner-agent behavior, VS Code/Antigravity host qualification and release approval remain pending. `compatibility_status=COMPATIBLE` is not planner behavioral qualification and is not production readiness.

## Package map

- `SKILL.md` — read-only independent audit procedure and boundaries.
- `references/plan-v4.1.0-compatibility.md` — exact v4.1.0 contract profile and audit controls.
- `references/planner-compatibility-matrix.json` — machine-readable compatibility profiles.
- `references/criteria-catalog.json` — authoritative 86-criterion catalog.
- `references/risk-assessment-matrix-v1.0.0.md` — calibrated risk reference; its scoring rules are cross-checked against the pinned v4.1 validator, not assumed blindly.
- `profiles/profile-policy.json` — authoritative mandatory criterion sets.
- `references/gate-criteria-map.json` — PG0-PG8 mapping.
- `contracts/plan-audit-report.schema.json` — report contract 2.1.0.
- `tools/verify_planner_package.py` — verifies the pinned upstream planner package identity without executing its code.
- `validation/validate_audit_report.py` — validates audit report, evidence and readiness invariants.
- `evaluation/v4.1-compatibility-scenarios.json` — 15 supplemental cases, pending full fixtures and gold adjudication.

## Use

Ask the Auditor to inspect the plan root, identify the exact planner package/profile, read the real source and evidence artifacts, and produce `audit-report.md`, `audit-report.json`, `findings.csv` and `evidence-index.md` outside the plan tree. Do not expose evaluation briefs, mutation briefs, gold labels or adjudication artifacts to the Auditor agent during blind qualification.

`execution_authorization` must always remain `false`. The Auditor never repairs the plan, executes project code, or grants permission for execution or parallel work.

## Verification

```bash
python validation/validate_audit_report.py examples/sample-audit-report.json
python -m unittest discover -s tests -v
python tools/verify_manifest.py
```

The v4.1 supplemental suite is not yet qualified. The embedded v2.1 Gold Standard remains historical and pending; it cannot qualify Auditor v2.2.0. See `evaluation/v2.2-qualification-roadmap.md`. Passing package tests does not qualify the Auditor agent.
