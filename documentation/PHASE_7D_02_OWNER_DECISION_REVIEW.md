# Phase 7D-02 — Owner Decision Review

**Project:** OJEK ONLINE  
**Date prepared:** 14 December 2026  
**Mode:** Owner review preparation only  
**Status:** Pending explicit Owner review  
**Implementation:** NOT AUTHORIZED — applicable implementation gates remain BLOCKED

## 1. Executive summary

This document organizes the remaining identity and OTP policy questions, specialist reviews, and technical dependencies for Owner review. It records recommendations as proposals only; none of the proposed options is an Owner decision. The approved conceptual policy in Phase 7C Revision 9 remains authoritative.

Revision 9 approves the registration, per-identifier verification, login, password + OTP, OTP lifecycle limits, conceptual delivery channels, same-channel provider fallback boundary, and recovery principles summarized below. It does not approve production providers, external delivery, physical schema, endpoints, runtime authentication, or implementation. TD-08 and TD-09 implementation gates remain **BLOCKED**. Phase 7D remains **NOT STARTED — NOT AUTHORIZED**.

One terminology issue needs care: registration completes after either phone or email is verified, while the other identifier remains unverified. This does not mean both identifiers are “fully verified.” Keep verification status separate for each identifier unless the Owner defines another account-level term.

## 2. Source-of-truth hierarchy

1. **Phase 7C Owner Decision Record Revision 9, §12.6** — authority for Owner-approved conceptual policy and its limits.
2. **Phase 7C formal administrative closure and PASS verification** — evidence that Phase 7C is administratively closed; neither record opens implementation gates.
3. **Phase 7D readiness reassessment after closure** — scope, prerequisites, and current gate impacts for Phase 7D; it records Phase 7D as not authorized.
4. **Phase 7D-01 Identity & OTP Decision Package** — structured review of remaining TD-08 questions and non-binding technical recommendations, subordinate to Revision 9.
5. **Technical Plan and Phase 7B foundation report** — technical context only. Recommendations and historical runtime statements are not Owner approvals.

Where a derived document is ambiguous, preserve Revision 9 and record the ambiguity for review rather than infer a new policy.

## 3. Existing Owner-approved conceptual decisions

- Public Customer and Driver registration requires a phone number and email address. Registration may complete after either one is verified; the other remains unverified until separately verified.
- A phone number or email may be used for login or OTP delivery only when that specific identifier is verified and available.
- Password + OTP applies conceptually to Customer, Driver, Admin, and Manager. Admin and Manager are provisioned through an authorized process; this does not approve public registration or provisioning details.
- OTP is required for a new login/new device or session and sensitive actions. A valid, unrevoked session does not require repeated OTP while it remains valid.
- Conceptual OTP channels are SMS, WhatsApp, and email. Local OTP simulation is permitted for development.
- A primary/fallback provider architecture is approved conceptually. Fallback is limited to another provider on the same channel. Automatic cross-channel switching without user choice is not allowed.
- OTP validity is 5 minutes; verification is limited to 5 attempts per OTP; each OTP is single-use. A new OTP invalidates the previous OTP for the same process. Resend cooldown is 60 seconds. Per-identity request limits are 5 per hour and 10 per 24 hours.
- Additional account/source restrictions are required, but thresholds and enforcement behavior remain unresolved. The separate password rule of 5 consecutive failures followed by a 15-minute login restriction is approved and must not be conflated with OTP limits.
- OTP must not be stored or logged in plaintext; secure hashing and restricted access are required. Retention/purge remains subject to TD-19.
- Delivery status follows provider confirmation. This does not approve a provider or callback mechanism.
- Recovery requires additional identity review and approval before access is restored. Following approval, old sessions are revoked, a new password is set, verification is repeated, and the process is audited. The detailed workflow when both contact methods are unavailable remains open.
- TD-09 conceptual password/session policies remain those in Revision 9. In particular, Argon2id is a conceptual algorithm choice; its parameters and implementation are open. Idle timeout is 30 minutes and maximum session age is 7 days; neither defines access-token or refresh-token lifetime.

## 4. Owner decision matrix

The recommendations below are for review only. The Owner approval template in §11 is intentionally blank.

| # | Topic | Current authoritative decision / unresolved question | Options | Recommendation (not approval) | Defer safely? | Approver | Exact gate / dependency | Current classification |
|---|---|---|---|---|---|---|---|---|
| 1 | OTP digit count | Revision 9 does not set a digit count. | A. Owner selects a count after security review. B. Defer the count until OTP UX and threat review are ready. | Do not infer a count from mockups or examples. Decide before OTP UI/runtime acceptance is frozen. | Yes for preparation; no for OTP implementation. | Owner/Product, with Security review | TD-08; TD-16/17 before persistent implementation | OWNER DECISION REQUIRED |
| 2 | Development OTP simulation boundary | Local simulation is permitted. A controlled test-delivery method and whether it may contact external channels are unspecified. | A. Isolated simulation-only development. B. Separate controlled test delivery with explicit contacts, limits, and isolation. | Retain isolated local simulation for now; separately review any controlled delivery before use. | Yes; local simulation can remain the only development mode while design proceeds. | Owner/Product for scope; Security and technical owner for controls | TD-08; TD-18 if external messaging is involved | OWNER DECISION REQUIRED |
| 3 | Production OTP integration scope | No production provider or integration is approved. Whether this project excludes it or may propose it as a later separately authorized activity is not recorded. | A. Explicitly out of current scope. B. Future proposal subject to separate decision, gates, and authorization. | Keep production delivery inactive and record an explicit scope boundary before any provider work. | Yes; production integration is not needed for this decision package. | Owner/Product; Operations, Finance and Legal as applicable | TD-08; TD-18 for external messaging; separate implementation authorization | OWNER DECISION REQUIRED |
| 4 | Provider selection by channel | SMS, WhatsApp, and email are conceptual channels; actual providers, costs, contracts, credentials, and configuration are open. | A. Defer all selection pending procurement and compliance review. B. Evaluate candidates channel by channel before a later approval. | Defer selection until scope, legal/privacy, security, cost, and operational requirements are reviewed. | Yes; no external delivery is active. | Owner/Product and Operations; Legal, Security, Finance, Infrastructure | TD-08; TD-18 when notification providers overlap | DEFERRED |
| 5 | Primary/fallback provider policy per channel | Architecture is conceptually approved; actual primary/fallback pairing, eligibility, and operational failure criteria are open. Same-channel fallback only is fixed. | A. Define pairings after provider selection. B. Operate with one provider per channel until fallback is separately approved. | Preserve same-channel-only fallback; defer provider pairings and failure triggers until provider review. | Yes until a channel is activated. | Owner/Product and Operations; Security/Infrastructure | TD-08; TD-18 as applicable; provider approval | SPECIALIST REVIEW REQUIRED |
| 6 | OTP channel-selection UX | No automatic switch to another channel without user choice. Per-request choice versus saved preference is unspecified. | A. User selects a channel per request. B. User may save a preference but explicitly chooses a different channel when needed. | Specify explicit user control and no silent cross-channel switching; decide preference persistence before UX/runtime approval. | Yes for implementation; design exploration may proceed without asserting a final behavior. | Owner/Product; UX/accessibility and Security review | TD-08; TD-18 if external messaging | OWNER DECISION REQUIRED |
| 7 | Account/source OTP limits | Per-identity limits and per-challenge attempt limit are approved. Additional account/source controls are required, but thresholds, windows, lockout, recovery, and messaging are open. | A. Owner approves thresholds and response behavior following abuse analysis. B. Keep external delivery inactive until the policy is complete. | Commission abuse/security analysis, then obtain Owner decision. Keep the approved password lockout rule separate. | Yes for offline design; not for real OTP delivery/implementation. | Owner/Product and Security; Backend design | TD-08; TD-09 only for distinct password lockout/session consequences | OWNER DECISION REQUIRED |
| 8 | Recovery when both phone and email are unavailable | Additional identity review and approval before reopening access are approved. Detailed evidence, reviewer authority, escalation, and exact procedure are open. | A. Official restricted manual security review with documented evidence and approval. B. Do not restore access until an approved recovery path exists. | Preserve the review-and-approval principle; do not reopen accounts through an undefined workflow. Define evidence, authority, audit, and session/password steps. | Yes for recovery implementation; no account restoration using an undefined path. | Owner/Security and Operations; Legal as applicable | TD-08/09; TD-10/26; TD-19; TD-29 | OWNER DECISION REQUIRED |
| 9 | Registration completion vs “fully verified” | Approved: registration completes after one identifier is verified and the other remains unverified. The phrase “fully verified” can imply both are verified. | A. Say “registration complete; phone verified/email pending” (or the reverse). B. Owner defines a separate account-level “fully verified” state. | Use separate per-identifier verification labels and avoid “fully verified” as an account-level claim unless Owner defines it. | Clarification can be recorded now; no new policy needed to preserve Revision 9 behavior. | Owner/Product for terminology; technical design must represent per-identifier states | TD-08; TD-16 for physical representation | APPROVED (underlying policy); terminology clarification required |
| 10 | Privacy, consent, retention, external security notifications | Revision 9 leaves channel-specific legal/privacy/consent/compliance, TD-19 retention, TD-28 location use if any, and TD-18 external notification providers open. | A. Complete category/channel reviews before relevant data use or external delivery. B. Defer location and external delivery; retain no new values by assumption. | Minimize data; do not use approximate location or external channels until applicable review and approvals are recorded. Set no retention duration here. | Yes for location/external notifications if excluded; applicable retention/access questions remain prerequisites for persistence and production use. | Owner, Legal, Security, Operations; Infrastructure for retention | TD-19; TD-28 if location is used; TD-18 if external notifications are in scope; TD-29 for access | SPECIALIST REVIEW REQUIRED |
| 11 | Technical design approval dependencies | Conceptual policy does not approve implementation details or gates. Schema, database/migration, roles/provisioning, permissions, retention, and environment dependencies remain open. | A. Prepare non-executing technical designs and evidence for review. B. Defer design/implementation until Owner decides remaining policies. | Prepare reviewable designs without DDL or runtime changes; close each applicable dependency independently, then request a separate implementation authorization. | Design can proceed as documentation; implementation cannot. | Owner/authorized gate approvers; Backend, Security, Infrastructure, Legal as applicable | TD-08/09 BLOCKED; TD-16 BLOCKED; TD-17 BLOCKED (TD17-01 pending); TD-10/26/19/28/29 and TD-18 as applicable | BLOCKED BY DEPENDENCY |

## 5. Options and tradeoffs by topic

The table in §4 gives concise alternatives. This section records their principal tradeoffs without selecting policy on the Owner’s behalf.

1. **Digit count:** An explicit count permits consistent UX and security analysis, but choosing without a threat/usability review creates an unsupported security parameter. Deferral avoids inventing policy, but blocks final OTP UX and implementation criteria.
2. **Development simulation:** Simulation-only use avoids real messages, provider costs, and exposure of personal contact data, but does not validate provider delivery. Controlled test delivery could validate an adapter, but adds consent, cost, secrets, routing, and accidental-real-delivery risks. Local simulation is already permitted; external test delivery is not approved.
3. **Production scope:** Excluding production delivery keeps the current project boundary clear. A future separately approved proposal enables operational messaging but requires provider, legal, privacy, security, cost, and readiness work. Neither option activates delivery now.
4. **Provider choice:** Deferral avoids premature contracts, lock-in, and compliance assumptions; it postpones operational validation. Candidate evaluation improves cost and resilience decisions but must not be confused with selection or approval.
5. **Fallback:** Same-channel fallback can improve availability while preserving user channel choice. Defining it before providers and evidence are known risks false delivery claims and cross-channel leakage. A single provider initially is simpler but has less resilience.
6. **Channel UX:** Per-request selection maximizes user control but adds friction. A saved preference reduces friction but needs clear controls and must not silently change channels. Revision 9 already disallows automatic cross-channel switching.
7. **Account/source controls:** Stronger limits reduce enumeration, abuse, and cost exposure but can lock out legitimate users behind shared networks/devices. Thresholds and recovery must be informed by abuse analysis; the document sets no new numbers.
8. **Recovery:** Manual review can address loss of all channels but creates delay, reviewer-access, evidence, privacy, and social-engineering risks. Refusing restoration until a procedure is approved is safer but may leave a user without access. Revision 9 already requires review and approval before restoration.
9. **Verification terminology:** Per-identifier labels accurately describe partial verification. An account-level “fully verified” state may be useful only if explicitly defined; otherwise it can mislead users and authorization rules.
10. **Privacy and notifications:** Minimization and deferral reduce exposure, compliance burden, and provider cost but may limit security signals. Retention/access must be decided by data category; external security notifications remain subject to TD-18.
11. **Technical dependencies:** Non-executing design produces review evidence without changing gates. Implementation before independent approvals would bypass schema, database, role, permission, privacy, or environment decisions and is not authorized.

## 6. Recommended decision sequence

1. Confirm wording for registration completion and per-identifier verification; preserve Revision 9’s behavior while resolving “fully verified” terminology.
2. Decide the current project boundary for production provider integration and whether controlled test delivery is excluded or requires a future proposal.
3. Decide OTP digit count, channel selection/preference behavior, and account/source limit policy after Security and Product analysis.
4. Define the loss-of-all-contact recovery workflow, including reviewer authority, evidence, audit, session revocation, and password/reverification consequences.
5. Obtain specialist review for provider candidates, legal/privacy/consent/compliance, retention, external notifications, callback trust, and security controls, as applicable to the chosen scope.
6. Prepare non-executing technical designs for challenge lifecycle, hashing/comparison, rate controls, provider boundaries, delivery states, secrets, audit, and negative tests.
7. Resolve applicable independent gates: TD-10/26, TD-16, TD-17 including TD17-01, TD-19, TD-28 if location is used, TD-29, and TD-18 if external notifications are included.
8. Conduct a separate readiness review and obtain explicit Owner authorization before any Phase 7D implementation.

This is a recommended order for review, not a gate sequence amendment.

## 7. Specialist review requirements

| Review | Scope | Required evidence / boundary |
|---|---|---|
| Security | OTP entropy/attempt policy, abuse limits, challenge lifecycle, callback trust, secrets, logging, recovery, session revocation | Threat analysis and technical recommendations; no cryptographic parameters become Owner-approved by review alone. |
| Backend / Architecture | Challenge and session lifecycle, concurrency, provider adapter boundary, delivery-state mapping, audit events | Non-executing design; no endpoint, schema, dependency, or runtime change. |
| Privacy / Legal / Compliance | Channel consent, personal-data use, message content, location (if any), retention and deletion obligations | Applicable policy and legal review before data use or external delivery; no retention values inferred. |
| Operations / Infrastructure | Provider availability, primary/fallback operations, secret custody, environment confirmation, incident handling | Provider and environment evidence; TD17-01 remains pending until formally confirmed. |
| Product / UX / Accessibility | Channel choice, saved preference, verification wording, lockout and recovery messaging | Owner decision proposals that preserve no automatic channel switch and per-identifier status. |
| Finance / Procurement | Provider pricing, contract, billing and procurement constraints | Cost/contract evidence; no provider commitment or purchase implied. |

## 8. Safe deferral register

| Item | Safe deferral boundary | Consequence while deferred |
|---|---|---|
| OTP digit count | May remain unset during documentation and non-executing design preparation. | Do not freeze OTP UX/runtime acceptance or implement OTP. |
| Controlled test delivery | Defer; local simulation remains the approved development option. | No real SMS, WhatsApp, or email delivery. |
| Production integration and provider selection | Defer until a separately approved scope and specialist reviews exist. | No provider credentials, contracts, external messages, or production configuration. |
| Primary/fallback operational details | Defer until providers and operations are reviewed; preserve same-channel-only conceptual rule. | Do not claim operational failover exists. |
| Saved channel preference | Defer while retaining explicit user choice and no automatic cross-channel switching. | Do not infer preference persistence behavior. |
| Account/source thresholds | Defer decisions during documentation; do not invent limits or enable delivery. | External delivery and implementation remain blocked. |
| Both-channel recovery workflow | Defer restoration flow; retain review-and-approval principle. | Do not restore an account through an undefined exception process. |
| Approximate login location | Omit unless separately approved under TD-28. | No location collection may be inferred. |
| External security notifications | Defer unless explicitly included and TD-18 is resolved. | Conceptual notification policy does not activate a provider/channel. |
| Physical data model and persistence | Defer until TD-16 and TD-17 are resolved. | No schema, DDL, migration, database activation, or persistence implementation. |

## 9. Gate impact analysis

| Gate / dependency | Current status | Effect on this review and future work |
|---|---|---|
| TD-08 | Conceptual policy approved in part; implementation gate **BLOCKED** | Residual policy, provider, security, and technical items must be addressed for the approved scope. This package does not close or change TD-08. |
| TD-09 | Conceptual policy approved in part; implementation gate **BLOCKED** | Session/authentication technical design and any residual policy must be resolved; no runtime approval follows from this review. |
| TD-10 / TD-26 | Open/TBD | Admin/Manager authority, role model, and provisioning are not approved by the four-role login policy. |
| TD-16 | Not approved; physical schema/DDL **BLOCKED** | No `users`, `otp_challenges`, or `user_sessions` physical design/DDL is authorized by this package. |
| TD-17 | Partial approvals only; full gate **BLOCKED** | TD17-02–08 retain their limited approvals. TD17-01 remains `PENDING — ENVIRONMENT CONFIRMATION REQUIRED`. Neither partial approval nor environment review authorizes database activation or migration. |
| TD-18 | TBD if external notifications are in scope | External security notifications/provider activation require separate decision and review. |
| TD-19 | TBD | Retention/purge for OTP, sessions, login history, and audit data remains category-specific and unresolved. |
| TD-28 | TBD where location is used | No approximate login-location collection or privacy policy is approved by this review. |
| TD-29 | TBD | Granular access, recovery reviewers, and OTP/session data readers remain unresolved. |
| Phase 7D authorization | Not granted | A separate readiness review and explicit Owner authorization are required before implementation. |

Gate statuses above reflect the authoritative records reviewed; this document does not amend them.

## 10. Decisions that must not be inferred

- No OTP digit count, token format/lifetime, Argon2id parameters, OTP hash construction, or production security configuration.
- No actual SMS, WhatsApp, or email provider, contract, cost, credential, operational primary/fallback pairing, or callback protocol.
- No production or controlled external test delivery.
- No automatic cross-channel fallback or saved channel preference.
- No account/source rate-limit number, lockout duration, or recovery override beyond the values expressly approved in Revision 9.
- No detailed manual recovery procedure or authority to bypass review.
- No location collection, retention duration, purge schedule, backup frequency, RPO/RTO, privacy/consent determination, or external notification provider.
- No role/provisioning model, granular permission matrix, MFA implementation, or access to OTP/session data.
- No physical schema, nullability/constraint approval, DDL, migration, dependency installation, database activation, endpoint, authentication/session runtime, or production activation.
- No implementation gate is opened by administrative closure, conceptual approval, specialist recommendation, this review, or phase naming.

## 11. Proposed Owner approval record template

Complete only through explicit Owner review. Blank fields are intentional; no approval, signature, or date is prefilled.

| Decision topic / ID | Owner decision (blank) | Approver (blank) | Date (blank) | Conditions / notes (blank) |
|---|---|---|---|---|
| OTP digit count — 1 |  |  |  |  |
| Development simulation boundary — 2 |  |  |  |  |
| Production integration scope — 3 |  |  |  |  |
| Provider selection — 4 |  |  |  |  |
| Primary/fallback per channel — 5 |  |  |  |  |
| Channel selection UX — 6 |  |  |  |  |
| Account/source OTP limits — 7 |  |  |  |  |
| Recovery when both channels are unavailable — 8 |  |  |  |  |
| Registration completion / verification wording — 9 |  |  |  |  |
| Privacy, consent, retention, notifications — 10 |  |  |  |  |
| Technical design dependencies / scope — 11 |  |  |  |  |

## 12. Final status and next action

**Review status:** OWNER REVIEW PREPARATION ONLY — decisions in §4 remain pending wherever classified as unresolved.  
**TD-08:** Owner-approved conceptual policy remains in force; implementation gate **BLOCKED**.  
**TD-09:** Owner-approved conceptual policy remains in force; implementation gate **BLOCKED**.  
**Phase 7D:** NOT STARTED — NOT AUTHORIZED.

**Next action:** Owner reviews this decision package, records explicit decisions in the blank template where needed, and assigns specialist reviews. Reassess applicable dependencies and readiness afterward. Do not begin implementation based on recommendations or this document.

## 13. Evidence reviewed

- `PHASE_7C_REVIEW_DECISION_RESOLUTION_REPORT.md` — Revision 9, §12.6, Owner Decision Record TD-08/TD-09 and implementation-gate limits.
- `PHASE_7C_FORMAL_ADMINISTRATIVE_CLOSURE.md` and `PHASE_7C_FORMAL_CLOSURE_VERIFICATION_REPORT.md` — administrative closure is CLOSED and verification PASS; implementation remains blocked and Phase 7D is not authorized.
- `PHASE_7D_READINESS_REASSESSMENT_AFTER_7C_CLOSURE.md` — Phase 7D scope, prerequisite/gate status, and readiness result; implementation readiness NOT READY.
- `PHASE_7D_01_IDENTITY_OTP_DECISION_PACKAGE.md` — residual TD-08 questions and technical recommendations, subordinate to Revision 9.
- `TECHNICAL_PLAN.md` — technical recommendation context only.
- `PHASE_7B_BACKEND_FOUNDATION_REPORT.md` — Phase 7B non-persistent foundation and remaining blockers; historical runtime report, not implementation authorization.

This document records no new Owner decision and makes no change to implementation gates.
