# PHASE 8A - BACKEND FOUNDATION PLAN

**Project:** OJEK ONLINE  
**Phase:** 8A (Backend Foundation Planning)  
**Date:** 2026-12-15  
**Mode:** READ-ONLY TECHNICAL PLANNING + DOCUMENTATION  
**Status:** PHASE 8A BACKEND FOUNDATION PLANNING COMPLETE - DOCUMENTATION ONLY - TECHNICAL IMPLEMENTATION NOT AUTHORIZED

## 1. Executive Summary

Dokumen ini menyusun rancangan fondasi backend OJEK ONLINE berdasarkan keputusan Owner Phase 8 (OD-8-01 sampai OD-8-10) dan baseline Phase 7D/7C yang tercatat. Dokumen ini bersifat perencanaan dan dokumentasi saja.

Temuan utama (verified): repository sudah berisi scaffold backend Node.js/Express di `BackEnd/src` (routes, middlewares, config, utils, integrasi stub, db gate, test health). Keberadaan scaffold ini adalah fakta repository; dokumen ini tidak menilainya sebagai otorisasi implementasi Phase 8, tidak mengaktifkannya, dan tidak mengusulkan kelanjutan coding. OD-8-02 = LATER, sehingga P-8A-MIN tidak diotorisasi sebagai tugas coding.

Arah rancangan: backend modular monolith sebagai sumber kebenaran, API-first untuk 4 client (Customer, Driver, Admin, Manager), dengan batas keamanan/gate yang eksplisit. Domain dokumentasi kontrak API pertama untuk 8D adalah SERVICE CATALOG (OD-8-04). Auth/account lifecycle, Admin/Manager runtime, GPS/location ingestion, external matching, provider/integrasi eksternal, DDL/migration/persistence runtime, dan health endpoint P-8A-MIN tetap di luar scope implementasi.

## 2. Verified Current Repository State

### 2.1 Verification method and limits

- Pemeriksaan read-only pada struktur repository dan file sumber yang relevan.
- Tidak ada test/build/server/database/deployment yang dijalankan.
- Tidak ada nilai secret/credential yang dibaca atau disalin. `.env` tidak ada (verified); `.env.example` ada (verified, isi tidak dikutip).
- Worktree dirty sebelum task ini (284 entri pada snapshot sebelum Phase 8A); baseline dirty dipertahankan.

### 2.2 Verified / Proposed / Unknown matrix

| Area | Status | Evidence (verified) | Notes |
|---|---|---|---|
| Git repository | Verified | Root contains `.git`, `BackEnd`, `FrontEnd`, `documentation` | Dirty worktree (pre-existing). |
| Backend package manifest | Verified | `BackEnd/package.json` (`ojek-online-backend`, `type: module`, scripts: start/dev/check/test) | Dependencies declared: express, cors, helmet, dotenv. No install/run performed. |
| Backend entrypoint | Verified | `BackEnd/src/server.js`, `BackEnd/src/app.js` | `server.js` loads env and listens; `app.js` wires middlewares/routes/integrations/db client. |
| Config loader | Verified | `BackEnd/src/config/env.js`, `BackEnd/src/config/constants.js` | Env validation exists in code; this document does not treat it as security approval. |
| Env files | Verified | `BackEnd/.env.example` exists; `BackEnd/.env` does not exist | No secret values inspected. |
| Middleware scaffold | Verified | `middlewares/requestId.js`, `requestLogger.js`, `security.js`, `validate.js`, `rateLimiter.js`, `authenticate.js`, `authorize.js`, `errorHandler.js`, `gatedFeature.js` | Presence verified; completeness/security adequacy unknown/pending review. |
| Route modules | Verified | 18 route files under `BackEnd/src/modules/*` (health, auth, customers, drivers, vehicles, locations, pricing, orders, matching, trips, payments, payouts, ratings, earnings, notifications, admin, cancellations, cr001) | Presence verified; runtime behavior not executed/approved. |
| Health route behavior | Verified (code read) | `modules/health/health.routes.js` returns health payload and readiness fields from db/integration/migration status | OD-8-03 = NO means static health endpoint is not approved for future P-8A-MIN proposal at this time; existing code presence is recorded as repository fact only. |
| Auth/role middleware | Verified (code read) | `authenticate.js` checks Bearer/JWT config/session revocation hook; `authorize.js` has role/client-type/manager-read-only/self-or-admin guards | TD-08/TD-09 remain IMPLEMENTATION BLOCKED; D-01..D-05 limits remain. No auth runtime authorization. |
| DB gate client | Verified (code read) | `db/databaseClient.js` returns inactive status and throws `DATABASE_NOT_ACTIVE`/`MIGRATION_TOOL_NOT_CONFIGURED`; gates reference TD-16/TD-17 | No DB connection active. |
| Migration/schema manifests | Verified (code read) | `db/migrationPlan.js`, `db/schemaManifest.js` | Planning manifests only; no DDL/migration executed. |
| Integrations | Verified (code read) | `integrations/index.js` and otp/maps/notifications/storage stubs | Stubs/inactive descriptors; no external provider selected/active (OD-8-10). |
| Utilities | Verified | `utils/apiResponse.js`, `audit.js`, `idempotency.js`, `jwt.js`, `logger.js`, `validators.js` | `audit.js` provides redaction/buildAuditEntry helper; not an operational audit trail. |
| Tests | Verified | `BackEnd/src/tests/health.test.js`, `api-validation.test.js` | Test files exist; not executed in this task. |
| Frontend clients | Verified (structure) | `FrontEnd/Admin`, `FrontEnd/driver`, `FrontEnd/Manager`, `FrontEnd/pelanggan` | Frontend internals not audited in this Phase 8A planning pass. |
| Database physical schema / migration execution | Unknown / Not approved | No executed migration evidence reviewed; TD-16/TD-17 not satisfied | TD-16 PROPOSED/NOT APPROVED; TD-17 partial/TBD/BLOCKED; TD17-01 PENDING. |
| Runtime auth/session/OTP behavior | Unknown / Blocked | Code scaffold exists but not authorized/validated for use | TD-08/TD-09 IMPLEMENTATION BLOCKED; CR-01..CR-12 OPEN. |
| Production/deployment config | Unknown | No deployment artifacts reviewed | Out of scope; no authorization. |

## 3. Architecture Principles

1. **Backend as system of record.** Backend owns business rules, validation, authorization decisions, state transitions, and audit-relevant event definitions. Frontend clients render and collect input only.
2. **API-only client access.** Customer, Driver, Admin, Manager communicate through backend API. No frontend direct MySQL access.
3. **Modular monolith first.** Single deployable backend with explicit module boundaries; no premature microservice split.
4. **Layered boundaries.** Transport (routes/middleware) -> application/service logic -> data access/integration adapters. Routes must not contain SQL or provider SDK logic.
5. **Deny by default for gated capabilities.** Features blocked by Owner decision/gate remain disabled (501/403/gated response pattern) until explicitly authorized.
6. **Least privilege and read-only Manager.** Manager access is read-only by design (D-04 / TD-10 boundary).
7. **No secret leakage.** No stack traces/secrets/tokens/OTP/PII in responses or logs.
8. **Documentation before implementation.** Planning artifacts (8A/8D/8B/8E) must be consistent before any implementation proposal.
9. **Decision-gate integrity.** D-01..D-05, TD/CR/G statuses are constraints, not implementation backlog items to bypass.

## 4. Proposed Backend Architecture

### 4.1 Architecture style

- **Style:** Modular monolith (Node.js + Express, aligned with existing scaffold).
- **Rationale:** Small team/project scope, shared domain model, simpler transactional boundaries, lower operational overhead than distributed services.
- **Non-goal:** Microservices, event bus, external queue/workers, or provider integrations in Phase 8 initial scope.

### 4.2 Boundary diagram (planning)

```mermaid
flowchart LR
  C[Customer App] -->|HTTPS API| API[Backend API / Modular Monolith]
  D[Driver App] -->|HTTPS API| API
  A[Admin Web] -->|HTTPS API| API
  M[Manager Web\nRead-only] -->|HTTPS API| API

  subgraph API[Backend Modular Monolith]
    T[Transport: routes + middleware]
    S[Application: module services/use-cases]
    R[Data Access: repositories]
    X[Integration Adapters: gated/stub]
  end

  T --> S --> R
  S --> X
  R -. blocked until TD-16/TD-17/TD17-01 .-> DB[(MySQL - not connected)]
  X -. no provider activation (OD-8-10) .-> EXT[(External Providers - inactive)]
```

### 4.3 Module boundaries

| Layer | Responsibility | Must not do |
|---|---|---|
| Transport (`routes`, `middlewares`) | HTTP parsing, request context, validation invocation, auth/role gate invocation, response envelope | Business decisions, SQL, provider calls, secret handling beyond config reference |
| Application/service (`modules/*` service/use-case layer - proposed) | Business rules, state transitions, permission checks by use-case, orchestration | Direct Express response formatting details beyond mapped errors, direct DB driver calls scattered across routes |
| Data access (`repositories`/`db` - proposed/gated) | Query/transaction mapping, persistence boundaries | HTTP concerns, role policy decisions, external provider calls |
| Integration adapters (`integrations/*`) | Isolated provider interfaces, disabled/stub behavior when gated | Leaking provider details into routes; activating providers without decision |
| Shared (`utils`, `config`, `contracts`) | Pure helpers, config schema, error contracts, response helpers | Hidden side effects, cross-module state mutation |

### 4.4 Dependency rules

- `routes` may depend on `middlewares`, module services, validators, response contracts.
- `middlewares` may depend on `config`, `utils`, error contracts; auth middleware may depend on token/session verification ports (not direct DB until authorized).
- `services` may depend on repositories/ports, domain validators, audit/logger ports.
- `repositories` may depend on `db` client/transaction helper only.
- `integrations` may depend on config and provider interfaces only; no route imports integration internals.
- No circular module dependencies. No frontend-to-DB path.

## 5. Proposed Folder Structure

Struktur ini adalah usulan perencanaan untuk evaluasi Owner/arsitektur. Tidak ada folder/file source code yang dibuat oleh task ini.

```text
BackEnd/
  src/
    app/                    # app composition/bootstrap (proposed split)
    server/                 # process entry/lifecycle (proposed split)
    config/                 # env schema, constants, config index
    contracts/              # response/error/pagination contract definitions (proposed)
    middlewares/            # transport concerns
    modules/
      health/
      service-catalog/      # first 8D contract domain (docs-first)
      auth/                 # gated
      customers/
      drivers/
      vehicles/
      locations/            # out of initial scope for runtime
      pricing/
      orders/
      matching/             # external matching out of initial scope
      trips/
      payments/
      payouts/
      ratings/
      earnings/
      notifications/        # external providers inactive
      admin/               # deferred
      manager/             # deferred, read-only
      cancellations/
    db/                     # gated until TD-16/TD-17/TD17-01
    integrations/           # stubs/adapters, inactive by default
    utils/                  # pure/shared helpers
    tests/                  # test layout (not executed/created now)
  .env.example              # template only (proposed governance; not changed now)
```

Catatan: struktur existing saat ini sudah dekat dengan pola ini; perencanaan ini hanya merapikan batas tanggung jawab. Tidak ada aksi refactor.

## 6. Module Responsibility Matrix

| Module/Area | Responsibility | Allowed dependencies | Forbidden / gated |
|---|---|---|---|
| `app` / bootstrap | Compose app, register middleware/routes, inject dependencies | config, middlewares, routes, db/integration factories | Starting side effects beyond explicit server entry; hidden provider activation |
| `config` | Parse/validate env, expose typed config, defaults policy | dotenv (existing), constants | Reading/printing secrets; production defaults that bypass gates |
| `middlewares/requestId` | Correlation/request ID attach | utils | PII logging |
| `middlewares/requestLogger` | Structured request log (safe fields) | logger/util | Body/secret/OTP/token logging |
| `middlewares/security` | Helmet/CORS/origin policy | config | Over-permissive CORS defaults for production |
| `middlewares/validate` | Schema/input validation bridge | validators/contracts | Business-rule authorization decisions |
| `middlewares/rateLimiter` | Abuse throttling baseline | config | Claiming CR-03 fully closed without evidence |
| `middlewares/authenticate` | Token/session verification boundary | config, jwt util, session revocation port | Active auth runtime before TD-08/TD-09 decisions/gates; secret issuance |
| `middlewares/authorize` | Role/client-type/manager-read-only/ownership checks (conceptual boundary) | constants | Admin/Manager runtime expansion before TD-10/TD-26/TD-29; treating this as final permission matrix or complete enforcement |
| `middlewares/errorHandler` | Normalize errors to safe envelope | contracts/logger | Stack trace/secret leakage |
| `modules/health` | Liveness/readiness contract (planning) | db/integration status ports | OD-8-03: no health endpoint approved for future P-8A-MIN proposal now; no sensitive details |
| `modules/service-catalog` (8D first domain) | Service catalog contract docs/planning; read model definition | contracts, pricing/service catalog constants | Runtime endpoint/DB/auth/provider implementation; admin mutation |
| `modules/auth` | Registration/login/OTP/session contract boundary (gated) | auth policy decisions | Any runtime implementation before TD-08/TD-09 + required CR evidence |
| `modules/admin` / `manager` | Admin ops / Manager read-only contracts (gated) | TD-10/TD-26/TD-29 decisions | Any runtime implementation before decisions/gates; Manager mutation of operational data |
| `modules/locations/matching` | Location/matching domain boundary | product/security/privacy decisions | GPS ingestion/external matching in initial scope (OD-8-05) |
| `db` | Connection lifecycle, migration status port (gated) | config | Any DB connect/DDL/migration/seed before TD-16/TD-17/TD17-01 |
| `integrations` | Provider adapters/stubs | config/contracts | Provider selection/activation (OD-8-10), outbound traffic |
| `utils/audit` | Redaction + audit event shape helper | none | Treating helper as complete operational audit trail |
| `tests` | Unit/integration/contract/security/regression layout | test runner | Execution in this task; real secrets/PII |

Catatan: matriks ini adalah rancangan konseptual batas modul. Ini bukan permission matrix final dan bukan bukti enforcement authorization yang aman/lengkap.

## 7. Configuration Strategy

### 7.1 Environment separation

| Environment | Purpose | Data/side effects | Status |
|---|---|---|---|
| `development` | Local developer feedback | No real provider; no production secrets; DB disabled by default | Proposed policy |
| `test` | Automated tests | Isolated test config; no real external side effects | Proposed policy |
| `production` | Real runtime (future) | Only after gates/approvals/ops readiness | Not authorized now |

### 7.2 Configuration principles

- Single config loader validates and normalizes env values at startup (fail fast on invalid config).
- `.env.example` is template only (no secrets). `.env` is local/runtime secret carrier and must not be committed.
- No secret values in docs, logs, error responses, or tickets.
- Defaults: safe-by-default. Any risky capability defaults to disabled (DB, providers, auth runtime features).
- Config groups (proposed): app, logging, cors/security, rate limit, db (gated), auth (gated), integrations (gated), feature gates.
- Production-specific values (secrets, issuer/audience/origins, DB creds, provider creds) are TBD/Owner/Ops controlled and never invented.

### 7.3 Startup validation (proposed)

- Validate types/ranges/enums (port, node env, log level, booleans, integers).
- Validate required combinations only when feature is enabled (e.g., DB config required only when DB gate is explicitly enabled; auth secrets required only when auth gate is explicitly enabled).
- Reject unsafe production config (missing secrets, wildcard CORS in prod, debug logging with sensitive payload risk) when production mode is ever authorized.
- Do not enable gated features by fallback defaults.

### 7.4 Secret management

- Secrets (JWT secrets, DB password, provider keys) are runtime secrets, not source-controlled.
- Rotation/revocation procedures: TBD (needs Ops/Security decision).
- Access: least privilege; no secret access requested in this planning task.

## 8. Middleware Strategy

| Middleware | Purpose | Planning status | Gate/decision note |
|---|---|---|---|
| Request ID / correlation ID | Trace request across logs/errors | Can be planned now (standard) | No PII in IDs. |
| Request logging | Structured access log with safe fields | Can be planned now | Must redact/omit sensitive data; not audit trail. |
| Security headers (Helmet) | Baseline HTTP hardening | Can be planned now | CSP/connectivity must be reviewed for real clients before prod. |
| CORS | Restrict browser origins | Can be planned now (policy) | Allowed origins must be explicit per environment. |
| JSON/body parsing limits | Prevent oversized/invalid payload issues | Can be planned now | Error envelope must remain safe. |
| Input validation | Reject malformed input early | Can be planned now | Schema source of truth must align with 8D contracts. |
| Centralized error handler | Consistent safe errors | Can be planned now | No stack traces/secrets/OTP/PII. |
| Not-found handler | Consistent 404 envelope | Can be planned now | No path echoing beyond safe behavior. |
| Rate limiting | Abuse baseline | Can be planned now (baseline) | CR-03 still OPEN; thresholds/policies need evidence/review. |
| Authentication | Verify identity/session token | Blocked for runtime implementation/activation | TD-08/TD-09 IMPLEMENTATION BLOCKED; D-01..D-05 unchanged. |
| Authorization (role/client/ownership) | Enforce access boundaries | Partially plannable, runtime blocked for gated domains | TD-10/TD-26/TD-29 unresolved; Manager read-only must remain. |
| Idempotency enforcement | Prevent duplicate side effects | Plannable as standard; apply per operation | Storage/TTL semantics TBD; no DB-backed runtime before gates. |
| Audit event middleware/hooks | Capture security-relevant events | Plannable as boundary only | Audit trail completeness is TBD; existing helper is not sufficient evidence. |

## 9. Error Handling Standard

### 9.1 Error response envelope (proposed standard)

```json
{
  "error": {
    "code": "STRING_CODE",
    "message": "Pesan aman untuk klien",
    "details": []
  },
  "requestId": "req_..."
}
```

Rules:
- `code` is stable, machine-readable.
- `message` is safe, user-appropriate, and non-sensitive.
- `details` contains field-level validation info only when safe.
- `requestId` always present for support tracing.

### 9.2 Error categories and HTTP mapping (principle-based, not final per endpoint)

Jangan menetapkan satu status HTTP universal untuk semua kondisi gated. Pemetaan final ditetapkan per endpoint/kontrak pada Phase 8D sesuai kontrak dan keadaan aktual.

Prinsip mapping:
- `401`: autentikasi tidak tersedia/valid untuk permintaan yang membutuhkan identitas.
- `403`: akses ditolak karena kewenangan.
- `404`: resource tidak ditemukan.
- `409`: konflik keadaan atau state transition.
- `422`: semantic validation yang sesuai kontrak (bukan status umum untuk fitur gated).
- `429`: rate limit terlampaui.
- `500`: kesalahan internal yang tidak terduga.
- `501`: kemampuan memang belum didukung oleh server.
- `503`: layanan sementara tidak tersedia atau belum siap.

Bedakan: unsupported capability, forbidden access, dan temporarily unavailable.

| Category / condition | Example code | Candidate HTTP (per contract/state) | Notes |
|---|---|---:|---|
| Validation / malformed request | `VALIDATION_ERROR`, `INVALID_JSON` | 400 | Field/path-safe details only. |
| Semantic validation (contract-specific) | `SEMANTIC_VALIDATION_FAILED` (example) | 422 | Only when contract defines semantic validation; not a generic gated-feature status. |
| Authentication required/invalid | `UNAUTHORIZED`, `TOKEN_INVALID` | 401 | Identity missing/invalid for endpoint requiring identity. |
| Auth capability not configured/supported by decision | `AUTH_NOT_CONFIGURED` | 501 or 503 (TBD per endpoint/contract) | Use 501 when capability is not supported; use 503 only when temporarily unavailable/not ready. Final mapping in 8D. |
| Authorization denied | `FORBIDDEN`, `CLIENT_TYPE_FORBIDDEN`, `MANAGER_READ_ONLY` | 403 | Manager cannot mutate operational data. |
| Not found | `NOT_FOUND` | 404 | No resource leakage. |
| Conflict/state | `CONFLICT`, `INVALID_STATE_TRANSITION` | 409 | Domain-specific codes TBD per contract. |
| Rate limit | `RATE_LIMITED` | 429 | Retry-After when safe. |
| Payload/format | `PAYLOAD_TOO_LARGE`, `UNSUPPORTED_MEDIA_TYPE` | 413/415 | Safe generic message. |
| Gated/blocked dependency (DB/integration/feature) | `DATABASE_NOT_ACTIVE`, `FEATURE_GATED_TBD`, `RULES_NOT_CONFIGURED` | 501 or 503 (TBD per endpoint/contract) | Map by actual condition: unsupported capability vs temporarily unavailable. Must not default to 422. Include gate reference when applicable. |
| Internal | `INTERNAL_SERVER_ERROR` | 500 | No stack trace/secret/internal query detail. |

### 9.3 Logging and disclosure rules

- Never expose stack traces, SQL, secrets, tokens, OTPs, cookies, or PII in responses.
- Internal logs may include `requestId`, error code, safe metadata; sensitive fields redacted.
- Unknown errors map to generic 500 response.

## 10. Logging and Observability

### 10.1 Log structure (proposed)

Minimum structured fields:
- `timestamp` (ISO-8601)
- `level`
- `event`
- `service` (`ojek-online-backend`)
- `env`
- `requestId` / `correlationId`
- `actorRole` / `actorId` (only when available and safe)
- `method`, `pathTemplate` (not raw query with sensitive values), `statusCode`, `durationMs`
- `errorCode` (for failures)

### 10.2 Levels

- `error`: unexpected failure or blocked operation requiring attention.
- `warn`: gated/denied/suspicious but handled condition.
- `info`: lifecycle and normal request/audit events.
- `debug`: development diagnostics only; disabled by default in production; never log secrets/PII.

### 10.3 Redaction and audit boundary

- Redaction baseline must cover password/OTP/token/secret/cookie/authorization/identity document numbers (existing helper is a starting reference, not approval).
- Audit events (proposed boundary): auth attempts, role-denied access, admin actions, state transitions, payment/payout actions, data export attempts. 
- Current state: `utils/audit.js` can shape/redact entries; there is no verified operational audit sink/retention/query/alerting pipeline. Therefore audit trail is **TBD / NOT VERIFIED**.

### 10.4 Retention and access

- Log retention period: TBD (Owner/Ops/Compliance decision).
- Log access control: TBD (least privilege, role-bound).
- PII in logs: avoid by default; where unavoidable, redact/minimize.

## 11. API Foundation Standards

### 11.1 General standards (8A baseline for 8D)

- **Base path/versioning:** `/api/v1` prefix; breaking changes require new version.
- **Resource naming:** plural nouns, kebab-case paths, stable IDs.
- **Methods:** GET read, POST create/action, PATCH partial update, PUT full replace only when justified, DELETE only when policy allows.
- **Response envelope (success):** `{ data, meta }` with `meta.requestId`; list responses include pagination meta.
- **Error envelope:** see Section 9.
- **Pagination:** cursor or page-based TBD per endpoint; default and max limits required; never unbounded list.
- **Filtering/sorting:** explicit allow-list per endpoint; unknown filters rejected or ignored by documented rule (decision TBD, prefer reject).
- **Validation:** request body/query/params validated at transport boundary; business validation in service layer.
- **Idempotency:** required for create/payment-like/side-effect operations (e.g., order create, payment callbacks/actions) where duplicates are risky; key mechanism TBD.
- **Auth boundary:** no auth runtime implementation now; contracts must mark auth requirements as gated where applicable.
- **Manager read-only:** Manager endpoints are read-only for operational data (no mutation of operational state). CSV export is permitted only for approved Manager analytics/report screens that have available data (MGR-003, MGR-004, MGR-005, MGR-006, MGR-007, MGR-010 when available/implemented). CSV must contain only data that is actually available and displayed/authorized; no fabricated rows or totals. Export is data copying, not operational data mutation. Export implementation remains pending appropriate scope and implementation authorization.

### 11.2 First 8D contract domain (OD-8-04)

**SERVICE CATALOG** is the first API contract documentation domain.

Planning constraints for Service Catalog draft:
- Documentation/contract drafting only (no runtime endpoint, no DB access/persistence, no auth/authz runtime, no admin-managed catalog mutations).
- Use existing canonical service list as reference only (`SERVICE_CATALOG` constants) while marking runtime availability/management as gated/TBD.
- No pricing/operational behavior beyond already documented baseline; pricing rules remain draft/gated.
- 8D must align with 8A standards and return inconsistencies to 8A (iterative).

### 11.3 Deferred/gated contract areas

- Auth/account lifecycle contracts: draft-only boundaries may be mapped later, but implementation deferred (OD-8-08, TD-08/TD-09).
- Admin/Manager contracts: deferred (OD-8-09, TD-10/TD-26/TD-29).
- GPS/location ingestion and external matching: outside initial scope (OD-8-05).
- External provider integrations: unselected/inactive (OD-8-10).

## 12. Testing Strategy

| Level | Purpose | Scope (planning) | Preconditions / gate |
|---|---|---|---|
| Unit | Validate pure logic (validators, mappers, error mapping, config parsing) | Isolated functions/modules | No DB/provider/runtime side effects. |
| Integration | Validate module wiring (route -> middleware -> service -> repository port) | In-process app with mocked/gated ports | No real DB/provider; env isolated. |
| API contract | Validate request/response envelope, status codes, validation errors | Service Catalog first (docs -> contract tests later) | Contract approved for testing scope; no runtime auth/DB side effects unless separately authorized. |
| Security | AuthZ boundaries, input abuse, rate limit behavior, redaction, error leakage | Gated scenarios documented first | TD-08/TD-09/TD-10/TD-26/TD-29 constraints; no claim of closure. |
| Regression | Prevent reintroduction of fixed defects | Focused on approved scope only | Requires approved implementation scope first. |

Strategy rules:
- No tests executed in this planning task.
- Test data must be synthetic/non-PII.
- Test environments isolated from production; no real provider calls.
- Any future test implementation requires separate authorization/scope.

## 13. Security and Authorization Boundaries

### 13.1 Current gate/decision constraints (must remain visible)

- CR-01 through CR-12: OPEN.
- CR-09 / CR-10: UNASSESSED / NEEDS MORE EVIDENCE.
- G01-G10: NOT MET.
- TD-08 / TD-09: IMPLEMENTATION BLOCKED.
- TD-10 / TD-26 / TD-29: unresolved.
- TD-16: PROPOSED / NOT APPROVED.
- TD-17 partial approvals only; TD17-01: PENDING - ENVIRONMENT CONFIRMATION REQUIRED.
- Independent specialist validation: PENDING.
- D-01..D-05: unchanged and limited as recorded.
- OD-8-01..OD-8-10: recorded; planning-only authorization, no implementation authorization.

### 13.2 Authorization boundary model (conceptual planning draft)

Tabel berikut adalah rancangan konseptual boundary akses. Ini bukan permission matrix final dan bukan bukti bahwa middleware authorization sudah aman atau lengkap. Role provisioning, permission matrix, ownership enforcement, dan Manager read-only runtime enforcement tetap menunggu keputusan/gate relevan. TD-10, TD-26, dan TD-29 tetap unresolved.

| Actor | Access boundary (conceptual planning draft) | Status |
|---|---|---|
| Customer | Own-profile and own-order/trip actions only when authenticated and authorized | Auth runtime deferred/blocked. |
| Driver | Own-profile/vehicle/availability/order actions only when authenticated and authorized | Auth runtime deferred/blocked. |
| Admin | Operational actions by explicit permission model (not final) | Deferred until TD-10/TD-26/TD-29 resolved. |
| Manager | Read-only access to operational data; no mutation of operational data. CSV export is permitted only for approved analytics/report screens with available data (MGR-003, MGR-004, MGR-005, MGR-006, MGR-007, MGR-010 when available/implemented); export copies available/authorized data only (no fabricated rows/totals) and is not an operational-data mutation. Export implementation remains pending appropriate scope and implementation authorization. | Read-only boundary mandatory; implementation deferred. |
| Public/unauthenticated | Only explicitly approved non-sensitive endpoints | No health endpoint approved for P-8A-MIN (OD-8-03 = NO). |

### 13.3 Security controls (planning baseline)

- Input validation and payload size limits.
- CORS allow-list.
- Security headers.
- Rate limiting baseline (not CR-03 closure evidence).
- Safe error handling and redaction.
- Idempotency for side-effect operations (design).
- Audit event taxonomy (design only).
- Secrets/config separation and least privilege.
- Authorization design controls (conceptual only): deny-by-default, role/client checks, ownership checks, and Manager read-only guard. These are planning controls, not proof of complete or secure runtime enforcement; role provisioning/permission matrix/ownership enforcement/Manager read-only runtime enforcement remain pending relevant decisions/gates (TD-10/TD-26/TD-29).

## 14. Dependencies and Decision Gates

| Dependency | Why it matters | Status | Impact on 8A/8D/8B/8E |
|---|---|---|---|
| OD-8-01 YES | Authorizes planning/documentation 8A-8E | Recorded | 8A planning may proceed (docs only). |
| OD-8-02 LATER | P-8A-MIN not approved for implementation | Recorded | No coding task may start. |
| OD-8-03 NO | Health endpoint not approved for future P-8A-MIN | Recorded | Do not include in implementation proposal. |
| OD-8-04 SERVICE CATALOG | First 8D contract domain | Recorded | 8D starts with Service Catalog draft docs. |
| OD-8-05 YES | GPS/location ingestion and external matching outside initial scope | Recorded | Exclude from initial contracts/runtime planning. |
| OD-8-06 YES | Prioritize TD-16 physical-schema review package (docs only) | Recorded | 8B can prioritize TD-16 review package. |
| OD-8-07 YES (Q-ODR-016 custodian recorded) | Custodian coordination for TD17-01 | Recorded | Bachtiar Dwi Indrianto recorded for coordination/environment confirmation only; TD17-01 environment evidence remains PENDING. Appointment is not environment evidence acceptance. |
| OD-8-08 YES | Auth/account lifecycle deferred | Recorded | No auth runtime implementation planning as executable work. |
| OD-8-09 YES | Admin/Manager deferred | Recorded | No admin/manager runtime implementation planning as executable work. |
| OD-8-10 YES | External providers/integrations inactive | Recorded | No provider selection/activation. |
| TD-08 / TD-09 | Auth/session/OTP/password gates | IMPLEMENTATION BLOCKED | Blocks auth runtime and related persistence. |
| TD-10 / TD-26 / TD-29 | Role/permission/provisioning/MFA | Unresolved | Blocks admin/manager authorization design finalization. |
| TD-16 / TD-17 / TD17-01 | Physical schema/migration/environment gate | Not approved / partial / pending | Blocks DB implementation. |
| TD-18 / TD-19 / TD-23 / TD-28 | Notification/privacy/metrics/lifecycle | TBD/conditional | Blocks related domain implementation. |
| CR-01..CR-12, G01-G10 | Evidence acceptance/specialist validation | OPEN / NOT MET / PENDING | No closure assumptions. |

## 15. Risks and Open Questions

### 15.1 Risks

| Risk | Impact | Mitigation (planning) |
|---|---|---|
| Existing scaffold mistaken as implementation authorization | Gate bypass / scope creep | Keep OD-8-02 LATER and explicit non-authorization statement visible. |
| 8A/8D drift (standards vs contracts) | Inconsistent API design | Use iterative 8A<->8D loop; Service Catalog first. |
| Gated auth/db code paths treated as ready | Security/data risk | Keep TD-08/TD-09/TD-16/TD-17 status visible; no runtime activation. |
| Logging/audit assumptions | False compliance confidence | Mark audit trail as TBD/not verified; define taxonomy separately. |
| Dirty worktree contamination | Wrong attribution of changes | Record before/after git status and only target file. |

### 15.2 Open questions / TBD

- TD17-01 environment confirmation evidence remains PENDING; the custodian is recorded by Q-ODR-016. Custodian appointment does not constitute environment confirmation or acceptance.
- Which Service Catalog fields are contract-stable for 8D draft (name/code/availability/description/pricing references)? (Needs Owner/Product decision)
- Error code catalog ownership and versioning process? (Needs Owner/Tech Lead decision)
- Pagination style default (cursor vs page) for list endpoints? (Needs 8A/8D decision)
- Idempotency storage strategy when DB is not yet authorized? (TBD; no runtime impl now)
- Log retention period and access policy? (TBD)
- Rate-limit thresholds beyond baseline and per-endpoint policy? (TBD / CR-03 context)

## 16. Recommended Implementation Sequence (planning only)

This sequence is planning guidance only. It does **not** authorize implementation.

1. **8A (this document):** finalize backend foundation standards and boundaries.
2. **8D (docs first, Service Catalog):** draft Service Catalog API contract using 8A standards; feed inconsistencies back to 8A.
3. **8B (parallel, docs only):** TD-16 physical-schema review package (conceptual-to-physical review), with gate boundaries.
4. **8E (parallel, docs only):** security foundation checklist and evidence map (no runtime changes).
5. **Owner review checkpoint:** confirm 8A/8D consistency and decide whether to create a separate written implementation-authorization proposal for P-8A-MIN.
6. **Only if separately authorized later:** P-8A-MIN proposal may be evaluated; OD-8-03 remains NO (no health endpoint) unless Owner changes decision explicitly.

## 17. Acceptance Criteria for Phase 8A

| Criterion | Result | Evidence |
|---|---|---|
| Repository state distinguished as verified/proposed/unknown | PASS | Section 2.2 |
| Architecture and module responsibility boundaries documented | PASS | Sections 3-6 |
| Config, middleware, error handling, logging, API standards, testing strategies documented | PASS | Sections 7-12 |
| Dependencies and decision gates mapped | PASS | Section 14 |
| No conflict with Owner Decision Record OD-8-01..OD-8-10 | PASS | Sections 1,2,4,11,13,14,16,19 |
| Service Catalog set as first 8D API documentation domain | PASS | Sections 1,11.2,16 |
| No Phase 7D gate treated as automatically complete | PASS | Sections 2,13,14,19 |
| No technical implementation authorization implied | PASS | Status, Sections 16,19 |

## 18. Owner Decisions Required

Tidak ada keputusan OD-8-01 sampai OD-8-10 yang dibuka ulang. Q-ODR-016 mencatat Bachtiar Dwi Indrianto sebagai custodian koordinasi/konfirmasi lingkungan TD17-01 saja. Bukti konfirmasi lingkungan TD17-01 tetap PENDING; pencatatan custodian bukan bukti atau penerimaan konfirmasi lingkungan.

| ID | Decision needed | Why |
|---|---|---|
| 8A-OD-01 | Prepare and submit TD17-01 environment confirmation evidence for review | Custodian recorded under Q-ODR-016; environment evidence and acceptance remain PENDING. |
| 8A-OD-02 | Confirm 8D Service Catalog draft fields/scope boundary (contract-only) | Prevents contract drift into pricing/ops/admin mutation. |
| 8A-OD-03 | Confirm API error code catalog ownership and change-control process | Needed for 8D consistency. |
| 8A-OD-04 | Confirm pagination default (cursor/page), default limit, and max limit policy | Needed before contract drafting. |
| 8A-OD-05 | Confirm log retention/access owner and policy placeholder | Security/ops evidence readiness. |

## 19. Explicit Non-Authorization Statement

- This Phase 8A document is planning/documentation only.
- No source code, folder structure, dependency, env file, DDL, migration, seed, schema, or runtime configuration was created or changed by this task.
- No tests, build, server, database, or deployment were executed.
- No authentication, authorization, OTP, payment, GPS, or external integration was activated.
- OD-8-01 authorizes Phase 8 planning/documentation (limited). OD-8-02 = LATER; P-8A-MIN is not approved for implementation.
- OD-8-03 = NO: static health endpoint is not approved for future P-8A-MIN proposal at this time.
- D-01..D-05, CR-01..CR-12, G01-G10, TD-08/TD-09/TD-10/TD-16/TD-17/TD17-01/TD-26/TD-29 and other recorded gate statuses remain unchanged.

**Final status:** PHASE 8A BACKEND FOUNDATION PLANNING COMPLETE - DOCUMENTATION ONLY - TECHNICAL IMPLEMENTATION NOT AUTHORIZED
