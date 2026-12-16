# TD-16 Conceptual Entity and Relationship Mapping

**Purpose:** review aid for candidate Stage-1 scope; not final ERD, physical schema, DDL, or approved relationship cardinality. TD-16 remains PROPOSED / NOT APPROVED.

## Legend

- **Recorded concept:** directly bounded by Q-ODR.
- **Candidate:** entity name appears in conceptual material; not table approval.
- **Unresolved:** Owner/Architecture decision or evidence still required.
- **Excluded/deferred:** not in proposed Stage-1 scope absent a later explicit decision.

## Service and order domain

| Concept / candidate | Conceptual link | Decision anchor | Unresolved before physical review |
|---|---|---|---|
| Service Catalog | One service identity is associated with order/service behavior, relationship details TBD. | Q-ODR-002: surrogate ID candidate and unique business `service_code`; Q-ODR-003: `DELIVERY` display label Kirim. | Physical key/type/sequence, uniqueness details, FK, localization/alias and lifecycle. |
| Canonical services | OJEK, MOBIL, FOOD, DELIVERY. | Q-ODR-002/003 and 8D service contract. | Service-specific attributes/capabilities, activation and tariff are not implied. |
| `orders` candidate | Shared header represents order identity/general lifecycle; service detail separated. | Q-ODR-004. | Header attributes, state transitions, relation cardinality and required/optional detail rules. |
| OJEK/MOBIL detail candidates | Service-specific information associated with shared order. | Q-ODR-004 does not finalize their detail structure. | Whether separate details are needed and exact domain fields/relations. |
| `food_order_details`, `food_order_items` candidates | Food-specific details/items associated with shared order conceptually. | Q-ODR-004 candidate naming. | Merchant/catalog/product relations, item snapshot, lifecycle, cardinality and scope. |
| `shipment_details` candidate | Delivery-specific information associated with shared order conceptually. | Q-ODR-004 candidate naming; Q-ODR-003 service code/display. | Shipment parties/addresses/state/attributes and privacy rules. |
| Merchant entity | Admin-managed entity, not an independent app account. Relationship to Food/catalog records not finalized. | Q-ODR-010. | Entity inclusion, ownership/lifecycle fields, relationship cardinality and granular permissions remain unresolved. No Merchant login/role. |

## Separate transaction and pricing domains

| Candidate | Separation principle | Decision anchor | Unresolved |
|---|---|---|---|
| Payment record / domain | Order Payment remains separate from Order fulfillment. A completed Order is not by itself paid. | Q-ODR-005/023/032/034. | Final conceptual record boundary, source of truth, state ownership and physical representation. No provider activation. |
| Payment Attempt | An Order may have multiple individually identified Attempts, each with its own status/history. One valid Attempt maximum may be designated as completing payment; `SUCCESS` requires system validation. | Q-ODR-005 and Q-ODR-032/043–048. | Relationship/cardinality enforcement, status/event catalog, validation evidence, ordering identity, concurrency and physical history mechanism. |
| Cash confirmation / examination | Driver confirms simulated cash receipt; unconfirmed cash remains `PENDING_CONFIRMATION`; Admin examination/recommendation and separate authorized approval are audited. Unclear/conflicting evidence is `DISPUTED`. | Q-ODR-033–042. | Proof standard/storage/retention, role/delegation/RBAC, dispute deadlines/escalation, exact state placement, reopen/exception disposition. No real money movement. |
| Completing payment and late events | First valid system-validated success is completing; equal times use unique internal recording-order identity. Other pending Attempts become `SUPERSEDED`; late success is separate `LATE_PAYMENT_EVENT`, preserving `SUPERSEDED` and not changing settlement automatically. | Q-ODR-032, 041, 043–048. | Atomic selection/tie-break implementation, audit/event integrity, duplicate/late-success resolution. No automatic refund or replacement. |
| Pricing Master | Conceptual versions of pricing rules. | Q-ODR-006. | Rule fields, formula, tariff values, version identifier/effectivity implementation. |
| Fare Snapshot | Immutable conceptual order price record linked to rule version used. | Q-ODR-006. | Fields, relation/cardinality, retention and technical immutability enforcement. |
| Commission / driver earnings | Percentage-based conceptual calculation sourced from a future-defined order base value. | Q-ODR-007. | Base value components, percentage, formula, rounding, cancellation/refund, adjustments, settlement and versioning. No amount or relationship cardinality assumed. |

## Wallet, Rating, identity and protected data

| Concept | Current boundary | Mapping treatment |
|---|---|---|
| Wallet (`wallet_accounts`, `wallet_transactions` candidate names) | Q-ODR-008 conceptual and simulation-only; separate from Order Payment. | Excluded from proposed Stage-1 physical review unless Owner explicitly selects it. No real money/provider/settlement or ledger schema approval. |
| Rating | Q-ODR-009 deferred / `INACTIVE_MVP`. | Excluded. No ratings entity/table in proposed Stage-1 scope. |
| User/identity/auth | Four application roles under Q-ODR-012; authentication deferred/BLOCKED under Q-ODR-013. | Do not add auth/OTP/session persistence to this package; any identity relation needed for conceptual orders must remain a question, not auth implementation design. |
| Driver documents | Q-ODR-011 minimal metadata and controlled private storage references. | Candidate metadata-only relation only if required and separately scoped; no content in ordinary logs/responses; workflow/retention unresolved. |
| Manager/reporting | Manager is read-only; Q-ODR-017 query-on-demand and six-screen CSV boundary. | No write relation or materialized reporting schema inferred. Report lineage remains separate evidence requirement. |
| Synthetic data | Q-ODR-019 requires provenance and isolation evidence. | Each candidate dataset/source needs provenance/consumer mapping; no synthetic provenance is assumed from fixtures/source presence. |

## Owner decision reconciliation addendum — 16 December 2026

Apply Q-ODR-022/026: Stage-1 review basis is core transaction scope plus minimal Merchant data needed for Food transactions. Do not automatically add Wallet, Promo, Notifications or Manager reports. Merchant remains Admin-managed without an independent account or inferred action permissions. Q-ODR-023–025 require separate Order/Payment lifecycles, a complete pricing snapshot with calculation audit, and commission base as post-discount service value excluding tax and non-service charges. Exact entities, fields, formula and relationships remain subject to TD-16 review. TD-16 remains PROPOSED / NOT APPROVED.

## Relationship questions to resolve

For every proposed relation, Owner/Architecture must indicate whether it is in stage scope, identify conceptual source and target, state the business meaning, decide whether optionality/cardinality is known or remains TBD, and list any invariant or source-of-truth rule. No FK, key, data type, nullability, constraint, index, cascade, or state transition is supplied as an approved fact by this map.

## Source traceability

`PHASE_8_OWNER_DECISION_RECORD.md` Q-ODR-001–012; `PHASE_8B_02_CONCEPTUAL_ERD.md`; `PHASE_8B_03_TABLE_STRUCTURE_REVIEW.md`; `PHASE_8B_04_DATABASE_DECISION_REVIEW.md` later decision addenda; `PHASE_8D_SERVICE_CATALOG_API_CONTRACT.md`; `PHASE_8_IMPLEMENTATION_AUTHORIZATION_PREREQUISITES.md` PREQ-DES-001–005. Early 8B-04 decision-status tables that conflict with later addenda are historical snapshots; later Owner-recorded decisions govern concepts only.

## Payment lifecycle reconciliation — Q-ODR-032–048 (16 December 2026)

The Owner decisions establish the conceptual rules below. They do not establish a final entity/table, status enum, field, key, constraint, or implementation:

- Order and Payment remain separate lifecycles. An Order may have several separately identified Attempts. Each has its own status and preserved history.
- `SUCCESS` means a system-validated Attempt result. Order `PAID` requires exactly one valid Attempt explicitly designated as the completing payment. The first valid system-validated success has priority; a unique internal record-order identity breaks equal validation-time ties.
- Driver confirmation is required for simulated cash. Until valid confirmation, Payment remains `PENDING_CONFIRMATION`, even when Order is `COMPLETED`. Admin examination requires evidence/reason/audit. Examiner and authorized approver are separate functions; granular roles/RBAC remain subject to security review.
- `DISPUTED` is neither `PAID` nor `FAILED`. `CONFIRMED_PAID`, `CONFIRMED_UNPAID`, and `INCONCLUSIVE` are examination outcomes, not Attempt statuses. Rejected recommendations, inconclusive outcomes, and overdue deadlines do not auto-resolve the dispute. Reopening requires authorized approval and retained prior history.
- After settlement, no new Attempt starts; other pending Attempts become `SUPERSEDED`. A late success is separately recorded as `LATE_PAYMENT_EVENT`, does not silently overwrite `SUPERSEDED`, does not replace the completing Attempt, and does not settle the Order twice. Duplicate and late successes enter exception review; no automatic refund.
- All flows are internal simulation. Evidence minimums, state placement, timing/ordering enforcement, access, audit, retention, and exception resolution remain architecture issues.

See `PHASE_8_TD16_PAYMENT_LIFECYCLE_RECONCILIATION_REPORT.md` and `PHASE_8_OWNER_DECISIONS_Q_ODR_032_048_ADDENDUM.md`. TD-16 remains PROPOSED / NOT APPROVED.
