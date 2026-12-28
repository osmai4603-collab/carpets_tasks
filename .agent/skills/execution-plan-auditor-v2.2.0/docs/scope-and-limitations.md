# Scope and Limitations — v2.2.0

- Primary planner compatibility is `execution-plan-engineering@4.1.0` with exact archive, package manifest and schema pins.
- Legacy v3.2.0 support is retained through a separate compatibility profile.
- v4.0.0 is transitional and must be independently pinned; it is not silently treated as v4.1.0.
- A `COMPATIBLE` status denotes exact package/schema compatibility only. It does not qualify planner-agent behavior, editor hosts, Execution Safety integration or production readiness.
- Planner v4.1.0 remains `NOT_QUALIFIED` according to its pinned release report.
- 15 v4.1-specific behavioral scenarios are specified but have no complete fixtures, approved gold outcomes or agent runs.
- The auditor is read-only and cannot execute, repair, authorize, deploy or claim implementation success.
