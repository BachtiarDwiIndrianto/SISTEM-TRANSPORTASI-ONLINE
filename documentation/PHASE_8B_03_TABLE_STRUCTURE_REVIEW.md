# PHASE 8B-03 - TABLE STRUCTURE REVIEW

**Project:** OJEK ONLINE  
**Phase:** 8B-03 (Database Design Review - Table Structure Review)  
**Date:** 2026-12-15  
**Mode:** READ-ONLY REPOSITORY REVIEW + DOCUMENTATION ONLY  
**Status:** TABLE STRUCTURE REVIEW COMPLETE (DOCUMENTATION) - DATABASE CODING NOT AUTHORIZED

## 1. Purpose and Boundary

This document reviews candidate table structures based on the Phase 8B-02 conceptual ERD and Phase 8B-01 inventory. It is a conceptual review only.

- No SQL, DDL, migration, physical schema, seed, fixture, DB connection, or DB activation.
- No final physical data types, sizes, precision, collation, engine, partition, or physical index design.
- No new business rules or Owner decisions invented.
- Candidate constraints/indexes are review notes only (not approved constraints).

## 2. Sources (Read-Only)

- `documentation/PHASE_8B_01_DATABASE_INVENTORY.md` (reconciled baseline)
- `documentation/PHASE_8B_02_CONCEPTUAL_ERD.md` (conceptual ERD)
- `documentation/PHASE_8_OWNER_DECISION_RECORD.md`, `PHASE_8_OWNER_SCOPE_DECISION.md`, `PHASE_8_SCOPE_AND_READINESS_PLAN.md`
- `documentation/PHASE_8A_BACKEND_FOUNDATION_PLAN.md`, `PHASE_8D_SERVICE_CATALOG_API_CONTRACT.md`
- `documentation/PRD_SistemTransportasiOnline.md`, `documentation/DATABASE.md`
- `BackEnd/src/db/schemaManifest.js` (repo fact)
- `documentation/PHASE_7D_FINAL_CONSOLIDATED_RECONCILIATION.md`, `POST_PHASE_7D_OWNER_REVIEW.md`

## 3. Gate Baseline (Unchanged)

CR-01..CR-12 OPEN (CR-09/CR-10 UNASSESSED). G01-G10 NOT MET. TD-08/TD-09 IMPLEMENTATION BLOCKED. TD-16 PROPOSED / NOT APPROVED. TD17-01 PENDING - ENVIRONMENT CONFIRMATION REQUIRED. TD-17 partial approvals limited; full DB/migration gate TBD/blocked. Independent Specialist Validation PENDING. D-01..D-05 and OD-8-01..OD-08-10 unchanged. Phase 8 technical implementation NOT AUTHORIZED.

## 4. Review Method and Rules

- Data types shown as **conceptual types** (identifier, string, enum/code, boolean, datetime, decimal/money, integer, json/text, geo-ref) only.
- "Candidate index" means a potential access-path consideration for later physical design; no physical index is approved.
- "Candidate FK" means a relationship candidate; FK enforcement/nullable/cascade behavior is TBD pending TD-16 and domain decisions.
- Manager remains read-only. CSV export remains limited to approved Manager analytics/report screens with available data (no fabricated rows/totals).
- Payment/Wallet/Location/Rating conflicts are preserved as TBD/conflict/deferred.

## 5. Candidate Table Structure Review

### A. Core Identity and Profile

#### A0. `customer_profiles` (TBD conceptual - not approved)
- **Purpose:** Possible customer-specific profile separated from `users` (if selected).
- **Candidate columns (conceptual):** `id` (PK), `user_id` (FK candidate unique), `default_contact_name` (string nullable), `address_preferences_ref` (ref/json TBD), `notification_preferences_ref` (ref/json TBD), `created_at`, `updated_at`.
- **Candidate data types:** identifier, string, ref/json, datetime.
- **Primary key candidate:** `id` surrogate (or user_id as PK candidate if 1:1 model selected).
- **Foreign key candidate:** `user_id -> users.id`.
- **Unique constraint candidate:** `user_id` (1:1) if separated.
- **Nullability considerations:** user_id required; preference fields nullable/TBD.
- **Index considerations:** user_id unique.
- **Status:** TBD (not approved).
- **Unresolved gates/decisions:** TD-16, TD-26/TD-29, privacy/retention (TD-19/28) TBD.

**Customer Profile alternative review (no Owner selection):**
- **Alternative A - keep customer attributes in `users`:** simpler 1:1 model, fewer joins, but `users` can grow with role-specific nullable fields and privacy/retention concerns mix account identity with profile preferences.
- **Alternative B - separate `customer_profiles`:** clearer separation of identity vs profile, easier role-specific evolution and selective retention/anonymization, but adds table/FK/join and requires role/profile lifecycle rules.
- **Conceptual impact:** affects ERD relation (User 1:0..1 CustomerProfile), FK ownership, privacy minimization/retention boundaries, and query paths for orders/support/notifications.
- **Decision:** TBD. No alternative selected.

#### A1. `users` (Proposed/TBD/Blocked)
- **Purpose:** Base account identity/profile anchor.
- **Candidate columns (conceptual):** `id` (PK), `role_code` (enum/code), `phone_number` (string), `email` (string), `name` (string), `account_status` (enum/code), `phone_verified_at` (datetime nullable), `email_verified_at` (datetime nullable), `password_auth_ref` (TBD; no secret stored in docs), `created_at`, `updated_at`, `deleted_or_anonymized_at` (TBD).
- **Candidate data types:** identifier, enum/code, string, datetime.
- **Primary key candidate:** `id` surrogate.
- **Foreign key candidate:** none (root).
- **Unique constraint candidate:** `phone_number` (TBD by policy), `email` (TBD), optional composite/business rules TBD.
- **Nullability considerations:** role/status required; phone/email nullability depends on D-02/registration model; verification timestamps nullable.
- **Index considerations:** role/status; phone/email lookup (only if uniqueness/privacy decisions allow).
- **Status:** Proposed/TBD/Blocked.
- **Unresolved gates/decisions:** TD-08/09, TD-26/29, D-01..D-05 boundaries, CR-01..CR-08/CR-10.

#### A2. `otp_challenges` (Proposed/Blocked)
- **Purpose:** OTP challenge lifecycle metadata (no OTP secret value).
- **Candidate columns:** `id` (PK), `user_id` (FK candidate), `channel_type` (enum/code), `purpose` (enum/code), `destination_ref_hash_or_masked` (TBD/privacy), `challenge_status` (enum/code), `attempt_count` (integer), `max_attempts` (integer/TBD), `expires_at` (datetime), `verified_at` (datetime nullable), `created_at`.
- **Types:** identifier, enum/code, string/ref, integer, datetime.
- **PK:** `id`.
- **FK candidate:** `user_id -> users.id`.
- **Unique candidate:** active challenge uniqueness per user/purpose/channel (TBD).
- **Nullability:** target refs/status/timestamps required as applicable; verified_at nullable.
- **Index considerations:** user_id + status + expires_at; cleanup/query patterns TBD.
- **Status:** Proposed/Blocked.
- **Gates:** TD-08/09, CR-10, OD-8-08; no provider integration.

#### A3. `user_sessions` (Proposed/Blocked)
- **Purpose:** Session/token lifecycle metadata (no token secret).
- **Candidate columns:** `id` (PK), `user_id` (FK candidate), `client_type` (enum/code), `session_status` (enum/code), `issued_at`, `expires_at`, `revoked_at` (nullable), `last_seen_at` (nullable), `revocation_reason` (code/text nullable).
- **Types:** identifier, enum/code, datetime, text/code.
- **PK:** `id`.
- **FK candidate:** `user_id -> users.id`.
- **Unique candidate:** token/session identifier hash (conceptual, TBD) if used.
- **Nullability:** user/status/issued/expiry required.
- **Index considerations:** user_id + status; expiry/revocation lookup.
- **Status:** Proposed/Blocked.
- **Gates:** TD-09, D-04, OD-8-08.

#### A4. `admin_profiles` (Proposed/Blocked)
- **Purpose:** Admin-specific profile/authority context.
- **Candidate columns:** `id` (PK), `user_id` (FK candidate unique), `admin_status` (enum/code), `scope_notes_ref` (TBD), `created_at`, `updated_at`.
- **Types:** identifier, enum/code, datetime.
- **PK:** `id`.
- **FK candidate:** `user_id -> users.id`.
- **Unique candidate:** `user_id`.
- **Nullability:** user_id/status required.
- **Index considerations:** user_id unique; status.
- **Status:** Proposed/Blocked.
- **Gates:** TD-10/26/29.

#### A5. `manager_profiles` (Proposed/Blocked)
- **Purpose:** Manager read-only profile context.
- **Candidate columns:** `id` (PK), `user_id` (FK candidate unique), `manager_status` (enum/code), `read_only_flag` (boolean, must align to recorded policy), `created_at`, `updated_at`.
- **Types:** identifier, enum/code, boolean, datetime.
- **PK:** `id`.
- **FK candidate:** `user_id -> users.id`.
- **Unique candidate:** `user_id`.
- **Nullability:** user_id/status/read_only required.
- **Index considerations:** user_id unique.
- **Status:** Proposed/Blocked.
- **Gates:** D-04, TD-10/26/29; Manager read-only preserved.

### B. Service Catalog and Configuration

#### B1. `services` (Proposed / partially recorded by constants)
- **Purpose:** Canonical service master.
- **Candidate columns:** `id` (PK candidate) and/or `service_code` (business key candidate), `display_name`, `service_type` (enum/code), `is_official` (boolean), `is_visible` (boolean TBD), `sort_order` (integer TBD), `created_at`, `updated_at`.
- **Types:** identifier/string code, string, enum/code, boolean, integer, datetime.
- **PK candidate:** `id` surrogate or `service_code` (decision needed).
- **FK candidates:** referenced by orders/pricing versions.
- **Unique candidate:** `service_code`; possibly `display_name` (TBD).
- **Nullability:** code/name/type required.
- **Index considerations:** code unique; visibility/sort for read list.
- **Status:** Proposed.
- **Gates/decisions:** 8B-OD-02, 8D-SC-OD-01/05, TD-16.

#### B2. `support_configs` (Proposed)
- **Purpose:** Configurable operational/support values.
- **Candidate columns:** `id`, `config_key`, `config_value_safe` (text/json/string), `value_type` (code), `status` (code), `description` (text nullable), `updated_by_user_id` (FK candidate), `created_at`, `updated_at`.
- **Types:** identifier, string/code, text/json, datetime.
- **PK:** `id`.
- **FK candidate:** `updated_by_user_id -> users.id` (admin actor model TBD).
- **Unique candidate:** `config_key` (+ environment/scope if later needed; TBD).
- **Nullability:** key/value/type/status required.
- **Index considerations:** key unique; status.
- **Status:** Proposed.
- **Gates:** TD-22, TD-10/26/29.

### C. Customer, Driver, Vehicle, Documents

#### C1. `driver_profiles` (Proposed)
- **Purpose:** Driver-specific operational/verification profile.
- **Candidate columns:** `id`, `user_id` (FK unique candidate), `verification_status`, `availability_status`, `active_vehicle_id` (FK nullable/TBD), `rating_summary_ref` (TBD/deferred), `created_at`, `updated_at`.
- **Types:** identifier, enum/code, datetime.
- **PK:** `id`.
- **FK candidates:** `user_id -> users.id`; `active_vehicle_id -> vehicles.id` (constraint timing TBD).
- **Unique candidate:** `user_id`.
- **Nullability:** user_id/verification_status required; active_vehicle nullable.
- **Index considerations:** user_id unique; verification/availability status.
- **Status:** Proposed.
- **Gates:** TD-16/17/26/27/36.

#### C2. `vehicles` (Proposed)
- **Purpose:** Driver vehicle records.
- **Candidate columns:** `id`, `driver_profile_id` (FK), `vehicle_type` (enum/code), `plate_number` (string), `brand_model` (string nullable), `color` (string nullable), `is_active` (boolean), `created_at`, `updated_at`.
- **Types:** identifier, enum/code, string, boolean, datetime.
- **PK:** `id`.
- **FK candidate:** `driver_profile_id -> driver_profiles.id`.
- **Unique candidate:** plate number uniqueness scope TBD (global vs per driver/region/policy).
- **Nullability:** driver_profile_id/type/plate required.
- **Index considerations:** driver_profile_id; active flag.
- **Status:** Proposed.
- **Gates:** TD-36.

#### C3. `driver_documents` (Proposed)

> **Owner decision record (Q-ODR-011 / 8B-DEC-011, 15 December 2026, OPTION A):** Minimal Driver document metadata and controlled private-storage references only. No sensitive document contents in logs/ordinary responses. No actual storage implementation authorized.
- **Purpose:** Driver document metadata and verification status.
- **Candidate columns:** `id`, `driver_profile_id` (FK), `document_type` (enum/code), `storage_ref` (string), `document_number_masked_or_hash` (TBD/privacy), `verification_status` (enum/code), `submitted_at`, `reviewed_at` (nullable), `reviewer_admin_user_id` (FK nullable candidate), `review_note` (text nullable).
- **Types:** identifier, enum/code, string/ref, datetime, text.
- **PK:** `id`.
- **FK candidates:** `driver_profile_id -> driver_profiles.id`; `reviewer_admin_user_id -> users.id`.
- **Unique candidate:** one active record per driver/document type (TBD).
- **Nullability:** driver/type/storage_ref/status required.
- **Index considerations:** driver_profile_id + document_type; verification_status.
- **Status:** Proposed.
- **Gates:** TD-27, D-05, privacy/retention.

#### C4. `driver_location_snapshots` (Proposed conceptual / out of initial implementation)
- **Purpose:** Historical location snapshot concept (not initial GPS ingestion/operational storage).
- **Candidate columns:** `id`, `driver_profile_id` (FK), `order_id` (FK nullable), `captured_at`, `geo_point_ref` (geo-ref), `source_type` (code, TBD), `created_at`.
- **Types:** identifier, datetime, geo-ref, code.
- **PK:** `id`.
- **FK candidates:** `driver_profile_id -> driver_profiles.id`; `order_id -> orders.id`.
- **Unique candidate:** none obvious; dedupe rule TBD.
- **Nullability:** driver_profile_id/captured_at/geo required if record exists.
- **Index considerations:** driver_profile_id + captured_at; order_id + captured_at (only if ever approved).
- **Status:** Proposed conceptual / out of initial implementation.
- **Gates:** OD-8-05, TD-28, privacy/security; no live tracking/GPS ingestion activation.

### D. Order and Order Lifecycle

#### D1. `orders` (Proposed)

> **Owner decision record (Q-ODR-004 / 8B-DEC-004, 2026-12-15, conceptual only):** Approach A selected - Shared Order Header with Service-Specific Detail Tables. `orders` is a conceptual header candidate; `food_order_details`/`food_order_items` and `shipment_details` are conceptual detail candidates. No ERD-final/physical schema/SQL/DDL/constraint/migration approval.
- **Purpose:** Core order record for all service types (model TBD for food/delivery extension).
- **Candidate columns:** `id`, `order_code` (string unique candidate), `customer_user_id` (FK), `driver_profile_id` (FK nullable), `service_id_or_code` (FK/key candidate), `order_status` (enum/code), `pickup_location_ref` (text/geo/ref), `dropoff_location_ref` (text/geo/ref), `distance_estimate_snapshot` (numeric/string TBD), `fare_total_snapshot` (money decimal conceptual), `currency_code` (string/code), `scheduled_at` (nullable), `accepted_at` (nullable), `completed_at` (nullable), `cancelled_at` (nullable), `cancel_reason_code` (nullable), `created_at`, `updated_at`.
- **Types:** identifier, string/code, enum/code, datetime, money, geo/ref.
- **PK:** `id`.
- **FK candidates:** `customer_user_id -> users.id`; `driver_profile_id -> driver_profiles.id`; `service_id_or_code -> services`.
- **Unique candidate:** `order_code`.
- **Nullability:** customer/service/status/created_at required; driver and lifecycle timestamps nullable.
- **Index considerations:** customer + created_at; driver + status; service + status; status + created_at.
- **Status:** Proposed.
- **Gates:** 8B-OD-03, TD-11/12/13/14/16/17.

#### D2. `order_status_history` (Proposed)
- **Purpose:** Immutable status transition history.
- **Candidate columns:** `id`, `order_id` (FK), `from_status` (code nullable for initial), `to_status` (code), `changed_by_user_id` (FK nullable for system), `actor_type` (code), `reason_code` (nullable), `note` (text nullable), `changed_at`.
- **Types:** identifier, code, datetime, text.
- **PK:** `id`.
- **FK candidates:** `order_id -> orders.id`; `changed_by_user_id -> users.id`.
- **Unique candidate:** none; optional dedupe guard TBD.
- **Nullability:** order_id/to_status/changed_at required.
- **Index considerations:** order_id + changed_at; to_status + changed_at.
- **Status:** Proposed.
- **Gates:** TD-12/13.

#### D3. `order_offers` (Proposed)
- **Purpose:** Driver offer/assignment attempts.
- **Candidate columns:** `id`, `order_id` (FK), `driver_profile_id` (FK), `offer_status` (code), `offered_at`, `expires_at` (nullable), `responded_at` (nullable), `response_reason_code` (nullable).
- **Types:** identifier, code, datetime.
- **PK:** `id`.
- **FK candidates:** `order_id -> orders.id`; `driver_profile_id -> driver_profiles.id`.
- **Unique candidate:** active offer uniqueness per order/driver (TBD).
- **Nullability:** order/driver/status/offered_at required.
- **Index considerations:** order_id; driver_profile_id + offer_status.
- **Status:** Proposed.
- **Gates:** TD-12; matching outside initial scope.

### E. Pricing and Fare

#### E1. `service_pricing_versions` (Deferred/TBD)

> **Owner decision record (Q-ODR-006 / 8B-DEC-006, 15 Desember 2026, OPTION A, conceptual only):** Versioned Pricing Master + immutable Fare Snapshot per order adopted as a principle. Pricing version identity/effective period and Fare Snapshot are conceptual history; no approval of tariff amounts/formula/components/discount/tax/rounding, final structure/types/PK/FK/constraint/index/nullability, versioning mechanism/retention, SQL/DDL/migration/backend implementation, or changes to payment/commission/earnings/Wallet decisions. D-25/TD-11 references remain.
- **Purpose:** Versioned pricing rules by service.
- **Candidate columns:** `id`, `service_id_or_code` (FK/key), `version_label` (string/code), `base_fare_amount` (money), `per_km_amount` (money), `per_minute_amount` (money nullable), `minimum_fare_amount` (money), `platform_fee_rule_ref` (code/json TBD), `effective_from`, `effective_to` (nullable), `status` (code), `created_by_user_id` (FK nullable), `created_at`.
- **Types:** identifier, money decimal conceptual, datetime, code/json.
- **PK:** `id`.
- **FK candidates:** service reference; creator admin user.
- **Unique candidate:** service + version/effective window (TBD).
- **Nullability:** service/amounts/effective_from/status required.
- **Index considerations:** service + effective period + status.
- **Status:** Deferred/TBD.
- **Gates:** TD-11.

#### E2. `fare_snapshots` (TBD conceptual)
- **Purpose:** Preserve pricing calculation snapshot for order/quote.
- **Candidate columns:** `id`, `order_id` (FK nullable until linked), `service_id_or_code`, `pricing_version_id` (FK nullable), `distance_km` (numeric), `duration_min` (numeric nullable), `base_amount`, `distance_amount`, `time_amount`, `discount_amount`, `total_amount`, `currency_code`, `calculated_at`, `calculation_source` (code).
- **Types:** identifier, numeric/money, code, datetime.
- **PK:** `id`.
- **FK candidates:** `order_id -> orders.id`; `pricing_version_id -> service_pricing_versions.id`.
- **Unique candidate:** one active snapshot per order stage (TBD).
- **Nullability:** totals/currency/calculated_at required.
- **Index considerations:** order_id; pricing_version_id.
- **Status:** TBD.
- **Gates:** TD-11/14/15.

### F. Payment and Earnings

#### F1. `payments` (Proposed/TBD)

> **Owner decision record (Q-ODR-005 / 8B-DEC-005, 15 Desember 2026, OPTION A, conceptual only):** `orders` carries order identity/lifecycle; `payments` and `payment_attempts` carry order-payment records/history; Q-ODR-008 has since recorded OPTION A approving conceptual Wallet scope; `wallet_accounts` and `wallet_transactions` remain wallet-domain candidates. Do not mix order-payment history with wallet mutation history. This is domain separation only - no final table/schema/PK/FK/constraint/index/type/nullability/SQL/DDL/migration/provider/real-money approval.
- **Purpose:** Payment obligation/state record.
- **Candidate columns:** `id`, `order_id` (FK), `payment_method_code` (enum/code), `payment_status` (enum/code), `amount_total` (money), `currency_code`, `provider_ref` (string nullable, non-secret), `paid_at` (nullable), `failed_at` (nullable), `failure_reason_code` (nullable), `created_at`, `updated_at`.
- **Types:** identifier, enum/code, money, datetime, string.
- **PK:** `id`.
- **FK candidate:** `order_id -> orders.id`.
- **Unique candidate:** one active payment per order (TBD; cardinality decision needed).
- **Nullability:** order/method/status/amount required.
- **Index considerations:** order_id; status; method.
- **Status:** Proposed/TBD.
- **Gates:** 8B-OD-04, TD-14/TD-34, D-25 (PRD_SistemTransportasiOnline.md; tariff-formula decision context, reference verified) context, no provider active.

#### F2. `payment_attempts` (Deferred/TBD)
- **Purpose:** Digital payment attempt/ref tracking.
- **Candidate columns:** `id`, `payment_id` (FK), `attempt_no` (integer), `attempt_status` (code), `provider_channel` (code nullable), `provider_reference` (string nullable), `requested_at`, `expires_at` (nullable), `responded_at` (nullable), `failure_reason_code` (nullable).
- **Types:** identifier, integer, code, datetime, string.
- **PK:** `id`.
- **FK candidate:** `payment_id -> payments.id`.
- **Unique candidate:** payment_id + attempt_no.
- **Nullability:** payment/status/requested_at required.
- **Index considerations:** payment_id; status + expires_at.
- **Status:** Deferred/TBD.
- **Gates:** TD-34, OD-8-10.

#### F3. `driver_earnings` (Proposed/TBD)

> **Owner decision record (Q-ODR-007 / 8B-DEC-007, 15 December 2026, OPTION A, conceptual only):** Percentage-based platform commission from an order base value (to be defined later) is the recorded basis. Driver earning remains a conceptual derivation after applicable commission/approved adjustments; historical commission/earning records must be traceable to the rules applied. No percentage, amount, formula, rounding, settlement rule, final table structure/types/PK/FK/constraint/index/nullability, SQL/DDL/migration, or implementation is approved. TD-15 remains.
- **Purpose:** Driver earning/commission record.
- **Candidate columns:** `id`, `order_id` (FK), `driver_profile_id` (FK), `gross_amount` (money), `commission_amount` (money), `net_amount` (money), `earning_status` (code), `calculated_at`, `settled_at` (nullable).
- **Types:** identifier, money, code, datetime.
- **PK:** `id`.
- **FK candidates:** `order_id -> orders.id`; `driver_profile_id -> driver_profiles.id`.
- **Unique candidate:** one earning record per order (TBD).
- **Nullability:** order/driver/amounts/status/calculated_at required.
- **Index considerations:** driver_profile_id + calculated_at; order_id unique candidate.
- **Status:** Proposed/TBD.
- **Gates:** TD-15/TD-14.

#### F4. `wallet_accounts` (Conceptual scope approved; design TBD)

> **Owner decision record (Q-ODR-008 / 8B-DEC-008, 15 December 2026, OPTION A, conceptual only):** Reason (exact): "Wallet internal diperlukan sebagai fitur sistem, dengan seluruh saldo, top-up, pembayaran, dan penarikan tetap berupa simulasi." Customer Wallet, simulated balance, simulated top-up/order payment/withdrawal, and conceptual transaction history are in scope. Wallet records remain distinct from order payment lifecycle. No schema, ledger, balance/reconciliation rule, limit, fee, refund/reversal, settlement, status catalog, idempotency/concurrency, security implementation, physical constraint, real money, or provider integration is approved.
- **Purpose:** Simulated internal wallet account container.
- **Candidate columns:** `id`, `user_id` (FK unique candidate), `wallet_status` (code), `available_balance_simulated` (money), `currency_code`, `created_at`, `updated_at`.
- **Types:** identifier, code, money, datetime.
- **PK:** `id`.
- **FK candidate:** `user_id -> users.id`.
- **Unique candidate:** `user_id`.
- **Nullability:** user/status/balance/currency required if ever approved.
- **Index considerations:** user_id unique.
- **Status:** Conceptual scope approved; schema/design TBD (Q-ODR-008 / 8B-DEC-008).
- **Gates:** 8B-OD-08; Q-ODR-008 conceptual scope recorded; no real money/provider active; no schema approval.

#### F5. `wallet_ledger_entries` (Conceptual scope approved; schema TBD)

> **Owner decision record (Q-ODR-008 / 8B-DEC-008, 15 December 2026, OPTION A):** Conceptual wallet transaction history is in scope and distinguishable from order payment lifecycle records. Candidate columns below remain unapproved design notes; no ledger schema, debit/credit rule, balance rule, status catalog, physical constraint, SQL/DDL, or implementation is approved.
- **Purpose:** Simulated wallet ledger entries (top-up/withdraw/payment/refund/adjustment).
- **Candidate columns:** `id`, `wallet_account_id` (FK), `order_id` (FK nullable), `entry_type` (code), `direction` (debit/credit code), `amount_simulated` (money), `status` (code), `reference_code` (string), `occurred_at`, `created_at`.
- **Types:** identifier, code, money, datetime, string.
- **PK:** `id`.
- **FK candidates:** `wallet_account_id -> wallet_accounts.id`; `order_id -> orders.id`.
- **Unique candidate:** reference_code (TBD).
- **Nullability:** wallet/type/direction/amount/status/occurred_at required.
- **Index considerations:** wallet_account_id + occurred_at; order_id.
- **Status:** Conceptual scope approved; schema/design TBD (Q-ODR-008 / 8B-DEC-008).
- **Gates:** 8B-OD-08; simulation-only; no implementation.

### G. Merchant, Food, Delivery Extensions

#### G1. `merchants` (Proposed, CR-001)

> **Owner decision record (Q-ODR-010 / 8B-DEC-010, 15 December 2026, OPTION A):** Merchant managed by Admin; no independent Merchant account/login in current scope. No additional Merchant permissions invented.
- **Purpose:** Merchant master.
- **Candidate columns:** `id`, `name`, `status`, `phone_contact` (string nullable), `address_ref` (text/ref nullable), `owner_user_id` (FK nullable/TBD), `created_at`, `updated_at`.
- **PK:** `id`. **FK candidate:** owner user (model TBD).
- **Unique candidate:** business registration/name rule TBD.
- **Nullability:** name/status required.
- **Index considerations:** status; name search (later).
- **Status:** Proposed/TBD.
- **Gates:** CR-001 TBDs.

#### G2. `menu_items` (Proposed, CR-001)
- **Purpose:** Merchant menu items.
- **Candidate columns:** `id`, `merchant_id` (FK), `category_ref` (string/code/FK TBD), `name`, `description` (nullable), `price_amount` (money), `is_available` (boolean), `created_at`, `updated_at`.
- **PK:** `id`. **FK candidate:** `merchant_id -> merchants.id`.
- **Unique candidate:** merchant + item name (TBD).
- **Nullability:** merchant/name/price required.
- **Index considerations:** merchant_id + is_available.
- **Status:** Proposed/TBD.
- **Gates:** CR-001.

#### G3. `food_order_details` (Proposed/TBD, CR-001; depends 8B-OD-03)
- **Purpose:** Food-specific extension for order.
- **Candidate columns:** `id`, `order_id` (FK unique candidate), `merchant_id` (FK), `merchant_note` (nullable), `food_subtotal_amount` (money), `delivery_fee_amount` (money nullable), `created_at`.
- **PK:** `id`. **FK candidates:** `order_id -> orders.id`; `merchant_id -> merchants.id`.
- **Unique candidate:** `order_id`.
- **Nullability:** order_id/merchant_id/subtotal required.
- **Index considerations:** order_id unique; merchant_id.
- **Status:** Proposed/TBD.
- **Gates:** 8B-OD-03, CR-001.

#### G4. `food_order_items` (Proposed/TBD, CR-001)
- **Purpose:** Food line items.
- **Candidate columns:** `id`, `order_id` (FK) and/or `food_order_detail_id` (FK), `menu_item_id` (FK), `item_name_snapshot`, `unit_price_snapshot` (money), `quantity` (integer), `line_total_snapshot` (money), `note` (nullable).
- **PK:** `id`. **FK candidates:** order/detail/menu item.
- **Unique candidate:** none.
- **Nullability:** refs/name/price/qty/line total required.
- **Index considerations:** order/detail id; menu_item_id.
- **Status:** Proposed/TBD.
- **Gates:** 8B-OD-03, CR-001.

#### G5. `shipment_details` (Proposed/TBD, CR-001)
- **Purpose:** Delivery (Kirim) shipment/package detail.
- **Candidate columns:** `id`, `order_id` (FK unique candidate), `sender_name_snapshot` (nullable/TBD), `recipient_name_snapshot` (nullable/TBD), `pickup_address_ref`, `dropoff_address_ref`, `item_description` (text nullable), `package_size_code` (code TBD), `weight_estimate` (numeric nullable), `delivery_note` (nullable), `created_at`.
- **PK:** `id`. **FK candidate:** `order_id -> orders.id`.
- **Unique candidate:** `order_id`.
- **Nullability:** order_id/address refs required (minimum TBD).
- **Index considerations:** order_id unique.
- **Status:** Proposed/TBD.
- **Gates:** 8B-OD-03, CR-001, TD-38.

### H. Promo and Redemption

#### H1. `promos` (Proposed)
- **Purpose:** Promo master definition.
- **Candidate columns:** `id`, `promo_code` (string), `name`, `promo_type` (code), `discount_value` (numeric/money), `currency_code` (nullable), `start_at`, `end_at`, `status` (code), `terms_ref` (text/ref), `created_by_admin_user_id` (FK nullable/TBD), `created_at`, `updated_at`.
- **PK:** `id`. **FK candidate:** creator admin.
- **Unique candidate:** `promo_code` (TBD).
- **Nullability:** code/type/value/period/status required.
- **Index considerations:** promo_code unique; status + period.
- **Status:** Proposed/TBD.
- **Gates:** CR-001 rules.

#### H2. `promo_redemptions` (Proposed, CR-001)
- **Purpose:** Promo usage record.
- **Candidate columns:** `id`, `promo_id` (FK), `order_id` (FK), `user_id` (FK), `redeemed_at`, `discount_amount_applied` (money), `status` (code), `result_reason_code` (nullable).
- **PK:** `id`. **FK candidates:** promo/order/user.
- **Unique candidate:** order_id (one redemption per order, TBD) and/or promo+user limits (TBD).
- **Nullability:** promo/order/user/redeemed_at/status required.
- **Index considerations:** promo_id; user_id; order_id unique candidate.
- **Status:** Proposed/TBD.
- **Gates:** CR-001; atomicity/abuse controls TBD.

### I. Rating and Review

#### I1. `ratings` / `rating_reviews` (Deferred/TBD, conflict unresolved)

> **Owner decision record (Q-ODR-009 / 8B-DEC-009, 15 December 2026, OPTION A):** Rating remains deferred / INACTIVE_MVP. No activation, schema, rating calculation, or fabricated rating data is approved.
- **Purpose:** Post-order feedback.
- **Candidate columns:** `id`, `order_id` (FK), `rater_user_id` (FK), `ratee_driver_profile_id` or `ratee_user_id` (FK TBD), `score` (small integer/numeric), `comment` (text nullable), `created_at`.
- **PK:** `id`. **FK candidates:** order, rater, ratee.
- **Unique candidate:** one rating per rater role per order (TBD).
- **Nullability:** order/rater/score required.
- **Index considerations:** order_id; ratee; rater.
- **Status:** Deferred/TBD (conflict unresolved).
- **Gates:** TD-21; PRD vs manifest conflict (8B-OD-06).

### J. Notification and Support

#### J1. `notifications` (Proposed/Blocked)

> **Owner decision record (Q-ODR-015 / 8B-DEC-015, 15 December 2026, OPTION A):** In-app notifications only. No external push/SMS/WhatsApp/email/provider activation.
- **Purpose:** Notification intent/delivery state.
- **Candidate columns:** `id`, `recipient_user_id` (FK), `event_type` (code), `channel` (code), `title` (string nullable), `body_summary` (text nullable), `payload_ref` (json/ref TBD), `status` (code), `sent_at` (nullable), `read_at` (nullable), `created_at`.
- **PK:** `id`. **FK candidate:** recipient user.
- **Unique candidate:** provider message id (only if ever integrated; TBD).
- **Nullability:** recipient/type/channel/status required.
- **Index considerations:** recipient_user_id + created_at; status.
- **Status:** Proposed/Blocked.
- **Gates:** TD-18, OD-8-10 (no external provider).

#### J2. `complaints` (Proposed/TBD)
- **Purpose:** Support/complaint ticket tracking.
- **Candidate columns:** `id`, `reporter_user_id` (FK), `order_id` (FK nullable), `category_code` (code), `status` (code), `description` (text), `resolution_note` (text nullable), `assigned_admin_user_id` (FK nullable), `created_at`, `updated_at`, `resolved_at` (nullable).
- **PK:** `id`. **FK candidates:** reporter, order, assigned admin.
- **Unique candidate:** none.
- **Nullability:** reporter/category/status/description required.
- **Index considerations:** reporter_user_id; order_id; status.
- **Status:** Proposed/TBD.
- **Gates:** TD-21/22, privacy.

### K. Audit and System Configuration

#### K1. `audit_logs` (Proposed)

> **Owner decision record (Q-ODR-014 / 8B-DEC-014, 15 December 2026, OPTION A):** Security and Operations are conceptual audit co-owners with clear accountability and reviewer separation. No individual appointments/retention periods/operational audit controls invented.
- **Purpose:** Append-oriented audit event record.
- **Candidate columns:** `id`, `actor_user_id` (FK nullable for system), `actor_type` (code), `action_code` (code), `target_type` (code), `target_id` (string/id), `request_id` (string nullable), `safe_metadata` (json/text limited), `created_at`.
- **PK:** `id`. **FK candidate:** actor user.
- **Unique candidate:** none.
- **Nullability:** actor_type/action/target/created_at required.
- **Index considerations:** created_at; actor_user_id; target_type+target_id.
- **Status:** Proposed.
- **Gates:** D-05, TD-22, retention/access owner TBD.

### L. Reporting and CSV Export

#### L1. `manager_reports` (Deferred/TBD, optional)
- **Purpose:** Optional materialized report snapshots for Manager/Admin reporting.
- **Candidate columns:** `id`, `report_code` (code), `period_start`, `period_end`, `generated_at`, `generated_by_user_id` (FK nullable), `snapshot_payload` (json/summary ref), `status` (code).
- **PK:** `id`. **FK candidate:** generator user.
- **Unique candidate:** report_code + period window (TBD).
- **Nullability:** report_code/period/generated_at/status required.
- **Index considerations:** report_code + period.
- **Status:** Deferred/TBD.
- **Gates:** TD-23, Manager read-only.

#### L2. `report_export_events` (TBD conceptual)
- **Purpose:** Audit/trace metadata for CSV/report exports.
- **Candidate columns:** `id`, `requested_by_user_id` (FK), `report_code` (code), `filter_summary_safe` (json/text), `row_count` (integer), `file_ref` (string nullable), `status` (code), `created_at`, `completed_at` (nullable).
- **PK:** `id`. **FK candidate:** requesting user.
- **Unique candidate:** none.
- **Nullability:** requester/report_code/status/created_at required.
- **Index considerations:** requested_by_user_id + created_at; report_code.
- **Status:** TBD.
- **Gates:** TD-10/23/26/29, 8A Manager CSV boundary.

### M. Deferred/Optional Entities (from manifest/ERD)

| Entity | Purpose | Status | Gate/Note |
|---|---|---|---|
| `payment_attempts` | Digital payment attempt tracking | Deferred/TBD | TD-34. |
| `service_pricing_versions` | Versioned pricing rules | Deferred/TBD | TD-11. |
| `manager_reports` | Optional reporting snapshots | Deferred/TBD | TD-23. |
| `ratings` | Rating/review | Deferred/TBD conflict | TD-21; PRD conflict. |
| `activity_flags` | Fraud/monitoring signals | Deferred/TBD | TD-32. |
| `wallet_accounts` / `wallet_ledger_entries` | Internal OJEK Wallet simulation (conceptual) | Conceptual scope approved; design TBD | Q-ODR-008 / 8B-DEC-008; no approval; no real money/provider. |

## 6. Cross-Cutting Review

### 6.1 Normalization / duplication risks
- Keep canonical service identity single-source (`services` / service code). Do not duplicate service names/codes across tables except snapshots where needed.
- Order pricing/payment/promo/menu references should use snapshots for historical integrity (price/name changes must not rewrite history).
- Avoid duplicate status truth: `orders.order_status` may be current-state cache candidate, but `order_status_history` is the transition record candidate; source-of-truth rule TBD.
- Wallet (if ever approved) must be ledger-based simulation concept; balance cache would be derived/controlled (no rule approved).

### 6.2 Historical snapshot consistency
- **Pricing:** store fare snapshot references on order/quote snapshot.
- **Promo:** store applied discount amount/rule snapshot in redemption.
- **Menu/food item:** store name/price snapshots in order items.
- **Payment:** store amount/method/status transitions; do not rely on mutable provider display state.
- **Commission/earning:** snapshot calculation inputs/amounts at calculation time.

### 6.3 Manager/CSV boundary impact
- Manager read-only: no table design may imply Manager mutation path.
- CSV export must expose only approved fields from approved Manager analytics/report screens with available data; no fabricated totals/rows.
- Export/report tables (if later approved) are metadata/audit support, not permission grants.

### 6.4 Privacy, retention, and audit
- No secrets/OTP/token/password/raw credential storage in review artifacts.
- Driver documents/identity/contact/location data are sensitive; minimization/masking/retention TBD.
- `driver_locations` conceptual only; OD-8-05 blocks initial GPS ingestion/live tracking/operational storage.
- Audit log must be append-oriented candidate with safe metadata and access controls TBD.

## 7. Gaps / Conflicts (Carried Forward)

- Internal OJEK Wallet: PRD/DF/MFL conflict vs newer task-context simulation plan (8B-OD-08).
- Rating: PRD includes; manifest deferred/INACTIVE_MVP TD-21 (8B-OD-06).
- Order model Makanan/Kirim unresolved (8B-OD-03).
- Payment source-of-truth/cardinality/attempt model unresolved (8B-OD-04, TD-14/TD-34).
- Service identifier/naming and Kirim/Kirim Barang display mapping unresolved (8B-OD-02).
- Auth/session/OTP persistence blocked (TD-08/09).
- Role/permission model unresolved (TD-10/26/29).
- TD-16 physical schema not approved; TD17-01 pending.

## 8. Explicit Non-Authorization Statement

- This Phase 8B-03 document is a conceptual table-structure review only.
- No SQL/DDL/migration/seed/fixture/physical schema decisions are approved.
- No DB connection/activation/execution occurred.
- No source code/config/dependency/runtime/test/build changed or run.
- TD-16 PROPOSED / NOT APPROVED; TD17-01 PENDING; TD-17 partial approvals remain limited.
- CR-01..CR-12 OPEN (CR-09/CR-10 UNASSESSED); G01-G10 NOT MET; D-01..D-05 and OD-8-01..OD-8-10 unchanged.
- **PHASE 8B-03 TABLE STRUCTURE REVIEW COMPLETE (DOCUMENTATION) - DATABASE CODING NOT AUTHORIZED**

## Current Payment Lifecycle Reconciliation — Q-ODR-032–048 (16 December 2026)

The F1/F2 candidate descriptions and their prior Proposed/TBD or Deferred/TBD labels above are historical design notes, not approved structures. Q-ODR-032–048 now establish conceptual requirements to represent multiple individually identified Payment Attempts, each with its own status/history, one completing Attempt maximum, system-validated success, separate Order/Payment lifecycle, simulated cash confirmation, pending confirmation, disputes, examination outcomes, supersession and late events. See `PHASE_8_TD16_PAYMENT_LIFECYCLE_RECONCILIATION_REPORT.md` for the reconciled lifecycle and unresolved issues.

The earlier candidate columns, keys, unique candidates and relationships are not thereby approved. No final table/field/enum/constraint/index, event-history mechanism, concurrency control, RBAC, provider integration, real-money flow, DDL, or implementation is authorized. TD-16 remains PROPOSED / NOT APPROVED.
