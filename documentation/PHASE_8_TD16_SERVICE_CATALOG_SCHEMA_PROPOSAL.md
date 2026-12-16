# PHASE 8 - TD-16 SERVICE CATALOG SCHEMA PROPOSAL (SLICE 1)

**Project:** OJEK ONLINE
**Phase:** 8 (Database Planning - TD-16 support artifact)
**Slice:** Service Catalog only (initial staged slice)
**Date:** 2026-12-16
**Mode:** READ-ONLY PLANNING + DOCUMENTATION ONLY
**Status:** PROPOSAL / DRAFT - NOT APPROVED - TD-16 REMAINS PROPOSED / NOT APPROVED

## 1. Purpose and hard boundary

This document proposes a **physical-schema review package (proposal only)** for the **Service Catalog** slice, aligned with the existing website/app planning context (Customer, Driver, Admin, Manager, Backend). It is created because real-database creation was requested but cannot be performed under current project gates.

This document does **not**:
- create, connect to, activate, migrate, seed, or modify any real database;
- include executable SQL/DDL/migration scripts;
- approve TD-16, TD-17, TD17-01, or any gate;
- authorize Phase 8 technical implementation;
- invent Owner decisions, approvals, evidence, reviewer acceptance/validation, or gate closures.

**Database implementation remains NOT AUTHORIZED.**

## 2. Why real database creation cannot be done now

| Gate / boundary | Recorded status (must be preserved) | Effect |
|---|---|---|
| TD-16 | PROPOSED / NOT APPROVED | No physical schema package is approved for implementation. |
| TD-17 | Partial approvals only | Migration/DB operation readiness is not fully approved. |
| TD17-01 | PENDING (environment confirmation evidence) | No environment confirmation evidence is recorded as accepted; custodian is Bachtiar Dwi Indrianto for coordination/environment confirmation only (no activation/access/secret/production/admin/DDL/migration/implementation authority). |
| CR-01..CR-12 | OPEN | Findings/CRs are not closed. |
| CR-09 / CR-10 | UNASSESSED | Synthetic-data provenance/isolation and auth gate paths remain unassessed. |
| G01-G10 | NOT MET | Phase gates are not met. |
| Independent Specialist Validation | PENDING | Reviewer identity "-" NOT YET IDENTIFIED / PENDING; acceptance PENDING; actual validation PENDING. |
| Phase 8 technical implementation | NOT AUTHORIZED | No DB/runtime implementation may be started. |

## 3. Authoritative decisions used (no new decisions)

| Decision | Recorded value | How this proposal uses it |
|---|---|---|
| Q-ODR-001 | OPTION A context / staged approach C in TD16 package context: staged, smallest-safe-scope first (recorded) | This proposal covers **Service Catalog only** as the smallest low-risk slice. |
| Q-ODR-002 | OPTION A - Surrogate ID as candidate PK; `service_code` as unique business key | Proposes surrogate PK + unique `service_code`. |
| Q-ODR-003 | OPTION A - `Kirim` display label; internal code `DELIVERY` unchanged | Keeps `DELIVERY` code and `Kirim` display name. |
| Q-ODR-004 | OPTION A - Shared Order Header with Service-Specific Detail Tables (conceptual) | Service Catalog is master/reference data only; no order detail physical design included. |
| Q-ODR-005/007/008 | Order/Payment/Wallet separation; commission percentage conceptual; Wallet simulation-only | No payment/wallet/commission tables/columns added. |
| Q-ODR-009 | Rating deferred / INACTIVE_MVP | No rating fields/tables. |
| Q-ODR-010 | Merchant Admin-managed; no independent Merchant account | No merchant account fields; catalog remains Admin-managed conceptually. |
| Q-ODR-012 | Four roles: Customer, Driver, Admin, Manager (read-only) | Access mapping is conceptual; no auth/RBAC runtime. |
| Q-ODR-013 | Auth lifecycle deferred / BLOCKED | No auth/session/token/password/OTP schema. |
| Q-ODR-017 | Query-on-demand reporting; Manager CSV limited to approved MGR screens when implemented/available | No reporting materialization schema. |
| Q-ODR-021 | Dependency-based readiness sequence; independent documentation may proceed in parallel | This document is independent documentation only; it does not authorize implementation. |

## 4. Scope

### In scope (proposal only)
- One reference/master table candidate for canonical service catalog.
- Canonical rows for the four official services only: Ojek, Mobil, Makanan, Kirim.
- Field mapping from Phase 8D contract draft and existing backend constants reference.
- App/website usage mapping and permission boundary notes.
- TD-16 review checklist for this slice.

### Out of scope
- Any other table/domain (orders, users, drivers, vehicles, merchants, menus, payments, wallet, ratings, notifications, promos, locations, audit logs, auth, files, reports).
- Physical relations/FKs to non-existent tables.
- SQL/DDL/migration/seed/fixture scripts or execution.
- API/runtime implementation, Admin CRUD implementation, RBAC middleware, auth.
- Environment provisioning, DB credentials, DB creation, DB connection.

## 5. Application and website alignment

| Component | Current role/context | Service Catalog need | Boundary |
|---|---|---|---|
| Customer app (`FrontEnd/pelanggan`, Flutter) | Customer-facing service selection | Read active/visible catalog entries for ordering UI | No direct DB access; read via backend API when/if authorized. |
| Driver app (`FrontEnd/driver`, Flutter) | Driver-facing service context | Read catalog/service identity where needed for assigned/related flows | No direct DB access; no schema implies assignment logic. |
| Admin dashboard (`FrontEnd/Admin`, React/Vite) | Internal operations; Merchant managed by Admin | Conceptual future management of catalog metadata | Action-level CRUD/approve permissions are TBD (R2-TBD-06); no runtime implementation. |
| Manager dashboard (`FrontEnd/Manager`, React/Vite) | Read-only management reporting | May consume aggregated/reporting views that reference service identity; no catalog mutation | Manager remains read-only (Q-ODR-012/017). |
| Backend (`BackEnd/`, Node.js/Express) | System of record, API `/api/v1` | Owns catalog validation, canonical codes, and API responses | No DB access enabled by this document. |
| Database (MySQL, target) | Planned persistence | Would store canonical service catalog after approval | Not created/connected/migrated by this task. |

## 6. Canonical data (from recorded decisions / verified reference)

| service_code (business key) | display_name | service_type (conceptual) | official | Notes |
|---|---|---|---|---|
| `OJEK` | `Ojek` | `RIDE` | true | Canonical. |
| `MOBIL` | `Mobil` | `RIDE` | true | Canonical. |
| `FOOD` | `Makanan` | `FOOD` | true | Canonical. |
| `DELIVERY` | `Kirim` | `DELIVERY` | true | Q-ODR-003: display name Kirim; internal code DELIVERY unchanged. |

No fifth service. Promo is a separate feature, not a service row.

## 7. Proposed table (TD-16 proposal only)

**Candidate table name:** `services` (candidate; final name TBD by approved TD-16 package).
**Purpose:** canonical service catalog master/reference for the four official services.
**Row count expectation (initial):** exactly 4 canonical rows; no dynamic service creation implied.

### 7.1 Candidate columns

| Column (candidate) | Proposed type (conceptual) | Null | Default (candidate) | Status | Rationale / mapping |
|---|---|---|---|---|---|
| `id` | BIGINT unsigned surrogate | NO | auto/identity (implementation TBD) | PROPOSED | Q-ODR-002 surrogate PK candidate. |
| `service_code` | VARCHAR(32) or ENUM-like string (exact type TBD) | NO | none | PROPOSED | Q-ODR-002 unique business key; Q-ODR-003 fixed codes. |
| `display_name` | VARCHAR(100) | NO | none | PROPOSED | Canonical display name (Ojek/Mobil/Makanan/Kirim). |
| `service_type` | VARCHAR(32) or controlled code | NO | none | PROPOSED | Conceptual grouping (RIDE/FOOD/DELIVERY) from 8D/Phase 8B review; exact enum/code strategy TBD. |
| `is_official` | BOOLEAN/TINYINT(1) | NO | true for canonical rows | PROPOSED | Distinguishes official catalog entries; only official canonical rows in scope. |
| `is_active` | BOOLEAN/TINYINT(1) | NO | true | TBD/PROPOSED | Needed for safe visibility control; semantics require Owner/architecture confirmation (not availability/operational status). |
| `sort_order` | SMALLINT/INT | NO | 1..4 | TBD/PROPOSED | Stable UI ordering; source/default TBD. |
| `icon_key` | VARCHAR(64) | YES | NULL | TBD | Optional UI key reference only; no asset URL/storage design. |
| `created_at` | DATETIME(3)/TIMESTAMP | NO | current timestamp | PROPOSED | Auditability metadata. |
| `updated_at` | DATETIME(3)/TIMESTAMP | NO | current timestamp on update | PROPOSED | Auditability metadata. |

### 7.2 Candidate constraints/indexes

| Constraint/index (candidate) | Columns | Status | Rationale |
|---|---|---|---|
| Primary key | `id` | PROPOSED | Q-ODR-002 surrogate PK. |
| Unique business key | `service_code` | PROPOSED | Q-ODR-002; prevents duplicate canonical codes. |
| Unique display name (optional) | `display_name` | TBD | May prevent accidental duplicates; confirm with product/i18n needs. |
| Check/controlled values | `service_code` in (`OJEK`,`MOBIL`,`FOOD`,`DELIVERY`) | PROPOSED (logical) | Enforces canonical codes; physical enforcement method TBD (enum/check/app). |
| Check/controlled values | `service_type` in allowed set | TBD | Depends on final taxonomy. |
| Index | `is_active`, `sort_order` | TBD | Only if read pattern approved; avoid premature optimization. |

No foreign keys are proposed in this slice because no other physical table is in scope/approved.

## 8. Mapping to Phase 8D / backend reference

| Phase 8D / reference field | Candidate DB column | Note |
|---|---|---|
| `code` | `service_code` | Canonical business key. |
| `name` | `display_name` | Canonical display label. |
| `serviceType` | `service_type` | Conceptual taxonomy. |
| `isOfficial` | `is_official` | Official marker. |
| `serviceId` (proposed/TBD in 8D) | `id` | If numeric surrogate is approved. |
| `displayOrder` (proposed/TBD) | `sort_order` | If approved. |
| `iconKey` (proposed/TBD) | `icon_key` | Optional. |
| `isVisible` / availability (TBD, not initial contract) | `is_active` (candidate only) | **Not the same as operational availability**; semantics must be decided before use. |

Reference only (not authority for schema approval): `BackEnd/src/config/constants.js` contains 4 service constants.

## 9. Data and security constraints

- No PII, secrets, credentials, tokens, OTP, payment, wallet, GPS, or document content in this table.
- No sensitive driver document metadata/content.
- No audit-log storage design included here (separate gate/decision).
- Manager access remains read-only; no Manager mutation path.
- Admin action-level permissions remain TBD (R2-TBD-06) even though Merchant/catalog ownership concepts are recorded.
- Any future CRUD API must be separately authorized and pass gate checks.

## 10. Migration/rollout plan (documentation only - NO EXECUTION)

If this slice is ever authorized later, the minimum safe sequence would be:

1. Owner/Architecture approves TD-16 for Service Catalog slice only.
2. TD17-01 environment confirmation evidence is recorded (authorized, dated, scoped).
3. Migration tooling/backup/restore/rollback evidence is prepared and approved for the selected environment.
4. Draft migration is reviewed (not executed in this task) for: create table, unique constraints, 4 canonical rows seed data.
5. Dry-run in authorized non-production environment with synthetic/provenance-safe data controls as applicable.
6. Verify read-only API contract mapping and rollback procedure.
7. Record evidence; do not claim production readiness without gates.

**No step above is executed by this task.**

## 11. Acceptance checklist for future TD-16 review (this slice)

- [ ] Owner confirms Service Catalog is the selected Stage-1 DB slice.
- [ ] Final table name confirmed.
- [ ] Surrogate PK type confirmed.
- [ ] `service_code` uniqueness and allowed values confirmed.
- [ ] `is_active`/visibility semantics confirmed (separate from availability).
- [ ] `sort_order` and `icon_key` necessity confirmed.
- [ ] No extra domain columns added.
- [ ] No SQL executed before authorization.
- [ ] TD17-01 evidence accepted for target environment.
- [ ] TD-17 migration/backup/restore/rollback evidence accepted.
- [ ] Security/privacy/ISV gates satisfied as required.

## 12. Risks and open items

| ID | Item | Status | Note |
|---|---|---|---|
| SC-TBD-01 | Final table name (`services` vs `service_catalog`) | TBD | Naming convention decision needed. |
| SC-TBD-02 | Physical type for PK/code/type fields | TBD | MySQL type/charset/collation decision needed. |
| SC-TBD-03 | `is_active` vs `is_visible` semantics | TBD | Must not be confused with operational availability. |
| SC-TBD-04 | Whether `icon_key` is stored in DB | TBD | UI asset strategy not approved. |
| SC-TBD-05 | Admin CRUD action-level permissions | TBD | R2-TBD-06 / TD-10/26/29 remain unresolved. |
| SC-TBD-06 | Localization strategy | TBD | Current scope is canonical Indonesian display names. |
| SC-TBD-07 | Seed/migration governance | BLOCKED by gates | No execution authorized. |

## 13. Gate preservation statement

This proposal does not change any gate/decision status. TD-16 remains PROPOSED / NOT APPROVED. TD-08 and TD-09 remain BLOCKED. TD17-01 remains PENDING. TD-17 remains partial approvals only. CR-01..CR-12 remain OPEN. CR-09 and CR-10 remain UNASSESSED. G01-G10 remain NOT MET. Independent Specialist Validation remains PENDING. Phase 8 technical implementation remains NOT AUTHORIZED.

## 14. Audit record

- Files created: `documentation/PHASE_8_TD16_SERVICE_CATALOG_SCHEMA_PROPOSAL.md` (this file).
- Files modified: none.
- No source code, config, env, secret, SQL, DDL, migration, fixture, test, runtime, build, deployment, or database action performed.
- No commit/push/merge/stash/cleanup performed.
