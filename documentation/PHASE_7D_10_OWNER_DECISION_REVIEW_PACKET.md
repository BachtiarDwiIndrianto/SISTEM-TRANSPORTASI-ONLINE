# Phase 7D-10 — Owner Decision Review Packet

**Project:** OJEK ONLINE  
**Phase:** 7D-10 — Owner Decision Review Packet  
**Date prepared:** 2026-12-14  
**Mode:** READ-ONLY REVIEW + OWNER DECISION PACKET PREPARATION  
**Status:** OWNER DECISIONS PENDING — PACKET PREPARED (documentation only)  
**Implementation authorization:** NOT GRANTED / NOT AUTHORIZED

## 1. Purpose

This packet consolidates evidence, 7D-09 assessments, and Codex preliminary recommendations for canonical findings **CR-01 through CR-12** so the Owner can make explicit review decisions. This document is a decision-preparation artifact only.

**Inputs reviewed (read-only):**
- `documentation/PHASE_7D_08D_OWNER_LED_SELF_REVIEW_WORKBOOK.md` (CR-01 recorded decision; CR-02..CR-12 review fields)
- `documentation/PHASE_7D_08E_CR01_OWNER_REVIEW_EVIDENCE_CONSOLIDATION.md`
- `documentation/PHASE_7D_09_BATCH_OWNER_SELF_REVIEW_EVIDENCE_ASSESSMENT.md`
- `documentation/PHASE_7D_07D_CROSS_REVIEW_FINDINGS_RECONCILIATION.md`
- `documentation/PHASE_7D_07B_SECURITY_REVIEW_REPORT.md`
- `documentation/PHASE_7D_07C_BACKEND_ARCHITECTURE_REVIEW_REPORT.md`
- `documentation/PHASE_7D_06_OWNER_DECISION_RECORD_AND_CONSISTENCY_AUDIT.md` (D-01..D-05)
- `documentation/PHASE_7D_03_IDENTITY_OTP_TECHNICAL_DESIGN_BLUEPRINT.md` (targeted context)
- Relevant static source evidence referenced by 07B/07C/07D/09 (auth routes, auth middleware, rate limiter, JWT, audit/logging, app/env/constants, OTP stub, DB plan/manifest, tests source). No runtime/test/build/DB/migration/provider execution.

## 2. Mandatory Status Separation (do not mix)

| Layer | Meaning | Rule |
|---|---|---|
| **A. Owner Review Result** | Owner's judgment on the finding (CONFIRMED / REJECTED / NEEDS MORE EVIDENCE / DEFERRED). | Must be explicitly recorded by Owner. Codex recommendation is not Owner decision. |
| **B. Canonical Finding Status** | Finding lifecycle status: **OPEN** or **CLOSED**. | All canonical findings remain **OPEN** until corrective action and closure evidence are completed and validated. Owner CONFIRMED does **not** auto-close. |
| **C. Implementation Authorization** | Permission to start implementation/change code/runtime behavior. | Not granted by this packet, not granted by Codex recommendation, and not granted by Owner CONFIRMED alone. |

**Current gate/decision boundaries (unchanged):** Phase 7D = NOT STARTED — NOT AUTHORIZED. TD-08 / TD-09 = IMPLEMENTATION BLOCKED. D-01..D-05 = UNCHANGED. TBD values = UNCHANGED (no OTP digit/threshold/policy values invented). CR-09/CR-10 = UNASSESSED / OPEN.

## 3. CR-01 Attribution Accuracy (must preserve)

- **Revision 9 baseline (as cited in 7D-02/7D-05 and summarized in 7D-06 consistency matrix):** registration requires phone number and email address to be provided.
- **D-02 (7D-06, Owner-approved):** registration-proof challenge may be sent to the newly entered phone/email being proven (not login OTP); identity becomes verified only after successful proof; registration completes after one identifier is verified; the other remains unverified until separately verified.
- **Registration proof is not login OTP.**
- The “both identifiers must be provided at registration” requirement must be attributed precisely to the Revision 9 baseline/derivative records; D-02 must not be mis-attributed as the only source of that sentence.

---

## 4. CR-01 (Recorded — DO NOT RE-DECIDE / DO NOT OVERWRITE)

| Field | Value |
|---|---|
| ID / Title | **CR-01 — Registration contract requires one identifier instead of both** |
| Source finding(s) | F-SEC-01, F-ARC-01 (Checklist SEC-03; ARC-02, ARC-17) |
| Canonical status / severity | **OPEN / Medium** (canonical status unchanged) |
| 7D-09 position | Not reassessed in 7D-09; prior Owner review recorded in 08D. |
| Recorded Owner Review Result (08D) | **CONFIRMED** (recorded 2026-12-14 in 08D) |
| Recorded Owner reasoning (08D) | Ketidaksesuaian kontrak input pendaftaran terkonfirmasi berdasarkan pemeriksaan statis. Baseline kebijakan Revision 9 mensyaratkan nomor telepon dan email disediakan saat pendaftaran. Sementara itu, validator pada `auth.routes.js` menerima salah satu identifier saja (phone atau email). Dengan demikian, perilaku validator belum sesuai dengan persyaratan input pendaftaran. D-02 mengatur penyelesaian pendaftaran setelah salah satu identifier berhasil diverifikasi, sedangkan identifier lainnya tetap belum terverifikasi. Bukti persyaratan kedua identifier harus disediakan perlu dirujuk ke baseline Revision 9 dan dokumentasi turunannya secara tepat, bukan mengatribusikannya secara keliru pada teks keputusan D-02. |
| Recorded limitations (08D) | Penilaian ini merupakan Owner-Led Self-Review berdasarkan bukti dokumentasi dan pemeriksaan kode statis. Pemeriksaan ini bukan validasi spesialis independen. Belum membuktikan perilaku runtime, alur verifikasi OTP lengkap, persistensi, purpose binding, maupun keberhasilan pengujian aktual. |
| Recorded follow-up (08D) | 1. Klarifikasi atribusi sumber persyaratan kedua identifier pada dokumentasi terkait. 2. Evaluasi dan koreksi kontrak validator serta spesifikasi pendaftaran setelah memperoleh otorisasi implementasi. 3. Siapkan negative test untuk phone-only dan email-only serta positive test untuk kedua identifier tersedia. 4. Lakukan pemeriksaan keamanan dan backend sebelum implementasi autentikasi. |
| Recorded proposed disposition (08D) | KEEP OPEN — CORRECTIVE ACTION AND CLOSURE EVIDENCE REQUIRED |
| Recorded Owner decision note (08D) | Owner mengonfirmasi bahwa temuan ketidaksesuaian kontrak input pendaftaran valid. Konfirmasi ini tidak berarti perbaikan sudah dilakukan dan tidak memberikan otorisasi implementasi. |

**Owner decision (CR-01):** already recorded as CONFIRMED. **No repeat decision requested.** Do not overwrite.

---

## 5. Findings CR-02 through CR-12 (Owner decision required)

For CR-02..CR-12 below, Owner decision fields are intentionally left blank.

### CR-02 — OTP validator 4-8 digit range vs TBD production digit count

| Field | Content |
|---|---|
| ID / Title | CR-02 — OTP validator 4-8 digit range vs TBD production digit count |
| Source finding(s) | F-SEC-02, F-ARC-04 (Checklist SEC-04; ARC-06, ARC-17) |
| Problem summary | OTP verification validator accepts 4–8 digits while production OTP digit count remains TBD. The range must not be treated as approved production policy. |
| Requirement / decision reference | D-02/D-05: production OTP digit count remains TBD; no implementation policy/value invention (7D-06 D-02 L65/L69, D-05 L126). 07D CR-02 mapping. |
| Supporting evidence | `BackEnd/src/modules/auth/auth.routes.js:88-91` accepts `/^\d{4,8}$/` for OTP verify; route gated by TBD handler (L93, TD-08/TD-16). 07B F-SEC-02 / 07C F-ARC-04 record same contract gap. |
| Contradictory / mitigating evidence | Endpoint is gated (501) and OTP provider is fail-closed stub (`BackEnd/src/integrations/otp/otpProvider.js`); no OTP lifecycle implementation in route. Mitigates current runtime exposure, not contract ambiguity. |
| Missing evidence | Owner-approved production OTP digit count OR explicit authorized TBD-safe placeholder contract; aligned contract/docs/tests; review evidence. |
| 7D-09 assessment result | Supported (static evidence). |
| Codex preliminary recommendation | **CONFIRMED** (non-binding) |
| Reason for recommendation | Validator accepts a 4–8 range while production digit count is not an approved value; TBD must not be silently fixed by code. |
| Risk if unresolved | Unapproved placeholder range can become de facto production contract; future implementation/tests may encode wrong policy. |
| Corrective action required | Owner decides digit count or explicit TBD-safe placeholder rule; then authorized contract/docs/tests alignment and specialist recheck. |
| Closure evidence required | Approved decision/reference; updated contract/docs/tests; security/backend review note showing alignment. |
| Owner Decision (CONFIRMED / REJECTED / NEEDS MORE EVIDENCE / DEFERRED) |  |
| Owner Reasoning |  |
| Required Follow-up |  |
| Owner Review Date |  |
| Owner Identity / Signature |  |

### CR-03 — Generic rate limiter does not implement identity/account/source OTP controls

| Field | Content |
|---|---|
| ID / Title | CR-03 — Generic rate limiter does not implement identity/account/source OTP controls |
| Source finding(s) | F-SEC-03, F-ARC-10 (Checklist SEC-05; ARC-14) |
| Problem summary | Rate limiter is a generic in-memory IP+path limiter; it does not evidence identity/account/source OTP abuse controls. |
| Requirement / decision reference | D-05 requires controls/limits evidenced by approved design; D-02/D-05 keep additional account/source limits TBD (no invented thresholds). 07D CR-03. |
| Supporting evidence | `BackEnd/src/middlewares/rateLimiter.js:3-52` keys by `${req.ip}:${req.baseUrl}${req.path}` (in-memory Map, fixed window). Applied to auth routes (`BackEnd/src/modules/auth/auth.routes.js:20,77,97,112,143,158,179`). `env.js` exposes only generic window/max. |
| Contradictory / mitigating evidence | Generic limiter exists and has bucket cap/pruning; auth endpoints are gated. This is partial transport-level mitigation only. |
| Missing evidence | Approved layered limit model (IP + identity + account/source/channel/purpose as applicable), distributed/store strategy, failure-mode behavior, negative tests, and Owner-approved thresholds for any new limits. |
| 7D-09 assessment result | Supported (static evidence). |
| Codex preliminary recommendation | **CONFIRMED** (non-binding) |
| Reason for recommendation | Code proves only generic IP+path process-local limiting; required identity/account/source OTP controls are not evidenced. |
| Risk if unresolved | OTP abuse controls may be insufficient (distributed/IP-rotation/account-targeted abuse) if generic limiter is mistaken for policy-complete control. |
| Corrective action required | Define/implement approved layered limits after authorization; add negative tests. |
| Closure evidence required | Design spec; code/config evidence; tests for identity/account/source scenarios; Owner decisions for any new thresholds. |
| Owner Decision (CONFIRMED / REJECTED / NEEDS MORE EVIDENCE / DEFERRED) |  |
| Owner Reasoning |  |
| Required Follow-up |  |
| Owner Review Date |  |
| Owner Identity / Signature |  |

### CR-04 — Default revocation callback returns false

| Field | Content |
|---|---|
| ID / Title | CR-04 — Default revocation callback returns false |
| Source finding(s) | F-SEC-04, F-ARC-07 (Checklist SEC-09; ARC-10, ARC-11) |
| Problem summary | `authenticate.js` default revocation callback returns false; app wires middleware without revocation store. Conditional design/control gap if reused outside gated boundary. No runtime exploit evidence in static review. |
| Requirement / decision reference | D-04: auth scaffold gated/non-production; revocation not ready; no operational auth. 07D CR-04. |
| Supporting evidence | `BackEnd/src/middlewares/authenticate.js:5-8` default `isSessionRevoked = async () => false`; L107-117 checks callback result. `BackEnd/src/app.js:35-38` passes only `{ config }`. `BackEnd/src/modules/auth/auth.routes.js:253-261` logout logs audit but no revocation persistence. |
| Contradictory / mitigating evidence | Middleware supports injected callback; `authAndRbac.test.js` shows revoked token rejected when callback returns true. D-04/gating limits intended use. No runtime exploit evidence observed. |
| Missing evidence | Persistent revocation/session store contract, fail-closed store-unavailable behavior, revocation event coverage (logout/reset/recovery/security), real-store integration tests. |
| 7D-09 assessment result | Supported as conditional design/control gap (no runtime exploit evidence). |
| Codex preliminary recommendation | **CONFIRMED** (non-binding, conditional risk) |
| Reason for recommendation | Default/wiring provides no real revocation mechanism; unsafe reuse would fail open for revocation. |
| Risk if unresolved | Revoked sessions/tokens could be accepted if scaffold is reused operationally without real revocation store/fail-closed behavior. |
| Corrective action required | Authorized fail-closed revocation design/store, wiring, event coverage, and negative tests. |
| Closure evidence required | Design/code/test evidence for revocation events and fail-closed behavior (including store unavailability). |
| Owner Decision (CONFIRMED / REJECTED / NEEDS MORE EVIDENCE / DEFERRED) |  |
| Owner Reasoning |  |
| Required Follow-up |  |
| Owner Review Date |  |
| Owner Identity / Signature |  |

### CR-05 — Registration proof purpose binding and per-identifier state model not evidenced

| Field | Content |
|---|---|
| ID / Title | CR-05 — Registration proof purpose binding and per-identifier state model not evidenced |
| Source finding(s) | F-ARC-02 (Checklist ARC-03, ARC-04) |
| Problem summary | No registration-proof purpose binding or per-identifier verified-state transition logic is evidenced; D-02 flow cannot be proven. |
| Requirement / decision reference | Revision 9 baseline (7D-02/7D-05): phone and email required at registration; registration may complete after either verified; other remains unverified. D-02 (7D-06 L55-67): registration-proof challenge allowed for identifier being proven (not login OTP); verified only after successful proof; registration completes after one identifier verified; other remains unverified. |
| Supporting evidence | `BackEnd/src/modules/auth/auth.routes.js:72` registration ends at gated TBD handler (no persistence/state transition). OTP verify/resend accept only `challengeId` (+code) with no purpose/identifier binding (L76-108). Login/reset are separate gated endpoints (L110-195). 7D-03 conceptual only; 07C found no implementation. |
| Contradictory / mitigating evidence | D-02 boundary is documented; routes are gated; conceptual blueprint exists (not implementation evidence). |
| Missing evidence | Purpose-bound registration-proof state machine, per-identifier status fields/transitions, linkage to registration completion, and tests. |
| 7D-09 assessment result | Supported (design gap). |
| Codex preliminary recommendation | **CONFIRMED** (non-binding) |
| Reason for recommendation | Static code shows no purpose binding/state model needed to satisfy D-02/Revision 9 baseline. |
| Risk if unresolved | Implementation may conflate registration proof with login OTP or fail to enforce per-identifier verification/completion rules. |
| Corrective action required | Authorized design/schema/state model for registration proof and identifier statuses; then implementation/tests. |
| Closure evidence required | State model spec; schema/code evidence; tests proving registration-proof != login OTP and one-verified completion with other-unverified state. |
| Owner Decision (CONFIRMED / REJECTED / NEEDS MORE EVIDENCE / DEFERRED) |  |
| Owner Reasoning |  |
| Required Follow-up |  |
| Owner Review Date |  |
| Owner Identity / Signature |  |

### CR-06 — OTP lifecycle persistence, atomicity, and limits not implemented

| Field | Content |
|---|---|
| ID / Title | CR-06 — OTP lifecycle persistence, atomicity, and limits not implemented |
| Source finding(s) | F-ARC-03 (Checklist ARC-05) |
| Problem summary | OTP lifecycle persistence/atomicity/expiry/attempt/one-time-use/invalidation/cooldown implementation is not evidenced. |
| Requirement / decision reference | Revision 9/D-05 require defined OTP lifecycle controls; production details partially TBD; implementation requires approved design/evidence (07D/7D-06). |
| Supporting evidence | OTP endpoints in `auth.routes.js` validate payload then return gated TBD (L76-108). No OTP store/service/lifecycle logic in `BackEnd/src`. `otpProvider.js` is fail-closed stub. `migrationPlan.js`/`schemaManifest.js` list `otp_challenges` as planned table name only (L31/L22), not runtime lifecycle evidence. |
| Contradictory / mitigating evidence | Planned table names indicate future intent; gated/fail-closed stubs reduce accidental active use. |
| Missing evidence | Atomic lifecycle design/storage, hash-at-rest handling, concurrency/idempotency, resend invalidation, attempt/expiry enforcement, negative tests. |
| 7D-09 assessment result | Supported (design/implementation gap). |
| Codex preliminary recommendation | **CONFIRMED** (non-binding) |
| Reason for recommendation | No lifecycle implementation evidence exists beyond generic limiter and planned manifest names. |
| Risk if unresolved | Replay, brute-force, race, stale/duplicate OTP acceptance, or inconsistent resend/expiry behavior when implemented without approved controls. |
| Corrective action required | Authorized lifecycle design and implementation with atomic controls and tests. |
| Closure evidence required | Design/spec; code; concurrency/replay/expiry/attempt/resend tests; security review evidence. |
| Owner Decision (CONFIRMED / REJECTED / NEEDS MORE EVIDENCE / DEFERRED) |  |
| Owner Reasoning |  |
| Required Follow-up |  |
| Owner Review Date |  |
| Owner Identity / Signature |  |

### CR-07 — JWT/session policy, persistence, device limits, timeouts not approved

| Field | Content |
|---|---|
| ID / Title | CR-07 — JWT/session policy, persistence, device limits, timeouts not approved |
| Source finding(s) | F-ARC-06, F-ARC-08 (Checklist ARC-09, ARC-11) |
| Problem summary | JWT sign/verify helper exists but issuance/refresh/session persistence/device limits/idle+absolute timeout implementation is not approved or evidenced. |
| Requirement / decision reference | D-04: JWT/auth/authz scaffold gated/non-production; no operational auth; revocation not ready. D-05: token/session policy must be approved before implementation. 07D CR-07. |
| Supporting evidence | `BackEnd/src/utils/jwt.js` implements HS256 sign/verify/claim checks (L56-205) but no issuance/refresh/store. `authenticate.js` verifies bearer tokens with optional revocation callback (L24-158). `env.js` sets access TTL default (900s) but no approved session policy model. Auth login/refresh/logout routes are gated (`auth.routes.js` L139/154/261). No session store implementation found. |
| Contradictory / mitigating evidence | Basic JWT safety checks exist (alg/secret quality/exp/nbf/iss/aud handling) and selected tests cover token failure cases. |
| Missing evidence | Approved token/session model (access/refresh lifetimes, rotation, storage, device binding/limits, idle+absolute timeout, revocation propagation), persistence design, implementation/tests. |
| 7D-09 assessment result | Supported (policy/implementation gap). |
| Codex preliminary recommendation | **CONFIRMED** (non-binding) |
| Reason for recommendation | Mechanism fragments exist, but approved/evidenced session policy and enforcement do not. |
| Risk if unresolved | Inconsistent or unsafe session lifecycle (token reuse/revocation gaps/device sprawl/timeout ambiguity) if scaffold is mistaken for approved policy. |
| Corrective action required | Owner-approved session/token policy; authorized design/implementation; tests. |
| Closure evidence required | Approved policy record; code/config evidence; tests for expiry/refresh/revocation/device/idle+absolute timeout. |
| Owner Decision (CONFIRMED / REJECTED / NEEDS MORE EVIDENCE / DEFERRED) |  |
| Owner Reasoning |  |
| Required Follow-up |  |
| Owner Review Date |  |
| Owner Identity / Signature |  |

### CR-08 — Audit/logging governance incomplete

| Field | Content |
|---|---|
| ID / Title | CR-08 — Audit/logging governance incomplete |
| Source finding(s) | F-SEC-05, F-ARC-11 (Checklist SEC-12; ARC-15) |
| Problem summary | Basic log/error/audit redaction exists, but auth event schema, reader matrix, and retention enforcement are incomplete. |
| Requirement / decision reference | D-05 requires audit/logging/privacy controls defined before implementation use; TD-19/TD-29 unresolved (7D-06). 07D CR-08. |
| Supporting evidence | `requestLogger.js:3-18` logs minimal request fields. `errorHandler.js:24-73` logs structured error info without stack leak in response. `audit.js:3-43` redacts sensitive keys (`password`, `token`, `otp`, `secret`, etc.) and writes console JSON. No auth event taxonomy/storage/access control/reader matrix/retention enforcement found. |
| Contradictory / mitigating evidence | Basic minimization/redaction primitives exist (partial control). |
| Missing evidence | Auth/security event catalog, field allow/deny policy by event, reader/access matrix, retention-by-category policy/implementation, tamper/access controls, redaction/logging tests. |
| 7D-09 assessment result | Supported (governance gap). |
| Codex preliminary recommendation | **CONFIRMED** (non-binding) |
| Reason for recommendation | Existing hygiene controls do not amount to complete audit/logging governance required for auth lifecycle. |
| Risk if unresolved | Missing forensic/audit evidence, inconsistent sensitive-data handling, or unauthorized log access/retention drift. |
| Corrective action required | Define and implement approved audit/logging governance package. |
| Closure evidence required | Governance doc; implementation/config evidence; redaction/access/retention tests or controlled evidence. |
| Owner Decision (CONFIRMED / REJECTED / NEEDS MORE EVIDENCE / DEFERRED) |  |
| Owner Reasoning |  |
| Required Follow-up |  |
| Owner Review Date |  |
| Owner Identity / Signature |  |

### CR-09 — Demo isolation and constant provenance unassessed (NEEDS MORE EVIDENCE / UNASSESSED)

| Field | Content |
|---|---|
| ID / Title | CR-09 — Demo isolation and constant provenance unassessed |
| Source finding(s) | F-SEC-06, F-ARC-05 (Checklist SEC-13; ARC-08) |
| Problem summary | Demo isolation is stated and backend OTP send path is fail-closed, but demo constant provenance/build isolation is not fully provable. Contact/name-like constants reported by Security review must not be copied or classified without evidence. |
| Requirement / decision reference | D-03: local demo OTP simulation only; no real messages; demo/production separation; no PII/secret leakage in logs. 07D CR-09 (UNASSESSED/OPEN). |
| Supporting evidence | `BackEnd/src/integrations/otp/otpProvider.js:1-12` fail-closed stub; `integrations/index.js:6-8` wires stub; `env.js:150-157` blocks external OTP providers except stub. 07B F-SEC-06 reports name/contact-like constants in demo source (values withheld), provenance unknown. 07C F-ARC-05 notes build isolation not provable from backend static review. |
| Contradictory / mitigating evidence | No outbound OTP provider path exists in backend; D-03 boundary is explicit. This reduces backend send risk but does not prove demo-asset provenance/isolation. |
| Missing evidence | Private provenance confirmation for demo constants; frontend/mobile build isolation proof; deployment artifact separation; sanitized synthetic-fixture policy/evidence. |
| 7D-09 assessment result | Unresolved / insufficient evidence to classify safe or unsafe. |
| Codex preliminary recommendation | **NEEDS MORE EVIDENCE** (non-binding) |
| Reason for recommendation | Backend is fail-closed for OTP sending, but provenance/build-isolation evidence is missing; cannot conclude safe or unsafe. |
| Risk if unresolved | Possible PII/provenance issue or demo artifact leakage into operational builds remains unknown and unmanaged. |
| Corrective action required | Private provenance review (Owner/privacy/security), build/release isolation verification, synthetic-fixture policy; remediate only under authorized path. |
| Closure evidence required | Private verification record; build artifact separation evidence; sanitized fixture policy; re-review record. |
| Owner Decision (CONFIRMED / REJECTED / NEEDS MORE EVIDENCE / DEFERRED) |  |
| Owner Reasoning |  |
| Required Follow-up |  |
| Owner Review Date |  |
| Owner Identity / Signature |  |

**CR-09 special handling:** Must remain **NEEDS MORE EVIDENCE** and **UNASSESSED/OPEN** until required evidence exists. Do not conclude safe/complete/irrelevant.

### CR-10 — Threat model, password handling, and recovery workflow unassessed (NEEDS MORE EVIDENCE / UNASSESSED)

| Field | Content |
|---|---|
| ID / Title | CR-10 — Threat model, password handling, and recovery workflow unassessed |
| Source finding(s) | F-SEC-07 (primary; related CR-05/CR-06/CR-11) (Checklist SEC-01, SEC-06, SEC-07, SEC-11) |
| Problem summary | No completed threat model, no OTP lifecycle/concurrency implementation evidence, no password handling implementation, and no recovery operational workflow. |
| Requirement / decision reference | D-05 requires threat model, password policy/handling, recovery workflow, and related controls designed/reviewed before implementation. 07D CR-10 (UNASSESSED/OPEN). 7D-03 conceptual only. |
| Supporting evidence | `BackEnd/src` has no password hash/verify implementation found by static search (no bcrypt/argon2/scrypt/pbkdf2/passwordHash module). Auth/reset routes are gated validators only (`auth.routes.js:72,139,154,176,195`). 07B notes threat model is planned (not completed artifact); no dedicated threat-model document found by filename search in `documentation/`. 07B/07C marked SEC-01/06/07/11 not reviewed/insufficient. |
| Contradictory / mitigating evidence | Conceptual requirements exist in 7D-03/7D-06 and routes are gated; this limits active exposure but does not provide required evidence. |
| Missing evidence | Completed threat model (assets/actors/flows/abuse cases/trust boundaries), password hashing/storage/verification/reset policy and implementation evidence, recovery workflow with authority/evidence/escalation/privacy controls, and specialist review records. |
| 7D-09 assessment result | Unresolved / insufficient evidence. |
| Codex preliminary recommendation | **NEEDS MORE EVIDENCE** (non-binding) |
| Reason for recommendation | Missing implementation artifacts and no completed threat-model/recovery evidence were found; cannot conclude safe or complete. |
| Risk if unresolved | Critical auth/security design gaps may remain hidden (credential handling, recovery abuse, threat coverage gaps) until formally modeled/reviewed. |
| Corrective action required | Produce threat model and password/recovery designs; obtain specialist review; implement only under authorized phase. |
| Closure evidence required | Threat model doc + review record; approved password/recovery design; implementation/test evidence when authorized; security review signoff. |
| Owner Decision (CONFIRMED / REJECTED / NEEDS MORE EVIDENCE / DEFERRED) |  |
| Owner Reasoning |  |
| Required Follow-up |  |
| Owner Review Date |  |
| Owner Identity / Signature |  |

**CR-10 special handling:** Must remain **NEEDS MORE EVIDENCE** and **UNASSESSED/OPEN** until required evidence exists. Do not conclude safe/complete/irrelevant.

### CR-11 — Permission matrix and provisioning incomplete

| Field | Content |
|---|---|
| ID / Title | CR-11 — Permission matrix and provisioning incomplete |
| Source finding(s) | F-ARC-09 (Checklist ARC-12, ARC-13) |
| Problem summary | Permission guard is default-deny and not wired to an approved matrix; Admin/Manager provisioning undefined. Manager GET/HEAD-only and export block exist. |
| Requirement / decision reference | D-04 preserves Manager Read-Only boundary. D-05 requires permission/provisioning/matrix defined and reviewed. TD-10/TD-26/TD-29 unresolved. 07D CR-11. |
| Supporting evidence | `BackEnd/src/middlewares/authorize.js:55-73` enforces Manager read-only (GET/HEAD). `authorize.js:76-101` requires explicit `approvedPermissions` and matching token permissions (default-deny). `admin.routes.js` uses permission guards but no matrix/provisioning source of truth found. `auth.routes.js:58-71` blocks admin/manager public signup. `manager.routes.js` enforces client/role/read-only/export block (per 07C/tests). |
| Contradictory / mitigating evidence | Default-deny posture exists; Manager read-only/export block is explicitly coded; selected RBAC tests exist. |
| Missing evidence | Approved role-permission matrix, endpoint coverage map, Admin/Manager provisioning workflow, permission issuance source, full negative RBAC test matrix. |
| 7D-09 assessment result | Supported (policy completeness/provisioning gap). |
| Codex preliminary recommendation | **CONFIRMED** (non-binding) |
| Reason for recommendation | Structural guards exist but approved matrix/provisioning authority and endpoint coverage are not evidenced. |
| Risk if unresolved | Privilege gaps/over-broad access or inconsistent role enforcement when endpoints expand; unclear Admin/Manager provisioning authority. |
| Corrective action required | Approve matrix/provisioning, map endpoint coverage, implement/wire controls under authorization, add negative tests. |
| Closure evidence required | Approved matrix; provisioning SOP/workflow; RBAC tests and endpoint coverage map; security/backend review. |
| Owner Decision (CONFIRMED / REJECTED / NEEDS MORE EVIDENCE / DEFERRED) |  |
| Owner Reasoning |  |
| Required Follow-up |  |
| Owner Review Date |  |
| Owner Identity / Signature |  |

### CR-12 — Test/spec evidence gap and stale T02a

| Field | Content |
|---|---|
| ID / Title | CR-12 — Test/spec evidence gap and stale T02a |
| Source finding(s) | F-SEC-08, F-ARC-12 (Checklist SEC-14; ARC-18) |
| Problem summary | Tests not executed; coverage gaps exist (D-02 contract, OTP lifecycle, revocation persistence/reset flows); 7D-03 T02a stale after D-02. |
| Requirement / decision reference | D-05 requires tests/specs/review evidence before implementation authorization; no pass claim without execution. 07D CR-12. |
| Supporting evidence | Test sources exist (`BackEnd/src/tests/*.test.js`, 7 files) and `BackEnd/package.json` defines `node --test --test-isolation=none`, but tests were not executed. `authAndRbac.test.js` covers selected gated/RBAC cases (includes phone-only registration reaching gated 501). `securityReview.test.js` covers selected JWT/sanitization/rate-limiter cases. 07B/07C note missing coverage and stale T02a in 7D-03. |
| Contradictory / mitigating evidence | Existing tests provide partial regression/spec coverage for current gated scaffold behaviors. |
| Missing evidence | Updated test matrix including D-02/TBD-safe cases and negative lifecycle scenarios; authorized execution results; CR-linked evidence mapping; 7D-03 T02a reconciliation. |
| 7D-09 assessment result | Supported (evidence gap). |
| Codex preliminary recommendation | **CONFIRMED** (non-binding) |
| Reason for recommendation | Source presence is not execution evidence; known gaps remain and T02a is stale relative to D-02. |
| Risk if unresolved | False confidence and undetected regressions/contract mismatches during future authorized work. |
| Corrective action required | Reconcile stale T02a/specs; create CR-linked test matrix; execute only when authorized. |
| Closure evidence required | Updated spec/matrix; execution report; CR-to-evidence mapping; rerun/review record. |
| Owner Decision (CONFIRMED / REJECTED / NEEDS MORE EVIDENCE / DEFERRED) |  |
| Owner Reasoning |  |
| Required Follow-up |  |
| Owner Review Date |  |
| Owner Identity / Signature |  |

---

## 6. Consolidated Summary (for Owner review)

| CR | Source findings | 7D-09 recommendation | Canonical status (unchanged) | Owner Decision | Owner Reasoning | Required Follow-up | Owner Review Date | Owner Identity/Signature |
|---|---|---|---|---|---|---|---|---|
| CR-01 | F-SEC-01, F-ARC-01 | (pre-09) CONFIRMED recorded in 08D | OPEN | CONFIRMED (recorded) | See Section 4 / 08D | See Section 4 / 08D | (not recorded) | (not recorded) |
| CR-02 | F-SEC-02, F-ARC-04 | CONFIRMED | OPEN |  |  |  |  |  |
| CR-03 | F-SEC-03, F-ARC-10 | CONFIRMED | OPEN |  |  |  |  |  |
| CR-04 | F-SEC-04, F-ARC-07 | CONFIRMED (conditional risk) | OPEN |  |  |  |  |  |
| CR-05 | F-ARC-02 | CONFIRMED | OPEN |  |  |  |  |  |
| CR-06 | F-ARC-03 | CONFIRMED | OPEN |  |  |  |  |  |
| CR-07 | F-ARC-06, F-ARC-08 | CONFIRMED | OPEN |  |  |  |  |  |
| CR-08 | F-SEC-05, F-ARC-11 | CONFIRMED | OPEN |  |  |  |  |  |
| CR-09 | F-SEC-06, F-ARC-05 | NEEDS MORE EVIDENCE | UNASSESSED / OPEN |  |  |  |  |  |
| CR-10 | F-SEC-07 (+related) | NEEDS MORE EVIDENCE | UNASSESSED / OPEN |  |  |  |  |  |
| CR-11 | F-ARC-09 | CONFIRMED | OPEN |  |  |  |  |  |
| CR-12 | F-SEC-08, F-ARC-12 | CONFIRMED | OPEN |  |  |  |  |  |

## 7. Closure Rule (explicit)

- Owner may record CONFIRMED / REJECTED / NEEDS MORE EVIDENCE / DEFERRED as **Owner Review Result** only.
- No CR is CLOSED by this packet.
- No CR may be CLOSED until corrective action and closure evidence are completed and validated.
- CR-09 and CR-10 remain NEEDS MORE EVIDENCE and UNASSESSED until required evidence exists.
- No implementation authorization is granted by this packet.

**PHASE 7D-10 OWNER DECISION REVIEW PACKET PREPARED — OWNER DECISIONS PENDING — FINDINGS REMAIN OPEN — IMPLEMENTATION NOT AUTHORIZED**
