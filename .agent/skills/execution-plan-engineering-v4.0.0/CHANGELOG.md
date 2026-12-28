# Changelog

## 4.1.0 — 2026-12-28 — DRAFT / HARDENING RELEASE

### Fixed
- Enforced evidence-backed PG0–PG8 PASS states, including reviewer, timezone-aware timestamp, current passing evidence, and reverse gate linkage.
- Enforced typed risk assessments, weighted score recalculation, mandatory escalation floors, and minimum controls for HIGH/CRITICAL risks.
- Enforced requirement-to-WorkPackage and requirement-to-acceptance-criterion traceability in both directions.
- Enforced dependency-respecting schedule-wave order and prohibited dependent WorkPackages from sharing a wave.
- Fixed independent-review validation order so execution records are indexed before reviewer-independence checks.
- Enforced exact id + contract_revision + schema_version pins for execution, verification, and completion records.
- Replaced the exactly-one execution/verification contract baseline restriction with one-or-more, supporting multi-contract WorkPackages.
- Required APPROVED contracts for baseline status; DEFINED is no longer baseline-eligible.

### Changed
- Plan Manifest schema updated to 2.1.0 with a typed risk register and explicit risk-register completion assessment.
- WorkPackage schema updated to 1.1.0 with DELIVERY/ENABLER purpose and explicit rationale for unlinked enablers.
- Verification coverage is evaluated across all Verification Contracts belonging to a WorkPackage.
- Release and qualification statements distinguish automated validator tests from behavioral/editor-host qualification.

### Qualification
- Automated results are recorded in `RELEASE-QUALIFICATION-REPORT.md` after execution in this package.
- Behavioral agent qualification, VS Code/Antigravity host qualification, and execution-safety adapter conformance remain pending unless separately evidenced.

## 4.0.0 — 2026-12-27 — HISTORICAL BASELINE
- Initial TCA three-contract architecture. See `HISTORICAL-v4.0.0-BASELINE.md` for the preserved release notes.
