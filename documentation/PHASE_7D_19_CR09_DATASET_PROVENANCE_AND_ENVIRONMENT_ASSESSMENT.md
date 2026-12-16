# Phase 7D-19: CR-09 Dataset Provenance and Environment Assessment

**Project:** OJEK ONLINE  
**Finding:** CR-09, Demo Constants Provenance and Build Isolation  
**Mode:** READ-ONLY TECHNICAL EVIDENCE INVESTIGATION + DOCUMENTATION  
**Policy:** Synthetic Data Policy, APPROVED in Phase 7D-18  
**Implementation authorization:** NOT GRANTED  
**Assessment date:** 2026-12-15

## 1. Executive summary

Repository inspection found local demo repositories in Customer and Driver, an Admin fixture module, inline test data, static Backend domain constants, and generic Manager CSV serialization. Customer demo authentication contains fixed demo identity/OTP constants. The code identifies these sources as local/demo or synthetic in names/comments, but no value-free provenance registry, generator record, dataset approval history, or source attestation was found. Those labels and comments do not prove that the underlying values were generated synthetically or that they cannot reasonably identify a person.

No dedicated Backend seed dataset was found in the inspected source tree. Manager report views inspected are gated/empty-state pages; the CSV utility accepts caller-supplied rows and columns and does not provide an operational dataset. This does not establish the contents of any live database or runtime report.

Source-level demo and stub references were found. No APK/AAB/IPA Production artifact, active `.env` file, runtime-effective configuration, or environment-specific secret evidence was available. Release inclusion and Demo/Production isolation therefore remain **NOT ASSESSED / NOT VERIFIED**. No source comment, file name, `.env.example`, or generic build script is treated as isolation proof.

**CR-09 recommendation:** retain **NEEDS MORE EVIDENCE / UNASSESSED / OPEN**. This phase assessed repository evidence and found gaps; it does not close the canonical finding or authorize implementation. No dataset was classified VERIFIED for synthetic provenance or re-identification safety.

## 2. Scope and method

Inspected source and documentation paths under `BackEnd/`, `FrontEnd/pelanggan/`, `FrontEnd/driver/`, `FrontEnd/Admin/`, `FrontEnd/Manager/`, and `documentation/`. Read the mandatory policy/decision records and the Manager CSV policy. Used read-only file listing, source searches, line/reference inspection with sensitive literals redacted, environment-file name checks, and SHA-256 checks. Search labels such as demo/mock/sample/fixture were used to locate candidates only, not as evidence of synthetic origin.

No application was run. No build, test, server, database, migration, deployment, external integration, phone, or email was used. Actual environment variables and secret values were not read or disclosed. `.env.example` files were inspected for variable names only. No dataset values, OTP values, phone numbers, email addresses, credentials, tokens, or secret values are reproduced in this report.

## 3. Policy and Owner decision references

- `documentation/SYNTHETIC_DATA_POLICY_DRAFT.md` is marked **APPROVED**. Its provenance, non-re-identification, environment separation, and audit requirements are the assessment criteria. Policy approval is not technical evidence.
- `documentation/PHASE_7D_18_OWNER_APPROVAL_RECORD.md` approves only the policy and expressly preserves open evidence gaps, gates, and implementation authorization.
- `documentation/PHASE_7D_17_OWNER_FINAL_REVIEW_REPORT.md` recommends Owner decision and lists runtime, release, fixture, CSV, and provenance items as unverified or not assessed.
- `documentation/PHASE_7D_15_CR09_CR10_OWNER_EVIDENCE_COLLECTION.md` and `documentation/PHASE_7D_14_CR09_CR10_EVIDENCE_GAP_RESOLUTION_PLAN.md` preserve CR-09/CR-10 as open and identify provenance/build isolation as outstanding.
- `documentation/PHASE_7D_13_OWNER_DECISION_RECORD.md` states all canonical findings remain open, implementation is not authorized, and TD-08/TD-09 are blocked.
- The workbook references `documentation/PHASE_7D_06_OWNER_DECISION_RECORD_AND_CONSISTENCY_AUDIT.md`; that actual file was read for D-01 through D-05. The exact name `PHASE_7D_06_OWNER_DECISION_AND_GATE_RECORD.md` was **NOT FOUND** and is not treated as equivalent. The actual referenced record preserves D-03 local-only OTP simulation and blocked TD-08/TD-09 gates.

The approved policy, Owner approval, and prior Owner decisions establish requirements and boundaries; they do not attest to the origin of current repository values or prove a build/runtime control.

## 4. Dataset inventory

The IDs below are stable identifiers for this assessment only. They are not an existing project registry. No sensitive values are copied; references identify source locations and line ranges.

| Dataset ID | Dataset name | Source path | Application | Data category | Declared provenance | Generation evidence | Creation/revision evidence | Synthetic verification | Re-identification review | Usage scope | Evidence reference | Limitation |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| CR09-CUS-AUTH-01 | Local demo authentication constants and challenge data | `FrontEnd/pelanggan/lib/features/auth/data/demo_auth_repository.dart` | Customer | Demo identity, phone-shaped identifier, OTP simulation | Source comments describe local demo/QA use; this is a declaration, not lineage evidence. | Fixed literals and local repository behavior are present; no generator, source attestation, or provenance record found. | No dataset revision history or origin record found; source path is untracked in the current worktree, so Git commit history cannot establish origin. | **UNVERIFIED** | **UNVERIFIED** | Local demo auth/session flow; repository call sites include auth screen and customer session controller. | `demo_auth_repository.dart:26-39, 103-158`; `demo_auth_models.dart:7-20`; `login_otp_screen.dart`; `customer_session_controller.dart:150` | Actual values are redacted. No real-message test or runtime inspection was performed. |
| CR09-CUS-ACCOUNT-01 | Account examples | `FrontEnd/pelanggan/lib/features/account/data/demo_account_repository.dart` | Customer | Saved-address and notification examples | Code describes local UI examples, not customer history. | Static values are returned by local repository methods; no generation evidence found. | No dataset-level creation/revision record found. | **UNVERIFIED** | **UNVERIFIED** | Account UI and saved-address/notification flows. | `demo_account_repository.dart:19-59`; `account_controller.dart` | Address-like content was not assessed for real-person resemblance; values are not reproduced. |
| CR09-CUS-HOME-01 | Home snapshot examples | `FrontEnd/pelanggan/lib/features/home/data/demo_home_repository.dart` | Customer | Service cards, status, location label, promotion and home summary | Code calls this a local static/simulated repository. | Inline snapshot construction; no generator or dataset provenance record found. | No dataset-level revision history found. | **UNVERIFIED** | **NOT ASSESSED** | Customer home state, consumed by home controller/screen. | `demo_home_repository.dart:8-100`; Customer home feature source | No attribute-combination review or runtime display review was performed. |
| CR09-CUS-FOOD-01 | Merchant and menu catalog | `FrontEnd/pelanggan/lib/features/food/data/demo_food_repository.dart` | Customer | Merchant, menu, category, price and availability examples | Comments call it a mock/demo catalog and relate it to unresolved operational rules; label is not provenance. | Static catalog and local repository methods; no generator or origin evidence found. | No dataset-level creation/revision record found. | **UNVERIFIED** | **NOT ASSESSED** | Food merchant listing, details, menu and order flow. | `demo_food_repository.dart:21-212`; `food_controller.dart` | No merchant-origin attestation, entity-quality audit, or runtime review found. |
| CR09-CUS-RIDE-01 | Ride destinations and driver-search examples | `FrontEnd/pelanggan/lib/features/ride/data/demo_ride_repository.dart` | Customer | Destination/location, simulated driver outcome, fare estimate and generated trip identifiers | Code describes a local demo repository and a demo-only estimator. | Inline destination/result data and local calculations; no generation lineage or provenance record. | No dataset-level revision history found. | **UNVERIFIED** | **NOT ASSESSED** | Ride destination selection, search and confirmation flow. | `demo_ride_repository.dart:25-179`; `ride_controller.dart`; `ride_searching_screen.dart` | Location combinations were not reviewed for re-identification; no live GPS or provider was exercised. |
| CR09-CUS-DEL-01 | Delivery flow examples | `FrontEnd/pelanggan/lib/features/delivery/data/demo_delivery_repository.dart` | Customer | Local delivery IDs and flow state | Code describes a local demo flow with no courier API/map contact. | Local constructed identifiers and state; no source generator or provenance record found. | No dataset-level revision history found. | **UNVERIFIED** | **NOT ASSESSED** | Delivery create/confirm/status flow. | `demo_delivery_repository.dart:1-37`; `delivery_controller.dart` | Local behavior does not prove all values synthetic or excluded from a release. |
| CR09-CUS-PAY-01 | Payment simulation behavior | `FrontEnd/pelanggan/lib/features/payment/data/demo_payment_repository.dart` | Customer | Payment outcome/simulation state; no separate reusable dataset established | Repository name and interface indicate demo payment behavior. | Local behavior implementation; no external payment source or generation record found. | No dataset history found. | **NOT ASSESSED** | **NOT ASSESSED** | Customer payment controller and payment screens. | `demo_payment_repository.dart:1-24`; `payment_controller.dart` | No live payment, QRIS, e-wallet, wallet, or provider behavior was run or inferred. |
| CR09-CUS-PROMO-01 | Promotion examples | `FrontEnd/pelanggan/lib/features/promo/data/demo_promo_repository.dart` | Customer | Promotion/card examples | Repository declares demo promo data; no lineage statement found. | Local list values; no generator or provenance record found. | No dataset-level revision history found. | **UNVERIFIED** | **NOT ASSESSED** | Promo list and promo controller. | `demo_promo_repository.dart:4-27`; `promo_controller.dart` | No provenance, eligibility, or cross-screen consistency review record found. |
| CR09-DRV-01 | Driver offer examples | `FrontEnd/driver/lib/features/driver/data/driver_demo_repository.dart` | Driver | Driver/order offer and status examples | Local demo repository naming; no attestation of origin found. | Local repository constructs offer data; no dataset generator or lineage evidence found. | No dataset-level creation/revision history found; source is untracked in current worktree. | **UNVERIFIED** | **NOT ASSESSED** | Driver app controller and offer flow. | `driver_demo_repository.dart:3-55`; `driver_app_controller.dart:7-9` | No linked Customer/Backend identity or transaction provenance was established. |
| CR09-ADM-01 | Admin demo fixture collection | `FrontEnd/Admin/src/demo/adminDemoFixtures.js` | Admin | Summary, notification, profile, customer, driver, order, cash-payment, service, complaint, merchant, menu and promotion rows | Comments claim this is a sole sample source and contains no personal/operational records; comments are not independent evidence. | Inline constants; no generator, origin attestation, or value-free registry record found. | No dataset-level revision history found; source file is untracked in current worktree. | **UNVERIFIED** | **UNVERIFIED** | Imported by Admin monitoring, domain, profile/login and notification surfaces. | `adminDemoFixtures.js:1-127`; references in `AdminMonitoringPages.jsx`, `AdminGatedDomainPages.jsx`, `AdminProfilePage.jsx`, `AdminNotificationsPage.jsx` | Values are redacted. No proof that rows are synthetic or that linked entities are consistent. |
| CR09-TEST-01 | Automated-test inline data | Backend tests, Customer/Driver tests, and Manager CSV test | Backend, Customer, Driver, Manager | Auth payloads, account/order/payment/ride UI state and CSV serialization examples | Tests identify test scenarios; individual fixture origin is not documented. | Inline test values are present; no fixture generator or source provenance record found. | Test files are present in untracked/dirty worktree paths; no reliable dataset history established. | **UNVERIFIED** | **NOT ASSESSED** | Automated tests only, not confirmed runtime data sources. | `BackEnd/src/tests/*.test.js`; `FrontEnd/pelanggan/test/*.dart`; `FrontEnd/driver/test/widget_test.dart`; `FrontEnd/Manager/src/utils/csv.test.js` | Tests were not run. No literal values are reproduced. |
| CR09-MGR-01 | Operational report/CSV dataset | `FrontEnd/Manager/src/pages/Manager*ReportPage.jsx`; `FrontEnd/Manager/src/utils/csv.js` | Manager | Report/analytics/CSV source data | No report dataset provenance declaration found. | Inspected report pages show gated/empty-state components; CSV utility serializes caller-supplied rows/columns and is not a dataset generator. | No operational report dataset or history located in inspected source. | **NOT ASSESSED** | **NOT ASSESSED** | Manager revenue/company/operations/customer/driver report views and generic CSV utility. | `ManagerCompanyReportPage.jsx:6-65`; `ManagerRevenueReportPage.jsx:6-75`; `ManagerOperationsAnalyticsPage.jsx`; `csv.js:71-110`; `csv.test.js` | Actual API responses, database rows and exported operational files were not available or inspected. |
| CR09-BE-SEED-01 | Backend database seed/initial data | No dedicated seed file found; inspected `BackEnd/src/db/` | Backend | Database seeds and initial records | No declared provenance located. | No seed generator or fixture file found in inspected backend source; database client, schema manifest, and migration plan are not seed data. | No seed history located. | **NOT ASSESSED** | **NOT ASSESSED** | Database initialization/runtime, if any. | `BackEnd/src/db/databaseClient.js`; `schemaManifest.js`; `migrationPlan.js` | No database connection or operation was performed. Repository absence does not establish database contents. |

Static Backend domain lists/status enums in `BackEnd/src/config/constants.js` are code constants, not customer/driver/merchant fixture records. They do not establish a dataset provenance registry or prove a runtime dataset.

## 5. Provenance assessment

- **Provenance registry:** NOT FOUND in inspected repository paths. No dataset IDs, source/generation records, responsible data role, evidence references, verification status, or approval history were found for the listed source datasets.
- **Generation:** Customer and Admin sample values appear as source literals/local repository returns. No generator, seed-generation log, import manifest, or owner attestation establishes origin. The Driver repository similarly lacks a provenance record.
- **Creation/revision:** No dataset-level creation date or revision history was found. Several inspected fixture source files are untracked in the pre-existing dirty worktree, so Git history cannot establish their creation or lineage.
- **Default/demo identities:** Customer auth code contains a fixed demo OTP constant and default identity fields. Their actual values are intentionally omitted. No evidence proves the values were generated from reserved test ranges or were never derived from real data.
- **Admin claim:** A comment in the Admin fixture module claims its rows are synthetic/non-operational. No generator, independent attestation, registry entry, or review evidence substantiates that claim.
- **Cross-client linkage:** Customer and Driver use separate local demo repositories; Admin has its own fixture module. No shared dataset registry or traceable common origin was found. Matching-looking records or labels would not prove common synthetic lineage.

**Conclusion:** All value-bearing candidate datasets remain **UNVERIFIED** as synthetic. No dataset is promoted to VERIFIED based on its name, comments, appearance, or local-only code path.

## 6. Re-identification evidence assessment

No direct-identifier audit or combined-attribute review record was found. Customer auth includes identity and phone-shaped fields; account examples include address-like values; ride data includes location/destination fields; Admin fixtures include customer/driver profile categories. The actual values are not reproduced. The repository does not provide evidence that values were checked against real persons or operational sources, that reserved ranges were verified by jurisdiction, or that combinations of fields cannot reasonably re-identify a person.

**Result:** Re-identification review is **UNVERIFIED** for identity-bearing fixtures and **NOT ASSESSED** for other candidate datasets. No contact, lookup, message, or external validation was performed.

## 7. Demo/Production separation assessment

| Layer | Evidence found | Result | Limitation |
|---|---|---|---|
| Source | Customer and Driver local demo repositories; Admin fixture module; Flutter compile-time environment fields and stub flags; Backend provider stubs and gated route references. | PARTIALLY VERIFIED | Identifies source-level simulation/data paths only. Static separation does not prove release exclusion or runtime behavior. |
| Build | Admin/Manager generic Vite build scripts/config; Flutter Android release build configuration and iOS Release config; Flutter reads compile-time environment values. | NOT VERIFIED | No explicit evidence was found proving every Production target excludes demo fixtures/configuration. No build was run. |
| Release artifact | No APK, AAB, or IPA artifact was located in scoped application paths. Existing `artifacts/` entries are UI component images, not application release bundles. | NOT ASSESSED | No Production artifact was available for inspection; no artifact was created. |
| Runtime configuration | `.env.example` files exist for Backend, Customer, Driver, and Manager; no active `.env` file was found at inspected app roots. No application runtime was started. | NOT ASSESSED | Example variable names are not effective runtime configuration. No running process/configuration was inspected. |
| Secrets separation | Environment examples expose variable names only. No active environment-specific secret source or deployment configuration was available. | NOT ASSESSED | Secret values were not read. Separation by environment cannot be verified from examples alone. |
| Provider configuration | Backend has OTP, map, notification and storage provider stub modules; payment route paths are gated. Client `.env.example` files declare provider/config keys. | PARTIALLY VERIFIED | Source stubs/gates are visible; effective provider selection and release/runtime configuration are unavailable. No external integration was contacted. |
| Fixture inclusion | Source fixture/repository files are located in Customer, Driver and Admin trees. | NOT ASSESSED | No release artifact was available to determine whether fixtures are bundled or excluded in Production. |
| Simulation flags | Customer/Driver app configs declare map/OTP and related stub flags; code contains local simulated repositories. | PARTIALLY VERIFIED | Source declarations only. Effective values and user-visible behavior in a release were not inspected. |

**Isolation conclusion:** Demo/Production separation is **NOT VERIFIED**. Release artifact inclusion, effective runtime configuration, secret separation, and environment-specific provider selection remain **NOT ASSESSED** where evidence is unavailable. No claim of Production isolation is made.

## 8. Cross-client usage map

| Application | Repository evidence | Dataset/simulation use found | Assessment |
|---|---|---|---|
| Customer | `FrontEnd/pelanggan/lib/features/**/data/demo_*_repository.dart`; controller/session call sites | Local auth identity/OTP, account/address/notification examples, home snapshot, food merchant/menu catalog, ride destinations/search/fare estimates, delivery state, payment behavior, promotions. | Local source paths identified; origin and release inclusion unverified. |
| Driver | `FrontEnd/driver/lib/features/driver/data/driver_demo_repository.dart`, wired through driver app controller | Local driver offer/order examples. | Source path identified; provenance and link to Customer/Backend records unverified. |
| Admin | `FrontEnd/Admin/src/demo/adminDemoFixtures.js`, imported by monitoring/domain/profile/notification surfaces | Static summary, profile, customer, driver, order/payment, service, complaint, merchant/menu and promotion fixtures. | Source module and call sites identified; comment claims not proof. |
| Manager | Report pages use gated/empty-state UI; `src/utils/csv.js` is a generic serializer, with test inputs in `csv.test.js`. | No operational report dataset was found in inspected UI source. CSV rows/columns come from caller input. | Runtime API/database report data and any real export were not assessed. |
| Backend | Static domain constants, gated route modules, provider stubs, DB client/schema/migration planning files; no dedicated seed file found. | No backend demo dataset or seed collection found in inspected source. Test payloads exist in test files. | No database or runtime content was inspected; repository absence is not database evidence. |

No shared synthetic-data registry or cross-client dataset lineage reference was found. This is a static repository finding, not proof that no external/runtime data source exists.

## 9. Approved policy compliance assessment

| Policy control | Result | Evidence assessment |
|---|---|---|
| Provenance registry and required metadata | NOT FOUND | No registry/metadata records located for current datasets. |
| Dataset source/generation evidence | UNVERIFIED | Source literals and comments exist, but generator/source lineage and attestation do not. |
| Direct identifier safeguards | UNVERIFIED | Identity/phone/address-like fields exist; safe-range verification evidence absent. Values withheld. |
| Combined-attribute re-identification review | NOT ASSESSED | No dataset-level review record or analysis found. |
| Placeholder vs representative dataset distinction | PARTIALLY VERIFIED | Repositories and UI use demo/local structures; no complete dataset contract/registry distinction located. |
| Cross-entity consistency | NOT ASSESSED | No linked-entity data quality review or provenance evidence found. |
| Simulation disclosure at use | PARTIALLY VERIFIED | Source contains demo/stub labels and hint/notice references; runtime visibility, timing before confirmation, and every flow were not executed or visually assessed. |
| Four-client and Backend usage mapping | PARTIALLY VERIFIED | Static paths and call-site references mapped in Section 8; runtime/API/DB paths remain unverified. |
| CSV/report provenance and access | PARTIALLY VERIFIED | Manager screens are gated and CSV utility is generic; no operational dataset/export assessed. Existing Manager CSV policy remains applicable. |
| Demo/Production isolation | NOT VERIFIED / NOT ASSESSED | No Production artifact or effective runtime configuration available. |
| Retirement, deletion, and registry history | NOT FOUND | No dataset retirement/deletion record or provenance history found. |

No full policy compliance claim is made.

## 10. Evidence gaps

The individual gaps, evidence expected/found, current results, unassigned responsible roles, dependencies, next actions, and closure criteria are recorded in `PHASE_7D_19_CR09_EVIDENCE_GAP_REGISTER.md`. Key unresolved items are fixture source attestation and generation history; identity/re-identification review; registry/maintenance records; cross-client linked data review; Production release artifact inspection; effective runtime/environment configuration; environment-specific secret separation; and proof of demo fixture/provider/flag exclusion from Production.

## 11. Findings and recommendations

1. Preserve each inventory ID in a value-free provenance register if the Owner assigns a responsible role. Do not place raw dataset values or secrets in the register.
2. For every current Customer, Driver and Admin dataset, obtain source/generation evidence and an accountable data-origin attestation before classifying it synthetic. Until then retain **UNVERIFIED**.
3. Review identity-bearing and location-bearing data for direct and combined-attribute re-identification risk. Use only field/jurisdiction patterns that have been independently verified; otherwise keep identifiers non-dialable or omit them. No identifier pattern is approved by this assessment.
4. Record linked entity and placeholder/scenario consistency checks per dataset. Do not treat static reports or comments as that evidence.
5. When separately authorized and artifacts are available, inspect each Production release artifact and its effective runtime configuration for demo constants, fixtures, simulation flags, provider settings, and environment-separated secrets. Record evidence without secret values. No build or runtime inspection is authorized or performed in this phase.
6. Keep Manager exports subject to the existing Manager CSV policy and read-only/access rules. No operational CSV data was found or assessed here.

No Owner, developer, data custodian, or reviewer has been assigned by this report. Recommended responsible roles remain **UNASSIGNED** in the gap register.

## 12. CR-09 status recommendation

**Evidence assessment:** repository source paths and simulation declarations identified; provenance, re-identification safety, artifact inclusion, runtime configuration, and Production isolation not sufficiently evidenced.  
**Recommendation:** CR-09 remains **NEEDS MORE EVIDENCE / UNASSESSED / OPEN**. Do not close the finding based on this report. Canonical status changes require the applicable Owner review and closure evidence. Technical implementation remains **NOT AUTHORIZED**.

| Preserved item | Status |
|---|---|
| Synthetic Data Policy | APPROVED |
| CR-09 | OPEN / NEEDS MORE EVIDENCE / UNASSESSED |
| CR-10 | OPEN / NEEDS MORE EVIDENCE / UNASSESSED |
| TD-08 / TD-09 | IMPLEMENTATION BLOCKED |
| Independent specialist validation | PENDING |
| Technical implementation | NOT AUTHORIZED |
| D-01 through D-05 | UNCHANGED |

## 13. Limitations

- The pre-existing worktree is dirty and the inspected dataset source files are untracked in that baseline; source history cannot establish dataset origin or creation time.
- The exact 7D-06 filename `PHASE_7D_06_OWNER_DECISION_AND_GATE_RECORD.md` was NOT FOUND. The workbook-referenced differently named file was read but is not treated as identical.
- No Production artifact, active `.env`, runtime process, effective environment configuration, database contents, CSV export, or external provider response was available or inspected.
- No tests, build, server, database, migration, deployment, or external integration was run.
- Sensitive constants and dataset values were intentionally excluded. Their absence from this report is not evidence that they are safe or synthetic.
- Independent specialist validation remains **PENDING**. This repository assessment is not specialist validation or an Owner decision.

**CR-09 EVIDENCE ASSESSED — PROVENANCE AND PRODUCTION ISOLATION NOT VERIFIED — CANONICAL FINDING OPEN — IMPLEMENTATION NOT AUTHORIZED**
