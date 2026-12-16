# Phase 7D-01 — Identity & OTP Decision Package

**Project:** OJEK ONLINE  
**Gate:** TD-08  
**Status:** Preparation only — implementation not authorized  
**Package status:** Ready for Owner review; TD-08 implementation gate remains **BLOCKED**

## 1. Executive summary

Owner Decision Record Revision 9 already approves the conceptual identity, registration, OTP, channel, and baseline security policies summarized below. The approval does not authorize schema, endpoints, runtime authentication, OTP delivery, provider selection, configuration, or production integration.

The principal unresolved Owner decisions are OTP digit count; how to select a channel for each request; account/source rate-limit values and behavior; actual provider choices and future production scope; and the detailed recovery path when both phone and email are unavailable. Legal/privacy/consent/retention and external notification decisions remain with their applicable owners and gates. Technical designs are also needed for challenge lifecycle, storage, rate enforcement, callback trust, secrets, audit, and abuse testing.

**Terminology discrepancy to preserve for Owner review:** Revision 9 says registration is complete after one identity is verified while the other remains unverified. The request phrase “account becomes fully verified when either phone OR email has been verified” can be read as both identifiers becoming verified. This package follows the precise Revision 9 wording: registration may complete after either identity is verified; each phone/email identifier retains its own verification state and only verified identifiers may be used for login or OTP delivery.

## 2. Existing Owner-approved decisions

The following are conceptual policy decisions recorded in Revision 9 §12.6, not implementation approval:

### Identity, registration, and login

- Public Customer and Driver registration requires both phone number and email.
- Registration completes after either phone or email has been verified; the other identifier remains unverified until separately verified.
- A verified and available phone number or email can be used as a login identifier. OTP may only be sent to a verified and available destination.
- Password + OTP applies to Customer, Driver, Admin, and Manager. Admin and Manager are provisioned through an authorized process; conceptual login policy does not approve public registration or role provisioning.

### OTP policy and channel architecture

- SMS, WhatsApp, and email are approved conceptual channels. Local simulation remains available for development.
- Primary/fallback provider architecture is approved conceptually. Failover is limited to a fallback provider on the same channel; the system must not switch channels automatically without user choice.
- OTP validity is 5 minutes; verification is limited to 5 attempts per OTP; each OTP is one-time use. A new OTP invalidates the previous OTP for the same process.
- Resend cooldown is 60 seconds. Per-identity request limits are 5 per hour and 10 per 24 hours; additional restrictions by account and request source are required, but their values and enforcement behavior are unresolved.
- OTP must not be stored or logged in plaintext. A secure hash and restricted access are required. Purge/retention follows TD-19.
- Delivery status follows provider confirmation. Provider names, configuration, and production integration remain unapproved.

### Session and recovery boundaries relevant to OTP

- OTP is required for every new login, login from a new device/session, and sensitive actions. A still-valid, unrevoked session does not repeatedly require OTP.
- Sensitive-action re-verification uses a 5-minute OTP, maximum 5 verification attempts, and one-time use.
- Recovery requires additional identity checks; a name or identity number alone is insufficient. Recovery must be reviewed and approved before account access is restored. Following approval, old sessions are revoked, a new password is set, verification is repeated, and the process is audited.
- The exact procedure when both contact channels are unavailable remains open. Revision 9 approves review and approval principles, but does not specify the complete manual workflow or evidence standard.

## 3. Unresolved Owner decisions

| ID | Decision topic | Current classification | What remains unresolved | Required approver |
|---|---|---|---|---|
| TD08-OD-01 | OTP digit count | **Owner decision required** | Revision 9 sets no digit count. No value is proposed as approved here. | Owner / Product, with Security review |
| TD08-OD-02 | Development verification method | **Partly approved; residual design required** | Local simulation is approved for development. A controlled test-delivery mechanism is not specified; decide whether it is needed and whether it may contact external channels. | Owner/Product for scope; Security and technical owner for design |
| TD08-OD-03 | Production provider scope | **Not approved; Owner decision required** | Production providers and integration are unapproved. Clarify whether production integration is outside this project authorization or a future separately approved activity. Current task authorizes neither. | Owner / Product, Operations, Finance as applicable |
| TD08-OD-04 | Provider per channel | **Conceptual architecture approved; operational choices open** | Select actual providers, primary/fallback for SMS, WhatsApp, and email, contracts, costs, credentials, service/legal review, and failure handling. | Owner / Product and Operations; Legal, Security, Finance and Infrastructure as applicable |
| TD08-OD-05 | User channel choice | **Owner decision required** | No automatic cross-channel switching without user choice is approved. It is not specified whether users choose on every request, may save a preference, or how unavailable channels are presented. | Owner / Product, with Security and accessibility review |
| TD08-OD-06 | Account/source limits | **Partly approved; residual Owner decision required** | Per-identity limits are approved. Additional account/source limits are required, but thresholds, windows, lockout, recovery, and user messaging remain open. The separate password rule of 5 consecutive failures causing a 15-minute restriction is already approved and must not be conflated with OTP limits. | Owner / Product and Security; technical design by Backend |
| TD08-OD-07 | Both contact channels unavailable | **Principle approved; procedure open** | Additional identity review and approval are required. The exact manual workflow, evidence, reviewer authority, escalation, and account reopening criteria are not defined. | Owner / Security and Operations; Legal as applicable |
| TD08-OD-08 | Privacy, consent, retention, notification | **Open under separate decisions/gates** | Channel-specific legal/privacy/consent/compliance; OTP and login-history retention under TD-19; approximate-location use under TD-28 only if used; external security-notification provider/channel under TD-18. | Owner, Legal, Security, Operations; Infrastructure for retention/backup |
| TD08-OD-09 | Delivery status and callback trust | **Semantics partly approved; technical trust design open** | Status follows provider confirmation. Provider-specific callback authenticity, replay/freshness handling, event-to-state mapping, duplicate/late callbacks, and evidence requirements are not approved. | Security/Backend technical owners; Operations and Owner for consequential status semantics |
| TD08-OD-10 | “Fully verified” wording | **Clarification required** | The phrase could imply both identifiers are verified. Revision 9 says registration completes after one verification while the other identifier remains unverified. | Owner / Product to confirm terminology if “fully verified” is intended as a distinct account status |

## 4. Technical design recommendations

These are recommendations for a future authorized design review. They are not approved implementation details or gate changes.

### Challenge lifecycle

- Model a challenge as bound to an account/registration process, purpose, and verified destination. Define creation, pending verification, success, expiry, attempt exhaustion, replacement, and invalidation behavior in a reviewed technical contract.
- Enforce expiry, one-time use, max attempts, and invalidation of the prior challenge atomically on the server. A client-supplied clock or status must not establish validity.
- Keep challenge state and destination association separate from the OTP value. Do not return or log the OTP in API responses, errors, telemetry, or audit events.
- Clarify race handling for simultaneous verification, resend, and sensitive actions. The resulting semantics require technical and security review; no status names or schema are approved here.

### Hashing, attempt counting, and rate controls

- Generate OTP values using a security-reviewed random-generation approach. Select digit count and any encoding only after Owner decision; do not infer them from UI dimensions or historic examples.
- Store only a secure verifier/hash, never the OTP plaintext. Select the hashing construction, secret/key handling, rotation, comparison behavior, and compromise response in the security design; Revision 9 does not choose an OTP hashing algorithm or cryptographic parameters.
- Enforce expiry and one-time consumption server-side, and count attempts consistently across concurrent requests. Do not reset attempts or request limits through resend unless an approved policy explicitly says so.
- Enforce the approved per-identity limits and design additional account/source controls. Their values and lockout/recovery behavior require Owner approval. Do not add thresholds or durations by assumption.

### Provider adapter, failover, and callback handling

- A thin provider adapter is consistent with the Technical Plan recommendation and Revision 9’s conceptual multi-provider policy. Keep provider configuration behind an explicit, approved channel/provider boundary.
- Permit fallback only to an approved provider on the same channel. Do not silently change SMS to WhatsApp/email or vice versa. If the selected channel cannot deliver, return a truthful failure/undetermined outcome and let the user choose another channel, subject to approved UX policy.
- Treat provider callbacks as untrusted until provider-specific authenticity and freshness checks are designed and reviewed. Define duplicate, replayed, delayed, reordered, and mismatched-destination callback handling; do not select a protocol or signature mechanism in this package.
- Map delivery states only from evidence available from the selected provider. Separate “request accepted” from “delivered” where provider evidence supports that distinction; exact status vocabulary and guarantees remain technical/operational decisions.

### Secrets, logging, and audit

- Use environment variables or a secret manager for provider credentials, consistent with the conceptual Owner decision. Select actual storage, access, rotation, deployment, and incident procedures in an approved production design.
- Redact OTPs, passwords, provider credentials, tokens, and sensitive destination values from application logs, traces, errors, support tools, and test output.
- Keep audit events limited to necessary metadata, such as event type, time, outcome, and authorized actor/context. Do not put OTP values or credentials in audit records. Field allowlists, retention, and reader permissions must follow TD-19 and TD-29.
- Review privacy, consent, data minimization, retention, and notification content before any external delivery or production use.

### Future negative and abuse-case tests

When separately authorized, the test plan should cover: unverified destination rejection; expiry; incorrect/repeated OTP; attempt exhaustion; OTP replay; previous challenge invalidated after resend; resend cooldown and approved limits; concurrent resend/verify; cross-account/process challenge use; unauthorized sensitive-action use; cross-channel failover rejection; fallback restricted to same-channel provider; forged, replayed, duplicate, delayed, and mismatched callbacks; rate controls by identity/account/source; recovery review boundaries; and confirmation that logs/errors/telemetry contain no OTP or credential. Tests must use isolated environments and approved synthetic data, never real personal contact details.

## 5. Security and privacy considerations

- **Identity state:** registration completion is not equivalent to both identifiers being verified. Store/represent verification state per identifier in any future approved design; only verified, available destinations are eligible for login or OTP.
- **Abuse resistance:** attempt limits and resend controls must be enforced server-side and resilient to concurrency and identifier variation. Account/source thresholds and lockout behavior are still Owner decisions.
- **Confidentiality:** OTP plaintext and provider credentials must not be persisted in plaintext or emitted to logs. Exact cryptographic constructions and configuration remain unselected.
- **Provider trust:** request acceptance is not proof of delivery. Callback authenticity and delivery-state mapping require security review and provider-specific evidence.
- **Privacy:** minimize destination exposure and avoid collecting approximate location for authentication unless permitted under TD-28. Retention/purge must follow TD-19 by category; no duration is set here.
- **Access control:** OTP access, recovery review, audit readers, and security actions require the still-open TD-29 permission model and TD-10/TD-26 role/provisioning decisions. Manager remains Read-Only.
- **Notifications:** security notifications are conceptually required for relevant events, but external channel/provider and delivery details remain under TD-18 and are not activated.
- **Operational/legal review:** SMS, WhatsApp, and email delivery requires channel-specific review of consent, privacy, contracts, costs, compliance, and incident handling before any production integration.

## 6. Decision register

| ID | Current status | Proposed resolution for review | Required approver |
|---|---|---|---|
| TD-08 | **CONCEPTUALLY APPROVED; IMPLEMENTATION BLOCKED** | Preserve Revision 9 policy; close only the residual decisions necessary for the explicitly approved scope. | Owner for policy; technical/security/legal/operations as applicable |
| TD08-OD-01 | **OPEN — no digit count** | Owner selects a value and records rationale/constraints; do not infer a value. | Owner / Product + Security |
| TD08-OD-02 | **LOCAL SIMULATION APPROVED; delivery test mechanism unspecified** | Keep local simulation for development. Decide whether an isolated controlled test-delivery path is needed and define its strict boundary before use. | Owner / Product, Security, technical owner |
| TD08-OD-03 | **PRODUCTION INTEGRATION NOT APPROVED** | Record whether it is excluded from current authorization or may be proposed as a future separately gated activity. | Owner / Product |
| TD08-OD-04 | **PROVIDER DETAILS OPEN** | Select channel-specific providers and fallback arrangements, with cost, contract, legal, security, credential, and operations review. | Owner; Finance, Legal, Security, Operations, Infrastructure |
| TD08-OD-05 | **CHANNEL SELECTION UX OPEN** | Specify per-request choice versus saved preference while preserving no automatic cross-channel switching. | Owner / Product |
| TD08-OD-06 | **ACCOUNT/SOURCE LIMITS OPEN** | Approve thresholds/windows/lockout and recovery behavior; keep existing per-identity limits and password lockout distinct. | Owner / Product + Security; Backend design |
| TD08-OD-07 | **RECOVERY PROCEDURE OPEN** | Define a reviewed path for loss of both contact channels, reviewer authority, evidence, and session/password consequences. | Owner / Security / Operations; Legal as applicable |
| TD08-OD-08 | **TD-19/28/18 OPEN AS APPLICABLE** | Decide privacy/consent, data retention and notification/provider requirements by category and channel. | Owner, Legal, Security, Operations, Infrastructure |
| TD08-OD-09 | **CALLBACK TRUST DESIGN OPEN** | Specify provider-specific authenticity/freshness, duplicate/replay handling, status mapping, and audit evidence after provider selection. | Security/Backend; Operations/Owner for status semantics |
| TD08-OD-10 | **TERMINOLOGY AMBIGUOUS** | Confirm whether “fully verified” means registration-complete-after-one-identifier or a separate status; keep per-identifier verification states explicit. | Owner / Product |
| TD-16 | **NOT APPROVED; schema/DDL BLOCKED** | Review and approve physical identity/OTP/session design separately. | Owner / authorized schema decision process |
| TD-17 | **PARTIAL; full gate BLOCKED** | Complete TD17-01 environment confirmation; preserve TD17-02–08 approvals within limits. | Infrastructure/Owner as assigned |
| TD-19 | **TBD** | Approve OTP challenge, session, login-history, and audit retention/purge by category. | Owner, Security, Legal, Infrastructure |
| TD-28 | **TBD, conditional on location use** | Decide whether approximate login location is collected and approve privacy/consent/lifecycle if used. | Owner, Security, Legal |
| TD-29 | **TBD** | Approve granular access, recovery reviewer, OTP/session data readers, and any MFA requirements. | Owner, Security, Operations |
| TD-10 / TD-26 | **OPEN/TBD** | Approve Admin/Manager authority boundaries and role/provisioning model; do not infer from login policy. | Owner / Operations / Security |
| TD-18 | **TBD if external notifications are used** | Decide security-notification provider/channel mapping and operational requirements. | Owner, Product, Security, Operations |

## 7. Dependency map

```text
Owner review of TD-08 residuals
  ├─ OTP digit count, channel-choice behavior, account/source limits, recovery policy
  ├─ provider scope and channel-specific provider decisions (if future integration is proposed)
  └─ privacy/consent/compliance decisions
       ├─ TD-19 retention/purge for OTP, session and audit categories
       ├─ TD-28 if approximate location is collected
       └─ TD-18 if external security notifications are used

Approved policy
  └─ security/technical design (challenge, verifier, rate controls, callback trust, secrets, audit)
       ├─ TD-16 physical schema approval (identity/OTP/session persistence)
       ├─ TD-17 full database/migration gate; TD17-01 environment confirmation
       ├─ TD-10 / TD-26 role and provisioning decisions
       └─ TD-29 granular permission and recovery-review access
            └─ separate readiness review + explicit Owner implementation authorization
```

Dependencies are not interchangeable. TD-08 conceptual approval does not close TD-16/17, TD-10/26/29, or TD-18/19/28. A future implementation plan must identify which conditional dependencies apply to its approved scope.

## 8. Recommended acceptance criteria for a future authorized phase

These are proposed review criteria, not currently approved release criteria:

1. Registration completion and per-identifier verification follow the approved policy; unverified identifiers cannot be login identifiers or OTP destinations.
2. Four-role password + OTP flows and new-login/new-device/session policy match Revision 9; valid unrevoked sessions do not prompt repeatedly.
3. Owner-approved OTP digit count, channel-choice behavior, account/source rate policy, and recovery procedure are traceable to decisions.
4. Expiry, five-attempt maximum, one-time use, replacement invalidation, 60-second cooldown, and approved per-identity limits are enforced server-side without race bypass.
5. OTP is not stored/logged plaintext; secure hashing and restricted access are reviewed; logs, traces, errors, audit and test output contain no OTP or credentials.
6. Provider fallback, if ever approved, stays within the same channel; no automatic cross-channel switch occurs.
7. Callback authenticity, freshness, duplicate/replay handling, destination binding, and delivery-state mapping are tested against selected provider contracts.
8. Recovery and sensitive actions apply approved identity review, approval, session revocation, password reset/reverification, and audit behavior.
9. Role/permission enforcement is default-deny, honors approved provisioning, protects OTP/recovery data, and keeps Manager Read-Only.
10. TD-16/17 and applicable TD-19/28/29/18 decisions are formally closed; negative/abuse-case testing passes in an isolated environment using approved synthetic data.
11. A separate Owner authorization for Phase 7D implementation is recorded. No criterion here authorizes implementation by itself.

## 9. Explicitly not approved

- OTP digit count, code format, cryptographic parameters, hash algorithm, token format/lifetime, session storage design, or any physical schema.
- Actual SMS, WhatsApp, or email provider; provider contracts, cost, credentials, production configuration, callback protocol, or production integration.
- Controlled external test delivery, channel saved-preference behavior, account/source thresholds, or lockout behavior beyond existing approved values.
- Detailed manual recovery workflow for both contact channels unavailable.
- Retention duration, purge schedule, backup/RPO/RTO, location collection, notification provider, granular permission matrix, or MFA implementation.
- Database activation, DDL, migration, dependency installation, API endpoints, authentication/OTP/session runtime, or any production activation.
- Phase 7D implementation authorization.

## 10. Final TD-08 status and next action

**TD-08 status: OWNER-APPROVED CONCEPTUAL POLICY — IMPLEMENTATION GATE BLOCKED.** Existing policy decisions remain in force; unresolved items listed in this package are not decided here.

**Recommended next action:** Owner reviews the decision register, resolves or explicitly defers each Owner-level item, and assigns legal/operational/technical reviews where required. Backend/Security can then prepare a non-executing technical design for review. TD-16, TD-17, TD-19, TD-28, TD-29, TD-10/26, and TD-18 remain separate dependencies as applicable. No implementation proceeds until a separate readiness review and explicit Owner authorization.

## 11. Evidence reviewed

- `PHASE_7C_REVIEW_DECISION_RESOLUTION_REPORT.md`, Revision 9 §12.6, especially conceptual decisions, open issues, and blocked gates.
- `PHASE_7C_FORMAL_ADMINISTRATIVE_CLOSURE.md` and `PHASE_7C_FORMAL_CLOSURE_VERIFICATION_REPORT.md` — administrative closure is closed; implementation remains blocked.
- `PHASE_7D_READINESS_REASSESSMENT_AFTER_7C_CLOSURE.md` — current conditional readiness and separate approval requirements.
- `PRD_SistemTransportasiOnline.md` — identity/authentication policy summary and D-07/D-08; Revision 9 is the decision authority where older PRD wording differs.
- `TECHNICAL_PLAN.md` — technical recommendation context, including the proposed OTP provider adapter; recommendations are not approvals.
- `PHASE_7B_BACKEND_FOUNDATION_REPORT.md` — non-persistent foundation remains complete with blockers; OTP/provider/database are not active.

This package is documentation for Owner review only. It does not alter existing source documents or any implementation gate.
