# Phase 7D-20 — CR-09 Comprehensive Remediation Plan

**Project:** OJEK ONLINE  
**Mode:** Read-only investigation and remediation planning  
**Plan status:** COMPLETE as planning documentation  
**Canonical CR-09:** OPEN  
**Implementation:** NOT AUTHORIZED

## 1. Executive summary

Phase 7D-19 found repository-level evidence of local/demo datasets and simulation code, but no dataset has verified provenance, no comprehensive re-identification assessment exists, and no Production release or effective runtime configuration was available for inspection. The ten registered gaps G01–G10 remain unresolved. This plan gives each gap concrete work, outputs, verification methods, acceptance criteria, dependencies, and proposed role ownership. The plan itself is not evidence that remediation has occurred.

Synthetic Data Policy is APPROVED under Phase 7D-18. Its approval establishes policy requirements; it does not prove fixture origin, release isolation, runtime safety, CR-09 closure, or implementation authorization.

## 2. Source review and current boundaries

Reviewed the Phase 7D-19 assessment, gap register and completion report; approved Synthetic Data Policy and Phase 7D-18 approval record; Phase 7D-17 owner review/matrix; Phase 7D-15 evidence collection; Phase 7D-14 resolution plan; Phase 7D-13 Owner Decision Record; Phase 7D-08D workbook; actual workbook-referenced Phase 7D-06 record; `DATABASE_SCOPE_DECISION.md`, `DATABASE_DECISION_PROPOSAL.md`, and `TECHNICAL_PLAN.md` for relevant database/environment gates.

The requested exact filename `PHASE_7D_06_OWNER_DECISION_AND_GATE_RECORD.md` was NOT FOUND. The workbook references `PHASE_7D_06_OWNER_DECISION_RECORD_AND_CONSISTENCY_AUDIT.md`; it was read as the actual available record, without treating it as the missing filename.

Phase 7D-19 statuses: G01–G07, G09 and G10 are UNVERIFIED, NOT ASSESSED, or NOT FOUND as specified in the gap register; G08 is PARTIALLY VERIFIED at source level only. No Production release artifact, effective runtime configuration, live database contents, or Manager export was inspected. The detailed current evidence is in the Phase 7D-19 inventory/register and is summarized per gap below.

Preserved status: Synthetic Data Policy APPROVED; CR-09 OPEN; CR-10 OPEN / NEEDS MORE EVIDENCE / UNASSESSED; TD-08 and TD-09 IMPLEMENTATION BLOCKED; independent specialist validation PENDING; implementation NOT AUTHORIZED. D-01 through D-05 are unchanged. TD-16 remains PROPOSED / NOT APPROVED and physical schema/DDL BLOCKED. TD-17 is partial and the actual 7D-06 record says TD17-01 is PENDING — ENVIRONMENT CONFIRMATION REQUIRED; these database/environment gates remain separate and unchanged.

## 3. Remediation work packages

Status terms describe evidence found in Phase 7D-19, not completion of future work. Each package remains OPEN until its acceptance evidence exists and the authorized review process accepts it.

### G01 — Synthetic dataset provenance and generation lineage

- **Phase 7D-19 finding/status:** UNVERIFIED. Local datasets and fixtures exist; no governed registry, generator lineage, source attestation, or reliable creation/revision record was found.
- **Evidence already available:** Repository paths and usages identified in the Phase 7D-19 inventory; policy requires dataset provenance fields. A filename, code comment, or appearance is not origin evidence.
- **Missing evidence/risk:** Dataset owner, source, generation method/tool/version, creation time, revision history, entity scope, and verification evidence. Without these, real or derived data could be mislabeled synthetic and propagate across clients.
- **Actions and concrete outputs:** (1) Proposed Data Steward inventories each dataset/fixture group and assigns stable non-sensitive Dataset IDs. (2) Trace origin to a generator record, source declaration, or accountable creator attestation; record unknown lineage as UNVERIFIED. (3) Create a value-free registry with ID, purpose, custodian, source, generation method and version, creation/revision, entities/relations, classification, applications/environments, status, evidence links, review/approval history, and a safe fingerprint where appropriate. (4) Have a reviewer sample generation inputs and outputs and reconcile repository references. Fingerprints must not expose direct identifiers; method requires Security Reviewer approval.
- **Verification/PASS:** Every discovered dataset group has a registry row and stable ID; every VERIFIED claim links to reproducible generation evidence or adequate traceable origin evidence, a recorded reviewer decision, and a non-disclosing fingerprint method. Unknown provenance is explicitly UNVERIFIED and excluded from any claim of verified synthetic data.
- **Dependencies/roles:** Depends on G02–G04 classification and scope; proposed Data Steward, dataset creators/Frontend and Backend Engineers, QA, Security Reviewer. Owner decision needed to assign custodians/review authority and approve registry governance. Independent specialist review required for sensitive-data handling/fingerprint design.

### G02 — Demo authentication and identity data provenance

- **Phase 7D-19 finding/status:** UNVERIFIED. Customer local demo authentication constants and identity-like values were found; source presence does not establish where values originated or whether they are fictional.
- **Evidence already available:** Source locations and references, with values redacted, are recorded in the 7D-19 assessment. No provenance attestation or verified test-identifier range evidence was found.
- **Missing evidence/risk:** Per-value-group origin, generation history, authority for any identifiers, use map, and safe identifier rationale. Separate evidence is required for (a) data provenance, (b) authentication control/security, and (c) Demo/Production configuration isolation. Conflating them may leave credentials or personal identifiers exposed.
- **Actions and outputs:** Inventory all demo identities, authentication constants and account fixtures without copying values into reports. Map definition, consumers, build/runtime switches and environment. Obtain a value-free creator/custodian attestation and generation record. Check identifier formats against an authoritative reserved test pattern only after specialist verification for field and jurisdiction; otherwise plan non-dialable placeholders or omission. Do not contact any discovered address/number. Record credential/OTP security review separately from provenance.
- **Verification/PASS:** All identity/auth groups are mapped to all consumers; origin is evidenced; direct identifiers use verified reserved test patterns or non-dialable/omitted values; no unapproved real personal/operational data; security and environment-isolation reviews have separate evidence records. No secret or identifier values appear in routine evidence.
- **Dependencies/roles:** G01 inventory, G03 privacy review, G05–G08 isolation/config checks. Proposed Frontend/Backend Engineers and Data Steward; Owner approves any policy exception; independent Security/Privacy Reviewer validates identifier safeguards and auth boundaries.

### G03 — Direct and combined-attribute re-identification risk

- **Phase 7D-19 finding/status:** NOT ASSESSED. Direct and quasi-identifiers and combinations across records were not reviewed.
- **Evidence already available:** 7D-19 identifies categories of identity, address, location and profile fields; it does not establish safety.
- **Missing evidence/risk:** Controlled field inventory, linkage map, combination-risk assessment, documented minimization/mitigation and reviewer outcome. Linkage can identify a person even where individual fields appear innocuous.
- **Actions and outputs:** Classify fields and relationships for every dataset (direct identifiers, quasi-identifiers, contact/location attributes); assess combinations within and across datasets and screens; document attack scenarios without reproducing values; record minimization, generalization, suppression or replacement decisions; maintain a restricted evidence reference for any necessary detailed analysis.
- **Verification/PASS:** A qualified independent reviewer signs a traceable assessment covering all in-scope fields and cross-dataset links; each identified risk has a recorded mitigation and re-check; no report exposes values; residual risks and Owner decisions are explicit. PASS is not inferred from synthetic appearance.
- **Dependencies/roles:** Depends on G01/G02 inventory and G04 linkage map. Proposed Security/Privacy Reviewer, Data Steward, QA; Owner decides unresolved risk acceptance or policy exceptions. Specialist review REQUIRED.

### G04 — Cross-entity consistency and provenance

- **Phase 7D-19 finding/status:** UNVERIFIED. Consistency and lineage across Customer, Driver, Vehicle, Merchant, Menu, Order, Payment, Promotion, Transaction and Report were not established.
- **Evidence already available:** Per-client local/demo dataset locations and use references are inventoried; no authoritative shared dataset lineage was established.
- **Missing evidence/risk:** Dataset relationship model, stable synthetic entity linkage, generation/revision lineage and cross-client reconciliation. Inconsistent joins or fabricated-looking operational sequences can mislead review and analytics.
- **Actions and outputs:** Define a value-free entity/relationship map for existing scenarios; map each dataset field group to consuming client/backend/report; trace shared entity references using non-sensitive synthetic IDs; run deterministic consistency checks only after authorized tooling and implementation gates permit execution; document exceptions and lineage.
- **Verification/PASS:** Every in-scope linked scenario has a documented entity map and dataset lineage; independently reviewed relationship constraints reconcile across consumers; reports can trace included records to an approved dataset version; no relationship is invented where evidence is absent.
- **Dependencies/roles:** G01–G03; G09 for database/report lineage. Proposed Data Steward, Frontend/Backend Engineers, QA, Architecture Reviewer. Owner approves scope and any residual exception; specialist reviews re-identification implications.

### G05 — Production release fixture inclusion/exclusion

- **Phase 7D-19 finding/status:** NOT ASSESSED. No Production APK/AAB/IPA or equivalent release artifact was available; build references do not prove artifact contents.
- **Evidence already available:** Source/build configuration references and no artifact finding as recorded in 7D-19. This is not a release inspection.
- **Missing evidence/risk:** Approved build inputs, reproducible build provenance, actual production artifact inspection, fixture/identity scan results and release sign-off. Demo data could be packaged into production.
- **Actions and outputs:** After implementation authorization and a release artifact is legitimately produced through approved process, record artifact identifier/hash, build inputs/toolchain, environment target, fixture inclusion policy, automated and manual content scan results, exclusions and reviewer sign-off. Inspect package contents without exposing secrets. Do not build an artifact for this plan.
- **Verification/PASS:** A specific production artifact is traceable to approved inputs; independent inspection confirms no demo credentials, OTP values, default demo identities or demo-only fixtures; scan scope and exceptions documented; release reviewer approves evidence. Source separation alone is insufficient.
- **Dependencies/roles:** G01/G02 plus G06/G07/G08; requires authorized production release process and artifact access. Proposed Release/Build Engineer, QA, Security Reviewer; Owner authorizes release evidence access. Specialist review REQUIRED.

### G06 — Effective runtime and environment configuration

- **Phase 7D-19 finding/status:** NOT ASSESSED. Checked roots had examples but no active `.env`; no effective runtime configuration was collected.
- **Evidence already available:** Names/references in sample configuration and source defaults, as reported in 7D-19; no values should be copied to the plan.
- **Missing evidence/risk:** Per-application/backend environment inventory, target identity, effective resolved configuration, evidence provenance and drift review. Samples cannot prove runtime selection.
- **Actions and outputs:** Produce a role-restricted configuration inventory for Customer, Driver, Admin, Manager and Backend, identifying source-of-truth and environment without values; authorized operator captures redacted effective configuration metadata and target/environment identifiers; reconcile with release/build records and expected provider modes; record date/tool/reviewer without credential values.
- **Verification/PASS:** Each deployed target (if any) is identified; effective settings are evidenced through authorized read-only configuration inspection; values are redacted; Demo/Production mode and provider endpoints/modes reconcile with approved policy; gaps remain NOT ASSESSED where runtime is unavailable.
- **Dependencies/roles:** G05, G07, G08. Proposed Operations/Infrastructure and application engineers; Owner authorizes access; Security Reviewer validates redaction and evidence sufficiency. No runtime access is performed in this phase.

### G07 — Environment-specific secrets separation

- **Phase 7D-19 finding/status:** NOT ASSESSED/UNVERIFIED. Secret separation and actual secret sources were unavailable and not read.
- **Evidence already available:** Configuration key names/examples only; no evidence of secret storage, access, rotation, or environment boundaries.
- **Missing evidence/risk:** Secret inventory metadata, ownership, storage mechanism, access controls, environment mapping, rotation evidence and exposure review. A shared or embedded secret could enable cross-environment compromise.
- **Actions and outputs:** Authorized Security/Operations reviewer inspects secret-management metadata without retrieving secret values; inventory secret IDs/categories, owning role, storage class, environment scope, access policy and rotation evidence; scan approved artifacts for accidental secret inclusion using a redacted report; document exceptions and remediation owners by role only.
- **Verification/PASS:** Independent reviewer confirms distinct environment scopes and least-privilege access from metadata, rotation controls are evidenced, approved artifact scan has no exposed secret values, and report contains no secrets. Missing source remains NOT ASSESSED.
- **Dependencies/roles:** G05/G06. Proposed Security Reviewer and Operations/Infrastructure; Owner authorizes inspection and exception decisions. Specialist review REQUIRED. No secret creation/change/readout in this plan.

### G08 — Provider, payment and simulation configuration effectiveness

- **Phase 7D-19 finding/status:** PARTIALLY VERIFIED at source level. Stub/provider references and simulation-related source/config examples exist; effective runtime behavior/configuration is unknown.
- **Evidence already available:** Source references noted in 7D-19 for OTP, map, push/storage stubs and gated payment paths. These do not prove which provider/mode is effective.
- **Missing evidence/risk:** Cross-client/backend mode map, effective runtime/provider configuration, behavioral evidence and clear user-facing disclosure evidence. Users or reviewers may mistake a simulation for real money movement, OTP delivery, live GPS or an active integration.
- **Actions and outputs:** Map Customer, Driver, Admin, Manager and Backend integrations by capability (OTP/authentication, cash/payment, QRIS/e-wallet, internal wallet, refunds/status, GPS/tracking, notifications/external providers, reports/analytics); document expected mode and point-of-use disclosure; obtain authorized redacted effective configuration metadata; later, only under authorized test plan, verify no external side effects and compare behavior to approved policy/D-03. Do not activate providers in this phase.
- **Verification/PASS:** Every capability has owner-approved expected mode, effective config evidence and policy-conformant disclosure evidence; stubs are not represented as production; controlled specialist review confirms no real external side effects for simulation paths. D-03 boundaries remain unchanged.
- **Dependencies/roles:** G02/G05–G07 and G09 for reports; Owner confirms policy decisions/exception if needed. Proposed Frontend/Backend Engineers, QA, Security/Architecture Reviewer. Specialist validation REQUIRED.

### G09 — Backend seed/database and Manager report/CSV provenance

- **Phase 7D-19 finding/status:** NOT FOUND for dedicated backend seed file in inspected sources; database contents and Manager export lineage NOT ASSESSED. Manager screens appeared gated/empty state; CSV utility is generic, inline tests are not source data provenance.
- **Evidence already available:** Repository references in 7D-19, including absence of dedicated seed file in inspected paths and generic export utility. No live DB/export was inspected.
- **Missing evidence/risk:** Authoritative database/source lineage, seed inventory, Manager query/API mapping, CSV row provenance and role/access checks. Synthetic or stale rows may be presented as live operational results or fabricated totals.
- **Actions and outputs:** Under separate authorization, inventory seed/import mechanisms and non-production database dataset IDs; map each Manager report field to API/query/source and dataset version; trace CSV rows/aggregates to permitted displayed records; record read-only access boundary and redacted sample evidence; do not generate fake report rows or modify data.
- **Verification/PASS:** Every report/CSV field and aggregate has source lineage, access rule and dataset status; only actually available/permitted rows are exported; Manager remains read-only; no fabricated records/totals; evidence is independently reconciled against approved dataset/database snapshot.
- **Dependencies/roles:** G01/G04/G06/G08 and authorized database/report access; TD-16/TD-17/TD17-01 gates remain separate. Proposed Backend Engineer, Manager Engineer, QA/Data Steward, Security Reviewer. Owner authorizes access; specialist validates data/report controls.

### G10 — Dataset review, lifecycle, retirement and deletion governance

- **Phase 7D-19 finding/status:** NOT FOUND. No registry, review log, retirement/deletion evidence was identified.
- **Evidence already available:** Approved policy requires lifecycle controls; no operational lifecycle evidence was found.
- **Missing evidence/risk:** Assigned custodian/reviewer, review schedule, version/change approval, retention decision, archival/deletion process including backups, and evidence logs. Obsolete or unverified datasets may persist or be reused.
- **Actions and outputs:** Owner decides responsible roles, review cadence, access to registry and retention periods (currently TBD); proposed Data Steward creates version/change and review records; Security/Privacy Reviewer defines deletion/backup evidence; retirement workflow marks dataset inactive, records affected consumers, authorized deletion scope and verification without preserving sensitive values.
- **Verification/PASS:** Approved lifecycle procedure names roles, review triggers/cadence, versioning, access, retention decisions, retirement/deletion and backup handling; sample evidence shows an authorized dataset lifecycle event with auditable records and no unapproved retention period. Do not delete datasets as part of planning.
- **Dependencies/roles:** G01 registry; G02/G03 classification; G05/G09 consumer/backup map. Owner decisions and independent privacy/security review REQUIRED. Proposed Owner, Data Steward, Security/Privacy Reviewer, Operations.

## 4. Priorities, sequence and parallel work

1. **Foundation (G01–G04):** inventory and classify (G01/G02), then assess identification risk and entity links (G03/G04). G03 and G04 can proceed in parallel once a common inventory is available; neither can be accepted without G01/G02 coverage.
2. **Environment/control evidence (G05–G08):** configuration ownership and evidence plan can be prepared in parallel, but artifact isolation (G05) needs an authorized produced release; effective configuration (G06) requires authorized target access; G07 depends on safe access to metadata; G08 depends on all three. No release, runtime, secret or provider inspection is authorized/performed by this planning task.
3. **Data lineage/lifecycle (G09–G10):** G09 depends on dataset IDs and approved non-production/database/report access; G10 can draft role and process options in parallel but final retention and role decisions await Owner and specialist review.
4. **Independent review and finding reassessment:** specialists review G03, G05, G07–G09 and lifecycle/privacy controls; evidence is then assembled for authorized Owner review. Only a separate canonical finding decision may alter CR-09. This plan cannot close it.

## 5. Owner and specialist decision dependencies

The separate Owner Decision Register lists pending decisions. Core dependencies are: appoint or confirm proposed data custodian/reviewer roles; approve registry access/governance and retention approach (periods remain TBD); decide any exception only if a specific exception is evidenced and submitted; authorize appropriately scoped read-only release/runtime/database evidence access; and decide residual privacy risk after specialist advice. Security/Privacy, Backend/Auth, Release/Operations and Architecture specialists are requested as roles only; none is represented as appointed or consulted.

## 6. Plan completion boundary

All ten gaps have a concrete remediation action, evidence output, verification method, objective acceptance criteria, dependencies and proposed roles. This is administrative plan completion only. G01–G10 remain unresolved, CR-09 remains OPEN, independent specialist validation remains PENDING, TD-08/TD-09 remain IMPLEMENTATION BLOCKED, and technical implementation remains NOT AUTHORIZED. No technical artifacts, runtime evidence or dataset changes were produced.
