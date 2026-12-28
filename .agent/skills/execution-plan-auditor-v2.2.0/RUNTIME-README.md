# Runtime Package — Execution Plan Auditor 2.2.0

This package is the agent-facing runtime subset. Evaluator-only fixtures, mutation briefs, gold-standard data, adjudication templates, tests and build reports are excluded.

Primary target: `execution-plan-engineering@4.1.0`; legacy v3.2.0 compatibility is separately documented. The v4.1.0 contract set is pinned in `references/plan-v4.1.0-compatibility.md`.

The Plan Audit Report contract is version 2.1.0. `execution_authorization` is always false. Planner package compatibility and planner behavioral qualification are separate dimensions; the pinned v4.1.0 source remains `NOT_QUALIFIED`.


Runtime includes its own `MANIFEST.sha256`, generated from the exact Runtime file allowlist. It is not a copy of the Development manifest; run `python tools/verify_manifest.py` after extraction to verify the Runtime contents.
