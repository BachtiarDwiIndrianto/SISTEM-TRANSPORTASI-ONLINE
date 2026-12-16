# Phase 7D-12 ? Combined Evidence Investigation (CR-09 & CR-10)

**Project:** OJEK ONLINE
**Phase:** 7D-12 ? Combined Evidence Investigation
**Date:** 2026-12-14
**Mode:** READ-ONLY SECURITY EVIDENCE INVESTIGATION
**Scope:** CR-09 and CR-10 only
**Initial status (unchanged):** NEEDS MORE EVIDENCE ? UNASSESSED ? OPEN
**Authorization:** NO IMPLEMENTATION AUTHORIZATION. No gate change. No finding closure.

## 1. Executive Summary

This read-only investigation collected additional static evidence for CR-09 (demo isolation & constant provenance) and CR-10 (threat model, password handling & recovery). No code/config/DB/test/build/runtime was changed or executed.

- **CR-09:** Backend OTP path is fail-closed/stub-only (verified). Frontend demo artifacts contain demo OTP/login fixtures and demo labels; some constants are personal-data-like (name/phone-shaped) and their provenance is not documented in inspected files. Build/deployment isolation is **not proven** by available config/source evidence (demo repos are imported/wired in app code; no separate production/demo build profiles or release isolation manifest found in inspected files). Recommendation remains **NEEDS MORE EVIDENCE**.
- **CR-10:** No completed threat-model artifact was found by filename/content search in `documentation/`; TECHNICAL_PLAN contains planned threat-model/TBD items. No password hash/verify implementation was found in `BackEnd/src` (static search; no bcrypt/argon2/scrypt/pbkdf2/passwordHash usage). Password reset endpoints exist as gated validator-only handlers with no persistence/workflow implementation. Recovery workflow is conceptual in 7D-03/7D-06 only. Recommendation remains **NEEDS MORE EVIDENCE**.
- **Workbook/gates/statuses:** not changed. CR-09/CR-10 remain UNASSESSED/OPEN.

## 2. Scope and Search Method

**Method (static/read-only):**
- Read mandated references: 7D-10 packet, 7D-09 assessment, 7D-08D workbook, 7D-07D reconciliation, 7D-07B security review, 7D-07C architecture review, 7D-06 owner decision record (available).
- Note: `PHASE_7D_11_OWNER_DECISION_BRIEF.md` filename was **not found** in `documentation/`; the Decision Brief content was delivered in-session (Phase 7D-11). This was reported, not assumed.
- Searched/inspected FrontEnd demo/auth files by glob and targeted reads: `FrontEnd/pelanggan/lib/features/auth/data/demo_auth_repository.dart`, `.../auth/presentation/login_otp_screen.dart`, `.../account/data/demo_account_repository.dart`, `.../payment/data/demo_payment_repository.dart`, `.../home/data/demo_home_repository.dart`, `FrontEnd/driver/lib/features/driver/data/driver_demo_repository.dart`, `FrontEnd/Admin/src/demo/adminDemoFixtures.js`, `FrontEnd/Admin/src/pages/AdminLoginPage.jsx`, `FrontEnd/Manager/src/pages/ManagerLoginPage.jsx`, `FrontEnd/Manager/src/api/client.js`, `FrontEnd/Manager/src/config/env.js`.
- Inspected build/config manifests: `FrontEnd/pelanggan/pubspec.yaml`, `FrontEnd/driver/pubspec.yaml`, `FrontEnd/Admin/package.json`, `FrontEnd/Manager/package.json`, `FrontEnd/Manager/.env.example`, `FrontEnd/pelanggan/.env.example`, `FrontEnd/driver/.env.example` (presence), `BackEnd/.env.example`, root/FrontEnd `.gitignore` presence.
- Inspected backend auth/security boundary: `BackEnd/src/integrations/otp/otpProvider.js`, `BackEnd/src/integrations/index.js`, `BackEnd/src/config/env.js`, `BackEnd/src/modules/auth/auth.routes.js`, `BackEnd/src/utils/audit.js`, `BackEnd/src/utils/jwt.js`, `BackEnd/package.json`.
- Searched for threat-model/password/recovery implementation evidence: filename search in `documentation/`; content search in `documentation/TECHNICAL_PLAN.md`; static grep in `BackEnd/src/**/*.js` for password/hash/reset/recovery patterns.

**Not performed:** build, test, server, DB, migration, deployment, OTP sending, provider contact, network calls, credential creation/use, runtime verification.

## 3. Files Inspected (actual)

| Area | Files inspected |
|---|---|
| Mandated docs | `documentation/PHASE_7D_10_OWNER_DECISION_REVIEW_PACKET.md`, `documentation/PHASE_7D_09_BATCH_OWNER_SELF_REVIEW_EVIDENCE_ASSESSMENT.md`, `documentation/PHASE_7D_08D_OWNER_LED_SELF_REVIEW_WORKBOOK.md`, `documentation/PHASE_7D_07D_CROSS_REVIEW_FINDINGS_RECONCILIATION.md`, `documentation/PHASE_7D_07B_SECURITY_REVIEW_REPORT.md`, `documentation/PHASE_7D_07C_BACKEND_ARCHITECTURE_REVIEW_REPORT.md`, `documentation/PHASE_7D_06_OWNER_DECISION_RECORD_AND_CONSISTENCY_AUDIT.md`, `documentation/TECHNICAL_PLAN.md` (targeted lines) |
| CR-09 demo/frontend | `FrontEnd/pelanggan/lib/features/auth/data/demo_auth_repository.dart`, `FrontEnd/pelanggan/lib/features/auth/presentation/login_otp_screen.dart` (targeted), `FrontEnd/pelanggan/lib/features/account/data/demo_account_repository.dart`, `FrontEnd/pelanggan/lib/features/payment/data/demo_payment_repository.dart`, `FrontEnd/pelanggan/lib/features/home/data/demo_home_repository.dart`, `FrontEnd/driver/lib/features/driver/data/driver_demo_repository.dart` (targeted), `FrontEnd/Admin/src/demo/adminDemoFixtures.js`, `FrontEnd/Admin/src/pages/AdminLoginPage.jsx`, `FrontEnd/Manager/src/pages/ManagerLoginPage.jsx`, `FrontEnd/Manager/src/api/client.js`, `FrontEnd/Manager/src/config/env.js` |
| CR-09 build/config | `FrontEnd/pelanggan/pubspec.yaml`, `FrontEnd/driver/pubspec.yaml`, `FrontEnd/Admin/package.json`, `FrontEnd/Manager/package.json`, `FrontEnd/pelanggan/.env.example`, `FrontEnd/Manager/.env.example`, `BackEnd/.env.example`, `.gitignore` (root, presence also checked for BackEnd/FrontEnd subdirs) |
| CR-10 backend/security | `BackEnd/src/integrations/otp/otpProvider.js`, `BackEnd/src/integrations/index.js`, `BackEnd/src/config/env.js`, `BackEnd/src/modules/auth/auth.routes.js`, `BackEnd/src/utils/audit.js`, `BackEnd/src/utils/jwt.js`, `BackEnd/src/middlewares/rateLimiter.js`, `BackEnd/package.json` |

## 4. CR-09 Investigation ? Demo Isolation & Constant Provenance

### A. Constant provenance

| Evidence | Classification | Notes |
|---|---|---|
| `FrontEnd/pelanggan/lib/features/auth/data/demo_auth_repository.dart:4-5` declares "Contract for local demo authentication (no SMS/WhatsApp/API calls)"; `:27` "Pure local mock implementation for Tahap 3C Demo Mode"; fixed demo OTP code `demoOtpCode` at `:36`; default demo phone at `:37`; default demo name at `:38`; cooldown `30` at `:115`. | PARTIALLY VERIFIED | Demo purpose and no-send intent are documented in code comments. Actual values exist in source (phone/name-like). **Values redacted in this report**; provenance (synthetic vs real-person derived) is not documented. |
| `FrontEnd/pelanggan/lib/features/auth/presentation/login_otp_screen.dart:400` states "Simulasi OTP lokal ... Tidak ada SMS atau WhatsApp yang dikirim"; `:591` states no password/SMS OTP/device GPS sent/stored to external server in demo mode. | VERIFIED (UI claim only) | UI text supports demo-local claim. Not runtime proof. |
| `FrontEnd/Admin/src/demo/adminDemoFixtures.js:1-6` states sole source for Admin sample data/demo labels, no personal/operational records, no I/O; contains `ADMIN_DEMO_NOTICE` and synthetic rows (`DEMO-CUSTOMER-*`, `DEMO-DRIVER-*`, placeholder names like "Pelanggan DEMO A", "Admin DEMO"). | PARTIALLY VERIFIED | Explicit synthetic/demo labeling exists. Provenance process not documented beyond file comment. |
| `FrontEnd/driver/lib/features/driver/data/driver_demo_repository.dart` contains demo labels (`Merchant Demo`, `Penerima DEMO`, `Pengemudi DEMO`) (targeted read). | PARTIALLY VERIFIED | Demo-labeled placeholders visible; no provenance metadata. |
| `FrontEnd/pelanggan/lib/features/account/data/demo_account_repository.dart`, `payment/demo_payment_repository.dart`, `home/demo_home_repository.dart` inspected by pattern scan. | NOT FOUND (for personal-contact constants) | No phone/email/name constant pattern found in the scanned sections except generic demo labels; scan was targeted, not full semantic proof. |

**CR-09.A conclusion:** Constants/fixtures are clearly demo-labeled in several places, but provenance is not formally documented. At least one customer demo auth constant is phone-shaped and one is name-shaped (values redacted). Classification: **PARTIALLY VERIFIED**.

### B. Data privacy and synthetic fixtures

| Evidence | Classification | Notes |
|---|---|---|
| Pelanggan demo auth has hardcoded `defaultDemoPhone` and `defaultDemoName` (`demo_auth_repository.dart:37-38`). | PARTIALLY VERIFIED | Personal-data-like fields exist. Values withheld/redacted here. No documentation proving they are synthetic or non-real. |
| Admin fixtures use clearly synthetic placeholders (`DEMO-*`, "Pelanggan DEMO A", "Admin DEMO", "Tidak ditetapkan"). | VERIFIED (synthetic pattern) | Pattern is synthetic/placeholder; still not a formal provenance record. |
| No evidence found that real personal data is required for tests; no test execution performed. | NOT ASSESSED | Test/runtime behavior not executed. |
| "Dummy/synthetic" labels in code/comments. | PARTIALLY VERIFIED | Labels exist but are not proof of safe provenance by themselves. |

**CR-09.B conclusion:** No full PII dump was exposed by this report. Evidence is insufficient to declare all demo constants safe/synthetic. **PARTIALLY VERIFIED / NEEDS MORE EVIDENCE**.

### C. Build and deployment isolation

| Evidence | Classification | Notes |
|---|---|---|
| `FrontEnd/pelanggan/pubspec.yaml` / `FrontEnd/driver/pubspec.yaml`: standard Flutter app manifests; no flavor/build-profile separation for demo-vs-production observed in first 80 lines; dependencies include `go_router` only (plus flutter/cupertino/lints). | NOT FOUND (isolation mechanism) | No explicit demo/production flavor config observed in inspected manifest portion. |
| `FrontEnd/Admin/package.json` scripts: `dev/build/lint/preview` only. `FrontEnd/Manager/package.json`: `dev/build/lint/test/preview`. No demo/prod split scripts or environment gating observed. | NOT FOUND (isolation mechanism) | Build scripts are generic. |
| `FrontEnd/Manager/src/config/env.js`: defaults `appEnv` to `'demo'`, `clientType` to `'MANAGER_WEB'`. | PARTIALLY VERIFIED | Default is demo-oriented, but not proof of production isolation; could also mean production build needs explicit env discipline. |
| `FrontEnd/Manager/src/api/client.js`: `apiRequest()` throws "Permintaan backend tidak tersedia dalam mode DEMO Manager" and constant `MANAGER_API_STATUS='DISABLED_IN_DEMO'`. | VERIFIED (source-level demo guard) | Manager client is explicitly demo-disabled in source. Not deployment proof. |
| `FrontEnd/Admin/src/pages/AdminLoginPage.jsx` and `FrontEnd/Manager/src/pages/ManagerLoginPage.jsx` show demo/no-auth messaging. | VERIFIED (UI demo gating) | UI states no real auth/session. Not deployment isolation proof. |
| Pelanggan demo auth screen states local OTP simulation/no SMS/WhatsApp/external server send in demo mode (`login_otp_screen.dart:400,591`). | VERIFIED (UI/source claim) | Source/UI claim only. |
| `.env.example` files exist (`BackEnd`, `FrontEnd/pelanggan`, `FrontEnd/driver`, `FrontEnd/Manager`); root `.gitignore` ignores `.env` and `.env.*` except `!.env.example`; BackEnd/FrontEnd subdir `.gitignore` files exist. | PARTIALLY VERIFIED | Basic secret-file ignore pattern present. Not full build/release isolation proof. |
| No CI/release workflow, no Flutter flavor files, no separate demo/prod entrypoint manifests inspected beyond above. | NOT FOUND | Absence in inspected scope; not proof none exist elsewhere. |

**CR-09.C conclusion:** There are source-level demo guards/labels, but no inspected evidence proves demo artifacts cannot enter operational builds. **PARTIALLY VERIFIED**.

### D. OTP integration boundary

| Evidence | Classification | Notes |
|---|---|---|
| `BackEnd/src/integrations/otp/otpProvider.js:1-12` stub throws `OTP provider not implemented by Phase 7B foundation (TD-08).` | VERIFIED | Fail-closed stub. |
| `BackEnd/src/integrations/index.js:6-8` wires `createOtpProviderStub()`. | VERIFIED | No real provider wiring. |
| `BackEnd/src/config/env.js:150-157,176` parses OTP provider as stub-only (`allowedProviders=['stub']`, default stub) and rejects external providers. | VERIFIED | Config-level fail-closed for external OTP provider. |
| `BackEnd/src/modules/auth/auth.routes.js:72,93,107,139,154,176,195` auth OTP/password endpoints use `createTbdFeatureHandler(...)` (gated TBD). | VERIFIED | Endpoint-level gated behavior. |
| FrontEnd pelanggan demo auth repo uses local fixed OTP and delay; comment states no SMS/WhatsApp/API calls (`demo_auth_repository.dart:4,36,103-117`). | VERIFIED (source claim) | Local demo only; no HTTP/send code in inspected file. |
| No external OTP send path found in inspected backend OTP integration. | VERIFIED (within inspected scope) | Static scope only; no runtime/network test. |

**CR-09.D conclusion:** OTP provider boundary is fail-closed/stub-only in inspected backend code. **VERIFIED (static scope)**.

## 5. CR-10 Investigation ? Threat Model, Password Handling & Recovery

### A. Threat model

| Evidence | Classification | Notes |
|---|---|---|
| Filename search in `documentation/` for `*THREAT*` / `*SECURITY*` found only `PHASE_7D_07B_SECURITY_REVIEW_REPORT.md` and `PHASE_7D_07_SECURITY_REVIEW_CHECKLIST.md` (no dedicated threat-model doc). | NOT FOUND (dedicated threat-model artifact) | Search was by filename pattern in `documentation/`. |
| `documentation/TECHNICAL_PLAN.md:559` states "Threat Model Pra-Rilis: Sebelum implementasi produksi..." (planned). `:616` references AES-256-GCM/key-rotation threat model before production (TBD). `:707` lists threat model as Phase 0 deliverable. `:760` (TD-09 row) states threat model/production remain OPEN/TBD. | PARTIALLY VERIFIED | Threat-model requirement is documented as planned/TBD; not a completed reviewed threat model. |
| `documentation/PHASE_7D_07B_SECURITY_REVIEW_REPORT.md` (prior review) marked SEC-01/related items NOT REVIEWED/UNASSESSED due missing threat model evidence. | VERIFIED | Prior review evidence supports absence/incompleteness. |
| No abuse-case catalog, trust-boundary diagram, STRIDE table, or approved threat-model review record found. | NOT FOUND | Within inspected documentation scope. |

**CR-10.A conclusion:** Threat model is planned/referenced but no completed reviewed artifact found. **NOT FOUND (completed artifact) / PARTIALLY VERIFIED (planning references exist)**.

### B. Password handling

| Evidence | Classification | Notes |
|---|---|---|
| Static search in `BackEnd/src/**/*.js` for bcrypt/argon2/scrypt/pbkdf2/passwordHash/verifyPassword returned no password-hash implementation usage; matches were limited to redaction key names (`utils/audit.js`), env example field name, JWT weak-secret guard text (`utils/jwt.js`), and test strings. | VERIFIED (absence in inspected scope) | No password hashing/verification implementation evidence found. |
| `BackEnd/src/modules/auth/auth.routes.js:131-139` login accepts `identity/phone/email` and optional `password` (string, min length 1) but handler is gated TBD (`TD-08, TD-09, TD-16`) ? no auth logic. | PARTIALLY VERIFIED | Contract/validator scaffold exists; no password verification/storage. |
| `BackEnd/src/modules/auth/auth.routes.js:172-176,195` reset confirm requires `challengeId` + `newPassword` min length 8 but handler is gated TBD (`TD-08, TD-09`) ? no password update logic. | PARTIALLY VERIFIED | Minimal input validation only; no storage/hash/update workflow. |
| `BackEnd/src/utils/audit.js` includes password-related keys in sensitive-key denylist. | VERIFIED | Redaction hygiene exists for password-like fields. |
| `BackEnd/package.json` has no password-hashing dependency (deps: cors, dotenv, express, helmet, pg). | VERIFIED | No hash library dependency present. |
| No approved password policy document (complexity/history/lockout/storage parameters) found by filename search. | NOT FOUND | Policy may be discussed elsewhere; no dedicated approved artifact found. |

**CR-10.B conclusion:** No password hashing/verification/storage implementation evidence found. **PARTIALLY VERIFIED/NOT FOUND for implementation**.

### C. Password recovery

| Evidence | Classification | Notes |
|---|---|---|
| `BackEnd/src/modules/auth/auth.routes.js:156-176` defines `POST /auth/password/reset/request` with `identity/phone/email` validation; gated TBD (`TD-08, TD-09`). | VERIFIED | Route exists but gated; no workflow logic. |
| `BackEnd/src/modules/auth/auth.routes.js:178-195` defines `POST /auth/password/reset/confirm` with `challengeId` + `newPassword`; gated TBD (`TD-08, TD-09`). | VERIFIED | Route exists but gated; no verification/expiry/invalidation/audit workflow. |
| No recovery service/store/token-purpose binding/expiry/invalidation implementation found in `BackEnd/src`. | NOT FOUND | Static search/read scope. |
| 7D-03/7D-06 contain conceptual recovery/policy boundaries only (no operational workflow). | PARTIALLY VERIFIED | Conceptual references exist; not implementation evidence. |
| No reset email/SMS delivery path in backend (OTP provider stub fail-closed; no mail provider). | VERIFIED (static scope) | No external send implementation found. |

**CR-10.C conclusion:** Recovery/reset is validator+gated-endpoint scaffold only, not an implemented workflow. **PARTIALLY VERIFIED (scaffold) / NOT FOUND (implementation)**.

### D. Security design gaps

| Evidence | Classification | Notes |
|---|---|---|
| TD-08/TD-09 implementation blocked; D-05 requires threat model/password/recovery/audit controls before implementation (7D-06). | VERIFIED | Governance boundary documented. |
| OTP digit production value, account/source limits, session/token policy, recovery authority/evidence/escalation/privacy, audit retention/readers remain TBD/undecided (7D-06/7D-07D/7D-10). | VERIFIED | Open decisions remain. |
| No completed security specialist signoff / threat model / password policy approval artifact found. | NOT FOUND | In inspected docs. |

**CR-10.D conclusion:** Security design gaps remain open and unresolved. **VERIFIED**.

## 6. Evidence Matrix

| CR | Area | Evidence | Classification | Key references |
|---|---|---|---|---|
| CR-09 | Constant provenance | Demo auth constants/comments + Admin fixtures demo labels | PARTIALLY VERIFIED | `FrontEnd/pelanggan/lib/features/auth/data/demo_auth_repository.dart:4,27,36-38,115`; `FrontEnd/Admin/src/demo/adminDemoFixtures.js:1-6,31,54-80` |
| CR-09 | Privacy/synthetic fixtures | Phone/name-like demo constants exist; provenance undocumented; synthetic labels exist elsewhere | PARTIALLY VERIFIED | `demo_auth_repository.dart:37-38` (values redacted); `adminDemoFixtures.js` synthetic IDs/placeholders |
| CR-09 | Build/deploy isolation | Generic build scripts; manager default demo env; demo-disabled API client; no explicit prod/demo build isolation evidence | PARTIALLY VERIFIED / NOT FOUND (isolation proof) | `FrontEnd/Admin/package.json`, `FrontEnd/Manager/package.json`, `FrontEnd/Manager/src/config/env.js:1-4`, `FrontEnd/Manager/src/api/client.js:1-5`, `pubspec.yaml` files |
| CR-09 | OTP integration boundary | Backend OTP stub fail-closed + env stub-only + gated auth handlers + local demo OTP UI/source claim | VERIFIED (static scope) | `BackEnd/src/integrations/otp/otpProvider.js:1-12`, `integrations/index.js:6-8`, `config/env.js:150-157,176`, `auth.routes.js:72,93,107,139,154,176,195`, `login_otp_screen.dart:400,591` |
| CR-10 | Threat model | No dedicated threat-model file found; TECHNICAL_PLAN references are planned/TBD | NOT FOUND (completed) / PARTIALLY VERIFIED (planned refs) | `documentation/TECHNICAL_PLAN.md:559,616,707,760`; filename search in `documentation/` |
| CR-10 | Password handling | No hash/verify impl or hash lib; gated login/reset validators only; audit redacts password keys | PARTIALLY VERIFIED (scaffold/redaction) / NOT FOUND (impl) | `BackEnd/src/modules/auth/auth.routes.js:131-139,172-195`, `BackEnd/src/utils/audit.js:2-23`, `BackEnd/package.json`, static grep in `BackEnd/src/**/*.js` |
| CR-10 | Recovery workflow | Reset request/confirm routes exist but gated; no service/store/purpose/expiry/invalidation workflow | PARTIALLY VERIFIED (scaffold) / NOT FOUND (impl) | `BackEnd/src/modules/auth/auth.routes.js:156-195`, no matching service/store impl found |
| CR-10 | Security design gaps | TBDs and TD-08/TD-09 blocks remain; no specialist signoff/threat-model approval artifact found | VERIFIED | `documentation/PHASE_7D_06_OWNER_DECISION_RECORD_AND_CONSISTENCY_AUDIT.md`, `TECHNICAL_PLAN.md:760`, 7D-07B/07C/07D |

## 7. Supporting / Contradictory Evidence

**Supporting evidence (problem still open):**
- CR-09: personal-data-like demo constants exist (phone/name-shaped) without provenance documentation; build isolation not proven.
- CR-10: no completed threat model artifact; no password hash/verify implementation; recovery endpoints gated validator-only.

**Contradictory/mitigating evidence (not sufficient to close):**
- CR-09: explicit demo labels/no-SMS-no-WhatsApp-no-external-server claims in source/UI; Admin fixtures marked synthetic/no I/O; Manager API client hard-disabled in demo; backend OTP provider stub fail-closed and env blocks external providers.
- CR-10: audit utility redacts password/token/otp/secret keys; routes are gated fail-closed; TECHNICAL_PLAN/7D docs acknowledge required threat model/security work.

## 8. Missing Evidence

### CR-09 missing evidence
- Formal provenance record for demo constants (who created, when, synthetic generation method, confirmation not real-person data).
- Private review confirming phone/name-like demo constants are synthetic/non-real.
- Build/release isolation proof (separate demo vs operational build profiles/flavors/entrypoints/CI guards/artifact rules).
- Evidence that demo fixtures cannot be bundled/shipped into operational production artifacts.

### CR-10 missing evidence
- Completed threat model document (assets, actors, trust boundaries, entry points, auth flows, abuse cases, mitigations, residual risks) with review/approval record.
- Approved password policy (complexity, rotation/history if any, lockout, reset rules, storage parameters).
- Password hashing/verification implementation evidence (algorithm, params, storage, verification, reset update path) ? currently absent.
- Recovery workflow design/implementation evidence (identity verification, challenge purpose binding, expiry, one-time invalidation, audit events, authority/escalation/privacy controls).
- Security/backend specialist review signoff.

## 9. Open Risks

- **CR-09:** Unknown provenance of personal-data-like demo constants; possible accidental inclusion of demo data in non-demo artifacts (unproven either way).
- **CR-10:** Authentication security controls cannot be validated (no threat model, no password handling implementation, no recovery workflow). Any future implementation without these artifacts risks insecure design.

## 10. Recommended Corrective Actions (non-implementation)

- **CR-09:** Create provenance record for demo fixtures; replace/redact/review personal-data-like constants under authorized change; add explicit build flavor/env separation and release checklist proving demo isolation.
- **CR-10:** Produce approved threat model; define password policy and recovery workflow; implement only after Owner/gate authorization with security/backend review and tests.

## 11. Closure Evidence Still Required

- **CR-09:** provenance record + private confirmation + build/release isolation evidence + re-review.
- **CR-10:** threat model + approved password/recovery policy/workflow + implementation/test evidence (when authorized) + specialist signoff.

## 12. Limitations

- Static read-only inspection only. No runtime/build/test/deploy/DB/network verification.
- No external services contacted; no OTP sent.
- No sensitive constant values copied into this report.
- Filename search cannot prove a document never existed outside inspected paths/names.
- Worktree was already dirty before this phase (no clean baseline). No unrelated files modified/cleaned.

## 13. Reassessment Recommendations (separate, non-binding)

| CR | Recommendation | Rationale |
|---|---|---|
| CR-09 | **NEEDS MORE EVIDENCE** | Backend OTP is fail-closed (good), but demo constant provenance and build/deploy isolation are not sufficiently evidenced to close or mark safe. |
| CR-10 | **NEEDS MORE EVIDENCE** | No completed threat model artifact, no password hash/verify implementation, and no recovery workflow implementation evidence were found; planning references exist but are insufficient for closure. |

**No Owner decision recorded. No canonical status changed. CR-09/CR-10 remain UNASSESSED/OPEN.**

**PHASE 7D-12 COMBINED EVIDENCE INVESTIGATION COMPLETE ? OWNER DECISIONS PENDING ? FINDINGS REMAIN OPEN ? IMPLEMENTATION NOT AUTHORIZED**
