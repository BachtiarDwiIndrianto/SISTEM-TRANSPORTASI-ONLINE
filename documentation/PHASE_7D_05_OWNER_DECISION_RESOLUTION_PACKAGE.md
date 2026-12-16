# Phase 7D-05 — Owner Decision Resolution Package

**Project:** OJEK ONLINE  
**Prepared:** 14 December 2026  
**Mode:** Read-only decision documentation  
**Phase 7D:** NOT STARTED — NOT AUTHORIZED  
**TD-08 / TD-09 implementation:** BLOCKED  
**Owner decisions in this package:** PENDING; no approval is recorded here

## 1. Executive summary

This package presents five decision records arising from the Phase 7D-04 scaffold reconciliation audit. It separates confirmed Owner policy from observed code behavior, proposed options, recommendations, technical prerequisites, and implementation gates. Every Owner decision field remains **PENDING**.

The main issues for Owner review are: whether the existing authentication artifacts may remain unchanged as gated, non-production scaffolding; how first-time phone/email verification can work under the verified-destination OTP rule; whether fixed-code Customer/Driver demo behavior may remain strictly local; and what status JWT/authorization middleware may have while the relevant gates remain open. The fifth record lists prerequisite alignment work for a future separately authorized phase.

No finding establishes that a live service or provider was activated, and no unauthorized conduct is concluded. However, some backend middleware is executable if invoked, auth routes are mounted but gated, and source validation/demo values do not match all approved policy values. Owner disposition is needed before further authentication work. This package does not authorize code changes or implementation.

## 2. Authority hierarchy

1. **Phase 7C Revision 9 Owner Decision Record** — controlling source for approved conceptual policy and open gates.
2. **Phase 7C Formal Administrative Closure and Verification Report** — confirms administrative CLOSED/PASS, while implementation remains blocked.
3. **Phase 7D Readiness Reassessment After 7C Closure** — confirms Phase 7D is NOT STARTED — NOT AUTHORIZED and identifies gate dependencies.
4. **Phase 7D-01 Identity & OTP Decision Package** — decision analysis supporting Owner review; recommendations are not approvals.
5. **Phase 7D-02 Owner Decision Review** — options/tradeoffs for outstanding decisions; fields remain for Owner.
6. **Phase 7D-03 Identity & OTP Technical Design Blueprint** — non-executing design and the initial-verification ambiguity; not implementation approval.
7. **Phase 7D-04 Authentication Scaffold Reconciliation Audit** — static evidence about pre-existing code/demo artifacts and policy mismatches; not proof of runtime activation or a violation.
8. **Phase 7B Backend Foundation Report** — historical statement of its non-persistent scope and blockers; it does not establish provenance of every currently untracked file.

If any supporting record conflicts with Revision 9, retain Revision 9 and raise the conflict for Owner review. A code artifact, test, route, recommendation, or phase label cannot approve a gate.

## 3. Phase 7D-04 evidence summary

- At the audit baseline, Git status had 425 entries: 36 modified tracked paths and 389 untracked paths; no staged entries were shown. The auth-related files reviewed were untracked.
- Phase 7D-04 found gated auth routes, functional JWT verification and authorization utilities, executable tests, a fail-closed OTP stub, a fail-closed database client, and local demo-auth flows.
- The auth router is mounted by `app.js`; successful validation for feature routes reaches a gated 501 handler. The `/auth/sessions/current` route invokes authentication before its gated feature handler.
- The bearer middleware can verify a JWT if an access secret is supplied; its default session-revocation callback returns `false`. Role, Manager read-only, Driver and default-deny middleware contain executable behavior. The app/server entrypoint can listen if invoked. No server or test was run for the audit.
- Registration validation accepts phone **or** email, unlike Revision 9’s public-registration requirement for both. OTP validation accepts 4–8 digits although digit count remains TBD.
- OTP provider and DB adapters are explicit fail-closed stubs. No external delivery, database connection, persistence, or migration was exercised.
- Customer/Driver demo flows show a fixed local OTP; Customer demo metadata reports a 30-second cooldown. Their UI/repository labels the flow local/demo and indicates no SMS/WhatsApp/backend delivery. These values are not Owner-approved production policy.
- Phase 7D-04 records that the backend auth files were already present before the 7D-03 document edit. The files’ exact creation date/author is not established by Git history because they are untracked. The available pre-edit worktree record showed the front-end demo files too, but their individual provenance is likewise unknown.
- No source file was modified by Phase 7D-04; its reported SHA-256 verification matched for the examined set.

## 4. Decision records

### D-01 — Authentication scaffold provenance and disposition

**Current authoritative policy:** Revision 9 approves conceptual identity/authentication policy but leaves TD-08/09 implementation blocked. Phase 7B is reported as a non-persistent foundation with auth and later implementation blocked. Phase 7D is not authorized.

**Evidence presented:**

| Artifact | Static evidence | Limitation / concern |
|---|---|---|
| `BackEnd/src/modules/auth/auth.routes.js` | Defines registration, OTP, session, refresh, reset routes; registered in `app.js`; feature handlers return gated 501 after validation. | Registration validator permits phone or email rather than requiring both; OTP validator permits 4–8 digits. Current-session route runs JWT auth middleware before its gated handler. |
| `BackEnd/src/middlewares/authenticate.js` | Verifies bearer JWT, claims, role/client mapping, account status, and session ID when configured. | Default revocation callback always returns false; no persistent session store shown. Executable auth behavior exists if invoked with a configured secret. |
| `BackEnd/src/middlewares/authorize.js` | Implements role/client checks, Manager GET/HEAD restriction, Driver approval guard, and default-deny permission check. | Functional authorization code exists; role/provisioning and granular permission decisions remain open. |
| `BackEnd/src/utils/jwt.js` | Provides token signing and verification helpers; verification is used by middleware. | No token issuance endpoint was found in the inspected auth router; helper presence is not token architecture approval. |
| `BackEnd/src/app.js`, `server.js` | `app.js` mounts the auth router and protected routers; server entrypoint calls `listen()` if invoked. | Static launch path exists, but this audit did not establish that a server is running. |
| `BackEnd/src/tests/authAndRbac.test.js` | Test source creates an app/local HTTP server and synthetic JWTs to exercise gating, JWT checks, role/client separation and read-only/default-deny guards. | Executable tests are behavior tests, not prose-only specifications. They were not run in 7D-04. |
| `BackEnd/src/tests/securityReview.test.js` | Test source covers JWT helper/security behavior and related controls. | No OTP challenge delivery test was identified in inspected test titles; tests were not run. |

**Question to Owner:** May these artifacts remain unchanged strictly as gated, non-production scaffolding pending separate authorization, with the mismatches and executable JWT/RBAC behavior documented as unresolved? The Owner may instead request a separate disposition or provenance investigation. No creation phase or author is assumed.

**Options and consequences:**

| Option | Consequences |
|---|---|
| A. Permit unchanged gated scaffolding pending future authorization | Avoids changing the existing worktree and preserves fail-closed handlers. Requires clear boundaries: no server/test execution, no production use, no provider/database activation, and future reconciliation of validator/middleware behavior before implementation. Does not approve the JWT/session design. |
| B. Require a separate technical/provenance review before deciding disposition | Gives Owner evidence about when/why each file appeared and which behavior is intended. Extends preparation; no files change during that review. Untracked files may lack complete Git provenance. |
| C. Defer disposition | Keeps current status and artifacts untouched while implementation remains blocked. Provenance and permitted future use remain unresolved. |

**Recommendation (not approval):** If the Owner chooses to retain them, record that permission narrowly as “unchanged, gated, non-production scaffolding only,” and require reconciliation before activation. Do not infer this package has obtained that permission.

**Owner decision:** **PENDING** — choose option/conditions: ____________________  
**Approver/date/notes:** **PENDING**

### D-02 — Initial identifier verification

**Confirmed Owner policy (Revision 9):** Public Customer/Driver registration requires phone and email; registration completes once either is verified; the other remains unverified. Login and OTP delivery are restricted to verified, available identifiers. The record does not explicitly describe bootstrap delivery to an identifier before its first verification. Phase 7D-03 flags this as an open policy clarification.

| Option | Proposed rule (not selected) | Registration and identifier-state consequence | Login / OTP consequence | Rate-limit and TD-08 consequence |
|---|---|---|---|---|
| **A. Purpose-limited registration verification challenge** | Explicitly permit a separate challenge to the candidate phone/email only to prove control of that identifier. It remains unverified and unusable for login until proof succeeds. | Provides a bootstrap path; registration can complete after one identifier is proven, with the other still unverified. Purpose and status must be explicit. | Authentication/recovery OTP continues to use only verified destinations. Registration-proof OTP is a narrowly defined exception only if Owner approves it. | Owner must define whether approved per-identity 5/hour and 10/24h limits apply to proof challenges and how account/source controls apply. TD-08 remains blocked pending decision and technical/security design. |
| **B. Verified-channel-only OTP delivery** | Send OTP only through an already verified contact channel for every purpose. | A new account with no verified channel has no bootstrap route; registration may be unable to complete unless another already verified channel exists. | Strictly preserves verified-destination rule; no message goes to an unverified candidate. | Owner must acknowledge registration limitation or define another permitted path. No exception or alternative may be inferred. TD-08 remains blocked. |
| **C. Separate proof method** | Use a different identity-proof process for first-time phone/email verification. | Could establish verified status without sending OTP to an unverified destination, but registration completion criteria and proof equivalence must be defined. | OTP delivery remains only to verified destinations under the strict reading. | Introduces new product, privacy, security, operational and possible cost decisions; Owner approval and specialist review required. TD-08 remains blocked. |

**Questions for Owner:** Does “verified destination” apply to all OTP purposes, or may a purpose-specific initial identifier-proof challenge be sent to the candidate destination? If Option C is preferred, what proof method establishes the identifier’s verified state? How do resend and identity/account/source limits apply?

**Recommendation (not approval):** Resolve the bootstrap rule explicitly before specifying registration verification behavior. Keep each identifier unverified until its approved proof completes. Do not silently create an exception.

**Owner decision:** **PENDING** — select A, B, C, or another explicitly described policy: ____________________  
**Approver/date/notes:** **PENDING**

### D-03 — Local demo OTP scope

**Observed behavior:** Customer demo repository returns a fixed local OTP value, models six digits, and reports a 30-second resend cooldown. Driver demo controller also verifies a fixed local code. The UI describes these as DEMO/local and says no SMS/WhatsApp message is sent; Customer repository describes no SMS/WhatsApp/API calls. This is local demo behavior, not evidence of backend OTP delivery.

**Policy boundary:** Revision 9 leaves production OTP digit count undecided and approves a 60-second resend cooldown. Local demo fixtures must not be used as a policy source or treated as an external delivery test.

| Option | Consequences |
|---|---|
| A. Permit existing behavior strictly for local demo | Preserves existing demonstration flow. Requires durable labeling as demo, isolation from production config/data, and no reuse of the demo code/cooldown as production acceptance criteria. |
| B. Defer/disable demo OTP use pending separate review | Avoids confusion with approved production policy, but changes or suspends prior demo behavior and would require a separately authorized task. |
| C. Permit local demo with separately approved demo-only parameters | Makes demo boundary explicit but requires a distinct decision; still does not settle production digit count or resend policy. |

**Question to Owner:** May the current fixed-code behavior remain strictly local demo behavior, clearly separated from production policy? No demo code is modified here.

**Recommendation (not approval):** If retained, label and isolate it as demo-only; do not allow demo values to imply production digit count, 30-second resend, or live authentication.

**Owner decision:** **PENDING** — choose option/conditions: ____________________  
**Approver/date/notes:** **PENDING**

### D-04 — JWT and authorization scaffold boundary

**Observed behavior:** JWT middleware verifies signed bearer tokens when an access secret is configured; its default session-revocation callback returns false. The app mounts routes using this middleware. Authorization helpers perform role/client checks, require Manager GET/HEAD for read-only access, require Driver approval for certain operations, and deny permissions absent an approved permission set. Tests contain code that creates a local server and synthetic tokens to exercise this behavior. None of these tests were run for this review.

These artifacts do not approve a token/session architecture, revocation store, role/provisioning model, granular permission matrix, or MFA. A default “not revoked” callback is not evidence of approved persistent session behavior.

| Option | Consequences |
|---|---|
| A. Permit unchanged middleware only in gated, non-production contexts | Preserves defensive guards; requires no production secrets/server activation and no inference that token/session behavior is approved. Default revocation behavior remains a known limitation. |
| B. Permit only a narrower subset after specialist review | Allows Owner to distinguish generic security guards from auth/session behavior. Requires technical scope review before future use; this package does not define which helpers are approved. |
| C. Defer use of all JWT/RBAC scaffolding until gates close | Keeps authorization behavior out of Phase 7D work until TD-08/09/10/26/29 decisions and designs are ready; may affect existing demo/foundation behavior and needs explicit handling. |

**Question to Owner:** What status is permitted for JWT verification, default revocation behavior, Manager restriction, Driver guard, and default-deny authorization while TD-08, TD-09, TD-10, TD-26 and TD-29 remain unresolved/blocked? The decision should identify scope and conditions without approving token/session architecture or granular permissions by implication.

**Recommendation (not approval):** Do not treat the middleware as authorization to activate authentication. Require separate Security/Backend review and explicit gate decisions before any production or persistence-backed use.

**Owner decision:** **PENDING** — choose option/conditions and artifact scope: ____________________  
**Approver/date/notes:** **PENDING**

### D-05 — Future correction prerequisites

These are future alignment requirements, not present authorization to edit code or a request to change the gates now.

| Required before any future relevant implementation | Reason / dependency | Status |
|---|---|---|
| Registration contract represents both phone and email | Revision 9 requires both for public registration; current backend validator allows either. | PENDING future authorized correction; TD-08 |
| Initial identifier verification has an explicit policy | Bootstrap ambiguity among D-02 options. | PENDING OWNER DECISION; TD-08 |
| OTP digit count remains unset until explicitly approved | Revision 9 has no digit count; route’s 4–8 range is not approval. | PENDING OWNER DECISION; TD-08 |
| Production resend policy does not inherit 30-second demo cooldown | Revision 9 approves 60 seconds; local demo reports 30 seconds. | Approved production policy preserved; demo scope decision pending; TD-08 |
| OTP controls distinguish identity, account, and source | Identity limits are 5/hour and 10/24h; account/source controls are separately unresolved. | PENDING policy/design; TD-08 |
| Session revocation does not rely on an unapproved in-memory default | Default callback returns false; no persistent revocation design was established. | PENDING technical/security design; TD-09, TD-16/17, TD-19 as applicable |

**Owner decision:** **PENDING** — confirm this prerequisite list as required for a future authorized implementation or record amendments: ____________________  
**Approver/date/notes:** **PENDING**

## 5. Specialist reviews required

| Specialist | Review scope | Output needed before relevant approval |
|---|---|---|
| Security | JWT verification/issuance boundary, session revocation, OTP bootstrap abuse cases, digit/rate policy, default-deny behavior, secret handling, demo-code exposure | Threat review and explicit technical findings; no policy values assumed. |
| Backend / Architecture | Route mount/gating, registration validation contract, challenge purpose/state, in-memory vs persistent behavior, session/revocation integration | Static design assessment and correction proposal; no implementation in this task. |
| Product / UX | Registration completion, separate phone/email verification display, OTP purpose/channel choice, demo labeling | Approved user-facing policy/wording and flow requirements. |
| Privacy / Legal / Compliance | Phone/email proof, external channel consent, identity recovery and notification data | Applicable obligations and approval dependencies, especially TD-18/19/28. |
| Operations / Infrastructure | Server launch controls, JWT secret custody, deployment boundaries, provider activation controls, environment confirmation | Operational boundary evidence; TD17-01 remains pending until formally confirmed. |
| Owner / authorized gate process | D-01 through D-05 policy/scope decisions and gate disposition | Explicit recorded decisions. Recommendations are not approvals. |

## 6. Gate impact matrix

| Gate | Current status from authoritative records | Impact of D-01–D-05 |
|---|---|---|
| TD-08 | Conceptual identity/OTP policy approved; implementation gate **BLOCKED** | D-02 bootstrap rule, D-03 demo scope, registration contract and digit policy are unresolved. No decision package item opens TD-08. |
| TD-09 | Conceptual password/session policy approved; implementation gate **BLOCKED** | D-04 token/session/revocation status remains open; no token architecture is approved. |
| TD-10 | Open/TBD | Role authority and Admin/Manager boundaries cannot be inferred from middleware. |
| TD-16 | Physical schema/DDL **BLOCKED** | No persistence/schema is authorized by scaffold disposition or this package. |
| TD-17 | Partial approvals only; full DB/migration gate **BLOCKED**; TD17-01 **PENDING — ENVIRONMENT CONFIRMATION REQUIRED** | No database activation or migration. TD17-02–08 approvals do not substitute for TD-16 or TD17-01. |
| TD-19 | TBD | Retention/purge for identity, OTP, session and audit data remains open. |
| TD-26 | Open/TBD | Role model and provisioning remain open. |
| TD-29 | TBD | Granular permissions and access to sensitive auth/recovery data remain open. |
| Phase 7D authorization | NOT GRANTED | A separate readiness review and explicit Owner authorization remain required. |

Gate statuses are preserved. They are not changed by a decision to retain a gated artifact or by any recommendation in this package.

## 7. Dependency-ordered next steps

1. Owner records dispositions for D-01 through D-04, or explicitly defers any item. Do not infer decisions from silence.
2. Owner clarifies D-02 initial identifier verification and records whether any candidate-destination proof challenge is permitted and how its purpose is distinguished.
3. Security/Backend review the scaffold’s actual executable boundaries and the D-01/D-04 questions; Product reviews registration and demo boundaries.
4. Resolve applicable policy dependencies: TD-08/09 residual decisions; TD-10/26 role/provisioning; TD-29 permissions; TD-19 retention; TD-18/28 only where relevant.
5. Prepare a future correction proposal for D-05 items, but make no source changes until a separately authorized task and applicable gates permit it.
6. Complete TD-16 physical schema decision and TD-17 full gate independently, including TD17-01 environment confirmation, before persistence-related implementation.
7. Reassess readiness for the explicitly approved scope and obtain separate written Owner authorization before Phase 7D implementation.

This is a proposed decision order, not an amendment to the project gate sequence.

## 8. Decisions that must not be inferred

- No D-01 through D-05 Owner decision is approved by this package.
- Existing untracked files do not prove who created them, when they were created, or that their behavior is authorized.
- Gated route responses do not mean the route scaffolding itself is approved for production use.
- JWT verification code does not approve token issuance, token lifetime, session storage, revocation, or production authentication.
- Manager read-only/default-deny code does not approve the granular permission matrix, role provisioning, or MFA.
- Local fixed OTP values do not approve OTP digit count, production resend interval, real delivery, or use of real personal data.
- A phone-only or email-only validator does not supersede the Owner requirement that both be supplied for public registration.
- No initial-verification exception, alternate proof method, provider, cryptographic parameter, database schema, DDL, migration, or runtime behavior is approved here.
- Phase 7C administrative closure and prior conceptual approvals do not authorize Phase 7D implementation.

## 9. Owner decision record template

All fields remain pending and blank for the Owner. Do not treat a recommendation as a selected option.

| ID | Owner decision / selected option | Conditions or scope | Approver | Date | Status |
|---|---|---|---|---|---|
| D-01 Scaffold provenance/disposition |  |  |  |  | **PENDING** |
| D-02 Initial identifier verification |  |  |  |  | **PENDING** |
| D-03 Local demo OTP scope |  |  |  |  | **PENDING** |
| D-04 JWT/authorization scaffold boundary |  |  |  |  | **PENDING** |
| D-05 Future correction prerequisites |  |  |  |  | **PENDING** |

## 10. Final status and next action

**Package status: READY FOR OWNER REVIEW — DECISIONS PENDING.** This means the five records and evidence are prepared for review; it does not mean the scaffold is approved, any gate is open, or implementation may begin.

**Phase 7D remains NOT STARTED — NOT AUTHORIZED. TD-08 and TD-09 implementation gates remain BLOCKED.**

Next action: Owner reviews each decision record, records explicit choices or deferrals, and assigns the listed specialist reviews. Stop after review preparation; do not modify artifacts or begin Phase 7D implementation without separate authorization.

## 11. Worktree and hash verification

Before document creation, `git status --short --untracked-files=all` contained **426 entries**. The requested target did not exist. The worktree already had 36 modified tracked paths and 390 untracked paths; the relevant backend/frontend source files and decision documents were already untracked, and no staged entries were present in the captured status.

SHA-256 was recorded before and after creation for **19 relevant source and decision files**: Revision 9, Phase 7C closure/verification, readiness reassessment, Phase 7D-01 through 7D-04, Phase 7B report, PRD, and the named backend/frontend auth artifacts. All 19 hashes matched. Key artifact baseline/final hashes:

| File | SHA-256 (before = after) |
|---|---|
| `documentation/PHASE_7C_REVIEW_DECISION_RESOLUTION_REPORT.md` | `6CE87E045D9C512113A24B067B176C7A59EDA21DA70D690201AE2455A8099B82` |
| `documentation/PHASE_7D_04_AUTH_SCAFFOLD_RECONCILIATION_AUDIT.md` | `8E06EE971A040452423B87D82D1AA35418ACBC97E81BEF263B755B909B6F7A4D` |
| `BackEnd/src/modules/auth/auth.routes.js` | `66EA19DE4428713F3571B0ABB260A3B866D363D4BF5A1AA0ABE8E2778BB14088` |
| `BackEnd/src/middlewares/authenticate.js` | `D2EB90AA1A154723502AFFF178A7BCCD0375A8C8066F484A43FC89147541C58C` |
| `BackEnd/src/middlewares/authorize.js` | `DFDFA48A8E95DFCC7627B4F8DC10031369EA558CC9D1E72DC9C21F1768848139` |
| `BackEnd/src/utils/jwt.js` | `98ACAFD534F05E1C3D9B0A6BC16C672467831A16341911C3C9005FFAEB126FA6` |
| `BackEnd/src/app.js` | `30D01423603B2BD01EC9367C3C2758A0E7AD8C6E43BD44D766144A0F45E43F44` |
| `BackEnd/src/server.js` | `E78FC8005B6BBFB015F83543C84FB1FD03155F3A70D247CBC97D04F3DDB0DDAE` |
| `BackEnd/src/tests/authAndRbac.test.js` | `4C6B33C5A7B796B8C8A3CDBA80D3E9A1128AECC1B5D87C6556E2B9E735A5F994` |
| `BackEnd/src/tests/securityReview.test.js` | `821F200768C4B09666B7A0924F08B3FFB31892B5EB080FBE59C3626D639FABB3` |

After creation, Git status contained **427 entries**. Path/status comparison showed exactly one addition: `?? documentation/PHASE_7D_05_OWNER_DECISION_RESOLUTION_PACKAGE.md`. No existing source, test, configuration, dependency, package, database, schema, migration, or gate path changed. No staging, commit, reset, checkout, or clean operation was performed. No server, app, test, DB, migration, or provider was run.
