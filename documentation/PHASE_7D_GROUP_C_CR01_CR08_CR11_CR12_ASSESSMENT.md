# Phase 7D Group C — Cross-Finding Evidence Assessment

**Project:** OJEK ONLINE  
**Date:** 2026-12-15  
**Scope:** CR-01–CR-08, CR-11, CR-12  
**Mode:** Read-only documentation and static source review  
**Result:** GROUP C REVIEW COMPLETE — ACCEPTANCE UNMET / EVIDENCE PARTIAL — IMPLEMENTATION NOT AUTHORIZED

## 1. Executive conclusion

The canonical reconciliation and relevant source were checked for all ten findings in scope. Static source supports the recorded mismatches and partial controls: registration accepts either identifier instead of requiring both; the OTP syntax validator has a fixed range although the production digit count remains TBD; rate limiting is process-local and keyed by IP/path; revocation depends on an optional callback with a false default; authorization guards include a Manager read-only boundary and an export denial; and audit helpers exist without an authentication-event call site found in the inspected scope. Route handlers remain gated. Test sources include selected regression cases, but no execution evidence was collected in this review.

No acceptance criterion is declared met solely from source or conceptual policy. Runtime behavior, independent validation, complete lifecycle controls, and executed test evidence remain unverified. All canonical statuses for the in-scope findings remain OPEN; existing severity and Owner Review Result are preserved.

## 2. Sources and method

### Baseline documents reviewed

- `PHASE_7D_27_OWNER_DECISION_RECORD.md` and `PHASE_7D_27_OWNER_DECISION_REGISTER.md`: OQ26-01 ratifies G01–G10 criteria only; it does not accept technical evidence or authorize implementation.
- `PHASE_7D_20_CR09_REMEDIATION_ACCEPTANCE_MATRIX.md`, `PHASE_7D_24_CR09_EVIDENCE_ACQUISITION_REGISTER.md`, `PHASE_7D_25_G01_G10_ACCEPTANCE_ASSESSMENT.md`, and `PHASE_7D_28_G01_G10_EVIDENCE_ASSESSMENT.md`: used only for related constraints and policy baseline, not to reassess Group A.
- `PHASE_7D_GROUP_B_CR10_SECURITY_ASSESSMENT.md` and `PHASE_7D_GROUP_B_CR10_REMAINING_EVIDENCE_REGISTER.md`: reused for shared auth/security limitations; Group B remains CR-10 only.
- `PHASE_7D_CONSOLIDATED_CR01_CR12_RECONCILIATION.md` and canonical `PHASE_7D_07D_CROSS_REVIEW_FINDINGS_RECONCILIATION.md`: severity, status, Owner Review Result, finding mapping and closure requirements.
- `PHASE_7D_07B_SECURITY_REVIEW_REPORT.md` and `PHASE_7D_07C_BACKEND_ARCHITECTURE_REVIEW_REPORT.md`: prior static findings and scope limitations.
- `SYNTHETIC_DATA_POLICY_DRAFT.md` and `PHASE_7D_06_OWNER_DECISION_RECORD_AND_CONSISTENCY_AUDIT.md`: approved policy and D-01 through D-05 boundaries.

All named baseline files were found in `documentation/`. No substitute document was used. Source review was limited to relevant paths. No secret, credential, OTP, password, token, private key, `.env` value, database, runtime, or external system was accessed. No test, build, server, migration, or deployment was run.

### Evidence labels

- **SOURCE PRESENT:** relevant source or test file exists.
- **STATICALLY VERIFIED:** source/document behavior or structure was inspected; no claim about runtime effectiveness.
- **RUNTIME VERIFIED:** none in this review.
- **INDEPENDENTLY VALIDATED:** none in this review.
- **NOT FOUND IN INSPECTED SCOPE:** no evidence found in named paths/search scope; not a system-wide absence claim.
- **NOT ASSESSED:** evidence requires execution/runtime or was outside scope.
- **BLOCKED — AUTHORIZATION REQUIRED:** separate privileged access or execution is required.

## 3. Per-finding assessment

Canonical severity, OPEN status and Owner Review Result below are preserved from the consolidated record. The review result is not a closure decision.

| CR | Canonical severity / status | Owner Review Result | Acceptance position and evidence | Evidence classification | Result |
|---|---|---|---|---|---|
| CR-01 Registration contract | Medium / OPEN | CONFIRMED | D-02 and Revision 9 require phone and email to be supplied; registration may complete once one is verified while the other remains unverified. `BackEnd/src/modules/auth/auth.routes.js:18-38` validates each if supplied and rejects only when both are absent. The handler is gated (`:72`); no registration state transition is implemented. | Policy and validator mismatch STATICALLY VERIFIED; lifecycle NOT FOUND IN INSPECTED SCOPE; runtime NOT ASSESSED. | ACCEPTANCE UNMET. |
| CR-02 OTP validation | Medium / OPEN | CONFIRMED | D-03 keeps production OTP digit count TBD and fixes demo/production cooldown boundaries. `auth.routes.js:75-93` accepts a 4–8 digit string; this syntax does not decide the production count. OTP verify remains gated. | Validator/TBD conflict STATICALLY VERIFIED; runtime NOT ASSESSED. | ACCEPTANCE UNMET. |
| CR-03 Rate limiting | Medium / OPEN | CONFIRMED | `BackEnd/src/middlewares/rateLimiter.js:3-51` uses an in-memory `Map`, keyed by request IP and base path/path. It does not establish per-account, per-identifier, per-challenge or distributed controls. | Generic IP/path limiter STATICALLY VERIFIED; layered and distributed controls NOT FOUND IN INSPECTED SCOPE; runtime NOT ASSESSED. | ACCEPTANCE UNMET. |
| CR-04 Session revocation | High (conditional on unsafe reuse) / OPEN | CONFIRMED, conditional risk | `BackEnd/src/middlewares/authenticate.js:5,107-113` defaults the revocation callback to false and checks it after token validation. Prior reconciliation found no persistent revocation store. Current routes are gated. This is a conditional design risk, not evidence of a runtime exploit. | Default/callback STATICALLY VERIFIED; persistence NOT FOUND IN INSPECTED SCOPE; runtime exploit NOT ASSESSED. | ACCEPTANCE UNMET. |
| CR-05 Registration proof | High (design gap) / OPEN | CONFIRMED | Route validators/gates exist, but no purpose-bound registration challenge, per-identifier verified-state transition, or explicit separation from login OTP was found in inspected auth source. D-02 defines the required contract. | Route scaffold SOURCE PRESENT; lifecycle NOT FOUND IN INSPECTED SCOPE. | ACCEPTANCE UNMET. |
| CR-06 OTP lifecycle | High (design gap) / OPEN | CONFIRMED | Expiry, attempt accounting, atomic one-time consumption, invalidation and resend lifecycle are not implemented in the inspected auth source. Generic IP/path limiting does not meet these criteria. No messages were sent. | Generic limiter and gated validators STATICALLY VERIFIED; OTP lifecycle NOT FOUND IN INSPECTED SCOPE. | ACCEPTANCE UNMET. |
| CR-07 JWT and session policy | Medium / OPEN | CONFIRMED | `BackEnd/src/utils/jwt.js` supplies signing/verification helpers; `auth.routes.js:110-200` contains gated session/refresh/reset/logout validators. No complete issuance, refresh rotation, session store, device policy, timeout, or persistent revocation workflow was evidenced. A helper is not session management. | Helper and gated route SOURCE PRESENT / STATICALLY VERIFIED; operational lifecycle NOT FOUND IN INSPECTED SCOPE. | ACCEPTANCE UNMET. |
| CR-08 Audit logging | Medium / OPEN | CONFIRMED | `BackEnd/src/utils/audit.js:35-71` contains redaction and audit-entry helpers. `rg` found the utility and a DB-gate test as references, but no auth production call site in the inspected `BackEnd/src` scope. Event schema, reader/access control, durable storage and retention enforcement were not established. | Utility SOURCE PRESENT; auth caller NOT FOUND IN INSPECTED SCOPE; runtime/durability NOT ASSESSED. | ACCEPTANCE UNMET. |
| CR-11 Authorization / Manager read-only | Medium / OPEN | CONFIRMED | `authenticate.js` and `authorize.js` separate token validation from role/client/permission guards. `authorize.js:38-59` blocks Manager methods other than GET/HEAD. `manager.routes.js:22-29` applies the guard to the namespace; `:78-92` keeps report export denied by a gated 403 handler. Admin routes use role/client and default-deny permission guards, but approved permission matrix and provisioning remain unresolved. Manager frontend pages and CSV utility/tests are local preview/serialization code, not live report data or end-to-end authorization evidence. | Guard and gate structure STATICALLY VERIFIED; end-to-end enforcement, provisioning and export data allowlist NOT ASSESSED. | ACCEPTANCE UNMET. |
| CR-12 Security/regression tests | Medium / OPEN | CONFIRMED | Test source exists: `BackEnd/src/tests/authAndRbac.test.js`, `securityReview.test.js`, `dbGates.test.js`, `FrontEnd/Manager/src/utils/csv.test.js`, and customer/driver tests. Source covers selected gated routes, role separation, Manager read-only/export denial, token checks, limiter bounds and CSV serialization/formula-prefix handling. Gaps remain for D-02 both-identifier semantics, OTP purpose/state/expiry/atomicity, persistent revocation, password hash/recovery, layered identity/source limits, audit call sites and broad endpoint coverage. No test execution artifact was found in the reviewed records. | Test files SOURCE PRESENT; test mapping PARTIAL; execution NOT ASSESSED; independent validation absent. | ACCEPTANCE UNMET. |

## 4. Findings and severity preservation

| Canonical finding | Source finding(s) | Preserved severity / status |
|---|---|---|
| CR-01 | F-SEC-01, F-ARC-01 | Medium / OPEN |
| CR-02 | F-SEC-02, F-ARC-04 | Medium / OPEN |
| CR-03 | F-SEC-03, F-ARC-10 | Medium / OPEN |
| CR-04 | F-SEC-04, F-ARC-07 | High, conditional on unsafe reuse / OPEN |
| CR-05 | F-ARC-02 | High, design gap / OPEN |
| CR-06 | F-ARC-03 | High, design gap / OPEN |
| CR-07 | F-ARC-06, F-ARC-08 | Medium / OPEN |
| CR-08 | F-SEC-05, F-ARC-11 | Medium / OPEN |
| CR-11 | F-ARC-09 | Medium / OPEN |
| CR-12 | F-SEC-08, F-ARC-12 | Medium / OPEN |

The source reconciliation records F-SEC-07 as an OPEN/UNASSESSED umbrella spanning CR-10 and related CR-05/CR-11. Group B assessed the CR-10 evidence position; Group C records only the CR-05/CR-11 relevance and does not rescore that source finding. F-SEC-06/F-ARC-05 belong to CR-09 and are not reassessed here.

## 5. Cross-finding conflicts and dependencies

- **CR-01 and D-02:** source validator permits either identifier, whereas D-02 requires both to be supplied. This is a confirmed implementation-contract mismatch, not a conflict in Owner policy. The rule is one identifier verified to complete registration while the other remains unverified.
- **CR-02 and D-03:** a fixed 4–8 validator range exists in source while production digit count remains TBD. The range is not treated as an Owner decision; no new threshold is proposed.
- **CR-03 and CR-06:** rate-limit design depends on the OTP identity/challenge model. IP/path limiting does not establish identity/account/source controls.
- **CR-04 and CR-07:** revocation depends on an approved session model and persistent state. The conditional risk is not a demonstrated exploit while routes remain gated.
- **CR-05 and CR-06:** registration proof purpose/state and OTP atomic lifecycle are separate acceptance needs, even though both use challenge flows.
- **CR-08 and CR-12:** event-call evidence and redaction/control tests are separate needs. A test of the helper is not evidence that auth routes call it.
- **CR-11 and CR-12:** Manager read-only/export guard source and CSV serializer tests are partial, distinct evidence. They do not establish live data lineage, complete endpoint coverage, deployed server enforcement, or that an export contains only authorized available data.
- **Group A/B boundary:** G01–G10 ratification under OQ26-01 is not evidence acceptance; Group B CR-10 and Group A CR-09 remain OPEN. Neither is reopened or reassessed in this report.

No source/runtime behavior was changed. No new Owner decision, exception, risk acceptance, threshold, severity, or authorization is inferred.

## 6. Decision dependencies and evidence providers

- Owner decisions remain necessary for production OTP digit count, any new rate-limit thresholds, session/recovery policy, and permission/provisioning policy where prior records leave values TBD.
- Security and Backend/Auth specialists must review threat/lifecycle/session/control designs and implementation evidence when separately authorized.
- QA must provide test-to-criteria mapping and authorized execution artifacts; tests were not run here.
- Operations/Infrastructure must provide authorized runtime/persistence evidence where applicable.
- Privacy/Security and Owner must settle audit retention and access governance; this review does not assign periods.
- Independent specialist validation remains PENDING. Owner's Data Steward/internal Reviewer dual role is not independent validation.

## 7. Status and limits

- CR-01–CR-08, CR-11 and CR-12: canonical status remains OPEN; Owner Review Results remain as recorded in Phase 7D-13.
- CR-09 and CR-10: OPEN / NEEDS MORE EVIDENCE / UNASSESSED.
- TD-08 / TD-09: IMPLEMENTATION BLOCKED.
- TD-16: PROPOSED / NOT APPROVED.
- TD17-01: PENDING — ENVIRONMENT CONFIRMATION REQUIRED.
- D-01 through D-05: unchanged.
- OQ26-01: YES — OWNER APPROVED for G01–G10 baseline ratification only.
- Independent specialist validation: PENDING.
- Technical implementation: NOT AUTHORIZED.

Limitations: this is documentation and static source review only. No runtime, DB, test execution, deployment, independent review, or operational export was examined. Absence statements are limited to the inspected paths and reviewed records.

**GROUP C REVIEW COMPLETE — CR-01–CR-08 / CR-11 / CR-12 EVIDENCE ASSESSED — ACCEPTANCE STATUS PRESERVED — IMPLEMENTATION NOT AUTHORIZED**
