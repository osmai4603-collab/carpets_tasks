# Changelog

## 2.2.0 — 2026-12-28

- Added primary compatibility profile for `execution-plan-engineering@4.1.0` and retained v3.2.0 as a legacy profile.
- Pinned Planner v4.1.0 archive SHA-256; added a non-executing package verifier for archive identity, internal manifest and seven schema IDs.
- Added 11 criteria EPA-076..EPA-086 for TCA separation, WorkPackage purpose, bidirectional traceability, typed risks, evidence-backed gates, dependency-wave order, exact pins, multi-contract aggregation, independent review, completion lifecycle and Execution Safety adapter evidence.
- Expanded criterion catalog and FULL/DRAFT policy from 75 to 86; updated the PG0-PG8 criteria map.
- Added Plan Audit Report contract 2.1.0 with optional planner/TCA compatibility and planner qualification metadata.
- Strengthened report validation to reject unsupported or inconsistent v4.1.0 compatibility claims and to keep the pinned planner qualification status `NOT_QUALIFIED`.
- Added 15 supplemental v4.1.0 behavioral scenario specifications; fixtures, dual gold adjudication, blind host runs and independent release approval remain pending.
- Preserved the historical v3.2.0 compatibility profile and prior 70-scenario registry without reclassifying them as v4.1.0 qualification evidence.
- Auditor release remains `DRAFT — IMPLEMENTED — TOOL TESTED — NOT BEHAVIORALLY QUALIFIED`.

## 2.1.0 — 2026-12-27

- Added a qualification metrics engine for finding precision/recall and per-criterion state/applicability accuracy, coverage, macro-F1, verdict agreement, severity-weighted agreement, blocking classification and readiness agreement.
- Added a fail-closed gold-standard workflow with two independent adjudicators per case, pinned Planner-generated fixture hashes, complete per-criterion applicability/status labels, and hashed adjudication artifacts.
- Added per-run independent review attestations that bind the scenario, fixture, gold case, raw response and structured report by SHA-256.
- Expanded the qualification registry from 56 to 70 cases and added profile coverage.
- Enforced unique scenario/host coverage and a separate Release Approver gate.
- Kept report contract 2.0.0 at that release.
- Behavioral qualification remained pending.

## 2.0.0 — 2026-12-27

- Closed the false-PASS vulnerability by deriving mandatory criteria from authoritative profile policy and catalog metadata.
- Added profile-specific mandatory sets, substantive N/A rationale, CRITICAL/HIGH blocking rules and evidence graph validation.
- Added PG0-PG8 mapping, change-impact scope, read-only snapshots, scenario runner and adversarial tests.
- Report contract major version advanced to 2.0.0; v1.0.0 reports are not automatically accepted.

## 1.0.0 — 2026-12-26

- Initial independent audit skill for plans produced by `execution-plan-engineering@3.2.0`.
