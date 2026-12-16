# PHASE 8 - OWNER DECISION PRIORITY MATRIX

**Project:** OJEK ONLINE  
**Phase:** 8 - Owner Decision Resolution  
**Date:** 2026-12-15  
**Mode:** READ-ONLY REVIEW + PRIORITIZATION (DOCUMENTATION ONLY)  
**Status:** PRIORITY MATRIX COMPLETE (DOCUMENTATION) - AWAITING OWNER REVIEW - DATABASE IMPLEMENTATION NOT AUTHORIZED

## 1. Purpose

This matrix orders unresolved decisions/gates/evidence so Owner review can happen without implying implementation authorization. It does not set deadlines or assign unrecorded responsible persons.

## 2. Prioritization Rules

- P1 items block physical-schema review scope finalization or any implementation-authorization request.
- P2 items block domain-correct physical design for specific domains.
- P3 items block governance/evidence confidence and safe operational readiness.
- P4 items block migration/operations execution readiness (still no execution now).
- A decision may appear in multiple categories by impact; primary priority is listed first.

## 3. Priority 1 - Blocking Decisions (before physical schema / implementation request)

| Priority | ID | Type | Why blocking | Depends on | Must be resolved before | Owner action? | Evidence action? |
|---|---|---|---|---|---|---|---|
| P1 | 8B-DEC-001 | Owner/Architecture decision (RECORDED) | DECIDED 2026-12-15: C - Bertahap (staged TD-16 review approach). Stage-1 core scope must still be drafted as TD-16 package; Wallet/Rating not auto-included. | TD-16 status, 8B-DEC-004/005/012/019 | Drafting TD-16 physical-schema review package (docs only) | DONE (approach recorded) | YES (staged package drafting/review) |
| P1 | 8B-DEC-004 | Owner/Architecture decision (RECORDED) | DECIDED 2026-12-15: A - Shared Order Header with Service-Specific Detail Tables (`orders` + `food_order_details`/`food_order_items` + `shipment_details`, conceptual). Final attrs/relations/constraints/status/payment links still pending. | 8B-DEC-005/006/007/017, TD-16 | Draft staged TD-16 package using this approach (docs only) | DONE (approach recorded) | YES (dependent decisions + physical design review) |
| P1 | 8B-DEC-005 | Owner/Architecture/Finance decision (RECORDED) | DECIDED OPTION A (15 Desember 2026): separate Order and Payment lifecycles; Q-ODR-008 has ratified conceptual Wallet scope; Wallet remains a distinct domain from order payment. Final cardinality/source-of-truth fields, provider/flow, ledger/saldo/settlement/refund/topup/withdrawal still pending. | OD-8-10, TD-14/TD-34, 8B-DEC-004, Q-ODR-008 | Draft staged TD-16 package using domain separation (docs only) | DONE (conceptual decision recorded) | YES (final design + provider/wallet gates) |
| P1 | 8B-DEC-008 / Q-ODR-008 | Owner scope decision (RECORDED) | DECIDED OPTION A (15 December 2026): OJEK Wallet approved as conceptual system scope. Reason (exact): "Wallet internal diperlukan sebagai fitur sistem, dengan seluruh saldo, top-up, pembayaran, dan penarikan tetap berupa simulasi." Scope: simulated balance/top-up/order payment/withdrawal/history. Distinct from order payment lifecycle. No real money/provider/gateway/settlement or implementation approval. | OD-8-10, 8B-DEC-005, TD-17 | Draft scoped wallet concept (docs only); final design/gates still required | DONE (conceptual scope recorded) | YES (design/evidence) |
| P1 | 8B-DEC-012 / Q-ODR-012 | Owner/Security decision (RECORDED) | DECIDED OPTION A (15 December 2026): four primary roles Customer/Driver/Admin/Manager read-only. No permission/middleware implementation. | TD-10/26/29, D-04, OD-8-09 | Authz/permission design boundaries (docs only) | DONE (baseline recorded) | YES (permission matrix details still needed) |
| P1 | 8B-DEC-013 / Q-ODR-013 | Gate blocker (RECORDED) | DECIDED OPTION A (15 December 2026): authentication lifecycle remains deferred/BLOCKED. No auth design/password/OTP/session/credential runtime work. | TD-08/TD-09/CR-10 | Any auth implementation (still forbidden) | DONE (Owner confirmed defer/BLOCKED) | YES (gates still BLOCKED) |
| P1 | 8B-DEC-019 / Q-ODR-018 | Owner/Legal/Security decision (RECORDED) | DECIDED OPTION A (15 December 2026): establish privacy lifecycle policy framework before implementation (collection/purpose-use/access/storage/retention/deletion/accountability). No retention durations/legal approval claimed. | TD-19/27/28/22, D-05 | Data-governance design evidence | DONE (framework decision recorded) | YES (policy details/evidence still needed) |
| P1 | 8B-DEC-021 / Q-ODR-021 | Go/no-go blocker (RECORDED sequencing) | DECIDED OPTION A (15 December 2026): dependency-based readiness sequence; independent documentation may proceed in parallel. Still no-go for implementation. | TD-16, TD-17, TD17-01, CR-01..12, ISV | Any DB implementation request | DONE (sequencing recorded) | YES (prerequisites still required) |
| P1 | TD-16 | Technical gate | Physical schema/DDL not approved | 8B-DEC-001/002/004/005/006/012/019 | Any physical schema/DDL | YES | YES (review package) |
| P1 | TD17-01 / Q-ODR-016 | Environment gate (custodian recorded) | DECIDED OPTION A (15 December 2026): custodian Bachtiar Dwi Indrianto recorded for coordination/environment confirmation only. Environment confirmation evidence still PENDING. | OD-8-07 | Any DB env activation/migration | YES (custodian recorded) | YES (env confirmation evidence still required) |
| P1 | TD-17 | Technical gate | Full DB/migration gate partial/TBD/blocked | TD16, TD17-01, 8C-04 evidence | Any migration/DB activation | YES | YES |
| P1 | OD-8-07 / Q-ODR-016 follow-up | Custodian coordination (recorded) | Custodian recorded (Bachtiar Dwi Indrianto; coordination/environment confirmation only). Environment confirmation evidence remains pending. | OD-8-07, TD17-01 | TD17-01 confirmation evidence | YES (decision recorded) | YES (environment confirmation evidence) |

## 4. Priority 2 - Architecture Decisions

| Priority | ID | Domain impact | Why P2 | Depends on | Owner decision? | Evidence action? |
|---|---|---|---|---|---|---|
| P2 | 8B-DEC-002 | Service catalog identity strategy (RECORDED) | DECIDED 2026-12-15: B - Surrogate ID (PK candidate) + `service_code` as unique business key (OJEK/MOBIL/FOOD/DELIVERY unchanged). Conceptual only; physical type/format/sequence/constraint/FK implementation still TBD in TD-16. | 8D, TD-16, 8B-DEC-001 | DONE (identity strategy recorded) | YES (physical design details in TD-16 package) |
| P2 | 8B-DEC-003 | Service naming (RECORDED) | DECIDED 2026-12-15: A - Kirim. Official display label = `Kirim`; internal service code `DELIVERY` unchanged. Display decision only. | 8D, PRD | DONE (recorded) | NO (no implementation) |
| P2 | 8B-DEC-006 | Pricing/fare (RECORDED) | DECIDED OPTION A (15 Desember 2026): versioned Pricing Master + immutable Fare Snapshot per order (conceptual). D-25/TD-11 retained. Formula/nominal/final structure/version mechanism still pending. | TD-11/14/15, D-25, 8B-DEC-004/005 | DONE (principle recorded) | YES (final pricing rules/design in TD-16) |
| P2 | 8B-DEC-007 / Q-ODR-007 | Earnings/commission (RECORDED) | DECIDED OPTION A (15 December 2026): percentage-based platform commission from order base value (conceptual). TD-15 basis retained. Commission percentage, base value definition/components, formula, rounding, cancellation/refund, earnings adjustments, settlement, and versioning still pending. | TD-15/14, 8B-DEC-005/006 | DONE (conceptual basis recorded) | YES (final rules/design) |
| P2 | 8B-DEC-009 / Q-ODR-009 | Scope conflict (RECORDED) | DECIDED OPTION A (15 December 2026): rating remains deferred / INACTIVE_MVP. No activation/schema/calculation/fabricated rating data. | TD-21 | Rating domain inclusion/exclusion in TD-16 | DONE (defer recorded) | NO (unless re-opened by new decision) |
| P2 | 8B-DEC-010 / Q-ODR-010 | Ownership/auth decision (RECORDED) | DECIDED OPTION A (15 December 2026): merchant managed by Admin; no independent Merchant account in current scope. | CR-001, TD-08/09/10/26/29 | Merchant schema/auth scope | DONE (scope recorded) | YES (auth gates remain blocked) |
| P2 | 8B-DEC-011 / Q-ODR-011 | Privacy/security decision (RECORDED) | DECIDED OPTION A (15 December 2026): minimal Driver document metadata and controlled private-storage references. No sensitive content in logs/ordinary responses; no actual storage implementation. | TD-27/36, D-05, TD-19/28 | Driver-doc domain detail | DONE (boundary recorded) | YES (privacy/security review still needed) |
| P2 | 8B-DEC-017 / Q-ODR-017 | Reporting decision (RECORDED) | DECIDED OPTION A (15 December 2026): query-on-demand reporting. Manager CSV limited to actual/available/permitted data for approved MGR-003/004/005/006/007/010 when implemented; no fabricated rows/totals/metrics; no materialized infrastructure. | TD-23, 8B-DEC-018 | Reporting design | DONE (approach recorded) | YES (implementation still gated) |
| P2 | 8B-DEC-018 details | CSV report scope/lineage | Boundary approved; details TBD | 8A boundary, TD-10/23/26/29 | YES | YES (lineage mapping) |

## 5. Priority 3 - Security and Governance

| Priority | ID | Type | Why P3 | Depends on | Owner decision? | Evidence action? |
|---|---|---|---|---|---|---|
| P3 | 8B-DEC-014 | Governance decision | Audit access/retention owner needed before ops/governance claims | D-05, TD-22, 8B-DEC-019 | YES | MAYBE |
| P3 | 8B-DEC-015 | Scope/governance decision | External notifications remain blocked by OD-8-10; in-app boundary should be explicit | OD-8-10, TD-18 | YES | NO |
| P3 | 8B-DEC-020 | Evidence | Synthetic data policy approved but provenance/demo-prod isolation evidence pending | CR-09, G01-G10 | NO (policy already approved) | YES |
| P3 | 8B-DEC-022 | Evidence/review | Independent specialist validation pending | readiness package completeness | YES (arrange) | YES |
| P3 | CR-01..CR-12 | Evidence/closure process | All remain OPEN (09/10 UNASSESSED); cannot be closed by assumption | per-CR evidence packages | YES for acceptance | YES |
| P3 | G01-G10 | Acceptance evidence | All NOT MET | CR evidence and controlled checks | YES for acceptance | YES |
| P3 | ISV | Independent evidence | Required for confidence/governance | P1/P2/P3 docs and evidence | YES (arrange) | YES |

## 6. Priority 4 - Operational Readiness

| Priority | ID | Type | Why P4 | Depends on | Owner decision? | Evidence action? |
|---|---|---|---|---|---|---|
| P4 | 8C-ENV/OPS-001 | Environment confirmation | No authorized DB environment | TD17-01, OD-8-07 | YES | YES |
| P4 | 8C-ENV/OPS-002 | Environment separation | Dev/staging/prod separation unverified | TD17-01 | YES/OPS | YES |
| P4 | 8C-OPS-003 | Migration toolchain readiness | migration tool not configured; execution blocked | TD-16/17/TD17-01 | NO | YES (technical planning) |
| P4 | 8C-OPS-004 | Backup/restore/rollback | No verified procedures/evidence | TD17-01, env owner | YES (owner/policy) | YES |
| P4 | 8C-OPS-005 | Monitoring/incident ownership | No operational ownership evidence | TD17-01 | YES | YES |
| P4 | 8C-OPS-006 | Seed/synthetic data procedure | No seed plan/provenance/isolation evidence | 8B-DEC-020, CR-09 | NO | YES |

## 7. Dependency Order (Recommended Sequence)

1. **Owner confirms boundaries remain in force** (OD-8-01/05/08/09/10; no wallet/rating/GPS/provider scope creep). Keep 8B-DEC-016 (location/GPS boundary) and OD-8-05 as guardrails. 8B-DEC-001 recorded as staged approach (no schema approval).
2. **P1 Owner decision recording (15 December 2026):** Q-ODR-001..Q-ODR-021 have individually recorded choices; Q-ODR-001 is OPTION C and Q-ODR-002 is OPTION B; consult each row and the Owner Decision Record for the remaining choices. P1 decision recording includes 8B-DEC-001/004/005/008/012/013/019/020/021/022; **8B-DEC-013 remains deferred/BLOCKED by Owner choice (A)**. 8B-DEC-020 evidence is still required despite the decision. 8B-DEC-022 appointment decision is recorded but reviewer identity ("-" supplied, NOT YET IDENTIFIED), acceptance, and actual validation remain PENDING. Staged TD-16 package/evidence/gates still required; no implementation authorized.
3. **TD17-01 custodian recorded (Q-ODR-016, 15 December 2026):** Bachtiar Dwi Indrianto (coordination/environment confirmation only). Prepare TD17-01 environment confirmation evidence package (no activation/access/secret/production/admin/DDL/migration).
4. **Prepare TD-16 physical-schema review package (documentation only)** for selected scope.
5. **Resolve P2 domain decisions** needed by selected TD-16 scope (8B-DEC-002/006/007/009/010/011/017/018 details as applicable).
6. **Complete P3 governance/evidence** (8B-DEC-014/015, 8B-DEC-020 evidence, CR/G evidence packages, ISV).
7. **Complete P4 operational readiness evidence** (backup/restore/rollback, migration tooling plan, monitoring/ownership, seed plan) for approved environment.
8. **Only then** prepare a separate implementation-authorization request (still requires formal approval).

## 8. Items That Can Be Decided by Owner vs Need Evidence/Validation

| Can be decided by Owner (decision) | Needs technical evidence / specialist validation (not just decision) |
|---|---|
| 8B-DEC-001,002,003,004,005,006,007,008,009,010,012,014,015,017,018,019,021 scope/details, OD-8-07/Q-ODR-016 custodian recorded (env confirmation pending) | 8B-DEC-013 gate closure evidence, 8B-DEC-020 provenance/isolation evidence, 8B-DEC-021 readiness evidence, 8B-DEC-022 reviewer identity/acceptance/validation (PENDING), CR-01..12 evidence, G01-G10 acceptance evidence, TD17-01 env confirmation record, backup/restore/rollback verification |
| Wallet/rating scope conflict resolution (8B-DEC-008/009) | Any security/privacy/legal compliance review for sensitive domains (auth, PII, docs, location, payments) |

## 9. Explicit Non-Authorization

This matrix does not authorize implementation, database work, or gate closure. It only orders decisions and evidence.

## 10. Addendum — Q-ODR-022–031 (16 December 2026)

Earlier priority rows remain historical. Current decision wording is in PHASE_8_OWNER_DECISIONS_Q_ODR_022_031_ADDENDUM.md and the canonical Owner Decision Record.

| Priority | Decision | Current follow-up |
|---|---|---|
| P1 | Q-ODR-022/026: core transaction scope plus minimal Merchant data for Food; Wallet, Promo, Notifications and Manager reports are not automatic Stage-1 physical schema. | Align TD-16 draft and obtain formal scope/package disposition; status remains PROPOSED / NOT APPROVED. |
| P1 | Q-ODR-023/024/025: separate Order/Payment; complete pricing snapshot and calculation audit; commission base post-discount service value excluding tax/non-service charges. | Include conceptual requirements in TD-16 review; fields/formula/percentage/settlement details still need design/decision as applicable. |
| P2 | Q-ODR-027: retention duration not decided. | Privacy/Security advice then formal Owner decision; do not invent duration. |
| P2 | Q-ODR-028: no G03 residual-risk acceptance. | Complete competent re-identification review before any later Owner disposition. G03 remains NOT MET. |
| P2 | Q-ODR-029: reviewer identity and acceptance absent. | Owner appointment and acceptance process; Independent Specialist Validation remains PENDING. |
| P1 | Q-ODR-030/031: TD-08/09 remain blocked; G criteria ratified but gates not passed. | Preserve auth deferral; collect evidence and use authorized gate acceptance process. |

No priority entry changes gate status or implementation authorization.
