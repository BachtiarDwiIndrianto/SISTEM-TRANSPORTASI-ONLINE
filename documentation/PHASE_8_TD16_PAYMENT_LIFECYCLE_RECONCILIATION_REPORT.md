# TD-16 Payment Lifecycle Reconciliation Report — Sprint 6A

**Review date:** 2026-12-16
**Basis:** Q-ODR-001–048; controlled conceptual/documentation review
**Disposition:** Payment lifecycle semantics reconciled conceptually; physical design remains open. TD-16 is **PROPOSED / NOT APPROVED**.

## 1. Sources checked

Read the current Owner Decision Record, Owner Decision Master Register, Updated Master Decision Register, TD-16 conceptual relationship map, staged schema review package, TD-16 decision/disposition register and architecture issue register, Sprint 5 pending and evidence action registers, Phase 8B-02 Conceptual ERD, Phase 8B-03 Table Structure Review, Phase 8B-04 Database Decision Review, and Master Completion and Closure Readiness Report. The Phase 8B materials contain older statements that Payment Attempts are deferred/TBD and older unresolved payment-model alternatives. Those are preserved as historical snapshots; the dated Q-ODR-032–048 addendum now controls conceptual payment requirements.

No dedicated, current Phase 8 cash/dispute lifecycle document existed. This report and the Owner addendum provide that controlled conceptual record. They do not approve candidate table names or physical structures.

## 2. Conceptual relationship and invariant map

| Conceptual subject | Current decision | Relationship/invariant | Still unresolved |
|---|---|---|---|
| Order and Payment | Q-ODR-005/023/034 | Separate lifecycles. Order `COMPLETED` does not imply Payment `PAID`. | Exact domain boundary, source of truth, transition interaction and physical representation. |
| Order and Payment Attempts | Q-ODR-032/043/044 | One Order may have multiple separately identified Attempts. At most one Attempt is designated as the completing payment. The first valid success validated by the system has priority. | Identity structure, cardinality constraints, concurrency/atomicity, validation evidence and enforcement mechanism. No table or constraint is approved. |
| Individual Attempt | Q-ODR-032/045–048 | Each Attempt has its own identity, status and preserved history. Equal validation times use unique internal record-order identity. A pending Attempt becomes `SUPERSEDED` once another Attempt completes payment. A late successful result is recorded as `LATE_PAYMENT_EVENT`, retaining `SUPERSEDED`. | Final state/event catalogs, ordering identity design, immutable history mechanism, event authentication and race resolution. |
| Completing payment and Order `PAID` | Q-ODR-032/041/043 | `SUCCESS` alone does not settle the Order. One valid Attempt must be explicitly designated as completing payment after required validation. No duplicate settlement or automatic replacement/refund. | Formal source of truth, exact designation operation, atomicity, duplicate exception disposition and approved refund/accounting policy. |
| Cash confirmation | Q-ODR-033/034 | Driver confirms simulated receipt. Until valid confirmation, Payment remains `PENDING_CONFIRMATION`, even if Order is `COMPLETED`. Valid confirmation can support designation of the cash Attempt as completing payment after system validation. No real money moves. | Minimum evidence, confirmation authenticity, capture/context, correction/reversal, retention and status ownership. |
| Cash examination and dispute | Q-ODR-035–042 | Admin records evidence/result/reason and audit trail; examiner recommends, separately authorized Admin approves/rejects. Conflicting/unclear evidence is `DISPUTED`, neither paid nor failed. Rejection, inconclusive outcome, or deadline expiry do not auto-resolve. Reopen requires authorized approval for material new evidence or proven error. | Role identity, authorization/delegation, evidence standard/storage, deadline duration/escalation, reopen state model, audit and data access. |
| Examination result | Q-ODR-040/041 | `CONFIRMED_PAID`, `CONFIRMED_UNPAID`, and `INCONCLUSIVE` are examination outcomes, not Attempt statuses. `CONFIRMED_PAID` only permits a cash Attempt to become `SUCCESS` after approval and system validation. | Exact unsuccessful payment/Attempt status for `CONFIRMED_UNPAID`; where the `DISPUTED` state resides; permitted transition map. |
| All payment behavior | Q-ODR-032/033/048 | Internal simulation only, with auditable records. No provider or real-money operation. | Technical design and review; no implementation authorization. |

## 3. Lifecycle reading for architecture review

1. An Order may have multiple Payment Attempts; each is individually identifiable and has an independent status/history. Exact cardinality and storage design remain conceptual.
2. A non-cash Attempt reaches `SUCCESS` only following system validation. For cash, Driver confirmation is distinct evidence; a qualifying examination and authorized approval may precede system validation and successful status.
3. The first valid success validated by the system is the completing Attempt. When validation timestamps tie, unique internal record-order identity determines priority. The selection and ordering must be recorded and consistently protected from arbitrary alteration.
4. The Order becomes `PAID` only after one valid Attempt is designated as the completing payment. Other attempts do not inherit `SUCCESS`; Order fulfillment state remains independent.
5. After settlement, no new Attempt may be initiated. Existing pending Attempts become `SUPERSEDED`. Late results are retained. A late success is an exception event, not a silent state overwrite, second settlement, automatic refund, or automatic replacement of the completing Attempt.
6. Unconfirmed cash stays `PENDING_CONFIRMATION`; uncertain or conflicting evidence is `DISPUTED`. Examination results are separate from Attempt status. Rejection, `INCONCLUSIVE`, and deadline expiry leave the dispute unresolved. Reopening a resolved dispute requires authorized approval and preserved prior history.
7. Every decision/recommendation/approval/rejection/reopen/late-event/exception action requires traceable evidence and audit history. This does not establish final audit taxonomy or physical event storage.

## 4. Conflict and ambiguity review

No logical conflict among Q-ODR-032–048 was identified. Their combined reading resolves the previous generic “success versus settlement” gap while preserving Order/Payment separation. The following are deliberate unresolved architecture questions, not conflicts to settle by assumption:

- Which evidence is sufficient for system validation, including digital result authenticity and Driver cash confirmation?
- What exact record owns `PENDING_CONFIRMATION` and `DISPUTED`, and how are examination outcomes related to Payment and Attempt status history?
- What status represents `CONFIRMED_UNPAID`? Q-ODR-041 says the attempt is unsuccessful but does not approve a `FAILED` mapping.
- How is a resolved dispute represented as reopened without erasing its prior result? No new status value is approved.
- How are unique record ordering, equal-time tie-breaks, simultaneous callbacks, validation ordering and settlement concurrency made consistent?
- What authority identifies the examiner and approver; what evidence, access, redaction, retention, escalation and audit policies govern their actions?
- What happens after duplicate/late-success exception review, including any refund/accounting action? No automatic refund or outcome is approved.

## 5. Remaining Owner decisions and specialist dependencies

The semantic decisions in Q-ODR-032–048 are recorded and must not be asked again. Owner decisions still needed later include detailed payment validation evidence policy; named authority/delegation and dispute escalation policy; deadline duration; evidence handling/retention; approved dispute/late-event disposition; and any accounting/refund policy. Security review is required for segregation of duties and granular RBAC. Database/architecture and payment specialists must review identity, history, ordering, cardinality, concurrency, auditability and state placement. No reviewer is currently identified or appointed.

Other open TD-16 inputs remain: Fare Snapshot physical fields; pricing formula; commission percentage/formula/rounding/recognition timing; and minimal Merchant physical structure. These are not decided in this payment report.

## 6. Approval and implementation boundary

This report does not approve table names, columns, enums, keys, constraints, indexes, event stores, state-machine implementation, APIs, backend behavior, access controls, provider integrations, or real money flows. No DDL, migration, database/environment change, code, test, or external payment operation was performed.

All gates remain unchanged: TD-16 PROPOSED / NOT APPROVED; TD-08/09 BLOCKED; TD17-01 PENDING; TD-17 PARTIAL APPROVALS ONLY; CR-01–CR-12 OPEN; CR-09/CR-10 UNASSESSED; G01–G10 NOT MET; Independent Specialist Validation PENDING; Phase 8 NOT CLOSED; Technical Implementation NOT AUTHORIZED.
