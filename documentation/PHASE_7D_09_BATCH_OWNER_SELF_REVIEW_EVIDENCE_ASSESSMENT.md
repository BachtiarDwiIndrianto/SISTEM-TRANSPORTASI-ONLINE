# Phase 7D-09 — Batch Owner Self-Review Evidence Assessment (CR-02–CR-12)

**Project:** OJEK ONLINE
**Phase:** 7D-09 — Batch Owner Self-Review Evidence Assessment
**Date prepared:** 2026-12-14
**Mode:** READ-ONLY EVIDENCE REVIEW + RECOMMENDATION
**Scope:** CR-02 through CR-12 (CR-01 excluded from reassessment; already recorded in 08D)
**Authorization:** NO IMPLEMENTATION AUTHORIZATION. No gate change. No finding closure.

## 1. Executive Summary

This report consolidates static evidence for canonical findings CR-02 through CR-12 to support Owner review. It is an evidence assessment only; it does **not** record Owner decisions, does **not** fill workbook 08D result fields, and does **not** change canonical statuses.

- **Assessed:** CR-02, CR-03, CR-04, CR-05, CR-06, CR-07, CR-08, CR-09, CR-10, CR-11, CR-12 (11/11).
- **Preliminary recommendations (non-binding):** CONFIRMED: CR-02, CR-03, CR-04, CR-05, CR-06, CR-07, CR-08, CR-11, CR-12. NEEDS MORE EVIDENCE: CR-09, CR-10.
- **UNASSESSED handling:** CR-09 and CR-10 remain unresolved/UNASSESSED-risk areas; this report does not mark them assessed as safe/closed. Recommendation is NEEDS MORE EVIDENCE.
- **CR-01:** not modified; previously recorded as CONFIRMED in `documentation/PHASE_7D_08D_OWNER_LED_SELF_REVIEW_WORKBOOK.md` (Phase 7D-08F).
- **Tests/build/runtime/DB/migration/provider:** not executed.
- **Boundaries preserved:** D-01..D-05 unchanged; TD-08/TD-09 IMPLEMENTATION BLOCKED; Phase 7D NOT STARTED — NOT AUTHORIZED; no TBD values filled.

## 2. Scope and Methodology

**Method (read-only static):**
- Read workbook 08D (CR-02..CR-12 sections), 08E CR-01 consolidation, 07D reconciliation, 07B security review, 07C architecture review, 07A execution plan reference, D-01..D-05 record (7D-06), and 7D-03 technical blueprint (targeted sections).
- Inspected relevant backend source files and existing test source files by path/line reference.
- Used filename/path discovery to confirm actual files exist (including 7D-03 blueprint filename).
- No code/config/DB/schema/migration/test execution. No external integration. No destructive git operations.

**Not performed (limitations):** runtime behavior verification, test execution, DB inspection/migration, provider integration checks, demo-asset provenance verification, security pentest, independent specialist validation, legal/privacy certification.

## 3. Evidence Inventory

| Evidence | File / location | Notes |
|---|---|---|
| Owner workbook (reference only) | `documentation/PHASE_7D_08D_OWNER_LED_SELF_REVIEW_WORKBOOK.md` | CR-02..CR-12 blank review fields; CR-01 already recorded. Not modified. |
| CR-01 consolidation | `documentation/PHASE_7D_08E_CR01_OWNER_REVIEW_EVIDENCE_CONSOLIDATION.md` | Context for D-02/baseline attribution. |
| Canonical reconciliation | `documentation/PHASE_7D_07D_CROSS_REVIEW_FINDINGS_RECONCILIATION.md` | CR-02..CR-12 canonical mapping/status/severity. |
| Security review | `documentation/PHASE_7D_07B_SECURITY_REVIEW_REPORT.md` | F-SEC-02..08 evidence. |
| Architecture review | `documentation/PHASE_7D_07C_BACKEND_ARCHITECTURE_REVIEW_REPORT.md` | F-ARC-02..12 evidence. |
| Owner decisions | `documentation/PHASE_7D_06_OWNER_DECISION_RECORD_AND_CONSISTENCY_AUDIT.md` | D-01..D-05 boundaries/TBD/gates. |
| Technical blueprint | `documentation/PHASE_7D_03_IDENTITY_OTP_TECHNICAL_DESIGN_BLUEPRINT.md` | Conceptual design context; T02a staleness noted by prior reviews. |
| Auth routes | `BackEnd/src/modules/auth/auth.routes.js` | Registration/OTP/login/reset validators + gated handlers. |
| Rate limiter | `BackEnd/src/middlewares/rateLimiter.js` | Generic in-memory IP+path limiter. |
| Authenticate middleware | `BackEnd/src/middlewares/authenticate.js` | JWT checks + revocation callback default/behavior. |
| Authorize middleware | `BackEnd/src/middlewares/authorize.js` | Role/client/manager-read-only/permission guards. |
| JWT util | `BackEnd/src/utils/jwt.js` | HS256 sign/verify; claims/expiry checks; secret quality checks. |
| App wiring | `BackEnd/src/app.js` | Wires authenticate middleware without revocation store. |
| Env config | `BackEnd/src/config/env.js` | JWT secret/TTL config; DB/OTP provider gating; fail-closed defaults. |
| Constants | `BackEnd/src/config/constants.js` | Pending OTP/TBD provider/status constants. |
| Audit util | `BackEnd/src/utils/audit.js` | Sensitive-key redaction for audit details. |
| Request logger | `BackEnd/src/middlewares/requestLogger.js` | Minimal request logging. |
| Error handler | `BackEnd/src/middlewares/errorHandler.js` | Controlled error response/logging. |
| OTP provider stub | `BackEnd/src/integrations/otp/otpProvider.js` | Fail-closed stub (not implemented). |
| Integrations index | `BackEnd/src/integrations/index.js` | Wires OTP provider stub. |
| DB client/plan/manifest | `BackEnd/src/db/databaseClient.js`, `BackEnd/src/db/migrationPlan.js`, `BackEnd/src/db/schemaManifest.js` | DB fail-closed; `otp_challenges` planned in manifest/plan only. |
| Tests (source only) | `BackEnd/src/tests/authAndRbac.test.js`, `securityReview.test.js`, `contractsAndGates.test.js`, `dbGates.test.js`, `foundation.test.js`, `health.test.js`, `phase7bFoundation.test.js` | Source inspected; no execution. |
| Test config/scripts | `BackEnd/package.json` | `test` script uses `node --test --test-isolation=none`; no jest/vitest/playwright config found. |

## 4. Detailed Findings (CR-02–CR-12)

### CR-02 — OTP validator 4-8 digit range vs TBD production digit count

- **Canonical/source IDs:** CR-02 (F-SEC-02, F-ARC-04). Checklist SEC-04; ARC-06, ARC-17. Status/severity: OPEN / Medium.
- **Requirement/decision:** D-02/D-05 keep production OTP digit count TBD; implementation must not treat placeholder ranges as approved production policy (7D-06 D-02 L65/L69, D-05 L126; 07D CR-02).
- **Supporting evidence:** `BackEnd/src/modules/auth/auth.routes.js:88-91` validates `code` as `/^\d{4,8}$/` for `POST /auth/otp/verify`. Handler is gated by `createTbdFeatureHandler` for `TD-08, TD-16` (L93). OTP resend has no code field (L96-108). D-05 states values remain TBD (7D-06 L126). 7D-07B/07C recorded same mismatch/gap.
- **Contradictory/mitigating evidence:** Endpoint is gated (501) and no OTP lifecycle implementation exists in route; env forces OTP provider stub (`otpProvider.js` throws not-implemented). This limits current operational exposure but does not resolve contract ambiguity.
- **Missing evidence:** Owner-approved production OTP digit count (or explicit authorized placeholder contract); updated contract/docs/tests aligned to approved/TBD-safe rule.
- **Assessment:** Original finding is **supported** by static evidence.
- **Preliminary recommendation:** `CONFIRMED`.
- **Reasoning/limitations:** Validator currently accepts 4-8 digits while production digit count is not an approved value. Confirmation is contract-level/static only; no runtime behavior tested.
- **Corrective action / closure evidence:** Owner decision on production digit count or explicit placeholder rule; authorized contract update; aligned tests/spec; security+backend recheck evidence.

### CR-03 — Generic rate limiter does not implement identity/account/source OTP controls

- **Canonical/source IDs:** CR-03 (F-SEC-03, F-ARC-10). Checklist SEC-05; ARC-14. Status/severity: OPEN / Medium.
- **Requirement/decision:** D-05 requires policy-specific controls/limits to be evidenced by approved design; D-02/D-05 keep additional account/source limits TBD (not invented). OTP abuse controls must be distinguishable from generic transport limiting (07D/07B/07C).
- **Supporting evidence:** `BackEnd/src/middlewares/rateLimiter.js:3-52` uses in-memory `Map` keyed by `${req.ip}:${req.baseUrl}${req.path}` (L26), fixed window count, local process memory only; no identity/account/source/device/channel dimension. Applied to auth routes (`auth.routes.js:20,77,97,112,143,158,179`) as generic limiter. `env.js:189-195` exposes generic window/max only.
- **Contradictory/mitigating evidence:** Generic limiter exists (better than none) and auth endpoints are gated; bucket cap/expiry pruning reduces memory growth (L10-22, L30-33).
- **Missing evidence:** Approved layered limit model (IP + identity + account/source/channel/purpose as applicable), distributed/store strategy, failure-mode behavior, negative tests, and any Owner-approved thresholds for new limits.
- **Assessment:** Original finding is **supported**.
- **Preliminary recommendation:** `CONFIRMED`.
- **Reasoning/limitations:** Static code proves only generic IP+path in-memory limiting. It does not prove required identity/account/source OTP controls. No load/distributed/runtime test performed.
- **Corrective action / closure evidence:** Authorized design for layered limits; implementation evidence; tests for per-identity/account/source scenarios; Owner decisions for any new thresholds.

### CR-04 — Default revocation callback returns false

- **Canonical/source IDs:** CR-04 (F-SEC-04, F-ARC-07). Checklist SEC-09; ARC-10, ARC-11. Status/severity: OPEN / High (conditional on unsafe reuse).
- **Requirement/decision:** D-04 keeps auth scaffold gated/non-production; revocation not ready; no operational auth. Any future use requires explicit safe revocation design.
- **Supporting evidence:** `BackEnd/src/middlewares/authenticate.js:5-8` defines default `isSessionRevoked = async () => false`; L107-117 calls revocation check after token verification and rejects when true. `BackEnd/src/app.js:35-38` creates middleware with `{ config }` only (no revocation store/callback). `BackEnd/src/modules/auth/auth.routes.js:253-261` logout only logs audit and returns success message; no revocation persistence.
- **Contradictory/mitigating evidence:** Middleware supports injected `isSessionRevoked` and tests show revoked token is rejected when callback returns true (`authAndRbac.test.js:55-58,116-120`). D-04/gating limits intended use.
- **Missing evidence:** Persistent revocation/session store contract, fail-closed behavior for store unavailability, revocation event coverage (logout/password reset/recovery/security), and tests for real store integration.
- **Assessment:** Original finding is **supported as a conditional design/control gap**. No runtime exploit evidence was observed in this static review.
- **Preliminary recommendation:** `CONFIRMED`.
- **Reasoning/limitations:** Default false is safe only if never relied upon for revocation; current wiring provides no real revocation mechanism. This is a confirmed control gap, not proof of exploitation.
- **Corrective action / closure evidence:** Authorized fail-closed revocation design/store, wiring, event coverage, and negative tests.

### CR-05 — Registration proof purpose binding and per-identifier state model not evidenced

- **Canonical/source IDs:** CR-05 (F-ARC-02). Checklist ARC-03, ARC-04. Status/severity: OPEN / High (design gap).
- **Requirement/decision:** D-02 allows registration-proof challenge for identifier being proven (not login OTP), requires registration completion after one identifier verified and other remains unverified; baseline (Revision 9 as cited in 7D-02/7D-05) requires phone+email at registration. Purpose/state model must be evidenced before implementation.
- **Supporting evidence:** `auth.routes.js:72` ends registration at gated TBD handler; no persistence/state transition code. OTP verify/resend payloads carry only `challengeId` (+`code`) with no purpose/identifier/account binding (`L76-108`). Login/reset are separate gated endpoints (`L110-195`). 7D-03 describes conceptual model but also notes unresolved bootstrap/design items; 07C found no implementation.
- **Contradictory/mitigating evidence:** D-02 is recorded (7D-06 L55-67) and 7D-03 provides conceptual blueprint; gated handlers prevent active behavior.
- **Missing evidence:** Implemented/approved state machine for registration proof, per-identifier status fields/transitions, challenge purpose binding, linkage of proof to registration completion, and tests.
- **Assessment:** Original finding is **supported**.
- **Preliminary recommendation:** `CONFIRMED`.
- **Reasoning/limitations:** Static inspection shows no purpose binding or per-identifier state model in code. Conceptual docs exist but are not implementation evidence.
- **Corrective action / closure evidence:** Approved design/schema/state model; authorized implementation; tests proving registration-proof != login OTP and one-verified completion behavior.

### CR-06 — OTP lifecycle persistence, atomicity, and limits not implemented

- **Canonical/source IDs:** CR-06 (F-ARC-03). Checklist ARC-05. Status/severity: OPEN / High (design gap).
- **Requirement/decision:** Revision 9/D-05 require defined OTP lifecycle controls (expiry/attempts/one-time/invalidation/cooldown/limits) but production details remain partially TBD; implementation requires approved design/evidence.
- **Supporting evidence:** `auth.routes.js` OTP endpoints are payload validation + gated handlers only (`L76-108`), no store/lookup/consume/attempt/expiry logic. `BackEnd/src` has no OTP challenge store/service implementation; `otpProvider.js` is fail-closed stub. `migrationPlan.js`/`schemaManifest.js` list `otp_challenges` as planned table name only (L31/L22), not runtime lifecycle evidence. `rateLimiter.js` is generic IP+path only.
- **Contradictory/mitigating evidence:** Planned manifest/plan entries indicate intended future table; gated/fail-closed stubs reduce accidental active use.
- **Missing evidence:** Atomic challenge lifecycle design/storage, hash-at-rest handling, concurrency/idempotency behavior, resend invalidation, attempt/expiry enforcement, and negative tests.
- **Assessment:** Original finding is **supported**.
- **Preliminary recommendation:** `CONFIRMED`.
- **Reasoning/limitations:** No lifecycle implementation evidence found in backend source. Presence of planned table names is not implementation evidence.
- **Corrective action / closure evidence:** Authorized lifecycle design + implementation + tests (replay/expiry/attempt/concurrency/resend) and security review.

### CR-07 — JWT/session policy, persistence, device limits, timeouts not approved

- **Canonical/source IDs:** CR-07 (F-ARC-06, F-ARC-08). Checklist ARC-09, ARC-11. Status/severity: OPEN / Medium.
- **Requirement/decision:** D-04 keeps JWT/auth scaffold gated/non-production; no operational auth; revocation not ready. D-05 requires token/session policy to be approved before implementation.
- **Supporting evidence:** `utils/jwt.js` implements HS256 sign/verify and claim/expiry checks (L56-205) but no issuance/refresh/session store. `authenticate.js` verifies bearer token and claims (L24-158) with optional revocation callback; no session persistence/device limit/idle+absolute timeout enforcement. `env.js` has `JWT_ACCESS_TTL_SECONDS` default 900 (L62, L202-205) but no approved session policy model. `auth.routes.js` login/refresh/logout are gated (L139,154,261). No session store implementation found.
- **Contradictory/mitigating evidence:** JWT helper includes basic safety checks (alg/secret quality/exp/nbf/iss/aud options). Tests cover selected token failures/revocation callback behavior (`authAndRbac.test.js`, `securityReview.test.js`).
- **Missing evidence:** Approved token/session model (access/refresh lifetimes, rotation, storage, device binding/limits, idle+absolute timeout, revocation propagation), persistence design, and implementation/tests.
- **Assessment:** Original finding is **supported**.
- **Preliminary recommendation:** `CONFIRMED`.
- **Reasoning/limitations:** Mechanism fragments exist, but approved/evidenced session policy and enforcement are missing. Static review only.
- **Corrective action / closure evidence:** Owner-approved session/token policy; authorized design/implementation; tests for expiry/refresh/revocation/device/idle+absolute timeout.

### CR-08 — Audit/logging governance incomplete

- **Canonical/source IDs:** CR-08 (F-SEC-05, F-ARC-11). Checklist SEC-12; ARC-15. Status/severity: OPEN / Medium.
- **Requirement/decision:** D-05 requires audit/logging/privacy controls to be defined before implementation use; TD-19/TD-29 remain unresolved.
- **Supporting evidence:** `requestLogger.js:3-18` logs method/path/status/requestId/actorRole/latency only (minimal fields). `errorHandler.js:24-73` logs structured error name/code/message/path/method/requestId. `audit.js:3-43` redacts sensitive keys recursively (`password`, `token`, `otp`, `secret`, etc.) and writes console JSON. No auth event taxonomy, storage/access control, reader matrix, or retention enforcement implementation found.
- **Contradictory/mitigating evidence:** Basic minimization/redaction primitives exist; error handler avoids leaking stack trace in response.
- **Missing evidence:** Auth/security event catalog, field allow/deny policy by event, reader/access matrix, retention-by-category policy/implementation, tamper/access controls, and redaction/logging tests.
- **Assessment:** Original finding is **supported**.
- **Preliminary recommendation:** `CONFIRMED`.
- **Reasoning/limitations:** Existing code shows partial hygiene controls but not complete governance. No runtime log sink/retention environment reviewed.
- **Corrective action / closure evidence:** Approved audit/logging governance package; implementation/config evidence; tests for redaction and event coverage.

### CR-09 — Demo isolation and constant provenance unassessed

- **Canonical/source IDs:** CR-09 (F-SEC-06, F-ARC-05). Checklist SEC-13; ARC-08. Status/severity: UNASSESSED / OPEN (must remain UNASSESSED until evidence exists).
- **Requirement/decision:** D-03 allows local demo OTP simulation only (no real messages), with demo/production separation and no PII/secret leakage in logs. Provenance must be verifiable.
- **Supporting evidence:** Backend OTP integration is fail-closed stub (`BackEnd/src/integrations/otp/otpProvider.js:1-12`, throws 501; wired in `integrations/index.js:6-8`). 07B reports customer demo source contains name/contact-like constants but values withheld and provenance unknown; 07C notes build/deployment isolation not provable from backend static review. D-03 in 7D-06 confirms demo-local boundary.
- **Contradictory/mitigating evidence:** No outbound OTP provider path exists in backend; env blocks external OTP providers except stub (`env.js:150-157`). This reduces backend send risk.
- **Missing evidence:** Private provenance confirmation for demo constants, frontend/mobile build isolation proof, deployment artifact separation, and sanitized synthetic-fixture policy/evidence.
- **Assessment:** Original finding remains **unresolved**; evidence is insufficient to classify as safe or unsafe.
- **Preliminary recommendation:** `NEEDS MORE EVIDENCE`.
- **Reasoning/limitations:** Backend is fail-closed for OTP sending, but demo constant provenance/build isolation was not established. No demo asset values were copied or inspected for PII classification in this report.
- **Corrective action / closure evidence:** Private provenance review (owner/privacy/security), build/release isolation evidence, and documented synthetic-fixture policy.

### CR-10 — Threat model, password handling, and recovery workflow unassessed

- **Canonical/source IDs:** CR-10 (F-SEC-07 primary; related CR-05/CR-06/CR-11). Checklist SEC-01, SEC-06, SEC-07, SEC-11. Status/severity: UNASSESSED / OPEN (must remain UNASSESSED until evidence exists).
- **Requirement/decision:** D-05 requires threat model, password policy handling, recovery workflow, and related controls to be designed/reviewed before implementation. No implementation authorization.
- **Supporting evidence:** `BackEnd/src` contains no password hash/verify implementation (no bcrypt/argon2/scrypt/pbkdf2/passwordHash module found by static search). Auth/reset routes are gated validators only (`auth.routes.js:72,139,154,176,195`). 7D-03 contains conceptual recovery/threat-related sections but 07B notes TECHNICAL_PLAN threat model is a planned deliverable, not completed evidence; no dedicated threat-model document found by filename search in `documentation/`. 07B/07C marked SEC-01/06/07/11 not reviewed/insufficient.
- **Contradictory/mitigating evidence:** Conceptual requirements exist in 7D-03/7D-06; gated routes prevent active auth flow execution.
- **Missing evidence:** Completed threat model (assets/actors/flows/abuse cases/trust boundaries), password hashing/storage/verification/reset policy and implementation evidence, recovery workflow with authority/evidence/escalation/privacy controls, and specialist review records.
- **Assessment:** Original finding remains **unresolved**; absence of evidence is itself material but not enough to close/approve as safe.
- **Preliminary recommendation:** `NEEDS MORE EVIDENCE`.
- **Reasoning/limitations:** Static review confirms missing implementation artifacts and no completed threat-model document found, but this task cannot produce or validate the missing security designs.
- **Corrective action / closure evidence:** Threat model document + review record; approved password/recovery designs; implementation/test evidence under authorized phase.

### CR-11 — Permission matrix and provisioning incomplete

- **Canonical/source IDs:** CR-11 (F-ARC-09). Checklist ARC-12, ARC-13. Status/severity: OPEN / Medium.
- **Requirement/decision:** D-04 preserves Manager Read-Only boundary; D-05 requires permission/provisioning/matrix to be defined and reviewed. TD-10/TD-26/TD-29 unresolved.
- **Supporting evidence:** `authorize.js:55-73` enforces Manager read-only (GET/HEAD only). `authorize.js:76-101` default-deny permission model requires explicit `approvedPermissions` and matching token permissions. `admin.routes.js` applies permission guards (e.g., `MANAGE_USERS`, `MANAGE_PAYMENTS`, `MANAGE_PROMOS`) but relies on token-provided `permissions`; no provisioning/matrix source of truth found. `auth.routes.js:58-71` blocks admin/manager public signup. `manager.routes.js` enforces client/role/read-only/export block (not shown above but referenced by tests/07C).
- **Contradictory/mitigating evidence:** Default-deny posture exists; Manager read-only and export block are explicitly coded; tests cover selected RBAC cases (`authAndRbac.test.js`).
- **Missing evidence:** Approved role-permission matrix, endpoint coverage map, Admin/Manager provisioning workflow, permission issuance source, and negative tests for full role/action matrix.
- **Assessment:** Original finding is **supported**.
- **Preliminary recommendation:** `CONFIRMED`.
- **Reasoning/limitations:** Structural guards exist, but policy completeness/provisioning authority is not evidenced. No endpoint-by-endpoint coverage audit performed.
- **Corrective action / closure evidence:** Approved matrix/provisioning docs; code mapping evidence; RBAC negative-test matrix; security/backend review.

### CR-12 — Test/spec evidence gap and stale T02a

- **Canonical/source IDs:** CR-12 (F-SEC-08, F-ARC-12). Checklist SEC-14; ARC-18. Status/severity: OPEN / Medium.
- **Requirement/decision:** D-05 requires tests/specs/review evidence before implementation authorization; no claim of pass without execution.
- **Supporting evidence:** Test sources exist (`BackEnd/src/tests/*.test.js`, 7 files) and `package.json` defines `node --test --test-isolation=none`, but tests were **not executed** in this task. `authAndRbac.test.js` covers selected auth/RBAC/gated behaviors (admin/manager signup blocked L68-83, phone-only registration reaches 501 gated L85-98, token invalid/expired/revoked/client mismatch/manager read-only/admin default-deny). `securityReview.test.js` covers selected JWT validation/sanitization/rate-limiter cases. 07B/07C report missing coverage for D-02 both-identifiers-required contract, OTP lifecycle, revocation persistence/reset semantics, and note 7D-03 T02a stale after D-02.
- **Contradictory/mitigating evidence:** Existing tests provide some regression/spec coverage for current gated scaffold behaviors.
- **Missing evidence:** Updated test matrix including D-02/TBD-safe cases and negative lifecycle scenarios; authorized execution results; linkage of results to CR IDs; reconciliation of stale T02a in 7D-03 (separate authorized doc task).
- **Assessment:** Original finding is **supported**.
- **Preliminary recommendation:** `CONFIRMED`.
- **Reasoning/limitations:** Source presence is not execution evidence. This review did not run tests.
- **Corrective action / closure evidence:** Authorized test plan/execution report, updated specs, T02a reconciliation record, and mapped pass/fail evidence.

## 5. Consolidated Recommendation Matrix

| CR | Current status | Preliminary recommendation | Evidence strength | Missing evidence | Owner decision required |
|---|---|---|---|---|---|
| CR-02 | OPEN (Medium) | CONFIRMED | Medium (direct static code + policy boundary) | Approved production OTP digit count or explicit TBD-safe placeholder contract; aligned tests/docs | Decide/confirm OTP digit contract (or explicit TBD-safe handling) before implementation; do not invent value |
| CR-03 | OPEN (Medium) | CONFIRMED | Medium (direct static code) | Layered identity/account/source OTP limit design, storage/distribution model, negative tests, approved new thresholds | Approve limit model and any new thresholds (account/source/etc.) |
| CR-04 | OPEN (High, conditional on unsafe reuse) | CONFIRMED | Medium (direct code wiring + tests showing callback mechanism only) | Fail-closed revocation store/contract, event coverage, unavailable-store behavior, integration tests | Approve revocation/session invalidation model and fail-closed behavior |
| CR-05 | OPEN (High, design gap) | CONFIRMED | Medium (absence in code + D-02/7D-03 context) | Purpose-bound state model, per-identifier status transitions, linkage to registration completion, tests | Confirm implementation contract for registration proof vs login OTP and identifier state transitions |
| CR-06 | OPEN (High, design gap) | CONFIRMED | Medium (absence in code; planned manifest only) | Atomic OTP lifecycle persistence/logic, concurrency/idempotency, resend/expiry/attempt controls, tests | Approve lifecycle design boundaries under TD-08/16/17 and any TBD operational values |
| CR-07 | OPEN (Medium) | CONFIRMED | Medium (partial mechanism + missing policy/enforcement) | Approved token/session policy, persistence/device/timeout enforcement, refresh/revocation integration tests | Approve token/session policy (TTL/refresh/device/idle/absolute/revocation) |
| CR-08 | OPEN (Medium) | CONFIRMED | Medium (partial controls present, governance missing) | Auth event taxonomy, reader/access matrix, retention-by-category, redaction/coverage tests | Approve audit/logging governance, readers, and retention categories |
| CR-09 | UNASSESSED / OPEN | NEEDS MORE EVIDENCE | Low-Medium (backend fail-closed evidence; demo provenance not verifiable) | Private demo-constant provenance, build/deployment isolation proof, synthetic-fixture policy | Confirm provenance/isolation privately; decide whether remediation/documentation action needed |
| CR-10 | UNASSESSED / OPEN | NEEDS MORE EVIDENCE | Low-Medium (no impl/threat-model artifact found; conceptual docs only) | Completed threat model, password handling design/evidence, recovery workflow authority/evidence/escalation/privacy controls, specialist review | Approve threat model scope and recovery/password governance requirements |
| CR-11 | OPEN (Medium) | CONFIRMED | Medium (direct code + test coverage limits) | Approved permission matrix, Admin/Manager provisioning workflow, endpoint coverage map, negative tests | Approve permission/provisioning matrix and authority boundaries (preserve Manager Read-Only) |
| CR-12 | OPEN (Medium) | CONFIRMED | Medium (test sources exist, no execution; documented gaps) | Authorized execution evidence, updated D-02/TBD-safe test matrix, stale T02a reconciliation, CR-linked results | Approve test execution scope and require CR-linked evidence package |

## 6. Missing Evidence and Unresolved Questions

**Missing evidence (cross-cutting):**
- Runtime/test execution evidence (not run).
- Authorized/approved OTP lifecycle implementation design and storage model.
- Approved token/session policy and revocation persistence model.
- Completed threat model and security specialist review records.
- Password hashing/verification/reset/recovery implementation evidence.
- Demo constant provenance and build isolation evidence.
- Approved permission matrix and Admin/Manager provisioning workflow.
- CR-linked test execution results and 7D-03 T02a reconciliation.

**Unresolved questions (for Owner/specialists):**
- CR-02: What is the approved production OTP digit contract (or explicit TBD-safe placeholder rule)?
- CR-03: What layered limit dimensions are approved (identity/account/source/IP/channel) and what thresholds (if any) are Owner-approved?
- CR-04: What fail-closed revocation behavior/store is required before any use?
- CR-05: What exact registration-proof state machine/purpose binding satisfies D-02 + Revision 9 baseline?
- CR-06: What atomic lifecycle/concurrency rules and storage constraints apply under TD-16/TD-17?
- CR-07: What session/token lifetimes, refresh, device limits, and idle/absolute timeout policy are approved?
- CR-08: What auth events/fields are mandatory, who can read logs, and what retention applies by category?
- CR-09: Are demo constants synthetic and isolated from operational builds? (private verification)
- CR-10: What threat model scope and recovery evidence/authority/escalation/privacy controls are approved?
- CR-11: What is the complete permission/provisioning matrix for all roles?
- CR-12: What test scope/environment is authorized and how will evidence map to CR closure?

## 7. Corrective Actions and Proposed Closure Evidence

| CR | Corrective action (after authorization) | Proposed closure evidence |
|---|---|---|
| CR-02 | Align OTP digit contract with Owner-approved value or explicit TBD-safe placeholder rule; update validators/docs/tests accordingly. | Approved decision record/reference; updated contract/docs/tests; security/backend review note. |
| CR-03 | Design/implement layered rate limits (identity/account/source + IP) with approved thresholds and distributed-safe storage strategy. | Design spec; code/config evidence; negative tests; review record. |
| CR-04 | Implement fail-closed revocation contract with persistent store and defined revocation events. | Design + code + tests showing revoked/logout/reset/recovery/session-invalid cases; failure-mode tests. |
| CR-05 | Define/implement registration-proof purpose binding and per-identifier verification state transitions. | State model spec; schema/code evidence; tests for one-verified completion and other-unverified state. |
| CR-06 | Implement OTP lifecycle (issue/store/hash/expiry/attempts/one-time/invalidate/resend/cooldown) atomically. | Design/spec; code; concurrency/replay/expiry/attempt tests; audit evidence. |
| CR-07 | Define/implement approved session/token policy (refresh/rotation/device/idle/absolute/revocation). | Approved policy record; code/config; tests for token/session lifecycle and revocation. |
| CR-08 | Define audit event taxonomy, redaction rules, access control, and retention-by-category enforcement. | Governance doc; implementation/config; redaction/access/retention tests or controlled evidence. |
| CR-09 | Perform private provenance and build-isolation verification; replace/demo-isolate as needed via authorized path. | Private verification record; build artifact separation evidence; sanitized fixture policy. |
| CR-10 | Produce threat model and password/recovery designs; obtain specialist reviews. | Threat model doc; password/recovery design; review signoff; implementation/test evidence when authorized. |
| CR-11 | Finalize role-permission matrix and Admin/Manager provisioning workflow; map endpoint coverage. | Approved matrix; provisioning SOP/workflow; RBAC tests and coverage map. |
| CR-12 | Reconcile stale T02a/specs; create CR-linked test matrix; execute only when authorized. | Updated spec/matrix; execution report; CR-to-evidence mapping; rerun/review record. |

## 8. Owner Decisions Required

- Confirm CR-02 handling for production OTP digit count (decision value or explicit TBD-safe placeholder policy).
- Approve any new account/source/identity limit thresholds needed for CR-03 (no invention).
- Approve revocation/session policy and fail-closed expectations (CR-04/CR-07).
- Confirm registration-proof state model contract details consistent with Revision 9 baseline + D-02 (CR-05).
- Approve OTP lifecycle/session/audit/password/recovery governance decisions required before implementation (CR-06/CR-07/CR-08/CR-10).
- Confirm demo provenance/build isolation review ownership and acceptance criteria (CR-09).
- Approve permission matrix and Admin/Manager provisioning authority/process (CR-11).
- Approve test execution scope/environment and closure-evidence mapping (CR-12).

## 9. Security and Implementation Gate Implications

- **Phase 7D:** remains **NOT STARTED — NOT AUTHORIZED**.
- **TD-08 / TD-09:** remain **IMPLEMENTATION BLOCKED**.
- **D-01..D-05:** unchanged.
- **TBD values:** unchanged (no OTP digit/threshold/policy values invented).
- **CR-01:** unchanged (already CONFIRMED record in 08D).
- **CR-02..CR-12:** remain OPEN (CR-09/CR-10 remain UNASSESSED/OPEN in canonical register).
- This assessment creates **no implementation authorization**, no gate opening, and no finding closure.

## 10. Limitations and Verification Statement

**Limitations:**
- Static read-only review only; no runtime/test/build/DB/migration/provider execution.
- No independent human specialist validation, pentest, legal/privacy signoff, or provenance verification.
- Some evidence is absence-based (no implementation found in inspected paths) and should be rechecked if authorized implementation occurs.
- Demo constant values were not copied or classified.

**Verification statement (this task):**
- Covered all required findings: CR-02 through CR-12 (11/11).
- Source IDs mapped per 07D reconciliation for each CR.
- CR-09 and CR-10 retained as unresolved/NEEDS MORE EVIDENCE (not marked safe/closed/assessed-complete).
- Workbook 08D not modified; CR-01 not modified.
- No code/config/DB/schema/migration/tests/gates/TBD/D-01..D-05 modified.
- No tests/servers/DB/migrations/external integrations run.

**PHASE 7D-09 BATCH EVIDENCE ASSESSMENT COMPLETE — OWNER DECISIONS PENDING — FINDINGS REMAIN OPEN — IMPLEMENTATION NOT AUTHORIZED**
