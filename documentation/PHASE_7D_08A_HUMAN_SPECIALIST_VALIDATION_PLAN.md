# Phase 7D-08A — Human Specialist Validation Plan and Evidence Package

**Project:** OJEK ONLINE
**Date:** 14 Desember 2026
**Mode:** READ-ONLY REVIEW + DOCUMENTATION ONLY
**Prepared by:** Codex static documentation work (not a human specialist, not a reviewer)
**Basis:** Phase 7D-07D cross-review reconciliation (CR-01..CR-12) and Phase 7D-07D completion verification
**Phase 7D:** NOT STARTED — NOT AUTHORIZED
**TD-08 / TD-09:** IMPLEMENTATION BLOCKED
**Document status:** DOCUMENTATION PREPARED — HUMAN SPECIALIST VALIDATION PENDING — IMPLEMENTATION NOT AUTHORIZED

---

## 1. Executive Summary

This document prepares the human specialist validation program for the 12 canonical findings (CR-01..CR-12) produced by the Phase 7D-07D cross-review reconciliation. It is a planning and evidence-collection document. It performs no validation, records no reviewer conclusion, and closes no finding.

Summary of the current recorded state:

| Item | Recorded state |
|---|---|
| Canonical findings | 12 (CR-01..CR-12), all OPEN |
| Source findings preserved | 20 (F-SEC-01..08, F-ARC-01..12), all OPEN |
| UNASSESSED canonical findings | CR-09, CR-10 |
| Specialist validation completed | None |
| Canonical review statuses in this plan | All `NOT REVIEWED` |
| Reviewer identity / date / conclusion | Not assigned / blank / not available |
| Implementation authorization | NOT GRANTED |
| Gate changes made by this document | None |

Key points for a human reviewer reading this plan first:

1. The 7D-07D reconciliation was a Codex static reconciliation. It consolidated findings and preserved severity, but it does not substitute for independent specialist review.
2. CR-09 (demo provenance / build isolation) and CR-10 (threat model, password handling, recovery workflow) remain **UNASSESSED**. No evidence in the current record supports rating them, closing them, or downgrading them.
3. Every CR in this plan carries the severity and status recorded in 7D-07D. This plan does not lower severity, does not close findings, and does not resolve disagreements.
4. All unresolved TBD values (production OTP digit count, account/source limits, token/session policy, provisioning/permissions, retention, recovery evidence) are carried forward unchanged. This plan does not fill any TBD value.
5. Acceptance of a CR review requires human reviewer identity, date, traceable evidence references, and a recorded disposition per the 7D-07A review rules. None of that exists yet.

---

## 2. Source Documents Reviewed

### 2.1 Required and supporting sources

| Ref | Document | SHA-256 (captured for this plan, before write) | Availability | Role |
|---|---|---|---|---|
| P-01 | `documentation/PHASE_7D_07D_CROSS_REVIEW_FINDINGS_RECONCILIATION.md` | `38CC2AA79FD2613E15DB7281356DEC8A671EF3043CFAEA58A4B4855ED1673AD1` | AVAILABLE | Canonical CR-01..CR-12 register, severities, closure evidence, dependencies |
| P-02 | `documentation/PHASE_7D_07D_COMPLETION_VERIFICATION_REPORT.md` | `4189071902777BFAE2DCDCD466C513E716071CD079E211EBD9E739ECC0F0A51B` | AVAILABLE | Completion verification status PARTIAL; worktree integrity limits |
| P-03 | `documentation/PHASE_7D_06_OWNER_DECISION_RECORD_AND_CONSISTENCY_AUDIT.md` | `2BC9D6B63E086AB72C780B4D9AE2464C78B2873E3C8E57B4FA4823F21E644B5C` | AVAILABLE | D-01..D-05 approved boundaries; approved vs TBD matrix |
| P-04 | `documentation/PHASE_7C_REVIEW_DECISION_RESOLUTION_REPORT.md` (Revision 9) | `6CE87E045D9C512113A24B067B176C7A59EDA21DA70D690201AE2455A8099B82` | AVAILABLE | Authoritative conceptual policy and gate register |
| P-05 | `documentation/PHASE_7C_POST_REVISION_9_DOCUMENTATION_ALIGNMENT_ADDENDUM.md` | `502A43C3E388C4EB12AA240B8F1923C9EC4FC8D90676FB241E63B971E473F9F1` | AVAILABLE | Revision 9 alignment and unresolved TBD context |
| P-06 | `documentation/PHASE_7D_07A_SPECIALIST_REVIEW_EXECUTION_PLAN.md` | `903340142980ADDD3C898D49ADCF2B77FDDF80632C41B84F42261DE8E191747A` | AVAILABLE | Review sequencing, evidence register, closure criteria |
| P-07 | `documentation/PHASE_7D_07B_SECURITY_REVIEW_REPORT.md` | `F57174D34620565793C93AF7FF50B30EB6C8136CCFCAD9001DD8699686F7F627` | AVAILABLE | F-SEC-01..08 evidence and severity |
| P-08 | `documentation/PHASE_7D_07_SECURITY_REVIEW_CHECKLIST.md` | `D19AF15CCB5F54DEEE29E9DDF593799D805D32CEBA1DD4CCB1082D8E75D7BE78` | AVAILABLE | SEC checklist statuses and evidence rows |
| P-09 | `documentation/PHASE_7D_07C_BACKEND_ARCHITECTURE_REVIEW_REPORT.md` | `7F927146727653383C182AD492BDCDE64CDFC7A15648070B381E6B855E7E6226` | AVAILABLE | F-ARC-01..12 evidence and severity |
| P-10 | `documentation/PHASE_7D_07_BACKEND_ARCHITECTURE_REVIEW_CHECKLIST.md` | `3AE6072CB36B3E1D7D51664269904282E26AC6A650CED6EC0E4A65521117C8FC` | AVAILABLE | ARC checklist statuses and evidence rows |
| P-11 | `documentation/PHASE_7D_03_IDENTITY_OTP_TECHNICAL_DESIGN_BLUEPRINT.md` | `0373D3EA5759A557CEA034BEAE6420C301180CBB6E8C0F2BE25FC2E3B6E26AE5` | AVAILABLE | Conceptual OTP/identity design, recovery principles, T01-T24 test intent |

### 2.2 Static source evidence referenced (path and hash only, no values copied)

| Ref | File | SHA-256 (captured for this plan) | Why referenced |
|---|---|---|---|
| E-01 | `BackEnd/src/modules/auth/auth.routes.js` | `66EA19DE4428713F3571B0ABB260A3B866D363D4BF5A1AA0ABE8E2778BB14088` | Registration validator, OTP digit validator, gated handlers |
| E-02 | `BackEnd/src/middlewares/authenticate.js` | `D2EB90AA1A154723502AFFF178A7BCCD0375A8C8066F484A43FC89147541C58C` | Default revocation callback |
| E-03 | `BackEnd/src/middlewares/authorize.js` | `DFDFA48A8E95DFCC7627B4F8DC10031369EA558CC9D1E72DC9C21F1768848139` | Role/client/Manager/permission guards |
| E-04 | `BackEnd/src/utils/jwt.js` | `98ACAFD534F05E1C3D9B0A6BC16C672467831A16341911C3C9005FFAEB126FA6` | Token sign/verify helper |
| E-05 | `BackEnd/src/middlewares/rateLimiter.js` | `297694BD0DAF825C35686ED829E313F8026DBC85B4F64E30B7C8629B660135E2` | Generic in-memory IP/path limiter |
| E-06 | `BackEnd/src/utils/audit.js` | `B70327859021EF72A188F587435CF123306FD44BF6DAF67E7801C6ADE3C079B6` | Sensitive-key redaction helper |
| E-07 | `BackEnd/src/app.js` | `30D01423603B2BD01EC9367C3C2758A0E7AD8C6E43BD44D766144A0F45E43F44` | Route mounting, optional revocation callback wiring |
| E-08 | `BackEnd/src/config/env.js` | `B281CA724F206DD74D815EFFCDA05BF0C38B5CDE30390D4D385C40DA50B96B45` | Gate-boundary config: DB disabled, provider allowlist, secret requirements |
| E-09 | `BackEnd/src/middlewares/requestLogger.js`, `BackEnd/src/middlewares/errorHandler.js` | See 7D-07B evidence S11/S12 | Log/error minimization |
| E-10 | `BackEnd/src/integrations/otp/otpProvider.js` | See 7D-07B evidence S07 | Fail-closed OTP provider stub |
| E-11 | `BackEnd/src/tests/authAndRbac.test.js`, `BackEnd/src/tests/securityReview.test.js` | See 7D-07B evidence S19/S20 | Test source only; not executed |
| E-12 | `FrontEnd/pelanggan/lib/features/auth/data/demo_auth_repository.dart`, `FrontEnd/driver/lib/features/driver/state/driver_app_controller.dart` | See 7D-07B evidence S22/S23 | Demo flow references; constant values withheld |

### 2.3 Source availability statement

All documents and files listed above were located at the stated paths during read-only preparation. No document content was invented. Where a required artifact does not exist (for example, a completed threat model, a challenge lifecycle implementation, or a permission matrix), it is recorded as an evidence gap in Section 10, not as an assumption.

---

## 3. Validation Scope

### 3.1 In scope

- Independent human validation of all 12 canonical findings CR-01..CR-12.
- Verification of the source-finding mapping (F-SEC-01..08, F-ARC-01..12) and that no source scope was lost in consolidation.
- Review of the applicable Owner decision boundaries D-01..D-05 and the gate constraints that bound each finding.
- Review of the closure evidence defined in 7D-07D §11 before any recheck or disposition.
- Preparation of separated review tracks: Security, Backend/Architecture, Privacy/Legal, Owner decision (Section 4-7).
- Evidence sufficiency assessment: available / missing / requiring independent verification.
- Recording of review tracking status for each canonical finding.

### 3.2 Out of scope

- Any source code, configuration, dependency, lockfile, test, database, schema, migration, or API contract change.
- Running any server, application, build, test, migration, database operation, or provider/integration.
- Closing, downgrading, accepting risk on, or re-rating any finding.
- Filling any TBD value (production OTP digits, account/source limits, token/session policy, provisioning/permissions, retention, recovery details).
- Any gate decision or implementation authorization.
- Providing legal advice or a legal compliance conclusion.
- Assigning reviewer identity, certification, signature, or approval.

### 3.3 Validation method to be used by the human reviewers

The reviewers are expected to follow the Phase 7D-07A rules:

1. Confirm document authority and gate references (7D-07A §1-§2).
2. Use only sanitized evidence; never handle secrets, OTPs, tokens, passwords, credentials, or real personal data (7D-07A §4).
3. Record one finding disposition per canonical finding with evidence reference, root cause status, impact, recommendation, and closure evidence (7D-07A §6).
4. Use only these statuses: `OPEN`, `IN PROGRESS`, `READY FOR RECHECK`, `CLOSED`, `ACCEPTED RISK`. `ACCEPTED RISK` requires explicit acceptance by the authority for that risk (7D-07A §8).
5. Do not treat review completion as implementation authorization (7D-07A §8, §9).

### 3.4 Validation status vocabulary used in this plan

| Status | Meaning in this document |
|---|---|
| `NOT REVIEWED` | No human specialist has examined this finding. This is the initial state of every CR. |
| `EVIDENCE AVAILABLE` | A referenced artifact exists in the repository or recorded documents. Not a review result. |
| `EVIDENCE MISSING` | The artifact needed for validation does not exist or was not located. |
| `REQUIRES INDEPENDENT VERIFICATION` | Static evidence is insufficient or touches provenance/operational facts that only a qualified party can confirm. |
| `REVIEW CONCLUSION` | Not available for any CR. This plan does not supply one. |

### 3.5 Observations (no change to canonical findings)

- The 7D-07D completion verification outcome is **PARTIAL**: the target document exists with a recorded SHA-256, but worktree isolation could not be proven (36 tracked modified files and 399 untracked entries were present during verification). This is an integrity/verification limitation, not a new security finding, and it does not alter CR-01..CR-12.
- The 7D-07D reconciliation itself states it does not replace Security/Backend/Privacy/Product/Owner review. That limitation is the reason this plan exists.
- The stale 7D-03 T02a test specification after D-02 is already captured inside CR-12 / F-SEC-08 / F-ARC-12. It is not duplicated as a new finding here.
- The two review reports (7D-07B, 7D-07C) were executed by Codex static review, not by independent human specialists. Their findings remain the authoritative source evidence until human review records otherwise.

---

## 4. Security Specialist Review Plan

### 4.1 Review objective

Determine, with traceable evidence, whether each security-relevant canonical finding is accurately described, correctly rated, and supported by closure evidence that a qualified reviewer can accept or reject. The review does not authorize implementation.

### 4.2 Review packages

| Package | Canonical findings | Focus | Evidence required |
|---|---|---|---|
| SEC-A Authentication and registration contract | CR-01, CR-05 | Registration identifier contract against D-02; purpose binding of registration proof; per-identifier verified state | `auth.routes.js` contract, D-02 record, state model design, negative tests |
| SEC-B OTP lifecycle and proof purpose | CR-02, CR-05, CR-06 | OTP digit contract, lifecycle atomicity, replay/race, one-time use, invalidation, cooldown | Lifecycle design, persistence model, concurrency handling, negative tests, Owner digit decision or placeholder |
| SEC-C Rate limiting and abuse protection | CR-03, CR-06 | Identity/account/source controls vs generic IP/path limiter; abuse handling; approved thresholds | Layered limiter design, storage/distribution model, threshold rationale with Owner approval status |
| SEC-D Session, JWT, revocation, authorization | CR-04, CR-07, CR-11 | Fail-closed revocation, session persistence, token policy, device limits, permission enforcement | Revocation design/store, session design, token policy, permission matrix, tests |
| SEC-E Audit logging and security controls | CR-08 | Auth event taxonomy, redaction, reader matrix, retention by category | Event schema, field allow/deny list, access matrix, retention mapping, redaction tests |
| SEC-F Threat model and security test evidence | CR-10, CR-12 | Threat model completeness, password/recovery handling, negative test evidence | Completed threat model, password/reset design, recovery workflow, authorized test results |

### 4.3 Security review method

1. Read the source finding, the canonical mapping, and the recorded evidence reference.
2. Independently inspect the static artifact at the referenced path; confirm the described behavior without executing it.
3. Check the finding against D-01..D-05 and the current gate register; flag any wording that conflicts with D-02 or with a TBD boundary.
4. Record whether the severity is supported by the evidence; do not lower severity without explicit evidence-based justification and recorded disposition.
5. For CR-09 and CR-10, confirm whether sufficient evidence now exists to move out of `UNASSESSED`; if not, keep `UNASSESSED` and record the missing artifact precisely.
6. Record disposition and required closure evidence per 7D-07A §6.

### 4.4 Security constraints

- Do not run the server, tests, database, migrations, or providers.
- Do not inspect or reproduce secret values, OTPs, tokens, passwords, credentials, or real contact data.
- Do not treat the Codex static report as a human review result.
- Do not open any gate.

---

## 5. Backend / Architecture Review Plan

### 5.1 Review objective

Determine whether the architectural claims behind each CR are accurate: contract consistency, lifecycle design, persistence and atomicity, session architecture, permission/provisioning model, testability, and architectural boundaries.

### 5.2 Review packages

| Package | Canonical findings | Focus | Evidence required |
|---|---|---|---|
| ARC-A API contract consistency | CR-01, CR-02 | Route validator vs API specification vs D-02/D-05 wording; placeholder labeling for OTP digits | Route contract, API specification section, D-02/D-05 records, correction diff (authorized phase) |
| ARC-B Authentication lifecycle design | CR-05, CR-06 | Registration-proof state machine, per-identifier status, OTP lifecycle, resend/verify semantics | State/contract design, data model, atomicity/concurrency plan, idempotency rules |
| ARC-C Persistence and atomicity | CR-06, CR-07, CR-04 | Storage choice under TD-16/TD-17 gate, transactional behavior, session store, revocation store | Persistence design proposal, gate-status confirmation, no DDL/migration execution |
| ARC-D Session architecture | CR-07, CR-04 | Token format/lifetime/refresh/rotation, storage, device limits, idle/absolute timeout | Approved token/session design, env/config contract, integration points |
| ARC-E Permission and provisioning matrix | CR-11 | Default-deny placeholder vs approved matrix; Admin/Manager provisioning; Manager read-only boundary | Permission matrix, provisioning workflow, endpoint coverage map, negative tests |
| ARC-F Testability and architectural boundaries | CR-12, CR-08 | Test source vs spec, execution authorization, logging/audit boundaries, gate traceability | Updated test matrix, execution plan/authorization, event schema, traceability record |

### 5.3 Backend review method

1. Compare the route/validator contract with the authoritative policy and specification text; record the exact mismatch location.
2. Confirm whether the behavior is gated or reachable; record gate evidence without executing it.
3. Confirm whether design artifacts (state machine, lifecycle, persistence) exist; if absent, record `EVIDENCE MISSING` rather than inferring design from routes.
4. Confirm that persistence-related proposals respect TD-16/TD-17 blocking; no schema, DDL, or migration may be proposed as approved.
5. For CR-12, separate test source availability from test execution evidence; only an authorized execution phase can produce execution evidence.
6. Record disposition and closure evidence per 7D-07A §6.

### 5.4 Backend constraints

- No build, test, server, database, migration, or provider execution.
- No API contract change in this phase.
- No assumption that file presence equals working behavior.
- No gate opening; the reviewer may recommend, not authorize.

---

## 6. Privacy / Legal Review Plan

### 6.1 Review objective

Identify the personal-data processing implied by each finding and determine which privacy questions require examination by a competent Privacy/Legal reviewer. This plan does **not** conclude legal compliance and does **not** provide legal advice.

### 6.2 Review packages

| Package | Canonical findings | Focus | Required examination |
|---|---|---|---|
| PRIV-A Personal data processed | CR-01, CR-05, CR-06, CR-09 | Phone/email identifiers, verification status, OTP delivery metadata, demo constants | Identify data categories, collection points, and purpose; confirm no unnecessary fields |
| PRIV-B Purpose and use limitation | CR-05, CR-10 | Registration proof purpose vs login OTP; recovery identity proofing | Confirm purpose separation is documented and reviewer-acceptable |
| PRIV-C Retention and deletion | CR-06, CR-08, CR-10 | OTP lifecycle records, session/audit records, recovery evidence, demo fixtures | Retention by data category (TD-19), deletion/purge expectations, no invented durations |
| PRIV-D Audit-log privacy | CR-08 | Event fields, reader access, redaction, secondary use | Confirm minimization, access authority, and retention mapping |
| PRIV-E Policy and documentation needs | CR-08, CR-09, CR-10 | Consent/notice, demo labeling, recovery privacy, synthetic fixture policy | Identify required privacy documentation; record as gaps if absent |

### 6.3 Privacy review method

1. Map the finding to the data categories it touches, using the recorded evidence only.
2. Check whether a retention or deletion decision exists; if it is TBD, record it as TBD and do not supply a duration.
3. Check whether audit/log access authority is defined; if not, record the gap.
4. For demo provenance (CR-09), require private verification by the data owner; no values may be copied into any review artifact.
5. Escalate unresolved policy questions to the Owner/gate authority; do not resolve them by reviewer assumption.
6. Record the privacy disposition separately from the Security and Backend dispositions.

### 6.4 Privacy constraints

- Do not reproduce names, contact values, identifiers, or any real personal data.
- Do not treat a Codex static observation as a provenance confirmation.
- Do not state a legal conclusion or compliance status.
- Do not copy log payloads or evidence files that may contain personal data.

---

## 7. Owner Decision Register

### 7.1 Recorded decisions (unchanged)

| Decision | Recorded status | Boundary that binds validation |
|---|---|---|
| D-01 | OWNER APPROVED | Auth scaffold retained gated/non-production only; no activation; no production secret; Security and Backend review still required before further use. |
| D-02 | OWNER APPROVED | Both phone and email must be provided at registration; registration completes after one identifier is verified; the other identifier remains unverified. Registration proof is not login OTP. Provider/integration production, production OTP digit count, and additional account/source limits remain not approved/TBD. |
| D-03 | OWNER APPROVED | Local demo only; no real SMS/WhatsApp/email; Customer demo cooldown 30s only; production cooldown 60s; production OTP digit count TBD; demo must be visibly distinct from real authentication. |
| D-04 | OWNER APPROVED | JWT/auth/authz retained gated/non-production; no operational authentication; no production secret; revocation not ready; Manager Read-Only; token issuance/format/lifetime/storage/revocation not approved. |
| D-05 | OWNER APPROVED as prerequisites | Prerequisite list confirmed; TBD values not filled; Security and Backend review required; not implementation authorization; no code/DB/config/gate change allowed. |

### 7.2 Decisions that still require Owner action

| Decision area | Current state | What the Owner must decide (scope only, no proposed value) | Affected CR |
|---|---|---|---|
| Production OTP digit count | TBD | Whether to approve a production digit count, or approve an explicit TBD-safe placeholder contract | CR-02, CR-06 |
| Additional account/source OTP limits | TBD | Whether any additional account/source thresholds are approved | CR-03, CR-06 |
| Token/session policy | Not approved / TBD | Token format, lifetime, refresh, storage, rotation, revocation event coverage, device limits, idle/absolute timeout | CR-04, CR-07 |
| Admin/Manager provisioning and granular permissions/MFA | Unresolved per TD-10 / TD-26 / TD-29 | Provisioning authority and approval flow; granular permission model; MFA scope | CR-11, CR-10 |
| Recovery evidence and authority | Principles only | Evidence standard, reviewer authority, separation of duties, escalation when both channels are lost | CR-10 |
| Retention and audit reader authority | TBD per TD-19 / TD-29 | Retention by data category; audit reader access authority | CR-08, CR-09 |
| Demo data provenance / build isolation | Unconfirmed | Whether demo artifacts are confirmed synthetic and excluded from operational builds | CR-09 |

### 7.3 Owner decision rules for this validation cycle

- The Owner may confirm, reject, or defer; a reviewer may recommend but cannot decide Owner policy.
- No TBD may be filled by a reviewer, by Codex, or by inference from code.
- A gate change requires a separate explicit gate request; this plan contains none.
- Any Owner decision recorded later must be referenced with its own document path and date; this plan does not pre-record it.

---

## 8. CR-01 to CR-12 Evidence Matrix

Field legend used for every CR:

- **Status** and **Severity**: as recorded in 7D-07D; unchanged.
- **Evidence available**: artifact located; not a review result.
- **Evidence missing**: artifact not located or not created.
- **Requires independent verification**: static evidence cannot settle it.
- **Review conclusion**: not available; no reviewer has examined the finding.

### CR-01 — Registration contract requires one identifier instead of both

| Field | Content |
|---|---|
| Canonical ID | CR-01 |
| Source finding IDs | F-SEC-01, F-ARC-01 |
| Checklist IDs | SEC-03; ARC-02, ARC-17 |
| Severity / status | Medium / OPEN |
| Problem summary | Registration validator accepts phone or email (one of the two), while D-02 requires both identifiers provided at registration; registration completes after one is verified and the other remains unverified. Admin/Manager public signup is blocked at the handler. |
| Evidence available | `BackEnd/src/modules/auth/auth.routes.js` registration validator and gated handler; 7D-06 D-02 record; 7D-07B F-SEC-01; 7D-07C F-ARC-01 / ARC-02 / ARC-17 |
| Evidence missing | Corrected contract/validator; updated API specification text; negative tests for the both-identifier requirement |
| Requires independent verification | Whether any frontend/mobile registration payload or API specification document independently encodes the one-identifier contract |
| Questions for specialists | Does every registration entry point require both identifiers? Which layer is authoritative? Is the registration-proof challenge eligible for both unverified identifiers while still enforcing D-02? Are error messages non-enumerating? |
| Validation criteria | Contract and validator require both identifiers; role signup restriction preserved; wording matches D-02 exactly; no claim that both must be verified before completion |
| Closure evidence criteria | Authorized contract correction, updated specification, negative tests, Security + Backend recheck against D-02 |
| Reviewers | Security, Backend/Architecture, Product/Operations (wording), Owner if policy interpretation is raised |
| Validation status | `NOT REVIEWED` |

### CR-02 — OTP validator 4-8 digit range vs TBD production digit count

| Field | Content |
|---|---|
| Canonical ID | CR-02 |
| Source finding IDs | F-SEC-02, F-ARC-04 |
| Checklist IDs | SEC-04; ARC-06, ARC-17 |
| Severity / status | Medium / OPEN |
| Problem summary | OTP verification validator accepts a 4-8 digit range while the production OTP digit count remains TBD. The range could be mistaken for an approved production contract. |
| Evidence available | `BackEnd/src/modules/auth/auth.routes.js` OTP validator; D-02/D-05 TBD boundary; Revision 9 context; 7D-07B F-SEC-02; 7D-07C F-ARC-04 / ARC-06 |
| Evidence missing | Owner decision on production digit count, or an explicitly labeled placeholder contract; aligned specification and tests |
| Requires independent verification | Whether the 4-8 range appears as authoritative in any API specification or client-side validation |
| Questions for specialists | Is the range clearly a placeholder? What contract should exist before the digit count is decided? Does removing the range break any current gated flow? Is any client assuming a specific digit count? |
| Validation criteria | No unapproved digit range is presented as production policy; TBD remains TBD; any placeholder is explicitly labeled |
| Closure evidence criteria | Owner-approved digit decision or explicit TBD-safe placeholder; aligned validator/docs/tests; specialist recheck |
| Reviewers | Owner/gate authority, Backend/Architecture, Security |
| Validation status | `NOT REVIEWED` |

### CR-03 — Generic rate limiter does not implement identity/account/source OTP controls

| Field | Content |
|---|---|
| Canonical ID | CR-03 |
| Source finding IDs | F-SEC-03, F-ARC-10 |
| Checklist IDs | SEC-05; ARC-14 |
| Severity / status | Medium / OPEN |
| Problem summary | The limiter is an in-memory IP+path bucket. It does not establish per-identity OTP limits, per-account limits, per-source controls, or distributed abuse handling. |
| Evidence available | `BackEnd/src/middlewares/rateLimiter.js`; auth route usage; 7D-06 recorded approved per-identity limits (values retained in the authoritative record, not restated as new numbers); 7D-07B F-SEC-03; 7D-07C F-ARC-10 / ARC-14 |
| Evidence missing | Layered limiter design; storage/distribution model; account/source threshold proposal with Owner status; abuse handling; negative tests |
| Requires independent verification | Deployment topology assumptions (single instance vs distributed) and any external rate-limit layer |
| Questions for specialists | What identity key is used? How are the approved per-identity limits applied to registration proof? What account/source thresholds are proposed and who approves them? How does the limiter behave across instances? |
| Validation criteria | Design distinguishes identity/account/source/IP; approved limits are traceable; no new threshold is presented as approved; failure behavior is defined |
| Closure evidence criteria | Layered rate-limit design, storage/distribution model, implementation evidence, negative tests, Owner approval for any new threshold |
| Reviewers | Security, Backend/Architecture, Owner for new thresholds |
| Validation status | `NOT REVIEWED` |

### CR-04 — Default revocation callback returns false

| Field | Content |
|---|---|
| Canonical ID | CR-04 |
| Source finding IDs | F-SEC-04, F-ARC-07 |
| Checklist IDs | SEC-09; ARC-10, ARC-11 |
| Severity / status | High (conditional on unsafe reuse) / OPEN |
| Problem summary | Authentication middleware defaults the revocation check to always false; the app passes an optional callback; no persistence or store exists. If reused operationally without an override, revoked sessions would not be rejected. This is a conditional design risk, not a proven runtime exploit. |
| Evidence available | `BackEnd/src/middlewares/authenticate.js` default callback and enforcement point; `BackEnd/src/app.js` optional wiring; D-04 "revocation not ready"; 7D-07B F-SEC-04; 7D-07C F-ARC-07 / ARC-10 |
| Evidence missing | Fail-closed revocation contract; persistent store design; revocation event coverage (logout, reset, recovery, password change as applicable); device policy; tests |
| Requires independent verification | Whether any deployment supplies a real revocation override; whether any operational configuration could bypass the gated boundary |
| Questions for specialists | What is the correct behavior when the revocation store is unavailable? Which events must revoke sessions? Is the default acceptable only inside the gate? How is the boundary enforced so the default cannot leak into operational use? |
| Validation criteria | Default is fail-closed or explicitly impossible to use operationally; revocation events enumerated; store design reviewed; conditional severity supported |
| Closure evidence criteria | Fail-closed revocation design, persistence/store, event coverage, tests, specialist recheck |
| Reviewers | Backend/Architecture, Security |
| Validation status | `NOT REVIEWED` |

### CR-05 — Registration proof purpose binding and per-identifier state model not evidenced

| Field | Content |
|---|---|
| Canonical ID | CR-05 |
| Source finding IDs | F-ARC-02 |
| Checklist IDs | ARC-03, ARC-04 |
| Severity / status | High (design gap) / OPEN |
| Problem summary | Auth routes are gated validators only. There is no registration-proof purpose binding, no per-identifier verified-state transition, and no explicit login-eligibility rule. |
| Evidence available | `BackEnd/src/modules/auth/auth.routes.js` gated validators; D-02 policy; 7D-03 conceptual design; 7D-07C F-ARC-02 / ARC-03 / ARC-04 |
| Evidence missing | State machine/contract for registration proof; per-identifier status model; persistence representation; login eligibility rule; tests |
| Requires independent verification | Product/UX flow for identifier status display and completion messaging |
| Questions for specialists | Where is the challenge purpose represented and validated? How is each identifier's status stored and transitioned? What exactly completes registration? How is login eligibility enforced per identifier? How is a second identifier verified later? |
| Validation criteria | Purpose binding is explicit; per-identifier status transitions are defined; registration completion rule matches D-02; login OTP limited to verified/available identifiers |
| Closure evidence criteria | Explicit state machine/contract, implementation evidence in an authorized phase, per-identifier status tests, specialist review |
| Reviewers | Product/Operations, Backend/Architecture, Security |
| Validation status | `NOT REVIEWED` |

### CR-06 — OTP lifecycle persistence, atomicity, and limits not implemented

| Field | Content |
|---|---|
| Canonical ID | CR-06 |
| Source finding IDs | F-ARC-03 |
| Checklist IDs | ARC-05 |
| Severity / status | High (design gap) / OPEN |
| Problem summary | No OTP lifecycle persistence, atomicity, expiry, attempt counting, one-time use, invalidation, cooldown, or concurrency control exists beyond the generic limiter. |
| Evidence available | Absence of lifecycle code in `BackEnd/src`; generic limiter; Revision 9 recorded OTP policy values; 7D-03 conceptual design; 7D-07C F-ARC-03 / ARC-05 |
| Evidence missing | Atomic lifecycle design/store; concurrency and idempotency rules; attempt/resend semantics; negative tests; persistence proposal consistent with TD-16/TD-17 blocking |
| Requires independent verification | Any storage technology assumption and whether it fits the blocked DB/schema gate |
| Questions for specialists | Where are OTP records stored? How is one-time use enforced under concurrency? How are attempts counted and invalidated? What are resend idempotency rules? How is the production cooldown enforced? How do per-identity limits apply across purposes? |
| Validation criteria | Lifecycle states and transitions defined; atomicity/concurrency addressed; replay and race handled; limits traceable; no DDL/migration claimed as approved |
| Closure evidence criteria | Atomic lifecycle design/store, concurrency controls, idempotent verify/resend semantics, negative tests |
| Reviewers | Security, Backend/Architecture |
| Validation status | `NOT REVIEWED` |

### CR-07 — JWT/session policy, persistence, device limits, timeouts not approved

| Field | Content |
|---|---|
| Canonical ID | CR-07 |
| Source finding IDs | F-ARC-06, F-ARC-08 |
| Checklist IDs | ARC-09, ARC-11 |
| Severity / status | Medium / OPEN |
| Problem summary | A JWT sign/verify helper exists, but there is no approved issuance, refresh, rotation, storage, session persistence, device limit, idle timeout, or absolute timeout implementation. |
| Evidence available | `BackEnd/src/utils/jwt.js`; `BackEnd/src/middlewares/authenticate.js`; env access TTL exists; D-04 boundaries; 7D-07C F-ARC-06 / F-ARC-08 / ARC-09 / ARC-11 |
| Evidence missing | Approved token/session design; refresh/rotation strategy; storage model; device policy; idle/absolute timeout enforcement; revocation integration; tests |
| Requires independent verification | Key custody and secret-management assumptions owned by Operations; whether any config value is mistakenly treated as policy |
| Questions for specialists | What token format and lifetime are proposed? Cookie or header? Where is refresh stored? How is rotation handled? How are device limits enforced? How are idle and absolute timeouts distinguished from JWT TTL? Which events revoke? |
| Validation criteria | Policy dimensions explicitly approved; implementation traceable; TTL not equated with session policy; no unapproved value presented as policy |
| Closure evidence criteria | Approved token/session design, session persistence/device policy, idle+absolute timeout evidence, tests, specialist review |
| Reviewers | Backend/Architecture, Security, Owner |
| Validation status | `NOT REVIEWED` |

### CR-08 — Audit/logging governance incomplete

| Field | Content |
|---|---|
| Canonical ID | CR-08 |
| Source finding IDs | F-SEC-05, F-ARC-11 |
| Checklist IDs | SEC-12; ARC-15 |
| Severity / status | Medium / OPEN |
| Problem summary | Basic log/error minimization and sensitive-key redaction exist, but there is no authentication event schema, no reader/access matrix, and no retention enforcement. |
| Evidence available | `BackEnd/src/middlewares/requestLogger.js`, `BackEnd/src/middlewares/errorHandler.js`, `BackEnd/src/utils/audit.js`; TD-19/TD-29 open; 7D-07B F-SEC-05; 7D-07C F-ARC-11 / ARC-15 |
| Evidence missing | Auth event taxonomy; field allow/deny list; reader matrix; retention by data category; redaction tests; access-control evidence |
| Requires independent verification | Privacy/Legal retention expectation; Operational log access practice |
| Questions for specialists | Which auth events must be recorded? Which fields are allowed or denied? Who may read them? How long are they kept by category? How is redaction tested? Could logs create a privacy or security exposure? |
| Validation criteria | Event schema defined; field rules explicit; reader matrix defined; retention mapped to categories; redaction tested |
| Closure evidence criteria | Auth event taxonomy, field allow/deny rules, reader/access matrix, retention-by-category mapping, redaction tests |
| Reviewers | Security, Privacy/Legal, Backend/Architecture, Owner |
| Validation status | `NOT REVIEWED` |

### CR-09 — Demo isolation and constant provenance unassessed

| Field | Content |
|---|---|
| Canonical ID | CR-09 |
| Source finding IDs | F-SEC-06, F-ARC-05 |
| Checklist IDs | SEC-13; ARC-08 |
| Severity / status | UNASSESSED / OPEN (must remain UNASSESSED) |
| Problem summary | Demo isolation is stated in documentation, and no real OTP send path exists in the backend, but demo provenance and build/deployment isolation cannot be proven from static evidence. The Customer demo source reportedly contains name/contact-like constants; the values are withheld. |
| Evidence available | Demo repository/controller references (paths and hashes only); `BackEnd/src/integrations/otp/otpProvider.js` fail-closed stub; env provider allowlist; D-03 demo boundary; 7D-07B F-SEC-06 (values withheld); 7D-07C F-ARC-05 / ARC-08 |
| Evidence missing | Private provenance verification of demo constants; build/deployment isolation evidence; production-versus-demo separation proof; synthetic-fixture policy |
| Requires independent verification | Whether the constants identify a real person; whether demo code can enter an operational build |
| Questions for specialists | Are the constants synthetic? Who owns the data provenance confirmation? How are demo artifacts excluded from operational builds? Is demo labeling visible and unambiguous? |
| Validation criteria | Provenance confirmed privately without copying values; isolation evidenced; synthetic fixture policy recorded; no PII reproduced in any artifact |
| Closure evidence criteria | Private provenance verification, deployment/build isolation evidence, sanitized synthetic-fixture policy |
| Reviewers | Privacy/Legal, Frontend, Backend/Architecture, Security |
| Validation status | `NOT REVIEWED` — remains `UNASSESSED` until evidence exists |

### CR-10 — Threat model, password handling, and recovery workflow unassessed

| Field | Content |
|---|---|
| Canonical ID | CR-10 |
| Source finding IDs | F-SEC-07 (umbrella; related CR-05, CR-06, CR-11) |
| Checklist IDs | SEC-01, SEC-06, SEC-07, SEC-11 |
| Severity / status | UNASSESSED / OPEN (must remain UNASSESSED) |
| Problem summary | No completed authentication threat model, no OTP lifecycle/concurrency implementation evidence, no password hash/verify/history implementation, and no operational recovery workflow. |
| Evidence available | `TECHNICAL_PLAN.md` §15 requires a future threat model (planned only); 7D-03 §10 conceptual recovery design; no password hash/verify implementation found in `BackEnd/src`; reset handlers are gated validators; 7D-07B F-SEC-07; 7D-07C recheck |
| Evidence missing | Completed threat model; password hashing/verification/history/reset design; credential protection; recovery workflow with evidence, reviewer authority, escalation, and privacy controls; authorized test evidence |
| Requires independent verification | Threat modeling quality; recovery operations practice; legal/privacy expectations for recovery evidence |
| Questions for specialists | What is the threat model scope and method? Which password hashing and history rules apply? What proof is required for reset? Who reviews and approves recovery? How is dual-channel loss handled? What evidence is retained and for how long? |
| Validation criteria | Threat model complete and reviewed; password design defensible; recovery workflow has authority, evidence, escalation, and privacy handling; no control inferred from policy text alone |
| Closure evidence criteria | Threat model, password handling design/evidence, recovery workflow and authority/escalation evidence, privacy review record |
| Reviewers | Security, Backend/Architecture, Product/Operations, Privacy/Legal, Owner |
| Validation status | `NOT REVIEWED` — remains `UNASSESSED` until evidence exists |

### CR-11 — Permission matrix and provisioning incomplete

| Field | Content |
|---|---|
| Canonical ID | CR-11 |
| Source finding IDs | F-ARC-09 |
| Checklist IDs | ARC-12, ARC-13 |
| Severity / status | Medium / OPEN |
| Problem summary | Auth/authorization separation exists, but the default-deny permission guard is a placeholder not wired to an approved matrix; Admin/Manager provisioning is undefined. Manager GET/HEAD-only and export block are present. |
| Evidence available | `BackEnd/src/middlewares/authorize.js`; `BackEnd/src/middlewares/authenticate.js`; Manager read-only and export block; admin/manager public signup block; TD-10 / TD-26 / TD-29 open; 7D-07C F-ARC-09 / ARC-12 / ARC-13 |
| Evidence missing | Approved permission matrix; Admin/Manager provisioning workflow and authority; endpoint authorization coverage map; negative tests; MFA/permission granularity decision |
| Requires independent verification | Provisioning ownership and approval flow (Product/Operations); authority boundary per TD-10 / TD-26 / TD-29 |
| Questions for specialists | What is the complete role/permission matrix? Who provisions Admin and Manager roles, and with what approval? Does the endpoint map cover every route? What happens on permission drift? Is MFA in scope? |
| Validation criteria | Matrix approved and wired; provisioning defined; endpoint coverage complete; default-deny preserved; Manager read-only preserved |
| Closure evidence criteria | Permission matrix, provisioning workflow, endpoint coverage map, negative tests, Owner/gate decisions where required |
| Reviewers | Owner/gate authority, Backend/Architecture, Security |
| Validation status | `NOT REVIEWED` |

### CR-12 — Test/spec evidence gap and stale T02a

| Field | Content |
|---|---|
| Canonical ID | CR-12 |
| Source finding IDs | F-SEC-08, F-ARC-12 |
| Checklist IDs | SEC-14; ARC-18 |
| Severity / status | Medium / OPEN |
| Problem summary | Tests were not executed. Source coverage is incomplete for the D-02 contract, OTP lifecycle, revocation persistence, and reset flows. The 7D-03 T02a specification is stale after D-02. |
| Evidence available | `BackEnd/src/tests/authAndRbac.test.js`, `BackEnd/src/tests/securityReview.test.js` (source only); 7D-03 §13 T01-T24; Security review note that T02a is stale; 7D-07B F-SEC-08; 7D-07C F-ARC-12 / ARC-18 |
| Evidence missing | Updated test/spec matrix including D-02 and TBD-safe cases; authorized execution evidence; results linked to findings; reconciliation of stale T02a |
| Requires independent verification | Execution environment and authorization scope; QA confirmation of coverage |
| Questions for specialists | Which cases must exist before recheck? What is the authorized execution scope and environment? What counts as execution evidence? How are results linked to CRs? Who reconciles stale T02a? |
| Validation criteria | Test matrix covers the identified gaps; execution is separately authorized; results are traceable; source presence is not treated as passing evidence |
| Closure evidence criteria | Updated test/spec matrix, authorized execution results, stale 7D-03 T02a reconciliation in an authorized documentation phase |
| Reviewers | QA, Security, Backend/Architecture, Owner/gate authority for execution scope |
| Validation status | `NOT REVIEWED` |

### 8.1 Coverage confirmation

| Check | Result |
|---|---|
| CR-01..CR-12 present in this matrix | Yes, 12 of 12 |
| Source findings mapped and preserved | F-SEC-01..08 (8) and F-ARC-01..12 (12), all still OPEN |
| CR-09 and CR-10 kept UNASSESSED | Yes |
| Severity preserved from 7D-07D | Yes (Medium, High conditional, High design gap, UNASSESSED as recorded) |
| Review statuses | All `NOT REVIEWED` |
| TBD values filled | None |

---

## 9. Reviewer Tracking Matrix

Reviewer identity, review date, and review conclusion are intentionally blank. No name, certification, or approval is presumed.

| Finding ID | Reviewer role | Review scope | Required evidence | Review status | Reviewer identity | Review date | Review conclusion | Follow-up action |
|---|---|---|---|---|---|---|---|---|
| CR-01 | Security + Backend/Architecture; Product/Operations for wording | Registration contract, identifier requirement, purpose binding preface | Corrected contract, specification text, negative tests, D-02 wording check | NOT REVIEWED | (blank) | (blank) | Not available | Authorized contract correction, then recheck |
| CR-02 | Owner/gate authority + Security + Backend/Architecture | OTP digit contract and TBD handling | Owner digit decision or explicit placeholder, aligned docs/tests | NOT REVIEWED | (blank) | (blank) | Not available | Obtain Owner decision; relabel placeholder |
| CR-03 | Security + Backend/Architecture; Owner for thresholds | Rate-limit layering and abuse controls | Layered design, storage/distribution model, threshold approval status, negative tests | NOT REVIEWED | (blank) | (blank) | Not available | Produce design; no new thresholds without Owner |
| CR-04 | Backend/Architecture + Security | Revocation fail-closed behavior and store | Fail-closed contract, store design, event coverage, tests | NOT REVIEWED | (blank) | (blank) | Not available | Design revocation; keep gate |
| CR-05 | Product/Operations + Backend/Architecture + Security | Registration-proof state model and per-identifier status | State machine/contract, status model, login eligibility rule, tests | NOT REVIEWED | (blank) | (blank) | Not available | Produce state design; review |
| CR-06 | Security + Backend/Architecture | OTP lifecycle, atomicity, replay/race | Lifecycle design, persistence/atomicity plan, idempotency rules, negative tests | NOT REVIEWED | (blank) | (blank) | Not available | Produce lifecycle design respecting TD-16/17 |
| CR-07 | Backend/Architecture + Security + Owner | Token/session policy, storage, device limits, timeouts | Approved token/session design, session persistence, timeout evidence, tests | NOT REVIEWED | (blank) | (blank) | Not available | Obtain TD-09 decisions; design |
| CR-08 | Security + Privacy/Legal + Backend/Architecture + Owner | Auth event schema, redaction, readers, retention | Event taxonomy, field rules, reader matrix, retention mapping, redaction tests | NOT REVIEWED | (blank) | (blank) | Not available | Produce audit schema; privacy review |
| CR-09 | Privacy/Legal + Frontend + Backend/Architecture + Security | Demo provenance and build isolation | Private provenance confirmation, isolation evidence, synthetic fixture policy | NOT REVIEWED | (blank) | (blank) | Not available | Private provenance check; keep UNASSESSED |
| CR-10 | Security + Backend/Architecture + Product/Operations + Privacy/Legal + Owner | Threat model, password handling, recovery workflow | Threat model, password design, recovery workflow with authority/escalation, privacy record | NOT REVIEWED | (blank) | (blank) | Not available | Produce evidence; keep UNASSESSED |
| CR-11 | Owner/gate authority + Backend/Architecture + Security | Permission matrix, provisioning, endpoint coverage | Approved matrix, provisioning workflow, coverage map, negative tests | NOT REVIEWED | (blank) | (blank) | Not available | Define matrix under TD-10/26/29 |
| CR-12 | QA + Security + Backend/Architecture + Owner/gate authority | Test/spec coverage and execution authorization | Updated test matrix, authorized execution results, T02a reconciliation | NOT REVIEWED | (blank) | (blank) | Not available | Prepare matrix; request execution authorization separately |

### 9.1 Tracking totals

| Measure | Count |
|---|---|
| Canonical finding review records created | 12 |
| Review records with status `NOT REVIEWED` | 12 |
| Review records with a reviewer identity | 0 |
| Review records with a review date | 0 |
| Review records with a review conclusion | 0 |
| Findings closed by this plan | 0 |
| Severities changed by this plan | 0 |

---

## 10. Evidence Gaps

### 10.1 Evidence availability summary by CR

| CR | Evidence available | Evidence missing | Requires independent verification |
|---|---|---|---|
| CR-01 | Route validator/handler, D-02 record, source findings | Corrected contract, spec update, negative tests | Client/API contract duplication |
| CR-02 | OTP validator, TBD records, source findings | Owner digit decision or placeholder, aligned docs/tests | Client-side digit assumptions |
| CR-03 | Limiter source, route usage, approved-limit record | Layered design, distribution model, threshold approval, tests | Deployment topology, external limiter |
| CR-04 | Revocation default source, wiring, D-04 record | Fail-closed design, store, event coverage, tests | Any operational override |
| CR-05 | Gated validators, D-02, conceptual design | State machine, status model, eligibility rule, tests | Product/UX status flow |
| CR-06 | Absence of lifecycle code, policy record, conceptual design | Lifecycle/persistence/atomicity design, negative tests | Storage assumptions under TD-16/17 |
| CR-07 | JWT helper, env TTL, middleware | Approved token/session design, persistence, device/timeout evidence, tests | Key custody and secret management |
| CR-08 | Logger/error/audit helpers, open TD-19/29 | Event taxonomy, field rules, reader matrix, retention mapping, tests | Retention/privacy expectations, ops access |
| CR-09 | Demo references, fail-closed provider stub, D-03 | Provenance confirmation, build isolation, fixture policy | Whether constants are real persons; build boundary |
| CR-10 | Planned threat model reference, conceptual recovery, absence of password handling | Threat model, password design, recovery workflow, privacy record | Threat-model quality, recovery operations |
| CR-11 | Authz middleware, Manager read-only, provisioning gap, open TD-10/26/29 | Permission matrix, provisioning workflow, coverage map, tests | Provisioning ownership and approval |
| CR-12 | Test source, T01-T24 intent, stale T02a note | Updated matrix, authorized execution evidence, T02a reconciliation | Execution environment/authorization |

### 10.2 Cross-cutting evidence gaps

1. No completed authentication threat model exists.
2. No challenge/OTP lifecycle persistence or atomicity design exists.
3. No password hash/verify/history implementation or design exists.
4. No operational recovery workflow with authority and escalation exists.
5. No approved token/session policy exists.
6. No session/revocation persistence design exists.
7. No approved permission/provisioning matrix exists.
8. No audit event schema, reader matrix, or retention-by-category decision exists.
9. No build/deployment isolation evidence for demo artifacts exists.
10. No authorized test execution evidence exists.
11. No human reviewer identity, date, or conclusion exists for any CR.
12. Worktree isolation for prior documentation tasks could not be proven (7D-07D verification PARTIAL); no baseline exists for a full-worktree isolation claim.

### 10.3 Evidence handling rules

- Sensitive evidence is referenced by path and type only; values are not copied.
- Demo contact/name-like constants remain withheld; only private provenance verification may address them.
- No secrets, tokens, OTPs, passwords, credentials, or real personal data may enter any review artifact.
- Missing evidence stays missing; it is not reconstructed from filenames or prior summaries.

---

## 11. Validation Acceptance Criteria

### 11.1 Criteria for accepting a single CR validation

A CR may be treated as validly reviewed only when all of the following are true:

1. A named human reviewer (identity and role) is recorded for the relevant track.
2. The review date is recorded.
3. Evidence references are specific and traceable (file path plus section/line, or document plus section).
4. The reviewer confirms or corrects the problem statement against the evidence.
5. The reviewer records a severity position with evidence-based justification; no downgrade without justification.
6. The reviewer records a disposition using only `OPEN`, `IN PROGRESS`, `READY FOR RECHECK`, `CLOSED`, or `ACCEPTED RISK`.
7. `ACCEPTED RISK`, if used, is explicitly accepted by the authority for that risk.
8. Closure evidence required for recheck is listed and verifiable.
9. Any remaining TBD is explicitly marked TBD and not filled.
10. The review states that it does not authorize implementation.

### 11.2 Criteria for accepting the validation program as a whole

1. All 12 CRs have a recorded human disposition.
2. All 20 source findings have a recorded disposition or an explicit link to the canonical disposition that preserves their scope.
3. CR-09 and CR-10 are either assessed with sufficient evidence or explicitly remain `UNASSESSED`; they are never closed by assumption.
4. No finding is closed without closure evidence and recheck.
5. No severity is lowered without evidence and recorded justification.
6. No TBD value is filled without an Owner decision record.
7. No gate is opened and no implementation is authorized by the validation itself.
8. Disagreements between Security and Backend/Architecture remain recorded until resolved by the proper decision-maker.

### 11.3 What does not count as acceptance

- A Codex static review outcome.
- A checklist row marked `PASS` without human review.
- File presence or test source presence.
- A prior report's recommendation.
- This plan itself.

---

## 12. Closure Evidence Requirements

Restated from 7D-07D §11, unchanged. These are the minimum artifacts required before any recheck can consider a CR for a disposition change.

| Canonical ID | Minimum closure evidence before recheck |
|---|---|
| CR-01 | Updated registration contract/validator requiring both identifiers; tests; Security + Backend recheck against D-02 wording |
| CR-02 | Owner-approved production OTP digit decision or explicit TBD-safe placeholder contract; updated validator/docs/tests |
| CR-03 | Rate-limit design covering identity/account/source; implementation evidence; tests; Owner approval for any new thresholds |
| CR-04 | Fail-closed revocation design, persistence/store, event coverage (logout/reset/recovery/password change as applicable), tests, recheck |
| CR-05 | Registration proof purpose-binding/state-transition design and implementation evidence; per-identifier status tests |
| CR-06 | OTP lifecycle design with atomicity/concurrency controls; persistence evidence; negative tests for replay/race/expiry/attempts |
| CR-07 | Token/session policy approved and implemented in an authorized phase; session persistence/device limits/idle+absolute timeout evidence |
| CR-08 | Audit event schema, redaction allow/deny rules, reader matrix, retention-by-category mapping, access-control evidence |
| CR-09 | Private provenance verification of demo constants; deployment/build isolation evidence; sanitized synthetic fixture policy |
| CR-10 | Threat model, password handling design/evidence, recovery workflow and authority/escalation evidence, privacy review record |
| CR-11 | Permission matrix and Admin/Manager provisioning model; endpoint authorization map; negative tests |
| CR-12 | Updated test matrix/spec, authorized execution results, stale 7D-03 T02a reconciliation in an authorized documentation phase |

### 12.1 Recheck procedure

1. Confirm the closure evidence exists and its path/reference is recorded.
2. Confirm the evidence addresses the specific CR, not a general claim.
3. Confirm the evidence is accompanied by the required owner or specialist disposition where the CR requires it.
4. Confirm no new TBD was created and no gate was implicitly opened.
5. Record a new disposition; keep the original finding history.
6. Do not delete the original source finding IDs.

### 12.2 Evidence that is explicitly insufficient for closure

- A recommendation without implementation evidence.
- A design document with no review record.
- Source code presence with no tests or authorized execution.
- A statement that a control "should" exist.
- An Owner decision limited to a different scope.
- Any artifact that copies secrets or personal data.

---

## 13. Risks and Dependencies

### 13.1 Risks of proceeding without human validation

| Risk | Description | Affected CR | Mitigation in this plan |
|---|---|---|---|
| Static-review overconfidence | Treating Codex reconciliation as validation could close real gaps | All | Every status is `NOT REVIEWED`; Codex is not a reviewer |
| TBD drift into contract | 4-8 digit range may become de facto production policy | CR-02, CR-06 | Explicit TBD preservation and placeholder requirement |
| Unsafe revocation reuse | Default false could be reused operationally | CR-04 | Conditional High retained; fail-closed requirement |
| Lifecycle gap | Replay/race/abuse controls absent | CR-06, CR-03 | Lifecycle and limiter designs required before recheck |
| Session policy ambiguity | Token TTL mistaken for session policy | CR-07 | Separate policy dimensions required |
| Privacy exposure | Audit logs or demo constants could expose personal data | CR-08, CR-09 | Sanitized evidence rules; private provenance check |
| Authorization drift | Placeholder permission model expanded without matrix | CR-11 | Matrix and coverage map required |
| False test confidence | Test source treated as passing evidence | CR-12 | Execution only under separate authorization |
| Worktree contamination | Unrelated changes obscure task isolation | All documentation | Integrity recorded; no cleanup performed |

### 13.2 Dependency chains

| Dependency | Findings | Consequence |
|---|---|---|
| D-02 contract alignment | CR-01, CR-05, CR-06 | Contract, state model, and lifecycle must be consistent with D-02 before implementation |
| Owner OTP decisions | CR-02, CR-03, CR-06 | Digit count and additional limits cannot be invented |
| Session/revocation design | CR-04, CR-07 | Revocation is ineffective without session persistence and policy |
| TD-09 decisions | CR-04, CR-07 | Token/session policy remains unapproved until decided |
| TD-16 / TD-17 | CR-05, CR-06, CR-07 | Persistence and atomicity designs cannot become DDL or migrations |
| TD-19 / TD-29 | CR-08, CR-09, CR-10 | Retention, reader authority, and permission/MFA remain open |
| TD-10 / TD-26 | CR-10, CR-11 | Provisioning and role authority unresolved |
| Authorized test phase | CR-12 | No execution evidence without separate authorization |
| Privacy/Legal review | CR-08, CR-09, CR-10 | No compliance conclusion can be inferred |

### 13.3 Gate dependency register (unchanged)

| Gate | Status retained |
|---|---|
| TD-08 | Conceptual policy approved; IMPLEMENTATION BLOCKED |
| TD-09 | Conceptual policy approved; IMPLEMENTATION BLOCKED |
| TD-10 / TD-26 / TD-29 | Unchanged; provisioning/permission/MFA unresolved |
| TD-16 | PROPOSED / NOT APPROVED; physical schema/DDL BLOCKED |
| TD-17 | Partial approvals; full DB/migration gate TBD/BLOCKED; TD17-01 PENDING — ENVIRONMENT CONFIRMATION REQUIRED |
| TD-18 / TD-19 / TD-28 | Unchanged / TBD / conditional by scope |
| D-01..D-05 | Unchanged |
| Phase 7D | NOT STARTED — NOT AUTHORIZED |

### 13.4 Sequencing recommendation

1. Record reviewer roles and identities (project authority action).
2. Complete evidence collection for CR-01, CR-02, CR-03, CR-04, CR-11 (evidence mostly static).
3. Produce missing design artifacts for CR-05, CR-06, CR-07, CR-08, CR-10 under authorized documentation scope.
4. Perform private provenance verification for CR-09.
5. Prepare the CR-12 test matrix; request execution authorization separately.
6. Run Security and Backend/Architecture reviews, then Privacy/Legal and Product/Operations reviews.
7. Reconcile disagreements; submit Owner decisions for remaining TBD.
8. Only then consider a readiness reassessment; gate requests remain separate.

This sequencing is a recommendation for review order. It does not authorize any step.

---

## 14. Explicit Non-Authorization Statement

This document does not authorize anything.

- Phase 7D remains **NOT STARTED — NOT AUTHORIZED**.
- TD-08 and TD-09 remain **IMPLEMENTATION BLOCKED**.
- No gate is opened, changed, or reinterpreted.
- No source code, configuration, dependency, lockfile, test, database, schema, migration, or API contract was changed.
- No server, application, build, test, migration, database operation, or provider/integration was run.
- No Owner decision D-01..D-05 was modified.
- No TBD value was filled.
- No finding was closed, downgraded, or accepted as risk.
- No reviewer identity, date, certification, conclusion, or approval was created.
- Codex is not a substitute for human specialist validation.
- CR-09 and CR-10 remain UNASSESSED.
- All 20 source findings (F-SEC-01..08, F-ARC-01..12) remain OPEN.

Any future gate request, code change, test execution, or design implementation requires separate explicit authorization from the Owner/gate authority through the governing process.

---

## 15. Verification Record

### 15.1 Document integrity

| Item | Value |
|---|---|
| Target document | `documentation/PHASE_7D_08A_HUMAN_SPECIALIST_VALIDATION_PLAN.md` |
| Target state before write | ABSENT |
| Final SHA-256 | Recorded in the completion report after write |
| Documents edited by this task | This target document only |
| Source documents edited | None |

### 15.2 Worktree state (read-only, actual)

| Check | Observed |
|---|---|
| `git status --short` entry count before write | 185 |
| Target path status before write | ABSENT (no entry) |
| Tracked modified files reported by prior 7D-07D verification | 36 |
| Untracked entries reported by prior 7D-07D verification | 399 |
| Staged changes | None recorded |
| Worktree clean/isolated claim | NOT CLAIMED — no verifiable baseline exists |

No cleanup, reset, restore, checkout, or deletion of existing worktree changes was performed. Pre-existing dirty and untracked entries were left untouched.

### 15.3 Constraint compliance checklist

| Constraint | Result |
|---|---|
| Only the target documentation file created | Yes |
| Source code/config/dependency/test/DB/schema/migration unchanged | Yes |
| API contract unchanged | Yes |
| D-01..D-05 unchanged | Yes |
| TBD values unchanged and unfilled | Yes |
| Gate statuses unchanged | Yes |
| Findings closed or downgraded | None |
| Server/app/build/test/migration/DB/provider executed | None |
| Secrets/tokens/OTPs/passwords/credentials/PII copied | None |
| CR-01..CR-12 covered | 12 of 12 |
| Source findings preserved OPEN | 20 of 20 |
| CR-09/CR-10 UNASSESSED | Yes |
| All review statuses NOT REVIEWED | Yes |
| Reviewer identity/date/conclusion invented | None |

---

**DOCUMENTATION PREPARED — HUMAN SPECIALIST VALIDATION PENDING — IMPLEMENTATION NOT AUTHORIZED**

**Phase 7D: NOT STARTED — NOT AUTHORIZED. TD-08: IMPLEMENTATION BLOCKED. TD-09: IMPLEMENTATION BLOCKED.**
