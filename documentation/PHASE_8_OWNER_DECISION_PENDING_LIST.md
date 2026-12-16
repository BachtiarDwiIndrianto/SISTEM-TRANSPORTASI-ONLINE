# Phase 8 Owner Decision Pending List

**As of:** 2026-12-16
**Purpose:** List only unresolved decisions or formal dispositions after Q-ODR-001–048. This is a preparation aid, not an Owner decision record. No prior decision is reopened unless a specific conflict is shown.

## A. Decisions/dispositions the Owner can make after the current package is prepared

| Pending item | What the Owner is being asked to decide | Why it remains open / prerequisite |
|---|---|---|
| TD-16 package disposition | After architecture reconciles TD16-S5 and S6A issues and reviewers examine the package, record approve/revise/reject for a specific version, scope and conditions. | Q-ODR-001–048 establish conceptual scope/semantics, not package or physical-schema approval. |
| Pricing and commission policy | Decide policy choices after pricing/finance review: eligible service components, rate, formula, rounding/precision, adjustment/refund treatment, settlement and commission recognition timing. | Q-ODR-024/025 establish audit completeness and the post-discount service-value basis excluding tax/non-service charges, but not detailed calculation rules. |
| Payment/cash operational policy details | After evidence/security/operations review, decide evidence threshold, dispute deadline/escalation policy, evidence governance, exception disposition and any accounting/refund policy. | Q-ODR-032–048 settle conceptual outcomes but explicitly leave these policy details unresolved. No automatic refund is authorized. |
| Merchant physical detail | Confirm proposed minimal Merchant data/relationships and lifecycle after privacy/data-minimization review. | Q-ODR-026 sets the minimal Food need and Admin-managed/no independent account, but not physical structure or permissions. |
| Specialist coverage and appointments | Select a coverage model and formally appoint reviewer(s) after competence evidence, conflict declarations, scope and access route are ready. | Q-ODR-020/029 provide a path but no identity, acceptance, or validation. |
| Criterion/gate dispositions | Consider each gate only after its own complete evidence and required independent findings are submitted. | Q-ODR-031 ratifies criteria, not evidence or passage. No current acceptance record supports a gate change. |

## B. Must wait for independent specialist review

- G03 residual linkability/re-identification findings and any later Owner disposition. Q-ODR-028 explicitly accepts no residual risk; G03 remains NOT MET.
- Privacy/lifecycle advice that informs retention and review periods under Q-ODR-027/Q-ODR-018.
- TD-16 database/architecture review of entity relationships, identities, cardinality, referential integrity and lifecycle boundaries.
- Backend/API/authentication/RBAC, operations/release, and data lineage/CSV findings within appointed reviewers' competence and authorized scope.
- Any decision whose safe basis depends on specialist assessment of evidence rather than documentary presence.
- System-validation evidence standard, cash-confirmation authenticity, attempt ordering/concurrency, and physical state placement for disputes and examination outcomes.
- Security review of the examiner/approver segregation and any future Admin authority model; Q-ODR-037 does not approve granular RBAC.

## C. Must wait for environmental or external evidence

- TD17-01 target-specific confirmation and any environment separation/effective configuration claims.
- Effective secret/config boundaries, operational migration authority, rollback, backup/restore, integrity and monitoring/incident evidence.
- Source-owner/provider attestations for dataset origin, generator/version, lineage, isolation, artifact provenance, and actual report/CSV source data.
- Any target/runtime assertion or external acceptance that cannot be derived from current repository documents.

## D. Must not be forced without technical evidence or legal/privacy advice

- Retention or review durations (Q-ODR-027 is explicit that none is decided); archive/deletion/backup disposition periods.
- Evidence minimums, evidence storage/handling, audit taxonomy/access/redaction/retention and dispute deadline duration until the required policy decisions and advice are available.
- G03 residual-risk acceptance absent qualified assessment and evidence.
- Gate pass/closure, TD-17 completion, or implementation authorization absent criterion-specific accepted evidence and governing authority.
- Physical keys/types/constraints, transactional uniqueness/concurrency/tie-break enforcement, final fields/status enums, the unsuccessful-status mapping for `CONFIRMED_UNPAID`, pricing formula/rounding, commission percentage, or recognition timing without appropriate technical/business review.
- Any conclusion on legal obligations or lawful processing that requires qualified jurisdiction-specific advice and facts not in this repository.

## Prior-decision conflict handling

No conflict in Q-ODR-001–048 requires reopening a settled Owner answer. Q-ODR-032–048 are internally consistent when examination outcomes are kept separate from Attempt status and late events are kept separate from the `SUPERSEDED` status. The prior staged-draft and Phase 8B statements that payment attempts were conditional/deferred are historical and are superseded at the conceptual decision layer by Q-ODR-032–048. Do not ask the Owner to repeat answered questions. No approval or gate state changes through this list.
