# BACKEND SERVICE CATALOG MODULE PLAN (Backend-Only, Documentation)

**Project:** OJEK ONLINE
**Date:** 2026-12-16
**Mode:** Documentation/planning only (no runtime implementation, no DB, no auth activation)
**Status:** PROPOSED PLAN - NOT AUTHORIZED FOR IMPLEMENTATION

## 1. Purpose

Define a backend-only, gate-aware plan for the Service Catalog module. This is the lowest-risk starting module because it is read-only, has canonical decisions (Q-ODR-002/003), has an existing Phase 8D contract draft, and already has a small scaffold reference in the backend.

This document does **not** implement code, connect a database, activate auth, or authorize Phase 8 technical implementation.

## 2. Hard boundaries / gates (must remain)

- Phase 8 technical implementation: **NOT AUTHORIZED**.
- TD-08/TD-09: **BLOCKED** (no auth/session/OTP/password/token runtime).
- TD-16: **PROPOSED / NOT APPROVED**; TD-17 partial; TD17-01 **PENDING**.
- CR-01..CR-12 OPEN; CR-09/CR-10 UNASSESSED; G01-G10 NOT MET; Independent Specialist Validation PENDING.
- Q-ODR-012: roles Customer/Driver/Admin/Manager(read-only); no new roles; granular permissions TBD.
- Q-ODR-013: auth lifecycle deferred/BLOCKED.
- Q-ODR-017: reporting query-on-demand; Manager CSV limited to approved MGR-003/004/005/006/007/010 when implemented/available.
- No SQL/DDL/migration/seed/fixture, no DB connection/activation, no secrets/.env changes.

## 3. Verified current backend facts (read-only)

| Fact | Evidence | Planning implication |
|---|---|---|
| Backend is Node.js/Express ESM | `BackEnd/package.json` (`type: module`, express/cors/helmet/dotenv) | Keep modular monolith/ESM style. |
| Entry/app composition exists | `BackEnd/src/server.js`, `BackEnd/src/app.js` | Add modules via composition only when authorized. |
| Service catalog constants exist | `BackEnd/src/config/constants.js` (`SERVICE_CODES`, `SERVICE_CATALOG` with OJEK/MOBIL/FOOD/DELIVERY, Kirim) | Canonical source for code/name mapping; do not invent 5th service. |
| Pricing router exposes read endpoint scaffold | `BackEnd/src/modules/pricing/pricing.routes.js` has `GET /services` with authenticate + role CUSTOMER/DRIVER and returns `SERVICE_CATALOG` with `isAvailableForNewOrders: false` | Existing path is `/api/v1/services` (mounted under pricing); 8D candidate is `/api/v1/service-catalog/services`. Alignment decision needed before implementation. |
| Auth/role middlewares exist but auth is gated | `BackEnd/src/middlewares/authenticate.js`, `authorize.js` | Do not enable auth runtime; any protected behavior remains blocked until TD-08/09 decisions/gates change. |
| Validation/gated/error middlewares exist | `validate.js`, `gatedFeature.js`, `errorHandler.js` | Reuse patterns for consistent 400/401/403/404/501 responses. |
| DB is gated/inactive | `BackEnd/src/db/databaseClient.js` | No repository-to-real-DB work now. |
| Tests exist (not executed here) | `BackEnd/src/tests/health.test.js`, `api-validation.test.js` | Use `node --test` pattern for future authorized tests. |

## 4. Canonical contract target (aligned to Phase 8D)

Source of truth for contract draft: `documentation/PHASE_8D_SERVICE_CATALOG_API_CONTRACT.md`.

### 4.1 Endpoints (candidate, not active)

| ID | Method | Path (candidate) | Purpose | Status |
|---|---|---|---|---|
| SC-EP-01 | GET | `/api/v1/service-catalog/services` | List canonical service catalog | Candidate/TBD |
| SC-EP-02 | GET | `/api/v1/service-catalog/services/{serviceCode}` | Get one service by canonical code | Candidate/TBD |

No create/update/delete endpoints. No promo endpoints. No Admin/Manager mutation endpoints.

### 4.2 Path alignment note (must resolve before implementation)

- Current scaffold: `GET /api/v1/services` in `pricing.routes.js`.
- 8D candidate: `GET /api/v1/service-catalog/services`.
- Recommendation (documentation): when authorized, prefer 8D path for clarity and keep `/services` as temporary compatibility alias only if explicitly approved; do not break clients silently.

## 5. Request validation schema (declarative, for future implementation)

### SC-EP-01 (list)
- Path params: none.
- Query: none in initial contract.
- Body: not allowed.
- Headers: standard request context; auth requirements remain BLOCKED/TBD (existing scaffold uses authenticate+role, but TD-08/09/Q-ODR-013 remain blocked).

Validation rules:
- Reject unknown body for GET (if body parser present).
- Reject unsupported query params with 400 `VALIDATION_ERROR` (recommended) or ignore by explicit decision; prefer explicit reject for contract clarity.

### SC-EP-02 (detail)
- Path param `serviceCode`:
  - required
  - type string
  - enum: `OJEK|MOBIL|FOOD|DELIVERY` (canonical)
  - case rule: exact canonical match recommended (TBD)
  - max length 16
- Query: none.
- Body: not allowed.

Validation error shape (existing style target):
```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Request validation failed",
    "details": [{"field": "serviceCode", "message": "serviceCode must be one of OJEK,MOBIL,FOOD,DELIVERY"}],
    "requestId": "..."
  }
}
```

## 6. Response contract (candidate)

### Success - list
```json
{
  "data": [
    {"serviceId": "1", "code": "OJEK", "name": "Ojek", "serviceType": "RIDE", "isOfficial": true},
    {"serviceId": "2", "code": "MOBIL", "name": "Mobil", "serviceType": "RIDE", "isOfficial": true},
    {"serviceId": "3", "code": "FOOD", "name": "Makanan", "serviceType": "FOOD", "isOfficial": true},
    {"serviceId": "4", "code": "DELIVERY", "name": "Kirim", "serviceType": "DELIVERY", "isOfficial": true}
  ],
  "meta": {"requestId": "...", "count": 4}
}
```

Notes:
- `serviceId` is PROPOSED/TBD (8D/TD-16). Keep stable if exposed.
- Do not include `availabilityStatus` in initial contract (8D/Q-ODR boundary: no fabricated operational availability).
- `isAvailableForNewOrders` in current scaffold is a repo fact; decide whether to keep as explicit compatibility field or remove in favor of 8D clean contract. Do not expose fake availability.

### Success - detail
```json
{
  "data": {"serviceId": "4", "code": "DELIVERY", "name": "Kirim", "serviceType": "DELIVERY", "isOfficial": true},
  "meta": {"requestId": "..."}
}
```

### Errors
| Case | HTTP | Code |
|---|---:|---|
| invalid serviceCode | 400 | VALIDATION_ERROR |
| unauthenticated (if protected path is selected) | 401 | UNAUTHORIZED (gated by TD-08/09) |
| role not allowed (if protected) | 403 | FORBIDDEN |
| code not found (should not happen for canonical set) | 404 | NOT_FOUND |
| not implemented/gated | 501 | NOT_IMPLEMENTED / GATED_FEATURE |

## 7. Module structure (target when authorized)

```text
BackEnd/src/modules/serviceCatalog/
  serviceCatalog.routes.js
  serviceCatalog.controller.js
  serviceCatalog.service.js
  serviceCatalog.repository.js   # port/interface; real DB adapter later
  serviceCatalog.schema.js
  serviceCatalog.constants.js
```

Responsibilities:
- routes: bind path + middleware + validation + controller.
- controller: map req/res only.
- service: canonical list/detail logic, ordering, mapping.
- repository: returns canonical records from approved source (constants now / DB later after gates).
- schema: path/query/body validation.

## 8. Test plan (future, authorized execution only)

Use `node --test` (existing backend convention). No DB, no external provider.

### Unit
- schema accepts `OJEK|MOBIL|FOOD|DELIVERY`.
- schema rejects lowercase/unknown/empty/missing serviceCode.
- service returns 4 canonical items in stable order.
- service maps DELIVERY -> Kirim.

### Integration (route-level, mocked auth/context as needed)
- GET list returns 200 + envelope + 4 items.
- GET detail DELIVERY returns 200 + Kirim.
- GET detail UNKNOWN returns 400 validation (or 404 by final decision; document decision).
- GET with unexpected query/body returns 400.
- No stack trace/secret/PII in errors.

### Contract checks
- Response fields match 8D candidate.
- No availabilityStatus field present.
- No fabricated operational status.

## 9. Security and data handling

- No PII, secrets, tokens, OTP, or driver document data.
- No SQL/DB access.
- Manager remains read-only (catalog is reference data; no mutation).
- Admin mutation not implemented; action-level permissions TBD.
- Do not log request bodies unnecessarily; keep requestId.

## 10. Implementation sequence (only after explicit authorization)

1. Confirm path decision (`/service-catalog/services` vs `/services` alias).
2. Confirm auth requirement for read endpoint (currently blocked by TD-08/09/Q-ODR-013).
3. Add module skeleton + schema/controller/service/repository port.
4. Wire route in app composition.
5. Add tests (mocked, no DB).
6. Run tests/lint/check only when authorized.
7. DB-backed repository only after TD-16/TD17-01/TD-17 evidence and approval.

## 11. Open items

- SC-IMPL-01: Final endpoint path and alias policy.
- SC-IMPL-02: Auth requirement for catalog read (public vs authenticated role-gated) - blocked by Q-ODR-013/TD-08/09.
- SC-IMPL-03: Keep or remove `isAvailableForNewOrders` compatibility field.
- SC-IMPL-04: Error code for unknown-but-well-formed code (400 vs 404) - align with 8D.
- SC-IMPL-05: DB repository after TD-16 approval.

## 12. Audit record

- Created: `documentation/BACKEND_SERVICE_CATALOG_MODULE_PLAN.md`
- No backend source code changed.
- No config/.env/secret/DB/test/runtime action performed.
