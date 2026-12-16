# Phase 7D-14 — CR-09 & CR-10 Evidence Gap Resolution Plan

**Project:** OJEK ONLINE  
**Phase:** 7D-14  
**Date:** 2026-12-14  
**Mode:** READ-ONLY INVESTIGATION + DOCUMENTATION  
**Evidence gap plan status:** COMPLETED  
**Canonical status:** CR-09 OPEN; CR-10 OPEN

## 1. Purpose and status boundary

This plan records the evidence still needed before any future decision to close CR-09 or CR-10, or to authorize authentication implementation. It does not close either finding, approve a new technical or security policy, validate a control, or authorize implementation.

The evidence status labels in this plan describe the material found during this read-only investigation. They do not change canonical finding status. CR-09 and CR-10 remain **NEEDS MORE EVIDENCE / UNASSESSED / OPEN**. Independent specialist validation remains **PENDING**. Technical implementation remains **NOT STARTED / NOT AUTHORIZED**. TD-08 and TD-09 remain **IMPLEMENTATION BLOCKED**.

No OTP value, credential, phone number, email address, name-like demo value, or other sensitive fixture value is reproduced here.

## 2. Baseline and investigation scope

### 2.1 Required baseline documents read

- `documentation/PHASE_7D_07D_CROSS_REVIEW_FINDINGS_RECONCILIATION.md`
- `documentation/PHASE_7D_09_BATCH_OWNER_SELF_REVIEW_EVIDENCE_ASSESSMENT.md`
- `documentation/PHASE_7D_10_OWNER_DECISION_REVIEW_PACKET.md`
- `documentation/PHASE_7D_12_CR09_CR10_COMBINED_EVIDENCE_INVESTIGATION.md`
- `documentation/PHASE_7D_12A_7D09_ARTIFACT_CROSS_REFERENCE_AUDIT.md`
- `documentation/PHASE_7D_13_OWNER_DECISION_RECORD.md`
- `documentation/PHASE_7D_13A_COMPLETION_VERIFICATION_REPORT.md`

All seven requested files were present and read. The earlier reports consistently preserve CR-09 and CR-10 as NEEDS MORE EVIDENCE / UNASSESSED / OPEN, and record no implementation authorization. Their static observations were rechecked against the source/configuration paths listed below where practical. Prior reports and planning documents were treated as evidence references, not proof of implementation or independent validation.

### 2.2 Additional decision and technical references

- `documentation/PHASE_7D_06_OWNER_DECISION_RECORD_AND_CONSISTENCY_AUDIT.md` for the recorded boundaries of D-01 through D-05.
- `documentation/PHASE_7D_03_IDENTITY_OTP_TECHNICAL_DESIGN_BLUEPRINT.md` and `documentation/TECHNICAL_PLAN.md` for conceptual and planned material, not completed security evidence.
- `documentation/PHASE_7D_07B_SECURITY_REVIEW_REPORT.md` and `documentation/PHASE_7D_07C_BACKEND_ARCHITECTURE_REVIEW_REPORT.md` for the specialist review findings already recorded.

### 2.3 Source and configuration paths inspected read-only

- Customer demo authentication: `FrontEnd/pelanggan/lib/features/auth/data/demo_auth_repository.dart`, `FrontEnd/pelanggan/lib/features/auth/models/demo_auth_models.dart`, `FrontEnd/pelanggan/lib/features/auth/presentation/login_otp_screen.dart`, and the customer session controller.
- Driver demo authentication and fixtures: `FrontEnd/driver/lib/features/auth/presentation/driver_auth_screens.dart`, `FrontEnd/driver/lib/features/driver/data/driver_demo_repository.dart`, and the driver app controller.
- Admin demo fixtures: `FrontEnd/Admin/src/demo/adminDemoFixtures.js` and its package/Vite build configuration.
- Manager environment/API boundary: `FrontEnd/Manager/src/config/env.js`, `FrontEnd/Manager/src/api/client.js`, and the Manager package/Vite configuration.
- Mobile build declarations: customer and driver `pubspec.yaml` and Android app Gradle files.
- Backend OTP/auth boundary: `BackEnd/src/integrations/otp/otpProvider.js`, `BackEnd/src/config/env.js`, `BackEnd/src/modules/auth/auth.routes.js`, `BackEnd/package.json`, and relevant utility paths.
- Documentation filename searches for dedicated threat-model, approved password-policy, and account-recovery artifacts.

The inspection was static. No build output was generated or examined. Common CI/release locations checked included `.github/workflows`, `.gitlab-ci.yml`, `codemagic.yaml`, `bitrise.yml`, and `fastlane`; no such workflow was found at those paths. This bounded search does not prove that no release process exists elsewhere.

## 3. Current evidence summary

### 3.1 CR-09 — demo provenance and build isolation

**Evidence found:**

- The customer demo authentication repository describes itself as local/demo-only and contains a fixed demo OTP plus default phone/name fields. The values are intentionally withheld here. The UI includes local-simulation and no-real-message statements, and exposes demo-oriented affordances.
- Driver authentication and driver fixture repositories use local demo flows and demo labels. These labels establish intent in source, not fixture provenance or release isolation.
- Admin fixture source labels the module as demo/sample data and includes synthetic-looking placeholders. Comments and placeholder patterns do not prove the origin of every value or establish an approved provenance record.
- Manager configuration defaults its environment label to demo, and its API client is explicitly disabled in demo mode. This is a source-level boundary, not evidence that a production artifact cannot include demo material.
- Backend OTP wiring is a fail-closed stub; backend environment parsing only permits the stub provider in the inspected source; authentication and password endpoints use gated handlers. This is static evidence for the inspected backend paths only.
- Admin and Manager use generic Vite build scripts. The inspected mobile manifests and Android Gradle files did not show a demo/production flavor declaration. No common CI/release workflow was found at the paths listed above.

**Evidence not found or not assessed:**

- No formal record traces demo authentication constants and fixtures to their creator, source, generation method, and non-real/synthetic origin.
- No private provenance confirmation establishes that all phone/name-like demo fields are synthetic and unrelated to real people or operational data.
- No complete, enforced demo-versus-production configuration and artifact separation was found in the inspected paths.
- No production artifact was built or examined. Its inclusion or exclusion of demo OTPs, default identities, credentials, fixtures, or demo-only configuration is therefore **NOT ASSESSED**.
- Source/UI labels and backend stubs do not establish that every shipped interface makes simulation status unmistakable or that no product surface implies an operational integration.

### 3.2 CR-10 — threat model, password security, and recovery

**Evidence found:**

- `TECHNICAL_PLAN.md` and the 7D design material refer to threat modeling and security work as planned or required. The filename search found no completed, reviewed threat-model artifact in the inspected documentation scope.
- Backend login and password-reset routes contain validators and gated handlers. The login route accepts an optional password field; reset confirmation validates a challenge identifier and new-password input. These are scaffolding observations, not verification or reset behavior.
- Static search of the inspected backend source found no password hashing or verification implementation and no password-hashing dependency. The audit utility’s sensitive-key redaction is a limited hygiene control, not password storage or verification evidence.
- Reset request/confirm routes exist as gated scaffolding. No recovery service/store or implemented purpose binding, expiry, one-time invalidation, attempt control, or reset delivery workflow was found in the inspected backend source.
- D-05 records that required security corrections are prerequisites to authentication implementation. D-01 preserves a gated, non-production scaffold; D-02 fixes registration identity-verification boundaries; D-03 permits local OTP simulation only and no real messages; D-04 preserves middleware/JWT boundaries without approving token/session implementation; D-05 leaves additional policy and technical detail unresolved.
- The recorded recovery principle requires additional identity checks and review/approval before recovery. The evidence standard, reviewer, separation of duties, escalation, and complete lost-channel process remain unresolved.

**Evidence not found or not assessed:**

- No completed threat model with reviewed assets, actors, trust boundaries, entry points, authentication/recovery flows, abuse cases, mitigations, and residual risks.
- No dedicated Owner-approved detailed password policy artifact covering the still-open policy details. Existing conceptual policy references do not establish a completed detailed decision.
- No approved hash mechanism/parameter design, implementation, stored-hash evidence, safe verification path, or recovery update evidence.
- No operational recovery workflow or evidence for purpose binding, expiry, one-time use, invalidation, attempt handling, or audit/privacy controls.
- No independent security specialist signoff for the threat model, password controls, or recovery design.

## 4. CR-09 gap register

Values in fixtures must be inspected only by an authorized reviewer in a private, controlled context. Reports and routine evidence packages must identify fields and files without copying the values.

### 4.1 Provenance of embedded demo authentication data

- **Evidence available:** Customer source contains fixed demo authentication fields; driver and Admin sources contain demo fixture data. Code comments and demo-oriented names indicate intended use only.
- **Evidence missing:** A traceable provenance record identifying who supplied or generated each fixture set, when it was created, its source, generation method, and whether any real-person or operational records were used. The existing labels are not a provenance attestation.
- **Locations to inspect:** Customer `demo_auth_repository.dart`; driver authentication and demo repositories; Admin `adminDemoFixtures.js`; any fixture-generation source, owner record, or data-handling record later supplied.
- **Read-only check:** Inventory fixture fields and their import/use paths without printing values. Privately compare the source/generation record with the fixture set; record conclusions and scope, not the values.
- **Acceptance criteria:** Every authentication/demo fixture set has a traceable source and generation method; an accountable data owner confirms that values are synthetic and not copied from personal or operational records; exceptions are documented and removed only through separately authorized work. The evidence record contains no raw values.
- **Risk if unresolved:** A phone/name-like demo field could identify or derive from a real person, creating privacy, trust, and compliance risk.

### 4.2 Proof that demo data is synthetic and non-operational

- **Evidence available:** Admin fixtures include synthetic/demo labels and placeholder patterns. Customer/Driver sources identify local demo behavior. Prior 7D-12 evidence deliberately withheld personal-data-like values and did not classify them as synthetic.
- **Evidence missing:** Private confirmation covering all demo authentication data, default identities, and fixtures, including evidence that no operational data was copied or transformed into the fixtures.
- **Locations to inspect:** The fixture paths listed in Section 2.3, the private provenance record, and the relevant fixture import graph. Any newly supplied supporting record must be independently checked for scope and authorship.
- **Read-only check:** Reconcile the provenance record’s inventory to each fixture source and consuming module. Perform privacy review privately; publish only field categories and pass/fail rationale.
- **Acceptance criteria:** The inventory is complete for the inspected applications; each value set is confirmed synthetic with a documented generation method; no real-person or operational source is used; any uncertainty is recorded as unresolved rather than assumed safe.
- **Risk if unresolved:** Synthetic-looking labels may mask real or copied data, and a false safety claim could cause exposure in demos or releases.

### 4.3 Demo/production configuration separation

- **Evidence available:** Manager defaults to a demo environment label and disables its API client in demo mode. Admin/Manager package scripts are generic Vite commands. Inspected customer/driver manifests and Android Gradle files showed no demo/production flavor declaration. Common CI/release paths checked were absent.
- **Evidence missing:** An explicit, enforced configuration model for each release target; separately controlled demo and production entry points/profiles; production-safe defaults; and release controls that prevent demo-only sources/configuration from being selected or bundled operationally. iOS/macOS release configuration and any deployment system outside the checked paths still require review.
- **Locations to inspect:** Admin and Manager package/Vite config and environment modules; customer/driver manifests, Android/iOS/macOS project schemes/configuration; root and application CI/release definitions; environment templates and ignore rules; application entry points and import graphs.
- **Read-only check:** Map build selectors, environment variables, entry points, fixture imports, API clients, and release workflows. Confirm which files and assets are reachable from each declared release profile; do not run a build.
- **Acceptance criteria:** Each release profile has an explicit, reviewable mode; production cannot silently fall back to demo configuration; demo-only code/data/config has an enforced exclusion or an explicitly accepted safe boundary; secrets are injected through approved release configuration rather than embedded in source; and the responsible release control owner documents the separation.
- **Risk if unresolved:** A generic release build may carry demo identities or simulation behavior into an operational product, or may use an unsafe default environment.

### 4.4 Production artifact exclusion of demo data and credentials

- **Evidence available:** No artifact was produced or inspected in Phase 7D-14. The source-level demo labels and backend stub are not artifact evidence.
- **Evidence missing:** A release artifact inventory and read-only inspection proving production outputs do not contain demo OTP values, default identities, credentials/secrets, demo-only environment settings, or fixture bundles. No artifact result can be inferred from generic build scripts.
- **Locations to inspect:** Existing approved release artifacts and their manifests; source maps, bundled JavaScript/assets, mobile application resources, configuration bundles, and release metadata for each supported target.
- **Read-only check:** Inspect already-produced, authorized artifacts and compare them with the approved profile and fixture inventory. Do not produce a build as part of this plan. If no authorized artifact is available, record the check as NOT ASSESSED until a separately authorized release-evidence activity supplies one.
- **Acceptance criteria:** Every target artifact has a traceable profile/version and inventory; the inspection finds no demo OTP/default identity/credential or disallowed demo configuration in production outputs; exceptions are explicitly documented and approved; and the record states the exact artifact scope without exposing values.
- **Risk if unresolved:** A source-level separation claim may be false for the shipped binary or bundle, leaving demo secrets, identities, or simulation paths exposed.

### 4.5 Clear distinction between simulation and operational integration

- **Evidence available:** Customer UI/source labels local OTP simulation and states that real messages are not sent. Driver and Admin source use demo-oriented flows/labels. Manager API is disabled in demo mode. Backend OTP is a stub and gated auth handlers do not establish a working integration.
- **Evidence missing:** A complete surface-by-surface review of login, OTP, default identity, admin/manager views, and all release modes; evidence that no copy, control, or state implies real authentication, delivery, or operational data when it is simulated.
- **Locations to inspect:** Customer `login_otp_screen.dart` and demo repository; Driver auth screens and controller; Admin login/profile/monitoring surfaces and fixtures; Manager login/config/API boundary; routes and app entry points for each mode.
- **Read-only check:** Review labels, help text, demo affordances, data provenance notices, API wiring, and state transitions across source paths. Compare them with D-03’s local-only/no-real-message boundary.
- **Acceptance criteria:** Every simulated surface clearly identifies the mode as local demo; no UI or documentation claims a real OTP, live operational data, or provider integration; demo controls cannot be mistaken for production authentication; and the source path remains consistent with the declared mode.
- **Risk if unresolved:** A user, operator, or reviewer may rely on simulated identity or data as if it represented a real authenticated or operational state.

### 4.6 Backend OTP boundary

- **Evidence available:** The inspected backend uses a fail-closed OTP stub, restricts the provider setting to the stub, and gates authentication handlers. This is static source evidence, not a runtime or deployment guarantee.
- **Evidence missing:** Future configuration/release evidence that the stub-only boundary remains enforced in every deployed profile, plus review of any new provider wiring before it is introduced.
- **Locations to inspect:** `BackEnd/src/integrations/otp/otpProvider.js`, integration registration, `BackEnd/src/config/env.js`, auth routes, and any future provider/configuration changes.
- **Read-only check:** Trace provider construction and allowed configuration values through source and release configuration. Do not send OTPs or contact providers.
- **Acceptance criteria:** The inspected version has no active external provider path; each release profile’s provider selection is constrained and reviewed; and any later provider change has separate Owner authorization and Security/Backend review.
- **Risk if unresolved:** A demo flow could send real messages or be misrepresented as a production integration.

## 5. CR-10 gap register

This register identifies work needed to prepare evidence. It does not create a threat model, choose a password policy, or design a final recovery process.

### 5.1 Completed and reviewed authentication threat model

- **Current condition:** Planning documents refer to threat modeling; the inspected documentation search found no dedicated completed and reviewed threat-model artifact. Existing plans are not proof that the analysis was performed.
- **Missing artifact:** A versioned threat model and review record covering assets, actors, trust boundaries, entry points, registration/login/session/recovery flows, abuse cases, mitigations, and residual risks.
- **Owner decision:** Confirm scope and acceptance authority where the existing D-01–D-05 record does not settle them. Do not treat approval of the 7D-11 recommendation as threat-model approval.
- **Acceptance criteria:** The model is complete for the agreed scope, traces risks to the actual scaffold/design, identifies residual risks and open decisions, and records review disposition.
- **Specialist validation:** Independent Security review is required; Backend/Architecture review checks that the model maps to actual trust boundaries and components.
- **Risk if unresolved:** The team cannot show that authentication and recovery threats were systematically identified before any implementation decision.

### 5.2 Detailed password policy decision

- **Current condition:** Conceptual policy and security prerequisites are referenced in Revision 9/7D materials, but the inspected evidence did not establish a dedicated Owner-approved detailed policy for the remaining password controls. No specific policy values are set by this plan.
- **Missing artifact:** A decision record for the policy details still open, including password acceptance/storage requirements and relevant history, lockout, and reset rules as applicable.
- **Owner decision:** The Owner must decide or explicitly leave TBD each product-policy item. A recommendation or technical proposal is not Owner approval.
- **Acceptance criteria:** The policy is explicit, versioned, traceable to the existing D-01–D-05 and Revision 9 boundaries, and contains no unresolved ambiguity represented as an approved value. TBD stays TBD until decided.
- **Specialist validation:** Security specialist reviews whether the proposed policy is adequate and internally consistent; Backend/Architecture reviews implementability without setting policy on the Owner’s behalf.
- **Risk if unresolved:** Implementers may invent requirements or apply inconsistent password controls.

### 5.3 Hash mechanism and parameter selection

- **Current condition:** No password hash/verify implementation or password-hashing dependency was found in the inspected backend source. No approved algorithm/parameter design was found.
- **Missing artifact:** A documented mechanism and parameter proposal, storage representation, migration/upgrade handling if applicable, and rationale based on current security review. This plan does not prescribe a library, algorithm, or parameter value.
- **Owner decision:** Approve any policy-level storage or compatibility decision that exceeds existing approvals. Do not infer approval from a specialist recommendation.
- **Acceptance criteria:** A qualified specialist validates the mechanism and parameters; the design covers storage, verification, upgrade/rehash, and error handling; the implementation evidence later matches the approved design.
- **Specialist validation:** Independent Security review and Backend/Architecture review are required before any separate implementation authorization.
- **Risk if unresolved:** Passwords could be stored or processed with a weak or inconsistent mechanism, or an implementation could diverge from a policy that was never approved.

### 5.4 Safe password verification behavior

- **Current condition:** Login is a gated validator scaffold with no password verifier or storage evidence. A redaction denylist is not verification behavior.
- **Missing artifact:** Approved design and, only after separate authorization, implementation evidence for credential lookup, hash verification, failure handling, and non-disclosure behavior.
- **Owner decision:** Confirm any user-visible policy or account-handling choices not already decided; do not authorize implementation through this plan.
- **Acceptance criteria:** The eventual evidence demonstrates verification against the approved stored representation, safe failure behavior, and no credential disclosure; specialist review and authorized test evidence are linked to CR-10.
- **Specialist validation:** Security specialist reviews the verifier and failure behavior; Backend/Architecture validates control flow and data handling.
- **Risk if unresolved:** Login may accept invalid credentials, disclose account/credential information, or be implemented inconsistently with the approved policy.

### 5.5 Account and password recovery design

- **Current condition:** Reset request/confirm routes are validator-only and gated. D-05 preserves identity checking and review/approval before recovery, while the evidence standard, reviewer, separation of duties, escalation, and lost-channel procedure remain open.
- **Missing artifact:** An Owner-approved recovery workflow describing the proof of identity, authority to approve, evidence handling, reviewer separation, escalation, privacy, audit, and both-channel-loss process.
- **Owner decision:** Decide the evidence standard, responsible authority, reviewer/separation model, escalation path, and unresolved privacy/process details. Do not derive them from the 7D-11 recommendation approval.
- **Acceptance criteria:** The workflow is complete, operationally accountable, privacy-reviewed, and traceable to D-05 and the existing recovery principle; unresolved choices remain visibly TBD.
- **Specialist validation:** Security, Backend/Architecture, and privacy/legal review the workflow within their respective scope.
- **Risk if unresolved:** Account recovery could be abused to take over accounts or could deny legitimate users access without a safe escalation path.

### 5.6 Recovery challenge controls

- **Current condition:** Reset endpoints validate inputs but no recovery service/store or purpose/expiry/one-time/invalidation/attempt implementation was found. A `challengeId` field alone is not proof of a secure challenge lifecycle.
- **Missing artifact:** A design linking a challenge exclusively to recovery purpose and the verified identity/account; approved expiry and attempt policy; one-time use with concurrency-safe invalidation; resend/old-challenge invalidation; audit and privacy controls; and later authorized implementation evidence.
- **Owner decision:** Approve product thresholds and recovery authority/evidence rules where not already fixed. No new retry, duration, or lockout numbers may be inferred or invented.
- **Acceptance criteria:** Each control is specified and traceable; recovery challenges cannot be replayed or reused for another purpose; invalidation behavior and failure cases are documented; any policy value remains TBD until explicit approval.
- **Specialist validation:** Independent Security and Backend/Architecture specialists validate the proposed lifecycle and concurrency properties before implementation authorization.
- **Risk if unresolved:** A reset token could be replayed, used outside its purpose, remain valid too long, or be abused through unbounded attempts.

### 5.7 Consistency with D-01 through D-05 and TD-08/TD-09

- **Current condition:** The decision record confirms: D-01 keeps the scaffold gated/non-production; D-02 separates registration proof from login OTP and fixes the required identity-state boundary; D-03 confines simulation to local demo with no real messages; D-04 does not approve token/session implementation; D-05 makes security corrections prerequisites. TD-08 and TD-09 remain implementation blocked.
- **Missing artifact:** A traceability review mapping the eventual threat model, password policy, hash design, and recovery flow to each applicable D decision and gate constraint, including explicitly unresolved details.
- **Owner decision:** Resolve only those product-policy choices that the existing records leave open. Do not change D-01..D-05, TD-08/TD-09, or any TBD value by implication.
- **Acceptance criteria:** A reviewer can trace each design decision to an existing approved boundary or an explicit new Owner decision; no design treats local demo OTP as production, changes registration identity semantics, assumes unapproved tokens/sessions, or opens a gate.
- **Specialist validation:** Security and Backend/Architecture review the traceability before any implementation request. Owner confirms policy decisions separately.
- **Risk if unresolved:** A technically complete proposal could still violate the Owner’s approved product boundaries or bypass blocked gates.

### 5.8 Independent specialist validation record

- **Current condition:** 7D-13 records independent specialist validation as PENDING. The 7D-11 recommendation approval is an Owner decision record, not a technical inspection or security signoff.
- **Missing artifact:** A real independent review record identifying actual reviewer(s), scope, evidence examined, findings, limitations, and disposition. No reviewer identity or signature is supplied or fabricated here.
- **Owner decision:** Select/authorize the appropriate independent reviewer and review scope through the applicable process.
- **Acceptance criteria:** The reviewer is independent for the scope, has relevant expertise, examines the completed artifacts and later implementation evidence if authorized, records limitations, and provides a traceable conclusion.
- **Specialist validation:** This row is the specialist validation gate itself; Security and Backend/Architecture input is required, with privacy/legal participation for data provenance and recovery privacy as applicable.
- **Risk if unresolved:** No independent assurance exists to support a readiness or closure claim.

## 6. Evidence matrix

The **Status** column describes evidence maturity in this investigation only. It does not change canonical CR status.

| ID | Finding | Evidence Gap | Existing Evidence | Required Evidence | Verification Method | Acceptance Criteria | Dependency | Status |
|---|---|---|---|---|---|---|---|---|
| CR09-01 | CR-09 | Demo authentication/fixture provenance | Customer fixed demo fields; Driver/Admin demo fixtures and comments | Traceable origin, source, generator, and accountable provenance record | Private read-only comparison of record to fixture inventory; no values in report | Every set is traceable; uncertainty is explicit; no raw values disclosed | Data-owner/provenance record | NOT FOUND |
| CR09-02 | CR-09 | Proof all demo data is synthetic/non-operational | Synthetic labels and placeholder patterns in Admin/other source | Private confirmation for all auth/demo identities and fixtures | Reconcile complete fixture inventory with private provenance/privacy review | Every included value set confirmed generated and not sourced from real people or operations | CR09-01 | NOT FOUND |
| CR09-03 | CR-09 | Demo/production config and build separation | Manager defaults to demo and disables its API in demo; generic Vite scripts; no flavor declaration in inspected mobile manifests/Android Gradle | Explicit per-target profiles, production-safe defaults, enforced fixture/config separation, release control | Static review of all target configs, imports, entry points, and release definitions | No silent demo fallback in production; separation is enforced and documented | CR09-01/02; release owner evidence | NOT FOUND |
| CR09-04 | CR-09 | Exclusion from production artifacts | No production artifact inspected or generated | Inventory and inspection evidence for each authorized production artifact | Read-only inspection of existing approved artifacts; no build in this phase | No demo OTP/default identity/credential/demo-only configuration in production output; artifact scope traceable | CR09-03; authorized artifact available | NOT ASSESSED |
| CR09-05 | CR-09 | Simulation unmistakable across all surfaces | Customer local/no-message wording; Driver/Admin demo labels; Manager demo-disabled API | Surface-by-surface review of all modes and claims | Static review of UI text, flows, fixtures, API/provider wiring | Every simulation is clearly local demo; no operational auth/data/provider claim | CR09-01/03; D-03 | PARTIALLY VERIFIED |
| CR09-06 | CR-09 | OTP send boundary remains fail-closed | Backend OTP stub, stub-only config, gated auth routes in inspected source | Release-profile proof and future review of any provider change | Static trace of provider construction/config for every profile; no OTP send | No active external provider in inspected profile; later changes separately authorized/reviewed | CR09-03; TD-08 | VERIFIED (STATIC SOURCE SCOPE) |
| CR10-01 | CR-10 | Completed threat model | Planned references in technical documents; no dedicated completed artifact found in inspected docs | Versioned threat model and review disposition | Read artifact, trace scope to scaffold and trust boundaries | Required scope is covered; risks, mitigations, residuals, and open decisions recorded | Owner confirms scope; D-05 | NOT FOUND |
| CR10-02 | CR-10 | Detailed password policy | Conceptual references; no dedicated detailed Owner-approved policy found | Explicit decision on remaining password acceptance/storage/history/lockout/reset details | Check decision record and trace policy to existing approvals | Owner decision recorded; unresolved values remain TBD | Owner decision; existing Revision 9/D-05 boundary | NEEDS OWNER DECISION |
| CR10-03 | CR-10 | Hash mechanism and parameters | No implementation/dependency/design evidence found | Specialist-reviewed mechanism/parameter proposal and storage/upgrade design | Read design and compare with current approved policy | Design is validated and separately approved; no parameters inferred by this plan | CR10-02; Security + Backend/Architecture review | NEEDS OWNER DECISION |
| CR10-04 | CR-10 | Password storage/hash implementation | No hash/verify implementation found in inspected backend source | Later authorized implementation and evidence matching approved design | Static source/artifact review and separately authorized verification evidence | Stored representation and upgrade behavior match approved design; no plaintext storage | CR10-02/03; TD-08/09 gate release | NOT FOUND |
| CR10-05 | CR-10 | Safe password verification | Gated login validator only; no verifier found | Later authorized verifier behavior and failure-handling evidence | Review implementation and separately authorized security evidence | Verifies approved stored hash; safe failure and no credential disclosure | CR10-02/04; specialist review | NOT FOUND |
| CR10-06 | CR-10 | Owner-approved recovery workflow | Gated reset request/confirm validators; conceptual identity-check/review principle | Accountable recovery design including identity proof, authority, review separation, escalation, privacy, both-channel loss | Read approved workflow and decision record | All roles, proof, exceptions, audit, and escalation are explicit; unresolved items remain TBD | Owner decisions; D-05 | NEEDS OWNER DECISION |
| CR10-07 | CR-10 | Purpose, expiry, one-time use, invalidation, and attempt controls | `challengeId` validation only; no lifecycle service/store found | Approved lifecycle design and later authorized implementation evidence | Trace each property through design, source, and separately authorized evidence | Recovery-only purpose binding; approved expiry/attempt policy; one-time concurrency-safe use and invalidation | CR10-06; Owner policy decisions; TD-08/09 | NOT FOUND |
| CR10-08 | CR-10 | D-01..D-05 / TD-08/TD-09 consistency | Existing decision records preserve boundaries and gates | Traceability matrix for final design and review | Compare every proposed requirement with authoritative decisions/gates | No implied changes to decisions/TBDs; TD-08/09 remain blocked until separate authorization | CR10-01..07; Owner review | VERIFIED (CURRENT BOUNDARIES); FUTURE DESIGN NOT ASSESSED |
| CR10-09 | CR-10 | Independent Security/Backend validation | 7D-13 marks specialist validation PENDING | Independent review record for threat model, policy, hashing, and recovery | Review actual completed artifacts and record reviewer scope/disposition | Real qualified independent reviewers document evidence, limitations, and findings | CR10-01..08 | NEEDS SPECIALIST VALIDATION |

## 7. Priority and resolution order

| Order | Work | Why this order | Result required before proceeding |
|---:|---|---|---|
| 1 | Privately inventory demo authentication fields and obtain provenance/synthetic confirmation | Direct privacy uncertainty for CR-09; do not copy values into reports | Complete source inventory and provenance record, or explicit unresolved exceptions |
| 2 | Map demo entry points, configuration, imports, release definitions, and existing artifacts read-only | Determines where demo data can flow and what artifact evidence is needed | Per-target isolation map; unknown targets/artifacts stay NOT ASSESSED |
| 3 | Owner decisions on remaining password and recovery policy details | Specialists need a defined policy boundary; no values may be inferred | Decision record with each item approved or explicitly TBD |
| 4 | Prepare the threat model, password design proposal, recovery workflow, and D/gate traceability | Provides concrete material for technical and security review | Reviewable, versioned documents without implementation claims |
| 5 | Independent Security and Backend/Architecture validation; privacy review for CR-09 data | The risks span security controls, operational flows, and possible personal data | Independent review records, findings, and limitations |
| 6 | Separate Owner review of evidence and any future closure/authorization request | Only the Owner can decide disposition and authorize later work | Explicit status/authorization record; this plan grants none |

### 7.1 Read-only checks already performed or still possible without implementation

- Read the seven mandatory baseline documents and the additional decision/review references listed in Section 2.
- Inspected source/configuration paths listed in Section 2.3, including demo labels, local mock structure, Manager demo/API boundary, generic build scripts, mobile manifests/Android flavor declarations, backend OTP provider wiring, and gated auth/reset routes.
- Searched for dedicated threat-model/password-policy/recovery filenames and common CI/release workflow paths. Searches are bounded to this repository and inspected paths; they do not prove absence outside that scope.
- A later reviewer can inspect supplied provenance records, all release configurations, existing authorized artifacts, and source import paths without starting services or building an artifact.

### 7.2 Documents to prepare

1. Demo fixture inventory and provenance/synthetic-data attestation, reviewed privately.
2. Demo-versus-production profile and release-isolation specification, including an artifact inspection checklist.
3. Threat-model document and review record, scoped and reviewed rather than assumed from planning references.
4. Owner decision record for remaining detailed password policy and recovery-process choices.
5. Password storage/verification design proposal and recovery workflow/control design.
6. Traceability matrix mapping the above to D-01 through D-05, Revision 9, and TD-08/TD-09.

### 7.3 Decisions reserved to the Owner

- Confirm or resolve demo data provenance through the responsible data owner; labels alone do not establish this.
- Decide remaining detailed password and recovery policy questions, including any thresholds or authority choices not already approved.
- Approve policy proposals separately from technical recommendations and separately from any future implementation authorization.
- Keep all unresolved values TBD. This plan does not change D-01 through D-05, any TD status, or any Owner decision.

### 7.4 Independent specialist work

- Security specialist: threat-model review, password mechanism and verifier assessment, recovery challenge/control review, and abuse-case analysis.
- Backend/Architecture specialist: trust-boundary, persistence, lifecycle, concurrency, fail-closed, and design-to-source traceability review.
- Privacy/security review for private demo provenance and release-artifact data exposure; legal/privacy participation as required by the project’s process.
- Reviewers must be real and independent for their scope. No identity, credential, signature, or approval is created by this plan.

### 7.5 Implementation remains blocked

No source/configuration change, dependency, API/database/schema/migration change, authentication activation, OTP delivery, test/build, deployment, or external integration is authorized by this phase. Technical implementation remains **NOT STARTED / NOT AUTHORIZED**; TD-08 and TD-09 remain **IMPLEMENTATION BLOCKED**. Any future implementation requires its own explicit authorization after the required evidence and review.

## 8. Final status

- Evidence gap plan: **COMPLETED**.
- CR-09: **NEEDS MORE EVIDENCE / UNASSESSED / OPEN**; canonical status **OPEN**.
- CR-10: **NEEDS MORE EVIDENCE / UNASSESSED / OPEN**; canonical status **OPEN**.
- Independent specialist validation: **PENDING**.
- Technical implementation: **NOT STARTED / NOT AUTHORIZED**.

**PHASE 7D-14 EVIDENCE GAP PLAN COMPLETED — CR-09/CR-10 REMAIN OPEN — SPECIALIST VALIDATION PENDING — IMPLEMENTATION NOT AUTHORIZED**
