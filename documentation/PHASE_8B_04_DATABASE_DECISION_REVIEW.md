# PHASE 8B-04 - DATABASE DECISION REVIEW

**Project:** OJEK ONLINE  
**Phase:** 8B-04 (Database Design Review - Decision Review)  
**Date:** 2026-12-15  
**Mode:** READ-ONLY REPOSITORY REVIEW + DOCUMENTATION ONLY  
**Status:** DATABASE DECISION REVIEW COMPLETE (DOCUMENTATION) - DATABASE CODING NOT AUTHORIZED

## 1. Purpose and Boundary

This document consolidates the decision register required before any TD-16 physical-schema approval request. It summarizes recorded positions, unresolved decisions, and follow-up planning actions based on Phase 8B-01/02/03 and source records.

- Documentation only. No SQL/DDL/migration/schema/DB connection/DB activation.
- No code/config/dependency/runtime changes.
- No decision status is changed or assumed approved.

## 2. Baseline Sources (Read-Only)

- `documentation/PHASE_8B_01_DATABASE_INVENTORY.md`
- `documentation/PHASE_8B_02_CONCEPTUAL_ERD.md`
- `documentation/PHASE_8B_03_TABLE_STRUCTURE_REVIEW.md`
- `documentation/PHASE_8_OWNER_DECISION_RECORD.md` (OD-8-01..OD-8-10)
- `documentation/PHASE_8_OWNER_SCOPE_DECISION.md`
- `documentation/PHASE_8_SCOPE_AND_READINESS_PLAN.md`
- `documentation/PHASE_8A_BACKEND_FOUNDATION_PLAN.md`
- `documentation/PHASE_8D_SERVICE_CATALOG_API_CONTRACT.md`
- `documentation/PRD_SistemTransportasiOnline.md`
- `documentation/DATABASE.md`
- `documentation/PHASE_7D_FINAL_CONSOLIDATED_RECONCILIATION.md`
- `documentation/POST_PHASE_7D_OWNER_REVIEW.md`
- `BackEnd/src/db/schemaManifest.js` (repo fact)

## 3. Gate / CR / Decision Baseline (Unchanged)

| Item | Status (unchanged) |
|---|---|
| CR-01..CR-12 | OPEN (CR-09 and CR-10 UNASSESSED) |
| G01-G10 | NOT MET |
| TD-08 / TD-09 | IMPLEMENTATION BLOCKED |
| TD-16 | PROPOSED / NOT APPROVED |
| TD-17 | Partial approvals only; full DB/migration gate TBD/BLOCKED |
| TD17-01 | PENDING - ENVIRONMENT CONFIRMATION REQUIRED |
| Independent Specialist Validation | PENDING |
| D-01..D-05 | Recorded as approved with limited meaning (unchanged) |
| OD-8-01..OD-8-10 | Recorded (unchanged) |
| Synthetic Data Policy | APPROVED for policy use (provenance and demo/production isolation evidence not established) |
| Phase 8 technical implementation | NOT AUTHORIZED |

## 4. Decision Register

Status legend: **APPROVED** = recorded/approved in source (limited to recorded meaning), **PROPOSED** = draft candidate, **TBD** = unresolved, **BLOCKED** = gated/blocked by recorded decision, **PENDING** = waiting confirmation/evidence/appointment.

Classification rule (to avoid ambiguous counts): **Primary status** = one main decision state per ID. **Secondary condition** = additional context (e.g., boundary approved but scope detail TBD; or TBD plus gate/blocker). Secondary conditions do not create extra primary-status rows.

| ID | Decision question | Current recorded position | Source | Primary status | Secondary condition | ERD impact | Physical schema impact | Needs Owner decision? | Follow-up |
|---|---|---|---|---|---|---|---|---|---|
| 8B-DEC-001 | What entity scope is included in the first TD-16 physical-schema review package? | 8B-01/02/03 identify full conceptual domain set, but no TD-16 scope approval exists. | 8B-01 sec 10/12, 8B-02 sec 11, DATABASE.md, TD-16 | TBD | Blocked by TD-16 (PROPOSED / NOT APPROVED) | Controls which ERD entities become review candidates first. | Directly blocks physical schema boundary. | Yes | Owner to define first-pass include/exclude entities (minimum viable conceptual-to-physical scope) before TD-16 review request. |
| 8B-DEC-002 | Service identifier strategy: `service_code` business key vs numeric surrogate ID? | 8D/PRD/constants use canonical codes OJEK/MOBIL/FOOD/DELIVERY; DB key strategy not approved. | 8D contract, PRD, constants, 8B-01 OD-02 | TBD | Draft options proposed (no selection) | Affects Service Catalog PK/FK references. | Affects PK/FK types, uniqueness, joins. | Yes | Owner/architect decision; keep API canonical code stable regardless of internal key choice. |
| 8B-DEC-003 | Service display naming for Kirim/Kirim Barang (`DELIVERY`)? | Code/name canonical in 8D: `DELIVERY` / `Kirim`; PRD mentions Kirim/Kirim Barang wording. | 8D, PRD, 8B-01 | TBD | Naming/alias detail unresolved | Minor entity attribute semantics. | Display/localization column strategy TBD. | Yes | Confirm canonical display label and alias rules (no API/runtime change now). |
| 8B-DEC-004 | Order model for Makanan and Kirim: one `orders` + extensions vs separate order heads? | Both alternatives documented; no selection. | 8B-02 sec 9.A, 8B-01 OD-03, DATABASE.md | TBD | Alternatives documented; no selection | Major ERD shape and relationship cardinality. | Major table/fk/constraint design impact. | Yes | Owner selects model after reviewing lifecycle/payment/report implications. |
| 8B-DEC-005 | Payment model and source of truth (obligation/method/transaction/attempt separation). | 8B-02 separates concepts; manifest has payments + deferred payment_attempts; no final model. | 8B-02 sec 9.E, 8B-03 F1/F2, DATABASE.md, TD-14/34 | TBD | Blocked by TD-14/TD-34/provider gates for activation | Affects Order-Payment-PaymentAttempt relations. | Affects cardinality, status tables, constraints. | Yes | Define source of truth, cardinality (order:payment), and when attempts exist (if ever). |

> **Recording update (15 Desember 2026, Q-ODR-005 / 8B-DEC-005):** OPTION A recorded as conceptual separation of Order, Order Payment, and (Q-ODR-008 has recorded OPTION A approving conceptual Wallet scope) Wallet domains. Candidate entities: `orders`, `payments`, `payment_attempts`, `wallet_accounts`, `wallet_transactions`. This does not change baseline counts/status in this table and is not final schema/provider/wallet activation approval.

| 8B-DEC-006 | Pricing/fare snapshot strategy (versioning + immutable order snapshot). | service_pricing_versions deferred (TD-11); fare snapshot conceptual only. | 8B-03 E1/E2, manifest, TD-11/14/15 | TBD | Blocked by TD-11/TD-14/TD-15 unresolved rules | Affects Order-Pricing relations. | Affects snapshot columns/tables and auditability. | Yes | Decide minimum snapshot fields and version linkage before physical pricing schema. |

> **Recording update (15 Desember 2026, Q-ODR-006 / 8B-DEC-006):** OPTION A recorded as conceptual versioned Pricing Master + immutable Fare Snapshot per order. No tariff amount/formula/final structure/type/PK/FK/index/nullability/version mechanism/retention/SQL/DDL/migration/backend approval. D-25 and TD-11 relationships retained. Baseline counts/status in this table are unchanged.

| 8B-DEC-007 | Driver commission/earning model and calculation source. | driver_earnings proposed; calculation rules unresolved. | 8B-03 F3, TD-15/14, manifest | TBD | Blocked by TD-15/TD-14 unresolved rules | Affects Order-DriverEarning relation. | Affects money fields, uniqueness, settlement states. | Yes | Define earning lifecycle and source-of-truth inputs (payment/order/pricing). |

> **Recording update (15 December 2026, Q-ODR-007 / 8B-DEC-007):** OPTION A recorded as conceptual percentage-based platform commission from an order base value to be defined later; driver earnings derived after applicable commission/approved adjustments. No percentage, amount, formula, rounding, settlement, base-value definition, final schema, or implementation approval. TD-15 and existing references retained. Baseline counts/status in this table are unchanged.

| 8B-DEC-008 | Internal OJEK Wallet scope conflict (product scope vs newer simulated-wallet plan). | PRD section 14 + DESIGN_FREEZE/MASTER_FEATURE_LIST indicate no internal OJEK Wallet in MVP/internal balance non-active; task context states simulated internal wallet planned (top-up simulation bank transfer/e-wallet external, withdrawable simulated balance, simulated states only; no real money/provider active). No Owner confirmation in reviewed decision records. | PRD, DESIGN_FREEZE_FINAL, MASTER_FEATURE_LIST_FINAL, 8B-01 sec 4/10/11, task context | TBD | Source conflict unresolved (no Owner confirmation) | Adds/removes Wallet domain from active ERD scope. | Would add/remove wallet tables/ledger constraints if ever approved. | Yes | Owner must resolve scope conflict; until then wallet remains conceptual conflict/TBD with no schema/ledger/rule approval. |

> **Recording update (15 December 2026, Q-ODR-008 / 8B-DEC-008):** Reason (exact): "Wallet internal diperlukan sebagai fitur sistem, dengan seluruh saldo, top-up, pembayaran, dan penarikan tetap berupa simulasi." OPTION A recorded approving OJEK Wallet as a conceptual system scope only (customer wallet, simulated balance/top-up via bank transfer or external e-wallet methods, simulated order payment, simulated withdrawal, conceptual history, distinct from order payment lifecycle). No real money/provider/gateway/settlement and no schema/ledger/accounting/limits/fees/refund/reversal/status catalog/idempotency/security/physical constraint approval. The baseline table and its counts/statuses above are unchanged.

| 8B-DEC-009 | Rating activation vs deferred. | PRD includes rating; manifest marks `ratings` deferred/INACTIVE_MVP (TD-21). | PRD, manifest, 8B-01, 8B-03 I1, TD-21 | TBD | Source conflict unresolved (PRD vs manifest/TD-21) | Rating entity remains deferred/conflict. | No ratings table approval. | Yes | Owner reconciles product scope vs TD-21 deferral; do not implement table/model. |
| 8B-DEC-010 | Merchant ownership and actor model (merchant as user/actor or admin-managed entity). | Proposed only; actor/onboarding unclear. | 8B-03 G1, CR-001, PRD | TBD | Proposed model not selected | Affects Merchant relations to User/Admin. | Affects FKs/ownership columns and access control. | Yes | Define merchant ownership/management model before merchant schema review. |
| 8B-DEC-011 | Vehicle/document verification model and storage-reference boundary. | Proposed entities; verification workflow/storage/retention TBD. | 8B-03 C1-C3, TD-27/36, D-05 | TBD | Blocked by TD-27/TD-36/privacy decisions | Affects Driver-Document-Vehicle relations. | Affects status fields, review metadata, sensitive data handling. | Yes | Define minimum verification metadata and storage-reference policy; no PII/secrets in docs. |
| 8B-DEC-012 | Role and permission model (Admin/Manager/Driver/Customer). | D-04 records Manager read-only; TD-10/TD-26/TD-29 unresolved for full model. | D-04, TD-10/26/29, 8A | TBD | Blocked by TD-10/TD-26/TD-29 unresolved decisions | Affects profile/role entities and access relations. | Affects role tables/constraints/policy mapping. | Yes | Owner/security decision on role model and permission granularity. |
| 8B-DEC-013 | OTP/session/auth persistence model. | D-01..D-05 allow limited scaffold context; TD-08/TD-09 implementation blocked. | D-01..D-05, TD-08/09, 8A, 8B-03 A2/A3 | BLOCKED | TD-08/TD-09 IMPLEMENTATION BLOCKED; CR-10 UNASSESSED | Auth entities remain conceptual only. | No auth/session/OTP physical schema approval. | Yes | Keep blocked until required gates/CR evidence resolved; no runtime/auth DB implementation. |
| 8B-DEC-014 | Audit log access and retention owner. | Audit log proposed; access/retention/owner TBD. | 8B-03 K1, 8B-01 OD-05, D-05, TD-22 | TBD | Owner/policy not assigned | Affects Audit visibility relations. | Affects retention/immutability/index policy (conceptual). | Yes | Assign policy owner and minimum access/retention rules (no new retention period invented). |
| 8B-DEC-015 | Notification scope (in-app only vs external channels). | Notifications proposed/blocked; no external provider active. | OD-8-10, TD-18, 8B-03 J1 | TBD | Blocked for external provider activation (OD-8-10/TD-18) | Limits Notification entity behavior. | Limits channel/provider reference fields. | Yes | Confirm in-app-only conceptual scope for initial design; keep providers inactive. |
| 8B-DEC-016 | Location/GPS exclusion boundary. | OD-8-05: GPS/location ingestion and external matching outside initial scope; `driver_locations` conceptual only. | OD-8-05, 8B-01, 8B-02 sec 9.D, 8B-03 C4 | APPROVED | Boundary approved; future location model details TBD | Keeps location entity out of initial implementation. | No operational location table/index activation in initial scope. | No (for boundary); Yes (for any future model) | Preserve boundary; any future location model requires separate decisions. |
| 8B-DEC-017 | Manager reporting source and materialization. | Manager read-only; TD-23 unresolved; manager_reports deferred/optional. | 8A, TD-23, 8B-03 L1, TD-10/26/29 | TBD | Blocked by TD-23/TD-10/TD-26/TD-29 unresolved scope | Affects reporting entities/views. | Affects snapshot/materialization design. | Yes | Define authoritative sources and whether materialized snapshots are needed. |
| 8B-DEC-018 | CSV export permissions and data lineage. | 8A allows CSV only for approved Manager analytics/report screens with available data; copy-only, no fabricated rows/totals. | 8A sec 10.5, TD-10/23/26/29 | APPROVED | Boundary approved; approved report/data-scope details TBD | Constrains reporting/export entities. | Constrains export metadata fields and access controls. | Yes (for screen/data scope details) | Define approved report list and lineage per exported field before implementation. |
| 8B-DEC-019 | Privacy, retention, anonymization, deletion. | Principles noted; no retention periods/policies invented. | 8B-01 sec 8/9, TD-19/27/28, D-02/D-05 | TBD | Policy owner/periods not decided | Affects lifecycle across user/order/location/document/audit entities. | Affects soft-delete/anonymization/retention columns and jobs (conceptual). | Yes | Owner/legal/privacy review to define policy; keep TBD until approved. |
| 8B-DEC-020 | Synthetic data provenance and demo/production separation evidence. | Synthetic Data Policy APPROVED; provenance and demo/production isolation evidence not established. | POST_PHASE_7D_OWNER_REVIEW, 7D-16 review, 8B-01 sec 9 | PENDING | Policy approved; provenance/isolation evidence pending | Affects test/demo data expectations only. | No direct schema change, but blocks safe evidence claims for data environments. | Yes (for evidence acceptance) | Collect provenance and environment-separation evidence before claiming readiness. |
| 8B-DEC-021 | Migration/environment readiness (TD-16/TD-17/TD17-01). | TD-16 PROPOSED/NOT APPROVED; TD-17 partial only; TD17-01 PENDING environment confirmation. | Phase 8 Scope, POST_PHASE_7D_OWNER_REVIEW, 7D reconciliation, migrationPlan repo fact | BLOCKED | TD-16 not approved; TD17-01 pending confirmation; TD-17 partial only | Blocks transition from conceptual ERD to physical schema package. | Blocks physical schema/migration/DB activation. | Yes | Complete TD-16 review/approval path and TD17-01 environment confirmation; keep no DB ops. |
| 8B-DEC-022 | Independent specialist validation. | PENDING; Owner dual-role not independent specialist validation. | POST_PHASE_7D_OWNER_REVIEW, 7D reconciliation | PENDING | Independent validation not obtained | Limits confidence in design/security decisions. | Required before implementation readiness claims. | Yes (Owner to arrange) | Obtain independent security/DB/privacy/ops review as applicable. |

## 5. Decision Priority Grouping

Grouping uses primary status + secondary conditions from Section 4.

### 5.1 Blocking physical schema
- 8B-DEC-001 (TBD, TD-16 blocker), 8B-DEC-002 (TBD), 8B-DEC-004 (TBD), 8B-DEC-005 (TBD, TD-14/34 blocker), 8B-DEC-006 (TBD, TD-11/14/15 blocker), 8B-DEC-012 (TBD, TD-10/26/29 blocker), 8B-DEC-013 (BLOCKED, TD-08/09), 8B-DEC-019 (TBD), 8B-DEC-021 (BLOCKED, TD-16/TD17-01/TD-17 partial).

### 5.2 Blocking migration/database activation
- 8B-DEC-021 (BLOCKED; TD17-01 pending confirmation detail), 8B-DEC-022 (PENDING), 8B-DEC-013 (BLOCKED), 8B-DEC-019 (TBD), 8B-DEC-020 (PENDING evidence; policy approved).

### 5.3 Blocking specific domain only
- 8B-DEC-003 (service display, TBD), 8B-DEC-007 (commission/earning, TBD), 8B-DEC-008 (wallet conflict, TBD), 8B-DEC-009 (rating conflict, TBD), 8B-DEC-010 (merchant, TBD), 8B-DEC-011 (vehicle/docs, TBD), 8B-DEC-014 (audit access/retention, TBD), 8B-DEC-015 (notification, TBD), 8B-DEC-017 (reporting source/materialization, TBD), 8B-DEC-018 (CSV scope details, APPROVED boundary + TBD details).

### 5.4 Non-blocking for initial schema proposal (documentation can continue)
- 8B-DEC-003 (if alias handled outside physical key), 8B-DEC-018 scope-detail refinement after boundary, 8B-DEC-017 materialization choice (if reporting deferred) — still must not be assumed approved.

### 5.5 Requires independent validation
- 8B-DEC-022 (primary), and validation input recommended for 8B-DEC-012/013/019/020/021.

## 6. Consistency Review

### 6.1 Alignment checks

| Check | Result | Notes |
|---|---|---|
| 8B-02/03/04 vs 8B-01 | Aligned | Domains, conflicts, and candidate entities carried forward (wallet conflict, rating conflict, driver_locations conceptual only). |
| Service catalog vs 8D | Aligned | Canonical codes OJEK/MOBIL/FOOD/DELIVERY and names Ojek/Mobil/Makanan/Kirim preserved; no runtime contract change. |
| Backend boundary vs 8A | Aligned | Backend system of record; API-first; Manager read-only; CSV limited to approved Manager analytics/report screens with available data. |
| Owner decisions vs Phase 8 records | Aligned | OD-8-01..OD-8-10 unchanged; OD-8-05/08/09/10 boundaries preserved. |
| Gate/CR status vs 7D reconciliation | Aligned | CR-01..CR-12 OPEN (CR-09/CR-10 UNASSESSED), G01-G10 NOT MET, TD-08/09 blocked, TD-16 proposed/not approved, TD17-01 pending, TD-17 partial only, ISV pending. |

### 6.2 Contradiction checks performed (documentation review)

- No document states DB implementation is authorized.
- No document selects a final order model alternative.
- No document approves wallet ledger/table/rules.
- No document promotes `driver_locations` to initial GPS ingestion/live tracking/operational storage.
- No document treats rating as implementation-approved despite PRD mention.
- No document claims Manager mutation or unrestricted CSV export.

### 6.3 Unresolved issues / conflicts

1. **Internal OJEK Wallet scope (8B-DEC-008 / Q-ODR-008):** resolved at conceptual level by Owner OPTION A (15 December 2026), simulation only. Final design remains unapproved.
2. **Rating conflict (8B-DEC-009):** PRD feature presence vs manifest deferred/INACTIVE_MVP (TD-21).
3. **Order model (8B-DEC-004):** extension vs separate heads unresolved.
4. **Payment source-of-truth/cardinality (8B-DEC-005):** unresolved.
5. **Service key strategy and Kirim naming (8B-DEC-002/003):** unresolved.
6. **Auth/role persistence models (8B-DEC-012/013):** blocked/TBD.
7. **Reporting/CSV scope details (8B-DEC-017/018):** boundary recorded, detailed approved scope TBD.
8. **Privacy/retention/anonymization (8B-DEC-019):** TBD.
9. **Synthetic data provenance/demo-prod isolation evidence (8B-DEC-020):** pending evidence.
10. **TD-16/TD-17/TD17-01 and ISV (8B-DEC-021/022):** blocking.

## 7. Actual Decision Status Classification (This Register)

Audit basis: 8B-DEC-001 through 8B-DEC-022 (22 decisions). Each decision has exactly one **primary status**. Secondary conditions (gate/blocker, conflict, approved-boundary detail, or pending evidence) are listed separately and do not create overlapping primary counts.

| Primary status (non-overlapping) | Count | Decision IDs |
|---|---:|---|
| APPROVED (boundary recorded) | 2 | 8B-DEC-016, 8B-DEC-018 |
| TBD | 16 | 8B-DEC-001, 8B-DEC-002, 8B-DEC-003, 8B-DEC-004, 8B-DEC-005, 8B-DEC-006, 8B-DEC-007, 8B-DEC-008, 8B-DEC-009, 8B-DEC-010, 8B-DEC-011, 8B-DEC-012, 8B-DEC-014, 8B-DEC-015, 8B-DEC-017, 8B-DEC-019 |
| BLOCKED | 2 | 8B-DEC-013, 8B-DEC-021 |
| PENDING | 2 | 8B-DEC-020, 8B-DEC-022 |
| **Total** | **22** | 001-022 |

Secondary conditions (not counted as separate primary status):
- **Approved boundary but scope/detail TBD:** 8B-DEC-016 (future location model TBD), 8B-DEC-018 (approved report/data-scope details TBD).
- **TBD with gate/blocker condition:** 8B-DEC-001 (TD-16), 8B-DEC-005 (TD-14/TD-34), 8B-DEC-006 (TD-11/14/15), 8B-DEC-007 (TD-15/TD-14), 8B-DEC-011 (TD-27/TD-36/privacy), 8B-DEC-012 (TD-10/TD-26/TD-29), 8B-DEC-015 (OD-8-10/TD-18), 8B-DEC-017 (TD-23/TD-10/TD-26/TD-29).
- **Concept resolved, design TBD:** 8B-DEC-008 (Q-ODR-008 OPTION A, simulation scope only). **Deferred by Owner decision:** 8B-DEC-009 (Q-ODR-009 OPTION A, rating INACTIVE_MVP). **Deferred/BLOCKED by Owner decision:** 8B-DEC-013 (Q-ODR-013 OPTION A).
- **Pending evidence/policy split:** 8B-DEC-020 (Synthetic Data Policy APPROVED; provenance/demo-production isolation evidence PENDING).
- **Blocked with pending confirmation detail:** 8B-DEC-021 (TD-16 not approved; TD17-01 pending environment confirmation; TD-17 partial only).

*Count check:* 2 + 16 + 2 + 2 = 22 (no overlap).

## 8. Recommended Next Step (Planning Only)

Proceed to **Phase 8C Readiness Assessment** (documentation-only) to map TD-16/TD-17/TD17-01 evidence packages, Owner decision dependencies, and specialist validation prerequisites. Do not start DB coding/migration/activation.

## 9. Explicit Non-Authorization Statement

- Phase 8B-02/03/04 are documentation-only design review artifacts.
- No SQL, DDL, migration, physical schema, seed, fixture, DB connection, DB activation, or DB execution was performed.
- No source code/config/dependency/runtime/test/build/deployment was changed or run.
- TD-16 remains PROPOSED / NOT APPROVED; TD17-01 remains PENDING - ENVIRONMENT CONFIRMATION REQUIRED; TD-17 partial approvals remain limited.
- CR-01..CR-12 remain OPEN (CR-09/CR-10 UNASSESSED); G01-G10 remain NOT MET; TD-08/TD-09 remain IMPLEMENTATION BLOCKED; Independent Specialist Validation remains PENDING.
- D-01..D-05 and OD-8-01..OD-8-10 remain unchanged.
- **PHASE 8B-04 DATABASE DECISION REVIEW COMPLETE (DOCUMENTATION) - DATABASE CODING NOT AUTHORIZED**

> **Recording update (15 December 2026, Q-ODR-009..Q-ODR-021):** Owner recorded OPTION A for Q-ODR-009..Q-ODR-021 (see PHASE_8_OWNER_DECISION_RECORD.md ?15 and PHASE_8_OWNER_REVIEW_PACKAGE.md). Key effects: rating deferred/INACTIVE_MVP (009); merchant Admin-managed/no merchant account (010); minimal driver document metadata + controlled private-storage references (011); RBAC baseline Customer/Driver/Admin/Manager read-only (012); auth lifecycle deferred/BLOCKED by Owner choice A (013); Security+Operations audit co-owners with accountability/reviewer separation (014); in-app notifications only (015); TD17-01 custodian Bachtiar Dwi Indrianto for coordination/environment confirmation only (016, no activation/access/secret/authority/evidence fabrication); query-on-demand reporting with Manager CSV actual/available/permitted limits (017); privacy lifecycle policy framework before implementation (018); synthetic-data provenance/isolation evidence package plan (019, CR-09 still UNASSESSED); proceed with independent specialist reviewer appointment but reviewer identity "-" NOT YET IDENTIFIED/PENDING, acceptance/validation PENDING (020, no CR/G01-G10 closure); dependency-based readiness sequence with no implementation auto-authorization (021). The baseline table/counts above remain unchanged as historical 8B-04 source; all gates/CR/ISV/TD implementation statuses remain unchanged.

