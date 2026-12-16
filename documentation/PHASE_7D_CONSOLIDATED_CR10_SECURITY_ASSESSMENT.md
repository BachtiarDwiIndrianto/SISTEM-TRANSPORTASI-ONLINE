# Phase 7D Consolidated CR-10 Security Assessment

**Project:** OJEK ONLINE  
**Evidence snapshot:** 2026-12-15  
**CR-10:** OPEN / NEEDS MORE EVIDENCE / UNASSESSED  
**TD-08 / TD-09:** IMPLEMENTATION BLOCKED  
**Independent specialist validation:** PENDING

## 1. Executive conclusion

The available records distinguish Owner-approved conceptual policy from technical implementation and security validation. `TECHNICAL_PLAN.md` records Argon2id as the conceptual password-hashing choice, but parameters, implementation, password verification/storage, rehash-on-policy-change, recovery workflow and production operation are not evidenced. A completed, reviewed threat model was not found. Authentication routes and some JWT, rate-limit, logging and authorization helpers exist as gated/scaffold source; they do not prove operational controls. Test source exists, but no tests were run in this audit.

CR-10 remains **OPEN / NEEDS MORE EVIDENCE / UNASSESSED**. This is a static evidence assessment, not a security certification, design approval, test result, or implementation authorization.

## 2. Evidence categories

| Category | Meaning in this report |
|---|---|
| Owner-approved conceptual policy | Recorded product/security requirement; not an implemented control. |
| Implemented source | Source file or scaffold exists; runtime/effectiveness not inferred. |
| Executed test evidence | Test executed with result; none produced during this read-only audit. |
| Runtime evidence | Effective deployed configuration/behavior; not collected. |
| Independent validation | Qualified reviewer separate from Owner; remains PENDING. |

## 3. Control-by-control assessment

| Topic | Current documented decision or evidence | Assessment | Evidence needed for acceptance |
|---|---|---|---|
| Threat model | `TECHNICAL_PLAN.md` references a pre-release threat model and lists it as planned/TBD. Phase 7D-12 reports no completed threat-model artifact; prior Security review marked relevant evidence unreviewed/unassessed. | NOT FOUND as completed, approved artifact; planning references PARTIALLY VERIFIED. | Completed threat model covering assets, actors, trust boundaries, entry points, abuse cases, mitigations, residual risk and approval; independent Security review. |
| Password policy | Revision 9 conceptual policy is Owner-approved. `TECHNICAL_PLAN.md` §/line 349 records Argon2id conceptually and says parameters/mechanism are not set. Complexity/history/lockout/storage specifics remain unresolved/TBD in Phase 7D-12. | Conceptual algorithm choice RECORDED; complete operational policy NOT VERIFIED. | Owner-approved policy decisions for parameters, verification, rehash criteria, reset/recovery interaction, logging and any unresolved requirements; specialist review. |
| Argon2id selection/use | Argon2id is the conceptual choice in the technical plan. Static search in Backend source for Argon2/bcrypt/scrypt/PBKDF2/password hash/verify found no implementation evidence; match in audit utility relates to sensitive-key redaction, not hashing. | Policy concept PARTIALLY VERIFIED; mechanism NOT FOUND in inspected source. | Approved library/parameter design; implementation and dependency evidence after authorization; stored hash format/parameter version; reviewed verification and rehash tests. No library was installed. |
| Password storage | No password persistence/repository or hash-storage path found in prior 7D-12/19 source review. Gated validators exist. | NOT FOUND in inspected implementation scope. | Data model/storage controls, exclusion from logs, access boundary, migration plan only after TD gate and authorization. |
| Password verification | `BackEnd/src/modules/auth/auth.routes.js` includes gated login validators; no safe hash verification implementation found. | Scaffold only; implementation NOT FOUND. | Verification implementation evidence and negative/edge-case test results after authorized design/implementation. |
| Rehash policy | No password rehash-on-parameter/policy change implementation or approved operational rule found. | NOT FOUND / NOT ASSESSED. | Owner-approved trigger/compatibility policy; reviewed implementation and tests after implementation authorization. |
| OTP lifecycle and registration proof | D-02/03 conceptual boundaries exist. Auth routes and OTP provider stub/gates exist; 7D-07D/12 report no challenge store, atomic expiry/attempt/one-time-use/invalidation or full registration-purpose binding implementation. D-02 requires both identifiers supplied; one verified completes registration while the other remains unverified. | Conceptual decisions RECORDED; source scaffold PARTIALLY VERIFIED; lifecycle NOT FOUND. | Purpose-bound state model, persistence/atomicity, expiry/attempt/resend/cooldown/invalidation proof, D-02-aligned contract and tests, specialist review. |
| OTP provider and D-03 | Phase 7D-06 records local OTP demo only; no real SMS/WhatsApp/email. Customer demo cooldown 30 seconds; production 60 seconds; production digit count TBD. Backend OTP source is fail-closed/stub according to prior review. | Static boundary evidence; no runtime test or provider activation. | Artifact/runtime evidence of effective mode and disclosure; no external side effects. Do not alter D-03 limits/TBD. |
| Session/JWT/revocation | JWT helper and auth middleware source exist. Prior canonical review notes optional revocation callback defaults false and no persistent store; auth routes remain gated. | Source helper PARTIALLY VERIFIED; approved operational session design and revocation NOT VERIFIED. | Approved token/session lifecycle, storage, rotation/reuse, device, expiry and revocation rules; fail-closed behavior, tests and specialist review. TD-09 remains blocked. |
| Account recovery/password reset | Reset request/confirm route validators exist but are gated; prior 7D-12 found no service/store/purpose binding/expiry/one-time invalidation operational workflow. | Scaffold PARTIALLY VERIFIED; workflow implementation NOT FOUND. | Owner-approved recovery design, identity proof, purpose binding, expiry, single use, invalidation, abuse controls, privacy-safe response, audit and escalation; tests and specialist review. |
| Rate limiting | `BackEnd/src/middlewares/rateLimiter.js` is a generic in-memory IP/path limiter per canonical review; identity/account/source OTP controls were not evidenced. | Generic helper source exists; required layered coverage NOT VERIFIED. | Approved limit policy with no invented thresholds, distributed/atomic behavior as required, abuse tests, effective runtime evidence. |
| Audit logging | `BackEnd/src/utils/audit.js` includes basic sensitive-key redaction according to prior 7D-07D/12 static review. No complete authentication event schema, reader matrix or retention enforcement found. | Partial source control; governance/effectiveness NOT VERIFIED. | Event taxonomy, allow/deny fields, access/read matrix, retention decision (TBD until Owner/privacy review), redaction tests and audit evidence. |
| Authorization matrix | Middleware/source contains role/client/Manager-read-only guards and default-deny placeholder, but prior canonical review says permission guard is not wired to an approved matrix; provisioning remains undefined. | Partial source evidence; complete matrix/provisioning NOT VERIFIED. | Owner-approved matrix and provisioning, endpoint coverage, negative tests and independent Security/Architecture review. Preserve Manager read-only. |
| Security tests | `BackEnd/src/tests/authAndRbac.test.js`, `securityReview.test.js` and other test files exist. 7D-07D/12 identify gaps in OTP lifecycle, dual-identifier D-02 contract, password reset semantics and revocation persistence. | Test sources PARTIALLY VERIFIED; execution evidence NOT ASSESSED (not run). | Authorized test plan, completed run logs, coverage tied to acceptance and findings; independent review. This phase does not run tests. |
| Independent specialist sign-off | Prior Phase 7D reports and current Owner appointment show no completed independent validation. Owner is Data Steward and internal Reviewer. | PENDING. | Security and Backend/Auth reviewers competent and different from Owner provide traceable review of completed evidence. No reviewer is claimed appointed or contacted. |

## 4. Owner decisions and D/TD consistency

D-01 through D-05 remain unchanged. D-02 registration proof and D-03 local OTP boundaries are not relaxed. D-04 scaffold preservation is not production authorization. The approved conceptual password policy and Argon2id choice do not establish hashing parameters, verification, rehash, recovery, or session controls. TD-08 and TD-09 remain **IMPLEMENTATION BLOCKED**. TD-16 remains **PROPOSED / NOT APPROVED**; TD17-01 remains **PENDING — ENVIRONMENT CONFIRMATION REQUIRED** per the available 7D-06 record.

## 5. CR-10 acceptance and next evidence

Acceptance is NOT MET for the completed threat model, operational password policy, Argon2id implementation/parameters, safe verification/storage, rehash, recovery, OTP lifecycle, revocation, layered rate limiting, audit and authorization coverage, executed security tests, and independent validation. Existing conceptual Owner decisions are retained; no new password/security policy decision is created by this audit.

Required before CR-10 reassessment: complete and approve threat model and unresolved policy; provide implementation and test evidence only after formal authorization; provide effective runtime evidence through authorized access; obtain independent Security and Backend/Auth review. No auth or security route was activated.

Cross-reference: Master Evidence Register §3–5; Remaining Blockers; Owner Gate Recommendation; CR01–CR12 Reconciliation.
