# PHASE 8 - TD-16 SERVICE CATALOG PHYSICAL SCHEMA PACKAGE (DRAFT)

**Project:** OJEK ONLINE
**Phase:** 8 (TD-16 physical schema review package - draft)
**Scope:** Service Catalog slice only (Slice 1)
**Date:** 2026-12-16
**Mode:** Documentation-only planning
**Status:** DRAFT / PROPOSAL - NOT APPROVED - NOT EXECUTED - NOT IMPLEMENTATION AUTHORIZATION

## 1. Purpose

Provide a reviewable TD-16 physical schema package draft for the smallest safe DB slice: **Service Catalog**. This package is for Owner/Architecture/Security review only. It does not authorize or execute database creation.

## 2. Gate boundary (must remain)

- TD-16: PROPOSED / NOT APPROVED.
- TD17-01: PENDING (environment confirmation evidence required).
- TD-17: partial approvals only.
- TD-08/TD-09: BLOCKED (auth lifecycle deferred).
- CR-01..CR-12: OPEN; CR-09/CR-10: UNASSESSED.
- G01-G10: NOT MET.
- Independent Specialist Validation: PENDING.
- Phase 8 technical implementation: NOT AUTHORIZED.

## 3. Scope decision (proposed, needs Owner record)

| Item | Proposed value | Status |
|---|---|---|
| Slice | Service Catalog only | PROPOSED / NOT OWNER-RECORDED |
| DBMS | MySQL (project baseline) | PROPOSED |
| Table count | 1 | PROPOSED |
| Canonical rows | 4 (OJEK, MOBIL, FOOD, DELIVERY) | PROPOSED (aligned to Q-ODR-003) |
| Runtime execution | None in this task | ENFORCED |

## 4. Canonical business rules (from recorded decisions)

- Q-ODR-002: surrogate `id` candidate PK; `service_code` unique business key.
- Q-ODR-003: official names Ojek, Mobil, Makanan, Kirim; internal code DELIVERY unchanged.
- Q-ODR-012: Admin-managed operational context; Manager read-only; granular permissions TBD.
- Q-ODR-013: no auth schema/runtime.
- No fifth service; Promo is not a service row.

## 5. Proposed physical object

**Object:** table `services` (candidate name; final name requires TD-16 approval)

### 5.1 Column spec (draft)

| # | Column | MySQL type (draft) | Null | Default | Constraint / note |
|---:|---|---|---|---|---|
| 1 | `id` | BIGINT UNSIGNED | NO | AUTO_INCREMENT (candidate) | Surrogate PK candidate (Q-ODR-002). |
| 2 | `service_code` | VARCHAR(20) | NO | none | Unique business key. Allowed values: OJEK,MOBIL,FOOD,DELIVERY. |
| 3 | `display_name` | VARCHAR(50) | NO | none | Canonical label: Ojek/Mobil/Makanan/Kirim. |
| 4 | `service_type` | VARCHAR(20) | NO | none | Controlled values: RIDE/FOOD/DELIVERY (draft). |
| 5 | `is_official` | TINYINT(1) | NO | 1 | Canonical official rows only in slice scope. |
| 6 | `is_active` | TINYINT(1) | NO | 1 | Visibility/enable flag candidate; semantics must be approved (not operational availability). |
| 7 | `sort_order` | SMALLINT UNSIGNED | NO | none | Stable UI order 1..4 (draft). |
| 8 | `icon_key` | VARCHAR(64) | YES | NULL | Optional UI key; no asset URL/storage. |
| 9 | `created_at` | DATETIME(3) | NO | CURRENT_TIMESTAMP(3) | Audit metadata. |
| 10 | `updated_at` | DATETIME(3) | NO | CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) | Audit metadata. |

### 5.2 Constraints/indexes (draft)

| Name (candidate) | Type | Columns | Purpose |
|---|---|---|---|
| `pk_services` | PRIMARY KEY | `id` | Surrogate PK. |
| `uq_services_service_code` | UNIQUE | `service_code` | Business key uniqueness (Q-ODR-002). |
| `uq_services_sort_order` | UNIQUE (optional/TBD) | `sort_order` | Prevent duplicate ordering; confirm. |
| `chk_services_code` | CHECK (or app-enforced; MySQL version dependent) | `service_code` | Limit to 4 canonical codes. |
| `chk_services_type` | CHECK/app-enforced | `service_type` | Limit to RIDE/FOOD/DELIVERY. |
| `idx_services_active_sort` | INDEX (optional/TBD) | `is_active, sort_order` | Read list pattern; only if approved. |

### 5.3 Table options (draft)

| Option | Draft value | Note |
|---|---|---|
| Engine | InnoDB | Default transactional engine. |
| Charset | utf8mb4 | Unicode support. |
| Collation | utf8mb4_unicode_ci (or project standard TBD) | Must be confirmed by project standard. |
| Time zone handling | store UTC; app converts | Must be confirmed; no runtime change made. |

## 6. Canonical row spec (data spec only - NOT seed execution)

| id (example) | service_code | display_name | service_type | is_official | is_active | sort_order | icon_key |
|---:|---|---|---|---|---:|---:|---|
| 1 | OJEK | Ojek | RIDE | 1 | 1 | 1 | NULL/TBD |
| 2 | MOBIL | Mobil | RIDE | 1 | 1 | 2 | NULL/TBD |
| 3 | FOOD | Makanan | FOOD | 1 | 1 | 3 | NULL/TBD |
| 4 | DELIVERY | Kirim | DELIVERY | 1 | 1 | 4 | NULL/TBD |

IDs are examples; actual identity strategy must be approved. Business key remains `service_code`.

## 7. App/API mapping

| Consumer | Use | Access |
|---|---|---|
| Customer app | List/select service (Ojek/Mobil/Makanan/Kirim) | Read via backend API (future authorized) |
| Driver app | Service identity reference | Read via backend API (future authorized) |
| Admin web | Catalog management concept (TBD granular) | No mutation implemented; Q-ODR-012/TD-10/26/29 |
| Manager web | Read-only reference/reporting context | Read-only only; no mutation |
| Backend | Source of truth API `/api/v1` | No direct DB access by frontend |

## 8. Non-scope (explicit)

No users/auth/session/token/OTP tables. No orders/payments/wallet/commission/ratings. No driver documents/PII. No GPS/location ingestion. No notifications/promos/merchants/menus. No FK to future tables in this slice. No SQL execution.

## 9. Review checklist before TD-16 approval

- [ ] Owner confirms slice scope (Service Catalog only).
- [ ] Owner confirms table name and columns.
- [ ] Owner confirms `is_active` semantics.
- [ ] Architecture confirms types/constraints/indexes/charset/collation.
- [ ] Security confirms no sensitive data in scope.
- [ ] API contract mapping (8D) confirmed.
- [ ] Migration/rollback plan reviewed (TD-17).
- [ ] TD17-01 environment evidence accepted.
- [ ] Implementation authorization written and scoped.

## 10. Evidence artifacts (this package set)

- `documentation/PHASE_8_TD16_SERVICE_CATALOG_SCHEMA_PROPOSAL.md` (initial proposal)
- `documentation/PHASE_8_TD16_SERVICE_CATALOG_PHYSICAL_PACKAGE_DRAFT.md` (this draft)
- `documentation/PHASE_8_TD17_01_ENVIRONMENT_CONFIRMATION_EVIDENCE_CHECKLIST.md`
- `documentation/PHASE_8_TD17_SERVICE_CATALOG_MIGRATION_ROLLBACK_PLAN.md`
- `documentation/PHASE_8_DB_REALIZATION_READINESS_ROADMAP_SERVICE_CATALOG.md`

## 11. Gate preservation

This draft does not approve TD-16/TD-17/TD17-01, does not close CR/G/ISV, and does not authorize implementation. Real DB creation remains blocked until required approvals/evidence/authorization exist.
