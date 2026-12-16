# PHASE 8C-02 - DATABASE ARCHITECTURE READINESS

**Project:** OJEK ONLINE  
**Phase:** 8C-02 (Database Readiness - Architecture Readiness)  
**Date:** 2026-12-15  
**Mode:** READ-ONLY TECHNICAL READINESS REVIEW + DOCUMENTATION  
**Status:** DOCUMENTATION COMPLETE - NO PHYSICAL SCHEMA / NO DDL / NO IMPLEMENTATION

## 1. Purpose and Boundary

This document evaluates database architecture readiness at the conceptual/planning level using Phase 8B artifacts and source records.

- No physical schema, DDL, migration, index-final design, partitioning, or storage-engine decision is made or approved.
- No code/config/runtime/DB connection was changed or executed.
- Conceptual readiness does not equal implementation authorization.

## 2. Evidence Sources (Read-Only)

- `documentation/PHASE_8B_01_DATABASE_INVENTORY.md`
- `documentation/PHASE_8B_02_CONCEPTUAL_ERD.md`
- `documentation/PHASE_8B_03_TABLE_STRUCTURE_REVIEW.md`
- `documentation/PHASE_8B_04_DATABASE_DECISION_REVIEW.md`
- `documentation/PHASE_8_SCOPE_AND_READINESS_PLAN.md`, `PHASE_8A_BACKEND_FOUNDATION_PLAN.md`, `PHASE_8D_SERVICE_CATALOG_API_CONTRACT.md`
- `documentation/PHASE_8_OWNER_SCOPE_DECISION.md`, `PHASE_8_OWNER_DECISION_RECORD.md`
- `documentation/DATABASE.md`, `documentation/PRD_SistemTransportasiOnline.md`
- `documentation/PHASE_7D_FINAL_CONSOLIDATED_RECONCILIATION.md`, `POST_PHASE_7D_OWNER_REVIEW.md`
- Repo fact (read-only): `BackEnd/src/db/schemaManifest.js` (manifest/ddlExecutionAllowed false), `BackEnd/src/db/migrationPlan.js` (blocked)

## 3. Gate Baseline (Unchanged)

CR-01..CR-12 OPEN (CR-09/CR-10 UNASSESSED). G01-G10 NOT MET. TD-08/TD-09 IMPLEMENTATION BLOCKED. TD-16 PROPOSED / NOT APPROVED. TD17-01 PENDING - ENVIRONMENT CONFIRMATION REQUIRED. TD-17 partial approvals only. Independent Specialist Validation PENDING. D-01..D-05 and OD-8-01..OD-8-10 unchanged. Phase 8 technical implementation NOT AUTHORIZED.

## 4. Architecture Readiness Assessment

| ID | Assessment item | Status | Evidence source | Missing evidence | Risk / consequence | Prerequisite to resolve | Decision owner | Implementation blocker? |
|---|---|---|---|---|---|---|---|---|
| 8C-ARCH-001 | Conceptual domain coverage | PASS (documentation-level) | 8B-01/02 cover identity, drivers/vehicles/docs, services, orders, pricing, payment, wallet conflict, merchant/food/delivery, promo, rating conflict, notification/support, admin/manager, reporting/export, audit/config | N/A for conceptual coverage; physical mapping not approved | None for docs; implementation still blocked | Keep as conceptual baseline only | N/A | NO (for docs) / YES (for implementation) |
| 8C-ARCH-002 | ERD relationship consistency (conceptual) | PARTIAL | 8B-02 includes high-level and sub-ERDs; 8B-04 consistency review found no forbidden promotions (wallet/rating/location/gps/order-final) | Owner decisions for unresolved models (order, payment, role/auth, wallet, rating) | Some relations remain candidate/conflict and cannot be physically fixed | Resolve 8B-DEC-001/002/004/005/008/009/012/013 | Owner / Architect | YES |
| 8C-ARCH-003 | Domain boundary consistency (Service Catalog / Manager / Location / Wallet) | PASS (boundary documentation) | 8D canonical services OJEK/MOBIL/FOOD/DELIVERY; 8A Manager read-only + CSV boundary; OD-8-05 location outside initial scope; 8B-OD-08 wallet conflict/TBD simulation-only | Approved screen-level CSV scope details; wallet scope decision | Boundary drift if later coding ignores docs | Preserve boundaries in all future designs | Owner / Product / Backend | YES (if violated) |
| 8C-ARCH-004 | Order model readiness (Makanan/Kirim) | TBD | 8B-02 section 9.A presents Alternative A/B; 8B-04 8B-DEC-004 TBD | Owner-selected order model | Wrong physical model would break lifecycle/payment/report/audit | Owner decision 8B-DEC-004 | Owner | YES |
| 8C-ARCH-005 | Payment model/source-of-truth readiness | TBD / BLOCKED | 8B-02 separates obligation/method/transaction/attempt concepts; 8B-03/04 mark unresolved; TD-14/TD-34 context | Cardinality (order:payment), source of truth, attempt model, provider constraints (no provider active) | Payment inconsistency/fraud/race-condition risk | Resolve 8B-DEC-005; keep no provider activation | Owner / Backend / Finance/Product | YES |
| 8C-ARCH-006 | Pricing/fare snapshot + commission readiness | TBD / BLOCKED | 8B-03 E1/E2/F3 proposed/TBD; D-25 verified as tariff context in PRD; TD-11/14/15 unresolved | Pricing version rules, snapshot fields, commission/earning formula ownership | Inconsistent totals/earnings/audit disputes | Resolve 8B-DEC-006/007 with Owner/Finance decisions | Owner / Finance / Backend | YES |
| 8C-ARCH-007 | Auth/role/account persistence architecture readiness | BLOCKED | TD-08/TD-09 IMPLEMENTATION BLOCKED; D-04 Manager read-only only; TD-10/TD-26/TD-29 unresolved | Approved role/permission model, auth/session/OTP persistence model, revocation policy | Security and authorization defects | Resolve TD-08/09/10/26/29 and 8B-DEC-012/013 | Owner / Security / Backend | YES |
| 8C-ARCH-008 | Audit/config/reporting architecture readiness | PARTIAL | 8B-02/03 define audit log, support config, report export event conceptually; 8B-02 clarifies optional human/system actor | Audit access/retention owner, report source/materialization, approved export scope/data lineage | Compliance/traceability gaps | Resolve 8B-DEC-014/017/018/019 | Owner / Security / Ops | YES |
| 8C-ARCH-009 | Data lifecycle / retention / deletion / anonymization model | TBD | 8B-01 sec 8/9 and 8B-04 8B-DEC-019 mark privacy/retention/anonymization TBD; no periods invented | Retention classes, deletion/anonymization rules, legal/privacy basis | Over-retention or unlawful deletion/privacy risk | Owner/legal/privacy decision; specialist validation | Owner / Legal / Privacy | YES |
| 8C-ARCH-010 | Location data architecture boundary | PASS (boundary) / TBD (future) | OD-8-05: GPS/location ingestion and external matching outside initial scope; driver_locations conceptual/historical only | Future location model decisions if ever in scope | Location privacy/scope creep risk | Preserve OD-8-05; separate future decision package | Owner / Security | NO (current boundary) / YES (if expanded) |
| 8C-ARCH-011 | Wallet/rating conflict containment | PARTIAL | 8B-02/03/04 keep wallet and rating as conflict/TBD/deferred conceptual only; no schema/rule approval | Owner scope resolution for wallet (8B-DEC-008) and rating (8B-DEC-009) | Accidental implementation of conflicted domain | Owner decision before any domain design/implementation | Owner / Product | YES |
| 8C-ARCH-012 | Transactional consistency needs (conceptual) | NOT ASSESSED (design-level only) | 8B mentions snapshots/history/ledger concepts; no approved transaction boundaries or physical schema | Transaction boundary matrix (order/payment/promo/wallet-sim/audit), idempotency persistence model, concurrency rules | Double-spend/duplicate order/payment/promo redemption risk in future implementation | Define conceptual transaction invariants during TD-16 package prep (docs only) | Backend / Architect | YES |

## 5. Architecture Gaps Blocking Physical Schema Proposal

- 8B-DEC-001 TD-16 first-scope selection.
- 8B-DEC-002 service identifier/key strategy.
- 8B-DEC-004 order model for Makanan/Kirim.
- 8B-DEC-005 payment model/source of truth/cardinality.
- 8B-DEC-006 pricing/fare snapshot strategy.
- 8B-DEC-012 role/permission model.
- 8B-DEC-013 auth/session/OTP persistence model (blocked).
- 8B-DEC-019 privacy/retention/anonymization/deletion.

## 6. Readiness Verdict (8C-02)

- **Architecture readiness (conceptual documentation):** **PARTIAL**.
- **Architecture readiness (physical schema authorization):** **BLOCKED / TBD**.
- **Rationale:** Conceptual ERD/table/decision review exists and conflicts are explicitly contained, but core model decisions and blocked gates prevent any physical schema approval.

## 7. Non-Authorization Statement

This assessment does not approve TD-16, physical schema, DDL, migration, or implementation. Conceptual diagrams are not implementation authorization.
