# PHASE 8B-01 - DATABASE INVENTORY & DOMAIN MAPPING

**Project:** OJEK ONLINE  
**Phase:** 8B-01 (Database Design Review - Inventory & Domain Mapping)  
**Date:** 2026-12-15  
**Mode:** READ-ONLY DATABASE DESIGN REVIEW (documentation only)  
**Status:** DATABASE INVENTORY COMPLETE - DOCUMENTATION ONLY - DATABASE CODING NOT AUTHORIZED

## 1. Executive Summary

Dokumen ini adalah inventarisasi kebutuhan data dan pemetaan domain untuk persiapan desain database MySQL OJEK ONLINE. Dokumen ini bersifat read-only dan hanya untuk perencanaan desain (Phase 8B), bukan implementasi.

Temuan utama:
- Sumber desain data sudah ada sebagai draft/proposal: `DATABASE.md` (draft v1.0, 2026-03-17, status draft dengan banyak TBD), PRD/CR-001, Phase 8A/8D, dan manifest repo (`BackEnd/src/db/schemaManifest.js`, `migrationPlan.js`, `databaseClient.js`).
- Repository menunjukkan rencana tabel inti/proposed/deferred dan gate DB (TD-16/TD-17/CR001-TBD), tetapi `databaseClient` secara eksplisit non-aktif (`active: false`, gate TD-16/TD-17, migration tool belum dikonfigurasi). Ini adalah fakta repo, bukan izin aktivasi DB.
- Domain inti untuk inventory mencakup identity/profile, customer/driver, kendaraan/dokumen, service catalog, merchant/menu/food, order/detail, pricing/fare, payment/transaction, internal OJEK wallet (simulasi, konflik sumber/TBD; bukan izin implementasi DB), promo, komisi driver, rating/review, notification, support/complaint, admin/manager, reporting/CSV export, audit, dan system configuration.
- Banyak keputusan data masih TBD/gated: physical schema (TD-16), DB environment/migration gate (TD-17/TD17-01), auth/session/OTP (TD-08/TD-09), role/permission (TD-10/TD-26/TD-29), pricing/matching/cancellation/payment rules (TD-11..TD-15/TD-34/CR001 TBD), retention/privacy/notification (TD-19/TD-28/TD-18), konflik cakupan internal OJEK wallet, konflik rating PRD vs manifest, dan bukti CR-09/CR-10.

Tidak ada SQL, DDL, migration, seed, fixture, koneksi database, atau perubahan kode/config yang dibuat oleh task ini.

## 2. Source Documents Reviewed

| Source | Status | Notes |
|---|---|---|
| `documentation/PRD_SistemTransportasiOnline.md` | Reviewed (targeted sections) | Cakupan produk 4 layanan resmi (Ojek/Mobil/Makanan/Kirim), Promo resmi, pembayaran pascalayanan, chat/lokasi/SOS/pengaduan/rating, batas non-scope (wallet/internal balance, dompet digital, dll), TBD operasional. |
| `documentation/DATABASE.md` | Reviewed (structure + key sections) | Draft ERD/skema konseptual; 12 entitas inti + tabel pendukung/CR-001/deferred; banyak field/status sebagai Proposed/TBD; TD-16/TBD decisions. |
| `documentation/PHASE_8_SCOPE_AND_READINESS_PLAN.md` | Reviewed | 8B Database Design Review boundary; TD-16/TD-17/TD17-01 constraints; no DDL/migration/DB ops. |
| `documentation/PHASE_8_OWNER_SCOPE_DECISION.md` | Reviewed | Category B blocked for implementation; 8B docs-only; OD-8-06 prioritize TD-16 review package. |
| `documentation/PHASE_8_OWNER_DECISION_RECORD.md` | Reviewed | OD-8-01..OD-8-10 (2026-12-15); OD-8-06 YES; OD-8-07 PENDING APPOINTMENT; OD-8-05/08/09/10 boundaries. |
| `documentation/PHASE_8A_BACKEND_FOUNDATION_PLAN.md` | Reviewed | Backend as system of record; no DB activation; Manager read-only + limited CSV export rule; gated DB. |
| `documentation/PHASE_8D_SERVICE_CATALOG_API_CONTRACT.md` | Reviewed | Service Catalog contract draft domain; no DB/runtime; availabilityStatus future-only/TBD. |
| `documentation/PHASE_7D_FINAL_CONSOLIDATED_RECONCILIATION.md` | Reviewed (targeted) | CR-01..CR-12 OPEN (CR-09/CR-10 UNASSESSED), G01-G10 NOT MET, TD-08/TD-09 blocked, TD-16 proposed/not approved, TD-17 partial/TBD/blocked, TD17-01 pending. |
| `documentation/POST_PHASE_7D_OWNER_REVIEW.md` | Reviewed (targeted) | D-01..D-05 approved (limited), Synthetic Data Policy APPROVED (Owner decision recorded) but provenance and demo/production isolation evidence not established, TD-16/17/TD17-01 status. |
| `documentation/PHASE_7D_16_SYNTHETIC_DATA_POLICY_OWNER_REVIEW.md` | Reviewed (targeted) | Review-stage document (draft review before Owner approval). It records provenance/production-boundary evidence gaps and recommendations; it does not negate the later Owner approval recorded in POST_PHASE_7D_OWNER_REVIEW. |
| `documentation/SYNTHETIC_DATA_POLICY_DRAFT.md` | Present (not fully re-read in this pass) | Draft policy source text. Current approval status follows Owner decision record/review summary; provenance/isolation evidence remains separately unproven. |
| `BackEnd/src/db/databaseClient.js` | Reviewed (read-only) | DB client inactive; throws DB not active/migration tool not configured; gates TD-16/TD-17. |
| `BackEnd/src/db/schemaManifest.js` | Reviewed (read-only) | Core/proposed/deferred tables and conventions; `ddlExecutionAllowed: false`. |
| `BackEnd/src/db/migrationPlan.js` | Reviewed (read-only) | Migration batches gated (TD-16/TD-17/others), no tool configured, no execution allowed. |
| `BackEnd/src/config/constants.js` | Reviewed earlier (read-only) | Service catalog codes/names and status enums exist as code constants (repo fact). |
| `BackEnd/src/modules/pricing/pricing.routes.js` | Reviewed earlier (read-only) | Existing scaffold reference for service catalog route (repo fact, not approval). |

## 3. Repository Findings

### 3.1 Verified repo facts (read-only)

| Finding | Evidence | Classification |
|---|---|---|
| Database client is inactive by design | `BackEnd/src/db/databaseClient.js`: `active: false`, `DATABASE_NOT_ACTIVE` (TD-16/TD-17), `MIGRATION_TOOL_NOT_CONFIGURED` (TD-17), no query/transaction/migration execution | Verified repo fact |
| Schema manifest exists as proposal/planning artifact | `BackEnd/src/db/schemaManifest.js`: core/proposed supporting/CR-001/deferred tables, conventions, `ddlExecutionAllowed: false` | Verified repo fact (proposal manifest) |
| Migration plan exists but blocked | `BackEnd/src/db/migrationPlan.js`: batches 0001-0005 with required gates; `migrationToolConfigured: false`; `migrationExecutionAllowed: false` | Verified repo fact (planning/gated) |
| Core tables in manifest | `users, drivers, vehicles, driver_documents, services, promos, orders, driver_locations, payments, driver_earnings, complaints` | Verified repo proposal |
| Proposed supporting tables in manifest | `order_offers, order_status_history, audit_logs, otp_challenges, user_sessions, notifications, support_configs` | Verified repo proposal |
| Proposed CR-001 tables in manifest | `merchants, menu_items, food_orders, food_order_items, shipment_details, promo_redemptions` | Verified repo proposal |
| Deferred tables in manifest | `ratings` (INACTIVE_MVP, TD-21), `activity_flags` (TBD, TD-32), `payment_attempts` (TBD_PHASE_2, TD-34), `manager_reports` (PROPOSED_OPTIONAL, TD-23), `service_pricing_versions` (PROPOSED_OPTIONAL, TD-11) | Verified repo proposal |
| No `.env` present; `.env.example` exists | Prior Phase 8A verification | Verified repo fact |
| Service catalog constants present | `BackEnd/src/config/constants.js` | Verified repo fact |

### 3.2 DB configuration observations (no secrets)

- `databaseClient.js` reads config shape (`host`, `port`, `database/name`, enabled flag) but does not connect; defaults shown in code are local dev placeholders (`127.0.0.1`, `3306`, `ojek_online_dev`).
- `.env` not present in workspace (verified earlier). No secret values inspected.
- Migration tooling/driver not configured (repo fact).

### 3.3 Gaps / unknowns

- No approved physical schema/DDL artifact.
- No approved migration files/execution evidence.
- No verified DB environment confirmation (TD17-01 PENDING).
- No runtime DB connectivity evidence (and none should be attempted).

## 4. Domain Inventory

Classification used: **Approved/Recorded** (Owner/PRD/gate decision recorded), **Proposed** (draft in DATABASE.md/repo manifest), **TBD/Blocked** (needs Owner decision or gate).

| Domain | Business purpose | Expected data objects (candidate) | Primary actors | Status | Key gates/decisions |
|---|---|---|---|---|---|
| Identity, Account, and Profile | Identify users, hold account state, support registration/profile lifecycle | User/account, role assignment, profile fields, verification markers, session/challenge references | Customer, Driver, Admin, Manager, System | Proposed/TBD/Blocked | D-01..D-05, TD-08/TD-09, TD-26/TD-29, CR-01..CR-08/CR-10 |
| Customer and Driver | Store role-specific profile and operational attributes | Customer profile projection, driver profile, availability/verification state | Customer, Driver, Admin | Proposed/TBD | TD-16/17, TD-26, D-02/D-04, privacy/retention TBD |
| Vehicle and Driver Documents | Support driver eligibility and vehicle association | Vehicle, driver-document metadata, verification status | Driver, Admin | Proposed/TBD | TD-16/17, TD-27, TD-36, D-05 (doc number handling), privacy |
| Service Catalog | Define official services shown/selectable by rules | Service master (OJEK/MOBIL/FOOD/DELIVERY), visibility/metadata | Admin (future governance), Customer/Driver read | Partially verified (product/repo constants), schema TBD | OD-8-04, 8D contract, TD-16 |
| Merchant, Menu, and Food Categories | Support Makanan domain catalog and order composition | Merchant, menu item/category, availability, pricing refs | Merchant (TBD actor), Admin, Customer | Proposed/TBD (CR-001) | CR001 TBDs, TD-16/17 |
| Order and Order Details | Represent customer request and lifecycle for transport/food/delivery | Order, order items/details, status history, assignment refs | Customer, Driver, Admin, System | Proposed/TBD | TD-11/12/13/16/17, CR-001 TBDs |
| Pricing and Fare | Store pricing inputs/results and rule versions | Fare estimate snapshot, tariff config/version, fees/discount refs | System, Admin (policy), Customer/Driver read | TBD/Blocked | TD-11, TD-14/15, D-25/CR-001 TBDs |
| Payment and Transaction | Track payment obligation/status for cash/digital (as approved) | Payment, transaction status, method, proof refs, attempt logs (deferred) | Customer, Driver, Admin, System, Provider (future) | Proposed/TBD/Blocked | D-25 context, TD-14/TD-34, provider TBD, no provider active |
| Internal OJEK Wallet (simulasi) | Domain konseptual untuk saldo internal simulasi (top-up/penarikan/pembayaran/refund/status transaksi simulasi) jika cakupan produk final dikonfirmasi | Wallet account, ledger entries, holds/adjustments (candidate, no schema decided) | Customer, Driver, Admin/System (candidate) | Konflik sumber / TBD (gated) | PRD 14 mencantumkan `OJEK Wallet/internal balance` sebagai non-aktif/Fase 2; DESIGN_FREEZE/MASTER_FEATURE_LIST menyatakan tidak ada OJEK Wallet internal pada MVP. Konteks penugasan terbaru menyebut rencana fitur wallet internal simulasi (top-up simulasi transfer bank/e-wallet eksternal, saldo dapat ditarik, semua transaksi simulasi, tanpa uang nyata/integrasi provider aktif) namun keputusan Owner terbaru yang setara belum diverifikasi dalam dokumen keputusan. Bedakan cakupan produk vs izin implementasi DB: tidak ada tabel/ledger/aturan transaksi yang disetujui; desain fisik/implementasi DB tetap NOT AUTHORIZED dan gated. |
| Promo | Manage promo definitions and controlled application | Promo, eligibility rules, redemption/usage record | Admin, Customer, System | Proposed/TBD | PRD CR-001, TD-16/17, rule/abuse/ledger TBD |
| Driver Commission | Represent commission/earning calculation outcomes | Commission rule/version, earning record, settlement status | System, Admin, Driver | Proposed/TBD | TD-15, TD-14, pricing/payment dependency |
| Rating and Review | Capture post-service feedback | Rating/review record, linkage to order/trip/user | Customer, Driver | Deferred/TBD | PRD includes rating; manifest marks `ratings` INACTIVE_MVP/TD-21 |
| Notification | Store/send notification intents and delivery state | Notification template/event, recipient, channel, status | System, Admin (ops) | Proposed/TBD/Blocked | TD-18 conditional, OD-8-10 no provider active |
| Support and Complaint | Track help requests and complaints | Complaint/support ticket, messages/status/history, attachments metadata | Customer, Driver, Admin | Proposed/TBD | TD-21/TD-22, privacy/retention TBD |
| Admin and Manager | Support internal operational/oversight access | Admin profile/role, manager profile/role, permission/audit linkage | Admin, Manager | Proposed/Blocked | TD-10/TD-26/TD-29, D-04 Manager read-only |
| Reporting and CSV Export | Provide controlled read-only aggregates/exports | Report definitions, snapshots/materialized views (optional), export audit events | Manager, Admin (as decided) | TBD/Blocked | TD-23, TD-10/26/29, 8A Manager read-only+CSV limits |
| Audit and System Configuration | Record security/ops-relevant events and controlled config | Audit log/event, config key/value metadata, change history | System, Admin | Proposed/TBD | D-05, TD-16/17, TD-22, logging/audit boundaries |

## 5. Candidate Entity Inventory

This is a candidate inventory for design review only. It does not approve physical schema.

| Candidate entity/table | Domain | Purpose | Source | Status | Notes / dependencies |
|---|---|---|---|---|---|
| `users` | Identity/Account | Base account identity and status | DATABASE.md, schemaManifest | Proposed | Must align with D-01..D-05, TD-08/TD-09/TD-26; no auth runtime. |
| `otp_challenges` | Identity/Auth support | OTP challenge lifecycle metadata | DATABASE.md, schemaManifest | Proposed/Blocked | TD-08/TD-09/CR-10; no provider integration; demo-only boundary. |
| `user_sessions` | Identity/Auth support | Session/token lifecycle metadata | DATABASE.md, schemaManifest | Proposed/Blocked | TD-09; no session runtime. |
| `drivers` | Driver | Driver-specific profile/verification/availability | DATABASE.md, schemaManifest | Proposed | TD-16/17/TD-26/TD-27. |
| `vehicles` | Vehicle | Vehicle data linked to driver | DATABASE.md, schemaManifest | Proposed | TD-36/TD-16/17. |
| `driver_documents` | Driver Documents | Document metadata and verification status | DATABASE.md, schemaManifest | Proposed | TD-27; no secret/PII values; doc-number handling policy TBD. |
| `services` | Service Catalog | Canonical service master | DATABASE.md, schemaManifest, constants/PRD | Proposed/partially verified by constants | Must match OJEK/MOBIL/FOOD/DELIVERY. |
| `orders` | Order | Core order record and lifecycle | DATABASE.md, schemaManifest | Proposed | TD-11/12/13/14/16/17; CR-001 reuse TBD. |
| `order_status_history` | Order/Audit | State transition history | DATABASE.md, schemaManifest | Proposed | Needed for traceability; retention TBD. |
| `order_offers` | Matching/Order | Driver offer/assignment attempts | DATABASE.md, schemaManifest | Proposed | TD-12; matching outside initial scope for implementation. |
| `driver_locations` | Location/Tracking support | Driver location snapshots/history (conceptual/historical need only) | DATABASE.md, schemaManifest | Proposed conceptual candidate / out of initial implementation | Entitas dapat dicatat sebagai kandidat konseptual untuk kebutuhan historis, tetapi GPS ingestion, pelacakan langsung, dan penyimpanan lokasi operasional tidak termasuk implementasi awal. OD-8-05 dan gate terkait tetap berlaku; tidak ada usulan implementasi/aktivasi GPS. |
| `payments` | Payment | Payment status/amount/method record | DATABASE.md, schemaManifest | Proposed | TD-14/TD-34/provider TBD; no active provider. |
| `driver_earnings` | Commission/Earnings | Driver earning/commission records | DATABASE.md, schemaManifest | Proposed | TD-15/TD-14 dependency. |
| `promos` | Promo | Promo master/rules metadata | DATABASE.md, schemaManifest | Proposed | CR-001 rules TBD. |
| `promo_redemptions` | Promo/Order | Promo usage record | DATABASE.md, schemaManifest (CR-001) | Proposed | Must prevent duplicate/invalid redemption; atomicity TBD. |
| `merchants` | Merchant | Merchant master/profile | DATABASE.md, schemaManifest | Proposed (CR-001) | Actor/ownership model TBD. |
| `menu_items` | Menu | Menu items under merchant/category | DATABASE.md, schemaManifest | Proposed (CR-001) | Price/source/availability rules TBD. |
| `food_orders` | Food Order | Food-order extension/header link | DATABASE.md, schemaManifest | Proposed (CR-001) | Reuse/order model needs reconciliation. |
| `food_order_items` | Food Order Detail | Item lines for food orders | DATABASE.md, schemaManifest | Proposed (CR-001) | Price snapshot rules TBD. |
| `shipment_details` | Delivery Order Detail | Shipment/package details for Kirim | DATABASE.md, schemaManifest | Proposed (CR-001) | Prohibited items/size/weight rules TBD. |
| `notifications` | Notification | In-app/dispatch notification records | DATABASE.md, schemaManifest | Proposed/Blocked | TD-18 conditional; no external provider. |
| `complaints` | Support/Complaint | Complaint/ticket records | DATABASE.md, schemaManifest | Proposed | TD-21; workflow/SLA TBD. |
| `audit_logs` | Audit | Security/ops audit events | DATABASE.md, schemaManifest | Proposed | D-05/CR-11/CR-08 context; retention/access TBD. |
| `support_configs` | System Configuration | Support/configurable operational values | DATABASE.md, schemaManifest | Proposed | TD-22; change control needed. |
| `ratings` | Rating/Review | Rating/review records | DATABASE.md deferred + PRD mentions rating | Deferred/TBD (conflict unresolved) | PRD mencantumkan rating sebagai fitur produk, tetapi manifest menandai `ratings` deferred/INACTIVE_MVP (TD-21). Keberadaan fitur di PRD tidak otomatis memberi izin implementasi tabel/model data; status tabel/model tetap TBD sampai keputusan terkait diselesaikan. |
| `activity_flags` | Fraud/Monitoring | Suspicious activity flags | schemaManifest deferred | Deferred/TBD | TD-32. |
| `payment_attempts` | Payment | Digital payment attempt tracking | schemaManifest deferred | Deferred/TBD | TD-34/Phase 2. |
| `manager_reports` | Reporting | Optional report snapshots/materialized outputs | schemaManifest deferred | Deferred/TBD | TD-23; Manager read-only/CSV limits. |
| `service_pricing_versions` | Pricing | Versioned pricing rules | schemaManifest deferred | Deferred/TBD | TD-11. |

## 6. Data Ownership Mapping

| Data domain | System of record (candidate) | Primary writer (candidate) | Read access (candidate) | Notes |
|---|---|---|---|---|
| Identity/account/profile | Backend DB (future, gated) | Backend auth/account services | User (self), Admin (limited), System | Auth runtime deferred (OD-8-08, TD-08/09). |
| Customer profile | Backend DB | Customer via backend; Admin limited support actions (future) | Customer, Admin/Manager as authorized | Manager read-only. |
| Driver profile/availability | Backend DB | Driver via backend; Admin verification actions (future) | Driver, Admin/Manager as authorized | Verification/permission model TBD. |
| Vehicle/documents | Backend DB + secure document storage metadata | Driver upload flow (future), Admin verification | Driver (self), Admin | Actual file storage external/object storage is gated (TD-27) and not active. |
| Service catalog | Backend DB/config master (future) | Admin/governance process (future) | Customer/Driver/Admin/Manager read | No admin mutation authorized now. |
| Merchant/menu/food catalog | Backend DB | Merchant/Admin (TBD) | Customer/Admin/Manager as authorized | Merchant actor/onboarding TBD. |
| Orders/order details/status history | Backend DB | Backend order/trip services | Customer/Driver involved, Admin; Manager read-only aggregates | Ownership/visibility rules required. |
| Pricing/fare config and snapshots | Backend DB/config | Admin/System (versioned) | Customer/Driver/Admin/Manager (as authorized) | TD-11/TD-14/TD-15 unresolved. |
| Payment/transaction | Backend DB | Backend payment service; provider callbacks future | Customer/Driver/Admin/Manager as authorized | No provider active. |
| Internal OJEK Wallet (simulasi, conceptual only) | Backend DB (future, gated) | Backend wallet service (future) | User (self), Admin as authorized | Konflik sumber/TBD: domain konseptual saja. Semua top-up/penarikan/pembayaran/refund/status simulasi; tanpa uang nyata/integrasi provider aktif. Tidak ada persetujuan desain fisik/implementasi DB. |
| Promo/redemption | Backend DB | Admin creates promo (future); backend applies redemption | Customer/Admin/Manager as authorized | Abuse/rule controls TBD. |
| Commission/earnings | Backend DB | Backend calculation jobs/services | Driver (self), Admin; Manager aggregate | TD-15 TBD. |
| Rating/review | Backend DB | Customer/Driver after eligible order | Customer/Driver involved, Admin; Manager aggregate | Deferred/TBD. |
| Notification | Backend DB | System/event producers | Recipient, Admin ops | TD-18/OD-8-10. |
| Support/complaint | Backend DB | Customer/Driver create; Admin updates | Reporter, Admin; Manager aggregate only if approved | PII minimization needed. |
| Audit logs | Backend DB (append-oriented candidate) | System | Admin/authorized auditor roles; Manager only if explicitly approved | Immutability/retention policy TBD. |
| System configuration | Backend DB/config store (candidate) | Admin/System controlled process | Admin; limited read elsewhere | Change audit required. |
| Reporting/CSV exports | Derived from approved sources | System report/export process | Manager/Admin per policy | Manager read-only; CSV limited to approved screens/data (8A). |

## 7. Cross-Domain Relationships

| Relationship (candidate) | Cardinality (conceptual) | Notes |
|---|---|---|
| User to Driver profile | 1:0..1 | Only for driver role; role model TBD (TD-26). |
| Driver to Vehicles | 1:0..N | Vehicle activation rules TBD (TD-36). |
| Driver to Driver Documents | 1:0..N | Document types/status/retention TBD (TD-27). |
| Service to Orders | 1:0..N | Service must be canonical (OJEK/MOBIL/FOOD/DELIVERY). |
| Customer (User) to Orders | 1:0..N | Customer ownership required. |
| Driver to Orders/Assignments | 1:0..N | Assignment/matching rules TBD (TD-12). |
| Order to Order Status History | 1:0..N | Immutable history candidate. |
| Order to Order Offers | 1:0..N | Matching workflow candidate. |
| Order to Payment | 1:0..N (or 1:1 by policy) | TBD by payment model/TD-14/TD-34. |
| Order to Driver Earnings | 1:0..1 (candidate) | Depends on completion/commission rules. |
| Order to Promo Redemption | 1:0..1 (candidate) | Rule TBD; must be atomic if implemented. |
| User/Order to Internal OJEK Wallet Ledger (conceptual) | 1:0..N (candidate, if ever approved) | Konflik sumber/TBD. No wallet table/ledger/transaction rule approved; simulation-only boundary must remain explicit. |
| Promo to Promo Redemptions | 1:0..N | Usage limits TBD. |
| Merchant to Menu Items | 1:0..N | CR-001 food domain. |
| Order to Food Order / Food Items / Shipment Details | 1:0..1/0..N (candidate) | Needs CR-001 model reconciliation (reuse vs extension tables). |
| Order to Ratings | 1:0..N or 1:0..2 (candidate) | Depends on rating model (customer/driver). |
| Order/User to Complaints | 1:0..N | Complaint linkage scope TBD. |
| User/Order/System events to Notifications | 1:0..N | Delivery status/channel TBD. |
| Actor/Entity to Audit Logs | 1:0..N | Append-only candidate; no PII/secret payloads. |
| Config changes to Audit Logs | 1:0..N | Governance trail candidate. |

## 8. Data Lifecycle and Audit Considerations

### 8.1 Lifecycle (conceptual)

- **Create:** registration/order/payment/config records created only by authorized backend flows (future). No runtime creation authorized now.
- **Update:** state transitions must be explicit (order/payment/verification/document/promo). Manager updates are not allowed for operational data.
- **Soft delete / anonymization:** required for some personal data categories (TBD; D-02/D-05/TD-19/TD-28 context) with legal/retention review.
- **Archive/retention:** retention periods are TBD; no policy invented here.
- **Deletion:** must consider auditability, financial/legal records, and privacy obligations.

### 8.2 Audit considerations

- Audit log is a candidate supporting table (`audit_logs`) and design requirement, but not a verified operational control.
- Sensitive fields must be redacted/minimized (no secrets, OTP, token, password hash, raw credentials, unnecessary PII).
- Audit events should capture actor, action, target, timestamp, request/correlation id, and safe metadata (design candidate).
- Access to audit data must be role-limited; Manager read-only does not imply audit-admin rights.

### 8.3 Historical/consistency needs

- Preserve status history for orders/payments/verifications where business/legal/audit traceability is needed.
- Use snapshots for mutable pricing/promo/menu references in orders to prevent historical drift.
- Avoid duplicate truth for service catalog identifiers (canonical code/name).

## 9. Synthetic Data Requirements

Based on Owner-approved Synthetic Data Policy context (approval recorded in `POST_PHASE_7D_OWNER_REVIEW.md` / Phase 8 scope references): policy penggunaan data sintetis **disetujui**. However, provenance data sintetis dan bukti isolasi demo/produksi **belum terbukti** (evidence gaps remain).

| Requirement | Planning implication |
|---|---|
| Synthetic-by-default for demos/tests/docs/screenshots/seeds | Any future data fixtures for DB design validation must be synthetic/fictional, non-PII, non-operational. |
| No real personal/operational transaction data | No production exports, real phone/email/OTP/token/identity docs, or real order/payment records. |
| Provenance required before use | Any future fixture set needs source/generation/date/owner/use-scope metadata (without exposing sensitive content). Provenance is not established by policy approval alone. |
| Demo/production separation evidence required | No claim that demo data cannot enter production without artifact/environment evidence (currently not established). |
| Fit-for-purpose consistency | Seed/test data must be internally consistent for scenarios (e.g., order -> payment -> earning) but clearly synthetic. |
| PII/secrets prohibition | No credentials, OTPs, tokens, API keys, or real document numbers in fixtures/examples. |
| Labeling clarification (synthetic vs DEMO) | Data sintetis boleh diberi keterangan sintetis dalam dokumentasi, metadata, atau catatan pengujian. Data dan layar aplikasi tidak perlu diberi label "DEMO" hanya karena datanya fiktif. Label DEMO tetap digunakan untuk menjelaskan fungsi yang memang disimulasikan atau belum terintegrasi. Ini bukan klaim bahwa integrasi nyata telah aktif. |
| CSV/reporting synthetic caution | Manager CSV/export samples must be synthetic when used in demos/docs/test notes; no fabricated real-world claims. Labels in docs/metadata/test notes are allowed where useful, but app screens/data do not require a "DEMO" label solely because values are fictional. |

## 10. Open Owner Decisions

| ID | Decision / clarification needed | Why it matters for DB design |
|---|---|---|
| 8B-OD-01 | Confirm TD-16 physical-schema review package scope (entities included/excluded for first pass) | Prevents premature physical schema breadth. |
| 8B-OD-02 | Confirm canonical service identifier strategy for DB (`code` as business key vs numeric id) and naming (`Kirim` display rule) | Affects keys/FKs and contract consistency (8D-SC-OD-01/05 related). |
| 8B-OD-03 | Confirm order model for Makanan/Kirim (reuse `orders` + extension tables vs separate heads) | Major ERD shape decision. |
| 8B-OD-04 | Confirm payment model boundaries (cash-only now vs future digital attempts) and source-of-truth fields | Affects payments/payment_attempts design. |
| 8B-OD-08 | Resolve Internal OJEK Wallet scope conflict (PRD/DESIGN_FREEZE/MASTER_FEATURE_LIST MVP exclusion vs newer task-context plan for simulated internal wallet) and, if confirmed, define conceptual boundaries only | Prevents wrong assumption of approval or wrong exclusion; no table/ledger/transaction rule/schema may be decided here. |
| 8B-OD-05 | Confirm audit log retention/access policy owner (high-level) | Affects storage/immutability/indexing/compliance design. |
| 8B-OD-06 | Confirm whether `ratings` remains deferred or is brought into active conceptual scope (reconcile PRD vs manifest) | Affects ERD and migration sequencing. |
| 8B-OD-07 | Confirm Manager reporting data-source policy and snapshot/materialization stance (if any) | Affects reporting tables/views and TD-23 dependency. |
| Existing gates | TD-16/TD-17/TD17-01, TD-08/TD-09, TD-10/TD-26/TD-29, TD-11..15/18/19/21/22/23/27/28/32/34/36/37/CR001-TBD | Block physical/implementation decisions. |

## 11. Database Design Risks

| Risk | Impact | Mitigation (documentation/planning) |
|---|---|---|
| Treating draft schema/manifest as approved | Unauthorized schema commitment | Mark all schema artifacts as Proposed/TBD; keep TD-16/TD-17 gates explicit. |
| Auth/persistence coupling before TD-08/TD-09 resolved | Security/compliance defects | Keep auth tables conceptual only; no runtime/auth DB implementation. |
| Makanan/Kirim model ambiguity | Rework in orders/payments/commission | Decide order composition model before physical schema. |
| PII/secrets leaking into logs/audit/examples | Privacy/security incident | Enforce redaction/minimization and synthetic-data rules. |
| Overlapping sources of truth (catalog/pricing/status) | Data inconsistency | Define canonical keys, versioning, and history/snapshot rules. |
| Location/notification/provider scope creep | Privacy/cost/external side effects | Keep OD-8-05/OD-8-10 boundaries. |
| Manager reporting designed without TD-23 definitions | False metrics/fabricated exports | Keep reporting conceptual; require metric/source definitions. |
| Dirty worktree confusion | Misattributed artifacts | Record git status before/after and exact target file. |
| Internal OJEK Wallet source conflict | False approval or false exclusion could mislead design | Keep as conflict/TBD conceptual domain only; no schema/ledger/rule decisions; separate product-scope confirmation from DB implementation authorization. |
| driver_locations interpreted as active GPS tracking | Privacy/scope creep; OD-8-05 violation | Keep conceptual/historical-only candidate; no GPS ingestion/live tracking/operational storage in initial implementation. |

## 12. Recommended ERD Design Sequence

Sequence is documentation/design only (no implementation):

1. **Core identity & role boundary (conceptual only):** `users` + role model assumptions (TD-26) with D-01..D-05/TD-08/TD-09 constraints marked.
2. **Service catalog master:** `services` canonical model aligned to PRD/8D/constants.
3. **Customer/driver/vehicle/document profiles:** `drivers`, `vehicles`, `driver_documents` with privacy/verification boundaries.
4. **Order core & status history:** `orders`, `order_status_history` (state machine alignment, no runtime).
5. **Pricing/fare snapshot model:** conceptual pricing/version/snapshot linkage (TD-11/14/15).
6. **Payment/earnings conceptual model:** `payments`, `driver_earnings` with gated rules.
7. **CR-001 extensions:** merchants/menu/food/shipment/promo redemption model reconciliation.
8. **Support/notification/audit/config:** complaints, notifications, audit logs, support configs (gated).
9. **Reporting read models (conceptual):** Manager/Admin aggregates and CSV export source mapping (TD-23, read-only).
10. **TD-16 physical-schema review package:** consolidate decisions/TBDs before any schema approval request.

## 13. Acceptance Criteria

- [x] Domain and data needs inventoried for required domains (identity/account/profile, customer/driver, vehicle/documents, service catalog, merchant/menu/food categories, order/details, pricing/fare, payment/transaction, internal OJEK wallet simulation as conflict/TBD conceptual domain, promo, driver commission, rating/review, notification, support/complaint, admin/manager, reporting/CSV export, audit/system configuration).
- [x] Candidate entities, purpose, relationships, and expected data owners mapped.
- [x] Facts vs proposed vs TBD separated.
- [x] Historical/audit/retention/privacy/consistency considerations recorded without setting new policy.
- [x] Synthetic data requirements recorded with Owner-approved policy context separated from provenance/isolation evidence gaps (no overclaim).
- [x] Risks, open Owner decisions, and ERD sequence documented.
- [x] No source code/config/DB/schema/migration/seed/fixture/runtime changes.

## 14. Explicit Non-Authorization Statement

- This Phase 8B-01 document is documentation/planning only.
- No SQL, DDL, migration, seed, fixture, database connection, database execution, server, test, build, or deployment was performed.
- No secrets/credentials/tokens/OTP/personal data were accessed or exposed.
- TD-16 remains PROPOSED / NOT APPROVED.
- TD17-01 remains PENDING - ENVIRONMENT CONFIRMATION REQUIRED.
- TD-17 partial approvals remain limited; full DB/migration gate remains blocked/TBD as recorded.
- CR-01..CR-12 remain OPEN (CR-09/CR-10 UNASSESSED). G01-G10 remain NOT MET. D-01..D-05 unchanged. TD-08/TD-09 IMPLEMENTATION BLOCKED. Independent specialist validation PENDING.
- OD-8-06 authorizes TD-16 physical-schema review package preparation (documentation only), not schema approval and not DB implementation.
- **DATABASE INVENTORY COMPLETE - DOCUMENTATION ONLY - DATABASE CODING NOT AUTHORIZED**
