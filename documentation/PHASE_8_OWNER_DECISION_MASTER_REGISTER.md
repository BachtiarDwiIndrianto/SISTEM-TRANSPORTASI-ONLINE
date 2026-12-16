# PHASE 8 - OWNER DECISION MASTER REGISTER

**Project:** OJEK ONLINE  
**Phase:** 8 - Owner Decision Resolution (Consolidation)  
**Date:** 2026-12-16 (current addendum; historical sections retain original dates)
**Mode:** READ-ONLY REVIEW + DECISION REGISTER + OWNER REVIEW PACKAGE  
**Status:** MASTER REGISTER COMPLETE (DOCUMENTATION) - AWAITING OWNER REVIEW - DATABASE IMPLEMENTATION NOT AUTHORIZED

## 1. Purpose and Boundaries

This register consolidates all open/recorded decisions, gates, evidence prerequisites, and dependencies required before any database/backend implementation authorization request is considered.

- This document does **not** make Owner decisions.
- This document does **not** change CR/G/TD/OD/D statuses.
- This document does **not** authorize coding, SQL/DDL, migration, schema creation, DB activation/connection, tests/build/server/deployment/integrations.
- Missing source documents are recorded as `NOT FOUND`; no assumptions substituted.

## 2. Sources Reviewed (Read-Only)

| Source | Status |
|---|---|
| `documentation/PHASE_8_SCOPE_AND_READINESS_PLAN.md` | FOUND / reviewed |
| `documentation/PHASE_8_OWNER_SCOPE_DECISION.md` | FOUND / reviewed |
| `documentation/PHASE_8_OWNER_DECISION_RECORD.md` | FOUND / reviewed |
| `documentation/PHASE_8A_BACKEND_FOUNDATION_PLAN.md` | FOUND / reviewed |
| `documentation/PHASE_8B_01_DATABASE_INVENTORY.md` | FOUND / reviewed |
| `documentation/PHASE_8B_02_CONCEPTUAL_ERD.md` | FOUND / reviewed |
| `documentation/PHASE_8B_03_TABLE_STRUCTURE_REVIEW.md` | FOUND / reviewed |
| `documentation/PHASE_8B_04_DATABASE_DECISION_REVIEW.md` | FOUND / reviewed |
| `documentation/PHASE_8C_01_DATABASE_ENVIRONMENT_READINESS.md` | FOUND / reviewed |
| `documentation/PHASE_8C_02_DATABASE_ARCHITECTURE_READINESS.md` | FOUND / reviewed |
| `documentation/PHASE_8C_03_DATABASE_SECURITY_GOVERNANCE_READINESS.md` | FOUND / reviewed |
| `documentation/PHASE_8C_04_DATABASE_MIGRATION_OPERATIONAL_READINESS.md` | FOUND / reviewed |
| `documentation/PHASE_8C_05_DATABASE_GATE_DECISION_READINESS.md` | FOUND / reviewed |
| `documentation/PHASE_8C_FINAL_READINESS_ASSESSMENT.md` | FOUND / reviewed |
| `documentation/PHASE_8D_SERVICE_CATALOG_API_CONTRACT.md` | FOUND / reviewed |
| `documentation/PHASE_7D_FINAL_CONSOLIDATED_RECONCILIATION.md` | FOUND / reviewed |
| `documentation/POST_PHASE_7D_OWNER_REVIEW.md` | FOUND / reviewed |
| `documentation/PRD_SistemTransportasiOnline.md` | FOUND / reviewed (targeted evidence) |
| `documentation/DATABASE.md` | FOUND / referenced by 8B/8C (baseline) |
| `documentation/API_SPECIFICATION.md` | FOUND / referenced by prior phases (not re-audited end-to-end) |
| Design/decision docs referenced (DESIGN_FREEZE/MASTER_FEATURE_LIST) | Referenced by 8B/8C records; not separately modified |
| Repo evidence (read-only): `BackEnd/.env.example`, `BackEnd/package.json`, `BackEnd/src/db/schemaManifest.js`, `BackEnd/src/db/migrationPlan.js` | FOUND / reviewed |
| Missing expected repo evidence: `BackEnd/src/db/connection.js`, `BackEnd/src/db/seedPlan.js`, root docker compose/env files | NOT FOUND |

## 3. Gate Baseline (Unchanged)

| Gate / Decision | Status (unchanged) | Notes |
|---|---|---|
| CR-01..CR-12 | OPEN | CR-09 and CR-10 UNASSESSED / NEEDS MORE EVIDENCE as previously recorded |
| G01-G10 | NOT MET | No acceptance closed |
| TD-08 / TD-09 | IMPLEMENTATION BLOCKED | Auth/account lifecycle/OTP/session implementation remains blocked |
| TD-16 | PROPOSED / NOT APPROVED | Physical schema/DDL blocked |
| TD17-01 / Q-ODR-016 | PENDING - ENVIRONMENT CONFIRMATION REQUIRED (custodian recorded) | Custodian recorded (Bachtiar Dwi Indrianto, coordination/environment confirmation only; no activation/access/secret/production/admin/DDL/migration/implementation authority). Environment confirmation evidence still PENDING/review required. |
| TD-17 | Partial approvals only | Full DB/migration gate TBD/BLOCKED |
| Independent Specialist Validation | PENDING | Owner dual-role is not independent validation |
| D-01..D-05 | Recorded (limited meaning) | Unchanged |
| OD-8-01..OD-8-10 | Recorded (2026-12-15) | Unchanged |
| Phase 8 technical implementation | NOT AUTHORIZED | Planning/documentation only |

## 4. Section A - Phase 8 Owner Decisions (OD-8-01..OD-8-10)

| ID | Topic | Recorded decision/status | Boundaries (must not be expanded) | Open follow-up | Owner action needed | Blocker? |
|---|---|---|---|---|---|---|
| OD-8-01 | Phase 8 planning scope | YES (recorded) | Planning/docs 8A-8E only; no runtime implementation | None for scope | Keep boundary enforced | No (scope boundary) |
| OD-8-02 | P-8A-MIN implementation authorization candidate | LATER | Not an implementation approval | Separate future proposal + formal approval required | Decide only in separate proposal | YES for P-8A-MIN implementation |
| OD-8-03 | Static non-sensitive health endpoint in future P-8A-MIN | NO | No health endpoint implementation now | Revisit only by explicit future decision | None now | YES if someone proposes health endpoint now |
| OD-8-04 | First 8D contract domain | SERVICE CATALOG (recorded) | 8D docs only; no runtime/API code | Keep 8D-01/02 alignment | None now | No |
| OD-8-05 | GPS/location ingestion/external matching outside initial scope | YES (boundary recorded) | No GPS ingestion/live tracking/operational location storage in initial scope | Future location model needs separate decision package | Preserve boundary | YES for any GPS/location implementation |
| OD-8-06 | Prioritize TD-16 physical-schema review package (docs only) | YES (recorded) | Docs only; no DDL/migration/DB activation | Prepare TD-16 package after prerequisite decisions | Confirm scope/sequence when reviewing | YES for physical schema start |
| OD-8-07 / Q-ODR-016 | Custodian coordination for TD17-01 | DECIDED (OPTION A, 15 December 2026): custodian Bachtiar Dwi Indrianto recorded | Coordination/environment confirmation only; no env activation/verification/admin/secret/production/DDL/migration/implementation authority | Environment confirmation evidence record | Custodian coordination + environment confirmation evidence review | YES (for TD17-01 closure; evidence still pending) |
| OD-8-08 | Auth/account lifecycle implementation deferred | YES (recorded) | No auth/OTP/session/password/recovery implementation; TD-08/09/CR evidence unresolved | Future gate-closure package | Keep deferred | YES for auth implementation |
| OD-8-09 | Admin/Manager implementation deferred | YES (recorded) | Manager remains read-only (design boundary); no Admin/Manager implementation | Resolve TD-10/TD-26/TD-29 | Keep deferred | YES for Admin/Manager implementation |
| OD-8-10 | External providers/integrations unselected/inactive | YES (recorded) | No provider selection/activation/integration; no real money movement | Provider/legal/security review if ever proposed | Keep inactive | YES for any provider activation |

## 5. Section B - Phase 8B Database Decisions (8B-DEC-001..022 Baseline)

Baseline from 8B-04 (unchanged source table): **APPROVED (boundary recorded)=2, TBD=16, BLOCKED=2, PENDING=2**. Owner decisions Q-ODR-001..Q-ODR-021 are recorded individually in the Owner Decision Record; they are not all OPTION A (Q-ODR-001 is OPTION C and Q-ODR-002 is OPTION B). The 8B-04 status counts remain a historical source snapshot and do not supersede later Owner addenda. TD-16 remains PROPOSED/NOT APPROVED and no physical schema/DB implementation is authorized.

| ID | Topic | Primary status (baseline) | Secondary condition | What is already recorded | What is not decided | Source-supported alternatives | Impact if unresolved | Needed decision/evidence | Dependencies | Decision authority | Priority | Implementation blocker? |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 8B-DEC-001 | TD-16 first physical-schema review scope | DECIDED (C - Bertahap, 2026-12-15) | TD-16 remains PROPOSED/NOT APPROVED; this is scope-review approach only (not physical schema approval) | 8B-01/02/03 conceptual domain set exists; Owner selected staged review | Stage-1 core scope composition still to be drafted/reviewed under TD-16 package (docs only) | Staged/core-first (selected as approach). Wallet and Rating not automatically in stage-1 | TD-16 package still must be drafted and approved; no physical schema approval implied | Draft staged TD-16 review package (docs only) for Owner/Architect review | TD-16, 8B-DEC-004/005/012/019 | Owner + Architect | P1 | YES |
| 8B-DEC-002 | Service identifier strategy | DECIDED (B - Surrogate ID, 2026-12-15) | Conceptual identity decision only; no physical schema/type/sequence/constraint/FK implementation approval | Canonical service codes/names fixed in 8D (OJEK/MOBIL/FOOD/DELIVERY); Owner selected surrogate-ID-as-PK-candidate + `service_code` as unique business key | Physical type/format/sequence/constraint names/FK implementation details | Surrogate ID (PK candidate) + unique `service_code` business key (selected conceptually) | Residual physical-design details remain blocked until TD-16 package/review | Draft physical schema proposal (docs only) within TD-16 staged scope | 8D contract, TD-16, 8B-DEC-001 | Owner + Architect | P2 | YES (physical schema) |
| 8B-DEC-003 | Delivery naming/alias (Kirim/Kirim Barang) | DECIDED (A - Kirim, 2026-12-15) | Display-label decision only; no service-code/schema/API/implementation change | 8D canonical code `DELIVERY`, official display label `Kirim` (recorded) | None for display label; implementation/copy rollout remains outside scope | Official display `Kirim` selected (A). `DELIVERY` code unchanged | Minor naming inconsistency resolved at decision level; no implementation authorized | Apply consistent label in future authorized docs/UI work (no code change now) | 8D, PRD, Q-ODR-003 | Owner/Product | P2 | NO (display decision) |
| 8B-DEC-004 | Order model for Makanan/Kirim | DECIDED (A - Shared Order Header with Service-Specific Detail Tables, 2026-12-15) | Conceptual model approach only; no final ERD/physical schema/DDL/migration approval | 8B-02 Alternative A selected as approach: `orders` (conceptual header) + `food_order_details`/`food_order_items` + `shipment_details` | Final attrs/relations/cardinality/optionality/integrity/status transitions/payment-pricing-earnings-refund links/cancel-complete rules/physical keys-constraints-indexes/types/nullability/migration | Alt A selected (conceptual). Alt B not selected | Major design risk reduced at approach level; physical/final design still pending | Draft staged TD-16 package using this approach (docs only) + resolve dependent P1/P2 decisions | 8B-DEC-005/006/007/017, TD-16 | Owner + Architect | P1 | YES |
| 8B-DEC-005 | Payment model/source of truth | DECIDED (OPTION A - Order and Payment lifecycles separated, 15 Desember 2026) | Conceptual domain separation only; no schema/provider/wallet activation | Payment concepts separated; Owner selected Order vs Order-Payment vs Wallet domain separation | Final cardinality/source-of-truth fields, provider/flow rules, ledger/saldo/settlement/refund/topup/withdrawal rules, physical schema | Order: `orders`; Order Payment: `payments` + `payment_attempts`; Wallet: `wallet_accounts` + `wallet_transactions` (candidates only; Wallet scope still Q-ODR-008) | Reduced lifecycle/status mixing risk; final design still pending | Draft staged TD-16 package using domain separation (docs only); resolve Q-ODR-008 separately | OD-8-10, TD-14/TD-34, 8B-DEC-004, Q-ODR-008 | Owner + Architect/Finance | P1 | YES |
| 8B-DEC-006 | Pricing/fare snapshot strategy | DECIDED (OPTION A - Versioned Pricing Master + Immutable Fare Snapshot per Order, 15 Desember 2026) | Conceptual versioning/snapshot principle only; no formula/nominal/final schema | D-25 verified as tariff context; TD-11 relationship retained; Owner selected versioned master + immutable snapshot | Final structure/types/PK/FK/constraints/index/nullability/version mechanism/retention; formula & component rules remain separate | Versioned Pricing Master (traceable version+effective period conceptually) + immutable Fare Snapshot per order (historical record) | Reduced fare disputes/history inconsistency at principle level; final design still pending | Draft pricing concept in TD-16 package (docs only); formula/business rules separate | TD-11, D-25, 8B-DEC-004/005 | Owner + Finance + Architect | P2 | YES |
| 8B-DEC-007 / Q-ODR-007 | Driver commission/earning model | DECIDED (OPTION A - Percentage-Based Platform Commission from Order Base Value, 15 December 2026) | Conceptual percentage-based commission only; pending base value/formula/settlement definition | Driver earnings entity proposed; Owner selected percentage-based platform commission from order base value | Commission percentage, base value definition/components, formula, rounding/precision, cancellation/refund, earnings adjustments, cash/payment settlement, versioning/effective dates, physical schema | Order base value basis; derived driver earnings after applicable commission and approved adjustments (concept only) | Reduced inconsistency risk at principle level; final rules still pending | Define base value and calculation/settlement rules via later design and Owner decisions | TD-15, 8B-DEC-005/006 | Owner + Finance | P2 | YES (earnings domain) |
| 8B-DEC-008 / Q-ODR-008 | Internal OJEK Wallet conceptual scope | DECIDED (OPTION A - Approve OJEK Wallet as a conceptual system scope, 15 December 2026) | Conceptual simulation scope only; no schema/ledger/financial integration/implementation approval | Previously conflict/TBD; Owner reason (exact): "Wallet internal diperlukan sebagai fitur sistem, dengan seluruh saldo, top-up, pembayaran, dan penarikan tetap berupa simulasi." Recorded conceptual scope: customer wallet, simulated balance/top-up via bank transfer/external e-wallet, simulated order payment, simulated withdrawal, conceptual history, distinct from order payment lifecycle | Wallet ledger/account schema, debit-credit rules, reconciliation, limits, fees, refund/reversal, settlement, status catalogs, idempotency/concurrency, security/authorization, physical constraints, real financial integration | A: conceptual simulation scope recorded; B: old out-of-scope baseline; C: defer (not selected) | Reconciled at concept level; final design and gates still pending | Draft scoped wallet concept in TD-16 package only after required design/evidence; no implementation | OD-8-10, 8B-DEC-005, TD-17 | Owner (Product/Business) | P1 | YES |
| 8B-DEC-009 / Q-ODR-009 | Rating/Review scope conflict | DECIDED (OPTION A - Rating remains deferred / INACTIVE_MVP, 15 December 2026) | Deferred/INACTIVE_MVP preserved | PRD conflict recorded; Owner selected defer | Any later activation (new decision required) | A: deferred/INACTIVE_MVP (selected) | No activation/schema/calculation/fabricated rating data | Keep inactive | TD-21 | Owner (Product) | P1 | YES |
| 8B-DEC-010 / Q-ODR-010 | Merchant ownership model | DECIDED (OPTION A - Merchant managed by Admin; no independent Merchant account in current scope, 15 December 2026) | Admin-managed record only | Merchant management remains conceptual | Future merchant actor/account (new decision+gates) | A: Admin-managed, no merchant auth (selected) | Domain clarified; auth remains blocked | No merchant account/login/permissions invented | CR-001, TD-08/09/10/26/29, 8B-DEC-012 | Owner + Architect | P2 | YES |
| 8B-DEC-011 / Q-ODR-011 | Driver/vehicle document verification + storage/privacy | DECIDED (OPTION A - Minimal Driver document metadata and controlled private-storage references, 15 December 2026) | Conceptual boundary only; no storage implementation | Driver docs required conceptually | Verification states, retention, access controls, actual storage impl | A: minimal metadata + controlled private-storage references (selected) | Reduced privacy risk at principle level | No sensitive content in logs/ordinary responses; no implementation | D-05, TD-19/27/28/36 | Owner + Security/Legal | P2 | YES |
| 8B-DEC-012 / Q-ODR-012 | RBAC/permission model | DECIDED (OPTION A - Four primary roles: Customer, Driver, Admin, Manager read-only, 15 December 2026) | Conceptual baseline only; no middleware/permission implementation | D-04: Manager read-only | Full permission matrix details, enforcement implementation | A: Customer/Driver/Admin/Manager(read-only) (selected) | Role boundary clarified; implementation still gated | No permission/access middleware implementation | TD-10/26/29, D-04, OD-8-09 | Owner + Security/Architect | P1 | YES |
| 8B-DEC-013 / Q-ODR-013 | Auth/account lifecycle | DECIDED (OPTION A - Authentication lifecycle remains deferred / BLOCKED, 15 December 2026) | Deferred/BLOCKED preserved (Owner selected A, not B) | Auth lifecycle previously blocked | Password/OTP/session/reset/verification design/implementation | A: remain deferred/BLOCKED (selected); B not selected | No auth work authorized | No auth design/password/OTP/session/credential runtime work | TD-08/TD-09/CR-10 | Owner + Security | P1 | YES |
| 8B-DEC-014 / Q-ODR-014 | Audit/access/retention policy | DECIDED (OPTION A - Security and Operations as audit co-owners with clear accountability and reviewer separation, 15 December 2026) | Conceptual governance only; no operational controls invented | Audit log concept exists (read-only) | Retention periods, access lists, export controls, operational implementation | A: Security and Operations co-owners (selected) | Governance baseline recorded | No individual appointments/retention periods/operational audit controls invented | D-05, TD-22 | Owner + Security/Legal | P2 | YES |
| 8B-DEC-015 / Q-ODR-015 | Notification scope (in-app vs external) | DECIDED (OPTION A - In-app notifications only, 15 December 2026) | In-app only; external providers inactive | OD-8-10 states external integrations inactive | Any external channel/provider scope (new decision) | A: in-app only (selected) | External notification scope closed at concept level for now | No push/SMS/WhatsApp/email/provider activation | OD-8-10, TD-18 | Owner | P2 | YES |
| 8B-DEC-016 | Location/GPS exclusion boundary | APPROVED | Boundary approved; future model details TBD | OD-8-05 recorded | Future model details only (if ever) | Keep excluded now; future separate package | Scope/safety/privacy breach if ignored | Preserve boundary | OD-8-05 | Owner | P1 (guardrail) | NO (current boundary) / YES (if expanded) |
| 8B-DEC-017 / Q-ODR-017 | Reporting data source/materialization | DECIDED (OPTION A - Query-on-demand reporting, 15 December 2026) | Conceptual approach only; no materialized infrastructure | Reporting/CSV policy boundary exists | Specific report SQL/materialized impl details | A: query-on-demand (selected) | Reporting approach clarified | Manager CSV limited to actual/available/permitted data on approved MGR-003/004/005/006/007/010 when implemented; no fabricated rows/totals/metrics | 8B-DEC-018, TD-23/10/26/29 | Owner + Architect | P2 | YES |
| 8B-DEC-018 | CSV export permissions/data lineage | APPROVED | Boundary approved; approved report/data-scope details TBD | CSV only for approved Manager analytics/report screens with available data; no fabricated rows/totals | Approved screen/report list and field lineage | N/A (boundary fixed) | Data leakage/inaccurate exports | Owner defines approved report scope + lineage mapping | TD-10/23/26/29, 8A | Owner + Product/Data | P2 | YES (export implementation) |
| 8B-DEC-019 / Q-ODR-018 | Privacy, retention, anonymization, deletion | DECIDED (OPTION A - Establish privacy lifecycle policy framework before implementation, 15 December 2026) | Policy framework only; no durations/legal approval claimed | D-05/TD-19/27/28 establish requirement | Retention durations, legal basis specifics, implementation | A: policy framework before implementation (selected) | Baseline recorded | Covers collection, purpose/use, access, storage, retention, deletion, accountability | TD-19/27/28/22 | Owner + Legal/Security | P1 | YES |
| 8B-DEC-020 / Q-ODR-019 | Synthetic data provenance / demo-prod isolation evidence | DECIDED (OPTION A - Prepare synthetic-data provenance and isolation evidence package, 15 December 2026) | Evidence plan/recording only; CR-09 remains UNASSESSED | Synthetic Data Policy approved (D-06) | Actual evidence package contents and review result | A: prepare evidence package plan (selected) | Evidence work authorized as docs/evidence task only | No false real/integrated claims; synthetic business data not labeled DEMO solely because synthetic; simulated functionality disclosed | CR-09, D-06, D-01 | Owner + QA/Security | P1 | YES (readiness evidence) |
| 8B-DEC-021 / Q-ODR-021 | Database implementation sequencing / go-no-go | DECIDED (OPTION A - Dependency-based readiness sequence; independent documentation tasks may proceed in parallel, 15 December 2026) | Readiness sequencing only; still no-go for implementation | Migration plan exists but blocked by TD-16 | Any implementation start timing/authorization | A: dependency-based, evidence-first (selected) | Readiness path clarified without authorization | Independent docs may proceed in parallel; TD17-01 needs custodian coordination+environment confirmation; TD-16/TD-17 remain gated | TD-16, TD-17, TD17-01, CR-01..CR-12, ISV | Owner + Release/Architecture | P1 | YES |
| 8B-DEC-022 / Q-ODR-020 | Independent Specialist Validation | DECIDED (OPTION A - Proceed with independent specialist reviewer appointment, 15 December 2026) | Decision to proceed only; identity/acceptance/validation PENDING | Validation report says pending/required | Reviewer identity, acceptance, scope record, review result | A: proceed with appointment (selected) | Appointment path recorded; no validation claimed | Reviewer identity '-' = NOT YET IDENTIFIED / PENDING; acceptance PENDING; actual validation PENDING; no CR/G01-G10 closure | All CRs/Gates | Owner/Independent specialist | P1 | YES |

## Current Decision Addendum — Q-ODR-022–031 (16 December 2026)

The 15 December baseline rows above remain historical and unchanged. Current entries are recorded in PHASE_8_OWNER_DECISIONS_Q_ODR_022_031_ADDENDUM.md:

- Q-ODR-022/026: core transaction scope plus minimal Merchant data for Food; Wallet, Promo, Notifications and Manager reports are not automatic Stage-1 physical-schema scope.
- Q-ODR-023: Order and Payment lifecycles separate.
- Q-ODR-024: complete pricing snapshot and calculation audit; exact fields/formula are not supplied.
- Q-ODR-025: commission base is post-discount service value excluding tax and non-service charges; remaining calculation details TBD.
- Q-ODR-027: no retention duration decided.
- Q-ODR-028: no G03 residual-risk acceptance.
- Q-ODR-029: no specialist identity or acceptance.
- Q-ODR-030: does not open TD-08/09.
- Q-ODR-031: criteria ratified only; G01–G10 remain NOT MET.

The reconciliation is conceptual and does not approve TD-16. Gate baseline remains unchanged.

## Current Decision Addendum — Q-ODR-032–048 (16 December 2026)

The 15 December baseline and Q-ODR-022–031 section above remain historical and unchanged. Q-ODR-032–048 are recorded in `PHASE_8_OWNER_DECISIONS_Q_ODR_032_048_ADDENDUM.md` and appended to the canonical Owner Decision Record:

- Q-ODR-032–034 define system-validated Attempt success, one completing Attempt before Order `PAID`, separate Order/Payment lifecycle, Driver cash confirmation, and `PENDING_CONFIRMATION` while confirmation is absent. All flows are simulated.
- Q-ODR-035–042 define evidence-based Admin examination, separated recommendation/approval, `DISPUTED`, non-automatic rejection/deadline handling, distinct examination outcomes, separate payment mapping, and controlled reopening.
- Q-ODR-043–048 define duplicate-success exceptions, first validated success priority, unique internal order tie-break, no new Attempts after settlement, `SUPERSEDED` pending Attempts, and separately recorded `LATE_PAYMENT_EVENT` with retained history.
- Evidence minimums, role/RBAC detail, dispute deadline duration, evidence/audit retention and access, exception disposition, exact state placement and physical enforcement remain unresolved.

These decisions settle conceptual payment semantics; they do not approve TD-16, a physical schema, provider activation, real money movement, or implementation. The gate baseline above remains unchanged.
