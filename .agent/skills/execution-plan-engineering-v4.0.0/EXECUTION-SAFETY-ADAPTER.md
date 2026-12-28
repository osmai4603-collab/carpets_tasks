# Transitional Adapter — Execution Contract to Handoff 2.1.0

## Status and boundary

This adapter supports temporary interoperability with the unchanged `execution-safety@3.2.0`. It does not make Handoff Contract 2.1.0 equivalent to the approved TCA Execution Contract and does not claim that execution-safety v3.2.0 is TCA-conformant.

## Mapping rules

- `work_package_ref` and task identity map to the exact legacy task identity; preserve the v4 WorkPackage revision separately.
- `execution_role` and `required_capabilities` map to role/capability descriptions, not a forced named agent.
- `preconditions` and `dependency_readiness` map to legacy readiness/preflight requirements.
- `allowed_actions`, `prohibited_actions`, `write_scope`, `protected_resources`, and `change_constraints` are authoritative. The adapter MUST NOT broaden them.
- `failure_policy`, `retry_policy`, `rollback_policy`, and `checkpoint_policy` map to legacy recovery controls without weakening any stricter rule.
- `concurrency_policy` maps to legacy parallel-safety assessment. A planning wave is never proof of safe parallel execution.
- Legacy handoff output is input evidence for constructing an `Execution Record`; it is not itself a Verification Record or Completion Decision.

## Fail-closed behavior

If a v4 constraint cannot be represented in Handoff 2.1.0, stop the handoff and report `ADAPTER_INCOMPATIBLE`. Do not omit or weaken the constraint. A human-authorized alternative contract or an updated execution-safety skill is required.

## Retirement condition

Retire this adapter only after a compatible, independently qualified execution-safety release consumes Execution Contract 1.0.0 and emits Execution Record 1.0.0 directly.


## 6. v4.1.0 hardening and adapter qualification boundary

This adapter remains **TRANSITIONAL / NOT QUALIFIED**. The validator improvements in execution-plan-engineering do not prove that execution-safety@3.2.0 can consume every TCA Execution Contract field without semantic loss. The adapter MUST preserve, at minimum:

| TCA Execution Contract | Legacy Handoff destination | Required behavior |
|---|---|---|
| `work_package_ref` | task/plan identity fields | Preserve exact id, contract revision, and schema version in adapter metadata. |
| `execution_strategy`, `execution_steps` | task instructions / steps | Preserve order and intent; do not collapse ordered steps. |
| `allowed_actions`, `prohibited_actions` | allowed/forbidden actions | Preserve both sets; overlap is a hard failure. |
| `write_scope` | write scope | Preserve allow/deny rules and permitted operations; never widen scope. |
| `protected_resources`, `change_constraints` | protected files/resources and constraints | Preserve every restriction; unsupported fields cause fail-closed rejection. |
| `preconditions`, `dependency_readiness` | preflight / readiness gates | Every unmet precondition blocks handoff. |
| `concurrency_policy` | concurrency controls | Unsupported or ambiguous concurrency policy blocks parallel execution. |
| `failure_policy`, `retry_policy` | failure/retry behavior | Preserve idempotency, retry ceiling, stop conditions, and recovery requirements. |
| `handoff_requirements`, `deviation_policy` | handoff / deviation rules | Preserve required outputs, evidence, approval, and deviation escalation. |

### Mandatory adapter conformance cases

- ADP-001: round-trip preservation of exact contract identity and pinned WorkPackage revision.
- ADP-002: no lost or widened allowed/prohibited action.
- ADP-003: no widening of ALLOW_LIST or weakening of deny/protected resources.
- ADP-004: unsupported non-empty TCA field fails closed rather than being silently dropped.
- ADP-005: unmet precondition prevents handoff.
- ADP-006: non-idempotent retry policy is not translated into automatic retry.
- ADP-007: concurrency restrictions survive conversion.
- ADP-008: all original source references and evidence references remain traceable.
- ADP-009: legacy execution result maps to an Execution Record without inventing fields or evidence.
- ADP-010: adapter output is deterministic for identical inputs.

No adapter conformance case is considered passed merely because this table exists. Until these cases are executed and independently reviewed, the compatibility status remains pending and production execution must apply the stricter source/legacy restriction.
