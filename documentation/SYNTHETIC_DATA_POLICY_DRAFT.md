# Synthetic Data Policy Draft

## 1. Document control and status

**Project:** OJEK ONLINE  
**Version:** Comprehensive revision for Phase 7D-16A with clarifications in Phase 7D-16B; Owner-approved in Phase 7D-17 and recorded in Phase 7D-18.  
**Status:** APPROVED  
**Approval:** Explicit Owner decision APPROVE, made in Phase 7D-17 and recorded in Phase 7D-18. Decision date: 2026-12-14. Decision reference: Phase 7D-17 Owner Decision Matrix. Approval applies only to this Synthetic Data Policy. It does not authorize technical implementation or close evidence gaps.  
**Scope:** Synthetic data, fixtures, placeholders, simulated functions, reports, and associated environment separation across the products and artifacts listed in Section 8.

This approved policy preserves prior decisions and gates. D-01 through D-05 are unchanged. CR-09 and CR-10 remain OPEN / NEEDS MORE EVIDENCE / UNASSESSED. TD-08 and TD-09 remain IMPLEMENTATION BLOCKED. Independent specialist validation remains PENDING. Technical implementation remains NOT AUTHORIZED. Policy approval does not constitute technical implementation authorization or evidence-gap closure.

## 2. Purpose and principles

This draft sets requirements for creating, reviewing, using, exporting, and retiring synthetic datasets. Its goals are to avoid use or disclosure of real personal or operational data, keep test data useful for its intended scenario, and prevent simulated activity from being mistaken for a live service.

Apply these principles:

1. Generated synthetic data is the default for tests, seeds, fixtures, mock APIs, demos, documentation, screenshots, and reports.
2. Real personal data and real operational transaction records are prohibited by default in these uses. An exception requires the process in Section 12 before use.
3. A label on a dataset does not prove its provenance. Existing datasets remain UNVERIFIED until evidence has been assessed.
4. Synthetic records and simulated functionality are separate concepts. A fictional record does not need a DEMO label solely because it is synthetic. A simulated or unavailable action must be disclosed at the point of use.
5. Synthetic metrics must not be presented as real operational performance.
6. Nothing in this draft establishes that a fixture is synthetic, that Demo and Production are isolated, or that an integration is active.

## 3. Definitions

- **Synthetic data:** Generated fictional values that do not identify, imitate, or reasonably enable re-identification of a real person through direct values or combinations of attributes, and that do not represent a real account, operational event, or transaction. Assess combinations of fields together, even when each field alone appears non-sensitive.
- **Placeholder:** Deliberately incomplete or neutral content used for layout or visual composition, not evidence that a business scenario or flow works.
- **Fixture or dataset:** A named group of values used by an application, test, seed, mock, screenshot, documentation example, report, or other stated purpose.
- **Simulation:** A presentation or workflow that resembles an operational action but does not perform that real action or contact the real provider.
- **Operational data:** Data about actual customers, drivers, merchants, accounts, orders, payments, refunds, locations, messages, or business activity.
- **Demo environment:** A specifically identified environment for demonstrations or local simulation. The label alone does not prove isolation from Production.
- **Production:** An environment or artifact intended to serve real users or operational activity.
- **Provenance metadata:** Value-free information that records a dataset's source, generation, ownership, scope, review, and evidence history without copying unnecessary fixture contents.

## 4. Data sources and prohibited data

Use generated synthetic data by default for all test, seed, fixture, mock API, demo, documentation, screenshot, and report purposes. Do not use real personal data or real operational transaction records in those datasets.

Do not intentionally use or reproduce real names, phone numbers, email addresses, identity document values, addresses, bank details, credentials, OTP values, tokens, account data, customer or driver records, location histories, orders, payments, refunds, or operational metrics. Do not derive fictional records from an identifiable person or actual transaction.

Any proposed exception must have, before use, a separately documented lawful basis, privacy review, defined scope and safeguards, and explicit Owner approval. An exception must not conflict with D-01 through D-05, TD-08/TD-09, or other applicable gates. Approval of this draft or an earlier recommendation is not exception approval.

No claim is made here that current repository fixtures are synthetic. Current datasets without assessed provenance must be marked UNVERIFIED and excluded from claims that they are safe or synthetic until reviewed.

## 5. Provenance and dataset registry

Each dataset or fixture group must have a value-free provenance record containing:

| Required field | Minimum content |
|---|---|
| Dataset ID | Stable unique identifier for the dataset or fixture group |
| Source and generation method | Origin category and how values were generated; state when not known |
| Creation date and revision history | Dates and summary of each material change |
| Responsible role | Role accountable for creating or maintaining it; do not infer a named assignment |
| Intended application and environment | Product, use case, and allowed environment(s) |
| Verification status and evidence reference | UNVERIFIED until reviewed; cite the evidence location and review result when available |
| Approval and review history | Review state, date, role, and reference; no invented identity or approval |

Do not put raw credentials, OTP values, tokens, personal identity values, or unnecessary sensitive fixture contents in routine provenance records. Keep evidence references access-controlled where needed. A record or label is not proof by itself; reviewers must inspect suitable source or generation evidence.

The registry is proposed as a controlled record of metadata. Its platform and administrator are not yet formally assigned. The designated project administrator, if formally assigned, may administer the registry within approved access rules.

## 6. Data quality and identity safeguards

Data must be realistic enough for its stated purpose and internally consistent. In a linked scenario, relationships among customers, drivers, vehicles, merchants, menus, orders, transactions, and reports must make sense for that scenario. Do not create a transaction or report row that implies an actual operational event.

Identify a layout-only placeholder as a placeholder in its scenario or dataset description. A scenario or flow-testing dataset must include the related values needed to make the tested relationships coherent. Neither category may be presented as operational evidence. Synthetic totals, revenue, commissions, ratings, order volumes, and other metrics must not be represented as real operational performance.

Realistic-looking fictional names and addresses may be used only with safeguards. Do not intentionally imitate an identifiable real person or use values that, alone or combined, could reasonably identify one. Use a reserved test identifier pattern only after it has been verified for the relevant field and jurisdiction. If a verified reserved test range is unavailable, use non-dialable placeholders or omit the identifier where feasible. Do not assume a randomly generated number is unassigned, safe, or reserved. Do not send messages or contact any number used as test data. Do not use real personal identifiers or values chosen to imitate a person. Apply the same safeguards to email addresses, street addresses, identity documents, account references, and other identifiers according to their context. Keep related records and screens internally consistent. Record uncertainty where a safe pattern has not been verified; do not claim it is reserved or safe.

## 7. Labels and simulation disclosure

### 7.1 Synthetic data labels

Fictional records do not require a DEMO label solely because the values are synthetic. The dataset must still be identifiable in provenance metadata and kept within its allowed scope. If a screen, report, or external material could otherwise be read as an actual customer, order, payment, or business result, label the presentation clearly as synthetic or illustrative.

### 7.2 Simulated and unavailable functionality

Before a user performs or confirms a simulated action, show a disclosure that is easy to see and understand. Place it at the point of use or in a clearly adjacent, relevant area. Explain the consequence: the action does not perform a real transaction, contact an active integration or provider, or cause the represented real-world activity. A source comment, folder name, hidden text, or general notice separated from the action is not sufficient user-facing disclosure.

The disclosure rules cover:

- **OTP and authentication:** Disclose before the user requests or confirms the simulated action, and state that no real authentication or message delivery occurs. Preserve D-03: OTP simulation is for local demo only; it sends no real SMS, WhatsApp, or email; the demo Customer cooldown is 30 seconds; the production cooldown remains 60 seconds; production OTP digit count remains TBD. This draft does not authorize a provider, backend OTP, or production authentication.
- **Cash and payment flows:** Before confirmation, state when payment, charge, settlement, or commission is simulated or unavailable and that no real money movement occurs.
- **QRIS and external e-wallets:** Before starting or confirming a simulated flow, state that the QRIS or e-wallet is simulated or disconnected and no live payment/provider action occurs.
- **Internal OJEK Wallet:** Before a simulated balance or transfer action, state that the balance or transfer is illustrative and does not move real stored value or funds.
- **Refunds and transaction status:** Before confirming a simulated status change, state that no real refund, settlement, or transaction event occurs.
- **GPS and driver tracking:** Before displaying or initiating a simulated location action, state that the position or movement is mock/fixed and is not live GPS or tracking.
- **Notifications and external integrations:** Before requesting a simulated action, state whether it is local or unavailable and that no real person is notified and no active provider is contacted.
- **Reports and analytics:** At the point of viewing or export, identify synthetic or illustrative datasets and results. Do not imply operational reporting when the underlying data is synthetic.

This section preserves prior D-03 limits and does not reinterpret or weaken any Owner decision. A synthetic value, a visible notice, or this policy does not prove a feature is operational.

## 8. Application and environment scope

This draft applies across:

- Customer Flutter application;
- Driver Flutter application;
- Admin React application;
- Manager React application;
- Backend Node.js services;
- database seeds and fixtures;
- mock API responses;
- test environments and test databases;
- CSV exports, reports, and analytics;
- screenshots and documentation;
- CI, build, and release artifacts, including environment configuration.

It applies to developers, data creators, reviewers, and users of those materials in all relevant environments. A demo label, source comment, folder name, `.env.example`, or generic build script alone is not evidence that Production excludes demo data or configuration.

## 9. CSV, reports, and external presentation

### 9.1 CSV and reports

CSV exports may contain only permitted data that is actually available and displayed to the authorized role, consistent with the existing Manager CSV requirements and read-only boundary. Do not fabricate records, transaction rows, totals, or analytics. Exporting a copy must not mutate operational data. Respect role-based access; this draft does not grant permissions or alter an existing CSV rule.

Clearly distinguish synthetic reports from real operational reports. Synthetic data may be used to test formatting in an isolated test context, but synthetic records and totals must not be passed off as business reports. If real operational data is unavailable, do not substitute synthetic metrics while presenting the result as operational.

### 9.2 External presentation

This rule covers screenshots, presentations, academic submissions, portfolios, posters, marketing material, and other materials shared outside the project team. External materials must use synthetic data only, contain no real personal or transaction data, clearly disclose simulated or unavailable functionality, and receive review before publication. They must not claim unavailable services or integrations are operational.

The reviewer and approval route for external publication remain subject to Owner confirmation. This draft does not claim that any existing or future material has been reviewed.

## 10. Ownership, access, maintenance, retention, and deletion

The following are proposed responsibilities for this draft, not evidence that project roles have been formally assigned:

| Proposed responsibility | Scope |
|---|---|
| Owner | Approve the policy and decide exceptions; approval must be explicit and recorded |
| Developer or data creator | Create synthetic datasets, maintain provenance, and propose revisions or retirement |
| Reviewer | Review provenance, data quality, relationships, intended scope, and evidence references |
| Designated project administrator, if formally assigned | Administer the metadata registry under approved access rules |

Maintain revision history. Review a dataset after a material change, before external use, and when its provenance or allowed environment is uncertain. Regenerate or revise datasets when their purpose or safeguards no longer hold. Archive or delete obsolete datasets through a controlled, documented process that identifies affected copies and evidence references.

Limit access to provenance metadata to roles with a project need. The registry should contain metadata, not unnecessary raw fixture values. Access controls, retention periods, and deletion timelines require Owner and privacy review and remain **TBD**. No retention period or formal role assignment is created by this draft.

## 11. Demo and Production separation evidence

Demo/Production separation must be supported by evidence for each relevant application, environment, and release target. Review source code and build configuration, the produced release artifact, runtime configuration, and environment-specific configuration. Evidence should identify the artifact/configuration version, intended and effective target environment, checks performed, reviewer role, date, and result. Evidence must be current for the release being assessed. Verify the effective configuration for the target environment without copying or exposing secret values.

Source comments, folder names, `.env.example` files, and generic build scripts alone are insufficient. Review the produced release artifact and runtime configuration when available. Check for demo credentials, OTP values, default identities, demo-only fixtures, simulation flags, and provider configuration. Review the source of secret configuration and whether secrets are separated by environment, without recording secret values in audit notes. Verify the target environment and effective configuration through a controlled, non-disclosing review. Document any explicitly approved and safely enforced boundary; do not treat a configuration label as proof.

If the relevant production artifact is unavailable, record the evidence as NOT ASSESSED or NOT VERIFIED. Do not claim separation is proven. The evidence collected in Phase 7D-15 did not establish production artifact exclusion; this draft does not close that gap. CR-09 remains OPEN / NEEDS MORE EVIDENCE / UNASSESSED.

## 12. Exception process

Before any proposed use of real personal data or operational transaction records, document the exact purpose, data categories, source, scope, necessity, lawful basis, safeguards, access, retention, deletion, and affected environments. Obtain a privacy review and explicit Owner approval before use. Record the approval and conditions in the provenance record. A general approval of this draft or an earlier recommendation does not satisfy this process.

An exception cannot override D-01 through D-05, TD-08/TD-09, or another existing gate. If a proposed exception conflicts with an existing decision or has unresolved legal, privacy, or security concerns, do not use the data. Seek the required Owner and specialist review first. No exception is approved by this draft.

## 13. Audit and compliance checks

Before a dataset is first used and after a material change, the responsible role should verify:

1. Provenance fields are complete, value-free, and linked to reviewable evidence.
2. The data source and generation method do not use real personal or operational records.
3. Identifiers use controlled test patterns where available and do not intentionally imitate real people.
4. Linked records are coherent for the stated test or demonstration purpose.
5. Simulated actions are disclosed at the point of use.
6. CSV, reports, screenshots, and external materials do not present synthetic data as operational.
7. Allowed applications and environments are documented, and Production separation has artifact-level evidence where applicable.
8. Obsolete copies are archived or deleted through the documented process.

Record the result, reviewer role, date, evidence reference, and unresolved issues. Do not claim an audit was completed unless a record exists. Independent specialist validation remains PENDING; an Owner self-review or this draft is not specialist validation.

## 14. Open evidence gaps and TBD decisions

The following items remain open and must not be treated as satisfied by this draft:

- Current fixture provenance and evidence that each existing dataset is synthetic: NOT VERIFIED; affected datasets remain UNVERIFIED until assessed.
- Evidence that no current fixture derives from real personal data or operational transactions: NOT VERIFIED.
- Inventory of all fixture, seed, mock, report, screenshot, and configuration paths across the Section 8 scope: NOT VERIFIED.
- Production release artifacts and evidence of Demo/Production isolation: NOT ASSESSED where artifacts are unavailable; no isolation claim is established.
- Formal assignment of developer/data creator, reviewer, registry administrator, and external publication approver: TBD.
- Registry platform, metadata access rules, retention periods, archival, and deletion timelines: TBD pending Owner and privacy review.
- Safe reserved identifier patterns by field and jurisdiction: NOT VERIFIED where not evidenced.
- Review and approval route for external publication and synthetic CSV/report edge cases: TBD.
- Independent specialist validation for related CR-09/CR-10 evidence: PENDING.
- CR-09 and CR-10: OPEN / NEEDS MORE EVIDENCE / UNASSESSED.
- TD-08 and TD-09: IMPLEMENTATION BLOCKED. Technical implementation: NOT AUTHORIZED.

The exact filename `PHASE_7D_06_OWNER_DECISION_AND_GATE_RECORD.md` was not found. The workbook references `PHASE_7D_06_OWNER_DECISION_RECORD_AND_CONSISTENCY_AUDIT.md`, which was inspected for the recorded D-03 boundary. This differently named document is not assumed to be equivalent to the missing exact filename. The available 7D-06 artifact contains a broad Phase 7D NOT STARTED statement; later 7D-13 and 7D-15 records distinguish completed review/documentation activities from implementation that remains unauthorized. This draft preserves D-01 through D-05 and does not resolve or rewrite that historical status discrepancy.

## 15. Revision history and final Owner approval

### 15.1 Revision history

| Record | Status |
|---|---|
| Initial draft | DRAFT / NEEDS OWNER CONFIRMATION |
| Phase 7D-16A comprehensive revision | DRAFT / PENDING OWNER FINAL REVIEW; revision directions applied; not approval |
| Phase 7D-16B minor refinement | Updated identity/re-identification, simulation disclosure, and environment-separation wording; remained DRAFT pending Owner final review |

### 15.2 Owner approval history

| Decision phase | Decision | Decision date | Decision reference | Owner note |
|---|---|---|---|---|
| Phase 7D-17: Owner Final Review; recorded in Phase 7D-18 | APPROVE | 2026-12-14 | Phase 7D-17 Owner Decision Matrix | Saya menyetujui Synthetic Data Policy berdasarkan hasil Phase 7D-17. Evidence teknis yang belum tersedia tetap menjadi pekerjaan lanjutan dan tidak dianggap telah terpenuhi. |

**Owner decision:** APPROVE.  
**Decision date:** 2026-12-14.  
**Decision phase:** Phase 7D-17: Owner Final Review.  
**Decision reference:** Phase 7D-17 Owner Decision Matrix.  
**Approval recording phase:** Phase 7D-18.

No Owner name, signature, identity, or authentication information is included. This approval does not close CR-09 or CR-10, resolve evidence gaps, change D-01 through D-05, unblock TD-08 or TD-09, establish Demo/Production isolation, verify all fixtures as synthetic, replace independent specialist validation, or authorize technical implementation. Policy approval does not constitute technical implementation authorization or evidence-gap closure.

**Policy status: APPROVED.**
