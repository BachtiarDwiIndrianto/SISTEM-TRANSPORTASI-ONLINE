# PHASE 8D - SERVICE CATALOG API CONTRACT (PLANNING)

**Project:** OJEK ONLINE  
**Phase:** 8D (API Contract Planning - Service Catalog)  
**Date:** 2026-12-15  
**Mode:** READ-ONLY TECHNICAL PLANNING + DOCUMENTATION  
**Status:** PHASE 8D SERVICE CATALOG API CONTRACT PLANNING COMPLETE - DOCUMENTATION ONLY - TECHNICAL IMPLEMENTATION NOT AUTHORIZED

## 1. Executive Summary

Dokumen ini menyusun rancangan kontrak API konseptual untuk domain Service Catalog sebagai domain kontrak dokumentasi pertama Phase 8D (OD-8-04). Dokumen ini mengikuti standar Phase 8A dan batas keputusan Owner Phase 8.

Hasil utama:
- Service Catalog didefinisikan sebagai katalog 4 layanan resmi (Ojek, Mobil, Makanan, Kirim Barang) untuk keperluan informasi/penemuan layanan; bukan pricing engine, bukan order/matching, bukan promo.
- Kandidat endpoint read-only didokumentasikan secara konseptual (list dan detail). Tidak ada endpoint yang dinyatakan final atau diaktifkan.
- Request/response/error/validasi didokumentasikan dengan envelope Phase 8A. Field yang belum memiliki dasar keputusan ditandai PROPOSED/TBD.
- Tidak ada implementasi teknis, tidak ada perubahan source code/config/DB, dan tidak ada otorisasi runtime.

## 2. Purpose and Scope

### 2.1 Purpose

- Menetapkan draft kontrak dokumentasi untuk Service Catalog agar 8A/8D konsisten secara iteratif.
- Menjadi referensi perencanaan untuk review Owner sebelum ada proposal implementasi terpisah.

### 2.2 In scope (documentation only)

- Definisi domain Service Catalog.
- Kandidat endpoint read-only (list/detail).
- Kontrak request/response/error konseptual.
- Aturan validasi konseptual.
- Contoh payload sintetis (dokumentasi saja).
- Dependency/gate, keputusan Owner yang dibutuhkan, risiko, dan konsistensi dengan 8A.

### 2.3 Out of scope

- Implementasi endpoint/runtime, route, controller, service, repository, atau DB query.
- Perubahan source code/config/dependency/env.
- DDL/migration/seed/fixture/database connection.
- Auth/authz runtime, session/token, OTP, payment, GPS/location ingestion, external matching, provider integration.
- Admin mutation/CRUD katalog.
- Pricing calculation, order creation/state, matching/dispatch, promo eligibility/application.
- Penetapan harga, tarif, estimasi waktu, ketersediaan operasional final, atau jaminan layanan.

## 3. Source Documents and Evidence

### 3.1 Documents reviewed (read-only)

| Source | Status | Use |
|---|---|---|
| `documentation/PHASE_8A_BACKEND_FOUNDATION_PLAN.md` | Reviewed | API standards, envelopes, error principles, boundaries, 8A-8D iterative rule. |
| `documentation/PHASE_8_SCOPE_AND_READINESS_PLAN.md` | Reviewed (context) | Phase 8 planning boundary. |
| `documentation/PHASE_8_OWNER_SCOPE_DECISION.md` | Reviewed | OD-8-01..OD-8-10 scope clarifications. |
| `documentation/PHASE_8_OWNER_DECISION_RECORD.md` | Reviewed | Exact Owner decisions (2026-12-15). |
| `documentation/PRD_SistemTransportasiOnline.md` | Reviewed | 4 layanan resmi (Ojek/Mobil/Makanan/Kirim), Promo sebagai fitur terkait, batas TBD. |
| `documentation/DESIGN_PELANGGAN.md` | Reviewed | Representasi UI 4 layanan + Promo; availability mengikuti backend/gate. |
| `documentation/DESIGN_MANAGER.md` | Reviewed | Manager read-only context (tidak memberi kewenangan mutasi katalog). |
| `documentation/DESIGN_ADMIN.md` | Present (not deeply required for this contract) | Admin exists as separate web dashboard; no catalog mutation authorized here. |
| `documentation/DESIGN_FREEZE_FINAL.md` | Present (not deeply required) | Design freeze context. |
| `documentation/DESIGN_DRIVER.md` | Present (not deeply required) | Driver app context. |

### 3.2 Repository facts reviewed (read-only reference only)

| Repo fact | Evidence | Planning note |
|---|---|---|
| Service catalog constants exist | `BackEnd/src/config/constants.js` defines `SERVICE_CODES` (`OJEK`,`MOBIL`,`FOOD`,`DELIVERY`) and `SERVICE_CATALOG` (4 items: Ojek, Mobil, Makanan, Kirim; `isOfficial: true`) | Confirms 4 official service identifiers/names as existing repo reference. Not a runtime approval. |
| Pricing route has `/services` read endpoint scaffold | `BackEnd/src/modules/pricing/pricing.routes.js` defines `GET /services` (behind authenticate + role CUSTOMER/DRIVER) returning items from `SERVICE_CATALOG` with `isAvailableForNewOrders: false` | Pre-existing scaffold fact in dirty worktree. Not authorized for activation/use by this Phase 8D document. Candidate contract may align or intentionally differ; final mapping requires 8A/8D review and separate authorization. |
| Auth/DB gates exist in scaffold | `authenticate.js`, `databaseClient.js` show gated behavior | Reinforces that no runtime/auth/DB activation is authorized. |

### 3.3 Evidence limitations

- No runtime/API call executed.
- No DB inspection.
- No assumption that unreviewed docs contain additional approvals.
- Existing scaffold code is referenced as fact only, not as approved contract/implementation.

## 4. Service Catalog Domain Definition

### 4.1 Definition

Service Catalog adalah domain informasi katalog untuk empat layanan resmi OJEK ONLINE. Domain ini menjawab kebutuhan "layanan apa yang resmi ada dalam produk" dan metadata katalog yang aman untuk ditampilkan, berdasarkan data yang disetujui/tersedia.

### 4.2 Official services (verified by PRD + repo constants)

| Canonical code | Canonical name (ID) | Service type (conceptual) | Status |
|---|---|---|---|
| `OJEK` | Ojek | Transport (motor) | Official in product scope (PRD/CR-001). |
| `MOBIL` | Mobil | Transport (car) | Official in product scope (PRD/CR-001). |
| `FOOD` | Makanan | Food delivery | Official in product scope (PRD/CR-001). |
| `DELIVERY` | Kirim | Goods delivery | Official in product scope (PRD/CR-001 naming: Kirim/Kirim Barang). |

### 4.3 Boundary with other domains

| Domain | Service Catalog relationship | Boundary |
|---|---|---|
| Pricing | Catalog may reference that pricing exists as separate domain; does not calculate or expose final tariffs | No fare formula, no estimate result, no surcharge/discount computation. |
| Order | Catalog is not an order object and does not create orders | No order creation, no quote-to-order transition. |
| Matching | Catalog does not assign drivers or determine dispatch | No matching/driver availability logic. |
| Promo | Promo is related official feature but separate domain; not a 5th service | No promo eligibility/application in catalog contract. Promo relation may be represented only as separate reference/link TBD. |
| Availability/operations | Catalog must not expose availability status in initial contract. Any future availability field/filter requires approved semantics/source/owner/unavailable-data behavior | No fabricated operational availability; no real-time GPS/driver supply claims. |

### 4.4 Data that may be shown (conceptual, if approved/available)

- Canonical service code and display name.
- Short description/copy (approved source required).
- Icon/illustration reference key (not binary asset contract unless decided).
- Display order for UI.
- Official-in-scope indicator.
- Availability/visibility status is a future-only TBD possibility (not initial contract field/filter) and would require explicit source/semantics/owner/unavailable-data behavior decision.

### 4.5 Data/behavior that must not be shown or assumed

- Final prices/tariffs/fees/discounted prices.
- Driver/merchant inventory or counts.
- Order/transaction data.
- GPS/location data.
- Internal secrets/config/gates as sensitive internals.
- Real-time operational guarantees.
- Admin mutation capability.

## 5. Service Catalog Data Model (Conceptual)

Field status legend: **Verified reference** = present in reviewed docs/repo constants; **Proposed** = candidate for contract draft; **TBD** = needs Owner/product/technical decision.

| Field | Type (conceptual) | Status | Description / constraint |
|---|---|---|---|
| `code` | string enum | Verified reference | Canonical code: `OJEK`, `MOBIL`, `FOOD`, `DELIVERY`. |
| `name` | string | Verified reference | Canonical display name: `Ojek`, `Mobil`, `Makanan`, `Kirim`. |
| `isOfficial` | boolean | Verified reference (repo constant) | Indicates official service in catalog reference; semantics must be defined in contract. |
| `serviceId` | string/integer | Proposed/TBD | Existing scaffold uses string `"1".."4"`; contract should decide stable identifier strategy (code vs numeric id). |
| `description` | string | TBD | Short customer-facing description; source/copy approval needed. |
| `iconKey` | string | Proposed/TBD | UI asset key/reference; not a URL guarantee. |
| `displayOrder` | integer | Proposed/TBD | Stable ordering for UI; default/order source TBD. |
| `availabilityStatus` | enum | TBD (future only, not initial contract) | Potential future field only. Not included in initial request/response contract or examples. If ever considered, Owner decision must define semantics, data source, data owner, and behavior when source data is unavailable; no placeholder runtime value. |
| `isVisible` | boolean | Proposed/TBD | Whether item is shown in catalog; default TBD. |
| `lastUpdatedAt` | datetime string | TBD | Only if source exists; not required for MVP draft. |

No field above authorizes DB schema or runtime implementation.

## 6. Candidate API Endpoints

All endpoints below are **CANDIDATE CONTRACTS (documentation only)**. No endpoint is final, active, or authorized for implementation.

| Candidate ID | Method | Candidate path | Purpose | Status |
|---|---|---|---|---|
| SC-EP-01 | GET | `/api/v1/service-catalog/services` | List official service catalog entries | Candidate/TBD |
| SC-EP-02 | GET | `/api/v1/service-catalog/services/{serviceCode}` | Get one service catalog entry by canonical code | Candidate/TBD |

Notes:
- Path naming follows 8A style (`/api/v1`, plural noun). Existing scaffold uses `GET /services` under pricing router; this is a repo fact and a possible inconsistency to resolve during 8A/8D iteration (see Section 16).
- No create/update/delete endpoints.
- No admin/manager mutation endpoints.
- No promo endpoint in this contract.

## 7. Request Contracts

### 7.1 SC-EP-01 List services (candidate)

- **Method/Path:** `GET /api/v1/service-catalog/services`
- **Path params:** none.
- **Query params (candidate, all optional unless decided):**

| Param | Type | Status | Validation / note |
|---|---|---|---|
| `visibleOnly` | boolean | TBD | If supported, filter visible entries. Default TBD. No default/runtime behavior set by this document. |
| `sort` | string enum | TBD | Allowed values explicit (e.g., `displayOrder`); default TBD. No default/runtime behavior set by this document. |

- **Availability filter (not in initial contract):** `availabilityStatus` **bukan bagian request contract awal** dan tidak ditawarkan sebagai filter endpoint awal. Filter availability hanya dapat dipertimbangkan kembali setelah Owner menyetujui semantik, sumber data, pemilik data, dan aturan akses/perilaku saat sumber data tidak tersedia.

- **Pagination (initial contract decision for planning):** kontrak awal Service Catalog **tidak menggunakan pagination**. Parameter `limit`, `cursor`, dan `page` **tidak termasuk** request contract awal. Alasan: katalog saat ini hanya memuat empat layanan resmi. Jika jumlah data atau kebutuhan produk berubah, pagination ditinjau kembali melalui keputusan dokumentasi tersendiri. Keputusan ini harus tetap konsisten dengan Phase 8A-OD-04; dokumen ini tidak mengklaim 8A-OD-04 sudah disetujui kecuali ada keputusan Owner yang tercatat.
- **Request body:** none.
- **Headers:** `Accept: application/json`; auth header only if access decision requires it (TBD).
- **Validation rules:**
  - Reject unsupported query params if contract chooses strict mode (recommended in 8A) - TBD.
  - Enum/boolean/integer parsing must be strict.
  - Jika pagination belum diaktifkan untuk kontrak awal, `limit`/`cursor`/`page` diperlakukan sebagai parameter tidak didukung (perilaku strict/tolerant TBD).

### 7.2 SC-EP-02 Get service detail (candidate)

- **Method/Path:** `GET /api/v1/service-catalog/services/{serviceCode}`
- **Path params:**

| Param | Type | Status | Validation |
|---|---|---|---|
| `serviceCode` | string enum | Proposed | Must match canonical code (`OJEK`, `MOBIL`, `FOOD`, `DELIVERY`); case rule TBD (recommend exact canonical match). |

- **Query params:** none proposed.
- **Request body:** none.
- **Validation rules (conceptual):**
  - `400 VALIDATION_ERROR`: nilai `serviceCode` tidak sesuai format atau tidak termasuk enum kanonis.
  - `404 SERVICE_NOT_FOUND`: format `serviceCode` valid/kanonis, tetapi entri layanan tidak ditemukan dalam katalog.
  - `404` tidak digunakan untuk menggantikan validasi format.
  - Jika kebijakan penyembunyian entri katalog belum diputuskan, perilaku hidden-entry ditandai TBD; jangan menganggapnya otomatis sama dengan kode tidak ditemukan.

## 8. Response Contracts

### 8.1 Success envelope (Phase 8A)

```json
{
  "data": {},
  "meta": {
    "requestId": "req_example"
  }
}
```

List responses for the initial contract do not include pagination meta because pagination is not used for the initial 4-service catalog; pagination may be revisited only by separate documented decision and must remain consistent with 8A-OD-04 (not claimed approved).

### 8.2 SC-EP-01 response (candidate)

`data` is an array of Service Catalog item objects.

| Field | Status | Notes |
|---|---|---|
| `code` | Verified reference | Canonical code. |
| `name` | Verified reference | Canonical name. |
| `isOfficial` | Verified reference | Official scope indicator. |
| `serviceId` | Proposed/TBD | Include only if identifier strategy decided. |
| `description` | TBD | Optional; source-approved copy only. |
| `iconKey` | Proposed/TBD | Optional asset key. |
| `displayOrder` | Proposed/TBD | Optional ordering field. |
| `availabilityStatus` | TBD (future only) | Not included in initial contract. May be considered only after Owner decision defines semantics/source/owner/unavailable-data behavior; never as placeholder runtime value. |

### 8.3 SC-EP-02 response (candidate)

`data` is a single Service Catalog item object (same field rules).

### 8.4 Response constraints

- No prices/tariffs/estimates/commission.
- No driver/merchant/order/transaction/location/GPS data.
- No internal secrets, gate internals, or sensitive config.
- No fabricated availability or operational counts.

## 9. Error Contracts

### 9.1 Error envelope (Phase 8A)

```json
{
  "error": {
    "code": "STRING_CODE",
    "message": "Pesan aman untuk klien",
    "details": []
  },
  "requestId": "req_example"
}
```

### 9.2 Candidate error mapping (principle-based)

Pemetaan final per endpoint/kontrak ditetapkan di Phase 8D/kontrak lanjutan; tidak universal.

| Condition | Candidate HTTP | Example code (candidate) | Notes |
|---|---:|---|---|
| Invalid query/path format or non-canonical enum | 400 | `VALIDATION_ERROR` | Includes malformed/invalid `serviceCode` format or non-canonical enum. |
| Valid canonical service code but entry not found | 404 | `SERVICE_NOT_FOUND` | No resource leakage. |
| Valid canonical service code but hidden by policy | TBD (candidate 404/other per decision) | TBD | Visibility policy not decided; do not automatically treat as not-found without Owner/policy decision. |
| Authentication required/invalid (if endpoint later requires auth) | 401 | `UNAUTHORIZED` | Only if access decision requires identity. |
| Access denied (if role/client restriction applies) | 403 | `FORBIDDEN` | No mutation path for Manager/Admin in this domain. |
| Contract/state conflict (rare, contract-specific) | 409 | `CONFLICT` | Only if a real state conflict is defined; not expected for read-only catalog. |
| Rate limit exceeded | 429 | `RATE_LIMITED` | If rate limit policy applies. |
| Capability not supported by server/decision | 501 | `FEATURE_NOT_SUPPORTED` / `NOT_IMPLEMENTED` | Use when capability is not supported. |
| Service temporarily unavailable/not ready | 503 | `SERVICE_UNAVAILABLE` | Use when temporary unavailability is the actual condition. |
| Unexpected internal error | 500 | `INTERNAL_SERVER_ERROR` | No stack trace/secret leakage. |

`422` is not used as a generic gated-feature status. It is reserved for semantic validation only when a contract defines semantic validation.

## 10. Access and Security Boundaries

- **No runtime assumption:** no authentication/authz runtime is approved/active by this document.
- **No public-access approval assumption:** catalog being informational does not by itself approve public endpoint access.
- **Access decision:** TBD (Owner/security decision). Candidate models: public read-only, authenticated customer/driver read, or role-scoped read; all require explicit decision.
- **Manager:** read-only boundary remains; Manager has no catalog mutation authority.
- **Admin:** no Admin mutation/CRUD contract included or authorized here.
- **No GPS/location ingestion, no external matching, no external providers.**
- **No PII:** service catalog responses must not contain personal data.
- **Rate limiting/abuse controls:** baseline policy TBD; do not claim CR-03 closure.
- **Audit/logging:** any future access logging must follow redaction/safe logging rules; not an authorization to implement.

## 11. Synthetic Examples

**Label:** Examples below are synthetic documentation examples only. They are not runtime responses, not test evidence, and not proof that endpoints exist.

### 11.1 Example - SC-EP-01 list (synthetic)

Request (candidate):

```http
GET /api/v1/service-catalog/services HTTP/1.1
Accept: application/json
```

Response `200` (synthetic):

```json
{
  "data": [
    {
      "code": "OJEK",
      "name": "Ojek",
      "isOfficial": true,
      "displayOrder": 1
    },
    {
      "code": "MOBIL",
      "name": "Mobil",
      "isOfficial": true,
      "displayOrder": 2
    },
    {
      "code": "FOOD",
      "name": "Makanan",
      "isOfficial": true,
      "displayOrder": 3
    },
    {
      "code": "DELIVERY",
      "name": "Kirim",
      "isOfficial": true,
      "displayOrder": 4
    }
  ],
  "meta": {
    "requestId": "req_synth_001"
  }
}
```

Catatan contoh: `availabilityStatus` sengaja tidak dimasukkan karena semantik dan sumber datanya belum disetujui (TBD). Field ini hanya boleh dimasukkan setelah keputusan Owner dan sumber data yang sah ditetapkan.

### 11.2 Example - SC-EP-02 detail (synthetic)

Request (candidate):

```http
GET /api/v1/service-catalog/services/OJEK HTTP/1.1
Accept: application/json
```

Response `200` (synthetic):

```json
{
  "data": {
    "code": "OJEK",
    "name": "Ojek",
    "isOfficial": true,
    "displayOrder": 1
  },
  "meta": {
    "requestId": "req_synth_002"
  }
}
```

Catatan contoh: `availabilityStatus` tidak ditampilkan sampai ada keputusan Owner dan sumber data yang disetujui.

### 11.3 Example - invalid code (synthetic)

```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "serviceCode tidak valid.",
    "details": [
      {
        "field": "serviceCode",
        "message": "Nilai harus salah satu dari OJEK, MOBIL, FOOD, DELIVERY."
      }
    ]
  },
  "requestId": "req_synth_003"
}
```

### 11.4 Example - not found (synthetic)

```json
{
  "error": {
    "code": "SERVICE_NOT_FOUND",
    "message": "Layanan tidak ditemukan.",
    "details": []
  },
  "requestId": "req_synth_004"
}
```

## 12. Validation Rules

| Rule | Applies to | Candidate behavior | Status |
|---|---|---|---|
| `serviceCode` must be canonical enum | SC-EP-02 path | Non-canonical/invalid format -> `400 VALIDATION_ERROR` | Proposed |
| Known canonical code but entry not found | SC-EP-02 path | Valid canonical format but missing entry -> `404 SERVICE_NOT_FOUND` | Proposed |
| Hidden entry behavior | SC-EP-02 path | Hidden-by-policy behavior is TBD; do not auto-equate to not-found without decision | TBD |
| Case handling for `serviceCode` | SC-EP-02 path | Exact-match canonical recommended; alias handling TBD | TBD |
| Unknown query params | SC-EP-01 | Reject (strict) preferred; ignore only if explicitly decided | TBD |
| Pagination (initial contract) | SC-EP-01 | No pagination in initial contract; `limit/cursor/page` not included. Revisit only via separate documented decision. Must remain consistent with 8A-OD-04 (not claimed approved). | Proposed planning rule |
| Empty body | both | No request body accepted | Proposed |
| Response field inclusion | both | Only approved/available fields; omit TBD unavailable fields rather than fabricate | Proposed |

Catatan (di luar kontrak awal): `availabilityStatus` bukan request parameter kontrak awal, bukan response field kontrak awal, dan bukan aturan validasi kontrak awal. Field atau filter tersebut hanya dapat dipertimbangkan pada masa mendatang setelah Owner menyetujui semantik, sumber data, pemilik data, dan perilaku saat sumber data tidak tersedia. Tidak boleh ada nilai availability yang dibuat-buat.

## 13. Dependencies and Decision Gates

| Dependency / gate | Status (recorded) | Impact on Service Catalog contract |
|---|---|---|
| OD-8-01 | YES (planning/docs only) | Allows this documentation planning. |
| OD-8-02 | LATER | No implementation/coding authorization. |
| OD-8-03 | NO | No health endpoint approval; unrelated but confirms limited scope. |
| OD-8-04 | SERVICE CATALOG | This is the first 8D domain. |
| OD-8-05 | YES | No GPS/location ingestion or external matching in scope. |
| OD-8-06 | YES | TD-16 physical-schema review prioritized (docs only). |
| OD-8-07 / Q-ODR-016 | DECIDED (OPTION A, 15 December 2026): custodian Bachtiar Dwi Indrianto recorded (coordination/environment confirmation only) | TD17-01 coordination only; no env activation/approval; environment confirmation evidence still PENDING. |
| OD-8-08 | YES | Auth/account lifecycle deferred. |
| OD-8-09 | YES | Admin/Manager runtime deferred. |
| OD-8-10 | YES | External providers/integrations unselected/inactive. |
| TD-08 / TD-09 | IMPLEMENTATION BLOCKED | No auth/session/OTP runtime assumption. |
| TD-10 / TD-26 / TD-29 | Unresolved | No permission matrix/runtime authorization claim. |
| TD-16 | PROPOSED / NOT APPROVED | No schema/DDL/migration/DB implementation. |
| TD-17 / TD17-01 | Partial/TBD/BLOCKED; PENDING | No DB environment activation/connection. |
| CR-01..CR-12 | OPEN (CR-09/CR-10 UNASSESSED) | No gate closure assumption. |
| G01-G10 | NOT MET | No evidence acceptance promotion. |
| Independent specialist validation | PENDING | No security/contract signoff claim. |

## 14. Owner Decisions Required

| ID | Decision needed | Why |
|---|---|---|
| 8D-SC-OD-01 | Confirm canonical identifier for detail endpoint: `serviceCode` (recommended) vs numeric `serviceId` | Existing scaffold uses numeric `serviceId` strings; PRD uses canonical codes. |
| 8D-SC-OD-02 | Confirm access model for Service Catalog read contract (public read-only vs authenticated) | 8A/Phase 8 does not approve public access by assumption. |
| 8D-SC-OD-03 | Confirm response field set for initial contract (`code,name,isOfficial` minimum; optional `description/iconKey/displayOrder` only if decided) | Prevents exposing undefined/fabricated fields. `availabilityStatus` is excluded from initial contract (see 8D-SC-OD-04). |
| 8D-SC-OD-04 | Confirm whether `availabilityStatus` may exist as a future field (not initial contract) and, if yes, define semantics, data source, data owner, and behavior when source data is unavailable | `availabilityStatus` is not part of initial response/request contract. Decision not approved. |
| 8D-SC-OD-05 | Confirm naming/copy source for "Kirim" vs "Kirim Barang" in display contexts | PRD uses both forms; contract needs one canonical display rule. | **RECORDED 2026-12-15 (Q-ODR-003 / 8B-DEC-003):** Official display label = `Kirim`; internal service code `DELIVERY` unchanged. Display-label decision only; no API/frontend/schema/code implementation authorized. |
| 8D-SC-OD-06 | Confirm strict query-param behavior for initial no-pagination contract (`limit/cursor/page` rejected vs ignored) and confirm any future pagination revisit remains consistent with 8A-OD-04 | Initial contract assumes no pagination for 4 services; 8A-OD-04 is not claimed approved by this document. |

## 15. Risks and Open Questions

| Risk / question | Impact | Handling |
|---|---|---|
| Existing scaffold endpoint path/shape differs (`GET /services` under pricing, auth required, includes `serviceId` and `isAvailableForNewOrders:false`) | Contract drift if treated as final | Record as repo fact; resolve via 8A/8D iteration before any implementation proposal. |
| Availability status has no verified source | Could fabricate operational readiness | Keep `availabilityStatus` out of initial request/response/validation/examples; treat as future-only TBD pending Owner decision (semantics/source/owner/unavailable-data behavior). |
| Public-vs-auth access undecided | Security/UX assumption risk | Mark TBD; do not implement. |
| Promo relationship may be over-coupled | Scope creep into promo domain | Keep Promo separate; no promo fields/eligibility in Service Catalog. |
| "Kirim" naming variant | UI/API inconsistency | Owner/product confirmation needed (8D-SC-OD-05). | **Resolved at decision level (Q-ODR-003 / 8B-DEC-003, 2026-12-15):** official display label `Kirim`; `DELIVERY` code unchanged. No implementation change made. |

## 16. Phase 8A Consistency Review

| Check | Result | Note |
|---|---|---|
| Uses 8A response/error envelope | PASS | Sections 8/9 use `{data,meta}` and `{error,requestId}`. |
| Error mapping principle-based (no universal gated status; 422 semantic only) | PASS | Section 9.2. |
| Service Catalog is first 8D domain | PASS | OD-8-04 respected. |
| 8A/8D iterative process noted | PASS | Sections 1, 16, 18. |
| No runtime endpoint/auth/DB/integration opened | PASS | Out of scope and non-authorization stated. |
| Manager read-only; no Admin/Manager mutation | PASS | Sections 6, 10. |
| No GPS/external matching/external providers | PASS | Sections 2, 10, 13. |
| Gates/Owner decisions unchanged | PASS | Section 13/18. |

### 16.1 Inconsistency / follow-up for Phase 8A (documentation note only)

- **Observation:** Existing scaffold exposes `GET /services` in `pricing.routes.js` with auth/role checks and fields (`serviceId`, `isAvailableForNewOrders`) that are not yet contract-decided in this 8D draft. 
- **Impact:** Potential naming/path/field drift between 8A module layout (`service-catalog` proposed), 8D candidate contract, and existing scaffold.
- **Recommendation:** In next 8A/8D iteration, document whether Service Catalog contract is owned by `service-catalog` or `pricing` module boundary, and align identifier/status fields. No code change now.

## 17. Acceptance Criteria

- [x] Four official services identified consistently (Ojek, Mobil, Makanan, Kirim).
- [x] Service Catalog clearly separated from pricing, order, matching, and promo.
- [x] Candidate endpoints and request/response contracts documented.
- [x] Unapproved fields marked Proposed/TBD.
- [x] Error contract consistent with Phase 8A principles.
- [x] Access boundary and gates preserved.
- [x] Synthetic examples labeled as documentation-only.
- [x] No source code/config changed.
- [x] No technical implementation/integration activation authorized.
- [x] Owner decisions needed are listed explicitly.

## 18. Explicit Non-Authorization Statement

- This Phase 8D document is planning/documentation only.
- No endpoint, route, runtime, DB, schema, DDL, migration, seed, fixture, auth, provider, or integration is created or activated by this task.
- OD-8-01 YES authorizes planning/documentation only. OD-8-02 LATER means no P-8A-MIN implementation/coding authorization.
- OD-8-03 NO remains in effect. OD-8-04 selects Service Catalog as first 8D contract documentation domain only.
- OD-8-05/08/09/10 keep GPS/location ingestion, external matching, auth/account lifecycle implementation, Admin/Manager runtime, and external providers/integrations outside initial scope/inactive.
- CR-01..CR-12 remain OPEN; G01-G10 NOT MET; TD-08/TD-09 IMPLEMENTATION BLOCKED; TD-10/TD-26/TD-29 unresolved; TD-16 PROPOSED/NOT APPROVED; TD-17 partial/TBD/BLOCKED; TD17-01 PENDING; independent specialist validation PENDING.

**Final status:** PHASE 8D SERVICE CATALOG API CONTRACT PLANNING COMPLETE - DOCUMENTATION ONLY - TECHNICAL IMPLEMENTATION NOT AUTHORIZED
