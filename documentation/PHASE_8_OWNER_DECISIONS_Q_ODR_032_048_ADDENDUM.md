# Phase 8 Owner Decision Addendum — Q-ODR-032–048

**Project:** OJEK ONLINE
**Decision date:** 16 December 2026
**Authority:** Owner decisions supplied for Phase 8 Sprint 6A
**Scope:** Payment success/settlement, simulated cash confirmation, dispute handling, attempt priority and late events
**Status:** Recorded decision semantics; no physical schema or implementation approval

This addendum consolidates the Owner decisions Q-ODR-032 through Q-ODR-048. Q-ODR-001–031 remain the baseline and are not changed. These decisions define conceptual business outcomes only. They do not authorize a payment provider, real money movement, technical implementation, a final status catalog, database structure, or RBAC design.

## 1. Decision register

| ID | Recorded decision | Boundary / unresolved detail |
|---|---|---|
| Q-ODR-032 | A Payment Attempt is `SUCCESS` only after system validation. An Order is `PAID` only after one valid attempt is designated as the completing payment. Other attempts do not become `SUCCESS` automatically. At most one attempt is the completing payment. Cash has a separate completion confirmation. All flows are internal simulation. | Minimum validation evidence, validation mechanism, exact status catalog, and physical enforcement remain unresolved. |
| Q-ODR-033 | The Driver confirms receipt of simulated cash. The system records that confirmation as evidence of simulated completion; a cash attempt may be designated as completing payment after valid confirmation. No real money moves. | Evidence format, authenticity, retention, and the exact meaning of valid confirmation remain unresolved. |
| Q-ODR-034 | `Order COMPLETED` does not imply `Payment PAID`. Without Driver confirmation, payment remains `PENDING_CONFIRMATION`. Order and Payment lifecycles remain separate. | Final status ownership and physical representation remain subject to TD-16 review. |
| Q-ODR-035 | Admin may inspect unconfirmed cash payment, record findings and reasons, and must not set `PAID` without evidence. Actions require an audit trail. | Admin authority, evidence standard, audit taxonomy/access/redaction/retention, and granular RBAC remain unresolved. |
| Q-ODR-036 | Use `DISPUTED` when examination finds unclear or conflicting evidence. It is neither `PAID` nor `FAILED`, and cannot automatically become `PAID`. Any change requires reason, evidence, and audit trail. | Whether this state belongs to the Payment record, Attempt, or both is not finalized physically. |
| Q-ODR-037 | Examiner Admin gathers and assesses evidence and recommends an outcome. An authorized Admin reviews and approves or rejects that recommendation. The examiner cannot be the sole approver of their own examination. | Exact roles, authority delegation, separation controls, and granular RBAC require security review and later approval. |
| Q-ODR-038 | A rejected recommendation leaves the dispute `DISPUTED`; the examiner receives the rejection reason and may continue review and resubmit. No automatic `PAID` or `FAILED` transition occurs. | Notification/recording mechanism and role permissions remain unresolved; this decision does not authorize an external notification channel. |
| Q-ODR-039 | Each dispute has an examination start time and a deadline under a future approved operational policy. Delay triggers escalation. Deadline duration is undecided; expiry never resolves a dispute automatically. | Deadline duration, calendar basis, escalation route, owner and evidence retention are unresolved. |
| Q-ODR-040 | Examination outcomes are `CONFIRMED_PAID`, `CONFIRMED_UNPAID`, or `INCONCLUSIVE`. They are examination results, not Payment Attempt statuses. | Physical representation and exact mapping are not implied. |
| Q-ODR-041 | `CONFIRMED_PAID` permits the cash attempt to become `SUCCESS` after authorized approval and system validation. `CONFIRMED_UNPAID` means the attempt is unsuccessful and does not automatically settle the Order. `INCONCLUSIVE` leaves payment `DISPUTED` pending evidence or a later decision. The Order becomes `PAID` only when one valid attempt is designated completing payment. | Exact unsuccessful status, approval authority, system validation evidence, and state placement remain unresolved. |
| Q-ODR-042 | A resolved dispute may be reopened for material new evidence or proven examination error, with approval by an authorized official. Preserve reason, evidence, and the complete prior history. | Reopen status/state model, qualifying evidence standard, authority identity, and retention remain unresolved. |
| Q-ODR-043 | One Order has only one completing Payment Attempt. Detection of multiple successful attempts is recorded as an exception; other attempts are reviewed and do not automatically become completing attempts. Do not settle or count the Order twice. No automatic refund. | Exception workflow, liability/accounting treatment, and any later refund decision remain unresolved. |
| Q-ODR-044 | The completing attempt is the one valid attempt first successfully validated by the system. Other attempts also detected successful enter exception review. Selection must be consistent and recorded. | Validation ordering and reliable record of that ordering require architecture/security review. |
| Q-ODR-045 | If validation times are equal, use a unique internal recording-order identity as tie-breaker. Ordering must be consistent and not arbitrarily alterable. | Identity design, generation, immutability, and concurrency enforcement are not approved. |
| Q-ODR-046 | After an Order is `PAID`, the system must not start a new attempt for that Order. A late result from a pre-existing attempt is still recorded; if successful, it enters exception review. The completing attempt is not automatically replaced. | Technical prevention, late-event evidence and reconciliation remain design issues. |
| Q-ODR-047 | After one attempt completes payment, other pending attempts become `SUPERSEDED` and cease to be active. A later success is still recorded for exception review. Preserve original history. | Exact state transition/history representation and handling of concurrent results remain unresolved. |
| Q-ODR-048 | A late successful result for a `SUPERSEDED` attempt is recorded as `LATE_PAYMENT_EVENT` without silently overwriting `SUPERSEDED`. It enters exception review, does not automatically change the Order to `PAID` or replace the completing attempt, and all actions are audited. | Event identity, ordering, storage, audit controls, and exception disposition remain unresolved. |

## 2. Cross-decision consistency

These decisions are read together as follows:

- `SUCCESS` is an Attempt outcome. It does not, by itself, make an Order `PAID`; one valid Attempt must be selected as the completing payment after system validation.
- Order completion and Payment completion are independent. A completed Order without Driver cash confirmation remains `PENDING_CONFIRMATION` on the payment side.
- `DISPUTED` is not `PAID` or `FAILED`. An examination outcome is separate from an Attempt status. In particular, `CONFIRMED_PAID` is an examination result, not an Attempt status.
- A rejected recommendation and an inconclusive examination preserve `DISPUTED`; an overdue deadline does not decide the dispute.
- Duplicate successes, validation ties, settled-order late results, and successes after supersession are exception events. None creates a second settlement or replaces the completing attempt automatically.
- `SUPERSEDED` remains the attempt status when a later success is recorded as `LATE_PAYMENT_EVENT`; retain both the status history and the late event/audit record.
- Admin examination and approval are segregated. Both activities remain subject to security review, existing governance, and future approved RBAC; these decisions do not open TD-08/09.
- All payment and cash behavior is simulated internally. No real-money movement, provider activation, or automatic refund is authorized.

No conflict requiring a new Owner decision was found among Q-ODR-032–048. The decisions deliberately leave technical state placement, concurrency, evidence and role details unresolved for TD-16 and specialist review.

## 3. Unchanged status and precedence

This addendum supplements and does not replace `PHASE_8_OWNER_DECISION_RECORD.md`. Q-ODR-001–031 remain in force. In case an earlier working document describes attempts as deferred/TBD, this dated Owner decision governs the conceptual requirement to represent individual attempts and their lifecycle; the earlier text remains historical evidence of the prior review state.

TD-16 remains PROPOSED / NOT APPROVED; TD-08/09 remain BLOCKED; TD17-01 remains PENDING; TD-17 remains PARTIAL APPROVALS ONLY; CR-01–CR-12 remain OPEN; CR-09/CR-10 remain UNASSESSED; G01–G10 remain NOT MET; Independent Specialist Validation remains PENDING; Phase 8 remains NOT CLOSED; Technical Implementation remains NOT AUTHORIZED.
