# Phase 8 Scope and Readiness Plan

**Project:** OJEK ONLINE  
**Mode:** Read-only planning, documentation, and reconciliation  
**Status:** PHASE 8 PLAN BASELINE — READY FOR OWNER SCOPE DECISION — IMPLEMENTATION NOT AUTHORIZED  
**Date:** 15 December 2026

## 1. Executive summary

This plan defines a staged path for Backend Foundation, Database Design Review, Database Readiness, API Foundation Planning, and Security Foundation Planning. It does not start implementation or authorize changes to code, configuration, database, schema, dependencies, tests, or runtime systems.

The latest Phase 7D records say documentation review is complete, evidence acceptance is partial/unmet, CR-01 through CR-12 remain open, and independent specialist validation is pending. Phase 7D readiness is **READY WITH CONDITIONS** for planning and decision submission, but implementation readiness is **NOT READY**. TD-08 and TD-09 remain implementation blocked; TD-16 remains proposed/not approved; TD17-01 remains pending environment confirmation. This plan does not alter those states.

Phase 8 planning may refine options, dependencies, contracts, and evidence requirements. Any technical work must wait for the applicable decisions and gate approvals plus separate explicit Owner implementation authorization.

## 2. Current project condition

### 2.1 Governance and evidence

- Phase 7C administrative closure is recorded **CLOSED**, with formal closure verification **PASS**. Phase 7C implementation remains **BLOCKED / NOT IMPLEMENTED**.
- Phase 7D documentation review is **COMPLETE**. Evidence acceptance is **PARTIAL / UNMET**; CR-01–CR-12 remain **OPEN**.
- CR-09 and CR-10 remain **OPEN / NEEDS MORE EVIDENCE / UNASSESSED**. Independent specialist validation remains **PENDING**.
- The approved Synthetic Data Policy and Owner decisions are governance records, not technical evidence or implementation authorization.
- The Owner's Data Steward and internal Reviewer roles are held by one person. They do not constitute independent review.

### 2.2 Relevant decisions and gates

| Item | Current recorded position | Planning consequence |
|---|---|---|
| D-01 | Owner approved; authentication scaffold remains gated and non-production | No activation or production use follows from this approval. |
| D-02 | Owner approved; phone and email required at registration; registration completes after either is verified, while the other remains unverified | Preserve per-identifier status. Provider and additional account/source thresholds remain unresolved. |
| D-03 | Owner approved; local OTP simulation is demo-only and sends no real SMS, WhatsApp, or email; Customer demo cooldown 30 seconds; production cooldown 60 seconds; production digit count TBD | Preserve these limits exactly. Do not select a production digit count or provider. |
| D-04 | Owner approved; JWT/authentication/authorization scaffold remains gated and non-production; Manager remains read-only | Does not approve session runtime, revocation, provisioning, granular permissions, or MFA. |
| D-05 | Owner approved prerequisites before authentication implementation | This does not itself satisfy prerequisites or open a gate. |
| TD-08 / TD-09 | Conceptual policy approved; implementation gates **BLOCKED** | No authentication, OTP, password, session, or recovery implementation. |
| TD-10 | Manager read-only confirmed; detailed Admin/Manager authority unresolved | Permission boundaries require decision and review. |
| TD-16 | **PROPOSED / NOT APPROVED**; physical schema and DDL blocked | No DDL, migration, or database implementation. |
| TD-17 / TD17-01 | Partial approvals only; full DB/migration gate TBD/blocked; TD17-01 **PENDING — ENVIRONMENT CONFIRMATION REQUIRED** | No environment activation, DB operation, or migration. |
| TD-19 / TD-28 | Retention and privacy/lifecycle requirements remain TBD by data category | Scope and periods require appropriate review and Owner decisions. |
| TD-23 | Manager KPI/report definitions and sources TBD | No operational report contract or fabricated metrics. |
| TD-26 / TD-29 | Role model/provisioning and granular permission/MFA remain OPEN/TBD | Do not infer roles or permissions from UI or scaffold. |
| TD-18 | External notification provider/channel TBD if included in scope | No provider selection or activation. |
| OQ26-01 | YES — OWNER APPROVED; ratifies G01–G10 criteria only | Does not accept evidence, residual risk, exceptions, retention, CR-09 closure, or implementation. |

### 2.3 Source-document status and limitations

The required documents were found at their requested `documentation/` paths: `POST_PHASE_7D_OWNER_REVIEW.md`, the three `PHASE_7D_FINAL_*` files, `PHASE_7C_REVIEW_DECISION_RESOLUTION_REPORT.md`, `API_SPECIFICATION.md`, `DATABASE.md`, `TECHNICAL_PLAN.md`, and `IMPLEMENTATION_PLAN.md`. The latest readiness reassessment, `PHASE_7D_READINESS_REASSESSMENT_AFTER_7C_CLOSURE.md`, and `PHASE_7D_06_OWNER_DECISION_RECORD_AND_CONSISTENCY_AUDIT.md` were also available and used to cross-check the status.

No separate canonical file for each requested TD gate was identified in the inspected documentation paths. Gate decisions are embedded in the Phase 7C Revision 9 decision-resolution report and cross-checked against later Phase 7D reconciliation, Owner review, and readiness records. This plan treats those embedded records as the available evidence and does not invent standalone gate records.

`API_SPECIFICATION.md`, `DATABASE.md`, `TECHNICAL_PLAN.md`, and `IMPLEMENTATION_PLAN.md` contain draft, proposed, or TBD material. Their endpoint lists, ERD, schema, implementation stages, and security concepts are planning inputs, not approvals, runtime evidence, or authorization. This plan does not claim to audit source code or operational systems.

## 3. Scope and non-scope

### 3.1 In scope

- Backend foundation planning for the shared Node.js/Express backend.
- Review of the proposed data model, relationships, constraints, transactions, lifecycle, and unresolved schema choices.
- Database environment and readiness prerequisites, including TD-16, TD-17, and TD17-01.
- API contract planning for Customer, Driver, Admin, and Manager as backend consumers.
- Security foundation decision mapping for authentication, identity verification, OTP, passwords, sessions, authorization, audit, abuse controls, and privacy.
- Evidence, decision, dependency, risk, and exit-criteria planning.

### 3.2 Out of scope

- Implementing features in Customer, Driver, Admin, or Manager frontends.
- Editing backend code, configuration, dependencies, API routes, schemas, migrations, seeds, fixtures, or tests.
- Creating DDL or executing database operations.
- Running builds, tests, servers, migrations, deployments, integrations, or external communications.
- Activating authentication, OTP delivery, JWT/session issuance, payments, QRIS, e-wallets, GPS, notifications, or providers.
- Closing findings or changing any Owner decision, CR status, technical decision, or gate.

## 4. Phase 8 work plan

Every subphase below is a planning/review workstream. “Exit” means its planning package is reviewable; it does not mean implementation has passed or is authorized.

### Phase 8A — Backend Foundation Planning

**Planning scope**

- Review the proposed backend module boundaries and directory layout in `TECHNICAL_PLAN.md` and the current API draft. Define responsibilities for configuration, app composition, routes, middleware, domain modules, persistence adapters, integrations, and shared utilities without editing or validating source implementation.
- Specify an environment configuration inventory: variable purpose, environment owner, safe default/fail-closed behavior, and how effective values will later be verified. Do not collect or reproduce secret values. Demo and production configuration must remain distinct; examples and folder names alone are not proof of isolation.
- Define the planned request path for request IDs, parsing, request validation, authentication/authorization gates, domain handling, centralized errors, and response serialization. Mark all auth-dependent middleware as gated.
- Reconcile a common API response envelope, validation-error representation, stable error-code ownership, and logging fields with the draft API specification. Exclude tokens, passwords, OTPs, secrets, and unnecessary personal data from logs.
- Record dependency and server configuration choices as proposed until explicitly approved. Include supported runtime/version, package ownership, startup/shutdown behavior, and health-check expectations as decision items rather than changing manifests or server code.
- Specify evidence needed for demo/production separation at source, build, artifact, and runtime layers. Keep CR-09 evidence gaps open until verified.

**Dependencies**: Initial backend conventions are established here for 8D to use. The 8D contract work may identify gaps that feed back into these conventions; 8A and 8D are iterative and must be reconciled before their planning packages exit. Environment confirmation under TD17-01 and relevant security/privacy decisions remain dependencies for affected design choices. No technical change is authorized.

**Exit criteria**

1. A reviewed backend responsibility map and request lifecycle are documented.
2. Environment-variable metadata and secret-handling requirements are documented without secret values.
3. Error, validation, response, and redacted logging conventions are internally consistent with the API draft or conflicts are listed for decision.
4. Demo/production evidence requirements are explicit; no isolation claim is made without artifact/runtime evidence.
5. All unresolved choices have an owner role, impact, and status; no code or configuration is changed.

### Phase 8B — Database Design Review

**Planning scope**

- Review the conceptual ERD and entity definitions in `DATABASE.md` against the product and API drafts. Trace users/identity, drivers, vehicles, documents, services, merchants/menus, promotions, orders, offers/matching, trips, payments, earnings, complaints/support, OTP challenges, sessions, notifications, and audit records only where the source documents include them.
- For each proposed relationship, check cardinality, ownership, nullable state, referential integrity, deletion behavior, uniqueness, and lifecycle consistency. Separate conceptual entities from proposed physical tables.
- Review candidate primary/foreign keys, constraints, and indexes for purpose and traceability. Record options and performance questions; do not create DDL or declare a physical design approved.
- Identify state transitions and multi-record operations that may require transactions or idempotency, including registration/verification, order and offer lifecycle, payment status, refunds, and reporting snapshots. Keep operational behavior TBD where its policy or gate is unresolved.
- Map data classifications, minimization, retention, archive/deletion, backup implications, and synthetic-data provenance requirements by category. Preserve Manager read-only boundaries.
- Produce a decision list for schema items dependent on TD-16/17, TD-08/09, TD-10/19/23/26/28/29 and relevant product decisions.

**Dependencies**: source-of-truth requirement reconciliation. Conceptual entity, relationship, data-classification, and lifecycle review may proceed in parallel with 8E security decision mapping. Physical database design must wait for applicable security, privacy, lifecycle decisions and TD-16/17 gate disposition. This parallel planning does not open a gate.

**Exit criteria**

1. Entity and relationship review has traceable references to the current DB and API drafts.
2. Keys, constraints, indexes, transaction boundaries, lifecycle, and data classification are reviewed or explicitly marked unresolved.
3. Proposed, approved, and TBD elements are distinguished; no proposal is silently promoted to an approved schema.
4. Physical schema/DDL remains blocked until TD-16 and required TD-17 approvals are recorded.
5. No DDL, migration, seed, database, or data is created or changed.

### Phase 8C — Database Readiness

**Planning scope**

- Map each database deliverable and evidence requirement to TD-16 and TD-17. TD-16 remains **PROPOSED / NOT APPROVED**. TD-17 partial approvals remain limited to their recorded scope; TD17-01 is **PENDING — ENVIRONMENT CONFIRMATION REQUIRED**.
- Prepare a checklist for environment owner confirmation: intended environment, classification, service ownership, network/access boundary, backup/restore responsibility, monitoring, and migration execution authority. Do not connect to or configure a database.
- Identify backup and restore evidence needed before persistent data work: recovery objectives if Owner-approved, protected storage/access, restore rehearsal evidence, integrity checks, and incident ownership. Do not invent recovery targets or retention periods.
- Separate metadata, dataset, operational record, artifact, and backup retention decisions. TD-19/TD-28 and OD20-03 remain applicable; periods remain TBD pending Privacy/Security recommendation and formal Owner decision.
- Define the evidence package needed before a later database implementation request: approved physical design, environment confirmation, migration plan/rollback, access model, backup/restore plan, lifecycle decisions, and authorized execution path.

**Dependencies**: 8B design review; authorized Infrastructure/Operations confirmation; Owner decisions and gate disposition; security/privacy review.

**Exit criteria**

1. TD-16 and TD-17 requirements and current status are mapped without conflating partial approval with full approval.
2. TD17-01 has an identified confirmation requirement and authorized provider role; until confirmation exists it remains pending.
3. Backup, restore, access, environment, and retention evidence requirements are documented with TBD values preserved.
4. No database, environment, migration, or backup operation is performed.

### Phase 8D — API Foundation Planning

**Planning scope**

- Group the draft API surface by domain: health/system, registration and identity, customer, driver/vehicle, location, catalog/pricing, order/matching/trip, cancellation, payment simulation/status, earnings/history, support, notification, Admin operations, and Manager reporting. Include only domains present in source documents; list gated or TBD domains separately.
- For each in-scope contract, map consumer, action, resource ownership, request fields, response fields, validation, error codes, idempotency needs, pagination/filtering, and data classification. Treat examples as illustrative, not real data or implemented behavior.
- Reconcile common JSON conventions, status/error semantics, request identifiers, pagination, filtering, and validation with `API_SPECIFICATION.md` and `TECHNICAL_PLAN.md`. Record conflicting or unapproved choices rather than selecting one by assumption.
- Map Customer, Driver, Admin, and Manager as API consumers only. This phase does not implement frontend features or change client applications.
- Prepare endpoint/action/data authorization tables. Preserve Manager read-only. Admin provisioning and detailed Admin/Manager authority remain subject to TD-10/26/29; UI visibility is not authorization evidence.
- Keep payment gateways, QRIS, external e-wallet, OTP providers, external notifications, live GPS, and other gated integrations inactive and explicitly distinguish simulation from operations.

**Dependencies**: Initial response, error, validation, and logging conventions from 8A; 8B conceptual data model; Owner decisions on product behavior and report scope; TD-23 for Manager metrics; applicable service gates. 8A and 8D are iterative: 8D applies the initial backend standards and may return contract-driven refinements to 8A. Contracts depending on authentication, authorization, or sensitive data must wait for the relevant Owner decisions, security/privacy review, and gate disposition. Parallel drafting does not open a gate.

**Exit criteria**

1. Each planned domain is traceable to source requirements and its consumer.
2. Request/response, validation, errors, pagination/filtering, ownership, and authorization requirements are recorded or marked TBD.
3. Endpoint proposals remain proposals; gated contracts are not treated as approved or implemented.
4. Manager remains read-only and report/CSV data must be sourced and authorized.
5. No endpoint, route, client feature, or integration is created or changed.

### Phase 8E — Security Foundation Planning

**Planning scope**

- Maintain a threat-model work item covering assets, actors, trust boundaries, abuse cases, mitigations, residual risk, and evidence owners. Do not present a final threat model or risk acceptance without the required reviewers and Owner decisions.
- Preserve registration rules from D-02, including both identifiers being required and independent verification state. Preserve D-03 exactly: local OTP simulation is demo-only; no real SMS, WhatsApp, or email; Customer demo cooldown 30 seconds; production cooldown 60 seconds; production OTP digit count remains TBD.
- Map OTP purpose binding, expiry, one-time use, attempt controls, invalidation, resend, and separation of registration proof from login OTP to evidence and policy decisions. Additional account/source thresholds and provider choices remain unresolved.
- Preserve the conceptual Argon2id password policy; parameters, storage, verification, rehash, history, and recovery implementation are not inferred from that policy. Require Security/Backend recommendation and explicit decisions where policy is affected.
- Map session/token issuance, expiry, refresh, storage, device tracking, timeout, logout, persistent revocation, and recovery/session invalidation. Do not conflate conceptual idle/session bounds with access/refresh token lifetimes; TD-09 remains blocked.
- Separate authentication from authorization. Prepare default-deny role/action/resource matrices and provisioning/deprovisioning decisions. Preserve Manager read-only; Admin/Manager role model, granular permissions, and MFA remain TBD under TD-10/26/29.
- Define audit-event purpose, redaction, access, durable storage, and retention evidence; do not log secrets or unnecessary personal data. Rate limits, privacy, location, retention, provider, and notification choices remain subject to their applicable decisions and gates.
- Identify independent Security, Backend/Auth, and Privacy review needs. Owner self-review is not independent validation.

**Dependencies**: Owner policy decisions; TD-08/09 and TD-10/26/29; TD-19/28 and conditional TD-18; independent specialist availability. Conceptual security decision mapping may proceed in parallel with 8B conceptual data review. Physical database design and API contracts that depend on authentication, authorization, or sensitive data must wait for relevant decisions and gate disposition. Parallel work does not open a gate.

**Exit criteria**

1. A decision/evidence map covers authentication, registration, OTP, passwords/recovery, sessions/revocation, authorization, abuse prevention, audit, and privacy.
2. Owner decisions, technical recommendations, implementation evidence, and independent validation are clearly separated.
3. Every TBD remains TBD until a recorded decision changes it; D-01–D-05 are not reinterpreted.
4. Required specialist review is identified and remains pending until actually performed.
5. No security control is implemented or activated.

## 5. Dependencies and recommended sequence

| Order | Work item | Must precede | Parallel work |
|---|---|---|---|
| 1 | Confirm source hierarchy, current requirements, and decision/gate ledger | All design baselines | Inventory missing evidence by domain. |
| 2 | Resolve scope-affecting Owner decisions and specialist questions | Freeze of DB/API/security contracts | Review noncontroversial draft structure and terminology. |
| 3 | Start 8A initial backend conventions; conduct 8B conceptual data review in parallel with 8E security decision/evidence mapping | Any implementation; physical DB design and sensitive/auth-dependent API contracts wait for applicable decisions and gates | 8A, conceptual 8B, and 8E may proceed in parallel within their stated boundaries. |
| 4 | 8D API contract planning applies 8A's initial response, error, validation, and logging standards | Endpoint implementation request | 8D may return contract-driven refinements to 8A. Reconcile both planning outputs iteratively; neither is a strict prerequisite for starting the other's planning. |
| 5 | 8C environment, backup/restore, migration and database readiness | Database implementation request | Evidence collection planning that does not require privileged access. |
| 6 | Cross-review and readiness reassessment | Any implementation authorization request | Close documentation inconsistencies and assemble evidence package. |
| 7 | Formal gate decisions and separate explicit Owner authorization | Technical implementation | None of the planning artifacts grants this authorization. |

Dependencies are conditional on selected Phase 8 scope. A service or integration with unresolved policy remains excluded or gated; it is not included by default merely because it appears in an older API/technical plan.

## 6. Owner decisions still required

This list maps known decision needs; it does not record new Owner decisions or make technical policy choices.

| Decision area | Current status | Decision needed before relevant implementation | Decision authority / input |
|---|---|---|---|
| Production OTP | Digit count TBD; provider, primary/fallback, production scope and compliance choices unresolved | Decide the remaining policy/provider boundaries after Security, Backend/Auth, Privacy/Legal, and Operations input. Preserve D-03 cooldowns and demo restrictions. | Owner; recommendations from Security/Backend, Privacy/Legal, Operations. |
| Abuse thresholds | Additional per-account/source thresholds TBD; existing approved limits must not be altered | Decide whether additional thresholds are required and their values after risk-based recommendation. | Owner; Security/Backend and Operations. |
| Password/recovery | Argon2id concept approved; parameters, storage/rehash, password history and recovery details incomplete | Decide policy-level options after specialist recommendations; do not infer implementation from the algorithm name. | Owner; Security/Backend/Auth and Privacy. |
| Session/revocation | TD-09 implementation blocked; token details and persistent revocation unresolved | Decide residual policy choices and approve a reviewed session/revocation design. | Owner/gate authority; Backend/Auth and Security. |
| Admin/Manager authority | Manager read-only is confirmed; detailed roles/provisioning and granular permissions TBD | Decide role model, provisioning/deprovisioning authority, action/resource permissions, and MFA scope. | Owner; Security/Architecture. |
| Physical database design | TD-16 proposed/not approved | Approve or request revision of physical schema only after design review and evidence. | Owner/authorized schema decision process. |
| Database environment | TD-17 partial; TD17-01 pending environment confirmation | Provide authorized environment confirmation and complete remaining gate requirements. | Owner/gate authority and Infrastructure/Operations. |
| Retention and lifecycle | TD-19/28 TBD by category; retention periods remain unset | Decide category-specific retention and lifecycle after Privacy/Security advice. | Owner; Privacy/Security and Operations. |
| Notifications/providers | TD-18 conditional; external provider/channel unresolved | Decide whether external notifications are in scope, then assess channel/provider and privacy/security conditions. | Owner; Product, Security/Privacy, Operations. |
| Manager reports/CSV | TD-23 source and KPI definitions TBD | Decide scope, metric definitions, source lineage, and export permissions before operational reporting. | Owner/Management; Product and Data/Backend. |
| Findings and gates | CR findings remain open; TD gates retain recorded statuses | Decide gate disposition only through the formal process after acceptance evidence and specialist review. | Authorized Owner/gate authority. |

## 7. Open gates and evidence prerequisites

| Gate/evidence area | Recorded position | Minimum planning/evidence prerequisite |
|---|---|---|
| CR-01–CR-12 | OPEN; CR-09/10 NEEDS MORE EVIDENCE / UNASSESSED | Finding-specific evidence, acceptance review, and authorized disposition. |
| G01–G10 | All acceptance sets NOT MET under ratified baseline | Evidence meeting each canonical criterion; ratification alone is not evidence acceptance. |
| Independent validation | PENDING | Competent, independent Security/Privacy and Backend/Auth review, with scope and outcome recorded. |
| TD-08 / TD-09 | IMPLEMENTATION BLOCKED | Resolve remaining policy choices; reviewed technical design and required specialist evidence; formal gate decision. |
| TD-10 / TD-26 / TD-29 | Authority, role provisioning, permissions, and MFA unresolved | Approved role/action/resource matrix and provisioning lifecycle. |
| TD-16 | PROPOSED / NOT APPROVED; physical schema/DDL blocked | Reviewed physical schema and explicit approval by the authorized decision process. |
| TD-17 / TD17-01 | Partial approvals; full DB/migration TBD/blocked; environment confirmation pending | Authorized environment confirmation plus remaining database, migration, and operational evidence. |
| TD-18 | Conditional; provider/channel TBD | Owner scope decision and provider/privacy/security review if external notifications are in scope. |
| TD-19 / TD-28 | Retention and category-specific privacy/lifecycle TBD | Category mapping, specialist recommendation, and formal Owner decision. |
| TD-23 | Manager metrics/source definitions TBD | Approved report definitions, source lineage, access rules, and export boundary. |
| Demo/production evidence | CR-09 remains open; production isolation not established | Approved evidence for build artifacts and effective runtime configuration; no claim from examples or source comments alone. |

## 8. Risks and mitigations

| Risk | Effect | Planning mitigation |
|---|---|---|
| Drafts or historical plans are mistaken for approvals | Unapproved schema, endpoint, or security policy may be implemented | Label each item approved, proposed, gated, or TBD; trace to the current decision record. |
| Implementation begins before Owner decisions and gates | Security, privacy, data integrity, or operational exposure | Require a scope-specific readiness review and separate written implementation authorization. |
| Demo settings or fixtures reach Production | Exposure of demo identities or misleading live behavior | Require build, artifact, effective runtime, and secret-separation evidence before any isolation claim. |
| Incomplete data model or lifecycle decisions | Inconsistent records, unsafe deletion/retention, or migrations that cannot be safely reversed | Complete design review and category-specific lifecycle decisions before physical schema approval. |
| Authentication policy is confused with a working control | False assurance about OTP, password, session, or recovery security | Track policy, static source, executed tests, runtime evidence, and independent validation separately. |
| Admin/Manager permissions are inferred from client UI | Unauthorized or overbroad access | Require server-side action/resource authorization design; preserve Manager read-only. |
| Reports or CSV lack lineage | Fabricated or unauthorized operational claims | Require data-source lineage, role checks, and no fabricated rows/totals before report scope approval. |
| Historical status records conflict | Wrong gate disposition | Use later authoritative records with explicit traceability; leave unresolved conflict open rather than guessing. |

## 9. Cross-subphase exit and overall readiness

The phase-specific exit criteria are listed in sections 4A–4E. A Phase 8 planning package is ready for Owner review when:

1. The 8A–8E plans are traceable to the current API, database, technical, and decision records.
2. Proposed, approved, gated, and TBD content is separated throughout.
3. Scope-dependent decisions, evidence providers, reviewer needs, and acceptance criteria are listed.
4. Dependencies and excluded work are explicit, including frontend non-scope and inactive external integrations.
5. The plan preserves all CR and TD statuses and contains no implementation authorization.

This is a planning-readiness criterion only. It does not indicate that the Phase 8 implementation gates are met.

## 10. Recommended order of work

1. Owner confirms the bounded Phase 8 backend scope and which service domains are candidates; defer any domain whose product, privacy, or operational gate is unresolved.
2. Complete a decision/evidence ledger for TD-08/09, TD-10/16/17, TD-19/23/26/28/29 and conditional TD-18; obtain only authorized evidence.
3. Start backend conventions (8A), conceptual database review (8B), and security decision mapping (8E) as bounded planning activities; 8B and 8E may proceed in parallel at the conceptual level.
4. Draft API contracts (8D) using the initial 8A conventions. Reconcile contract-driven changes back into 8A; keep auth-, authorization-, and sensitive-data-dependent contracts pending applicable decisions and gates.
6. Complete DB environment/readiness planning (8C), including TD17-01 and operational evidence, without activating a database.
7. Cross-review the resulting package, update evidence status only where evidence supports it, and submit the relevant gate decisions to the authorized Owner.
8. Request separate implementation authorization only after the applicable gates, evidence acceptance, specialist validation, and readiness review are complete.

## 11. Work that is safe before implementation authorization

The following can proceed as bounded documentation/review work, subject to existing access rules:

- Reconcile draft API, database, and technical-plan terminology and record conflicts without silently resolving substantive choices.
- Prepare entity, endpoint, environment, role/permission, and evidence traceability matrices with unresolved fields marked TBD.
- Define review checklists for schema integrity, request validation, error handling, logging redaction, lifecycle, backup/restore, and environment separation.
- Prepare Owner decision briefs and specialist review packages; do not treat them as decisions or validation.
- Collect already-authorized, redacted metadata and static documentation evidence. Privileged, runtime, production, secret-store, database, artifact-content, or external evidence remains subject to its own authorization.
- Estimate dependencies and identify which domains can be excluded from an initial implementation scope without changing approved product decisions.

No source edits, code scaffolding, dependency changes, configuration changes, DDL, migration, seed, test execution, build, server, database, deployment, or provider activation are included in this safe-work allowance.

## 12. Conditions before requesting implementation authorization

Before submitting an implementation request for a specific scope, assemble evidence that:

1. The scope and requirements are approved and do not rely on unresolved product/security decisions.
2. Applicable Owner decisions and technical gates are formally recorded, including TD-08/09 where authentication is in scope, TD-16/17 and TD17-01 for persistence, and TD-10/26/29 for privileged roles and permissions.
3. The physical database design, API contracts, data lifecycle, environment, backup/restore, access, and rollback approach have completed their required reviews.
4. Required CR acceptance evidence is accepted by the authorized process; CR-09/10 cannot be treated as closed through planning documentation.
5. Independent specialist validation required by the applicable findings is completed and recorded.
6. Demo/production isolation, effective configuration, and secret separation are supported by the appropriate artifact/runtime evidence when relevant.
7. A scope-specific threat/security review, privacy review, and operational ownership are complete where required.
8. The authorized Owner explicitly records implementation authorization for the defined scope. Approval of this plan alone is insufficient.

Until those conditions are met, implementation remains **NOT AUTHORIZED**. This plan does not request or grant authorization.

## 13. References reviewed

- `documentation/POST_PHASE_7D_OWNER_REVIEW.md`
- `documentation/PHASE_7D_FINAL_CONSOLIDATED_RECONCILIATION.md`
- `documentation/PHASE_7D_FINAL_REMAINING_EVIDENCE_REGISTER.md`
- `documentation/PHASE_7D_FINAL_CLOSURE_REPORT.md`
- `documentation/PHASE_7C_REVIEW_DECISION_RESOLUTION_REPORT.md`
- `documentation/API_SPECIFICATION.md`
- `documentation/DATABASE.md`
- `documentation/TECHNICAL_PLAN.md`
- `documentation/IMPLEMENTATION_PLAN.md`
- `documentation/PHASE_7D_READINESS_ASSESSMENT.md`
- `documentation/PHASE_7D_READINESS_REASSESSMENT_AFTER_7C_CLOSURE.md`
- `documentation/PHASE_7D_06_OWNER_DECISION_RECORD_AND_CONSISTENCY_AUDIT.md`

Standalone TD-specific gate files were not found in the inspected documentation listing; the cited Phase 7C Revision 9 and Phase 7D records contain the available gate decisions. No missing source was replaced by an assumed equivalent.

## 14. Owner scope decision preparation

The recommendations below are options for Owner review, not scope decisions or gate approvals. “Candidate” means suitable for consideration in an initial bounded scope; it does not authorize implementation.

| Category | Goal | Dependencies | Applicable gates | Owner decisions still needed | Recommendation |
|---|---|---|---|---|---|
| Backend Foundation and API umum | Establish shared backend conventions and plan non-sensitive, ungated API boundaries | 8A initial standards; iterative 8D reconciliation; approved requirements and error/validation conventions | Separate implementation authorization; relevant security/environment gates for affected paths | Confirm initial service/domain boundary and whether a minimal health/system contract is in scope | **Kandidat scope awal**, limited to planning until explicit authorization. |
| Database dan persistence | Approve a reviewed physical model and persistence/environment approach | 8B conceptual review; 8C readiness; authorized environment confirmation | TD-16 **PROPOSED / NOT APPROVED**; TD-17 partial/TBD; TD17-01 **PENDING** | Physical schema decision, environment confirmation, migration and operational boundaries | **Bersyarat**; defer implementation until decisions and gates are complete. |
| Authentication dan account lifecycle | Registration, identity verification, OTP, password/recovery, session and revocation contracts | 8E security mapping; 8D gated contract review; specialist validation | TD-08 and TD-09 **IMPLEMENTATION BLOCKED** | Production OTP digit count/provider, unresolved abuse thresholds, password/recovery details, session policy, privacy and consent choices | **Ditunda** for implementation; conceptual planning may continue. |
| Customer dan Driver operational APIs | Plan service workflows, ownership, state transitions, and input/output contracts | Approved product behavior; reviewed data model; authentication/authorization boundaries; service-specific decisions | Applicable TD/service gates; TD-08/09 where identity is used; TD-16/17 for persistence | Confirm which service domains and operational flows belong in the initial backend scope; resolve applicable pricing, matching, payment, and location decisions | **Bersyarat**; consider only domains with settled requirements and gates. |
| Admin dan Manager APIs | Define administrative actions and read-only management access | Role/action/resource matrix; provisioning lifecycle; server-side authorization design | TD-10; TD-26 **OPEN/TBD**; TD-29 **TBD** | Admin authority, role assignment/removal, granular permissions and MFA scope; preserve Manager read-only | **Ditunda** until authority and permission decisions are recorded. |
| Reporting dan CSV export | Define report metrics, source lineage, access, and export behavior | Approved source data and calculations; data lineage; role controls | TD-23 **TBD**; TD-10/29 as applicable; privacy/lifecycle gates | Decide report scope, KPI definitions, source of truth, and export permissions | **Ditunda** as operational output; planning only until definitions and access are approved. |
| External integrations dan notifications | Assess provider boundaries and any future external side effects | Owner scope choice; provider, privacy, security, operations, and environment review | TD-08 for OTP; TD-18 conditional for notifications; other relevant service gates | Decide whether each integration is in scope, provider/channel, consent/privacy boundaries, and operational ownership | **Ditunda**; keep simulations distinct and providers inactive. |

## 15. Verification record

- Target before this correction: `documentation/PHASE_8_SCOPE_AND_READINESS_PLAN.md` existed as an untracked file.
- Worktree before this correction: 533 status entries (36 modified tracked, 497 untracked). The pre-existing worktree was dirty; all existing entries were preserved.
- Changes in this correction: clarified 8A/8D iterative dependencies; clarified parallel conceptual review for 8B/8E and dependent physical/API work; added the Owner scope decision preparation table; updated the verification record.
- Files changed by this correction: `documentation/PHASE_8_SCOPE_AND_READINESS_PLAN.md` only.
- Technical changes: none authorized or performed.
- Read-back result: **PASS**; the saved file was read back and required sections and statuses were checked. Final size: **38,440 bytes**.
- Final SHA-256: reported in the delivery response. Embedding a file's own final SHA-256 in its contents would change that hash, so no self-hash value is represented here as the file's actual digest.
- Worktree after this correction: **533 status entries** (36 modified tracked, 497 untracked); all pre-existing local entries were preserved, with this plan remaining the existing untracked target.
