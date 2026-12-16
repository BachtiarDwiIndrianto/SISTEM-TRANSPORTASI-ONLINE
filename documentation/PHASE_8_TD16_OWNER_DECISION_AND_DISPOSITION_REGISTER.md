# TD-16 Owner Decision and Disposition Register

**Register state:** open working register; no new Owner decision recorded. Current package is PROPOSAL — NOT APPROVED. TD-16 remains PROPOSED / NOT APPROVED.

| Ref | Question for decision | Options evidenced or safe disposition | Consequence | Dependency / required evidence | Status |
|---|---|---|---|---|---|
| 8B-DEC-001 / Q-ODR-001 | Which domains/entities comprise Stage-1 schema review? | A. Minimal shared service/order core. B. Broader selected domain set with each dependency named. Wallet/Rating are not automatically included under either. | Determines review boundary and package size. | Stage scope proposal, ERD/table map, API alignment. | Q-ODR-001 approach C recorded; concrete entity scope pending. |
| 8B-DEC-002 / Q-ODR-002 | How does the physical mapping implement the recorded service key concept? | Retain surrogate ID candidate plus canonical unique `service_code`; select physical details in review. | Affects PK/FK strategy and API mapping. | Selected scope and key/type/format review. | Concept recorded; physical details pending. |
| 8B-DEC-003 / Q-ODR-003 | Are any display aliases/localization required beyond Kirim? | Use recorded label Kirim and internal DELIVERY; list other alias needs or leave absent/TBD. | Affects display metadata, not canonical code. | 8D/PRD contract check. | Kirim recorded; additional detail unresolved. |
| 8B-DEC-004 / Q-ODR-004 | Which service-specific details are required in Stage 1, and what unresolved order invariants need separate decision? | Retain shared `orders` plus service-specific detail concept; select which OJEK/MOBIL/FOOD/DELIVERY details are in this package, or defer them. | Affects candidate entities and completeness of order representation. | Lifecycle proposal, service domain/API map and consistency invariants. | Model concept recorded; scope/details pending. |
| 8B-DEC-005 / Q-ODR-005 | Is Order Payment in Stage-1 physical review? If so, what source-of-truth/cardinality/attempt concepts are in scope? | Include bounded review after specifying unresolved questions, or defer physical design while preserving separated lifecycle. | Affects data relation/state and later payment reconciliation; no provider activation. | Order lifecycle scope; TD-14/34 and payment decisions as applicable. | Separation recorded; physical model unresolved. |
| 8B-DEC-006 / Q-ODR-006 | What minimum Fare Snapshot fields and conceptual version linkage should be reviewed? | Propose fields with evidence/rationale for Owner review; defer unresolved formula/value/rules. | Affects price history/auditability. | Pricing scope and decision on required business fields. | Principle recorded; details pending. |
| 8B-DEC-007 / Q-ODR-007 | Define order base value and included/excluded components for commission? | Explicitly decide components after review, or defer commission/earnings physical scope. | Affects earning calculation and settlement. | Pricing/payment rules; Owner decision. | Percentage basis recorded; all granular calculation rules TBD. |
| 8B-DEC-008 / Q-ODR-008 | Include Wallet in Stage-1 physical review? | Defer from stage 1, or separately scope conceptual simulation-only design for a later review. No real money/provider. | Inclusion adds simulated balance/transaction domain and separate lifecycle. | Explicit scope decision; ledger rules still not approved. | Concept approved; scope not automatic; physical design pending. |
| 8B-DEC-009 / Q-ODR-009 | Should Rating appear in this Stage-1 package? | No: preserve deferred / INACTIVE_MVP; only a future explicit Owner decision can change that. | Including it would conflict with current decision. | No action unless formal decision changes. | Resolved: exclude. |
| 8B-DEC-010 / Q-ODR-010 | Include Merchant entity/relations in Stage 1, and which lifecycle fields are necessary? | Minimal Admin-managed entity if required, or defer; no independent account and no action-level permission inferred. | Affects food/catalog relation and stewardship. | Food scope, privacy/minimization, permissions remain TBD. | Ownership concept recorded; data details pending. |
| 8B-DEC-011 / Q-ODR-011 | What minimum Driver-document metadata is necessary for selected workflow? | Include only justified metadata/private references, or defer details pending privacy review. | Affects sensitivity, access and lifecycle. | TD-27/36, privacy and storage boundaries. | Boundary recorded; workflow/physical details pending. |
| 8B-DEC-012 / Q-ODR-012 | Which role references are required in the selected conceptual domain? | Retain four roles and Manager read-only; list only necessary relationships; do not expand permission. | Affects actor references and access review, not runtime RBAC. | R2 baseline, TD-10/26/29 dependencies. | Role concept recorded; permission/runtime blocked. |
| TD-16 package disposition | Approve, return for revision, or reject this specific package revision? | Owner/authorized Architecture authority records one disposition with conditions and scope. | Formal disposition controls whether package can proceed to next design review; no automatic implementation. | Completed package, traceability, review comments, evidence snapshot. | NOT RECORDED. |
| OQ-CRITERIA-G | Does governance require explicit ratification of detailed G01–G10 criterion wording? | Confirm no separate ratification needed under existing governance, or explicitly ratify through authority; do not presume. | Affects formal evidence acceptance path, not current gate statuses. | Phase 7D-26 OQ26-01. | PENDING if required by governance. |

## Owner decision reconciliation — 16 December 2026

Q-ODR-022/026 establish core transaction scope plus minimal Merchant data needed for Food transactions. Wallet, Promo, Notifications and Manager reports are not automatic Stage-1 physical-schema scope. Q-ODR-023–025 establish separate Order/Payment lifecycles, complete pricing snapshot/calculation audit, and the post-discount service-value commission base excluding tax/non-service charges. These decisions clarify scope and concepts only; they do not settle physical fields, formula, permissions, or approve TD-16.

Q-ODR-027 sets no retention duration; Q-ODR-028 accepts no G03 residual risk; Q-ODR-029 supplies no specialist identity or acceptance; Q-ODR-030 does not open TD-08/09; Q-ODR-031 ratifies G01–G10 criteria only, not evidence or passage. See the dated addendum and updated master register.

## Disposition record (to be completed by authority)

| Package revision/hash | Decision: approve / revise / reject | Conditions and scope | Authority and evidence | Date |
|---|---|---|---|---|
| Draft v0 / not frozen | NOT RECORDED | — | — | — |

No option above is selected by this register. Q-ODR-001–021 remain unchanged; no DDL or implementation is authorized.

## Q-ODR-032–048 reconciliation — 16 December 2026

The dated Owner addendum establishes conceptual payment/Attempt/cash/dispute semantics and is incorporated in `PHASE_8_TD16_PAYMENT_LIFECYCLE_RECONCILIATION_REPORT.md`. Do not treat earlier “attempts deferred/TBD” working language as current scope. The decisions do not settle the physical model or authorize implementation.

| Decision group | Now recorded | Still open for TD-16 / Owner / specialist review |
|---|---|---|
| Q-ODR-032–034 | System validation precedes Attempt `SUCCESS`; one completing Attempt precedes Order `PAID`; simulated cash requires Driver confirmation; Order `COMPLETED` without confirmation leaves Payment `PENDING_CONFIRMATION`; lifecycles separate. | Evidence threshold, validation record, state ownership, relation/cardinality, technical completion enforcement. |
| Q-ODR-035–039 | Evidence-based Admin examination, reason/audit, examiner/approver segregation, `DISPUTED` handling, rejected recommendation and overdue dispute do not auto-resolve. | Authority, role mapping/RBAC, evidence policy, audit taxonomy/access/redaction/retention, deadline duration/escalation. |
| Q-ODR-040–042 | Examination outcomes are distinct from Attempt statuses; confirmed-paid requires approval/system validation; unresolved outcomes stay disputed; reopen requires authorized approval and preserved history. | Exact unsuccessful status mapping, reopened-state representation, minimum evidence, retention. |
| Q-ODR-043–048 | One completing Attempt; duplicate success exception; first validated-success priority with unique internal tie-break; no new post-paid Attempt; pending Attempts superseded; late success separately logged and audited. | Ordering/concurrency/immutability mechanisms, exception disposition and any non-automatic refund/accounting policy. |

No further option is selected here. TD-16 remains PROPOSED / NOT APPROVED; TD-08/09 remain BLOCKED; technical implementation remains NOT AUTHORIZED.
