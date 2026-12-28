# Report Contract Migration — 2.0.0 to 2.1.0

Report contract 2.1.0 is an additive minor update. It preserves the 2.0.0 required report fields and adds optional planner/TCA compatibility and planner qualification metadata.

## Added optional compatibility fields

- `planner_contract_profile`
- `task_contract_specification`
- `work_package_schema`
- `execution_contract_schema`
- `verification_contract_schema`
- `execution_record_schema`
- `verification_record_schema`
- `completion_decision_schema`
- `risk_register_model`
- `planner_qualification_status`
- `qualification_notes`

## Rules

- Set `schema_version` to `2.1.0` for new reports.
- Retained v2.0.0 reports remain usable as historical inputs to `PLAN_CHANGE_IMPACT`; the report validator accepts v2.0.0 or v2.1.0 as prior audit report versions after hash and plan identity checks.
- `compatibility_status=COMPATIBLE` does not imply planner qualification.
- For the pinned planner v4.1.0 archive, `planner_qualification_status` must remain `NOT_QUALIFIED`.
- Never infer the new metadata from a version string alone; pin package archive, internal file manifest and schema identities.
- `execution_authorization` remains `false`.
