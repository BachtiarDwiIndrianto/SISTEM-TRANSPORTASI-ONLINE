# TD-16 Staged Schema Review Package — Draft

**State:** PROPOSAL — NOT APPROVED. TD-16 remains **PROPOSED / NOT APPROVED**. Documentation-only review artifact; no DDL, migration, database operation, or implementation authorization.
**Review date:** 2026-12-16

## 1. Purpose and authority

Prepare a bounded conceptual-to-physical schema review package for Owner/Architecture disposition under Q-ODR-001 OPTION C and the existing TD-16 pathway. `PREQ-DES-001` requires a documentation package for the approved staged scope; it is not marked complete by this draft. Decisions are governed by `PHASE_8_OWNER_DECISION_RECORD.md` and its Master Register. Conceptual decisions constrain this proposal but do not approve a physical schema.

## 2. Decision layers

| Layer | Meaning in this package |
|---|---|
| APPROVED CONCEPT | Only the specific concept recorded in Q-ODR. No implication of physical entities/columns/constraints. |
| PROPOSED PHYSICAL REVIEW | Candidate scope/entities or questions for review. Not approved schema or DDL. |
| UNRESOLVED | Owner or authorized reviewer decision/evidence remains required. Keep TBD. |
| DEFERRED / EXCLUDED | Explicitly outside this stage or inactive by recorded decision. Do not create physical design for it in stage 1. |

## 3. Proposed minimum Stage-1 review scope

**PROPOSAL — NOT APPROVED:** review the core transaction domain across all four canonical services and the minimum Admin-managed Merchant data required for Food transactions. Include Customer, Driver, Vehicle, a shared Order Header with service-specific detail, Pricing Master/Fare Snapshot, Payment and individually identified Payment Attempts (including simulated cash confirmation), and Commission. This records the conceptual review boundary, not final attributes, relationships, cardinality, status catalogs, or physical schema. Wallet, Promo, Notifications and Manager Reports are not automatic Phase-1 physical-schema scope; Rating remains deferred/`INACTIVE_MVP`; authentication/session/OTP persistence remains excluded/BLOCKED. No provider activation, real payment settlement, real money movement, or operational location/GPS ingestion is authorized.

| Domain candidate | Stage-1 proposal | Reason / decision constraint |
|---|---|---|
| Service Catalog | Include conceptual canonical service identity for OJEK, MOBIL, FOOD, DELIVERY. | Q-ODR-002 strategy and Q-ODR-003 Kirim label are conceptual; physical properties remain TBD. |
| Order | Include shared conceptual `orders` header. | Q-ODR-004 records shared header with service-specific detail tables. |
| OJEK/MOBIL details | In conceptual review scope under shared Order Header/service-detail approach. | Q-ODR-004; exact detail attributes/relations remain TBD. |
| FOOD details and Merchant | In scope with minimal Admin-managed Merchant data needed for Food transactions. | Q-ODR-010/026; exact minimum data, relationships and lifecycle remain TBD; no independent login/permission implied. |
| DELIVERY details | In conceptual review scope under shared Order Header/service-detail approach. | Q-ODR-003/004; exact detail attributes/relations remain TBD. |
| Payment and Attempts | In conceptual review scope, including separate lifecycles, cash confirmation, disputes, completing Attempt, supersession and late events. | Q-ODR-005/023/032–048; all internal simulation; physical model and enforcement remain TBD. |
| Pricing/Fare | In conceptual review scope: versioned Pricing Master and immutable Fare Snapshot with calculation audit requirements. | Q-ODR-006/024; no final field list/formula/amount/precision/physical structure approved. |
| Commission | Include conceptually using post-discount service-value basis, excluding tax and non-service charges. | Q-ODR-007/025; rate, exact formula, rounding, adjustments, settlement and recognition timing remain TBD. |

## 4. Approved concepts applicable to the package

- Four canonical service codes: `OJEK`, `MOBIL`, `FOOD`, `DELIVERY`; display label for DELIVERY is Kirim. No code changes proposed.
- Shared Order Header plus service-specific detail approach (Q-ODR-004), conceptual only.
- Order and Payment lifecycles are separate (Q-ODR-005/023); Q-ODR-032–048 define conceptual Attempt and simulated cash/dispute semantics. Wallet is a separate simulation-only conceptual domain and is not automatic Stage-1 physical scope.
- Versioned Pricing Master and immutable Fare Snapshot (Q-ODR-006/024); calculation audit must account for rule version, distance/duration used, cost components and reasons, discounts, subtotal, final total, and calculation time. This is conceptual content, not final field names/formula.
- Percentage-based commission from post-discount service value, excluding tax and non-service charges (Q-ODR-007/025); percentage, formula, rounding, adjustments, settlement and recognition timing remain TBD.
- Wallet is conceptual and simulation-only, not automatic Stage-1 scope (Q-ODR-008).
- Rating is deferred / `INACTIVE_MVP` and excluded (Q-ODR-009).
- Merchant is Admin-managed, no independent account (Q-ODR-010); granular permission and data lifecycle are not inferred.
- Driver document metadata is minimal and private references controlled (Q-ODR-011).
- Four application roles only; Manager read-only (Q-ODR-012). R2 Revision 2 is documentary baseline, not runtime enforcement evidence.

## 5. Required review package contents

Before formal TD-16 disposition, complete and review: (1) Owner-confirmed stage scope; (2) conceptual entity/relationship map; (3) ERD-to-candidate-table traceability; (4) proposed logical attributes with rationale and source; (5) lifecycle/state boundaries and data consistency invariants; (6) unresolved decision register; (7) excluded/deferred domains; (8) privacy classification/minimization and synthetic-data assumptions; (9) API/domain alignment for included scope; (10) architecture review comments and explicit Owner disposition. Any proposed column/type/constraint/FK/index/nullability is a review proposal only until separately approved.

## 6. Conflicts and source precedence

The early decision table and “unresolved issues” in `PHASE_8B_04_DATABASE_DECISION_REVIEW.md` predate its subsequent Q-ODR addenda. Current conceptual baseline is the later Owner Decision Record: Q-ODR-001–012. Preserve historical 8B text as historical; do not use it to reverse later recorded decisions. PRD/DATABASE Rating references conflict with Q-ODR-009; defer/`INACTIVE_MVP` governs current scope. No other physical design ambiguity is resolved by this precedence rule.

## 7. Open decisions for Owner / architecture review

See `PHASE_8_TD16_OWNER_DECISION_AND_DISPOSITION_REGISTER.md`, `PHASE_8_TD16_ARCHITECTURE_ISSUE_REGISTER.md`, and the payment lifecycle reconciliation report. Scope inclusion and payment business semantics are recorded; open items concern conceptual relationship details, evidence standards, timing/concurrency/ordering enforcement, status placement, exception outcomes, snapshot fields, pricing/commission calculations, Merchant structure, privacy, and document metadata. Do not invent formulas, amounts, FK, data types, constraints, role grants, or DDL.

## 8. Evidence required before disposition

Traceable conceptual source decisions; a selected scope; updated ERD-to-table mapping; invariant and lifecycle proposals; API/model alignment for included services; explicit list of unknowns and deferred domains; Architecture review comments; evidence references and date/version; Owner decision recording approve/return/reject of this package. TD17-01 environment evidence and TD-17 operational approvals remain separate prerequisites and are not satisfied by TD-16 review.

## 9. Disposition block (unfilled)

| Authority | Decision | Scope/version reviewed | Rationale / conditions | Evidence reference | Date |
|---|---|---|---|---|---|
| Owner / authorized Architecture authority | PENDING — no selection | This draft, revision 0 | NOT RECORDED | NOT PROVIDED | NOT RECORDED |

No acceptance, approval, or signature is implied by this blank register. Technical implementation remains NOT AUTHORIZED.

## Current Owner Scope Addendum — Q-ODR-022/026 (16 December 2026)

The Stage-1 proposal above is superseded only as to its Merchant/scope boundary. Current review basis: core transaction scope plus minimal Merchant data required for Food transactions. Wallet, Promo, Notifications and Manager reports are not automatic Stage-1 physical-schema scope. Rating remains deferred/INACTIVE_MVP and authentication/session/OTP persistence remains excluded/BLOCKED.

This reconciliation supersedes the earlier sentence making Food Merchant details conditional as a scope question, but does not settle exact Merchant attributes/relationships, grant CRUD permission, or approve the TD-16 proposal. Re-review this draft against the new boundary and submit it for explicit Owner/Architecture disposition. TD-16 remains PROPOSED / NOT APPROVED.

Q-ODR-023–025 also apply to the package: Order and Payment lifecycles separate; complete pricing snapshot and calculation audit required; commission base is post-discount service value excluding tax/non-service charges. No fields, formula, amounts, percentage, settlement or physical constraint are inferred. See the dated addendum for exact boundaries.

## Current Payment Decision Addendum — Q-ODR-032–048 (16 December 2026)

The payment/cash semantics in this review are controlled by `PHASE_8_OWNER_DECISIONS_Q_ODR_032_048_ADDENDUM.md` and `PHASE_8_TD16_PAYMENT_LIFECYCLE_RECONCILIATION_REPORT.md`. Earlier statements in this draft that made Payment/Attempts conditional or left attempt semantics deferred are superseded at the conceptual scope/decision layer only; their history is retained. Owner decisions do not approve final entity names, columns, status enums, keys, constraints, event storage, concurrency controls, RBAC, or implementation. Open architecture questions remain listed in the TD-16 issue register. TD-16 remains PROPOSED / NOT APPROVED.
