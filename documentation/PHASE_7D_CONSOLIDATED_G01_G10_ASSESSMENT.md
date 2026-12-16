# Phase 7D Consolidated G01–G10 Assessment

**Project:** OJEK ONLINE  
**Evidence snapshot:** 2026-12-15  
**Assessment owner:** Owner acting as Data Steward and internal Reviewer; not independent review  
**Canonical CR-09:** OPEN

## 1. Scope and method

This consolidates the Phase 7D-19/22 findings and current read-only repository path checks. Repository paths were listed under Backend, Customer, Driver, Admin, Manager, documentation and `artifacts/`; `.env*` filenames and APK/AAB/IPA paths were checked; source trees were not modified. No value-bearing auth/demo/config lines were copied into this report. No runtime, build, test, server, database, migration, deployment, provider, external system, account, or contact action was performed.

The Master Evidence Register contains provisional inventory IDs, consumer/path references and status. These IDs are not a formally populated dataset registry. No actual dataset is upgraded to VERIFIED solely because its name or code calls it demo/mock/synthetic.

## 2. Dataset group inventory

| Inventory ID | Group / observed source | Consumer and use | Origin, generation, version, environment | Classification / identifier / relationships | Provenance result |
|---|---|---|---|---|---|
| DS-CUST-01 | Customer auth, account, home, ride, food, delivery, promo and payment local repository modules under `FrontEnd/pelanggan/lib/features/` | Customer flows | Origin/generator/version not evidenced; local/demo source paths; effective environment unknown. | Synthetic-only policy applies; auth/account identifiers and order/payment/promo links need review. No values included. | UNVERIFIED |
| DS-DRIVER-01 | `FrontEnd/driver/lib/features/driver/data/driver_demo_repository.dart` | Driver demo flow | Origin/generator/version and allowed target not evidenced. | Driver/profile/vehicle/location/order relations require risk review. | UNVERIFIED |
| DS-ADMIN-01 | `FrontEnd/Admin/src/demo/adminDemoFixtures.js` | Admin read/demo screens, multiple domain categories recorded in Phase 7D-19 | A code comment/label is not provenance; generator/version/history absent. | Identity-like and cross-entity attributes require review. | UNVERIFIED |
| DS-BE-TEST-01 | `BackEnd/src/tests/` test inputs, including `authAndRbac.test.js`, `securityReview.test.js` | Backend tests/specification inputs | No dataset-level source/generator/version record. Test files are not runtime pass evidence. | No sensitive values reproduced; identifiers and relationships not assessed as a dataset. | UNVERIFIED |
| DS-BE-SEED-01 | Backend seed/data import | Potential DB initialization source | Dedicated seed file NOT FOUND in inspected source; no data import lineage established. | DB content not accessed. | NOT FOUND in inspected source scope; database NOT ASSESSED |
| DS-MANAGER-01 | Manager report pages `ManagerRevenueReportPage.jsx`, `ManagerCompanyReportPage.jsx`, generic `src/utils/csv.js` | Report presentation/export utility | No actual report dataset, source API result, export or dataset version evidence. | Report totals/transactions cannot be characterized as operational. | NOT ASSESSED |
| DS-VEHICLE-SCOPE | Standalone Vehicle dataset | Scope category only; no distinct dataset established | No source/generator/version evidence. | Vehicle/driver linkage and vehicle identifiers not assessed. | NOT FOUND as distinct dataset in examined evidence |
| DS-MERCHANT-MENU-SCOPE | Merchant/Menu | Admin fixture category and Customer food flow source are present | No shared dataset or cross-client lineage evidence. | Catalog/order relations not checked. | PARTIALLY VERIFIED source category only; provenance UNVERIFIED |
| DS-ORDER-SCOPE | Order | Customer ride/food/delivery and Admin fixture category sources present | No authoritative linked scenario registry. | Customer/Driver/merchant/payment relationships unverified. | PARTIALLY VERIFIED source category only; provenance UNVERIFIED |
| DS-PAYMENT-TRANSACTION-SCOPE | Payment/Transaction | Customer demo payment source and Admin payment category present; no transaction export/DB evidence | No source/generator/version mapping. | No evidence of real money movement; no runtime behavior asserted. | UNVERIFIED / NOT ASSESSED for transaction data |
| DS-PROMOTION-SCOPE | Promotion | Customer promo repository and Admin promo category present | No origin or generation evidence. | Customer/order eligibility linkage unverified. | UNVERIFIED |
| DS-REPORT-SCOPE | Report/analytics | Manager pages and CSV serializer source only | Actual rows/API/database source absent from evidence. | No fabricated metric or aggregate is asserted by this assessment. | NOT ASSESSED |

Inventory identifier is for assessment traceability only. Owner appointment does not establish a verified provenance registry, record creation date, assign a named person, or verify a dataset.

## 3. G01 — Provenance registry and generation lineage

**Status: UNVERIFIED; acceptance NOT MET.** Source groups exist in Customer, Driver and Admin; test inputs exist in source; Backend seed was not found in inspected paths; Manager has no evidenced report dataset. No complete registry, generation lineage, source attestation, creation/revision history, generator/version, environment allowlist, value-free fingerprint or independent review record is available.

Observed location list is in Master Evidence Register §2. To meet acceptance, each actual dataset group needs origin evidence and the approved value-free provenance fields, reviewed by the Owner in the Data Steward/internal Reviewer roles and later independently where required. Unsupported data must remain UNVERIFIED or be withheld from claims. A data label, appearance, untracked status or comment is insufficient.

## 4. G02 — Identity provenance and safe identifiers

**Status: UNVERIFIED; acceptance NOT MET.** Customer `demo_auth_repository.dart` is an identity/auth source. The prior 7D-19 evidence register notes fixed demo constants/default identity fields but no generator, source attestation, reserved test range verification or Privacy review. Values remain omitted. Provenance, password/authentication security, and Production isolation are separate evidence questions. No real person lookup or contact was attempted.

Required: value-controlled origin review; complete consumers/build/runtime map; safe reserved pattern verification for relevant field/jurisdiction or non-dialable/omitted identifiers; separate authentication security and environment evidence. Owner's internal review does not replace independent privacy/security review.

## 5. G03 — Direct identifiers and re-identification

**Status: NOT ASSESSED; acceptance NOT MET.** Candidate identity, address, location and profile categories were identified in Phase 7D-19. No direct-value inventory, quasi-identifier combination analysis, inter-dataset linkage threat assessment, or mitigation/recheck record was found. This review did not inspect or reproduce values and did not try to identify a person.

Required: protected field inventory; relation/linkage map; qualified independent Privacy/Security assessment of reasonable identification paths through combinations; data minimization/placeholder/omission decisions; residual risk disposition and re-check. No risk-free claim may be made before review.

## 6. G04 — Cross-entity source-to-consumer lineage

**Status: PARTIALLY VERIFIED for source presence; acceptance NOT MET.** Local source groupings are present, but no canonical shared data graph or checked relation results were evidenced. Each requested edge is listed in the matrix below; no relation is inferred from a screen label or entity name.

| Requested relation | Source evidence found | Relationship/consistency evidence | Result |
|---|---|---|---|
| Customer → Order → Driver → Vehicle | Customer ride/demo repositories, Driver demo repository, Admin order/driver fixture categories (per 7D-19) | No linked IDs, authoritative source mapping, or review result | NOT VERIFIED |
| Order → Merchant → Menu | Customer food repository and Admin merchant/menu/order fixture categories | No linked record evidence or relationship validation | NOT VERIFIED |
| Order → Payment → Transaction | Customer payment repository and Admin order/payment categories | No transaction source/export/database lineage inspected | NOT VERIFIED |
| Promotion → Customer/Order | Customer promo repository and Admin promo category | No eligibility or redemption linkage evidence | NOT VERIFIED |
| Transaction → Report | Manager report page and generic CSV utility only | No actual transaction rows/API/database/report or CSV export | NOT ASSESSED |

Required: value-free source-to-screen/API map; stable synthetic entity references in an approved dataset registry; source/version lineage; documented consistency rules and authorized evidence of checks. No tests were run; no consistency success is claimed.

## 7. G05–G06 — Production isolation and effective configuration

| Layer | Evidence found | Assessment |
|---|---|---|
| Source | Customer/Driver local repositories; Admin fixture module; Backend provider and payment route source. | PARTIALLY VERIFIED at source presence only. Does not prove package contents or runtime behavior. |
| Flutter release configuration | Customer/Driver Android Gradle and iOS Release config paths exist. | NOT VERIFIED for demo fixture exclusion; no build run. |
| React/Vite build configuration | Admin/Manager `vite.config.js` and package scripts referenced in 7D-19. | NOT VERIFIED; generic build config does not prove Production isolation. |
| Backend environment selection | `BackEnd/src/config/env.js`; `.env.example` files for Backend, Customer, Driver, Manager. | NOT ASSESSED at effective runtime; names/examples only. |
| Release artifact | No APK/AAB/IPA path in scoped repo search; no other release bundle was available. | NOT ASSESSED; no artifact created. |
| Runtime/effective configuration | No authorized target snapshot or running process inspected. | NOT ASSESSED; OD20-04 is not direct Codex access. |
| Demo fixtures in release | Source data locations known; package contents unavailable. | NOT ASSESSED. |

Required to pass: artifact-identified and versioned release inspection plus redacted target-specific effective runtime evidence, with source/build/artifact/runtime layers reconciled. Production isolation is not proven.

## 8. G07 — Secrets separation

**Status: BLOCKED; acceptance NOT MET.** No authorized redacted secret metadata packet was available. `.env.example` key names do not establish secret source, storage, environment mapping, access controls, rotation, or release exposure. No secret value was opened, printed, copied, or requested. OD20-04 grants no direct access to Codex.

Required from authorized Security/Operations: value-free secret inventory/source IDs, environment mapping, access boundary, rotation evidence, and redacted artifact exposure results. Independent Security review remains PENDING.

## 9. G08 — Providers and simulation

**Status: PARTIALLY VERIFIED (static source only); acceptance NOT MET.** Backend OTP/map/push/storage stub modules and gated payment routes are present in the source inventory. Customer and Driver local/demo repositories and app configuration source exist. This establishes source-level components only; no provider was contacted and no effective provider mode, runtime behavior, or user-visible disclosure was verified.

| Capability | Static evidence level | Runtime/effect evidence | Conclusion |
|---|---|---|---|
| OTP/authentication | Backend OTP stub/gated auth and Customer local auth/demo source are referenced in 7D-07D/7D-12/7D-19. | None; no OTP sent. | No OTP delivery claimed; effective behavior NOT ASSESSED. |
| Maps/GPS and driver tracking | Backend map stub and Customer/Driver source paths exist. | No live GPS/provider/runtime evidence. | No live GPS or tracking claim; effective behavior NOT ASSESSED. |
| Driver matching | Ride/order source paths exist; no effective matching provider or runtime evidence inspected. | No matching operation executed. | Matching behavior NOT ASSESSED. |
| Notifications and external push | Backend push stub source exists. | No message/push sent or provider contacted. | External push delivery NOT VERIFIED. |
| Cash/payment | Customer demo payment repository and gated Backend payment route are present. | No real transaction executed or runtime checked. | Payment simulation is not money movement; effective behavior NOT ASSESSED. |
| QRIS and external e-wallet | No active provider evidence or runtime configuration inspected; payment paths remain source-level/gated in prior review. | No QRIS/e-wallet provider contacted. | No active integration claimed; status NOT ASSESSED. |
| Internal OJEK Wallet | No wallet runtime/store evidence inspected. | No balance or transfer operation executed. | No real stored value or funds movement claimed; status NOT ASSESSED. |
| Refund and transaction status | Payment/demo source category exists; no transaction status or refund source/runtime inspected. | No refund/status transition executed. | No real refund/transaction event claimed; status NOT ASSESSED. |
| Reports/analytics | Manager report and CSV source paths present. | No live data or export inspected. | No operational metrics/source-lineage claim. |

The project boundary remains simulation/local/dummy only where the relevant static source establishes it. No behavior was activated. For all capabilities, approved point-of-use disclosure in an actual release remains unverified.

## 10. G09 — Database, reports and CSV

**Status: NOT ASSESSED; dedicated Backend seed NOT FOUND in inspected source. Acceptance NOT MET.** `schemaManifest.js`, `migrationPlan.js` and `databaseClient.js` are source candidates, not evidence of a populated production database or seed provenance. Manager report pages and `csv.js` exist; prior review describes empty/gated report states and a generic serializer. No DB snapshot, API response, real export, row/aggregate lineage, or runtime Manager permission was checked.

Required: authorized non-production database/source snapshot and dataset ID; import/seed inventory; report-field-to-API/query/source mapping; export rows/aggregate reconciliation; role/access proof that Manager is read-only and export includes only available/permitted displayed data. Do not fabricate rows or totals. No database operation is authorized here.

## 11. G10 — Lifecycle and proposed procedure

**Status: NOT FOUND; acceptance NOT MET.** No registry lifecycle procedure, review log, retirement/archive/deletion evidence or backup disposition record was found. The Owner is appointed Data Steward and internal Reviewer; one person holds both roles and this is not independent review. Retention periods and review cadence remain TBD pending Privacy/Security recommendations and formal Owner decision. No data or backup was changed.

### Proposed lifecycle procedure — DRAFT FOR REVIEW, NOT APPROVED

1. **Register:** Data Steward creates a stable dataset ID and value-free metadata record; records origin/generation/version, consumers/environments, classification, identifier/linkage assessment, evidence references, and current review state. Unknown facts remain UNKNOWN/UNVERIFIED.
2. **Create or revise:** Creator proposes a new version and change record. Data Steward checks metadata completeness and impact map; Reviewer records internal review separately. Where Owner is both creator/custodian and Reviewer, record the dual role and require independent specialist review for criteria that require independence.
3. **Authorize use:** Do not use a dataset that is unverified for a use requiring synthetic provenance. Owner approves any policy exception only through the separate OD20-07 process; no exception is presently authorized.
4. **Review:** Perform review at material change, before external presentation, and when provenance/scope is uncertain. Periodic cadence remains TBD until Privacy/Security recommendation and formal decision; do not invent a calendar interval.
5. **Retire/archive:** Mark an approved dataset version retired in the registry, list known consumers/copies and archive location/access boundary; do not silently replace lineage. Archive action itself requires the future approved procedure and authorization.
6. **Delete:** Before deletion, document authority, scope, copies, retention decision, backup implications, verification method and audit reference. Obtain required Owner authorization and specialist review. Do not delete while retention is TBD or authorization absent.
7. **Verify and audit:** Record the actor role, date, version, evidence references and outcome without secrets or raw identifiers. Reviewer confirms the event record; independent specialist evidence is attached where required. This draft procedure has not been Owner-approved and authorizes no action.

## 12. Summary and status

G01 UNVERIFIED; G02 UNVERIFIED; G03 NOT ASSESSED; G04 PARTIALLY VERIFIED at source presence only; G05 NOT ASSESSED; G06 NOT ASSESSED; G07 BLOCKED; G08 PARTIALLY VERIFIED at source only; G09 NOT ASSESSED (seed NOT FOUND in inspected scope); G10 NOT FOUND. No acceptance criteria are met. All evidence needing authorized protected access or qualified independent review remains BLOCKED/PENDING. CR-09 remains OPEN; implementation is NOT AUTHORIZED.

Cross-reference: Master Register §2–4; CR-10 assessment; CR01–12 reconciliation; Remaining Blockers; Owner Gate Recommendation.
