# Phase 8 Updated Master Decision Register — Q-ODR-001–048

**As of:** 16 December 2026
**Authority:** PHASE_8_OWNER_DECISION_RECORD.md and dated addenda Q-ODR-022–031 and Q-ODR-032–048
**Status:** documentary consolidation only; implementation NOT AUTHORIZED.

## Current decision index

The canonical Owner Decision Record and addendum contain exact decision wording. This is the consolidated current index; it does not replace those sources.

| ID | Current recorded decision | Remaining boundary |
|---|---|---|
| Q-ODR-001 | OPTION C — staged review approach. | Stage-1 scope subject to TD-16; no automatic Wallet/Rating. |
| Q-ODR-002 | OPTION B — surrogate ID candidate and unique service_code. | Physical key details TBD. |
| Q-ODR-003 | OPTION A — display name Kirim; DELIVERY unchanged. | No physical change implied. |
| Q-ODR-004 | Shared Order Header with service-specific details. | Conceptual only; physical model/attributes/relationships subject to review. |
| Q-ODR-005 | Separate Order and Payment lifecycles; Wallet domain distinct. | Physical cardinality/source-of-truth and settlement details unresolved. |
| Q-ODR-006 | Versioned Pricing Master + immutable Fare Snapshot principle. | Q-ODR-024 adds completeness and calculation audit; exact fields/formula remain unresolved. |
| Q-ODR-007 | Percentage-based platform commission from order base value. | Q-ODR-025 defines base as post-discount service value, excluding tax/non-service charges; percentage/formula TBD. |
| Q-ODR-008 | Wallet conceptual, simulation-only. | Not automatic Stage-1 physical scope; no real money/provider/schema approval. |
| Q-ODR-009 | Rating deferred / INACTIVE_MVP. | Excluded from current Stage-1 schema scope. |
| Q-ODR-010 | Merchant Admin-managed, no independent account. | Q-ODR-026 adds minimal Food-transaction Merchant data; no CRUD permission inferred. |
| Q-ODR-011 | Minimal Driver document metadata and controlled private references. | No sensitive content in ordinary logs/responses; no storage implementation. |
| Q-ODR-012 | Four roles only; Manager read-only. | No permission enforcement implementation authorization. |
| Q-ODR-013 | Authentication deferred / BLOCKED. | Q-ODR-030 does not open TD-08/09. |
| Q-ODR-014 | Security and Operations audit co-owners. | Accountability/reviewer separation and operational controls still need evidence. |
| Q-ODR-015 | In-app notifications only. | Not automatic Stage-1 physical scope; no external provider. |
| Q-ODR-016 | TD17-01 custodian recorded for coordination/environment confirmation. | Environment confirmation evidence PENDING. |
| Q-ODR-017 | Query-on-demand reporting; CSV limited to six approved Manager screens and actual/available/permitted data. | Manager reporting not automatic Stage-1 physical scope; lineage evidence pending. |
| Q-ODR-018 | Privacy lifecycle framework required before implementation. | Q-ODR-027 sets no duration; retention periods pending advice and formal decision. |
| Q-ODR-019 | Synthetic-data provenance and isolation evidence required. | Evidence remains pending. |
| Q-ODR-020 | Proceed with independent specialist appointment process. | Q-ODR-029: no identity/acceptance supplied; validation PENDING. |
| Q-ODR-021 | Dependency-based readiness sequence. | No implementation auto-authorization. |
| Q-ODR-022 | Core transaction scope is basis for staged physical-schema review. | Reconciled with Q-ODR-026; not TD-16 approval. |
| Q-ODR-023 | Order and Payment lifecycles remain separate. | Physical relationship/lifecycle detail remains subject to review. |
| Q-ODR-024 | Complete pricing snapshot and calculation audit required. | No field list, formula or amount invented. |
| Q-ODR-025 | Commission based on service value after discount; tax and non-service charges excluded. | Percentage, exact components/formula/rounding/settlement unresolved. |
| Q-ODR-026 | Add minimal Merchant data required for Food transactions; Wallet, Promo, Notifications and Manager reports not automatic Stage-1 scope. | Merchant remains Admin-managed; no independent account or permission implication. |
| Q-ODR-027 | No retention duration decided. | Advice and explicit Owner decision required; duration stays TBD. |
| Q-ODR-028 | No acceptance of G03 residual risk. | G03 NOT MET pending assessment and later explicit disposition. |
| Q-ODR-029 | No specialist identity or acceptance recorded. | NOT_IDENTIFIED / PENDING; validation NOT STARTED. |
| Q-ODR-030 | TD-08/09 are not opened. | Remain BLOCKED; Q-ODR-013 remains controlling. |
| Q-ODR-031 | Ratify G01–G10 acceptance criteria only. | No evidence acceptance or gate pass; all remain NOT MET. |
| Q-ODR-032 | Attempt `SUCCESS` requires system validation; Order `PAID` requires one valid completing Attempt. | One completing Attempt maximum; other attempts do not inherit success; internal simulation only. |
| Q-ODR-033 | Driver confirms simulated cash receipt; system records confirmation. | Confirmation evidence/retention unresolved; no real money. |
| Q-ODR-034 | Order `COMPLETED` does not imply Payment `PAID`; absent cash confirmation Payment remains `PENDING_CONFIRMATION`. | Separate lifecycles preserved; physical state placement TBD. |
| Q-ODR-035 | Admin may examine unconfirmed cash and record evidence/reason; no `PAID` without evidence; audit required. | Admin authority, evidence and audit details/RBAC TBD. |
| Q-ODR-036 | Unclear/conflicting proof is `DISPUTED`, neither paid nor failed; no automatic paid transition. | Exact status ownership and transition map TBD. |
| Q-ODR-037 | Examiner recommends; separately authorized Admin approves/rejects; no self-approval. | Role definition and granular RBAC await security review. |
| Q-ODR-038 | Rejected recommendation leaves dispute `DISPUTED`; reason returned for continued/resubmitted review. | No automatic paid/failed result; mechanism TBD. |
| Q-ODR-039 | Disputes have examination start/deadline and escalation under future policy. | Duration TBD; expiry never resolves dispute automatically. |
| Q-ODR-040 | `CONFIRMED_PAID`, `CONFIRMED_UNPAID`, `INCONCLUSIVE` are examination outcomes. | Not Payment Attempt statuses. |
| Q-ODR-041 | Confirmed paid may permit cash Attempt `SUCCESS` after authorized approval/system validation; confirmed unpaid is unsuccessful; inconclusive remains disputed. | Order paid still requires one completing Attempt; exact unsuccessful mapping TBD. |
| Q-ODR-042 | Reopen resolved dispute for material new evidence/proven error with authorized approval and preserved history. | Reopen state and evidence standard TBD. |
| Q-ODR-043 | Duplicate successes are exceptions; one completing Attempt only, no double settlement and no automatic refund. | Exception/refund disposition TBD. |
| Q-ODR-044 | First valid system-validated success is completing Attempt; selection is consistent and recorded. | Ordering evidence/mechanism TBD. |
| Q-ODR-045 | Equal validation times use a unique internal record-order identity tie-break. | Identity and non-arbitrary ordering implementation TBD. |
| Q-ODR-046 | No new Attempt after Order paid; late pre-existing result is retained and successful result reviewed as exception. | No automatic replacement of completing Attempt. |
| Q-ODR-047 | Other pending Attempts become `SUPERSEDED` after settlement; history retained. | Late success remains exception. |
| Q-ODR-048 | Late success for superseded Attempt is a separate `LATE_PAYMENT_EVENT`; do not overwrite status or automatically settle/replace; audit action. | Event model and audit controls TBD. |

## Reconciled Stage-1 scope

Core transaction scope plus minimal Merchant data necessary for Food transactions, subject to formal TD-16 review/disposition. Wallet, Promo, Notifications and Manager reports are not automatically included. Rating remains excluded as INACTIVE_MVP; auth/session/OTP persistence remains excluded/BLOCKED. This is not physical schema or DDL approval.

## Gate baseline (unchanged)

| Item | Status |
|---|---|
| TD-16 | PROPOSED / NOT APPROVED |
| TD-08 / TD-09 | BLOCKED |
| TD17-01 | PENDING |
| TD-17 | Partial approvals only |
| CR-01–CR-12 | OPEN; CR-09/CR-10 UNASSESSED absent separately documented valid disposition |
| G01–G10 | NOT MET |
| Independent Specialist Validation | PENDING |
| Phase 8 | NOT CLOSED |
| Technical implementation | NOT AUTHORIZED |

## Source precedence and history

For Q-ODR-001–021, use original entries and dated addenda in the Owner Decision Record. For Q-ODR-022–031 and Q-ODR-032–048, use their dated addenda and the canonical Owner Decision Record. Earlier Phase 8B tables remain historical snapshots; the TD-16 reconciliation identifies superseded conceptual statements. No history is deleted.

Payment lifecycle semantics are summarized in `PHASE_8_TD16_PAYMENT_LIFECYCLE_RECONCILIATION_REPORT.md`. The decisions above do not approve status enums, schema, constraints, RBAC, providers, real-money flow, or implementation.
