# PHASE 8B-02 - CONCEPTUAL ERD DESIGN

**Project:** OJEK ONLINE  
**Phase:** 8B-02 (Database Design Review - Conceptual ERD)  
**Date:** 2026-12-15  
**Mode:** READ-ONLY REPOSITORY REVIEW + DOCUMENTATION ONLY  
**Status:** CONCEPTUAL ERD COMPLETE (DOCUMENTATION) - DATABASE CODING NOT AUTHORIZED

## 1. Purpose and Boundary

This document defines a conceptual Entity Relationship Design (ERD) for OJEK ONLINE based on the reconciled Phase 8B-01 inventory and recorded project decisions. It is a design-review artifact only.

- No SQL, DDL, migration, physical schema, seed, fixture, database connection, or database activation is produced.
- No source code, backend/frontend, config, dependency, or runtime behavior is changed.
- This document does not approve implementation, does not select providers, and does not resolve Owner/TBD decisions.

## 2. Source Baseline (Read-Only)

| Source | Use in this ERD |
|---|---|
| `documentation/PHASE_8B_01_DATABASE_INVENTORY.md` | Primary baseline (domains, candidate entities, relationships, conflicts, risks). |
| `documentation/PHASE_8_OWNER_DECISION_RECORD.md` | OD-8-01..OD-8-10 boundaries (planning only, no implementation; OD-8-05 GPS/location ingestion outside initial scope; OD-8-06 TD-16 review package docs only). |
| `documentation/PHASE_8_OWNER_SCOPE_DECISION.md` / `PHASE_8_SCOPE_AND_READINESS_PLAN.md` | Phase 8B boundary and gate constraints. |
| `documentation/PHASE_8A_BACKEND_FOUNDATION_PLAN.md` | Backend system-of-record boundary; Manager read-only; CSV limited to approved Manager analytics/report screens with available data. |
| `documentation/PHASE_8D_SERVICE_CATALOG_API_CONTRACT.md` | Service Catalog canonical codes/names (OJEK/MOBIL/FOOD/DELIVERY), read-only contract boundary. |
| `documentation/PRD_SistemTransportasiOnline.md` | Product scope and conflicts (rating included in PRD; internal OJEK wallet/internal balance listed as non-active/Fase 2 in PRD section 14). |
| `documentation/DATABASE.md` | Draft conceptual schema reference (Proposed/TBD). |
| `BackEnd/src/db/schemaManifest.js` | Repo fact: core/proposed/deferred table manifest; no DDL execution allowed. |
| `documentation/PHASE_7D_FINAL_CONSOLIDATED_RECONCILIATION.md` / `POST_PHASE_7D_OWNER_REVIEW.md` | Gate/CR/TD status baseline and D-01..D-05/Synthetic Data Policy context. |

## 3. Gate and Decision Baseline (Unchanged)

- CR-01..CR-12 remain OPEN (CR-09 and CR-10 UNASSESSED).
- G01-G10 remain NOT MET.
- TD-08/TD-09 remain IMPLEMENTATION BLOCKED.
- TD-16 remains PROPOSED / NOT APPROVED.
- TD17-01 remains PENDING - ENVIRONMENT CONFIRMATION REQUIRED.
- TD-17 partial approvals remain limited; full DB/migration gate remains TBD/blocked.
- Independent Specialist Validation remains PENDING.
- D-01..D-05 remain unchanged (approved with limited meaning as recorded).
- OD-8-01..OD-8-10 remain unchanged.
- Phase 8 technical implementation remains NOT AUTHORIZED.

## 4. ERD Reading Rules

- **Conceptual only:** entities/attributes/relationships describe business meaning, not physical MySQL columns/indexes/constraints.
- **Status labels:** `Approved/Recorded` = recorded decision/boundary exists; `Proposed` = draft candidate; `Deferred` = explicitly postponed/inactive; `TBD/Blocked` = unresolved or gated.
- **No invented approvals:** if PRD, manifest, and Owner context conflict, the conflict is shown and left unresolved.
- **Security/privacy:** no secrets, OTP values, token values, password hashes, or personal data examples are included.

## 5. High-Level Domain ERD

```mermaid
erDiagram
    USER ||--o| DRIVER_PROFILE : may_have
    USER ||--o{ USER_SESSION : may_have
    USER ||--o{ OTP_CHALLENGE : may_have
    USER ||--o{ ORDER : places
    USER ||--o{ NOTIFICATION : receives
    USER ||--o{ COMPLAINT : files
    USER ||--o{ AUDIT_LOG : acts_in_optional

    DRIVER_PROFILE ||--o{ VEHICLE : owns
    DRIVER_PROFILE ||--o{ DRIVER_DOCUMENT : submits
    DRIVER_PROFILE ||--o{ ORDER_OFFER : receives
    DRIVER_PROFILE ||--o{ ORDER : fulfills
    DRIVER_PROFILE ||--o{ DRIVER_EARNING : earns
    DRIVER_PROFILE ||--o{ DRIVER_LOCATION_SNAPSHOT : reports

    SERVICE_CATALOG ||--o{ ORDER : categorizes
    SERVICE_CATALOG ||--o{ SERVICE_PRICING_VERSION : prices

    ORDER ||--o{ ORDER_STATUS_HISTORY : has
    ORDER ||--o{ ORDER_OFFER : creates
    ORDER ||--o{ PAYMENT : has
    ORDER ||--o| DRIVER_EARNING : generates
    ORDER ||--o| PROMO_REDEMPTION : uses
    ORDER ||--o| FOOD_ORDER_DETAIL : food_extension
    ORDER ||--o| SHIPMENT_DETAIL : delivery_extension
    ORDER ||--o{ FOOD_ORDER_ITEM : contains
    ORDER ||--o{ RATING_REVIEW : may_receive
    ORDER ||--o{ COMPLAINT : may_reference
    ORDER ||--o{ DRIVER_LOCATION_SNAPSHOT : may_track

    MERCHANT ||--o{ MENU_ITEM : offers
    MENU_ITEM ||--o{ FOOD_ORDER_ITEM : referenced_by

    PROMO ||--o{ PROMO_REDEMPTION : redeemed_as

    PAYMENT ||--o{ PAYMENT_ATTEMPT : may_have
    USER ||--o{ WALLET_ACCOUNT : may_have
    WALLET_ACCOUNT ||--o{ WALLET_LEDGER_ENTRY : records
    ORDER ||--o{ WALLET_LEDGER_ENTRY : may_reference

    ADMIN_PROFILE ||--o{ AUDIT_LOG : performs_optional
    SUPPORT_CONFIG ||--o{ AUDIT_LOG : config_change_may_generate
    REPORT_EXPORT_EVENT ||--o{ AUDIT_LOG : export_event_may_generate
```

*Diagram note:* This is a high-level conceptual map. Optional/deferred/conflict entities are included for visibility; inclusion does not mean approval.

## 6. Domain ERD Views

### 6.1 Identity, Account, Role, Profile

```mermaid
erDiagram
    USER {
        id PK
        role_type
        account_status
        phone_value
        email_value
        created_at
    }
    USER_SESSION {
        id PK
        user_id FK
        session_status
        issued_at
        expires_at
    }
    OTP_CHALLENGE {
        id PK
        user_id FK
        channel_type
        challenge_status
        expires_at
    }
    ADMIN_PROFILE {
        id PK
        user_id FK
        admin_status
    }
    MANAGER_PROFILE {
        id PK
        user_id FK
        read_only_flag
    }
    USER ||--o{ USER_SESSION : has
    USER ||--o{ OTP_CHALLENGE : has
    USER ||--o| ADMIN_PROFILE : may_have
    USER ||--o| MANAGER_PROFILE : may_have
```

### 6.2 Driver, Vehicle, Documents

```mermaid
erDiagram
    USER ||--o| DRIVER_PROFILE : may_have
    DRIVER_PROFILE ||--o{ VEHICLE : owns
    DRIVER_PROFILE ||--o{ DRIVER_DOCUMENT : submits
    DRIVER_PROFILE {
        id PK
        user_id FK
        verification_status
        availability_status
    }
    VEHICLE {
        id PK
        driver_profile_id FK
        vehicle_type
        plate_number
        active_flag
    }
    DRIVER_DOCUMENT {
        id PK
        driver_profile_id FK
        document_type
        verification_status
        storage_ref
    }
```

### 6.3 Service, Order, Pricing, Payment, Extensions

> **Owner decision record (Q-ODR-006 / 8B-DEC-006, 15 Desember 2026, OPTION A, conceptual only):** Pricing Master is versioned and traceable; each version has a conceptual version identity and effective period. An immutable Fare Snapshot per order records the pricing rules used when the order was created/priced. Fare history is traceable by version; later tariff changes apply to subsequent orders per future effective-period rules. Snapshot is a historical record, not a pointer to the latest tariff. No amount/formula/final structure/types/PK/FK/index/nullability/version mechanism/retention/SQL/DDL/migration/backend implementation is approved. D-25 tariff context and TD-11 dependency remain.

```mermaid
erDiagram
    SERVICE_CATALOG ||--o{ ORDER : categorizes
    USER ||--o{ ORDER : places
    DRIVER_PROFILE ||--o{ ORDER : fulfills
    ORDER ||--o{ ORDER_STATUS_HISTORY : tracks
    ORDER ||--o{ ORDER_OFFER : offers
    ORDER ||--o{ PAYMENT : records
    PAYMENT ||--o{ PAYMENT_ATTEMPT : attempts
    ORDER ||--o| FOOD_ORDER_DETAIL : extends
    ORDER ||--o| SHIPMENT_DETAIL : extends
    ORDER ||--o{ FOOD_ORDER_ITEM : includes
    ORDER ||--o| PROMO_REDEMPTION : applies
    ORDER ||--o| DRIVER_EARNING : settles
```


> **Owner decision record (Q-ODR-007 / 8B-DEC-007, 15 December 2026, OPTION A, conceptual only):** Platform commission is conceptually percentage-based on an order base value to be formally defined later. Driver earnings are conceptually derived from applicable order value after applicable commission and other formally approved adjustments. Commission and earnings are traceable to the relevant order and rules applied when established. No percentage, amount, formula, base-value definition, rounding, settlement, physical schema, or implementation is approved. TD-15 and existing earnings/commission references remain.

### 6.4 Merchant/Menu and Promo

```mermaid
erDiagram
    MERCHANT ||--o{ MENU_ITEM : offers
    ORDER ||--o{ FOOD_ORDER_ITEM : includes
    MENU_ITEM ||--o{ FOOD_ORDER_ITEM : referenced_by
    PROMO ||--o{ PROMO_REDEMPTION : redeems
    ORDER ||--o| PROMO_REDEMPTION : uses
```

### 6.5 Support, Notification, Audit, Reporting, Rating

```mermaid
erDiagram
    USER ||--o{ COMPLAINT : files
    ORDER ||--o{ COMPLAINT : references
    USER ||--o{ NOTIFICATION : receives
    ORDER ||--o{ RATING_REVIEW : receives
    USER ||--o{ RATING_REVIEW : writes
    AUDIT_LOG }o--o| USER : human_actor_optional
    AUDIT_LOG }o--o| SUPPORT_CONFIG : config_target_optional
    REPORT_EXPORT_EVENT }o--|| USER : requested_by
    REPORT_EXPORT_EVENT ||--o{ AUDIT_LOG : export_event_may_generate
```

## 7. Entity Catalog (Conceptual)

Status values: **Approved/Recorded**, **Proposed**, **Deferred**, **TBD/Blocked**.

| Entity | Domain | Purpose | Primary identifier concept | Candidate attributes (conceptual) | Status | Gates/decisions |
|---|---|---|---|---|---|---|
| User | Identity/Account/Profile | Base account for all actors | user_id (surrogate candidate) | role type, phone, email, display name, account status, verification markers, timestamps | Proposed/TBD/Blocked | D-01..D-05, TD-08/09, TD-26/29, CR-01..CR-08/CR-10 |
| User Session | Identity/Auth | Session/token lifecycle metadata | session_id | user_id, status, issued/expiry/revoked timestamps, client type/context | Proposed/Blocked | TD-09, D-04 |
| OTP Challenge | Identity/Auth | OTP challenge lifecycle metadata | otp_challenge_id | user_id/contact target, channel, purpose, status, expires_at, attempt counters (no OTP value) | Proposed/Blocked | TD-08/09, CR-10 |
| Admin Profile | Admin/Role | Admin-specific profile/operational context | admin_profile_id | user_id, status, role scope reference (TBD) | Proposed/Blocked | TD-10/26/29 |
| Manager Profile | Manager/Role | Manager read-only profile/context | manager_profile_id | user_id, read_only flag (recorded), scope reference (TBD) | Proposed/Blocked | D-04, TD-10/26/29 |
| Customer Profile (conceptual) | Customer | Customer-specific attributes if separated from User | customer_profile_id or user_id | address/preferences refs (TBD), contact prefs | TBD | TD-16, privacy/TD-28 |
| Driver Profile | Driver | Driver operational profile and verification state | driver_profile_id | user_id, verification status, availability state, active vehicle ref (TBD) | Proposed | TD-16/17/26/27/36 |
| Vehicle | Vehicle | Vehicle associated with driver | vehicle_id | driver_profile_id, vehicle type, plate number, model, active flag | Proposed | TD-36, TD-27 |
| Driver Document | Driver Documents | Document metadata and verification state | driver_document_id | driver_profile_id, document type, storage ref, verification status, reviewer note ref | Proposed | TD-27, D-05, privacy |
| Service Catalog | Service Catalog | Canonical service master | service_code (business key candidate) or service_id | code (OJEK/MOBIL/FOOD/DELIVERY), name, display metadata, visibility flag (TBD) | Proposed/Recorded (catalog constants) | OD-8-04, 8D contract, 8B-OD-02 |
| Merchant | Merchant/Food | Merchant/store master | merchant_id | name, status, contact/location refs (TBD), owner actor ref (TBD) | Proposed (CR-001) | CR001 TBDs, TD-16 |
| Menu Category (conceptual) | Food Categories | Optional grouping for menu items | menu_category_id | merchant_id, name, sort/order, status | TBD | CR-001 model TBD |
| Menu Item | Menu/Food | Sellable food item | menu_item_id | merchant_id, category ref, name, price snapshot source, availability status | Proposed (CR-001) | CR-001 TBDs |
| Order | Order | Core order/trip/food/delivery request | order_id | customer_user_id, service_code/id, driver_profile_id, status, pickup/dropoff/address refs, totals snapshot, timestamps | Proposed | TD-11..14/16/17, 8B-OD-03 |
| Order Status History | Order Lifecycle | State transition history | order_status_history_id | order_id, from/to status, actor ref (user/system), reason, timestamp | Proposed | TD-12/13, audit/retention TBD |
| Order Offer | Matching/Assignment | Offer/assignment attempt to driver | order_offer_id | order_id, driver_profile_id, offer status, expires_at, response timestamp | Proposed | TD-12, OD-8-05 scope boundary |
| Food Order Detail (extension) | Order Details/Food | Food-specific order extension | food_order_detail_id or order_id | order_id, merchant_id, delivery notes, food subtotal snapshot | Proposed/TBD | 8B-OD-03, CR-001 |
| Food Order Item | Order Details/Food | Item lines for food order | food_order_item_id | order_id/food_order_detail_id, menu_item_id, qty, unit price snapshot, line total snapshot | Proposed (CR-001) | 8B-OD-03, CR-001 |
| Shipment Detail (extension) | Order Details/Delivery | Delivery-specific package/shipment detail | shipment_detail_id or order_id | order_id, pickup/dropoff contact refs, package notes, weight/size class (TBD) | Proposed/TBD | 8B-OD-03, CR-001 |
| Service Pricing Version | Pricing/Fare | Versioned pricing rules | pricing_version_id | service_code/id, base/min/km/minute/fee values, effective period, status | Deferred/TBD | TD-11, manifest deferred |
| Fare Quote / Price Snapshot | Pricing/Fare | Snapshot used for an order/estimate | fare_snapshot_id (conceptual) | order_id or quote ref, pricing inputs, calculated totals, pricing version ref, created_at | TBD | TD-11/14/15 |
| Payment | Payment/Transaction | Payment obligation/state record | payment_id | order_id, method type, amount, status, confirmation metadata (TBD), timestamps | Proposed | TD-14/34, no provider active |
| Payment Attempt | Payment/Transaction | Attempt/ref callback tracking (digital) | payment_attempt_id | payment_id, attempt status, provider ref tokenized/TBD, expires_at | Deferred/TBD | TD-34, OD-8-10 |
| Internal OJEK Wallet Account | Internal Wallet (Simulation) | Conceptual simulated balance container | wallet_account_id | owner_user_id, balance state (simulated), status | Conceptual scope approved; design TBD | Q-ODR-008 / 8B-DEC-008; no schema/implementation approval |
| Internal OJEK Wallet Ledger Entry | Internal Wallet (Simulation) | Conceptual simulated ledger record | wallet_ledger_entry_id | wallet_account_id, entry type (topup/withdraw/payment/refund/adjustment simulated), amount, status, reference id | Conflict/TBD (conceptual only) | 8B-OD-08, no money movement/provider active |
| Promo | Promo | Promo master definition | promo_id | code/name, type, value/rule refs, validity period, status | Proposed | CR-001 TBDs |
| Promo Redemption | Promo | Promo usage record linked to order/user | promo_redemption_id | promo_id, order_id, user_id, redeemed_at, status/result | Proposed (CR-001) | CR-001, atomicity TBD |
| Driver Earning | Commission/Earnings | Driver earning/commission result | driver_earning_id | order_id, driver_profile_id, gross/net/commission amounts, status, calculated_at | Proposed | TD-15/TD-14 |
| Rating/Review | Rating/Review | Post-order feedback | rating_review_id | order_id, rater_user_id, ratee_user_id/driver_profile_id, score, comment, created_at | Deferred/TBD (conflict unresolved) | TD-21, PRD vs manifest conflict |
| Notification | Notification | Notification intent/delivery record | notification_id | recipient_user_id, type/channel, payload summary ref, status, timestamps | Proposed/Blocked | TD-18, OD-8-10 |
| Complaint | Support/Complaint | Support/complaint ticket | complaint_id | reporter_user_id, order_id (optional), category, status, description, resolution notes | Proposed | TD-21/22, privacy |
| Audit Log | Audit | Security/ops audit event | audit_log_id | actor_user_id nullable (human actor) OR system actor marker, action, target type/id, safe metadata summary, timestamp | Proposed | D-05, TD-22, retention/access TBD; actor model TBD |
| Support Config | System Configuration | Configurable support/operational values | support_config_id | config key, value (safe), status, updated_by actor ref (TBD), updated_at | Proposed | TD-22 |
| Report Export Event | Reporting/CSV Export | Metadata for approved export/report action | report_export_event_id | requested_by_user_id, report type, filter summary, row count, status, timestamp | TBD | TD-10/23/26/29, 8A CSV boundary; audit linkage Proposed/TBD |
| Driver Location Snapshot | Location (Conceptual) | Historical location snapshot concept | location_snapshot_id | driver_profile_id, order_id (optional), captured_at, geo point ref | Proposed conceptual / out of initial implementation | OD-8-05, TD-28, privacy/security |

## 8. Relationship and Cardinality Notes

| Relationship | Cardinality (conceptual) | Status | Notes |
|---|---|---|---|
| User to User Session | 1 : 0..N | Proposed/Blocked | Auth/session runtime not authorized (TD-08/09). |
| User to OTP Challenge | 1 : 0..N | Proposed/Blocked | No OTP provider integration; demo-only boundary. |
| User to Driver Profile | 1 : 0..1 | Proposed | Role model TBD (TD-26). |
| User to Admin/Manager Profile | 1 : 0..1 each | Proposed/Blocked | Role/permission model unresolved (TD-10/26/29). |
| Driver Profile to Vehicle | 1 : 0..N | Proposed | Active vehicle rule TBD (TD-36). |
| Driver Profile to Driver Document | 1 : 0..N | Proposed | Verification/retention/privacy TBD. |
| Service Catalog to Order | 1 : 0..N | Proposed/Recorded | Canonical codes OJEK/MOBIL/FOOD/DELIVERY. |
| User (Customer) to Order | 1 : 0..N | Proposed | Ownership/visibility rules required. |
| Driver Profile to Order | 1 : 0..N | Proposed | Assignment model TBD. |
| Order to Order Status History | 1 : 1..N | Proposed | History supports auditability. |
| Order to Order Offer | 1 : 0..N | Proposed | Matching outside initial implementation scope. |
| Order to Payment | 1 : 0..N (policy TBD; often 1:1) | Proposed/TBD | Source-of-truth and cardinality need decision (8B-OD-04). |
| Payment to Payment Attempt | 1 : 0..N | Deferred/TBD | Digital attempts deferred (TD-34). |
| Order to Driver Earning | 1 : 0..1 | Proposed/TBD | Depends on completion/commission rules (TD-15). |
| Order to Promo Redemption | 1 : 0..1 (candidate) | Proposed/TBD | Promo rules/atomicity TBD. |
| Promo to Promo Redemption | 1 : 0..N | Proposed | Usage limits TBD. |
| Merchant to Menu Item | 1 : 0..N | Proposed | Merchant actor model TBD. |
| Order to Food Order Detail | 1 : 0..1 | Proposed/TBD | Only for FOOD; model choice TBD (8B-OD-03). |
| Order to Shipment Detail | 1 : 0..1 | Proposed/TBD | Only for DELIVERY; model choice TBD (8B-OD-03). |
| Order/Food Detail to Food Order Item | 1 : 0..N | Proposed/TBD | Depends on 8B-OD-03. |
| Order to Rating/Review | 1 : 0..N (model TBD) | Deferred/TBD | PRD vs manifest conflict; TD-21. |
| User to Complaint / Order to Complaint | 1 : 0..N / 1 : 0..N | Proposed | Workflow/SLA/privacy TBD. |
| User to Notification | 1 : 0..N | Proposed/Blocked | No external provider active (OD-8-10). |
| User (human actor) to Audit Log | 1 : 0..N (optional) | Proposed/TBD | Human actor linkage is optional; system-initiated events may have no user actor. Actor model TBD (no FK final). |
| Audit Log to Support Config (target/context) | 0..N : 0..1 (optional, conceptual) | Proposed/TBD | Only when audit event targets a config change; not a mandatory FK. |
| Report Export Event to Audit Log | 1 : 0..N (optional, conceptual) | Proposed/TBD | Export event may generate audit entries; linkage model TBD (no FK final). |
| User to Report Export Event (requester) | 1 : 0..N | TBD | Requester must be authorized role (Manager/Admin) per policy; role model TBD. |
| User to Wallet Account | 1 : 0..1 (candidate) | Conceptual scope approved; design TBD | Q-ODR-008; no schema/rule approval. |
| Wallet Account to Wallet Ledger Entry | 1 : 0..N | Conceptual scope approved; design TBD | Simulation-only, no real money movement. |
| Order to Wallet Ledger Entry | 1 : 0..N (candidate) | Conceptual scope approved; design TBD | Wallet history distinct from order payment lifecycle; no approval. |
| Driver Profile to Driver Location Snapshot | 1 : 0..N | Conceptual/out of initial implementation | OD-8-05: no GPS ingestion/live tracking/operational storage in initial scope. |
| Order to Driver Location Snapshot | 1 : 0..N | Conceptual/out of initial implementation | Historical concept only; privacy/retention/security critical. |

## 9. Required Alternative/Conflict Evaluations

### 9.A Order Makanan dan Kirim (No Final Choice)

#### Alternative A: One `Order` + extension/detail tables
- Shape: `Order` holds common lifecycle; `Food Order Detail` + `Food Order Item` for FOOD; `Shipment Detail` for DELIVERY.
- Pros (conceptual): one order lifecycle, one payment/complaint/audit linkage path, simpler cross-service reporting.
- Cons/risks: `Order` may accumulate nullable domain-specific fields; service-specific validation complexity.
- Relation impact: common FKs (customer, driver, service, payment, history) stay centralized.
- Payment impact: one payment source of truth candidate (`Payment` linked to `Order`) remains possible.
- Status/lifecycle impact: one canonical order status history; service-specific sub-states still TBD.
- Reporting impact: easier unified reporting; domain filters needed.

#### Alternative B: Separate order heads (transport/food/delivery)
- Shape: separate heads (e.g., transport order, food order, delivery order) with shared reference patterns.
- Pros (conceptual): clearer domain boundaries and domain-specific attributes.
- Cons/risks: duplicated lifecycle/payment/report logic; harder unified reporting and cross-domain audit.
- Relation impact: payments/complaints/ratings/promos may need polymorphic links or duplicated FKs.
- Payment impact: higher risk of inconsistent payment source of truth.
- Status/lifecycle impact: multiple status machines may diverge.
- Reporting impact: more complex aggregation and CSV source mapping.

**ERD position (updated by Owner decision record):** Q-ODR-004 / 8B-DEC-004 recorded **2026-12-15** as **A - Shared Order Header with Service-Specific Detail Tables** (conceptual approach only). Candidate conceptual structure: `orders` + `food_order_details` / `food_order_items` + `shipment_details`. This is **not** ERD-final or physical-schema approval; final attributes/relations/cardinality/constraints/status/payment/pricing/earnings/refund/cancel-complete rules, PK/FK/unique/index/type/nullability, and migration remain pending review/decision.

### 9.B Internal OJEK Wallet (Conceptual scope approved; design TBD)

> **Owner decision record (Q-ODR-008 / 8B-DEC-008, 15 December 2026, OPTION A, conceptual only):** Reason (exact): "Wallet internal diperlukan sebagai fitur sistem, dengan seluruh saldo, top-up, pembayaran, dan penarikan tetap berupa simulasi." OJEK Wallet is approved as a conceptual system scope for customers. Simulated balance, simulated top-ups via bank transfer/external e-wallet methods, simulated order payments, simulated withdrawals, and conceptual wallet transaction history are included. Wallet transactions remain distinguishable from order payment lifecycle records. The balance is conceptually withdrawable, but all changes/withdrawals remain simulated. No real money, bank/QRIS/external e-wallet provider integration, gateway activation, real settlement, schema, ledger, accounting rule, status catalog, security/authorization implementation, or physical constraint is approved.

- Included as conceptual domain only because task context states planned simulated wallet capability (top-up simulation via bank transfer/e-wallet external simulation, withdrawable simulated balance, simulated transaction states). 
- Prior source conflict (PRD section 14 and DESIGN_FREEZE/MASTER_FEATURE_LIST: non-active/not in MVP) was resolved at concept level by Q-ODR-008 / 8B-DEC-008; final wallet design remains TBD and unapproved.
- Boundaries: all top-up/withdraw/payment/refund/status flows are simulation only; no real money movement; no active provider integration.
- No wallet table, ledger schema, balance rule, or transaction workflow is approved by this ERD.

### 9.C Rating (Deferred / INACTIVE_MVP)

- PRD includes rating/review as product feature.
- Repo manifest marks `ratings` as deferred/INACTIVE_MVP (TD-21).
- **Owner decision record (Q-ODR-009 / 8B-DEC-009, 15 December 2026, OPTION A):** Rating remains deferred / INACTIVE_MVP. No activation, schema, rating calculation, or fabricated rating data is approved. Presence in PRD does not authorize implementation.

### 9.D Location

- `Driver Location Snapshot` is a conceptual/historical candidate only.
- OD-8-05 keeps GPS/location ingestion and external matching outside initial scope.
- No GPS ingestion, live tracking, or operational location storage is included in initial implementation design.

### 9.E Payment

> **Owner decision record (Q-ODR-005 / 8B-DEC-005, 15 Desember 2026, OPTION A, conceptual only):** Order lifecycle and Payment lifecycle are separate. Order status is not automatically the payment status. Order Payment is a distinct domain (`payments`, `payment_attempts` as conceptual candidates). Q-ODR-008 has since recorded OPTION A approving conceptual Wallet scope; Wallet remains a distinct balance/transaction domain (`wallet_accounts`, `wallet_transactions` as conceptual candidates). Do not mix order-payment history with wallet mutation history, and do not infer lifecycle completion across domains without later approved business rules. This is not approval of final tables/schema/provider/QRIS/e-wallet/real money/ledger/settlement/refund/top-up/withdrawal.

- Concepts separated: **Payment Obligation/Record** (`Payment`), **Payment Method** (attribute/reference), **Payment Transaction State** (status lifecycle), **Payment Attempt** (deferred/TBD).
- No external provider is active/selected. QRIS/e-wallet external remain gated/TBD and simulation-only where applicable.
- `Payment Attempt` remains deferred/TBD (TD-34, OD-8-10).

## 10. Consistency Checks (8B-02 Scope)

- Aligned with 8B-01 domain inventory and conflict handling (wallet conflict, rating conflict, driver_locations conceptual only).
- Aligned with 8D Service Catalog: canonical codes OJEK/MOBIL/FOOD/DELIVERY and names Ojek/Mobil/Makanan/Kirim (naming display reconciliation still tracked as decision).
- Aligned with 8A boundary: backend system of record, API-first, Manager read-only, CSV limited to approved Manager analytics/report screens with available data.
- Aligned with Phase 8 Owner boundaries: OD-8-05 no GPS/location ingestion in initial scope; OD-8-10 no external providers/integrations selected/active.
- Gate/CR statuses preserved as recorded (no changes).

## 11. Open Issues Carried to 8B-03/8B-04

- 8B-OD-01 TD-16 scope.
- 8B-OD-02 service identifier/naming.
- 8B-OD-03 Makanan/Kirim order model.
- 8B-OD-04 payment model/source of truth.
- 8B-OD-05 audit access/retention owner.
- 8B-OD-06 ratings deferred vs active conceptual scope.
- 8B-OD-07 manager reporting source/materialization.
- 8B-OD-08 internal OJEK wallet scope conflict.

## 12. Explicit Non-Authorization Statement

- This Phase 8B-02 document is conceptual documentation only.
- No SQL/DDL/migration/seed/fixture/physical schema was created.
- No DB connection/activation/execution was performed.
- No code/config/dependency/runtime/test/build was changed or run.
- TD-16 remains PROPOSED / NOT APPROVED. TD17-01 remains PENDING. TD-17 partial approvals remain limited.
- CR-01..CR-12 remain OPEN (CR-09/CR-10 UNASSESSED). G01-G10 remain NOT MET. D-01..D-05 and OD-8-01..OD-8-10 unchanged.
- **PHASE 8B-02 CONCEPTUAL ERD COMPLETE (DOCUMENTATION) - DATABASE CODING NOT AUTHORIZED**

## Current Payment Lifecycle Reconciliation — Q-ODR-032–048 (16 December 2026)

This dated note preserves the earlier ERD as a historical snapshot and supersedes its statements that Payment Attempts are deferred/TBD at the conceptual scope/decision layer. Current requirements and interpretation are in `PHASE_8_OWNER_DECISIONS_Q_ODR_032_048_ADDENDUM.md` and `PHASE_8_TD16_PAYMENT_LIFECYCLE_RECONCILIATION_REPORT.md`.

Conceptually, an Order may have multiple individually identified Payment Attempts with separate statuses and history. At most one valid Attempt is designated to complete payment; `SUCCESS` requires system validation and Order `PAID` requires designation. Simulated cash requires Driver confirmation; otherwise payment remains `PENDING_CONFIRMATION` even when the Order is `COMPLETED`. Evidence disputes, examination outcomes, duplicate/late results, `SUPERSEDED` and `LATE_PAYMENT_EVENT` follow Q-ODR-032–048. Examination outcomes are not Attempt statuses. These are not final table names, columns, status enums, relationships, constraints, technical controls, provider flows or physical schema approval. All processing is simulation-only and no real money moves. TD-16 remains PROPOSED / NOT APPROVED; all other gates remain unchanged.
