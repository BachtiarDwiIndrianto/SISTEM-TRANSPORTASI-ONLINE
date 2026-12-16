# Phase 7D-03 — Identity & OTP Technical Design Blueprint

**Project:** OJEK ONLINE  
**Prepared:** 14 December 2026  
**Mode:** Read-only audit + non-executing technical design  
**Status:** DESIGN PREPARATION ONLY  
**TD-08 / TD-09 implementation gates:** **BLOCKED**  
**Phase 7D implementation:** **NOT AUTHORIZED**

## 1. Executive summary

This blueprint translates the Owner-approved conceptual identity, authentication, OTP, recovery, and session policies in Phase 7C Revision 9 into a technology-neutral design for review. It also identifies unresolved Owner decisions, technical recommendations, specialist reviews, and independent gates. It does not approve a physical schema, endpoint contract, cryptographic parameter, provider, runtime, or implementation.

Revision 9 is authoritative. Phase 7D-01 and 7D-02 help organize open items but their recommendations are not Owner approvals. The blueprint therefore keeps the following separate:

- **OWNER-APPROVED POLICY:** approved product and security behavior recorded in Revision 9.
- **TECHNICAL RECOMMENDATION:** a design approach proposed here for specialist review.
- **PENDING OWNER DECISION:** policy or scope not settled in Revision 9.
- **PENDING SPECIALIST REVIEW:** technical, security, privacy, legal, operational, or cost evidence still needed.
- **BLOCKED BY GATE:** implementation depends on a separate unresolved decision gate.
- **NOT AUTHORIZED:** no Phase 7D implementation work is authorized by this document.

### Repository evidence note

At the start of this task, the worktree already contained untracked authentication-related backend artifacts, including `BackEnd/src/modules/auth/auth.routes.js`, authentication/authorization middleware, an OTP provider stub, and auth/security tests. Their presence is pre-existing worktree state, not a change made for this blueprint and not proof that production authentication or OTP is active. The inspected route code marks relevant behavior as gated and the OTP adapter reports inactive; the Phase 7B report also describes a non-persistent foundation with later work blocked. These artifacts should be reconciled by the Owner/team against phase authorization separately. This documentation task does not alter, execute, test, or certify them.

## 2. Scope and non-goals

### In scope

- Conceptual identities and per-identifier verification.
- Authentication, OTP challenge, provider boundary, session, recovery, authorization, audit/privacy, and negative-test design.
- Traceability to Revision 9, 7D-01/02 decision topics, specialists, and independent gates.

### Out of scope

- Physical entities, columns, constraints, indexes, DDL, migrations, or database selection.
- API endpoint or token contract finalization.
- Selecting OTP digit count, hash construction, cryptographic parameters, token format/lifetime, or provider protocol.
- Provider selection, external delivery, credentials, production configuration, or operational activation.
- Source code, tests, dependencies, runtime behavior, gate changes, or implementation authorization.

This is a review blueprint, not an implementation plan approval. Diagrams use conceptual components and abstract transitions only.

## 3. Source-of-truth hierarchy

1. `PHASE_7C_REVIEW_DECISION_RESOLUTION_REPORT.md`, Revision 9, especially §12.6 — Owner policy, open issues, and gate boundaries.
2. `PHASE_7C_FORMAL_ADMINISTRATIVE_CLOSURE.md` and `PHASE_7C_FORMAL_CLOSURE_VERIFICATION_REPORT.md` — Phase 7C administrative closure is CLOSED/PASS; implementation remains blocked and Phase 7D is not authorized.
3. `PHASE_7D_READINESS_REASSESSMENT_AFTER_7C_CLOSURE.md` — Phase 7D scope, prerequisites, and gate status.
4. `PHASE_7D_01_IDENTITY_OTP_DECISION_PACKAGE.md` and `PHASE_7D_02_OWNER_DECISION_REVIEW.md` — supporting decision analysis. Recommendations remain non-binding.
5. `PRD_SistemTransportasiOnline.md` — product context, subordinate to Revision 9 if older wording differs.
6. `TECHNICAL_PLAN.md` and `PHASE_7B_BACKEND_FOUNDATION_REPORT.md` — technical recommendations and historical status, not approvals.
7. Read-only inspection of existing backend architecture/security artifacts — implementation evidence only, not a source of new Owner policy.

If a document or code artifact conflicts with Revision 9 or suggests a gate is open, do not infer approval. Record the discrepancy and request reconciliation.

## 4. Architecture overview

### Conceptual component view

```mermaid
flowchart LR
    subgraph Clients[Four client roles — conceptual]
      C[Customer]
      D[Driver]
      A[Admin]
      M[Manager]
    end
    C --> EDGE[Authentication boundary]
    D --> EDGE
    A --> EDGE
    M --> EDGE
    EDGE --> ID[Identity and per-identifier verification]
    EDGE --> AUTH[Password verification]
    AUTH --> CH[OTP challenge coordinator]
    CH --> POLICY[Approved OTP policy + unresolved policy inputs]
    CH --> ADAPTER[Provider-neutral channel adapter]
    ADAPTER --> SMS[SMS channel]
    ADAPTER --> WA[WhatsApp channel]
    ADAPTER --> EMAIL[Email channel]
    AUTH --> SESSION[Session lifecycle and revocation]
    SESSION --> AUTHZ[Authorization boundary — default deny]
    AUTHZ --> DOMAINS[Authorized application resources]
    AUTH --> AUDIT[Security audit events]
    CH --> AUDIT
    SESSION --> AUDIT
    REC[Recovery review] --> ID
    REC --> SESSION
    REC --> AUDIT
```

**Diagram status:** conceptual. The components do not imply a deployed service, API, data store, provider, or schema. Provider adapter, challenge persistence, session storage, and policy configuration are **NOT AUTHORIZED** for implementation.

### Component traceability

| Component | Status and basis | Open decisions / gates | Specialist review |
|---|---|---|---|
| Identity and identifier verification | **OWNER-APPROVED POLICY**, Rev 9 §12.6 | Physical model and constraints: TD-16; DB/migration: TD-17 | Product, Backend, Security |
| Password verification | **OWNER-APPROVED POLICY** for conceptual password policy, including Argon2id choice | Parameters, history storage, secret/configuration and persistence: TD-09, TD-16/17 | Security, Backend |
| OTP coordinator | **OWNER-APPROVED POLICY** for lifecycle values; design is a **TECHNICAL RECOMMENDATION** | Digit count and account/source policy: TD-08; persistence: TD-16/17; retention: TD-19 | Security, Backend |
| Provider adapter | **TECHNICAL RECOMMENDATION**; channel/fallback concept is Owner-approved | Provider, scope, callback trust, TD-18 if notifications overlap | Security, Operations, Legal, Infrastructure |
| Session lifecycle | **OWNER-APPROVED POLICY** for duration/device/revocation behavior | Token model/storage and persistence: TD-09, TD-16/17 | Security, Backend |
| Authorization boundary | Manager Read-Only and four roles are policy constraints; **default deny** is a design requirement | Role/provisioning TD-10/26; permissions TD-29 | Owner, Security, Operations |
| Audit/recovery | Recovery principles are Owner-approved | Workflow/evidence and access TD-08/09/10/26/29; retention TD-19 | Security, Privacy/Legal, Operations |

## 5. Identity model

### Conceptual identities

- Customer and Driver may register through the public registration flow, subject to the approved product requirements.
- Admin and Manager accounts are created through an authorized provisioning process. Login policy does not approve public signup, role assignment, or provisioning details.
- All four roles use password + OTP conceptually. Authentication establishes a claimed identity; it does not by itself grant domain permissions.

### Identifier state

Treat phone and email as distinct identifiers with independent availability and verification state. Conceptually each identifier can be absent, present/unverified, verified, or unavailable/changed pending re-verification; these are descriptive states, not a finalized enum or schema.

**OWNER-APPROVED POLICY (Revision 9 §12.6):** registration requires phone and email and can complete once either one is verified. The other identifier remains unverified. Login and OTP delivery may use only a verified and available identifier. Avoid an account-level “fully verified” label unless the Owner defines its meaning.

**OPEN POLICY CLARIFICATION:** The available wording does not explain how the initial verification challenge is delivered to a newly supplied identifier that is, by definition, not yet verified, while also limiting OTP delivery to verified identifiers. Do not silently create an exception or treat the identifier as verified before proof. The Owner must clarify whether the verified-destination restriction applies to authentication/recovery OTP only, or whether a separately defined, restricted identifier-verification challenge is permitted for the candidate destination. Until clarified, initial registration verification delivery behavior is unresolved and implementation is blocked.

For identity changes, the new phone/email must be verified through that new identifier; the old identifier remains active until the replacement verifies. Record the change in an audit event. Detailed uniqueness, conflict resolution, nullability, and persistence rules remain open under TD-16/17.

### Identity decision trace

| Element | Trace / status | Open / gate | Reviewer |
|---|---|---|---|
| Customer/Driver public registration; Admin/Manager provisioning | Rev 9 §12.6; **OWNER-APPROVED POLICY** | Provisioning and role model TD-10/26 | Owner, Operations, Security |
| Separate phone/email verification; registration completion after either | Rev 9 §12.6; **OWNER-APPROVED POLICY** | Terminology clarification in 7D-02 topic 9; physical representation TD-16 | Product, Backend, Security |
| Identity change and audit | Rev 9 §12.6; **OWNER-APPROVED POLICY** | Verification workflow design, retention/access TD-19/29 | Security, Backend, Privacy |

## 6. Authentication flows

All flows below are policy-level sequences. A “challenge coordinator,” “session service,” or “reviewer” is a conceptual role, not an approved endpoint or component implementation.

### Registration and verification

1. Customer or Driver submits required registration information including phone and email.
2. System checks that phone/email are present and assesses the requested destination. Exact duplicate handling is a technical/open design item.
3. **Do not infer initial verification delivery eligibility:** Revision 9 does not resolve the apparent tension between an unverified candidate destination and the rule that OTP is sent only to verified identifiers. The Owner must clarify the policy boundary before specifying this step. Delivery is not active in this phase.
4. On successful verification, mark that identifier verified. Registration may complete after either phone or email verifies; the other remains unverified.
5. Further verification of the other identifier is independent. Do not infer both verified from registration completion.

Admin/Manager provisioning is a separate authorized process and remains subject to TD-10/26.

### Login with password + OTP

1. User submits phone or email as login identity plus password.
2. Resolve only an available, verified identifier. Reject unverified identifiers without disclosing whether an account exists beyond the approved response policy (response wording requires security review).
3. Verify password using the approved policy. The conceptual algorithm choice is Argon2id; parameters and storage design are open.
4. For each new login/new device or session, require OTP. OTP is sent only to a verified and available destination; channel choice must respect the no-automatic-cross-channel-switch policy.
5. Verify the challenge under expiry, attempt, one-time-use, and rate rules. On success, establish an authenticated session subject to session/device policy and authorization checks.
6. A valid, unrevoked session does not require repeated OTP until it expires or is revoked. Token format/lifetimes remain undecided.

### Existing session, logout, and sensitive actions

- Enforce 30-minute idle timeout and 7-day maximum session age as session policy, not as access/refresh token lifetimes.
- Logout revokes the current session. User-initiated revocation of other sessions and applicable security/password/recovery revocation follow Revision 9.
- Sensitive actions require OTP again, using the approved 5-minute, 5-attempt, single-use policy.
- Whether an idle timeout or absolute session limit maps to token expiration, server-side session state, or another mechanism is a technical design decision.

### Password reset and account recovery

Password changes/resets require OTP and revoke all active sessions. Recovery requires additional identity verification; a name or identity number alone is insufficient. A recovery review and approval are required before restoring access. Following approval, revoke old sessions, set a new password, repeat verification, and audit the process. Detailed reviewer authority and evidence standards remain open.

### Login + OTP sequence diagram

```mermaid
sequenceDiagram
    actor User
    participant Client as Client (conceptual)
    participant Auth as Auth boundary (not implemented)
    participant Identity as Identifier policy
    participant OTP as Challenge coordinator (not implemented)
    participant Channel as Selected channel adapter (inactive)
    participant Session as Session policy
    User->>Client: Submit verified phone/email + password
    Client->>Auth: Login request (contract TBD)
    Auth->>Identity: Resolve identifier and verification state
    Identity-->>Auth: Verified/available or reject
    Auth->>Auth: Verify password; apply approved lockout policy
    Auth->>OTP: Create challenge for new login/device/session
    OTP->>Channel: Request delivery on selected channel
    Note over Channel: No provider is selected or active
    Channel-->>OTP: Provider confirmation semantics (future)
    OTP-->>User: Challenge delivery (not active in this phase)
    User->>Client: Submit OTP
    Client->>OTP: Verify challenge (contract TBD)
    OTP-->>Auth: Valid, unexpired, unused challenge
    Auth->>Session: Establish session under approved limits
    Session-->>Client: Session result (token/storage TBD)
```

**Unresolved in this flow:** bootstrap verification delivery eligibility, OTP digit count, channel selection/preference, account/source limits, provider behavior, response wording, token/session mechanics, and persistent storage. Related: 7D-01 TD08-OD-01/05/06/09; 7D-02 topics 1/5/6/7/9; TD-08/09/16/17/18/19/29 as applicable.

## 7. OTP lifecycle and security

### Approved lifecycle values

| Rule | Owner-approved value / status | Trace |
|---|---|---|
| Validity | 5 minutes | Revision 9 §12.6 |
| Attempts | Maximum 5 verification attempts per OTP | Revision 9 §12.6 |
| Use | One-time use | Revision 9 §12.6 |
| Replacement | New OTP invalidates previous OTP for the same process | Revision 9 §12.6 |
| Resend cooldown | 60 seconds | Revision 9 §12.6 |
| Per-identity request limits | 5 per hour and 10 per 24 hours | Revision 9 §12.6 |
| Account/source limits | Required additionally; values and enforcement unresolved | Revision 9 §12.6; 7D-01 TD08-OD-06; 7D-02 topic 7 |
| Digit count | Not set | 7D-01 TD08-OD-01; 7D-02 topic 1 |

### Conceptual state machine

```mermaid
stateDiagram-v2
    [*] --> Created: request accepted by policy checks
    Created --> DeliveryPending: delivery requested on selected channel
    DeliveryPending --> PendingVerification: delivery state available / provider confirmation
    DeliveryPending --> DeliveryUncertain: timeout or ambiguous provider response
    DeliveryUncertain --> PendingVerification: later confirmation, if trusted
    DeliveryUncertain --> Cancelled: policy-defined safe termination (TBD)
    PendingVerification --> Verified: correct, unexpired, unused OTP
    PendingVerification --> Expired: 5 minutes elapsed
    PendingVerification --> Exhausted: 5 failed attempts
    PendingVerification --> Replaced: new challenge for same process
    PendingVerification --> Cancelled: explicit invalidation/cancel
    Verified --> [*]
    Expired --> [*]
    Exhausted --> [*]
    Replaced --> [*]
    Cancelled --> [*]
```

The labels are conceptual only. State names, storage fields, event persistence, clock source, and transition atomicity are not approved schema or API decisions. Delivery acceptance is not necessarily delivery; status must follow provider confirmation under a future reviewed contract.

### Lifecycle design recommendations

- Bind each challenge conceptually to the relevant account/registration process, purpose, and verified destination. Do not permit cross-account, cross-purpose, or unverified-destination use.
- Apply eligibility, resend cooldown, approved per-identity limits, and unresolved account/source controls before requesting delivery.
- A new challenge invalidates the prior challenge for the same process. Define concurrent resend/verify ordering and ensure only one successful consumption is possible.
- Expiration, attempt exhaustion, one-time consumption, and replacement must be enforced on the trusted server side, not by client clocks or client status.
- Treat ambiguous delivery outcomes conservatively; do not issue an unapproved cross-channel fallback.

### OTP security design

**OWNER-APPROVED POLICY:** OTP is not stored or logged in plaintext; a secure hash/verifier and restricted access are required. **TECHNICAL RECOMMENDATION:** select a security-reviewed generation and verifier design that accounts for the low-entropy code space, protects against offline guessing, compares safely, limits online attempts, and avoids exposing the code in logs, traces, errors, support views, or audit events.

No exact generation algorithm, hash construction, keying method, work factor, pepper, encryption scheme, or library is selected here. A security specialist must review the chosen approach before any implementation proposal. Verification and successful one-time consumption should be atomic; attempts must not be bypassable through concurrent requests or resend. Rate controls should distinguish per-identity policy (approved values) from account/source controls (PENDING OWNER DECISION).

Secrets for a future provider or verifier design require least-privilege access and reviewed custody/rotation. No secret format, environment name, deployment setup, or provider credential is approved here.

### OTP lifecycle sequence

```mermaid
sequenceDiagram
    actor User
    participant Coordinator as Challenge coordinator (conceptual)
    participant Policy as Rate/eligibility policy
    participant Store as Challenge state (storage TBD)
    participant Adapter as Channel adapter (inactive)
    User->>Coordinator: Request challenge
    Coordinator->>Policy: Check verified destination, cooldown, approved limits
    Policy-->>Coordinator: Allow or reject; account/source policy still TBD
    Coordinator->>Store: Invalidate prior same-process challenge; create new state
    Coordinator->>Adapter: Request selected-channel delivery
    Adapter-->>Coordinator: Accepted / failed / unknown; provider contract TBD
    User->>Coordinator: Submit candidate OTP
    Coordinator->>Store: Check expiry, attempts, unused state; verify safely
    Store-->>Coordinator: Atomically consume or increment failed attempt
    Coordinator-->>User: Outcome without sensitive detail leakage
```

## 8. Provider adapter architecture

### Boundary

Conceptually, the challenge coordinator requests delivery through a channel-specific adapter for SMS, WhatsApp, or email. Provider-specific request/response details stay behind the adapter. This is a **TECHNICAL RECOMMENDATION**, not an approved interface, endpoint, protocol, or dependency.

**OWNER-APPROVED POLICY:** the three channels are conceptual; multi-provider primary/fallback architecture is approved conceptually; fallback may only use another provider on the same channel; no automatic cross-channel switching without user choice; delivery status follows provider confirmation. **PENDING OWNER DECISION / SPECIALIST REVIEW:** actual providers, operational primary/fallback pairings, failure thresholds, contracts, costs, consent/legal review, credentials, callback trust, and production scope.

### Provider boundary diagram

```mermaid
flowchart LR
    CH[Challenge coordinator — conceptual]
    UX[User-selected channel]
    CH --> UX
    UX --> ROUTER[Channel router — design proposal]
    ROUTER --> SMSP[SMS provider slot]
    ROUTER --> WAP[WhatsApp provider slot]
    ROUTER --> EML[Email provider slot]
    SMSP -. same-channel fallback only .-> SMSF[SMS fallback slot]
    WAP -. same-channel fallback only .-> WAF[WhatsApp fallback slot]
    EML -. same-channel fallback only .-> EMLF[Email fallback slot]
    ROUTER -. forbidden without user choice .-> CROSS[Automatic cross-channel switch]
    CALLBACK[Provider callback — untrusted input] --> VERIFY[Future authenticity/freshness checks]
    VERIFY --> STATE[Delivery state from confirmed evidence]
    CROSS:::blocked
    classDef blocked fill:#ffe5e5,stroke:#b00020,color:#700;
```

Red/cross-channel node is explicitly forbidden by current policy unless user chooses a new channel. No provider slots are populated or activated.

### Failure and callback handling requirements

| Scenario | Design requirement | Approval state / reviewer |
|---|---|---|
| Provider rejects or fails request | Report a truthful non-delivery/failure outcome; do not claim delivered. Any retry/fallback must honor same-channel boundary. | Policy boundary approved; exact states/retries open. Operations, Backend, Security |
| Timeout / unknown result | Represent uncertainty; do not assume request was not delivered or automatically send via another channel. | Technical design required. Security, Operations |
| Same-channel provider fallback | Only to a separately approved provider on the same channel; define idempotence and duplicate-send risk. | Same-channel rule approved; actual provider pairings open. Owner, Operations, Security |
| Cross-channel fallback | Do not switch automatically. Present a user choice if another channel may be used. | No automatic switch approved. Product/UX |
| Duplicate callback | Deduplicate safely and avoid duplicate state transitions or falsely repeated delivery. | **PENDING SPECIALIST REVIEW** |
| Delayed/out-of-order callback | Validate current challenge association and event recency before changing delivery state. | **PENDING SPECIALIST REVIEW** |
| Forged/replayed callback | Treat callback as untrusted until authenticity, freshness, replay and destination binding are designed. | **PENDING SPECIALIST REVIEW**; provider-specific protocol TBD |
| Provider credential exposure | Restrict access, redact logs, and define custody/rotation before production. | **PENDING SPECIALIST REVIEW**; no provider configured |

**Gates:** TD-08 remains BLOCKED. TD-18 applies if external security notifications/provider activation are included. TD-19 applies to retained challenge/delivery records; TD-29 to reader access. No external integration is authorized.

## 9. Session architecture

### Owner-approved policy

- Idle timeout: 30 minutes; maximum session age: 7 days.
- Device limits: Customer 3; Driver 1; Admin 1; Manager 1.
- Do not automatically evict an existing session when a device limit is reached. The user selects an existing session to revoke.
- Logout revokes the current session. Users may revoke other sessions. Password changes/resets and approved recovery/security events revoke applicable active sessions as recorded in Revision 9.
- OTP is required for a new login/new device or session; a still-valid, unrevoked session does not repeatedly require OTP.

### Session lifecycle diagram

```mermaid
stateDiagram-v2
    [*] --> PendingAuth: password + required OTP
    PendingAuth --> Active: authentication succeeds and device slot available
    PendingAuth --> Rejected: authentication fails or policy blocks
    Active --> IdleExpired: 30 minutes inactive
    Active --> MaxAgeExpired: 7 days maximum age reached
    Active --> UserRevoked: logout or user revokes selected session
    Active --> SecurityRevoked: password/recovery/security event
    Active --> DeviceLimit: new device exceeds role limit
    DeviceLimit --> Active: user selects an existing session to revoke
    DeviceLimit --> Rejected: no selection/approval to revoke
    IdleExpired --> [*]
    MaxAgeExpired --> [*]
    UserRevoked --> [*]
    SecurityRevoked --> [*]
    Rejected --> [*]
```

### Technical recommendations and open items

Model “session” as a policy concept separate from access and refresh credentials. Do not equate 30-minute idle timeout or 7-day maximum session age with access-token lifetime or refresh-token lifetime. Token format, storage, rotation, binding to device, idle-activity definition, concurrent device-limit handling, and revocation propagation remain technical/open items under TD-09 and TD-16/17. Password history storage and session persistence also require review.

No token or session mechanism is selected by this blueprint. Security and Backend specialists must evaluate revocation correctness, stolen-token response, concurrency, device identity limitations, and privacy minimization.

## 10. Recovery architecture

### Approved principles

- Require additional identity verification; a name or identity number alone is insufficient.
- Recovery must be reviewed and approved before account access is restored.
- Once approved, revoke old sessions, set a new password, repeat verification, and audit the process.
- Where both phone and email are unavailable, manual security review is required as a principle.
- Admin assistance is only through an official restricted process; Admin must not see passwords or OTP values.

### Recovery review process diagram

```mermaid
flowchart TD
    R[Recovery request] --> C{Verified contact channel available?}
    C -->|Yes| V[Use approved verification path]
    C -->|No| M[Manual security review required]
    M --> E[Collect approved additional evidence — standard TBD]
    E --> H[Restricted reviewer assessment — authority TBD]
    H -->|Reject / insufficient| N[Do not restore access; notify through approved path if available]
    H -->|Approve| X[Revoke old sessions]
    V --> X
    X --> P[Set new password]
    P --> Q[Repeat required verification]
    Q --> A[Restore access after checks]
    R -. all events .-> L[Audit trail; retention/access TBD]
    M:::pending
    E:::pending
    H:::pending
    classDef pending fill:#fff4cc,stroke:#9a6700,color:#5f4300;
```

The exact evidence standard, reviewer authority, separation of duties, escalation, timelines, user communication when all channels are lost, and appeal path are **PENDING OWNER DECISION / SPECIALIST REVIEW**. Do not restore access through an undocumented exception. Related decisions: 7D-01 TD08-OD-07; 7D-02 topic 8; TD-08/09, TD-10/26, TD-19, TD-29.

## 11. Authorization boundaries

Authentication answers whether a principal has established an identity/session. Authorization decides whether that principal may perform a particular action on a resource. A successful password + OTP flow must not be treated as blanket permission.

**OWNER-APPROVED POLICY / constraints:** four roles exist; Manager is Read-Only; Admin cannot view passwords or OTP values and cannot freely change a user's phone/email. Admin security actions require reasons and audit. Admin/Manager provisioning is through an authorized process.

**TECHNICAL RECOMMENDATION:** default deny when no explicit permission decision exists; evaluate role, permission, resource ownership, account status, and session validity at each protected action. Keep secrets and OTP values out of all role views. Deny Manager write actions and OTP/recovery-data access.

**PENDING OWNER DECISION:** role model/provisioning (TD-10/26), granular permission matrix and any MFA requirements (TD-29), and exact recovery reviewer authority. Login policy does not approve those decisions. Required specialists: Owner, Security, Operations, Backend.

## 12. Audit, privacy, and retention design

### Conceptual event categories

- Identity registration and per-identifier verification/change outcomes.
- Authentication success/failure and security-relevant lockout outcomes.
- OTP challenge requested, delivery outcome at the level supported by confirmed evidence, verification success/failure, expiry, exhaustion, replacement, and invalidation.
- Session establishment, logout, device/session revocation, expiry, and security-triggered revocation.
- Sensitive-action re-verification and recovery request/review/decision/outcome.
- Admin security action, actor/reason, and authorized approval context.

These are event categories, not a finalized event schema. Record only necessary metadata. Never include OTP plaintext, password, raw credential, token, secret, or unnecessary full contact value. Any destination reference should be minimized or masked under a reviewed design. Avoid logging provider payloads or callback secrets.

### Access, privacy, and retention dependencies

- Reader access and recovery/security permissions require TD-29; Admin/Manager role boundaries and provisioning require TD-10/26. Default-deny and Manager Read-Only remain constraints.
- Retention, purge, backup/restore and legal hold for identity, OTP, session, login-history, and audit categories remain category-specific under TD-19. No duration or purge schedule is set here.
- Approximate location is not required by this blueprint. If proposed, its collection, privacy, access, consent, and lifecycle depend on TD-28 and require explicit review.
- External security notifications or message providers depend on TD-18 where applicable, plus legal/privacy/consent and provider review. No notification channel is activated.
- Data minimization, purpose limitation, redaction, access logging, and synthetic-only test data are recommended safeguards, not a substitute for the open Owner and legal decisions.

**Reviewers:** Security, Privacy/Legal, Operations, Infrastructure, Owner. **Status:** PENDING SPECIALIST REVIEW; applicable gates remain BLOCKED.

## 13. Negative and abuse-case test blueprint

Specifications only. No test code was added or run for this blueprint. Future tests require separate authorization, an isolated environment, and approved synthetic data; never use real phone numbers, email addresses, credentials, or transactions.

| ID | Scenario | Expected security property | Policy / status |
|---|---|---|---|
| T01 | Login with an unverified phone/email | Reject; only a verified, available identifier is eligible | Owner-approved; TD-08 |
| T02 | Request authentication/recovery OTP to an unverified/unavailable destination | Reject without sending | Owner-approved; TD-08 |
| T02a | Initial registration verification of a newly supplied, unverified phone/email | Expected delivery behavior must follow explicit Owner clarification; do not assume an exception to the verified-destination rule | OPEN POLICY CLARIFICATION; TD-08 |
| T03 | Wrong OTP | Count attempt; do not disclose secret or account details | Max 5 attempts approved; TD-08 |
| T04 | Expired OTP | Reject after 5 minutes | Owner-approved; TD-08 |
| T05 | Reuse a successfully consumed OTP | Reject; challenge is one-time | Owner-approved; TD-08 |
| T06 | Verify previous challenge after new OTP | Reject; prior same-process challenge invalidated | Owner-approved; TD-08 |
| T07 | Exhaust five attempts | Challenge cannot be verified further | Owner-approved; TD-08 |
| T08 | Resend before cooldown | Reject or defer according to approved response contract; do not send early | 60 seconds approved; response contract TBD |
| T09 | Exceed per-identity request limits | Enforce 5/hour and 10/24h; avoid unintended reset on resend | Owner-approved; TD-08 |
| T10 | Account/source OTP abuse | Apply future approved controls; no threshold may be assumed by this blueprint | PENDING OWNER DECISION; TD-08 |
| T11 | Concurrent verify/resend race | At most one challenge succeeds; previous challenge invalidation and attempts remain consistent | PENDING SPECIALIST REVIEW; TD-08/16 |
| T12 | Use challenge across account, process, or purpose | Reject binding mismatch | Technical recommendation; TD-08/16 |
| T13 | Provider failure or timeout | Report truthful failure/unknown state; no false delivery assertion | Provider contract TBD; TD-08 |
| T14 | Automatic cross-channel fallback | Must not send through another channel without user choice | Owner-approved; TD-08 |
| T15 | Fallback to another provider on same channel | Permitted only if provider and fallback operation are separately approved | Concept approved; providers TBD; TD-08 |
| T16 | Forged/replayed callback | Must not change trusted delivery state | Protocol/design pending; TD-08 |
| T17 | Duplicate/delayed/out-of-order callback | Idempotent, challenge-bound processing; no stale state regression | Specialist review; TD-08 |
| T18 | Session idle/max-age expiration | Enforce 30-minute idle and 7-day maximum session policy | Owner-approved; TD-09 |
| T19 | Session revocation after logout/password reset/recovery | Revoked session no longer authorizes access | Owner-approved policy; mechanism TBD; TD-09/16 |
| T20 | Device limit reached | Do not evict automatically; require user selection of session to revoke | Owner-approved; TD-09 |
| T21 | Recovery without approval | Do not restore account access | Owner-approved principle; procedure TBD; TD-08/09/29 |
| T22 | Admin attempts to view password/OTP or freely change identity | Deny and audit where appropriate | Owner-approved boundary; TD-10/26/29 |
| T23 | Manager write or OTP/recovery-data access | Deny; Manager remains Read-Only | Owner-approved; TD-10/29 |
| T24 | Sensitive values in logs/traces/errors/audit | No OTP, password, token, secret, or unnecessary destination leakage | Owner-approved no-plaintext policy + technical review; TD-08/09/19/29 |

## 14. Architecture diagrams

Required diagrams are included in §§4, 6, 7, 8, 9, and 10: component overview, login + OTP sequence, challenge lifecycle/state machine, provider adapter/same-channel fallback boundary, session lifecycle, and recovery review. The following diagram summarizes dependencies.

### Dependency and gate map

```mermaid
flowchart TD
    R9[Revision 9 conceptual policy — approved] --> D[Non-executing technical design review]
    D --> O[Residual Owner decisions: digit count, channel UX, account/source policy, recovery detail]
    D --> S[Specialist reviews: Security, Privacy/Legal, Ops, Backend]
    D --> TD16[TD-16 physical schema — BLOCKED]
    D --> TD17[TD-17 database/migration — BLOCKED]
    TD17 --> ENV[TD17-01 environment confirmation — PENDING]
    D --> TD10[TD-10 / TD-26 role and provisioning — OPEN]
    D --> TD29[TD-29 granular permissions — TBD]
    D --> TD19[TD-19 retention/purge — TBD]
    D --> TD28[TD-28 location privacy — conditional if location used]
    D --> TD18[TD-18 external notifications — conditional if in scope]
    O --> READY[Separate readiness review]
    S --> READY
    TD16 --> READY
    TD17 --> READY
    TD10 --> READY
    TD29 --> READY
    TD19 --> READY
    READY --> OWNER[Explicit Owner implementation authorization required]
    OWNER:::blocked
    classDef blocked fill:#ffe5e5,stroke:#b00020,color:#700;
```

Diagram arrows indicate dependencies to be assessed for an approved scope, not a new mandatory sequence or gate mapping. Conditional gates apply only where the relevant data or external notification is in scope. No gate status is changed.

## 15. Decision traceability matrix

| Design area | Revision 9 / 7D-01/02 reference | Approval status | Unresolved decisions | Gates | Specialist reviewer |
|---|---|---|---|---|---|
| Identity and registration | Rev 9 §12.6; 7D-01 §2; 7D-02 topic 9 | OWNER-APPROVED POLICY | Terminology “fully verified”; physical model | TD-08, TD-16/17 | Product, Backend, Security |
| Password + OTP login | Rev 9 §12.6; TD-09 policy | OWNER-APPROVED POLICY | Parameters, challenge design, token/session mechanics | TD-08/09, TD-16/17 | Security, Backend |
| OTP values/lifecycle | Rev 9 §12.6; 7D-01 TD08-OD-01/06; 7D-02 topics 1/7 | Lifecycle values approved; digit count/account-source controls open | Digit count; extra rate controls | TD-08, TD-16/17 | Owner/Product, Security, Backend |
| Development/production delivery | Rev 9 §12.6; 7D-01 TD08-OD-02/03; 7D-02 topics 2/3 | Local simulation approved; real delivery not approved | Test delivery boundary; production scope | TD-08; TD-18 if external messages | Owner, Security, Operations, Legal |
| Providers/fallback | Rev 9 §12.6; 7D-01 TD08-OD-04/09; 7D-02 topics 4/5 | Conceptual channels and same-channel fallback approved | Provider, pairing, protocol, operations | TD-08; TD-18 if applicable | Owner, Security, Operations, Finance, Legal |
| Session behavior | Rev 9 §12.6; TD-09; 7D-01 §2 | Owner-approved policy | Token format/lifetime, storage, revocation mechanics | TD-09, TD-16/17, TD-19 | Security, Backend, Infrastructure |
| Recovery | Rev 9 §12.6; 7D-01 TD08-OD-07; 7D-02 topic 8 | Principles approved; exact both-channel workflow open | Evidence, reviewer, escalation, authority | TD-08/09, TD-10/26, TD-19, TD-29 | Owner, Security, Operations, Legal |
| Authorization | Rev 9 §12.6; TD-10/26/29 | Manager Read-Only/admin restrictions are policy boundaries; full model not approved | Role/provisioning, permission matrix, MFA | TD-10, TD-26, TD-29 | Owner, Security, Operations, Backend |
| Audit/privacy/retention | Rev 9 §12.6; 7D-01 TD08-OD-08 | Redaction principles approved; retention/privacy details open | Retention, readers, location, consent, notification | TD-19, TD-28 if location, TD-29, TD-18 if notifications | Security, Privacy/Legal, Operations, Infrastructure |

## 16. Gate dependency map

| Gate | Current authoritative status | Blueprint dependency |
|---|---|---|
| TD-08 | Conceptual policy approved; implementation gate **BLOCKED** | Residual OTP/provider/recovery choices and technical/security review; no delivery or auth implementation. |
| TD-09 | Conceptual policy approved; implementation gate **BLOCKED** | Session/password design, token distinction, storage and security evidence. |
| TD-10 / TD-26 | Open/TBD | Role model, Admin/Manager authority, provisioning, recovery reviewer authority. |
| TD-16 | Not approved; physical schema/DDL **BLOCKED** | No schema entities or DDL may be finalized/executed through this blueprint. |
| TD-17 | Partial approvals only; full database/migration gate **BLOCKED** | TD17-01 remains **PENDING — ENVIRONMENT CONFIRMATION REQUIRED**; partial TD17-02–08 approvals do not authorize implementation. |
| TD-18 | TBD if external notifications are in scope | External security notification/provider work remains conditional and inactive. |
| TD-19 | TBD | Retention/purge for identity, OTP, session, login history, audit and recovery evidence. |
| TD-28 | TBD if location is used | No location collection is assumed; review required if proposed. |
| TD-29 | TBD | Granular permissions, recovery review access, and sensitive data readers. |
| Phase 7D | NOT STARTED — NOT AUTHORIZED | Requires applicable gate closure, separate readiness review, and explicit Owner authorization. |

No gate substitutes for another. A policy decision, technical recommendation, or diagram does not satisfy a gate.

## 17. Open questions and design risks

### Pending Owner decisions

- OTP digit count (7D-01 TD08-OD-01; 7D-02 topic 1).
- Whether the verified-destination restriction applies to all OTP purposes or permits a distinct initial identifier-verification challenge to the unverified candidate destination. Revision 9's registration-completion rule and OTP-destination rule leave this bootstrap case unclear; do not implement either interpretation without Owner clarification (TD-08).
- Whether any controlled test delivery is needed beyond local simulation, and whether it may contact external channels (TD08-OD-02; topic 2).
- Whether production provider integration is outside this authorization or may be proposed as a future separately authorized scope (TD08-OD-03; topic 3).
- Actual providers and channel-specific primary/fallback choices after review (TD08-OD-04; topics 4–5).
- Per-request channel choice versus saved preference, preserving no automatic cross-channel switching (TD08-OD-05; topic 6).
- Account/source OTP thresholds, lockout, recovery and messaging (TD08-OD-06; topic 7).
- Detailed recovery workflow when both contact channels are unavailable, including evidence and reviewer authority (TD08-OD-07; topic 8).
- Wording for registration completion versus any account-level “fully verified” term (7D-02 topic 9); Revision 9 behavior itself remains unchanged.
- Privacy/consent, retention, location if used, external notification scope/provider, and applicable legal/compliance requirements (TD08-OD-08; topic 10; TD-18/19/28/29).

### Pending specialist/technical design

- Challenge-state persistence and atomic transitions under concurrent verification/resend.
- OTP generation and verifier design suitable for a low-entropy secret, including secure comparison and operational secret handling; no algorithm/parameters chosen.
- Rate-limit implementation resistant to identifier variation and distributed abuse, once Owner policy is set.
- Provider-specific authenticity/freshness and callback replay/duplicate/out-of-order handling.
- Session/token format, persistence, rotation, expiry mapping, device identification, and revocation propagation.
- Password-history and account lockout storage/behavior details; Argon2id configuration.
- Audit field minimization, retention, access controls, and operational recovery review.
- Threat modeling, negative/abuse testing, privacy/legal review, provider contracts/cost, and environment evidence.

### Risks

- Treating registration completion as both identifiers verified could allow login or OTP to an unverified destination.
- Treating the verified-destination rule as applying identically to initial proof of an identifier may make the approved registration verification flow impossible; inventing an exception would also exceed the recorded policy. Resolve this bootstrap ambiguity explicitly.
- A digit count or account/source limit inferred from UI or technical convention would create unauthorized policy.
- Confusing provider request acceptance with delivery can produce false user/security states.
- Treating session age as token lifetime can create incorrect revocation and expiry behavior.
- Recovery without defined evidence/reviewer controls risks account takeover or denial of legitimate recovery.
- Access to OTP/session/audit data without TD-29 and TD-19 decisions creates privacy and privilege risk.
- Existing untracked auth scaffolding in the worktree must not be mistaken for authorization or production activation; reconcile status separately without changing it in this documentation task.

## 18. Future implementation acceptance criteria

These are proposed criteria for a future separately authorized phase, not approved release requirements. Before implementation:

1. Owner decisions are recorded for applicable residual TD-08/09 policy items, including digit count, channel UX, account/source limits, and recovery details.
2. TD-10/26 role/provisioning and TD-29 permission requirements are approved for scope; Manager remains Read-Only and Admin cannot access passwords/OTP.
3. TD-16 physical schema approval and TD-17 full approval are independently recorded; TD17-01 environment confirmation is complete. No approval is inferred from this blueprint.
4. TD-19 retention/purge, TD-28 if location is used, and TD-18 if external notifications are in scope are resolved for affected categories/channels.
5. Security, privacy/legal, operations, and infrastructure reviews produce traceable evidence for applicable design items.
6. Registration, per-identifier verification, login eligibility, identity change, password + OTP, session/device policy, logout, revocation, and sensitive-action behavior map to Revision 9.
7. OTP lifecycle enforces approved expiry, attempts, one-time use, invalidation, cooldown, and per-identity limits; no unapproved digits, thresholds, provider, or cryptographic parameters are introduced.
8. Provider behavior cannot silently switch channels; fallback, if activated after approval, stays within the same channel and status is grounded in provider-confirmed evidence.
9. Logs, traces, errors, support views, tests, and audit events do not expose OTP plaintext, passwords, tokens, secrets, or unnecessary personal data.
10. Negative and abuse-case tests in §13 pass in an isolated environment with approved synthetic data after tests are separately authorized.
11. A new readiness review confirms applicable gates and records explicit Owner authorization to begin Phase 7D implementation.

Satisfying these proposed criteria would not itself authorize implementation.

## 19. Final status and next action

**Blueprint status:** Ready for Owner and specialist review as a non-executing design document.  
**TD-08:** Owner-approved conceptual policy remains; implementation gate **BLOCKED**.  
**TD-09:** Owner-approved conceptual policy remains; implementation gate **BLOCKED**.  
**Phase 7D:** **NOT STARTED — NOT AUTHORIZED**.

**Next action:** Owner and specialists review the open items, correct any design assumptions, and record decisions through the project’s authorized decision process. Then reassess readiness and gates separately. Do not implement authentication, OTP, sessions, schema, endpoints, or provider integrations based on this blueprint.

## 20. Evidence reviewed

- `PHASE_7C_REVIEW_DECISION_RESOLUTION_REPORT.md` — Revision 9 Owner Decision Record and gate status.
- `PHASE_7C_FORMAL_ADMINISTRATIVE_CLOSURE.md` — administrative closure status and implementation boundary.
- `PHASE_7C_FORMAL_CLOSURE_VERIFICATION_REPORT.md` — PASS verification of the formal closure record.
- `PHASE_7D_READINESS_REASSESSMENT_AFTER_7C_CLOSURE.md` — Phase 7D roadmap scope, conditions, and gates.
- `PHASE_7D_01_IDENTITY_OTP_DECISION_PACKAGE.md` — TD-08 decision package and technical recommendations.
- `PHASE_7D_02_OWNER_DECISION_REVIEW.md` — topic-by-topic Owner review preparation.
- `PRD_SistemTransportasiOnline.md` — identity/authentication product context.
- `TECHNICAL_PLAN.md` — technical architecture/security recommendations; not Owner approval.
- `PHASE_7B_BACKEND_FOUNDATION_REPORT.md` — non-persistent foundation report and historical blockers.
- Read-only backend artifacts: `BackEnd/src/modules/auth/auth.routes.js`, `BackEnd/src/middlewares/authenticate.js`, `BackEnd/src/middlewares/authorize.js`, `BackEnd/src/integrations/otp/otpProvider.js`, and `BackEnd/src/tests/authAndRbac.test.js`. These were pre-existing untracked worktree files; the blueprint neither changes nor certifies runtime activation.

No source, test, configuration, dependency, database, schema, migration, gate, or existing decision record was changed. No database operation, provider activation, or implementation was performed.
