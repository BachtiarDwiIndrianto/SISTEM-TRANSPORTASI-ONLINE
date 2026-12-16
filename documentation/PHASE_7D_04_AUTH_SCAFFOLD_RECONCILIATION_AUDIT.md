# Phase 7D-04 — Authentication Scaffold Reconciliation Audit

**Project:** OJEK ONLINE  
**Audit mode:** Strict read-only static review  
**Date:** 14 December 2026  
**Phase 7D status:** NOT STARTED — NOT AUTHORIZED  
**TD-08 / TD-09 implementation gates:** BLOCKED

## 1. Executive summary

Static inspection found a mix of inactive/gated backend routes, functional authentication/authorization utilities, executable tests for those utilities, and local-only Customer/Driver demo OTP flows. The OTP provider adapter and database client are fail-closed stubs; no provider call, database connection, or persistence path was activated or exercised in this audit. Authentication routes are mounted by the backend app, but their feature handlers return gated errors after validation. The bearer-token middleware and role/permission middleware contain real executable behavior if invoked; the test files can start a local HTTP server and exercise that behavior, but no tests or server were run.

Two documentation-to-scaffold mismatches require review before any future use:

1. The registration route accepts either phone or email, while Revision 9 says public registration requires both.
2. The OTP verification route accepts a 4–8 digit value, while Revision 9 does not decide digit count and the 7D-03 blueprint explicitly leaves it open.

Local front-end demo auth also exposes a fixed six-digit demo value and, for Customer, a 30-second resend value. The screens and repositories label this as local/demo with no SMS/WhatsApp delivery, but those values must not be taken as Owner-approved production OTP policy; Revision 9 sets a 60-second resend cooldown and leaves digit count open.

The evidence is insufficient to conclude that an unauthorized production activation occurred or that a policy violation was deployed. However, the executable JWT/RBAC code, mounted routes, tests, and policy mismatches warrant **OWNER REVIEW REQUIRED** before further auth-related work. This audit does not modify or certify the artifacts. Phase 7D remains NOT AUTHORIZED; TD-08/09 remain BLOCKED.

## 2. Git/worktree baseline

Before inspection, `git status --short --untracked-files=all` contained **425 entries**:

| Status | Count | Meaning for this audit |
|---|---:|---|
| ` M` | 36 | Pre-existing modified tracked files. |
| `??` | 389 | Pre-existing untracked paths. |
| Staged entries | 0 | None shown in the captured baseline. |

The five specifically named backend files, other backend auth/security utilities, and the related front-end demo-auth files were `??` (untracked), not staged or tracked. The overall worktree was already substantially changed; this audit preserves that baseline.

### Evidence of presence before Phase 7D-03

- The Phase 7D-03 blueprint’s repository evidence note records the named backend auth route, middleware, OTP stub, and tests as already present at the start of that task, before its document was created.
- The 7D-03 task’s captured pre-edit worktree snapshot also showed the Customer/Driver auth demo files as untracked before the blueprint was added. The 7D-03 report does not provide a separate creation date for each front-end file.
- These artifacts are untracked, so repository Git history does not establish their original creation date or author. The available evidence supports “present before the 7D-03 document edit,” not a more precise provenance claim.

## 3. Authority and review basis

The audit used this hierarchy:

1. Phase 7C Revision 9 Owner Decision Record.
2. Phase 7C Formal Administrative Closure and Formal Closure Verification Report.
3. Phase 7D Readiness Reassessment After 7C Closure.
4. Phase 7D-01 Identity & OTP Decision Package.
5. Phase 7D-02 Owner Decision Review.
6. Phase 7D-03 Identity & OTP Technical Design Blueprint.
7. Phase 7B Backend Foundation Report.

Revision 9 remains the authority for Owner policy. Phase 7D-01/02/03 recommendations do not change that authority. Phase 7C is administratively CLOSED/PASS; its implementation remains BLOCKED / NOT IMPLEMENTED. Phase 7D is NOT STARTED — NOT AUTHORIZED.

The inspection was static: source and documentation were read, Git status and hashes were captured. No server, application, test, database, migration, or provider was run.

## 4. Artifact inventory and classification

Classification uses the categories requested. “Potential unauthorized implementation” indicates executable functionality that needs authorization/provenance review; it is not a finding that a violation occurred.

### 4.1 Backend authentication and security artifacts

| Artifact | Git state at baseline | Purpose and observed behavior | Persistence/provider/secret path | Classification / finding |
|---|---|---|---|---|
| `BackEnd/src/modules/auth/auth.routes.js` | `??` | Defines registration, OTP verify/resend, session create/refresh, password-reset, and current-session routes. `app.js` mounts the router. Successful validation reaches `createTbdFeatureHandler` (501 gated response); current-session deletion runs `authenticate` before its gated handler. Registration validation accepts phone **or** email; Revision 9 requires both. OTP code validator accepts 4–8 digits; digit count is TBD. | No direct DB or provider call in this file. Generic in-memory route limiter is attached. | **Gated implementation scaffold.** Potential policy leakage/mismatch in pre-gate validation; Owner review required. No evidence route succeeded or was activated in a running service. |
| `BackEnd/src/middlewares/authenticate.js` | `??` | Verifies bearer JWT, role/client-type mapping, account status, `sid`, and revocation callback. If no access secret, rejects with 501; if a secret is supplied, verification can proceed. Default `isSessionRevoked` callback returns false. | Uses configured JWT access secret; no DB/session store is present in this middleware. | **Unclear — Owner review required.** Functional bearer-authentication code exists; revocation is not persistent by default. Not evidence of a running service. |
| `BackEnd/src/middlewares/authorize.js` | `??` | Implements role/client guards, Manager GET/HEAD-only guard, default-deny permission check, and Driver approval guard. | No DB access in this file. | **Unclear — Owner review required.** Functional authorization scaffold exists; granular permissions remain gated/TBD. |
| `BackEnd/src/integrations/otp/otpProvider.js` | `??` | Stub reports `active: false`, `isStub: true`, gate TD-08; `sendOtp` throws `INTEGRATION_NOT_ACTIVE` (501). | No external provider call, credentials, or network action in the inspected stub. | **Non-persistent foundation.** Consistent with provider-not-active boundary. |
| `BackEnd/src/utils/jwt.js` | `??` | Contains JWT sign and verify helpers; security tests exercise helpers statically as test code. Auth middleware uses verify. | HMAC-based helper and supplied secret; no token issuance route found in the inspected auth router. | **Gated implementation scaffold.** Functional security utility exists; token policy and session authorization remain unresolved. |
| `BackEnd/src/middlewares/gatedFeature.js` | `??` | Returns explicit inactive/gated errors for TBD features. | No persistence or external calls. | **Non-persistent foundation.** Provides fail-closed route behavior. |
| `BackEnd/src/middlewares/rateLimiter.js` | `??` | Generic in-memory rate limiter; auth routes use configured generic auth limiter. | Process-memory buckets only; not a persistent/account-wide OTP policy. | **Non-persistent foundation.** Does not implement the approved per-identity OTP limits or unresolved account/source policy as a complete design. |
| `BackEnd/src/middlewares/security.js`, `validate.js`, `utils/validators.js`, `utils/audit.js` | `??` | General request security, schema-like request validation, format validators, and audit redaction helpers. | No auth persistence/provider call found in these helpers. | **Non-persistent foundation.** Relevant controls, not an approved auth implementation. |
| `BackEnd/src/app.js` | `??` | Composes middleware and mounts auth and protected domain routers under configured API prefix. | Creates DB client and integration registry; inspected DB client is fail-closed. | **Unclear — Owner review required.** Route wiring is executable if app is run; mounting is not proof of runtime activation. |
| `BackEnd/src/server.js` | `??` | Loads configuration, creates app, and calls `listen()` when this entrypoint is invoked. | Reads configured environment; no audit action invoked it. | **Potential unauthorized implementation path.** Static launch path exists; no evidence from this audit that it was run. |
| `BackEnd/src/config/env.js`, `config/constants.js` | `??` | Loads JWT secrets and config; rejects `DB_ENABLED=true` and restricts OTP provider to stub according to the inspected Phase 7B report/config. | Reads environment values if application is run; no environment activation performed in this audit. | **Non-persistent foundation.** Secret support does not itself activate auth; configuration remains subject to gates. |
| `BackEnd/src/db/databaseClient.js` | `??` | Query, transaction, and migration methods throw inactive/runner-not-configured errors. | No driver or DB connection path in inspected implementation. | **Non-persistent foundation.** TD-16/17 remain blocking. |
| `BackEnd/src/tests/authAndRbac.test.js` | `??` | Executable tests construct an app and local HTTP server, mint synthetic JWTs, and exercise gated registration, JWT bearer checks, client separation, Manager read-only, default-deny, and Driver guard behavior. | Test-only in-memory server and generated secret; test file contains dummy/example identity values. | **Gated implementation scaffold (executable tests).** Tests exercise real middleware behavior if run. Not run in this audit. |
| `BackEnd/src/tests/securityReview.test.js` | `??` | Executable tests cover JWT signing/verification, claims, request ID, validators, and in-memory rate limiter. No OTP challenge/provider delivery tests were found in the test titles inspected. | Test-generated secret; no DB/provider path indicated by inspected test content. | **Non-persistent foundation / executable security tests.** Not run in this audit. |
| `BackEnd/package.json` | Modified at baseline | Scripts include `start`, `dev`, `check`, and `test`; `start` invokes `src/server.js`. | Existing package state was already modified at baseline. | **Unclear — Owner review required** for provenance/scope. Not changed by this audit. |

### 4.2 Front-end local/demo authentication artifacts

| Artifact | Git state at baseline | Observed behavior | Classification / finding |
|---|---|---|---|
| `FrontEnd/pelanggan/lib/features/auth/data/demo_auth_repository.dart` | `??` | Local mock validates a phone, returns fixed demo OTP `123456`, uses six digits, reports a 30-second resend cooldown, and creates an in-memory demo profile/session. Comments and UI text state there are no SMS/WhatsApp/API calls. | **Non-persistent foundation (local demo).** Not external auth; fixed digit/cooldown values are demo data, not Owner policy. If presented as the approved OTP behavior, they conflict with TBD digit count and the 60-second policy. |
| Customer auth models, `CustomerSessionController`, `CustomerSessionScope`, and `login_otp_screen.dart` | `??` | Manage local demo flow/session and demo feedback; not a backend session/token implementation. | **Non-persistent foundation.** Must remain clearly labeled as demo; no provider/backend activation evidence. |
| `FrontEnd/driver/lib/features/driver/state/driver_app_controller.dart` and `features/auth/presentation/driver_auth_screens.dart` | `??` | Local Driver demo OTP code and local verification; UI labels OTP DEMO and states no message is sent. | **Non-persistent foundation (local demo).** Same digit-count caveat; not provider delivery. |
| Customer auth/session tests and existing Driver UI tests, where present | `??` | Test sources cover demo screens/session behavior; this audit did not execute them. | **Documentation/design/test scaffold.** No result is asserted by this audit. |

### 4.3 Related design, decision, and historical artifacts

| Artifact | Git state | Relevance / status |
|---|---|---|
| `PHASE_7C_REVIEW_DECISION_RESOLUTION_REPORT.md` (Revision 9) | `??` | Authoritative conceptual policy and gate record. |
| Phase 7C closure and verification reports | `??` | Administrative closure CLOSED/PASS; implementation remains blocked. |
| Phase 7D readiness reassessment | `??` | Phase 7D NOT STARTED — NOT AUTHORIZED; gates/dependencies listed. |
| Phase 7D-01/02/03 documents | `??` | Supporting decision/design artifacts; do not approve implementation. The 7D-03 document records the backend auth artifacts as pre-existing before its edit and records the initial-verification ambiguity. |
| Phase 7B Backend Foundation Report | `??` | Defines Phase 7B as non-persistent foundation COMPLETE WITH BLOCKERS; states auth/persistence/integrations remain blocked and no OTP provider is active. It does not list the named auth route/middleware among Phase 7B source changes, so their creation phase/provenance is not established by that report. |
| `PRD_SistemTransportasiOnline.md`, `TECHNICAL_PLAN.md` | Modified at baseline | Product and technical context. Existing worktree modifications predate this audit; not edited here. |

Additional artifacts found through static repository search include the Customer and Driver demo-auth screens/controllers/tests and common backend JWT, rate-limit, audit, validation, app/server, environment, and gate-stub files listed above. No additional OTP provider implementation was found in the relevant backend path; the discovered adapter is a stub.

## 5. Findings: implementation behavior and activation risks

### F-01 — Auth router is mounted but feature actions are gated

`BackEnd/src/app.js` imports `createAuthRouter` and mounts each API router under `config.apiPrefix`. Registration, OTP verify/resend, session creation/refresh, and password-reset handlers in `auth.routes.js` end in `createTbdFeatureHandler` and are designed to return 501 inactive/gated responses after validation. This is meaningful fail-closed scaffolding, but route exposure/validation still exists if the app is run. No app was started; route behavior was not executed.

### F-02 — JWT bearer validation and authorization contain executable behavior

`authenticate.js` calls `verifyHs256Jwt` when an access secret is configured and attaches identity/role/session claims after validation. It has a default revocation callback that always returns false. `authorize.js` contains functional role, client-type, Manager read-only, Driver approval, and default-deny permission guards. These are not just documentation or inert stubs. They could participate in request authorization if app routes run, although auth issuance, session persistence/revocation storage, and granular permission approval remain incomplete/gated. **Owner review is required to determine provenance and permitted status; no violation or live activation is asserted.**

### F-03 — Request validation exposes policy values/status that are not approved

- Registration validation permits phone-only or email-only payloads, while Revision 9 requires both for public registration. The handler is later gated, but this pre-gate contract is inconsistent with Owner policy.
- OTP verification accepts 4–8 digits. Revision 9 does not set digit count; 7D-01/02 and 7D-03 preserve it as open. The scaffold must not be treated as a selected range or implementation decision.
- Auth routes use a generic configured limiter; this is not proof of the approved per-identity OTP limits (5/hour, 10/24h) or the still-open account/source controls.

These are documentation/source alignment findings, not automatic approval to edit code. Keep them for Owner/team disposition before any future activation.

### F-04 — Local demo OTP is executable but isolated from external delivery

Customer demo auth contains a fixed six-digit value and 30-second resend value; Driver demo auth contains a fixed local demo code and verifies locally. The inspected code labels these DEMO/local and states no SMS/WhatsApp message is sent. This is not evidence of backend authentication or a provider. Because Revision 9 leaves digit count open and approves a 60-second resend cooldown, demo values must be clearly scoped and never presented as production policy or acceptance criteria.

### F-05 — Persistence/provider paths are fail-closed in inspected artifacts

`otpProvider.js` advertises `active: false`, `isStub: true`, TD-08, and throws on send. `databaseClient.js` rejects query/transaction/migration operations and reports TD-16/17 inactive. Environment validation in the inspected code rejects `DB_ENABLED=true` and limits OTP provider configuration to the stub. This supports “no activation path observed in these inspected adapters,” but this audit did not run configuration or probe external services.

### F-06 — Tests exercise real scaffold behavior if run

The backend test files contain executable test code. `authAndRbac.test.js` constructs an HTTP server with a test secret and calls endpoints/middleware; `securityReview.test.js` exercises JWT helper behavior and related controls. The tests are not mere prose specifications. This audit did not run them, and test source is not evidence that production auth is active. The Phase 7B report’s historical test results are not new results from this audit.

## 6. Alignment with Owner decisions and Phase 7B

| Requirement / authority | Observed alignment | Audit conclusion |
|---|---|---|
| Revision 9: both phone and email required at public registration | Backend route accepts at least one identifier before it reaches the gate; frontend Customer demo is phone-only | **MISMATCH IN SCAFFOLD CONTRACT.** Runtime registration is gated; request validation should not be treated as policy approval. Owner/team review required before use. |
| Revision 9: each identifier retains separate verification; one verified completes registration | Demo flow verifies only a phone and does not model separate email state; backend route has no active verification logic | **NOT REPRESENTED IN DEMO.** Demo scope may explain simplification, but it is not a complete identity model. |
| Revision 9: OTP only to verified/available destination | Backend route is gated; bootstrap verification behavior remains ambiguous in 7D-03 | **OPEN POLICY AMBIGUITY.** No route resolves it. |
| Revision 9: digit count not decided | Backend regex 4–8 and local demo fixed 6-digit value | **MISMATCH IF READ AS POLICY.** Treat as scaffold/demo-only; Owner decision required before production design. |
| Revision 9: 60-second resend cooldown | Customer demo reports 30 seconds; backend handler is gated and has generic rate limiting | **DEMO DIFFERENCE / SCOPE CLARIFICATION.** Not evidence the real OTP rule was approved or active. |
| Revision 9: provider not selected/activated; same-channel fallback only | Backend OTP adapter is a stub and fails inactive; no provider selected in inspected code | **ALIGNED FOR ACTIVATION STATUS.** Provider architecture and operations remain open. |
| Revision 9: session policy; token lifetime distinct | JWT helper/middleware exist; no session persistence or issuance flow found in reviewed auth route | **PARTIAL SCAFFOLD.** Token/session mechanics remain unapproved; default revocation callback is non-persistent. |
| Revision 9: Manager Read-Only; permissions unresolved | `authorize.js` enforces Manager GET/HEAD and default-deny behavior; backend test source covers it | **CONSTRAINT REPRESENTED, NOT GATE APPROVAL.** TD-10/26/29 remain open as applicable. |
| Phase 7B: non-persistent foundation; auth and later work blocked | Report says no auth/OTP/session was opened; current worktree contains executable auth routes/middleware/test sources not listed as Phase 7B changes | **PROVENANCE GAP.** The report and current artifacts need Owner/team reconciliation; no phase attribution or unauthorized violation is concluded. |

## 7. Initial registration verification ambiguity

### Policy already approved

- Public registration requires both a phone number and email address.
- Registration completes after one of the identifiers is verified; the other remains unverified.
- Login and OTP delivery are restricted to verified and available identifiers.
- SMS, WhatsApp, and email are conceptual channels; no external provider is active.

### Ambiguity

An initial registration challenge must prove control of an identifier that is not yet verified. The recorded “OTP only to verified and available destinations” wording does not explicitly state whether it applies to all OTP purposes, including first-time identifier proof, or only authentication/recovery delivery. Applying it literally to initial proof appears circular; creating an exception without Owner authority would alter policy. The 7D-03 blueprint already identified this as OPEN POLICY CLARIFICATION.

### Options for Owner consideration — no selection made

| Option | Meaning | Benefits | Risks / consequences | TD-08 impact |
|---|---|---|---|---|
| A. Purpose-limited verification challenge | Explicitly permit a distinct registration/identifier-proof challenge to the candidate destination; that destination remains unusable for login until verification succeeds. | Makes first proof flow possible while retaining per-identifier state and login restriction. | Requires a formal distinction between proof-of-control delivery and authentication OTP; abuse/rate controls, UX, and provider eligibility must be defined. | Owner must approve purpose boundary; TD-08 remains blocked until policy and technical controls are approved. |
| B. Verified-channel-only delivery | Require some already verified contact channel for all OTP delivery. | Simple, strict interpretation of the destination rule. | New users with no verified identifier have no bootstrap path; registration completion may be impossible absent another approved proof method. | Owner must specify an alternative first-proof mechanism or accept inability to complete initial verification; TD-08 remains blocked. |
| C. Separate non-OTP proof method | Use another explicitly approved proof process for first identifier verification. | Could avoid sending OTP to an unverified destination. | No such method is in Revision 9; introduces new product, privacy, operational, and security policy. | Requires new Owner decision and specialist review; not implied by this audit. |

The Owner should clarify whether “verified destination” has a purpose-specific exception for initial proof, and how that distinction affects eligibility, challenges, rate limits, channel choice, and status. This audit makes no choice.

## 8. Owner decisions and evidence needed

1. Clarify initial identifier-proof delivery versus the verified-destination rule (TD-08; 7D-03 open issue).
2. Confirm the backend route scaffolding’s provenance and whether it is authorized to remain as a gated Phase 7B/non-persistent artifact or requires a separate disposition. This is an administrative scope decision; no file is changed here.
3. Confirm the intended status/scope of JWT verification and role/permission middleware while TD-08/09/10/29 are blocked.
4. Confirm whether Customer/Driver local demo OTP values and 30-second demo resend are acceptable strictly for demo behavior, and ensure they cannot be mistaken for approved OTP policy. No runtime edits are made.
5. Before future implementation, align registration validation with the approved requirement for both phone and email and remove any interpretation of 4–8 digits as approved. These are findings for authorized future correction, not instructions executed here.
6. Obtain specialist review of JWT/session/revocation design, rate-limit scope, log redaction, permission defaults, demo-data disclosure, and account-recovery boundaries.
7. Resolve TD-16/17 independently before any persistence; TD17-01 remains pending environment confirmation.

## 9. Gate impact

| Gate | Status preserved from authoritative records | Scaffold relationship / impact |
|---|---|---|
| TD-08 | Conceptual policy approved; implementation **BLOCKED** | Auth routes and OTP validator/stub do not open the gate. Resolve registration bootstrap and residual OTP policy; no delivery/auth implementation authorized. |
| TD-09 | Conceptual policy approved; implementation **BLOCKED** | JWT/session middleware is not approval of token/session design. Persistence, revocation, token semantics, and security review remain open. |
| TD-10 | Open/TBD | Role/authority details cannot be inferred from role middleware. |
| TD-16 | Physical schema/DDL **BLOCKED** | DB client is fail-closed; no schema or persistence authorized. |
| TD-17 | Partial approvals only; full database/migration gate **BLOCKED**; TD17-01 pending environment confirmation | No DB operation was run; partial TD17-02–08 approvals do not authorize DB activation/migration. |
| TD-19 | TBD | No retention/purge decision inferred from audit helper or demo state. |
| TD-26 | Open/TBD | Admin/Manager provisioning and role model remain open. |
| TD-29 | TBD | Default-deny middleware is a safeguard, not approval of the permission matrix/MFA. |
| Phase 7D | NOT STARTED — NOT AUTHORIZED | No coding, test execution, activation, or gate change is authorized by this audit. |

## 10. Recommendations for follow-up

1. Owner reviews the provenance and scope of the untracked authentication artifacts; retain them unchanged pending that decision.
2. Resolve the initial-registration verification ambiguity and the two scaffold contract mismatches before any route contract or behavior is approved.
3. Treat demo OTP values and cooldowns only as local demo fixtures; do not carry them into production policy by inference.
4. Have Security/Backend review the actual JWT middleware, default revocation behavior, token utility, and mounted route behavior against TD-08/09.
5. Have Product/Owner review role/provisioning and Manager/Admin authorization behavior against TD-10/26/29.
6. Preserve the fail-closed OTP and database adapters; do not enable providers or persistence.
7. Reassess implementation authorization only after required decisions/gates are closed and separate Owner authorization is recorded.

These recommendations do not authorize code edits or implementation.

## 11. Final status and evidence

**Audit result: OWNER REVIEW REQUIRED — POTENTIAL SCOPE DEVIATION / POLICY MISMATCHES FOUND; NO LIVE ACTIVATION WAS ESTABLISHED BY THIS AUDIT.** This is a statement about static evidence and unresolved provenance, not a finding of misconduct or a verified running service.

**Phase 7D:** NOT STARTED — NOT AUTHORIZED.  
**TD-08 / TD-09:** implementation gates remain BLOCKED.  
**Database, OTP provider, and migration:** no operation was performed; inspected adapters are fail-closed stubs.

### Evidence and limitations

- Git baseline: 425 entries; the named auth/backend and related demo artifacts were untracked before this report. No staging, commit, reset, checkout, or clean operation occurred.
- Presence before 7D-03 is supported by the 7D-03 task’s pre-edit worktree record and the blueprint’s repository evidence note. Original creation date/author cannot be established from untracked files or available Git history.
- SHA-256 baseline was captured before creating this report for 39 files: backend auth/security/config/test/package artifacts, related Customer/Driver demo-auth files/tests, and the cited decision/design documents. Final hashes were compared against that baseline; all 39 matched. Key artifact hashes are listed below.
- No server, test, app, database, migration, or provider was run. Consequently this report does not certify runtime process state or test outcomes.

| Key artifact | SHA-256 at audit baseline and final verification |
|---|---|
| `BackEnd/src/modules/auth/auth.routes.js` | `66EA19DE4428713F3571B0ABB260A3B866D363D4BF5A1AA0ABE8E2778BB14088` |
| `BackEnd/src/middlewares/authenticate.js` | `D2EB90AA1A154723502AFFF178A7BCCD0375A8C8066F484A43FC89147541C58C` |
| `BackEnd/src/middlewares/authorize.js` | `DFDFA48A8E95DFCC7627B4F8DC10031369EA558CC9D1E72DC9C21F1768848139` |
| `BackEnd/src/integrations/otp/otpProvider.js` | `DADFCF9B6A9A8DA440B18CCD7728EF64F4EB225FBF6FF3953CD0667E875238EA` |
| `BackEnd/src/tests/authAndRbac.test.js` | `4C6B33C5A7B796B8C8A3CDBA80D3E9A1128AECC1B5D87C6556E2B9E735A5F994` |
| `BackEnd/src/tests/securityReview.test.js` | `821F200768C4B09666B7A0924F08B3FFB31892B5EB080FBE59C3626D639FABB3` |
| `FrontEnd/pelanggan/lib/features/auth/data/demo_auth_repository.dart` | `EC697EB962926518F107B52926086DFDDD01986732A26C9E8DC47A296B71795B` |
| `FrontEnd/driver/lib/features/driver/state/driver_app_controller.dart` | `D9FBDEB1487A2593B32156D91DE07556090EDAE147B547560870B064263CB0E5` |

## 12. Worktree verification

After the audit report was created, `git status --short --untracked-files=all` was captured again. Expected delta: one added path, this report. All other paths and status codes were compared against the initial 425-entry snapshot. No source, test, configuration, dependency, package, database, schema, migration, or gate file changed during the audit. Pre-existing modified/untracked files were preserved.

The audit report is the only file created by this task. No test code was run, and no implementation or provider/database operation occurred.
