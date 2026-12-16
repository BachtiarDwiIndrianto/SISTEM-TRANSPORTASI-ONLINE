# Phase 7D Group B — CR-10 Security and Authentication Assessment

**Project:** OJEK ONLINE  
**Assessment date:** 2026-12-15  
**Mode:** Read-only static security audit  
**Canonical status:** CR-10 OPEN / NEEDS MORE EVIDENCE / UNASSESSED  
**Technical implementation:** NOT AUTHORIZED

## 1. Executive conclusion

The reviewed material contains Owner-approved conceptual boundaries, source-level authentication scaffolding, and test source files. It does not establish a completed threat model, implemented password hashing/verification/storage/rehash, operational OTP lifecycle, password recovery workflow, persistent session/revocation controls, complete authorization policy, effective runtime behavior, executed tests, or independent specialist validation.

No password, OTP, token, secret, private key, credential, or personal identifier value was copied into this report. Source inspection used redacted output for auth-related literals. No `.env` value, database, runtime, test, build, server, or external system was accessed.

**CR-10 acceptance remains NOT MET / UNASSESSED.** The canonical finding remains OPEN. The existing F-SEC/F-ARC severity and status records are reproduced without rescoring. `SOURCE PRESENT` and `STATICALLY VERIFIED` refer only to source/document facts; no runtime or independent validation is claimed.

## 2. Sources and scope

### Documents reviewed

- `PHASE_7D_28_CR09_EVIDENCE_ACQUISITION_REPORT.md`, `PHASE_7D_28_G01_G10_EVIDENCE_ASSESSMENT.md`, `PHASE_7D_28_CR09_REMAINING_EVIDENCE_REQUEST_REGISTER.md`, and `PHASE_7D_28_COMPLETION_VERIFICATION_REPORT.md` for secret/data handling and gate boundaries.
- `PHASE_7D_CONSOLIDATED_CR01_CR12_RECONCILIATION.md` and `PHASE_7D_07D_CROSS_REVIEW_FINDINGS_RECONCILIATION.md` for canonical CR status, F-SEC-01..08, F-ARC-01..12, severity and D/TD relationships.
- `PHASE_7D_07B_SECURITY_REVIEW_REPORT.md` and `PHASE_7D_07C_BACKEND_ARCHITECTURE_REVIEW_REPORT.md` for underlying static findings and limitations.
- `PHASE_7D_06_OWNER_DECISION_RECORD_AND_CONSISTENCY_AUDIT.md` for D-01..D-05; `PHASE_7D_27_OWNER_DECISION_RECORD.md` for OQ26-01 criteria ratification boundaries.
- `SYNTHETIC_DATA_POLICY_DRAFT.md` and `PHASE_7D_18_OWNER_APPROVAL_RECORD.md` for the approved policy boundary. Policy approval does not authorize implementation or independently validate controls.
- `PHASE_7D_CONSOLIDATED_CR10_SECURITY_ASSESSMENT.md` and `PHASE_7D_12_CR09_CR10_COMBINED_EVIDENCE_INVESTIGATION.md` as prior CR-10 baseline assessments.

### Source paths inspected

Backend source was statically inspected at the relevant auth/control paths:

- `BackEnd/src/modules/auth/auth.routes.js` (validators and gated handlers; see lines 11–200).
- `BackEnd/src/middlewares/authenticate.js` (JWT verification and revocation callback; lines 5–127).
- `BackEnd/src/middlewares/authorize.js` (role/client/Manager read-only/permission guards; lines 4–90).
- `BackEnd/src/middlewares/rateLimiter.js` (in-memory request bucket keyed by source/path; lines 3–51).
- `BackEnd/src/utils/jwt.js` (sign/verify helper; lines 3–185), `BackEnd/src/integrations/otp/otpProvider.js` (inactive stub; lines 3–24), and `BackEnd/src/config/env.js` (environment parsing/allowlists; values not read).
- `BackEnd/src/utils/audit.js`, `BackEnd/src/middlewares/requestLogger.js`, `BackEnd/src/middlewares/errorHandler.js`, `BackEnd/src/middlewares/gatedFeature.js`, `BackEnd/src/app.js`, and `BackEnd/src/server.js`.
- `BackEnd/src/modules/admin/admin.routes.js` and `BackEnd/src/modules/manager/manager.routes.js` for public signup, gated Admin routes, Manager read-only guard and report routes.
- `BackEnd/src/tests/authAndRbac.test.js`, `BackEnd/src/tests/securityReview.test.js`, and `BackEnd/src/tests/dbGates.test.js` were inspected as test source only; none was run.

Frontend auth-related source paths reviewed with string literals redacted:

- Customer: `FrontEnd/pelanggan/lib/features/auth/data/demo_auth_repository.dart`, `.../models/demo_auth_models.dart`, `.../presentation/login_otp_screen.dart`, `FrontEnd/pelanggan/lib/core/state/customer_session_controller.dart`, and session/auth test paths.
- Driver: `FrontEnd/driver/lib/features/auth/presentation/driver_auth_screens.dart` and `FrontEnd/driver/lib/features/driver/state/driver_app_controller.dart`.
- Admin/Manager: `FrontEnd/Admin/src/pages/AdminLoginPage.jsx` and `FrontEnd/Manager/src/pages/ManagerLoginPage.jsx`.

No source values that may be credentials, OTPs, contact identifiers, tokens, or secrets are reproduced. `.env` files and secret stores were not opened. No dedicated completed threat-model artifact was found in the reviewed document set or threat-model filename search; `TECHNICAL_PLAN.md` contains a planned/TBD reference.

## 3. Evidence classification

| Label | Meaning here |
|---|---|
| SOURCE PRESENT | File/module/test source exists. This does not establish that a path is enabled or effective. |
| STATICALLY VERIFIED | A property was checked from source or a document in this workspace. It is not runtime validation. |
| RUNTIME VERIFIED | Effective runtime state/behavior was inspected with authorization. None in this audit. |
| INDEPENDENTLY VALIDATED | Competent reviewer independent from the Owner assessed evidence. None in this audit. |
| NOT FOUND IN INSPECTED SCOPE | No matching artifact/control was found within the named source/document search scope. Not a system-wide absence claim. |
| NOT ASSESSED | Required evidence or review method was unavailable or not performed. |
| BLOCKED — AUTHORIZATION REQUIRED | Evidence needs privileged source, environment, data, or reviewer authorization not available here. |

Evidence state and acceptance state are separate. A route validator, helper, policy clause, or test file is not proof of end-to-end enforcement.

## 4. Control assessment

### A. Threat model

- **Evidence:** `TECHNICAL_PLAN.md` references a pre-release threat model as planned/TBD. Prior Phase 7D-12/07B records found no completed, reviewed threat-model artifact. No dedicated file was found in the inspected documentation scope.
- **Evidence class:** Planning reference PARTIALLY VERIFIED; completed threat model NOT FOUND IN INSPECTED SCOPE.
- **Assessment:** No completed artifact was available documenting assets, actors, trust boundaries, entry points, abuse cases, mitigations, residual risk and approval together. No threat model is inferred from findings or a technical plan.
- **Acceptance:** NOT MET / NOT ASSESSED.
- **Required:** Completed threat model and residual-risk register, review scope/limitations, and independent Security review.

### B. Password security

- **Policy:** `TECHNICAL_PLAN.md` §15 (lines 348–352) records Argon2id as a conceptual Owner choice, while parameters and production mechanism remain unset. It describes conceptual password/session/recovery policy; session store, lockout implementation and password history remain OPEN/TBD. This is not proof of an approved complete operational password policy.
- **Hashing/verification/storage:** `auth.routes.js` includes optional password-field validation for gated registration/login/reset validators and a new-password length validator. No hash/verify/storage service was identified in the inspected `BackEnd/src` paths. Prior static source/dependency search found no Argon2id, bcrypt, scrypt or PBKDF2 implementation/dependency. No actual password was read.
- **Rehash policy:** No approved rehash trigger/parameter migration policy or implementation was found in the inspected evidence.
- **Logging:** `audit.js` includes redaction handling for sensitive key categories, but this does not constitute password hashing or safe persistence.
- **Evidence class:** Conceptual Argon2id selection STATICALLY VERIFIED; validator source PRESENT; hash/verify/storage/rehash implementation NOT FOUND IN INSPECTED SCOPE.
- **Acceptance:** NOT MET / UNASSESSED.
- **Required:** Owner-approved complete password policy and specialist-reviewed algorithm/parameter design; after separate implementation authorization, dependency/implementation evidence, storage format, verification and rehash behavior, and authorized test results.

### C. OTP and registration verification

- **Owner boundaries:** D-02 requires both phone and email to be supplied for registration; registration may complete after one identifier is verified, leaving the other unverified. Registration proof is distinct from login OTP. D-03 restricts OTP to local demo, no real SMS/WhatsApp/email, Customer demo cooldown 30 seconds, production cooldown 60 seconds, and production OTP digit count TBD.
- **Source evidence:** `auth.routes.js` applies a shared generic auth limiter and uses gated handlers for registration, OTP send/verify/resend and related routes. Its registration validator permits the one-identifier contract described in F-SEC-01/F-ARC-01, conflicting with D-02. The verify validator accepts a 4–8 digit syntactic range; this is not an approved production digit decision. `otpProvider.js` is a fail-closed inactive stub. Customer and Driver frontend auth use local demo repositories/controllers; their demo literals are redacted here.
- **Lifecycle:** No persisted challenge model/store, explicit purpose binding, expiry, attempt counter, atomic single-use consumption, invalidation, resend state, or registration-vs-login proof state machine was found in the inspected source. The generic limiter is not an OTP lifecycle control.
- **Evidence class:** SOURCE PRESENT / STATICALLY VERIFIED for gated validators and stub boundaries; lifecycle enforcement NOT FOUND IN INSPECTED SCOPE; no runtime behavior verified.
- **Acceptance:** NOT MET / UNASSESSED.
- **Required:** D-02-aligned purpose/state design; Owner decisions for production digit count and any new limits; authorized persistence/atomicity design and later test evidence; Security/Backend review. Do not infer expired, one-time or invalidation controls from route presence.

### D. Password recovery

- **Source evidence:** `auth.routes.js` has gated reset-request and reset-confirm validators, including identity/challenge/new-password input checks. No recovery service/store, token purpose binding, expiry, single-use/invalidation, post-reset session revocation, or operational escalation workflow was found in the inspected scope. Driver reset UI is informational; no recovery workflow was verified there.
- **Account enumeration:** `TECHNICAL_PLAN.md` describes a generic reset-request response conceptually. The gated route does not prove production account-enumeration protection or consistent runtime behavior.
- **Evidence class:** Reset validators SOURCE PRESENT; actual workflow NOT FOUND IN INSPECTED SCOPE; runtime and tests NOT ASSESSED.
- **Acceptance:** NOT MET / NOT ASSESSED.
- **Required:** Approved recovery threat/control design, purpose-bound expiring single-use challenge, invalidation and session policy, enumeration-safe response, proof/authority/escalation/privacy controls, audit event model, and reviewed tests after authorization.

### E. JWT and session

- **JWT helper:** `jwt.js` contains sign/verify helpers with a fixed HS256 format and validation of signature and standard claims; secret-quality checks are present in source. This verifies source logic only, not key custody, production configuration, issuance policy or secure deployment.
- **Token/session policy:** `TECHNICAL_PLAN.md` labels the access/refresh sketch Proposed and leaves token format, lifetime, storage and rotation OPEN/TBD. `auth.routes.js` contains gated issuance/refresh validators; no production issuance/refresh workflow or persisted session/device registry was found.
- **Revocation:** `authenticate.js` accepts an injectable `isSessionRevoked` callback defaulting to `false`; `app.js` passes an optional callback. No persistent revocation store was found in the inspected scope. This remains the recorded conditional high-risk design finding, not a proven runtime exploit; current gates keep routes non-operational.
- **Logout/timeout/device:** Frontend local demo sessions clear local state. No server-side revocation persistence, refresh rotation, device tracking, idle/absolute timeout enforcement or logout revocation evidence was found.
- **Evidence class:** JWT helper and middleware SOURCE PRESENT / STATICALLY VERIFIED; session effectiveness NOT ASSESSED; no RUNTIME VERIFIED result.
- **Acceptance:** NOT MET / UNASSESSED.
- **Required:** Approved token/session design, persistent and fail-closed revocation contract, session/device/timeout/refresh policy, secure storage, and specialist-reviewed test/runtime evidence after authorization.

### F. Authorization and provisioning

- **Separation:** `authenticate.js` establishes authenticated claims; `authorize.js` separately defines client, role, Manager read-only, permission and Driver-verification guards. This is structural source evidence, not complete authorization coverage.
- **Admin/Manager:** Admin routes compose auth/client/role guards and default-deny permission placeholders; no approved permission matrix or provisioning workflow was found. Admin UI is a local simulated form, not a verified operational authentication client. Manager routes apply role/client and read-only guards; Manager login page states it is not a login/session flow. D-04 preserves Manager read-only.
- **Evidence class:** SOURCE PRESENT / STATICALLY VERIFIED for guard composition and Manager method boundary; provisioning/matrix/effective enforcement NOT VERIFIED.
- **Acceptance:** NOT MET / NOT ASSESSED.
- **Required:** Owner-approved permission matrix and provisioning process, endpoint coverage, default-deny review, and authorized negative/runtime evidence. Preserve Manager read-only.

### G. Rate limiting and abuse prevention

- **Source evidence:** `rateLimiter.js` uses in-memory buckets keyed by request IP/path; auth routes use a generic auth limiter. No per-account, per-identifier, per-challenge or OTP purpose limits were evidenced. An in-memory process-local map does not demonstrate coordinated limits across multiple processes/instances.
- **Policy boundary:** D-05 and 7D records leave additional account/source limits TBD; no numeric thresholds are set by this audit.
- **Evidence class:** Generic limiter SOURCE PRESENT / STATICALLY VERIFIED; layered abuse controls NOT FOUND IN INSPECTED SCOPE; distributed effectiveness NOT ASSESSED.
- **Acceptance:** NOT MET / NOT ASSESSED.
- **Required:** Owner-approved policy/thresholds where needed, account/identifier/source/IP layering, atomic/distributed storage design, lockout/recovery interaction and abuse test evidence. No new thresholds are recommended here.

### H. Audit logging

- **Source evidence:** `requestLogger.js` records limited request metadata; `errorHandler.js` avoids logging message/stack content; `audit.js` defines a redaction/helper structure. Static path search found no auth production caller of `buildAuditEntry`; matches were the utility itself and a DB-gate test.
- **Missing:** Authentication event schema, login/OTP/recovery/revocation call evidence, reader/access matrix, durable append-only storage and retention enforcement are not established. TD-19/TD-29 and retention decisions remain separate gates/TBDs.
- **Evidence class:** Redaction/logging helpers SOURCE PRESENT / STATICALLY VERIFIED; actual auth event use NOT FOUND IN INSPECTED SCOPE; durable/runtime behavior NOT ASSESSED.
- **Acceptance:** NOT MET / NOT ASSESSED.
- **Required:** Approved event taxonomy and allowlist, verified call sites, redaction/access tests, reader authorization, durable storage and Owner-approved retention, with independent Security/Privacy review.

### I. Testing

- **Test source present:** `BackEnd/src/tests/authAndRbac.test.js`, `BackEnd/src/tests/securityReview.test.js`, `BackEnd/src/tests/dbGates.test.js`, and Customer auth/session test files exist. Prior 7D-07B/07C and consolidated CR-10 assessment document selected JWT/RBAC, gate, request handling and limiter test source, plus gaps for D-02 dual-identifier contract, OTP purpose/lifecycle/atomicity, revocation persistence, password hash/verify, recovery semantics, account/source limits and auth audit call sites.
- **Execution:** No test was run in this audit. No test output, CI artifact or executed coverage report was collected. Test files are not pass evidence.
- **Evidence class:** Test source SOURCE PRESENT; executed result NOT ASSESSED; INDEPENDENTLY VALIDATED: none.
- **Acceptance:** NOT MET.
- **Required:** Authorized test specification mapped to CR-10 criteria, approved environment and separately authorized execution, result artifacts tied to source revision, and independent Security/Backend review. This phase does not authorize execution.

## 5. Finding and severity reconciliation

Severity/status below are copied from the existing Phase 7D-07D reconciliation and reports; this assessment makes no severity change.

| Finding | Baseline severity / status | CR mapping | Current Group B evidence position |
|---|---|---|---|
| F-SEC-01 | Medium / OPEN | CR-01 | Static registration validator mismatch with D-02; handler gated. |
| F-SEC-02 | Medium / OPEN | CR-02 | 4–8 digit validator conflicts with production digit TBD; handler gated. |
| F-SEC-03 | Medium / OPEN | CR-03 | Generic in-memory IP/path limiter, not identity/account/source OTP control. |
| F-SEC-04 | High, conditional on use / OPEN | CR-04 | Revocation callback defaults false; no persistence; conditional design risk, no runtime exploit claimed. |
| F-SEC-05 | Medium / OPEN | CR-08 | Basic redaction exists; auth event/access/retention model incomplete. |
| F-SEC-07 | UNASSESSED / OPEN | CR-10 primary; CR-05/CR-11 related | Threat model, password controls, OTP lifecycle and recovery evidence remain insufficient. |
| F-SEC-08 | Medium / OPEN | CR-12 | Test source exists; test execution and required security coverage absent. |
| F-ARC-02 / F-ARC-03 | High design gap / OPEN | CR-05 / CR-06 | Registration proof/state and OTP lifecycle/persistence/atomicity are not evidenced. |
| F-ARC-04 | Medium / OPEN | CR-02 | OTP validator range remains inconsistent with production TBD. |
| F-ARC-06 | Medium / OPEN | CR-07 | JWT helper exists; approved issuance/session design absent. |
| F-ARC-07 | High, conditional / OPEN | CR-04 | Revocation default/persistence gap. |
| F-ARC-08 | High design gap / OPEN | CR-07 | Session persistence/device/timeout policy not implemented/evidenced. |
| F-ARC-09 | Medium / OPEN | CR-11 | Permission policy/provisioning incomplete; Manager read-only source guard present. |
| F-ARC-10 / F-ARC-11 | Medium / OPEN | CR-03 / CR-08 | Layered rate controls and auth audit governance incomplete. |
| F-ARC-12 | Medium / OPEN | CR-12 | Test source coverage gaps; tests not run. |

F-SEC-06/F-ARC-05 are CR-09 data/build provenance findings and are not reassessed here. CR-10 canonical severity remains **UNASSESSED**; the list above preserves original severities and does not rank the finding anew.

## 6. D-01 through D-05 and gate consistency

- **D-01:** Auth scaffold remains gated/non-production; no activation or production secret. Source mounts routes but gated handlers do not equal authorization to operate them.
- **D-02:** Both phone and email must be provided; registration may complete after one is verified and the other remains unverified. Registration proof is distinct from login OTP. Current validator mismatch remains open.
- **D-03:** Local demo OTP only; no real SMS/WhatsApp/email; demo Customer cooldown 30 seconds; production cooldown 60 seconds; production digit count TBD. No change or activation.
- **D-04:** JWT/auth/authz scaffold remains gated/non-production. Revocation is not ready. Manager remains read-only.
- **D-05:** Prerequisites and required Security/Backend review do not authorize implementation; TBD values remain unchanged.

CR-09 remains OPEN / NEEDS MORE EVIDENCE / UNASSESSED. CR-10 remains OPEN / NEEDS MORE EVIDENCE / UNASSESSED. TD-08/TD-09 remain IMPLEMENTATION BLOCKED; TD-16 remains PROPOSED / NOT APPROVED; TD17-01 remains PENDING — ENVIRONMENT CONFIRMATION REQUIRED. Independent specialist validation remains PENDING. Technical implementation remains NOT AUTHORIZED.

## 7. Overall assessment and next evidence

**CR-10 evidence assessment: PARTIAL / ACCEPTANCE UNMET.** Static source confirms gated validators, an inactive OTP provider stub, a JWT helper, middleware/authorization scaffolding, a generic rate limiter, logging/redaction utilities, and test source. It does not establish secure operational authentication or complete security controls.

The remaining evidence and authorized provider roles are itemized in `PHASE_7D_GROUP_B_CR10_REMAINING_EVIDENCE_REGISTER.md`. Priorities are a completed independent threat model; Owner/security decisions for password and OTP policies; approved OTP/recovery/session/authorization designs; authorized implementation followed later by test/runtime evidence; and independent Security plus Backend/Auth validation. None of those actions is performed or authorized by this audit.

**GROUP B STATIC REVIEW COMPLETE — CR-10 OPEN / NEEDS MORE EVIDENCE / UNASSESSED — INDEPENDENT VALIDATION PENDING — IMPLEMENTATION NOT AUTHORIZED**
