# Phase 8 Independent Specialist Validation Protocol

**Project:** OJEK ONLINE
**State:** Preparation-only protocol; validation has not started.
**Reviewer identity:** NOT_IDENTIFIED · **Appointment/acceptance:** PENDING · **Technical implementation:** NOT AUTHORIZED.

## 1. Authority and purpose

This protocol helps an Owner-appointed, accepted specialist review the Phase 8 documentation and authorized evidence. It is subordinate to the Owner Decision Record, Master Register, applicable gate records, and existing acceptance criteria. It creates no new Owner decision, acceptance threshold, gate status, permission, or implementation authority.

The Owner retains decisions and gate acceptance. The specialist provides an independent, evidence-referenced assessment within assigned competence and authorized scope. The specialist may report FAIL, PARTIAL, NOT ASSESSABLE, BLOCKED, or insufficient evidence. A report does not itself close a CR/gate or authorize implementation.

## 2. Entry conditions

Do not begin substantive review until all applicable items are recorded:

1. Owner appointment through the existing Q-ODR-020 governance path; reviewer identity and assignment recorded.
2. Reviewer qualification evidence for each assigned area; independence basis and conflict-of-interest declaration reviewed.
3. Reviewer acceptance, scope, exclusions, method, evidence IDs, target/environment (if any), limitations, schedule, and reporting form recorded.
4. Source-owner evidence permissions and any controlled inspection route separately approved; use only sanitized/necessary data.
5. Exact review snapshot identified, including source/document versions, hashes, repository commit and dirty/uncommitted status. Re-hash handoff artifacts at receipt. Do not assume current workspace hashes bind prior source states.
6. Criteria identified from current authoritative records. Where no criterion/decision exists, label `CRITERIA_PENDING_OWNER` or `CRITERIA_PENDING_SPECIALIST`; do not invent a threshold.

If an entry condition is unmet, record the affected scope as PENDING, BLOCKED, or NOT ASSESSABLE and do not imply review acceptance.

## 3. Review scope

The Owner may assign one or more of the following areas. Reviewer must state included/excluded criteria explicitly.

### A. Governance and Owner decisions

- Q-ODR-001–021 against `PHASE_8_OWNER_DECISION_RECORD.md`, Master Register, Priority Matrix, and downstream documents.
- Confirm decisions are not expanded beyond their recorded scope; historical decision snapshots are not mistaken for current status.
- Verify current gate and status references only; do not change them.

### B. Architecture and database readiness

- TD-16; TD-17; TD17-01; TD-08/09 status boundaries.
- Conceptual/physical design separation; schema governance; migration and rollback planning; integrity; backup/restore and operational readiness evidence.
- A source or plan review is not approval of physical schema or migration.

### C. Security and access control

- Auth and authorization gates; RBAC Revision 2 only; role/resource/action consistency; Manager read-only; Merchant Admin-managed model and TBD granular permissions.
- Driver-document minimal metadata/private-reference boundary; secret isolation; audit logging and access governance.
- Distinguish documentary matrix, source review, executed tests and runtime enforcement. No auth implementation is in scope under current gate state.

### D. Privacy and synthetic data

- G01–G04 and G10 acceptance criteria; CR-09; origin/generator provenance; identity safety; isolation; re-identification; lineage; lifecycle/retention.
- Separate synthetic data provenance from feature simulation. Synthetic fixtures do not prove wallet/payment/provider behavior is real or effective.
- No identification of individuals; no raw personal data in report.

### E. Business decisions and reporting

- Wallet remains conceptual and simulation-only; Rating deferred / INACTIVE_MVP; notifications in-app only.
- Manager read-only. CSV only for MGR-003, MGR-004, MGR-005, MGR-006, MGR-007 and MGR-010, and only for actual, available, permitted data.
- No fabricated rows/totals/metrics or claims of real transactions. No runtime export or data query unless separately authorized.

### F. Evidence and operational readiness

- TD, CR-01–12, G01–G10, PREQ-DES, PREQ-ENV, PREQ-SEC, PREQ-EVD and PREQ-OPS in the acquisition matrix.
- Traceability, artifact identity/integrity, review reproducibility, environment/operational evidence, and handoff limitations.
- Current dependency and status records remain authoritative; request/schedule/template is not evidence fulfillment.

## 4. Review method

For each claim, record criterion/source, evidence ID and reference, source owner category, artifact version/date/hash where available, method actually used, finding, limitation, and outcome. Use the least intrusive method that answers the authorized question.

Review layers must be reported separately:

| Method layer | What it can establish | What it does not establish by itself |
|---|---|---|
| Documentary validation | Decision consistency, documented scope, traceability, presence/absence of records | Source behavior, effective configuration, runtime or operational effectiveness |
| Source-code review | Static implementation structure and source-level concerns for the exact hashed snapshot | Test result, deployment identity, effective configuration, runtime behavior or security acceptance |
| Static analysis | Results of a named tool/version on identified files and configuration | Correct deployment, runtime behavior, data lineage or comprehensive security |
| Test execution | Outcomes for named tests, command, environment, version and date, if separately authorized | Production behavior, untested controls, environment separation or independent acceptance |
| Runtime verification | Observed behavior for an identified target/environment under authorized method | Other targets/builds, database/backup operations, or untested cases |
| Environment verification | Authorized target classification/configuration attestations or controlled findings | Database integrity, application security, or secret values not in scope |
| Database verification | Authorized schema/data/backup evidence for a defined target and method | Runtime application authorization or other database targets |
| Operational verification | Approved evidence of operational procedure and actual recorded operation | Unobserved services, periods, or deployments |

Do not use one method label as a proxy for another. Do not claim an unperformed method.

## 5. Validation criteria and outcome rules

Use only acceptance criteria in the cited Owner/gate/CR/G/PREQ sources. The following outcome semantics describe reviewer reporting, not new project acceptance thresholds:

- **PASS:** The evidence inspected is traceable, authorized, within scope, and satisfies the existing stated criterion for the reviewed claim; limitations are disclosed. A PASS applies only to the explicitly assessed claim and method.
- **PARTIAL:** Relevant evidence exists, but at least one required element, dependency, trace, approval, or validation is incomplete.
- **FAIL:** Evidence contradicts an explicit criterion, or an observed condition does not meet it. Cite the exact criterion and evidence; do not infer a violation from missing evidence alone.
- **NOT ASSESSABLE:** Evidence or access is insufficient to reach a supported conclusion. State whether the cause is missing evidence, denied access, undefined criterion, unsuitable artifact, or method limitation.

Also record **BLOCKED** where source governance says a review/action cannot proceed. BLOCKED is a process/access state and does not replace the four outcome values. Where no authoritative criterion exists, use `CRITERIA_PENDING_OWNER`; where expert judgment itself must define a method or sufficiency, use `CRITERIA_PENDING_SPECIALIST`. Any later criterion/decision must follow its existing Owner process.

### 5.1 Area-specific review matrix

| Area | Validation question and evidence | PASS | PARTIAL | FAIL | NOT ASSESSABLE | Boundaries / source |
|---|---|---|---|---|---|---|
| A. Governance/decisions | Do Q-ODR-001–021 and dependent documents preserve the recorded decision, rationale/scope and gates? Inspect Owner Record, Master Register, Priority Matrix and dated dependent docs. | All assigned decision references match the controlling record and no unapproved expansion is found in reviewed scope. | Traceability exists but one or more dependent references are incomplete, stale, or ambiguous. | A reviewed artifact asserts a different approved decision or status without authority. | Required authoritative record/snapshot cannot be obtained or version identity is unclear. | Owner Record controls; historical addenda must be dated/contextualized. No decision changes. |
| B. Architecture/database | Is the selected design evidence sufficient for the current TD-16/17 criteria and do prerequisites retain conceptual/physical boundaries? Inspect 8B/8C, migration plan, integrity and backup evidence as authorized. | Only if the assigned existing criteria are met with reviewed evidence and formal required decision record; documentary review alone does not approve TD-16/17. | Some design/evidence exists but package, approval, or operational dependency is incomplete. | Evidence shows a direct contradiction to an explicit approved constraint or claimed gate result. | Physical target/environment/database evidence is unavailable or access is not authorized. | TD-16 PROPOSED / NOT APPROVED; TD-17 partial; TD17-01 PENDING. DDL/migration/backup/restore execution is outside this protocol. |
| C. Security/access | Is R2 consistent with Q-ODR-012 and related decisions? Is evidence sufficient for the specifically assigned source/test/runtime claim? Inspect R2, source/tests and only authorized results. | Documentary PASS only for matrix consistency if criteria/traceability align. Runtime PASS requires separately authorized method and actual evidence for the precise target/controls. | Matrix/source exists but endpoint coverage, tests, policy, reviewer or runtime proof is incomplete. | Actual reviewed evidence contradicts an explicit role/privacy/gate boundary. | No relevant authorized evidence or target is available; use NOT ASSESSABLE rather than infer enforcement. | R2 is current documentary baseline; Manager read-only; Merchant granular permissions remain TBD; auth remains deferred/BLOCKED. |
| D. Privacy/synthetic data | Do authorized evidence items meet ratified G01–G04/G10 and CR-09 criteria? Review value-free provenance, identity/linkage analysis, isolation and lifecycle evidence. | Criterion-specific evidence and required independent judgment support the criterion, with limitations/residual risk explicit. | Policy/source/path exists but provenance, field coverage, isolation, lineage, mitigation, or acceptance is incomplete. | Authorized evidence directly fails an explicit criterion or reveals a boundary breach. | Protected data/evidence is unavailable, not authorized, or criteria need specialist judgment; record exact cause. | Use Phase 7D accepted criteria; G03/re-identification method may be `CRITERIA_PENDING_SPECIALIST`. No raw personal data or person lookup. |
| E. Business/reporting | Do documents and evidence preserve Q-ODR-008/009/015/017 and R2 Manager boundaries? Inspect decision mapping, approved screen list, data lineage and authorized output evidence if any. | Documentary decision consistency may pass; data/export claim only passes if actual available/permitted source lineage and acceptance evidence satisfy the existing criteria. | Scope is recorded but fields, lineage, effective controls or output evidence is incomplete. | Evidence asserts real Wallet/rating/provider activity, expands CSV screens/data, or violates another recorded boundary. | No authorized source/output/environment is available to verify a runtime/export claim. | Wallet simulation-only; Rating INACTIVE_MVP; notifications in-app; CSV six screens only, actual/available/permitted data. |
| F. Evidence/operations | Are each assigned TD/CR/G/PREQ artifacts current, identifiable, traceable, reproducible and accepted by the proper authority? | Every assigned item has exact evidence references, source/date/version/method, limitations and required acceptance. | Index/plan/source exists but underlying evidence, lineage, acceptance, or reproducibility is incomplete. | Evidence integrity/provenance is contradicted or an item is represented as received/accepted when it is not. | Evidence is absent, inaccessible, unidentifiable, or cannot be safely examined. | Use the 54-entry acquisition matrix and Phase 8 evidence audit; operational verification requires separate authorized evidence. |

Existing precise technical thresholds and domain criteria must be taken from authoritative records. Where not recorded, use `CRITERIA_PENDING_OWNER` or `CRITERIA_PENDING_SPECIALIST`; do not make up a test, retention value, severity limit, schema rule, business behavior, or pass threshold.

## 6. Evidence inventory and handling

Use `PHASE_8_SPECIALIST_VALIDATION_READINESS_REPORT.md` §6 for the current hash-indexed handoff snapshot and `PHASE_8_EVIDENCE_ACQUISITION_MATRIX.md` for required evidence/provider/authority dependencies. The acquisition status update and evidence audit report contain current per-ID classifications. Reconfirm hashes when files are handed off; repository is dirty and the commit ID alone does not identify these working-copy contents.

Evidence classes to label in the review:

1. **Available:** actual record/source available for inspection; state precisely what the artifact establishes.
2. **Partial:** relevant artifact exists but only supports part of the criterion.
3. **Plan/template only:** design, policy, checklist, request or test definition without target evidence/results.
4. **Missing:** not found in the audited scope; report search limits.
5. **External pending:** requires authorized Owner/custodian/administrator/evidence-provider record.
6. **Specialist pending:** requires competent independent judgment and recorded result.

Never attach password, token, private key, credential, raw `.env`, secret store export, unnecessary personal data, or production DB export. Follow `PHASE_7D_24_SAFE_EVIDENCE_SUBMISSION_SPECIFICATION.md` and the source-owner's approved channel. If safe access is unavailable, mark the item BLOCKED or NOT ASSESSABLE.

## 7. Finding and priority conventions

Each finding must have a unique reviewer-local ID such as `SVF-001`. This is a report-local reference, not an official project blocker ID; do not replace or invent TD/CR/G identifiers.

Severity labels describe observed impact, not pass criteria or a new governance status:

- **Critical:** evidence demonstrates an immediate severe exposure or direct breach of a non-negotiable boundary.
- **High:** evidence demonstrates a material security, privacy, integrity, or authorization weakness that blocks the assessed scope.
- **Moderate:** evidence demonstrates a bounded gap or incomplete control that affects confidence or a required dependency.
- **Low:** limited traceability or documentation issue without evidence of direct material exposure.
- **Informational:** observation that does not assert a control failure and may help future review.

The reviewer explains severity and cites the evidence. Do not reinterpret severity assigned in existing CR records. If priority is used, label it reviewer recommendation and define the dependency it addresses; it is not an official project priority or authorization.

Each finding records: unique local ID; related existing TD/CR/G/PREQ/Q-ODR; observation; exact criterion; evidence reference/hash; method; outcome; severity/rationale; limitation; corrective evidence/action; responsible category; dependency/approval required; and suggested acceptance evidence. Owner/gate authority decides disposition/status under canonical governance.

## 8. Reproducibility, limitations and report protocol

Reviewer records repository commit plus dirty/uncommitted state, file path/version/date/hash for each material item, tools and version if static analysis or tests are separately authorized, exact commands only when actually executed, target/environment identity where authorized, and evidence handling/redaction. A path or hash proves byte identity only, not origin, approval, deployment or truth.

The report must separate methods and outcomes by criterion. Include inaccessible evidence, omitted scopes, dependence on provider assertions, time limits, reviewer competence boundaries and any pending Owner/specialist criteria. Do not generalize a source-code review into runtime verification or a documentary finding into operational acceptance.

Reviewer signs and dates only after work is complete. Owner records any acceptance/status change in existing governance documents. Until an explicit Owner decision changes them, preserve: TD-16 PROPOSED / NOT APPROVED; TD-08/09 BLOCKED; TD17-01 PENDING; TD-17 partial approvals; CR-01–12 OPEN; CR-09/10 UNASSESSED; G01–G10 NOT MET; Independent Specialist Validation PENDING; Phase 8 not closed; implementation NOT AUTHORIZED.

## 9. Source references

- Owner authority and gates: `PHASE_8_OWNER_DECISION_RECORD.md` §§1,7–15; `PHASE_8_OWNER_DECISION_MASTER_REGISTER.md`; `PHASE_8_OWNER_DECISION_PRIORITY_MATRIX.md`.
- Evidence baseline: `PHASE_8_EVIDENCE_ACQUISITION_MATRIX.md`; `PHASE_8_EVIDENCE_AUDIT_REPORT.md`; `PHASE_8_EVIDENCE_REQUEST_REGISTER.md`; `PHASE_8_EVIDENCE_ACQUISITION_STATUS_UPDATE.md`.
- R2: `PHASE_8F_R2_RBAC_ROLE_RESOURCE_ACTION_MATRIX.md` Revision 2; `PHASE_8F_R2_REVISION_2_VALIDATION_REPORT.md` (the requested non-8F filename is absent).
- Specialist process: `PHASE_7D_24_INDEPENDENT_REVIEW_READINESS_PACKAGE.md`; `PHASE_7D_07A_SPECIALIST_REVIEW_EXECUTION_PLAN.md`; `PHASE_7D_08A_HUMAN_SPECIALIST_VALIDATION_PLAN.md`; `PHASE_7D_08C_REVIEWER_RECRUITMENT_AND_READINESS_PACKAGE.md`; `PHASE_7D_24_SAFE_EVIDENCE_SUBMISSION_SPECIFICATION.md`.
- Closure/readiness: `PHASE_8_FINAL_CLOSURE_REVIEW_REPORT.md`; `PHASE_8_DOCUMENTATION_ALIGNMENT_REPORT.md`; `PHASE_8_IMPLEMENTATION_AUTHORIZATION_PREREQUISITES.md`; `PHASE_8F_READINESS_CLOSURE_ASSESSMENT.md`.
