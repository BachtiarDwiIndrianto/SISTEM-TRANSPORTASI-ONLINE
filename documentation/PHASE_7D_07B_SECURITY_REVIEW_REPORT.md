# Phase 7D-07B — Security Review Report

**Project:** OJEK ONLINE  
**Review date:** 14 December 2026  
**Method:** Static repository and documentation inspection only  
**Checklist:** SEC-01 through SEC-15  
**Review executor:** Codex static review; no independent human Security reviewer is recorded  
**Outcome:** **FAIL**  
**Implementation authorization:** NOT GRANTED

## 1. Executive summary

This review found two concrete policy-to-scaffold mismatches: the registration request validator accepts either phone or email although the Owner policy requires both, and the OTP verification validator accepts a 4-8 digit range while the production digit count remains undecided. The relevant handlers return gated responses, so this review does not claim those flows are operational. A separate static finding is that authentication middleware defaults session revocation to `false`; use without an explicit revocation implementation would not enforce revoked sessions.

The OTP challenge lifecycle, password verification/storage, recovery workflow, threat model, and several privacy and operational controls were not available for full assessment. The evidence is not sufficient to pass the review. `FAIL` means the inspected scaffold is not ready for subsequent use without correction and further review. It is not a production security certification and does not open any gate.

No test, server, app, database, provider, external service, or authentication endpoint was run. No secret value, OTP, token, password, credential, or contact value is reproduced in this report. The customer demo source contains name/contact-like constants; their authenticity could not be established, so the values are intentionally withheld and require private verification.

## 2. Scope, method, and limitations

The review followed SEC-01 through SEC-15 and compared static source with the current Owner record, Revision 9, the 7D-07A execution plan, the 7D-03 blueprint, and the Backend / Architecture checklist. Source code was read without execution. `rg` searches were used to locate relevant symbols and look for password hashing/verification, challenge lifecycle, logging, and test specifications.

This is a repository-level review by Codex, not independent validation by a qualified human Security specialist, penetration test, runtime test, or cryptographic certification. Static inspection cannot establish deployment state, build isolation, secret custody, production configuration, complete route behavior, actual data provenance, or runtime enforcement. Files and test cases are evidence of source content only, not proof that behavior passes.

Severity `UNASSESSED` is used where evidence is insufficient to assign a defensible impact rating. Finding status is `OPEN` unless explicitly shown otherwise; no finding is closed or accepted as risk.

## 3. Evidence inventory

### 3.1 Decision and review records

| Evidence | Artifact | SHA-256 at review snapshot |
|---|---|---|
| D01 | `documentation/PHASE_7D_06_OWNER_DECISION_RECORD_AND_CONSISTENCY_AUDIT.md` | `2BC9D6B63E086AB72C780B4D9AE2464C78B2873E3C8E57B4FA4823F21E644B5C` |
| D02 | `documentation/PHASE_7C_REVIEW_DECISION_RESOLUTION_REPORT.md` (Revision 9) | `6CE87E045D9C512113A24B067B176C7A59EDA21DA70D690201AE2455A8099B82` |
| D03 | `documentation/PHASE_7D_07A_SPECIALIST_REVIEW_EXECUTION_PLAN.md` | `903340142980ADDD3C898D49ADCF2B77FDDF80632C41B84F42261DE8E191747A` |
| D04 | `documentation/PHASE_7D_07_BACKEND_ARCHITECTURE_REVIEW_CHECKLIST.md` | `D8A70B0A264BCFAD83DC461B026B25F3CF3BE876999F63A2B1FA32ED5C34C5C6` |
| D05 | `documentation/PHASE_7D_03_IDENTITY_OTP_TECHNICAL_DESIGN_BLUEPRINT.md` | `0373D3EA5759A557CEA034BEAE6420C301180CBB6E8C0F2BE25FC2E3B6E26AE5` |
| D06 | `documentation/PHASE_7D_04_AUTH_SCAFFOLD_RECONCILIATION_AUDIT.md` | `8E06EE971A040452423B87D82D1AA35418ACBC97E81BEF263B755B909B6F7A4D` |
| D07 | `documentation/PHASE_7D_01_IDENTITY_OTP_DECISION_PACKAGE.md` | `861C662B514B19A5D06BDB6A09DC0E11520F50E0881900AAD6B2914852E3C7BA` |
| D08 | `documentation/TECHNICAL_PLAN.md` | `2117E436CAE0B5454725F58C166CDEB92F79260F609C36960034C78F34A80899` |

The Security checklist existed before this review and was updated as requested. Its pre-review SHA-256 was `B843CA83E79F946A463D24D5185524A136DBE4B98E8CC95C41B97D618081D551`; the updated hash is reported in the completion response. Revision 9, 7D-06, 7D-07A, and the Backend / Architecture checklist were not edited.

### 3.2 Static source evidence and hashes

No secret values were inspected or included. These SHA-256 values identify the source snapshots inspected; they do not certify those files.

| Evidence | File | SHA-256 |
|---|---|---|
| S01 | `BackEnd/src/modules/auth/auth.routes.js` | `66EA19DE4428713F3571B0ABB260A3B866D363D4BF5A1AA0ABE8E2778BB14088` |
| S02 | `BackEnd/src/middlewares/authenticate.js` | `D2EB90AA1A154723502AFFF178A7BCCD0375A8C8066F484A43FC89147541C58C` |
| S03 | `BackEnd/src/middlewares/authorize.js` | `DFDFA48A8E95DFCC7627B4F8DC10031369EA558CC9D1E72DC9C21F1768848139` |
| S04 | `BackEnd/src/utils/jwt.js` | `98ACAFD534F05E1C3D9B0A6BC16C672467831A16341911C3C9005FFAEB126FA6` |
| S05 | `BackEnd/src/app.js` | `30D01423603B2BD01EC9367C3C2758A0E7AD8C6E43BD44D766144A0F45E43F44` |
| S06 | `BackEnd/src/server.js` | `E78FC8005B6BBFB015F83543C84FB1FD03155F3A70D247CBC97D04F3DDB0DDAE` |
| S07 | `BackEnd/src/integrations/otp/otpProvider.js` | `DADFCF9B6A9A8DA440B18CCD7728EF64F4EB225FBF6FF3953CD0667E875238EA` |
| S08 | `BackEnd/src/config/env.js` | `B281CA724F206DD74D815EFFCDA05BF0C38B5CDE30390D4D385C40DA50B96B45` |
| S09 | `BackEnd/src/db/databaseClient.js` | `8404D72E06933030336A25092B020E40ACE8C205005993A7E8EEBC671D73DC8F` |
| S10 | `BackEnd/src/middlewares/rateLimiter.js` | `297694BD0DAF825C35686ED829E313F8026DBC85B4F64E30B7C8629B660135E2` |
| S11 | `BackEnd/src/middlewares/requestLogger.js` | `A290810996DE944CEF269BD7B8D5BF520E0B9BDA5C01B368A06E62877CA7C9D2` |
| S12 | `BackEnd/src/middlewares/errorHandler.js` | `0F8987E5D7CA5FF5836EA6085561D9AD87C2FF4E00490FAFD7F808F5E502041B` |
| S13 | `BackEnd/src/middlewares/gatedFeature.js` | `A06EBE52D58D4449739CB55896EF7A75D0E3CEFA6876F6A4C151E2F548F9898E` |
| S14 | `BackEnd/src/utils/audit.js` | `B70327859021EF72A188F587435CF123306FD44BF6DAF67E7801C6ADE3C079B6` |
| S15 | `BackEnd/src/config/constants.js` | `07E4BE700388041D5DEE1FA1B7041765D4DA3FC4B1541589419C00BAE85554FE` |
| S16 | `BackEnd/src/modules/manager/manager.routes.js` | `95E1C6B16CBA836E1EE410E8038D0B4DB8011631C66E9C2B690841BFF5001181` |
| S17 | `BackEnd/src/modules/admin/admin.routes.js` | `0185512643FA3118574C47F094A7FEB3939929F6A4567B462F1BE86AB1BAFA9C` |
| S18 | `BackEnd/src/modules/drivers/drivers.routes.js` | `C3F487E85545614F97D02FDADAFBD3E45829D5EE19A4CC6F7E102E5036A9BCC2` |
| S19 | `BackEnd/src/tests/authAndRbac.test.js` | `4C6B33C5A7B796B8C8A3CDBA80D3E9A1128AECC1B5D87C6556E2B9E735A5F994` |
| S20 | `BackEnd/src/tests/securityReview.test.js` | `821F200768C4B09666B7A0924F08B3FFB31892B5EB080FBE59C3626D639FABB3` |
| S21 | `BackEnd/src/tests/phase7bFoundation.test.js` | `7634A814BC7925E3A73B10E8CF31AB774885388C6C7AC3F4D5D579B53AC275D6` |
| S22 | `FrontEnd/pelanggan/lib/features/auth/data/demo_auth_repository.dart` | `EC697EB962926518F107B52926086DFDDD01986732A26C9E8DC47A296B71795B` |
| S23 | `FrontEnd/driver/lib/features/driver/state/driver_app_controller.dart` | `D9FBDEB1487A2593B32156D91DE07556090EDAE147B547560870B064263CB0E5` |
| S24 | `BackEnd/package.json` | `D0FA7CDB09E39304D62909F956BB88A2D6FF75EFEC55388D27166C4DB08DC543` |
| S25 | `BackEnd/.env.example` | `65F51970A2C79E64BE50BA1B96FDF99451CAA8E466C7C94C30F8B94B68D4C402` |

No secret values were read from `.env` files.

## 4. Results for SEC-01 through SEC-15

| Checklist | Status | Evidence-based result |
|---|---|---|
| SEC-01 | NOT REVIEWED | `TECHNICAL_PLAN.md` §15 requires a pre-release threat model and names threat areas, but this is a planned deliverable, not a completed threat model. Auth-specific data-flow/abuse-case assessment was not located. |
| SEC-02 | PASS | 7D-06 records D-01 through D-05 within scope, preserves gates, and states that scaffold retention is not activation or implementation approval. This is a document-boundary result only. |
| SEC-03 | FAIL | `auth.routes.js:30-37` accepts one of phone/email, while Owner policy requires both; no static evidence of challenge-purpose binding or verified-state transition exists. Registration handler is gated. |
| SEC-04 | FAIL | OTP verify/resend handlers are gated and provider is inactive, but `auth.routes.js:87-89` accepts 4-8 digits while production digit count is TBD. OTP lifecycle enforcement is not present in the inspected route. |
| SEC-05 | PARTIAL | Generic in-memory limiter keys requests by IP and path. No OTP per-identity or per-account enforcement is evidenced; additional account/source limits remain TBD. |
| SEC-06 | NOT REVIEWED | No challenge lifecycle, persistence, concurrency, or provider callback implementation was available to assess replay/race/atomic-use behavior. |
| SEC-07 | NOT REVIEWED | No password hash/verify or password-history implementation was found in `BackEnd/src`; reset handlers only validate input and then return a gated response. |
| SEC-08 | PARTIAL | JWT helper statically restricts algorithm and validates signature/time/issuer/audience, with secret-quality checks. This does not establish approved token policy, key custody, rotation, or production safety. |
| SEC-09 | PARTIAL | Revocation middleware's default callback always returns false; no persistent session store or device-limit implementation was found. It remains gated. |
| SEC-10 | PARTIAL | Role/client guards, Manager GET/HEAD-only, Driver verification guard and default-deny permission guard are present. Full endpoint coverage and policy approval were not established; no test was run. |
| SEC-11 | PARTIAL | 7D-03 §10 documents recovery principles and a conceptual flow. Evidence standards, reviewer authority, escalation and operational workflow remain absent; reset routes are gated. |
| SEC-12 | PARTIAL | Request/error logs have basic minimization and `audit.js` contains sensitive-key redaction. No authentication event model, reader matrix or retention decision was evidenced; TD-19/29 remain open. |
| SEC-13 | PARTIAL | Customer/Driver flows use local demo code and no outbound message path was found in the inspected repositories. Build/deployment isolation is unproven. Customer source contains name/contact-like constants whose synthetic status is unknown; values are withheld. |
| SEC-14 | PARTIAL | 7D-03 §13 specifies T01-T24 for OTP/session/recovery/RBAC/logging, but T02a still contains the bootstrap clarification superseded by D-02. Test source covers selected JWT/RBAC/gate behavior only. Tests were not run. |
| SEC-15 | PARTIAL | Static evidence, hashes, findings and outcome are recorded here. No independent human Security validation, runtime evidence, or finding closure is recorded. |

Detailed rationale is also recorded in the corresponding rows of `PHASE_7D_07_SECURITY_REVIEW_CHECKLIST.md`. Every review item remains subject to specialist validation; `PASS` on SEC-02 does not mean the system passed security review.

## 5. Finding register

| Finding ID | Checklist | Severity | Evidence and impact | Recommendation | Required disposition | Status |
|---|---|---|---|---|---|---|
| F-SEC-01 | SEC-03 | Medium | `auth.routes.js:30-37` accepts only one registration identifier despite the Owner requirement for both. Handler at `:72` is gated, limiting current operational impact; mismatch could persist if the gate is later changed without contract correction. | Align registration contract and validator with D-02 and document purpose-bound registration proof separately from login OTP. Re-review before use. | Backend/Architecture review; Owner only if policy interpretation is requested. | OPEN |
| F-SEC-02 | SEC-04 | Medium | `auth.routes.js:87-89` allows a 4-8 digit code range while production digit count is undecided. Verify handler remains gated; no lifecycle enforcement was found. | Do not treat the range as production policy. Resolve the contract through the authorized decision process and review lifecycle controls before implementation. | Owner for any digit decision; Security and Backend for design. | OPEN |
| F-SEC-03 | SEC-05 | Medium | `rateLimiter.js:3-51` uses in-memory buckets keyed by request IP and path. It does not establish approved per-identity OTP limits or additional account/source controls. | Design distinct identity/account/source controls and abuse handling; any new thresholds require Owner approval. | Security, Backend, Owner for new thresholds. | OPEN |
| F-SEC-04 | SEC-09 | High (conditional on use) | `authenticate.js:5-8,107` defaults revocation to always false; `app.js:35-38` supplies the optional callback without a persistence mechanism. If used operationally without an override, revoked sessions would not be rejected. Current gates prohibit that use. | Keep scaffold non-operational. Specify and review revocation persistence, device limits and event coverage before any authorized use. | Backend/Architecture and Security; gate authority separately. | OPEN |
| F-SEC-05 | SEC-12 | Medium | Logger/error handling redact some information, but no authentication event model, reader matrix or approved retention policy was evidenced. TD-19 and TD-29 remain open. | Define minimized event fields, redaction coverage, reader authority and category-specific retention before operational logging. | Security, Privacy/Legal, Owner; TD-19/29 authorities. | OPEN |
| F-SEC-06 | SEC-13 | UNASSESSED | Customer demo repository contains default name/contact-like constants (values withheld). Static evidence cannot establish whether they identify a real person or are synthetic. | Verify provenance privately; replace with clearly synthetic fixtures only through separately authorized work if needed. Do not copy the values into reports. | Data owner, Privacy and Security. | OPEN |
| F-SEC-07 | SEC-01, SEC-06, SEC-07, SEC-11 | UNASSESSED | `TECHNICAL_PLAN.md` §15 requires a future threat model; no completed auth threat/data-flow review, OTP lifecycle/concurrency implementation, password handling implementation or detailed recovery workflow was found. 7D-03 §10 is conceptual recovery design. | Provide the missing designs/evidence, then perform specialist review; do not infer controls from policy documents or test filenames. | Security, Backend, Product, Privacy/Legal and Owner as applicable. | OPEN |
| F-SEC-08 | SEC-14 | Medium | 7D-03 §13 specifies T01-T24, but T02a remains stale after D-02. Test source covers selected JWT/RBAC/gate behavior only. None were executed. | Extend the future negative-test specification and obtain separate authorization before any execution. | Security, QA, Backend; Owner/gate authority for execution scope. | OPEN |

Severity is a static risk estimate, not a risk acceptance. No finding has an assignee, due date, closure evidence, or accepted-risk approval in this review.

## 6. D-01 through D-05 consistency assessment

| Decision | Assessment |
|---|---|
| D-01 - scaffold retention | Consistent as a non-production boundary. `app.js` mounts auth routes and `server.js` contains a listener entry point; auth feature handlers return gated responses. No process was started. File presence and mounting do not equal activation approval. |
| D-02 - registration proof | Owner decision is explicit and distinct from login OTP. Static validator mismatch in F-SEC-01 remains. The 7D-03 blueprint's earlier bootstrap question is superseded by D-02, but its stale text should be reconciled in a later authorized documentation task. |
| D-03 - local demo | Fixed-code local demo and Customer 30-second demo cooldown are visible in source; no real delivery call was found in reviewed demo repositories. Production 60-second cooldown remains a separate policy. Build/deployment isolation and the provenance of Customer demo constants are not verified. |
| D-04 - JWT/middleware | Scaffold remains non-production. JWT utility contains functional sign/verify helpers; authentication middleware can verify tokens if configured. The default revocation callback is not a real revocation mechanism. No secret value was inspected or used. |
| D-05 - prerequisites | Prerequisites remain incomplete: registration contract alignment, digit count, distinct rate-limit controls, session revocation design, recovery details and required specialist review. Approval of prerequisites did not authorize code changes. |

## 7. Security risks and unresolved questions

- Where will purpose binding for registration proof be represented, and how will per-identifier verified state be enforced?
- What production OTP digit count will the Owner approve? It remains TBD.
- How will approved per-identity limits apply to registration proof, and what account/source abuse controls should be proposed? New thresholds remain unapproved.
- What persistence mechanism will support atomic OTP use, session revocation and device limits after TD-16/17 decisions?
- How will demo artifacts be excluded from operational builds, and can the Customer demo constants be confirmed synthetic without exposing them?
- What exact recovery evidence, reviewer authority, escalation, privacy/consent and retention rules will apply?
- Which threat model and negative test evidence will be accepted by the human Security reviewer?

## 8. Gate impact assessment

| Gate / status | Review impact |
|---|---|
| TD-08 | Conceptual policy approved; implementation **BLOCKED**. Review found unresolved implementation/contract issues; no gate change. |
| TD-09 | Conceptual policy approved; implementation **BLOCKED**. Session revocation/storage and password controls remain unresolved. |
| TD-10 / TD-26 / TD-29 | Unchanged per authoritative records; provisioning and granular permission/MFA remain unresolved. |
| TD-16 | Physical schema/DDL remain **BLOCKED**. |
| TD-17 | Database/migration remains gated; TD17-01 remains `PENDING - ENVIRONMENT CONFIRMATION REQUIRED`; partial approvals do not open implementation. |
| TD-18 / TD-19 / TD-28 | Unchanged; notification, retention, privacy/location decisions remain open or conditional by scope. |
| Phase 7D | **NOT STARTED - NOT AUTHORIZED**. |

This review made no gate or approval change. `FAIL` is a review outcome, not a gate operation.

## 9. Recommendations and required reviewers

1. Keep the scaffold and demo behavior within D-01/D-03 non-production boundaries; do not run the server or authenticate operational users.
2. Correct the registration validator/contract mismatch and remove the unapproved OTP digit range from any authoritative contract before future use.
3. Design identity/account/source rate controls without inventing thresholds; obtain Owner approval for any added values.
4. Design session persistence/revocation and device policy; do not rely on the default `false` revocation callback.
5. Supply a threat model, challenge lifecycle/concurrency design, password handling design, and recovery workflow.
6. Verify demo data provenance privately and document build/deployment isolation.
7. Obtain Security and Backend / Architecture specialist rechecks, plus Privacy/Legal and Product/Operations review where their domains apply.
8. Reassess findings and readiness after evidence and corrections are authorized. Submit any gate request separately to the Owner/gate authority.

No named reviewer or assignee was provided. Their appointment and all approvals remain pending.

## 10. Review outcome and limitations

**Outcome: FAIL.** The registration contract and OTP digit validator conflict with Owner-approved boundaries, and session revocation is only an injectable hook whose default does not revoke sessions. Other controls are not evidenced sufficiently for a pass. The gated responses reduce current activation exposure but do not resolve the issues.

This is a Codex static review and does not claim independent specialist certification. Human Security and Backend / Architecture reviews remain required. No finding is closed or accepted as risk. No test or runtime behavior was verified.

### Verification record

- Worktree before: 432 status entries; review report did not exist.
- Worktree after: expected one additional path, this report; the existing checklist path retains its pre-existing Git status while its content is intentionally updated.
- Source/decision hash evidence: core input hashes were captured before edits; supplemental hashes for files inspected during deeper review were captured before final verification. All unedited source/decision snapshots were compared again after the documentation changes; detailed comparison results are reported in the completion response.
- Tests, servers, database operations, providers, external integrations and authentication endpoints: **not run**.
- Source code, configuration, environment files, schema, migrations, tests, dependencies and gates: **not edited**.

**SECURITY REVIEW DOCUMENTATION PREPARED — HUMAN SPECIALIST VALIDATION MAY STILL BE REQUIRED — IMPLEMENTATION NOT AUTHORIZED**

**TD-08: IMPLEMENTATION BLOCKED. TD-09: IMPLEMENTATION BLOCKED. Phase 7D: NOT STARTED - NOT AUTHORIZED.**
