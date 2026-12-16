# TD-08 / TD-09 Blocker Disposition Package

**Current status:** TD-08 BLOCKED; TD-09 BLOCKED. Q-ODR-013 authentication deferred/BLOCKED. This package defines a future governance and evidence path; it does not open either gate or authorize authentication, session, OTP, provider, or runtime authorization work.

## Gate purposes and evidence position

| Gate | Purpose | Conceptual decisions/evidence present | Unmet evidence and acceptance work |
|---|---|---|---|
| TD-08 | Identity/authentication lifecycle and OTP-related implementation gate (see Phase 7D Revision 9 and `PHASE_7D_02_OWNER_DECISION_REVIEW.md`). | Some conceptual identity verification, password+OTP lifecycle and recovery principles are recorded in Phase 7D source. Phase 8 owner Q-ODR-013 explicitly defers authentication. 8E security plan and auth source/test definitions exist. | Residual identity/OTP policies identified in 7D-02, complete threat/privacy assessment, provider scope decision, authorized evidence package, independent specialist assessment, criterion-specific security results and formal gate disposition. No runtime results are established. |
| TD-09 | Password/session policy and session-control implementation gate; conceptual policy is not implementation approval. | Phase 7D-02 reports conceptual password/session policies; Argon2id is conceptual, idle timeout 30 minutes and maximum session age 7 days are recorded there. These do not set access/refresh token lifetime. | Parameters/implementation, token/session lifecycle, storage, revocation, device policy, failure/abuse handling and operational evidence require explicit scoped design and review; authentication remains deferred by Q-ODR-013. |

## Required work before any future gate-opening consideration

1. Owner/governance must explicitly decide whether deferred authentication should remain out of scope or be reconsidered through the formal change/decision route. Q-ODR-013 remains current until changed by authorized decision.
2. Reconcile applicable unresolved TD-08/09 items from `PHASE_7D_02_OWNER_DECISION_REVIEW.md` and subordinate source records. Examples include OTP digit count; development simulation boundary; production provider scope and channel/provider selection; channel-selection behavior; account/source abuse thresholds; recovery evidence/authority; and terminology for per-identifier verification. Do not promote recommendations to approvals.
3. Establish dependency scope: TD-16/TD-17 where persistence/environment is proposed; TD-10/26/29 for role/provisioning/permission granularity; privacy/security/audit governance; CR-01–08 and CR-10–12; applicable G02/G05–G08 and PREQ-SEC/PREQ-EVD evidence.
4. Evidence providers prepare sanitized, target-bound evidence and named acceptance authorities under existing governance. No secret, credential, OTP, token, private key, or personal data should be included in review reports.
5. Owner appoints competent independent reviewer(s), documents COI/independence, scope, acceptance and bounded evidence access. CR-10 is OPEN / UNASSESSED; it cannot be cleared by source presence or a plan.
6. Only after evidence and formal review may the authorized gate authority record a disposition. Separate implementation authorization is still required.

## CR and evidence mapping

| Related item | Relevance to TD-08/09 | Current boundary |
|---|---|---|
| CR-01, CR-02, CR-03, CR-04, CR-05, CR-06, CR-07, CR-08 | Authentication route/policy, OTP limits/lifecycle, abuse controls, revocation, verified-state, session and audit evidence as recorded in Paket 1C. | OPEN; evidence partial/plan-only; no test execution claimed. |
| CR-09 | Synthetic identity provenance/isolation and identity-bearing data evidence. | OPEN / UNASSESSED; G01–G04 and related evidence remain unmet. |
| CR-10 | Auth/security assessment and evidence. | OPEN / UNASSESSED; TD-08/09 remain BLOCKED. |
| CR-11 | Permission wiring/provisioning and endpoint coverage. | OPEN; R2 is documentary baseline; no runtime RBAC enforcement verified. |
| CR-12 | Required test evidence/results. | OPEN; test definitions exist, execution results are not present in audit baseline. |
| G02/G05/G06/G07/G08 | Identity safety, production artifact, effective configuration, secret boundaries and modes/disclosure. | All NOT MET; see individual worksheets. |

## Explicit no-go and risk

Do not enable login, OTP delivery/provider, session issuance/revocation, or runtime authorization. Do not execute authentication tests under this workstream. Skipping the gates risks unapproved account recovery, identity exposure, weak session control, privilege escalation, secret leakage, and false security claims. TD-08 and TD-09 remain BLOCKED; technical implementation remains NOT AUTHORIZED.

## Disposition block

No gate-opening proposal or approval recorded. Owner decision: PENDING if authentication scope is ever reconsidered. Security/privacy specialist review: PENDING. Gate authority disposition: NOT RECORDED.

## Q-ODR-030 confirmation — 16 December 2026

Q-ODR-030 expressly does not open TD-08 or TD-09. Q-ODR-013 remains authentication deferred/BLOCKED. No authentication, session, OTP, provider, or runtime authorization work is enabled by the new Owner decisions. Both gates remain BLOCKED.
