# Compatibility Profile — execution-plan-engineering v4.1.0

**Profile:** `V4_1_TCA`  
**Skill package:** `execution-plan-engineering@4.1.0`  
**Release state from pinned source:** `DRAFT — AUTOMATED STRUCTURAL / HARDENING TESTS PASS; BEHAVIORAL / HOST QUALIFICATION PENDING`  
**Normative contract architecture:** `TCA-SPEC-001@1.0.0` (APPROVED)

## 1. Exact upstream identity

The exact source archive inspected for this profile is `execution-plan-engineering-v4.1.0.zip`, SHA-256:

`c739b879cdf3d542767fa0a051b4fb689bb85934f0339d8581a070cab6bc9019`

The extracted package's root folder happens to retain the historical name `execution-plan-engineering-v4.0.0`; do not use that folder name as version evidence. The authoritative skill front matter states `4.1.0`. Verify the archive hash, internal `MANIFEST.sha256`, planner Skill version and all schema `$id` values before claiming exact compatibility. Use `tools/verify_planner_package.py`; it does not execute planner code.

## 2. Pinned contract set

| Artifact | Required version / identity |
|---|---|
| Planner skill | `4.1.0` |
| Plan Manifest | `2.1.0` — `urn:execution-plan:manifest:2.1.0` |
| Task Contract Architecture | `TCA-SPEC-001@1.0.0` — APPROVED |
| WorkPackage Contract | `1.1.0` — `urn:execution-plan:work-package:1.1.0` |
| Execution Contract | `1.0.0` — `urn:tca:execution-contract:1.0.0` |
| Verification Contract | `1.0.0` — `urn:tca:verification-contract:1.0.0` |
| Execution Record | `1.0.0` — `urn:tca:execution-record:1.0.0` |
| Verification Record | `1.0.0` — `urn:tca:verification-record:1.0.0` |
| Completion Decision | `1.0.0` — `urn:tca:completion-decision:1.0.0` |
| JSON Schema dialect | Draft 2020-12 |
| Separate handoff contract | Not the v4.1.0 primary contract; Execution Safety adapter is transitional |
| Risk assessment matrix | `risk-assessment-matrix.md` — `1.0.0` (normative factor weights, score bands and escalation rules) |
| Risk register structure | `risk_register_assessment` embedded in Plan Manifest `2.1.0` (status/reviewer/timestamp/evidence controls) |

## 3. Mandatory v4.1.0 audit controls

1. **TCA separation:** WorkPackage answers what/why/result; Execution Contract defines how, constraints and allowed/prohibited actions; Verification Contract defines proof, methods, evidence and independence. Do not conflate the contracts.
2. **Work purpose:** every `DELIVERY` WorkPackage has at least one requirement reference. An unlinked `ENABLER` has a specific rationale. These labels do not excuse orphaned work.
3. **Bidirectional traceability:** every `IN_SCOPE` requirement maps to one or more WorkPackages and at least one acceptance criterion. Each criterion maps only to requirements referenced by its WorkPackage.
4. **Risk integrity:** recalculate weighted scores from all typed factor values; apply escalation floors; verify HIGH/CRITICAL controls; do not treat `UNASSESSED`/`UNKNOWN` as LOW. Baseline risk-register assessment must be COMPLETE, reviewed, timestamped and evidence-backed.
5. **Gate integrity:** each PG0–PG8 `PASS` requires a named reviewer, timezone-aware timestamp, zero blockers, CURRENT/PASS evidence and bidirectional gate/evidence linkage. Do not inherit historical PASS states.
6. **Schedule/DAG:** every dependency precedes its dependent in wave sequence; dependent WorkPackages cannot share a wave; SEQUENTIAL has one WorkPackage; PARALLEL_CONDITIONAL has explicit conditions.
7. **Exact reference pinning:** each operational record and completion decision pins exact contract type, ID, `contract_revision` and `schema_version`.
8. **Multi-contract support:** permit one-or-more ECs and VCs per WorkPackage. Aggregate Verification coverage across every VC and ensure the union covers all acceptance criteria.
9. **Independent reviewer:** check the verifier against every executor referenced by the execution attempt(s), not a partial or prematurely evaluated index.
10. **Completion lifecycle:** ACCEPTED requires successful execution, passed mandatory verification, criterion-linked evidence and exact contract pins. Preserve retries and unique attempt numbers.
11. **Approval:** baseline eligibility requires APPROVED contracts; DEFINED is not baseline-eligible.
12. **Execution Safety adapter:** v4.1.0 documents ADP-001..ADP-010, but the native Execution Safety TCA upgrade and adapter conformance campaign remain pending. Documentation is not executed conformance evidence.

## 4. Validation sequence

- Verify exact source archive identity and package file inventory with `tools/verify_planner_package.py`.
- Confirm seven schema `$id` values and Draft 2020-12.
- Only after exact identity and permission are established, run the exact planner package's `validate_schema_catalog.py` and `validate_contract_bundle.py`; do not discover or run arbitrary scripts in the project.
- Inspect the plan, its source artifacts and actual evidence independently. A validator PASS is structural/semantic tool evidence for tested rules; it does not establish evidence truth, sound risk judgment, agent behavior, editor-host operation or release qualification.
- Keep input plan files read-only and maintain the Auditor's own pre/post tree-preservation requirements.

## 5. Compatibility and qualification are separate

`compatibility_status=COMPATIBLE` means the exact planner package identity and contract/schema set match this profile. It does **not** mean the planner agent is behaviorally qualified. For the pinned v4.1.0 package, report `planner_qualification_status=NOT_QUALIFIED` because its release report leaves the following pending: Execution Safety native adapter conformance, full TCA operational campaign, record interruption/output-change/recovery cases, independent planner-agent behavioral qualification, VS Code and Antigravity host qualification, and independent release approval.

Do not turn an automated validator pass (40/40 reported by the source package) into a planner qualification claim. Do not infer production readiness. Plan readiness, package compatibility and planner-agent qualification are separate report dimensions.

## 6. When exact package identity is unavailable

If only a version string, extracted folder name or schema fragments are supplied, do not claim exact compatibility. Set the compatibility status to `NOT_ASSESSED`, `PARTIALLY_COMPATIBLE` or `BLOCKED` as supported by the evidence; record the missing artifact and withhold baseline readiness. The v4.1.0 compatibility profile does not authorize execution.
