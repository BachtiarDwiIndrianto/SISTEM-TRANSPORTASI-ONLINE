# Phase 8 Owner Decision Record Addendum — Q-ODR-022–031

**Decision date:** 16 December 2026
**Record status:** conversation-provided Owner decisions transcribed as addendum
**Authority:** supplementary to PHASE_8_OWNER_DECISION_RECORD.md; Q-ODR-001–021 are preserved unchanged.
**Scope:** documentation and schema-review boundaries only. No DDL, migration, database operation, authentication, runtime, build, deployment, or implementation authorization.

## Decision entries

The statements below record only the decision substance explicitly supplied in the Owner's 16 December 2026 instruction. They do not infer fields, values, percentages, retention duration, reviewer identity, evidence acceptance, or gate outcome that the Owner did not provide.

| ID | Owner decision recorded | Boundaries / unresolved details |
|---|---|---|
| Q-ODR-022 | Core transaction scope is the basis for the staged physical-schema review. | Reconcile with Q-ODR-026: add only minimal Merchant data necessary for Food transactions. Wallet, Promo, Notifications and Manager reporting are not automatically included in Stage 1. Exact core entities and detail remain subject to TD-16 disposition. |
| Q-ODR-023 | Order and Payment lifecycles remain separate. | No shared lifecycle/status implication. Payment cardinality, source of truth, attempt rules, provider, settlement/refund and physical relationships remain unresolved unless separately recorded. |
| Q-ODR-024 | Pricing uses a complete snapshot and calculation audit. | The snapshot must capture complete inputs/results needed to explain the applied calculation and preserve an audit trail. No snapshot field list, formula, amount, precision, version implementation, or retention period is invented; these require scoped design and any necessary Owner disposition. |
| Q-ODR-025 | Commission base is the service value after discount; tax and non-service charges are excluded. | This records the base-value boundary only. Commission percentage, exact service-value components, formula, rounding, refund/cancellation, settlement, adjustments and versioning remain unrecorded/TBD. |
| Q-ODR-026 | Reconcile staged physical-schema scope: retain the core transaction scope; include minimal Merchant data required for Food transactions; do not automatically include Wallet, Promo, Notifications or Manager reports in the first physical schema stage. | Merchant remains Admin-managed with no independent account (Q-ODR-010). “Minimal” does not grant Merchant CRUD permission or settle field/relationship details. Those require TD-16 review. |
| Q-ODR-027 | No retention duration is established by this decision. | No period may be invented. Retention/review periods remain pending the required Privacy/Security advice and formal Owner decision under existing lifecycle governance. |
| Q-ODR-028 | This decision does not accept or disposition residual privacy/re-identification risk for G03. | G03 remains NOT MET; risk assessment, qualified specialist review and explicit later Owner disposition are still required. |
| Q-ODR-029 | No independent specialist identity or acceptance is supplied by this decision. | Reviewer remains NOT_IDENTIFIED; appointment, qualification/COI assessment, acceptance and actual validation remain PENDING/NOT STARTED. |
| Q-ODR-030 | This decision does not open or unblock TD-08 or TD-09. | Q-ODR-013 remains authentication deferred/BLOCKED. TD-08 and TD-09 remain BLOCKED; no authentication, session, OTP, provider or runtime authorization is granted. |
| Q-ODR-031 | The Owner ratifies the G01–G10 acceptance criteria as criteria. | Ratification is not evidence of fulfillment, gate acceptance, pass, or status change. G01–G10 remain NOT MET pending criterion-specific evidence and acceptance by the authorized process. |

## Explicit reconciliation: Q-ODR-022 and Q-ODR-026

Q-ODR-022 supplies the core transaction scope as the staged review basis. Q-ODR-026 supplements that scope by adding the minimum Merchant data necessary for Food transactions. The proposed Stage-1 review boundary is therefore core transactions plus minimal Food Merchant data, subject to TD-16 formal review and approval. Wallet, Promo, Notifications and Manager reports are not automatically added to the Stage-1 physical schema. This reconciliation neither approves a physical schema nor expands Merchant authorization.

## Preserved status and authority

Q-ODR-001–021 retain their prior recorded meaning and dates. Q-ODR-022–031 are dated 16 December 2026. No historical record is deleted or silently rewritten.

| Item | Status preserved |
|---|---|
| TD-16 | PROPOSED / NOT APPROVED |
| TD-08 / TD-09 | BLOCKED |
| TD17-01 | PENDING |
| TD-17 | Partial approvals only |
| CR-01–CR-12 | OPEN; CR-09 and CR-10 UNASSESSED absent separately documented valid disposition |
| G01–G10 | NOT MET |
| Independent Specialist Validation | PENDING |
| Phase 8 | NOT CLOSED |
| Technical implementation | NOT AUTHORIZED |

This addendum records decisions; it does not approve TD-16, close a CR/G/TD gate, accept residual risk, appoint a specialist, or authorize implementation.
