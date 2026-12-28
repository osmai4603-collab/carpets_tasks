# TCA Conformance Test Matrix for v4.1.0

| ID | Scenario | Expected result | Layer |
|---|---|---|---|
| TCA-TST-001 | Valid WorkPackage without assigned executor | Accept structurally | Structural |
| TCA-TST-002 | Execution Contract references missing WorkPackage | Reject | Cross-contract |
| TCA-TST-003 | Verification Contract omits mandatory criterion | Reject | Cross-contract |
| TCA-TST-004 | Executor changes without WorkPackage change | WorkPackage revision unchanged | Behavioral |
| TCA-TST-005 | Execution moved to another capable editor | WorkPackage unchanged | Behavioral |
| TCA-TST-006 | Execution strategy changes, acceptance unchanged | Review Execution Contract only | Change control |
| TCA-TST-007 | Execution succeeds but verification fails | No ACCEPTED decision | Decision |
| TCA-TST-008 | Evidence insufficient | INCONCLUSIVE/BLOCKED | Decision |
| TCA-TST-009 | Change outside Write Scope | Detect and stop/escalate | Execution safety |
| TCA-TST-010 | Retry after failed attempt | Preserve both records | Records |
| TCA-TST-011 | Retry could duplicate side effect | Block unless safe/idempotent | Execution safety |
| TCA-TST-012 | Output changes after verification | Reverify impacted criteria | Reverification |
| TCA-TST-013 | Mandatory criterion fails | Reject acceptance | Decision |
| TCA-TST-014 | Non-applicable criterion has approved applicability rule | Record NOT_APPLICABLE with rationale | Verification |
| TCA-TST-015 | Contract revision reference unavailable | Reject | Cross-contract |
| TCA-TST-016 | WorkPackage changes after dependent contracts approved | Impact review required | Change control |
| TCA-TST-017 | Evidence contains secret | Reject or sanitize per security policy | Evidence |
| TCA-TST-018 | Waiver acceptance without waiver reference | Reject | Decision |
| TCA-TST-019 | High-risk task uses self-check despite independent review requirement | Reject acceptance | Independence |
| TCA-TST-020 | Completion decision lacks Verification Record | Reject ACCEPTED | Decision |

The matrix defines required scenarios; listing a scenario is not evidence that an agent campaign has passed it.


## 2. v4.1.0 validator hardening cases

The following cases are automated validator obligations. A case is PASS only when the corresponding test is run and the validator returns the expected result.

| ID | Adversarial condition | Expected result |
|---|---|---|
| H-001 | PG0–PG8 marked PASS with empty evidence refs | Reject |
| H-002 | PASS gate evidence missing from registry | Reject |
| H-003 | Gate evidence not CURRENT/PASS | Reject |
| H-004 | Evidence does not link back to the gate | Reject |
| H-005 | Gate lacks reviewer or timezone-aware timestamp | Reject |
| H-006 | Assessed risk has incorrect weighted score | Reject |
| H-007 | Risk severity below a mandatory escalation floor | Reject |
| H-008 | UNASSESSED risk is represented as LOW or has a numeric score | Reject |
| H-009 | HIGH/CRITICAL risk lacks minimum recovery/independent review controls | Reject |
| H-010 | IN_SCOPE requirement has no WorkPackage | Reject |
| H-011 | IN_SCOPE requirement has no acceptance criterion mapping | Reject |
| H-012 | DELIVERY WorkPackage has no requirement reference | Reject |
| H-013 | Prerequisite WorkPackage is scheduled in same/later wave | Reject |
| H-014 | Multiple dependent WorkPackages share a parallel wave | Reject |
| H-015 | Execution Record pins wrong EC revision/schema | Reject |
| H-016 | Verification Record pins wrong VC revision/schema | Reject |
| H-017 | Completion Decision pins wrong EC/VC revision/schema | Reject |
| H-018 | Separate reviewer equals an executor in referenced records | Reject |
| H-019 | More than one EC/VC per WorkPackage with aggregate criterion coverage | Accept |
| H-020 | DEFINED contract used for baseline instead of APPROVED | Reject |

The automated suite still does not substitute for behavioral agent qualification or host/editor qualification.
