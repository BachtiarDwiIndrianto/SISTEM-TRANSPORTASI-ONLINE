# END-TO-END INTEGRATION READINESS PLAN (OJEK ONLINE)

**Project:** OJEK ONLINE
**Date:** 2026-12-16
**Mode:** Documentation-only planning (no runtime implementation, no DB, no auth activation, no secret/config changes)
**Status:** PLAN - NOT AUTHORIZED FOR IMPLEMENTATION BEYOND APPROVED GATES

## 1. Purpose

Provide a practical roadmap to move OJEK ONLINE from current scaffold/docs state to a real, end-to-end working app + website + backend + database, while preserving current Phase 8 gate boundaries.

## 2. Current baseline (verified, high-level)

| Component | Current state | Evidence (repo) | End-to-end status |
|---|---|---|---|
| Admin web (`FrontEnd/Admin`) | React/Vite app exists | `FrontEnd/Admin/package.json`, `src/main.jsx` | UI scaffold exists; API integration not evidenced |
| Manager web (`FrontEnd/Manager`) | React/Vite app exists | `FrontEnd/Manager/package.json`, `src/config/env.js` | UI scaffold exists; API integration not evidenced |
| Customer app (`FrontEnd/pelanggan`) | Flutter app exists | `lib/main.dart`, `lib/core/config/app_config.dart` (`http://10.0.2.2:3000/api/v1`) | App scaffold exists; full API/DB flow not evidenced |
| Driver app (`FrontEnd/driver`) | Flutter app exists | `lib/core/config/app_config.dart` (`http://10.0.2.2:3000/api/v1`) | App scaffold exists; full API/DB flow not evidenced |
| Backend (`BackEnd`) | Node/Express ESM scaffold exists | `src/app.js`, `src/server.js`, modules/routes/middlewares | API scaffold exists; many gates/blockers remain |
| Database | No real DB created/connected by this project phase | TD-16/TD17-01/TD-17 not cleared; draft SQL doc exists | NOT READY |

## 3. Target end-to-end definition (real)

A "real" end-to-end slice means:
1. UI (web/app) sends request to backend `/api/v1`.
2. Backend validates request and applies allowed business rules.
3. Backend reads/writes approved DB scope.
4. Backend returns real response (no fake success).
5. UI renders real response/error states.
6. Evidence exists (tests/logs/screenshots sanitized) for the slice.

## 4. Hard blockers (must not be bypassed)

- Phase 8 technical implementation: NOT AUTHORIZED (current).
- TD-16 PROPOSED / NOT APPROVED (physical schema approval required).
- TD17-01 PENDING (environment confirmation evidence required).
- TD-17 partial approvals only (migration/backup/restore/rollback evidence required).
- TD-08 / TD-09 BLOCKED (auth lifecycle deferred).
- CR-01..CR-12 OPEN; CR-09/CR-10 UNASSESSED; G01-G10 NOT MET; ISV PENDING.
- No secrets in repo/chat; no DB connection/activation without authorization.

## 5. Recommended implementation slices (after authorization)

### Slice 0 - Foundation (no gated auth/DB activation)
- Standardize API client config in Admin/Manager/Customer/Driver.
- Standardize error/loading/empty states.
- Confirm backend health/readiness contract is honest.
- Prepare env templates (no secrets committed).

**Exit:** all clients can call a non-gated endpoint in local dev.

### Slice 1 - Service Catalog read-only (best first real slice)
- DB: approve/execute Service Catalog slice only (TD-16/TD17-01/TD-17 satisfied).
- Backend: `GET /api/v1/service-catalog/services` (+ detail) backed by approved source.
- Admin: list/view catalog.
- Manager: read-only catalog/report reference (if applicable).
- Customer/Driver: load catalog for service selection/context.

**Exit:** real read flow works across backend + DB + web + apps.

### Slice 2 - Orders (limited, staged)
- Requires approved order schema, status rules, and non-auth-gated boundary decisions.
- Start with minimal create/read status flow only where authorized.

### Slice 3 - Payments/Wallet/Commission (simulation-only where approved)
- Keep Wallet simulation-only (Q-ODR-008).
- No real money/provider/gateway/settlement.

### Slice 4 - Auth/role enforcement (only if gates reopened)
- Only after Q-ODR-013/TD-08/TD-09 path is formally changed and approved.
- No password/OTP/session/token runtime before that.

## 6. Component-by-component action plan

### Admin web
- Add API base URL config (`VITE_API_BASE_URL`) and API client wrapper.
- Replace local/demo data for selected slice with backend calls.
- Handle 401/403/404/422/500/501 consistently.
- Keep Manager-like restrictions irrelevant; enforce Admin-only UI boundaries per approved matrix.

### Manager web
- Add read-only API client.
- Render only approved/read-only endpoints.
- CSV export only for MGR-003/004/005/006/007/010 when data exists and authorized.

### Customer app (Flutter)
- Centralize HTTP client using `AppConfig.apiBaseUrl`.
- Implement repository/service layer per feature slice.
- Map backend errors to UI states.
- Keep no-direct-DB rule.

### Driver app (Flutter)
- Same API/repository pattern as Customer.
- Driver-only flows must respect ownership/assignment boundaries.
- No document-content upload/storage implementation until approved.

### Backend
- Keep modular monolith.
- For each slice: schema validation -> controller -> service -> repository.
- Use DB repository only for approved slices; keep gates explicit.
- Add tests (node --test) for contract/validation/errors.

### Database
- Use smallest approved slice first (Service Catalog).
- Follow TD-16 package + TD17-01 evidence + TD-17 migration/rollback.
- Capture sanitized evidence; no secrets.

## 7. Supabase/Prisma decision (must be explicit)

Current project baseline documents MySQL. Supabase is PostgreSQL. Prisma can support Postgres, but switching DB engine is a **decision/architecture change** and affects TD-16/TD-17 evidence.

Choose one path (Owner/Architecture decision):
- **Path A (baseline-consistent):** MySQL + MySQL-compatible migration/client.
- **Path B (change request):** Supabase/PostgreSQL + Prisma; update TD-16 assumptions, env, migration plan, and evidence.

Do not mix paths silently.

## 8. Immediate next actions (documentation-first)

1. Owner confirms Path A or Path B (DB engine).
2. Owner confirms Slice 1 = Service Catalog read-only.
3. Complete/approve TD-16 package for Slice 1.
4. Complete TD17-01 evidence.
5. Complete TD-17 migration/backup/restore/rollback package.
6. Obtain written implementation authorization for Slice 1 only.
7. Execute Slice 1 (authorized executor), then verify end-to-end.

## 9. Definition of Ready for "real app/website" (Slice 1)

- [ ] DB engine decision recorded.
- [ ] TD-16 approved (Slice 1).
- [ ] TD17-01 accepted.
- [ ] TD-17 accepted.
- [ ] Implementation authorization written.
- [ ] Backend service-catalog endpoint implemented and tested.
- [ ] Admin/Manager/Customer/Driver can read catalog from backend.
- [ ] Sanitized evidence captured.

## 10. Boundary statement

This plan does not authorize implementation by itself. No gate is closed by this document. No DB was created/connected. No secrets were handled.
