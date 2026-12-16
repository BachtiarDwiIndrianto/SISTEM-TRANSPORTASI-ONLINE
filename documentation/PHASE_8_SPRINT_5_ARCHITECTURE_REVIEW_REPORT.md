# Phase 8 Sprint 5 Architecture Review Report

**Project:** OJEK ONLINE
**Review date:** 2026-12-16
**Review type:** Documentation-only conceptual architecture consistency review
**Disposition:** TD-16 remains **PROPOSED / NOT APPROVED**

## 1. Scope and source basis

Reviewed the current Owner Decision Record and Q-ODR-022–031 addendum; updated and master decision registers; TD-16 conceptual entity mapping, staged review draft, and disposition register; Phase 8B-02 through 8B-04; Phase 8D service contract; evidence and readiness registers; TD-08/09 blocker package; G01–G10 worksheets; and specialist handoff/qualification records. This is a repository document review, not independent architecture validation. No database, environment, runtime, test, or external evidence was accessed.

The decisions in Q-ODR-001–031 were treated as controlling. This review does not amend them and does not turn conceptual requirements into an approved physical design.

## 2. Scope reconciliation

The current conceptual Stage-1 review basis is the core transaction domain plus minimal Admin-managed Merchant data necessary for Food transactions. The review basis must cover Customer and Driver actors, Vehicles, all four services (Ojek, Mobil, Makanan/FOOD, and Kirim/DELIVERY), a shared Order Header, service-specific order detail, Merchant for Food, Pricing Master and Fare Snapshot, Order Payment and Payment Attempts including cash transactions, and Commission. The current staged TD-16 draft does not yet consistently express this full basis: it makes Food/Delivery details, payment, pricing, and commission conditional or deferrable. This is a documentation conflict with the later Owner scope decisions, not authorization to create a physical schema.

Wallet, Promo, Notifications, and Manager Reports are not automatically in physical schema Phase 1. Rating remains deferred / INACTIVE_MVP. Authentication/session/OTP persistence remains excluded and BLOCKED. Merchant is Admin-managed and has no independent login; no CRUD permissions are inferred. These exclusions do not remove an explicit conceptual transaction requirement above.

## 3. Architecture findings

| Ref | Finding | Required resolution before TD-16 disposition |
|---|---|---|
| AR-01 | The staged package conditions inclusion of Food and Delivery details, payment, pricing, and commission even though the later decision set defines core transactions plus minimal Food Merchant scope. | Revise the conceptual review package so all in-scope domains are represented; retain unresolved relationships/attributes as TBD. Owner/Architecture must review the reconciled package. |
| AR-02 | `orders`, service-specific details, Customer/Driver, Vehicles, and Merchant are named, but the reviewed materials do not settle required/optional relationships, cardinalities, identity ownership, or referential lifecycle. | Map each conceptual relationship and state its business meaning, known cardinality or TBD, requiredness, and lifecycle/integrity invariant. Do not infer FK actions, keys, or physical constraints. |
| AR-03 | Payment attempts are recognized as candidate concepts, but the review set does not explicitly preserve the complete required attempt invariant. | Carry forward: an Order may have multiple Payment Attempts; each attempt has its own identity and status; at most one valid successful payment may complete payment for an Order. Define exact validity, success, completion, retry/concurrency, and reconciliation semantics through Owner/Architecture review. These are conceptual invariants, not a physical uniqueness mechanism. |
| AR-04 | Cash is not consistently called out as a transaction/payment path in the staged review package. | Include cash in conceptual payment review with an attempt/transaction record and its own status/identity as applicable; specify confirmation, failure/void/refund and source-of-truth rules only after Owner and payment specialist review. Do not presume provider integration or real-money activation. |
| AR-05 | Order and Payment lifecycle separation is present as a principle, while the relationship between order completion and payment completion is unresolved. | Preserve independent lifecycle state. Document allowed interaction/terminal conditions and exceptional cases (including cancellation/refund) for review without equating the two states. |
| AR-06 | The Fare Snapshot principle is recorded, but the staged package does not enumerate the required calculation evidence. | Require traceable pricing/rule version and calculation detail, including distance/duration used, charge components and their reasons, discounts, subtotal, final total, and calculation time. Treat these as informational requirements, not finalized field names or a final field list. Resolve source, units, precision, formula, rounding, recalculation, and immutability enforcement with Owner and pricing specialist. |
| AR-07 | Commission is stated only generally as percentage-based and post-discount service value; the review package both omits precise required exclusions and proposes deferral. | Preserve base as service value after relevant discount, excluding tax and non-service charges. Leave rate, exact eligible components, formula, rounding/precision, versioning, adjustments/refunds, settlement, and recognition timing unresolved. Do not invent them. |
| AR-08 | Food Merchant appears as an entity candidate but its minimum transaction relation and lifecycle are not established. | Include minimum Merchant data needed to represent Food transactions. Owner/Architecture and privacy specialist must review necessary identity/reference, relation/cardinality, stewardship, lifecycle and minimization; no independent account or permission is implied. |
| AR-09 | Service-specific details and order-to-detail cardinality are not complete for four services. | Ensure the model can represent Ojek, Mobil, Makanan, and Kirim through the shared header plus service-specific detail approach; settle whether exactly one service detail is required per Order and how invalid/missing/multiple details are prevented conceptually. |
| AR-10 | Physical mappings and integrity mechanisms remain open. | Keep key/type, FK, unique/check constraints, nullability, index, cascade, transaction/concurrency mechanism, and status transition enforcement out of approved facts until the appropriate architecture review and explicit disposition. No DDL is part of this report. |

## 4. Consistency conclusion

The current conceptual map correctly records several exclusions and principles, including distinct Order/Payment lifecycles, versioned pricing/snapshot intent, commission basis, Merchant ownership, and deferred Wallet/Rating/authentication. It is not internally complete against the later scope decisions and the payment-attempt, cash, calculation-audit, and cardinality requirements above. The conceptual model needs a controlled documentation revision and architecture review before TD-16 can be presented as disposition-ready. TD-16 remains PROPOSED / NOT APPROVED.

## 5. Status and authority

No decision, evidence classification, gate, or authorization status changed. No Owner approval or independent specialist validation is claimed. Statuses remain: TD-08/TD-09 BLOCKED; TD17-01 PENDING; TD-17 PARTIAL APPROVALS ONLY; CR-01–CR-12 OPEN with CR-09/CR-10 UNASSESSED; G01–G10 NOT MET; Independent Specialist Validation PENDING; Phase 8 NOT CLOSED; Technical Implementation NOT AUTHORIZED.
