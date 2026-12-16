# Phase 7D-07C — Backend / Architecture Review Report

**Project:** OJEK ONLINE  
**Tanggal review:** 14 Desember 2026  
**Metode:** Static repository and documentation inspection only (no server, no test execution, no DB, no migration, no provider/integration activation)  
**Checklist:** ARC-01 through ARC-20  
**Review executor:** Codex static review (not an independent human Backend/Architecture specialist)  
**Outcome:** **FAIL**  
**Status implementasi:** NOT AUTHORIZED / Phase 7D NOT STARTED

## 1. Executive Summary

Review statis menemukan mismatch kontrak yang material antara scaffold auth dan batas Owner policy: registrasi menerima satu identifier (phone atau email) padahal D-02/Revision 9 mensyaratkan keduanya diberikan saat pendaftaran; validator OTP menerima rentang 4-8 digit padahal digit produksi masih TBD; dan middleware autentikasi memakai default revocation callback yang selalu `false` sehingga revocation tidak akan efektif jika middleware dipakai tanpa override eksplisit. Semua handler auth yang relevan masih gated (`501 FEATURE_GATED_TBD`) dan DB/client/integrasi eksternal tetap fail-closed/stub, tetapi mismatch kontrak dan hook revocation default tetap merupakan risiko desain yang harus diperbaiki sebelum penggunaan berikutnya.

Beberapa kontrol tidak dapat dinilai penuh karena implementasi lifecycle OTP, persistence/session store, password hash/verify nyata, recovery workflow operasional, threat model lengkap, dan provisioning/permission matrix belum ada. Hasil ini adalah temuan review statis Codex; bukan sertifikasi specialist manusia, bukan persetujuan produksi, dan tidak mengubah gate atau keputusan Owner.

## 2. Review Scope and Method

- Scope: scaffold auth/registration/OTP/session/authorization/backend integration points sesuai ARC-01..ARC-20.
- Evidence: static read of source files, tests (source only), config/env/package, integration stubs, DB client, migration/manifest gate metadata references, and authoritative docs (7D-06, Revision 9 alignment addendum, 7D-07A, 7D-07B, 7D-03/04/05, TECHNICAL_PLAN).
- Commands used: file reads, `git status --short`, file hash inventory (`Get-FileHash SHA256`), and static search (`Select-String`/`rg`) for symbol/reference presence. No code executed.
- Limitations: no runtime behavior, no test run, no server start, no DB connection, no provider call, no build. File/test presence is not runtime proof. No secret/token/password/OTP/PII values copied.

## 3. Owner Decision and Gate Boundaries

| Boundary | Status kept |
|---|---|
| D-01 | OWNER APPROVED (scaffold retained, gated/non-production only). No auth activation/production secret. |
| D-02 | OWNER APPROVED. Both phone and email required at registration; registration completes after one identifier is verified; other identifier remains unverified. Registration proof is not login OTP. Provider/integration production, OTP digit production, and additional account/source limits NOT approved/TBD. |
| D-03 | OWNER APPROVED (local demo only, no real messages; Customer demo cooldown 30s; production 60s; production OTP digit TBD). |
| D-04 | OWNER APPROVED (JWT/auth/authz scaffold gated/non-production; no operational auth, no production secret). Revocation not ready. Manager Read-Only. |
| D-05 | OWNER APPROVED as prerequisites before auth implementation. TBD values not filled. Security/Backend review required. Not implementation authorization. |
| TD-08 / TD-09 | Conceptual policy approved; IMPLEMENTATION BLOCKED. |
| TD-10 / TD-26 / TD-29 | Unchanged (Manager Read-Only authority detail incomplete; role/provisioning OPEN/TBD; granular permissions/MFA TBD). |
| TD-16 / TD-17 | Unchanged (TD-16 physical schema/DDL PROPOSED/NOT APPROVED/BLOCKED; TD-17 partial, full DB/migration gate BLOCKED; TD17-01 PENDING - ENVIRONMENT CONFIRMATION REQUIRED). |
| TD-18 / TD-19 / TD-28 | Unchanged/TBD/conditional. |
| Phase 7D | NOT STARTED - NOT AUTHORIZED. |

## 4. Repository / Backend Architecture Inventory

Static inventory (evidence by path): `BackEnd/src/app.js` (Express app, mounts health + all API routers under `config.apiPrefix`, wires requestId/logger/security/json parser, auth middleware factory, integrations/db into locals); `server.js` (listen + shutdown handlers only); `modules/auth/auth.routes.js` (registration/otp verify/resend/session login/refresh/password reset request+confirm/logout endpoints, all gated); `middlewares/authenticate.js` (Bearer JWT verify + claim checks + optional revocation callback); `middlewares/authorize.js` (role/client/manager-read-only/permission/verified-driver/idempotency guards); `utils/jwt.js` (HS256 sign/verify, secret quality checks, iss/aud/exp/nbf handling); `middlewares/rateLimiter.js` (in-memory IP+path bucket); `middlewares/gatedFeature.js` (501/422 gated handlers); `config/env.js` (strict parsing, DB_ENABLED=true rejected, provider allowlist stub/local_private only, prod requires JWT secrets); `db/databaseClient.js` (always fail-closed AppError); `integrations/*` (stubs, OTP throws 501); `middlewares/requestLogger.js`+`errorHandler.js`+`utils/audit.js` (minimal logging/redaction); `tests/authAndRbac.test.js`, `tests/securityReview.test.js` (source specs; not run). No auth persistence/repository/challenge store/password hash module found under `BackEnd/src`.

## 5. ARC-01 to ARC-20 Review Matrix

| ID | Status | Evidence (static) | Findings / risk | Recommendation | Finding |
|---|---|---|---|---|---|
| ARC-01 | PASS | `app.js` mounts security/requestId/logger/json parsers and all routers under `config.apiPrefix`; `auth.routes.js` returns gated handlers for all auth actions; other domain routers also use gated handlers/guards. `server.js` only listens. | No ungated auth action found. Runtime not executed. | Keep gated wiring; re-review if routes/handlers change. | - |
| ARC-02 | FAIL | `auth.routes.js` body validator requires `name`, accepts `phone` and/or `email` optional but errors only when both missing (`phone` required message when neither present), allows roles including admin/manager in validator but blocks non-customer/driver at handler with 403. D-02/Revision 9 requires both phone and email provided at registration. | Contract mismatch can leak into future implementation; current handler is gated but validator is wrong. Public signup role block exists (good) but message/validator shape inconsistent. | Require both `phone` and `email` for registration contract; keep admin/manager public signup forbidden; align error messages. | F-ARC-01 |
| ARC-03 | NOT REVIEWED | No registration-proof/challenge persistence/state-transition implementation found. Routes only validate input then gated handler. | Cannot confirm purpose binding, candidate-identifier proof-only semantics, or verified-state transition. | Design and evidence purpose-bound registration proof separate from login OTP before implementation. | F-ARC-02 |
| ARC-04 | PARTIAL | D-02/7D-06/Revision 9 policy recorded; `auth.routes.js` has no state transition logic. No evidence of per-identifier verified/unverified completion flow. | Policy is documented but not represented in scaffold behavior. | Implement/validate per-identifier state model only after TD-08 design approval; keep login OTP limited to verified/available identifier. | F-ARC-02 |
| ARC-05 | NOT REVIEWED | No OTP challenge store/lifecycle/attempt counter/expiry/one-time-use/invalidation logic in source. Only route validators and gated handlers exist. Rate limiter is generic IP/path. | OTP lifecycle controls (5 min, 5 attempts, one-time, invalidate previous, 60s prod cooldown, 5/hour/10/24h identity limits) not implementable/verifiable from static code. | Add design + persistence/atomicity proposal and tests under authorized scope; do not infer compliance. | F-ARC-03 |
| ARC-06 | FAIL | `auth.routes.js` OTP verify accepts `/^\d{4,8}$/`; no account/source limit model. D-02/D-05 keep production digit count TBD and account/source limits TBD. | Range can be mistaken as approved production contract; no separation of identity vs account/source limits. | Remove/avoid presenting 4-8 as production policy; keep digit count and extra limits TBD in contract/docs. | F-ARC-04 |
| ARC-07 | PASS | `integrations/otp/otpProvider.js` stub throws `501 INTEGRATION_NOT_ACTIVE`; `integrations/index.js` wires stub; `env.js` allows only `OTP_PROVIDER=stub`; no provider credentials/network send path found. | Stub is fail-closed. Static only. | Keep stub/inactive until TD-08/TD-18/provider decisions/gates. | - |
| ARC-08 | PARTIAL | Demo isolation is stated in docs (D-03). This review did not inspect mobile demo source hashes beyond prior security report context; no backend OTP send path exists. Build separation not evidenced. | Cannot prove deployment/build isolation from static backend-only evidence. | Confirm demo-only build isolation and local-only labels in frontend/mobile review. | F-ARC-05 |
| ARC-09 | PARTIAL | `utils/jwt.js` separates sign/verify and checks alg/secret quality/exp/nbf/iss/aud; `authenticate.js` verifies token and checks claims. No refresh/session issuance implementation; TTL config exists but policy not approved. | Token mechanism exists but not an approved token/session policy. | Keep gated; define approved token format/lifetime/refresh/claims/storage separately under TD-09. | F-ARC-06 |
| ARC-10 | FAIL | `authenticate.js` default `isSessionRevoked = async () => false` and checks revoked only after verification; `app.js` passes optional callback but no store. D-04 says revocation not ready. | If used without override/persistence, revoked sessions would not be rejected. | Require explicit revocation store/contract before any use; treat default false as unsafe for operational auth. | F-ARC-07 |
| ARC-11 | NOT REVIEWED | No session persistence/device-limit/idle-absolute timeout implementation found. `env` has access TTL only. | Cannot confirm 30-minute idle / 7-day absolute / device limits / no-auto-eviction / user-selected revocation. | Design session persistence and device policy after TD-09/16/17 decisions; do not equate JWT TTL to session policy. | F-ARC-08 |
| ARC-12 | PARTIAL | `authenticate.js` handles authentication/claims; `authorize.js` handles role/client/manager/permission/verified-driver guards. Routes compose them. But permission model is default-deny placeholder requiring approvedPermissions set and token permissions; no real policy matrix. | Separation exists structurally; policy completeness/coverage not proven. | Maintain separation; add endpoint coverage matrix and approved permission model when TD-29 decided. | F-ARC-09 |
| ARC-13 | PARTIAL | `manager.routes.js` enforces client+role+managerReadOnly and blocks export 403; `admin.routes.js` uses permission guards default-deny; `auth.routes.js` blocks admin/manager public signup. No provisioning workflow. | Manager read-only boundary is present. Admin/Manager provisioning/authority remain unresolved (TD-10/26/29). | Keep Manager GET/HEAD only; do not add provisioning assumptions; define authority matrix under gate. | F-ARC-09 |
| ARC-14 | PARTIAL | `rateLimiter.js` is generic in-memory IP+path limiter with bucket cap; used on auth routes. No identity/account/source distinction or OTP policy enforcement. | Not sufficient for approved OTP limits or distributed abuse control. | Design layered limits (identity/account/source/IP) separately; no new thresholds without Owner approval. | F-ARC-10 |
| ARC-15 | PARTIAL | `requestLogger.js` logs method/path/status/requestId/actorRole/duration only; `errorHandler.js` hides internals and logs only error name; `audit.js` redacts sensitive keys recursively. No auth event taxonomy/reader matrix/retention implementation. | Basic minimization present; audit/logging governance incomplete (TD-19/29). | Define event schema, redaction tests, access control, and retention by category before operational use. | F-ARC-11 |
| ARC-16 | PASS | `db/databaseClient.js` always throws `501 DATABASE_NOT_ACTIVE` / `MIGRATION_TOOL_NOT_CONFIGURED`; `env.js` rejects `DB_ENABLED=true`. `rg` found no DB calls in auth routes/middlewares/jwt. | No hidden DB access path found in inspected auth path. Static only. | Keep fail-closed DB boundary until TD-16/TD-17 open. | - |
| ARC-17 | FAIL | `auth.routes.js` registration accepts phone or email (not both) and OTP code accepts 4-8 digits. Error responses are structured; no enumeration-specific message for account existence in gated handlers, but contract mismatch remains. | Contract diverges from D-02 and leaves OTP digit TBD ambiguous. | Align request contract with D-02/Revision 9; keep digit TBD; ensure non-enumerating responses in future implementations. | F-ARC-01/F-ARC-04 |
| ARC-18 | PARTIAL | `authAndRbac.test.js` covers admin/manager signup rejection, gated registration, invalid/expired/revoked token, client isolation, manager read-only/export block, admin default-deny/activity-flags disabled, unapproved driver blocks. `securityReview.test.js` covers JWT claims/signature/secret checks, missing claims/client mismatch, requestId sanitization, SQLi sortBy/document payload, rate limiter bucket cap. Tests not run. | Useful specs but no coverage for OTP lifecycle, registration proof dual-identifier-required contract, password reset flow semantics, revocation persistence, account/source limits. | Extend negative tests after authorized design; do not treat source as passing evidence. | F-ARC-12 |
| ARC-19 | PASS | `package.json` has no DB/migration/auth provider deps; scripts are start/dev/check/test only. `.env.example` has DB disabled, stub providers, empty JWT secrets/placeholders. `env.js` rejects DB enable and non-stub providers and enforces JWT secret quality in prod. `server.js` would listen but was not run. | Controls reduce accidental activation; operational discipline still required. | Do not run/start; keep secrets external; preserve stub-only allowlist. | - |
| ARC-20 | PARTIAL | Traceability exists in docs (7D-06/7D-07A/7D-07B/TECHNICAL_PLAN). Code references gates in gated handlers and constants. Some contract details diverge (registration identifiers, OTP digits, revocation default). | Traceability present but not fully consistent in scaffold contract. | Reconcile scaffold contract to D-02/D-05 before next use; keep gate IDs explicit. | F-ARC-01/F-ARC-04/F-ARC-07 |


## 6. Reconciliation of F-SEC-01 through F-SEC-08

| Security finding | Recheck result | Evidence | Disposition |
|---|---|---|---|
| F-SEC-01 | CONFIRMED (contract mismatch) but policy wording must be precise | `auth.routes.js` lines 30-38 require only one of phone/email; line 72 gates registration. 7D-06 D-02 states both phone and email must be provided at registration; registration completes after one verified and other remains unverified. Revision 9/addendum same boundary. | Keep OPEN. This is a validator/contract mismatch with D-02. Do NOT restate as "both contacts must already be verified at registration"; D-02 requires both provided and allows completion after one verified. Severity: Medium. |
| F-SEC-02 | CONFIRMED | `auth.routes.js` lines 87-89 accept 4-8 digits. D-02/D-05/7D-06 keep production OTP digit count TBD. | Keep OPEN. 4-8 range must not be treated as production decision. Severity: Medium. |
| F-SEC-03 | CONFIRMED | `rateLimiter.js` is in-memory IP+path only; no identity/account/source OTP controls. Auth routes use same generic limiter. | Keep OPEN. Severity: Medium. |
| F-SEC-04 | CONFIRMED (design risk; gated) | `authenticate.js` default `isSessionRevoked = async () => false` (line 7) and enforces callback result (107-117). `app.js` passes optional callback; no persistence implementation. | Keep OPEN. Conditional High if used without override/persistence; currently non-operational/gated. |
| F-SEC-05 | CONFIRMED | `requestLogger.js` minimal fields; `errorHandler.js` logs error name only; `audit.js` redacts sensitive keys but no auth event model/reader matrix/retention implementation. TD-19/TD-29 open. | Keep OPEN. Severity: Medium. |
| F-SEC-06 | PARTIALLY RECHECKED / UNRESOLVED | Static backend review did not inspect mobile demo asset values; prior report withheld values and marked provenance unknown. No backend evidence contradicts caution. | Keep OPEN (UNASSESSED). Requires private data provenance check by owner/privacy/security. |
| F-SEC-07 | CONFIRMED | No threat model artifact completed, no OTP lifecycle persistence/concurrency code, no password hash/verify implementation, no recovery workflow implementation; routes are gated validators only. 7D-03 is conceptual. | Keep OPEN (UNASSESSED evidence sufficiency). |
| F-SEC-08 | CONFIRMED | Test sources exist but were not run; coverage gaps remain (OTP lifecycle, D-02 contract, revocation persistence, password reset semantics). | Keep OPEN. Severity: Medium. |

## 7. Backend / Architecture Findings

| Finding ID | ARC/SEC | Severity | Evidence | Impact | Recommendation | Status |
|---|---|---|---|---|---|---|
| F-ARC-01 | ARC-02, ARC-17, SEC-03 / F-SEC-01 | Medium | `BackEnd/src/modules/auth/auth.routes.js:30-38,58-73` accepts phone or email; blocks admin/manager public signup. D-02 requires both identifiers provided at registration and one verified to complete. | Future implementation may encode wrong contract; user/data model assumptions drift. | Change contract/validator to require both phone and email; keep role signup restriction; add negative tests. | OPEN |
| F-ARC-02 | ARC-03, ARC-04 | High (design gap) | No challenge purpose/state model or per-identifier verification transition in code; only gated endpoints. | Cannot prove registration-proof vs login OTP separation or verified-state transition required by D-02/TD-08. | Produce explicit design/schema/state machine before implementation; do not infer from routes. | OPEN |
| F-ARC-03 | ARC-05 | High (design gap) | No OTP persistence/lifecycle/attempt/one-time-use/invalidation/cooldown enforcement beyond generic rate limiter. | OTP abuse/replay/race controls unproven. | Design atomic lifecycle with persistence, per-identity limits, and tests under authorized gate. | OPEN |
| F-ARC-04 | ARC-06, ARC-17 / F-SEC-02 | Medium | `auth.routes.js:87-89` accepts 4-8 digits. Production digit count TBD. | Unapproved value may become de facto contract. | Mark as placeholder only or remove range claim; require Owner decision for production digit count. | OPEN |
| F-ARC-05 | ARC-08 | UNASSESSED | Demo isolation not fully verifiable from backend static review; mobile demo provenance previously unresolved. | Potential policy leakage if demo artifacts ship. | Verify build isolation and demo provenance in mobile/frontend/privacy review. | OPEN |
| F-ARC-06 | ARC-09 | Medium | JWT helper supports sign/verify; no approved issuance/refresh/session storage/rotation/revocation integration. | Token mechanism may be mistaken for approved auth design. | Keep non-operational; complete TD-09 design and review. | OPEN |
| F-ARC-07 | ARC-10, ARC-11 / F-SEC-04 | High (conditional) | `authenticate.js:5-8,107-117` default revocation false; no session store; optional callback wiring in `app.js`. | Revoked sessions would be accepted if middleware reused without real revocation. | Require explicit revocation provider/store and fail-closed behavior for production use. | OPEN |
| F-ARC-08 | ARC-11 | High (design gap) | No session persistence/device limit/idle+absolute timeout implementation. | TD-09 session policy cannot be enforced. | Design persistence, device limit, idle/absolute expiry, revocation events. | OPEN |
| F-ARC-09 | ARC-12, ARC-13 | Medium | Default-deny permission guard requires approved permission set not wired; Admin/Manager provisioning undefined. Manager read-only guard exists. | Authorization coverage/policy may be incomplete or inconsistent when expanded. | Define permission matrix/provisioning under TD-10/26/29; add endpoint coverage tests. | OPEN |
| F-ARC-10 | ARC-14 / F-SEC-03 | Medium | `rateLimiter.js` in-memory IP+path only. | Insufficient for OTP identity/account/source policy and distributed deployment. | Add policy-specific limiter design; keep thresholds Owner-approved. | OPEN |
| F-ARC-11 | ARC-15 / F-SEC-05 | Medium | Logging/audit redaction basic; no auth event schema, reader controls, retention enforcement. | Audit gaps or sensitive-data leakage risk in future expansion. | Define minimum event schema, denylist tests, access/retention controls. | OPEN |
| F-ARC-12 | ARC-18 / F-SEC-08 | Medium | Tests not run; gaps for D-02 contract, OTP lifecycle, revocation persistence/reset flows. | False confidence from source presence. | Add/execute tests only with separate authorization. | OPEN |

## 8. Security and Architecture Cross-Review

- Agreed with 7D-07B: F-SEC-01/02/03/04/05/07/08 remain open; F-SEC-06 remains unresolved provenance check.
- Correction/precision: F-SEC-01 must not be phrased as "both contacts must be verified before registration"; D-02 requires both identifiers provided and registration completion after one verified, with the other remaining unverified. The code currently enforces neither-correctly by allowing one identifier.
- Additional architecture emphasis: default revocation callback (`false`) is an unsafe default for any future non-gated use; it should fail closed when revocation is required by policy.
- No security finding closed. No gate changes.

## 9. Dependency and Gate Impact

| Gate/Decision | Impact |
|---|---|
| TD-08 | Remains IMPLEMENTATION BLOCKED. Contract/lifecycle/policy gaps unresolved. |
| TD-09 | Remains IMPLEMENTATION BLOCKED. Revocation/session persistence/token policy unresolved. |
| TD-10/TD-26/TD-29 | Unchanged; admin/manager authority/provisioning/permission matrix unresolved. |
| TD-16/TD-17 | Unchanged/BLOCKED (TD17-01 pending). DB remains fail-closed. |
| TD-18/TD-19/TD-28 | Unchanged. Notification provider, retention/privacy, location scope remain constrained. |
| Phase 7D | NOT STARTED - NOT AUTHORIZED. |

## 10. Unresolved Questions / TBD

- Production OTP digit count (TBD).
- Additional account/source OTP limits (TBD; no new numbers).
- Registration proof challenge purpose binding and per-identifier verified-state model (design TBD).
- OTP lifecycle persistence/atomicity/concurrency behavior.
- Password hashing/verification/history/reset/recovery operational workflow.
- Token format/lifetime/refresh/cookie-vs-header strategy; session storage and revocation event coverage.
- Admin/Manager provisioning and granular permission matrix.
- Audit event schema, reader authority, retention by category.
- Mobile demo build isolation and demo data provenance (private verification).

## 11. Recommendations and Required Specialist Reviews

1. Fix contract mismatches in a separately authorized code-change phase: require both phone+email for registration; remove/avoid 4-8 digit production implication.
2. Design fail-closed session revocation/persistence before any auth use; do not rely on default false callback.
3. Produce TD-08/TD-09 implementation designs (challenge lifecycle, identity proof, password handling, session/device, recovery, rate controls) before coding.
4. Keep DB/integrations fail-closed and gated; no provider/DB activation.
5. Required human reviews before next use: Security specialist, Backend/Architecture specialist, plus Privacy/Legal and Product/Operations for recovery/retention/demo provenance as applicable.

## 12. Review Outcome

**FAIL (static review).** Rationale: contract mismatches with D-02/TBD boundaries and unsafe revocation default, plus insufficient evidence for OTP/session/password/recovery controls. This is not a production certification and not an authorization to implement.

## 13. Source Evidence Register

- Worktree status before review: 182 entries (`git status --short` count). Target report did not exist; target checklist existed as untracked.
- Key source hashes (SHA256): see command output captured during review for `BackEnd/src/**`, `BackEnd/package*.json`, `.env.example`, `.gitignore`; key files include `app.js` 30D014..., `auth.routes.js` 66EA19..., `authenticate.js` D2EB90A..., `jwt.js` 98ACAF..., `rateLimiter.js` 297694..., `db/databaseClient.js` 8404D7..., `otpProvider.js` DADFCF..., `authAndRbac.test.js` 4C6B33..., `securityReview.test.js` 821F20...
- Key doc hashes (SHA256): 7D-06 2BC9D6..., Rev9 alignment addendum 502A43..., 7D-07A 903340..., 7D-07B F57174..., Security checklist D19AF1..., Backend checklist D8A70B..., 7D-03 0373D3..., 7D-04 8E06EE..., 7D-05 739F10..., TECHNICAL_PLAN 2117E4...
- Tests/server/DB/provider/integration endpoints: not run.

## 14. Worktree / Change Integrity

- Intended changes only: `documentation/PHASE_7D_07C_BACKEND_ARCHITECTURE_REVIEW_REPORT.md` (new) and `documentation/PHASE_7D_07_BACKEND_ARCHITECTURE_REVIEW_CHECKLIST.md` (updated).
- No source/config/dependency/test/db/schema/migration/gate files changed.
- Existing unrelated dirty/untracked worktree entries were left untouched.

**BACKEND/ARCHITECTURE STATIC REVIEW DOCUMENTED - HUMAN SPECIALIST VALIDATION REQUIRED - IMPLEMENTATION NOT AUTHORIZED**
