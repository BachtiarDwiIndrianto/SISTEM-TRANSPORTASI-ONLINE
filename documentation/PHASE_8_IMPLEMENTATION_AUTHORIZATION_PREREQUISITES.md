# PHASE 8 - IMPLEMENTATION AUTHORIZATION PREREQUISITES

**Project:** OJEK ONLINE  
**Phase:** 8 - Owner Decision Resolution  
**Date:** 2026-12-15  
**Mode:** READ-ONLY REVIEW + PREREQUISITE CHECKLIST (DOCUMENTATION ONLY)  
**Status:** PREREQUISITES DOCUMENTED - AWAITING OWNER REVIEW / EVIDENCE / FORMAL AUTHORIZATION - DATABASE & BACKEND IMPLEMENTATION NOT AUTHORIZED

## 1. Purpose

This document lists prerequisites that must be satisfied **before an implementation authorization request** for database/backend may be submitted for formal consideration. 

**Critical boundary:** Satisfying items in this checklist does **not** automatically authorize coding, SQL/DDL, migration, schema creation, DB activation/connection, environment activation, integration, or deployment. Any implementation still requires a separate, explicit, formal Owner authorization record after prerequisites and evidence are reviewed.

## 2. Baseline (Unchanged)

- CR-01..CR-12: OPEN (CR-09 and CR-10 UNASSESSED).
- G01-G10: NOT MET.
- TD-08 / TD-09: IMPLEMENTATION BLOCKED.
- TD-16: PROPOSED / NOT APPROVED.
- TD17-01: PENDING - ENVIRONMENT CONFIRMATION REQUIRED.
- TD-17: partial approvals only (full DB/migration gate TBD/BLOCKED).
- Independent Specialist Validation: PENDING.
- D-01..D-05: recorded, unchanged (limited meaning).
- OD-8-01..OD-8-10: recorded, unchanged.
- Phase 8 technical implementation: NOT AUTHORIZED.

## 3. How to Read This Checklist

| Field | Meaning |
|---|---|
| Status | Current known status from reviewed sources (not changed by this doc) |
| Required before auth request? | YES = must be satisfied before requesting implementation authorization |
| Blocking | YES = blocks request/authorization until resolved |
| Evidence type | Decision / Design / Evidence / Review / Ops record |

## 4. Prerequisites

### 4.1 Prasyarat Keputusan Owner (Owner Decisions)

| ID | Prerequisite | Related IDs | Current status | Required before auth request? | Blocking | Evidence type | Notes |
|---|---|---|---|---|---|---|---|
| PREQ-OWN-001 | 8B-DEC-001..021 decision package recorded (Q-ODR-001..021) | 8B-DEC-001..021, Q-ODR-001..021 | RECORDED (OPTION A/C as specified, 15 December 2026) | YES (design/evidence/gates still required) | YES | Decision record | Decisions are conceptual/governance/readiness only. No schema/DDL/implementation/auth/payment/wallet/provider activation. |
| PREQ-OWN-002 | Record 8B-DEC-004 order model approach (Makanan/Kirim) | 8B-DEC-004 | DECIDED (A - Shared Order Header with Service-Specific Detail Tables, 2026-12-15; conceptual only) | YES (final physical design still required) | YES | Decision recorded + design follow-up | `orders` + `food_order_details`/`food_order_items` + `shipment_details` as conceptual candidates only. No final ERD/physical schema/DDL/migration approved. |
| PREQ-OWN-003 | Record 8B-DEC-005 payment model conceptual separation | 8B-DEC-005, TD-14/TD-34, OD-8-10, Q-ODR-008 | DECIDED (OPTION A, 15 Desember 2026): Order vs Order Payment vs Wallet domain separation (conceptual only) | YES (final design/gates still required) | YES | Decision recorded + design follow-up | `orders` / `payments` / `payment_attempts` / `wallet_accounts` / `wallet_transactions` are conceptual candidates only. Q-ODR-008 separately approves Wallet scope as conceptual and simulation-only; no provider activation, real money, ledger/schema/implementation is approved. |
| PREQ-OWN-004 | Record 8B-DEC-006 pricing/fare snapshot principle (conceptual) | 8B-DEC-006, D-25, TD-11 | DECIDED (OPTION A, 15 December 2026) | YES (final pricing design/rules still required) | YES | Decision recorded + design follow-up | No amount/formula/final structure approved. |
| PREQ-OWN-005 | Record 8B-DEC-007 commission model basis (conceptual) | 8B-DEC-007, Q-ODR-007, TD-15 | DECIDED (OPTION A, 15 December 2026) | YES (base value/formula/settlement design still required) | YES | Decision recorded + design follow-up | No percentage/amount/formula/settlement approved. |
| PREQ-OWN-006 | Record 8B-DEC-008/Q-ODR-008 conceptual Wallet scope | 8B-DEC-008, Q-ODR-008, OD-8-10 | DECIDED (OPTION A, 15 December 2026) | YES (wallet design/gates still required) | YES | Decision recorded + design follow-up | Simulation only; no real money/provider/gateway/settlement/schema/ledger. Distinct from order payment lifecycle. |
| PREQ-OWN-007 | Record 8B-DEC-012/Q-ODR-012 RBAC baseline (conceptual) | 8B-DEC-012, Q-ODR-012, TD-10/26/29 | DECIDED (OPTION A, 15 December 2026): Customer/Driver/Admin/Manager read-only | YES (permission matrix/enforcement design still required) | YES | Decision recorded + design follow-up | No permission/middleware implementation. |
| PREQ-OWN-008 | Resolve/record 8B-DEC-013 auth lifecycle (Q-ODR-013) | 8B-DEC-013, Q-ODR-013, TD-08/09, CR-10 | DECIDED (OPTION A, 15 December 2026): auth lifecycle remains deferred/BLOCKED | YES (gate remains blocking) | YES | Decision recorded | No auth design/password/OTP/session/credential runtime work. TD-08/TD-09/CR-10 remain blocking. |
| PREQ-OWN-009 | Record 8B-DEC-019/Q-ODR-018 privacy lifecycle policy framework | 8B-DEC-019, Q-ODR-018, TD-19/27/28 | DECIDED (OPTION A, 15 December 2026) | YES (policy details/evidence/legal review still required) | YES | Decision recorded + design follow-up | Covers collection/purpose-use/access/storage/retention/deletion/accountability. No retention durations/legal approval claimed. |
| PREQ-OWN-010 | Record TD17-01 custodian (Q-ODR-016) and complete environment confirmation evidence | OD-8-07, TD17-01, Q-ODR-016 | DECIDED (OPTION A, 15 December 2026): custodian Bachtiar Dwi Indrianto appointed for coordination/environment confirmation only | YES | YES | Decision recorded; evidence still required | No DB activation/admin/credential/secret/production access/schema/DDL/migration/implementation/gate change. Custodian appointment is not environment confirmation. |
| PREQ-OWN-011 | Record Q-ODR-020 reviewer-appointment decision; obtain actual independent validation | 8B-DEC-022, ISV, Q-ODR-020 | DECIDED (OPTION A, 15 December 2026): proceed with appointment | YES (validation still pending) | YES | Decision recorded; appointment/acceptance/review evidence still required | Reviewer identity supplied as '-' = NOT YET IDENTIFIED / PENDING. Acceptance PENDING. Actual validation PENDING. No CR/G01-G10 closure. |
| PREQ-OWN-012 | Record 8B-DEC-003 service display label rule (minor) | 8B-DEC-003, 8D | DECIDED (A - Kirim, 2026-12-15): official display label `Kirim`; internal code `DELIVERY` unchanged | NO (non-blocking) | NO | Decision recorded | Display-label decision only. No service-code/schema/API/frontend/DB implementation change. |
| PREQ-OWN-016 | Record/align 8B-DEC-002 service identifier strategy (if physical schema scope includes services) | 8B-DEC-002, 8D, TD-16 | DECIDED (B - Surrogate ID, 2026-12-15): surrogate ID = PK candidate; `service_code` = unique business key (OJEK/MOBIL/FOOD/DELIVERY unchanged). Conceptual only. | YES (physical schema details still required) | YES (for physical schema) | Decision recorded + design follow-up | No type/format/sequence/constraint/FK implementation approved. Keep 8D canonical service code/name stable. |
| PREQ-OWN-013 | Resolve 8B-DEC-010 merchant ownership model (if merchant domain in scope) | 8B-DEC-010, Q-ODR-010, CR-001 | DECIDED (OPTION A): Admin-managed; no independent Merchant account; no additional permissions invented | YES for merchant domain | YES | Decision + design follow-up | Ownership model recorded; executable/granular permissions, lifecycle and data model remain TBD. |
| PREQ-OWN-014 | Resolve 8B-DEC-011 driver document verification/storage boundary (if domain in scope) | 8B-DEC-011, Q-ODR-011, TD-27/36 | DECIDED (OPTION A): minimal metadata and controlled private-storage references | YES for driver-doc domain | YES | Decision + privacy/security review | Boundary recorded; verification states, role access, storage implementation and retention details remain TBD. |
| PREQ-OWN-015 | Confirm 8B-DEC-017/018 reporting source and approved CSV report/data lineage scope | 8B-DEC-017, 8B-DEC-018, Q-ODR-017, 8A, TD-23 | DECIDED (OPTION A): query-on-demand; conditional CSV boundary for MGR-003/004/005/006/007/010 | YES for reporting/CSV implementation | YES | Decision + mapping | Only actual, available, permitted data; source lineage, fields and implementation details remain TBD. |

### 4.2 Prasyarat Desain (Design)

| ID | Prerequisite | Related IDs | Current status | Required before auth request? | Blocking | Evidence type | Notes |
|---|---|---|---|---|---|---|---|
| PREQ-DES-001 | TD-16 physical-schema review package prepared (documentation only) for approved staged scope | TD-16, 8B-DEC-001, 8B-DEC-021 | NOT STARTED as approved package; TD-16 PROPOSED/NOT APPROVED (8B-DEC-001 approach = staged, recorded 2026-12-15) | YES | YES | Design package | No DDL/migration. Stage-1 core scope only; domain tambahan bertahap; Wallet/Rating not auto-included. |
| PREQ-DES-002 | ERD-to-table mapping reviewed for selected scope with conflicts resolved/excluded | 8B-02/03/04, 8B-DEC-001..019 | PARTIAL (conceptual) | YES | YES | Design review | Rating remains deferred / INACTIVE_MVP; Wallet is conceptual/simulation-only but not auto-included in the physical scope; unauthorized auth runtime remains excluded. |
| PREQ-DES-003 | Transaction/data-consistency invariants documented (conceptual) | 8B-DEC-004/005/006/007 | UNVERIFIED | YES | YES | Design doc | No runtime implementation. |
| PREQ-DES-004 | API-contract to data-model alignment reviewed for selected domain(s) | 8A, 8D, 8B | PARTIAL | YES for selected domain | YES | Design review | 8D currently Service Catalog only. |
| PREQ-DES-005 | Auth/session/OTP persistence design remains excluded unless TD-08/09 gate path is formally opened | 8B-DEC-013, TD-08/09, CR-10 | BLOCKED | YES | YES | Design boundary | No auth runtime design-to-implementation jump. |

### 4.3 Prasyarat Environment

| ID | Prerequisite | Related IDs | Current status | Required before auth request? | Blocking | Evidence type | Notes |
|---|---|---|---|---|---|---|---|
| PREQ-ENV-001 | TD17-01 environment confirmation record (authorized, dated, scoped) | TD17-01, OD-8-07, 8B-DEC-021 | PENDING | YES | YES | Ops/Owner record | No DB activation. |
| PREQ-ENV-002 | Environment separation evidence (dev/staging/prod or approved equivalent) | 8C-01, CR-09 context | UNVERIFIED | YES | YES | Evidence | Prevent demo/prod contamination. |
| PREQ-ENV-003 | DB access boundary/network controls documented | 8C-01/03 | UNVERIFIED | YES | YES | Evidence/design | Least privilege. |
| PREQ-ENV-004 | Secret-management process evidenced (no secrets in repo/docs) | 8C-01/03, .env.example placeholder only | PARTIAL/UNVERIFIED | YES | YES | Evidence | `.env.example` placeholders are not sufficient. |
| PREQ-ENV-005 | Migration execution authority/approval path recorded | TD-17, TD17-01 | PENDING/BLOCKED | YES | YES | Ops/Owner record | No execution now. |

### 4.4 Prasyarat Keamanan (Security)

| ID | Prerequisite | Related IDs | Current status | Required before auth request? | Blocking | Evidence type | Notes |
|---|---|---|---|---|---|---|---|
| PREQ-SEC-001 | Least-privilege DB role/grant matrix approved | 8C-03 | UNVERIFIED | YES | YES | Security design/evidence | No DB user creation now. |
| PREQ-SEC-002 | Audit event taxonomy and audit-log governance defined | 8B-DEC-014, 8C-03 | TBD/UNVERIFIED | YES | YES | Design/decision | Includes access/retention owner. |
| PREQ-SEC-003 | PII/data classification + minimization review completed | 8B-DEC-019, 8C-03 | UNVERIFIED | YES | YES | Security/privacy review | Covers identity/docs/location/support. |
| PREQ-SEC-004 | Auth/OTP/session security gate closure package (only if auth scope requested) | TD-08/09, CR-10, 8B-DEC-013 | BLOCKED | YES for auth scope | YES | Evidence + review | Auth implementation currently not authorized. |
| PREQ-SEC-005 | External provider/payment integration security/legal review (only if ever proposed) | OD-8-10, 8B-DEC-005/015 | NOT STARTED / INACTIVE | YES for provider scope | YES | Review/evidence | No active providers now. |
| PREQ-SEC-006 | Location/GPS privacy boundary preserved or separately approved | OD-8-05, 8B-DEC-016 | BOUNDARY APPROVED | YES (boundary check) | YES | Decision/review | No GPS ingestion/live tracking/operational storage in initial scope. |

### 4.5 Prasyarat Bukti dan Validasi Independen (Evidence & Independent Validation)

| ID | Prerequisite | Related IDs | Current status | Required before auth request? | Blocking | Evidence type | Notes |
|---|---|---|---|---|---|---|---|
| PREQ-EVD-001 | CR-09 synthetic data provenance + demo/production isolation evidence package | CR-09, 8B-DEC-020, G01-G10 | PENDING/UNVERIFIED | YES | YES | Evidence | Synthetic policy approval alone is insufficient. |
| PREQ-EVD-002 | CR-10 evidence package (if auth scope considered) | CR-10, TD-08/09 | UNASSESSED/BLOCKED | YES for auth scope | YES | Evidence | No closure by assumption. |
| PREQ-EVD-003 | G01-G10 evidence mapping/acceptance review package | G01-G10 | NOT MET | YES | YES | Evidence/review | No status change without evidence. |
| PREQ-EVD-004 | Independent specialist validation completed and recorded | 8B-DEC-022 | PENDING | YES | YES | Independent review | Owner dual-role is not independent validation. |
| PREQ-EVD-005 | TD-16 review record (approval/revision outcome) | TD-16 | PROPOSED/NOT APPROVED | YES | YES | Review record | Must be explicit formal record. |
| PREQ-EVD-006 | TD-17 remaining approvals/evidence assembled | TD-17 | PARTIAL/TBD/BLOCKED | YES | YES | Evidence/approval | Includes TD17-01. |

### 4.6 Prasyarat Migrasi dan Operasional (Migration & Operational)

| ID | Prerequisite | Related IDs | Current status | Required before auth request? | Blocking | Evidence type | Notes |
|---|---|---|---|---|---|---|---|
| PREQ-OPS-001 | Migration tooling selected/configured (not executed) and documented | 8C-04, migrationPlan.js | FAIL/BLOCKED (not configured) | YES | YES | Technical readiness doc | No migration execution. |
| PREQ-OPS-002 | Versioned migration + rollback runbook prepared | 8C-04 | UNVERIFIED/TBD | YES | YES | Ops doc | Rollback must be reviewed. |
| PREQ-OPS-003 | Backup procedure and restore verification evidence plan (and later verified evidence) | 8C-01/04 | UNVERIFIED | YES | YES | Ops evidence | Restore verification required before real migration. |
| PREQ-OPS-004 | Data integrity validation checklist (pre/post migration) prepared | 8C-04 | TBD | YES | YES | QA/Ops doc | No execution now. |
| PREQ-OPS-005 | Monitoring/alerting/incident ownership defined | 8C-01/04 | UNVERIFIED | YES | YES | Ops doc | Includes escalation/rollback authority. |
| PREQ-OPS-006 | Seed/synthetic data plan with provenance controls (no execution) | 8C-04, 8B-DEC-020 | UNVERIFIED/NOT FOUND (`seedPlan.js`) | YES for seeded envs | YES | QA/data doc | No PII; no demo/prod mixing. |

## 5. Domain-Specific Hard Boundaries (Non-Negotiable)

- **Internal OJEK Wallet:** conceptual scope approved (8B-DEC-008 / Q-ODR-008, OPTION A, 15 December 2026). Customer wallet, simulated balance/top-up via bank transfer/external e-wallet, simulated order payment, simulated withdrawal, and conceptual history are in scope; wallet records remain distinct from order payment lifecycle. No wallet ledger, balance rules, schema, transaction implementation, real-money/provider/gateway/settlement activation, or physical constraint is approved.
- **Rating:** Q-ODR-009 records deferred / INACTIVE_MVP. No table/feature activation by implication; any contrary PRD/DATABASE wording must be aligned to Q-ODR-009 without changing the Owner decision.
- **GPS/Location:** OD-8-05 preserved. No GPS ingestion, no live tracking, no operational location storage in initial scope.
- **External providers:** OD-8-10 preserved. No provider selection/activation/integration.
- **Auth:** TD-08/TD-09 blocked; no auth/account lifecycle implementation.
- **Manager:** read-only; CSV limited to approved Manager analytics/report screens with available data.

## 6. Minimum Submission Package for a Future Authorization Request (Documentation Bundle)

Before asking for implementation authorization, the request package should include (at minimum):

1. Owner decision record and follow-up scope for the selected request. Q-ODR-001/004/005/008/012/019 are recorded within conceptual limits; do not treat those records as final physical design or implementation approval. Complete remaining domain-specific details and gates applicable to the selected scope.
2. TD-16 physical-schema review package (docs) and formal TD-16 decision record.
3. TD17-01 environment confirmation record and TD-17 evidence bundle.
4. Security/privacy/governance package (roles/grants, audit/retention, PII minimization, CR-09 evidence; CR-10 if auth in scope).
5. Independent specialist validation record(s).
6. Migration/operations package (tooling, rollback, backup/restore verification, integrity checks, monitoring/ownership).
7. Explicit statement of scope exclusions still in force (wallet/rating/GPS/provider/auth as applicable).

## 7. Formal Authorization Statement

Even if all prerequisites above are satisfied, **implementation is NOT automatically authorized**. A separate explicit Owner/formal governance approval is required before any database/backend coding, DDL/migration, DB activation, integration, or deployment begins.

**PHASE 8 IMPLEMENTATION AUTHORIZATION PREREQUISITES DOCUMENTED ? AWAITING OWNER REVIEW / REQUIRED EVIDENCE / FORMAL AUTHORIZATION.**

## 8. Owner Decision Addendum — 16 December 2026

For current interpretation of Q-ODR-022–031, consult PHASE_8_OWNER_DECISIONS_Q_ODR_022_031_ADDENDUM.md. Q-ODR-022/026 set core transactions plus minimal Merchant data required for Food transactions as the staged schema review basis; Wallet, Promo, Notifications and Manager reports are not automatic Stage-1 physical-schema scope. Q-ODR-024 requires a complete pricing snapshot and calculation audit. Q-ODR-025 defines commission base as post-discount service value excluding tax and non-service charges; other calculation rules remain TBD.

These decisions do not complete PREQ-DES-001/002/003, approve TD-16, alter TD-08/09, or satisfy any evidence prerequisite. Q-ODR-027 sets no retention duration; Q-ODR-028 accepts no G03 residual risk; Q-ODR-029 records no reviewer identity/acceptance; Q-ODR-030 does not open TD-08/09; Q-ODR-031 ratifies G01–G10 criteria only, not evidence or acceptance. Existing gate statuses and implementation non-authorization remain unchanged.
