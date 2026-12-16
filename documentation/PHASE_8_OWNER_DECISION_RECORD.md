# Phase 8 Owner Decision Record

**Project:** OJEK ONLINE  
**Phase:** 8 - Owner Scope Decisions  
**Decision date:** 2026-12-15  
**Decision authority:** Owner  
**Mode:** DOCUMENTATION-ONLY DECISION RECORDING  
**Status:** OWNER DECISIONS RECORDED - PHASE 8 PLANNING AUTHORIZED (LIMITED) - PHASE 8 IMPLEMENTATION NOT AUTHORIZED

## 1. Purpose

This record documents the explicit Owner decisions for OD-8-01 through OD-8-10, given on 15 Desember 2026, based on:
- `documentation/PHASE_8_OWNER_SCOPE_DECISION.md`
- `documentation/PHASE_8_SCOPE_AND_READINESS_PLAN.md`
- `documentation/POST_PHASE_7D_OWNER_REVIEW.md`
- Phase 7D final reconciliation and evidence register records.

This record captures scope/planning decisions only. It does not authorize Phase 8 implementation.

## 2. Exact Owner Decisions (OD-8-01 to OD-8-10)

| ID | Owner Decision | Result |
|---|---|---|
| OD-8-01 | Approve planning-only Phase 8 scope, including documentation planning 8A-8E | YES |
| OD-8-02 | Approve P-8A-MIN as candidate for separate implementation authorization proposal | LATER |
| OD-8-03 | Allow static, non-sensitive health endpoint in future P-8A-MIN scope | NO |
| OD-8-04 | First 8D API contract documentation domain | SERVICE CATALOG |
| OD-8-05 | Keep GPS/location ingestion and external matching outside initial scope | YES |
| OD-8-06 | Prioritize TD-16 physical-schema review package, documentation only | YES |
| OD-8-07 / Q-ODR-016 | Assign custodian role to coordinate TD17-01 environment confirmation | DECIDED (OPTION A, 15 December 2026): custodian Bachtiar Dwi Indrianto recorded (coordination/environment confirmation only); environment confirmation evidence PENDING |
| OD-8-08 | Keep authentication/account lifecycle implementation deferred until TD-08/TD-09 and required CR evidence are resolved | YES |
| OD-8-09 | Keep Admin/Manager implementation deferred until TD-10/TD-26/TD-29 are resolved | YES |
| OD-8-10 | Keep all external providers/integrations unselected and inactive in initial Phase 8 scope | YES |

## 3. Mandatory Interpretation

### OD-8-01 (YES)
Planning/documentation work for 8A-8E is approved.

- 8A and 8D must work iteratively.
- 8D begins with draft API contracts, starting with Service Catalog.
- 8B and 8E may proceed in parallel at conceptual/documentation level.
- No runtime implementation is authorized.

### OD-8-02 (LATER)
P-8A-MIN is not approved for implementation and is not yet authorized as a coding task.

A future proposal must receive separate explicit written Owner authorization identifying:
- exact scope;
- allowed files/modules;
- allowed activities;
- prohibited activities;
- verification criteria.

A LATER result does not permit coding, tests/build/server execution, configuration/dependency changes, database connection, authentication/session/JWT implementation, provider/integration activation, deployment, or production use.

### OD-8-03 (NO)
A static health endpoint is not approved for the future P-8A-MIN proposal at this time. Do not silently include it in an implementation scope.

### OD-8-04 (SERVICE CATALOG)
The first API contract documentation domain is Service Catalog.

This authorizes documentation/contract drafting only. It does not authorize:
- runtime endpoints;
- database access or persistence;
- authentication or authorization runtime;
- Admin-managed catalog mutations;
- pricing or operational behavior not already approved.

### OD-8-05 (YES)
GPS/location ingestion and external matching remain outside the initial Phase 8 scope.

### OD-8-06 (YES)
Prioritize TD-16 physical-schema review package as documentation-only work. This does not approve TD-16, does not authorize DDL/migration/database connection, and does not open TD-17/TD17-01.

### OD-8-07 / Q-ODR-016 (DECIDED - custodian recorded; environment confirmation PENDING)
Owner decision (Q-ODR-016, OPTION A, 15 December 2026, recorded) appoints **Bachtiar Dwi Indrianto** as TD17-01 custodian for coordination and environment confirmation only.

**May do (limited):** Coordinate TD17-01 environment confirmation steps and report evidence for review.

**Must not:** Activate database; grant or use administrative/production/credential/secret access; approve or perform schema/DDL/migration/implementation; change gate/CR/G/ISV status; fabricate environment readiness or acceptance evidence.

**Does not decide / not evidence:** Environment confirmation evidence (still PENDING and requires review), DB readiness, implementation authorization, or any gate closure.

**Follow-up action:** Custodian coordination may proceed; environment confirmation evidence must be produced and reviewed separately.

### OD-8-08 (YES)
Authentication/account lifecycle implementation remains deferred until TD-08/TD-09 and required CR evidence are resolved. D-01 through D-05 remain unchanged and limited as recorded.

### OD-8-09 (YES)
Admin/Manager implementation remains deferred until TD-10/TD-26/TD-29 are resolved. Manager read-only boundary remains unchanged.

### OD-8-10 (YES)
All external providers/integrations remain unselected and inactive in initial Phase 8 scope. No provider selection or activation by assumption.

## 4. Scope Authorized by This Record

Authorized now (documentation/planning only):
- Phase 8 planning/documentation work for 8A-8E within recorded boundaries.
- Iterative 8A/8D planning; 8D draft API contracts starting with Service Catalog.
- Parallel conceptual/documentation work for 8B and 8E where applicable.
- TD-16 physical-schema review package preparation (documentation only).

Not authorized by this record:
- Any Phase 8 implementation/coding task.
- P-8A-MIN implementation (OD-8-02 = LATER).
- Static health endpoint implementation (OD-8-03 = NO).
- Runtime endpoints, database connection/execution, DDL/migration/seed/fixture work.
- Authentication/session/JWT/password/OTP/recovery runtime implementation.
- Admin/Manager runtime implementation or permission/provisioning implementation.
- GPS/location ingestion, matching, or external provider/integration activation.
- Test/build/server/database/deployment execution as implementation authorization.

## 5. Boundaries and Unchanged Statuses

The following remain unchanged:
- D-01 through D-05: unchanged.
- CR-01 through CR-12: OPEN (CR-09/CR-10 remain UNASSESSED / NEEDS MORE EVIDENCE as previously recorded).
- G01 through G10: NOT MET.
- TD-08 and TD-09: IMPLEMENTATION BLOCKED.
- TD-16: PROPOSED / NOT APPROVED.
- TD-17 partial approvals only; TD17-01: PENDING - ENVIRONMENT CONFIRMATION REQUIRED.
- TD-10, TD-26, TD-29: unresolved.
- Independent specialist validation: PENDING.
- Phase 7C implementation: BLOCKED / NOT IMPLEMENTED (administrative closure unchanged).
- Phase 7D technical implementation: NOT AUTHORIZED.
- Phase 8 implementation: NOT AUTHORIZED.

No gate, CR status/severity, or prior Owner decision is changed by this record.

## 6. Evidence / Audit Note

- Decision source: explicit Owner approval recorded in chat on 2026-12-15 for OD-8-01 through OD-8-10.
- Recording mode: documentation-only; no technical execution.
- No secrets, credentials, tokens, OTP values, or personal data were accessed or recorded.
- No reviewer/external party was contacted.
- Worktree baseline was already dirty before this task; this record does not claim a clean worktree.

**OWNER DECISIONS RECORDED - PHASE 8 PLANNING AUTHORIZED (LIMITED) - PHASE 8 IMPLEMENTATION NOT AUTHORIZED**

## 7. Q-ODR-001 / 8B-DEC-001 Addendum (2026-12-15)

| Field | Value |
|---|---|
| Question ID | Q-ODR-001 |
| Decision ID | 8B-DEC-001 |
| Related gate | TD-16 |
| Owner Decision | **C - Bertahap** |
| Reason | Tidak ada catatan tambahan. |
| Decision date / status | 2026-12-15 / RECORDED |

**Interpretation (recorded):**
- Peninjauan paket TD-16 dilakukan secara bertahap.
- Tahap pertama berfokus pada core database scope.
- Domain tambahan ditinjau pada tahap berikutnya berdasarkan dependensi dan keputusan yang diperlukan.
- Wallet dan Rating tidak otomatis masuk ke cakupan tahap pertama.
- Keputusan ini hanya menetapkan pendekatan cakupan peninjauan, bukan menyetujui physical schema.

**Boundaries (unchanged):**
- Keputusan ini **TIDAK** memberikan persetujuan physical database schema.
- Keputusan ini **TIDAK** memberikan persetujuan SQL, DDL, atau migration.
- Keputusan ini **TIDAK** memberikan otorisasi implementasi database.
- Keputusan ini **TIDAK** menutup CR atau memenuhi gate.
- Keputusan ini **TIDAK** memberikan persetujuan otomatis Wallet atau Rating.
- TD-16 tetap **PROPOSED / NOT APPROVED**.
- TD-17 tetap **partial approvals only**; TD17-01 tetap **PENDING - ENVIRONMENT CONFIRMATION REQUIRED**.
- TD-08 / TD-09 tetap **IMPLEMENTATION BLOCKED**.
- CR-01 s.d. CR-12 tetap **OPEN** (CR-09/CR-10 UNASSESSED). G01-G10 tetap **NOT MET**.
- Phase 8 technical implementation tetap **NOT AUTHORIZED**.

**Other questions:** Q-ODR-002 s.d. Q-ODR-021 remain undecided.

**Audit note:** Documentation-only recording. No source code/config/.env/secret/database/data changes. No technical implementation performed.

## 8. Q-ODR-002 / 8B-DEC-002 Addendum (2026-12-15)

| Field | Value |
|---|---|
| Question ID | Q-ODR-002 |
| Decision ID | 8B-DEC-002 |
| Related contract/context | 8D canonical service identity (`OJEK`, `MOBIL`, `FOOD`, `DELIVERY`) |
| Owner Decision | **B - Surrogate ID** |
| Decision | Gunakan surrogate ID sebagai kandidat Primary Key dan `service_code` sebagai Unique Business Key. |
| Reason | Tidak ada catatan tambahan dari Owner. |
| Decision date / status | 2026-12-15 / RECORDED |

**Interpretation (recorded, conceptual only):**
1. Setiap layanan memiliki surrogate identifier sebagai kandidat primary key.
2. `service_code` menjadi business key kanonis yang harus unik.
3. Kode layanan yang berlaku tetap: `OJEK`, `MOBIL`, `FOOD`, `DELIVERY`.
4. `service_code` digunakan sebagai identitas bisnis/API yang stabil.
5. Keputusan ini tidak menetapkan tipe data, format ID, mekanisme sequence, nama constraint fisik, atau implementasi foreign key.

Label layanan atau cakupan empat layanan resmi tidak berubah.

**Boundaries (unchanged):**
- Keputusan ini hanya keputusan konseptual mengenai strategi identitas layanan.
- Keputusan ini **TIDAK** berarti physical database schema disetujui.
- Keputusan ini **TIDAK** berarti tipe data atau format surrogate ID telah ditetapkan.
- Keputusan ini **TIDAK** berarti SQL, DDL, constraint, atau migration disetujui.
- Keputusan ini **TIDAK** berarti implementasi database diizinkan.
- Keputusan ini **TIDAK** berarti seluruh desain relasi database disetujui.
- Keputusan ini **TIDAK** berarti CR atau gate dinyatakan selesai.
- TD-16 tetap **PROPOSED / NOT APPROVED**.
- Phase 8 technical implementation tetap **NOT AUTHORIZED**.

**Other questions:** Q-ODR-001 remains C - Bertahap (unchanged). Q-ODR-003 s.d. Q-ODR-021 remain undecided.

**Audit note:** Documentation-only recording. No source code/config/.env/secret/database/data changes. No technical implementation performed.

## 9. Q-ODR-003 / 8B-DEC-003 Addendum (2026-12-15)

| Field | Value |
|---|---|
| Question ID | Q-ODR-003 |
| Decision ID | 8B-DEC-003 |
| Related contract/context | 8D Service Catalog display label for `DELIVERY` |
| Owner Decision | **A ? Kirim** |
| Official display label | **Kirim** |
| Internal service code | `DELIVERY` (unchanged) |
| Reason | Tidak ada catatan tambahan dari Owner. |
| Decision date / status | 2026-12-15 / RECORDED |

**Interpretation (recorded):**
1. Label tampilan resmi layanan pengiriman barang adalah **Kirim**.
2. Label digunakan secara konsisten pada dokumentasi kontrak produk dan referensi tampilan aplikasi.
3. Deskripsi layanan dapat menjelaskan bahwa layanan ini digunakan untuk pengiriman barang.
4. Kode internal `DELIVERY` tetap dipertahankan.
5. Keputusan ini tidak mengubah empat layanan resmi: Ojek, Mobil, Makanan, dan Kirim.

Endpoint, nama tabel, identifier fisik, struktur database, dan implementasi aplikasi tidak diubah oleh keputusan ini.

**Boundaries (unchanged):**
- Keputusan ini hanya menyetujui label tampilan layanan.
- Keputusan ini **TIDAK** berarti perubahan service code.
- Keputusan ini **TIDAK** berarti persetujuan physical database schema.
- Keputusan ini **TIDAK** berarti persetujuan SQL, DDL, constraint, atau migration.
- Keputusan ini **TIDAK** berarti persetujuan implementasi API atau frontend.
- Keputusan ini **TIDAK** berarti otorisasi implementasi database.
- Keputusan ini **TIDAK** berarti penutupan CR atau pemenuhan gate.
- TD-16 tetap **PROPOSED / NOT APPROVED**.
- Phase 8 technical implementation tetap **NOT AUTHORIZED**.

**Other questions:** Q-ODR-001 remains C - Bertahap (unchanged). Q-ODR-002 remains B - Surrogate ID (unchanged). Q-ODR-004 s.d. Q-ODR-021 remain undecided.

**Audit note:** Documentation-only recording. No source code/config/.env/secret/database/data changes. No technical implementation performed.

## 10. Q-ODR-004 / 8B-DEC-004 Addendum (2026-12-15)

| Field | Value |
|---|---|
| Question ID | Q-ODR-004 |
| Decision ID | 8B-DEC-004 |
| Owner Decision | **A ? Shared Order Header with Service-Specific Detail Tables** |
| Decision | Gunakan satu tabel induk konseptual `orders` untuk identitas dan lifecycle pesanan, dengan tabel detail khusus sesuai domain layanan. |
| Reason | Tidak ada catatan tambahan dari Owner. |
| Decision date / status | 2026-12-15 / RECORDED |

**Interpretation (recorded, conceptual only):**
1. Satu entitas induk `orders` menjadi kandidat pusat identitas pesanan.
2. Informasi umum dan lifecycle pesanan ditempatkan secara konseptual pada entitas induk tersebut.
3. Domain Makanan menggunakan kandidat entitas detail: `food_order_details`, `food_order_items`.
4. Domain Kirim menggunakan kandidat entitas detail: `shipment_details`.
5. Tabel detail menyimpan atribut khusus domain dan tidak mencampurkan atribut Makanan dengan Kirim.
6. Struktur ini dimaksudkan untuk mendukung konsistensi pengelolaan lifecycle, pembayaran, audit, dan pelaporan secara konseptual.
7. Keputusan ini tidak otomatis menetapkan struktur tabel final atau semua relasi layanan Ojek dan Mobil.

**Still requires separate review/decision (not approved by this record):**
- atribut final setiap entitas;
- relasi dan kardinalitas final;
- optionality dan aturan integritas;
- mekanisme subtype atau detail per layanan;
- strategi status dan transisi lifecycle;
- hubungan pembayaran, pricing, earnings, dan refund;
- aturan pembatalan dan penyelesaian pesanan;
- physical primary key, foreign key, unique constraint, dan index;
- tipe data dan nullability;
- strategi migrasi dan implementasi.

**Boundaries (unchanged):**
- Keputusan ini hanya menetapkan pendekatan konseptual model Order.
- Keputusan ini **TIDAK** memberikan persetujuan ERD final.
- Keputusan ini **TIDAK** memberikan persetujuan physical database schema.
- Keputusan ini **TIDAK** memberikan persetujuan SQL, DDL, constraint, atau migration.
- Keputusan ini **TIDAK** memberikan otorisasi implementasi backend atau database.
- Keputusan ini **TIDAK** memberikan otorisasi perubahan source code.
- Keputusan ini **TIDAK** menutup CR atau memenuhi gate.
- TD-16 tetap **PROPOSED / NOT APPROVED**.
- Phase 8 technical implementation tetap **NOT AUTHORIZED**.

**Other questions:** Q-ODR-001 remains C - Bertahap (unchanged). Q-ODR-002 remains B - Surrogate ID (unchanged). Q-ODR-003 remains A - Kirim (unchanged). Q-ODR-005 s.d. Q-ODR-021 remain undecided.

**Audit note:** Documentation-only recording. No source code/config/.env/secret/database/data changes. No migration/seed/fixture/db connection/destructive test. No technical implementation performed.

## 16. Q-ODR-022–031 Addendum (16 December 2026)

**Source:** Owner decision instructions supplied in the conversation on 16 December 2026. See the full scoped transcription and reconciliation in PHASE_8_OWNER_DECISIONS_Q_ODR_022_031_ADDENDUM.md.

| Question | Decision recorded | Boundary |
|---|---|---|
| Q-ODR-022 | Core transaction scope is the basis for staged physical-schema review. | Reconciled with Q-ODR-026; does not approve TD-16 or physical schema. |
| Q-ODR-023 | Order and Payment lifecycles remain separate. | Physical relationships and lifecycle rules remain subject to review. |
| Q-ODR-024 | Complete pricing snapshot and calculation audit are required. | No field list, formula, amount, precision or implementation detail inferred. |
| Q-ODR-025 | Commission base is service value after discount; tax and non-service charges excluded. | Percentage, formula, rounding, settlement and exact service-value components remain unresolved. |
| Q-ODR-026 | Add only minimal Merchant data needed for Food transactions; Wallet, Promo, Notifications and Manager reports are not automatic Stage-1 physical-schema scope. | Merchant remains Admin-managed with no independent account or inferred CRUD permission. |
| Q-ODR-027 | No retention duration decided. | Keep duration TBD pending required advice and formal decision. |
| Q-ODR-028 | No G03 residual risk acceptance. | G03 remains NOT MET pending qualified assessment and later explicit Owner disposition. |
| Q-ODR-029 | No specialist identity or acceptance supplied. | NOT_IDENTIFIED; appointment/acceptance PENDING; validation NOT STARTED. |
| Q-ODR-030 | TD-08/09 are not opened. | Both remain BLOCKED; Q-ODR-013 deferred/BLOCKED remains in force. |
| Q-ODR-031 | G01–G10 acceptance criteria ratified. | Criteria only; not evidence, pass, or gate acceptance. All G remain NOT MET. |

**Reconciliation:** Q-ODR-022 and Q-ODR-026 together define the current Stage-1 review basis as core transactions plus minimal Merchant data needed for Food transactions. Wallet, Promo, Notifications and Manager reports are not automatically included. This does not change TD-16 status.

**Preserved status:** Q-ODR-001–021 unchanged; TD-16 PROPOSED / NOT APPROVED; TD-08/09 BLOCKED; TD17-01 PENDING; TD-17 partial approvals only; CR-01–CR-12 OPEN, CR-09/10 UNASSESSED absent separately documented valid disposition; G01–G10 NOT MET; Independent Specialist Validation PENDING; Phase 8 NOT CLOSED; technical implementation NOT AUTHORIZED.

No historical entries above are deleted or retroactively changed.

## 11. Q-ODR-005 / 8B-DEC-005 Addendum (15 Desember 2026)

| Field | Value |
|---|---|
| Question ID | Q-ODR-005 |
| Decision ID | 8B-DEC-005 |
| Owner Decision | **A ? Pisahkan lifecycle Order dan Payment; pembayaran pesanan dan Wallet menjadi domain transaksi berbeda** |
| Status | RECORDED |
| Decision date | 15 Desember 2026 |
| Reason | Memisahkan lifecycle pesanan, pembayaran pesanan, dan transaksi Wallet agar status, pencatatan, serta tanggung jawab setiap domain tidak tercampur. |

**Meaning recorded (conceptual):**
1. Lifecycle Order dan Payment merupakan dua lifecycle yang terpisah.
2. Status pesanan tidak boleh dianggap otomatis sama dengan status pembayaran.
3. Pembayaran pesanan menjadi domain tersendiri.
4. Wallet, apabila cakupan fiturnya kelak diratifikasi melalui Q-ODR-008, menjadi domain saldo dan transaksi tersendiri.
5. Riwayat pembayaran pesanan tidak dicampur dengan riwayat mutasi Wallet.
6. Perubahan status pada satu domain tidak boleh diasumsikan otomatis menyelesaikan lifecycle domain lainnya tanpa aturan bisnis yang nantinya disetujui.

**Conceptual entity candidates (domain separation only, not final table approval):**

| Domain | Candidate entity | Responsibility boundary |
|---|---|---|
| Order | `orders` | Identitas dan lifecycle pesanan |
| Order Payment | `payments` | Catatan pembayaran pesanan |
| Order Payment | `payment_attempts` | Riwayat percobaan pembayaran pesanan |
| Wallet | `wallet_accounts` | Kandidat akun dan saldo Wallet |
| Wallet | `wallet_transactions` | Kandidat riwayat transaksi Wallet |

**Decision boundaries (not approved by this record):**
- Aktivasi/implementasi metode pembayaran QRIS dan e-wallet.
- Integrasi payment gateway atau penyedia pembayaran eksternal.
- Perpindahan uang sungguhan.
- Aktivasi fitur Wallet.
- Persetujuan final cakupan Wallet (tetap jalur Q-ODR-008).
- Struktur ledger, aturan akuntansi, perhitungan saldo, settlement, refund, top-up, withdrawal.
- Tipe data, primary key, foreign key, constraint, index, struktur fisik database.
- SQL, DDL, migration, seed, fixture, implementasi backend.

Seluruh transaksi demo tetap simulasi/mock, tanpa uang sungguhan dan tanpa integrasi provider nyata.

**Gates/status unchanged:** TD-16 PROPOSED / NOT APPROVED; TD17-01 PENDING; TD-17 partial approvals only; TD-08/TD-09 BLOCKED; CR-01..CR-12 OPEN (CR-09/CR-10 UNASSESSED); G01-G10 NOT MET; Independent Specialist Validation PENDING; Phase 8 technical implementation NOT AUTHORIZED.

**Other questions:** Q-ODR-001..Q-ODR-004 unchanged. Q-ODR-008 has been recorded as OPTION A for conceptual Wallet scope. Q-ODR-006..Q-ODR-021 remain undecided except where a formal recorded decision already exists in this record.

**Audit note:** Documentation-only recording. No source code/config/.env/secret/database/data changes. No migration/seed/fixture/db connection/destructive test. No technical implementation performed.

## 17. Q-ODR-032–048 Addendum — Payment and Cash Lifecycle (16 December 2026)

**Source:** Owner decisions provided for Phase 8 Sprint 6A on 16 December 2026. Full decision consolidation: `PHASE_8_OWNER_DECISIONS_Q_ODR_032_048_ADDENDUM.md`.

| Question | Recorded decision | Boundary / unresolved detail |
|---|---|---|
| Q-ODR-032 | Attempt `SUCCESS` follows system validation. Order `PAID` follows designation of one valid completing Attempt. At most one completing Attempt; other attempts do not inherit `SUCCESS`. Cash has separate completion confirmation; all behavior is internal simulation. | Evidence standard, status catalog and physical enforcement remain TBD. |
| Q-ODR-033 | Driver confirms receipt of simulated cash; system records the confirmation. A valid confirmed cash Attempt may complete payment. No real money movement. | Confirmation evidence and retention details TBD. |
| Q-ODR-034 | Order `COMPLETED` does not mean Payment `PAID`; absent Driver confirmation Payment remains `PENDING_CONFIRMATION`. Lifecycles stay separate. | Physical status ownership remains TBD. |
| Q-ODR-035 | Admin may inspect unconfirmed cash, record result/reason, and cannot set `PAID` without evidence; action is audited. | Admin authority, evidence policy, audit controls and RBAC TBD. |
| Q-ODR-036 | Unclear/conflicting evidence is `DISPUTED`, neither `PAID` nor `FAILED`; no automatic `PAID`; changes need reason, evidence and audit. | State placement not fixed. |
| Q-ODR-037 | Examiner gathers/assesses evidence and recommends. Separately authorized Admin reviews and approves/rejects; examiner cannot solely approve own examination. | Roles, delegation and granular RBAC await security review. |
| Q-ODR-038 | Rejected recommendation leaves dispute `DISPUTED`; examiner receives reason and may continue/resubmit. No automatic `PAID`/`FAILED`. | Mechanism and permissions TBD. |
| Q-ODR-039 | Dispute records examination start; an approved future policy sets deadline; delay escalates; expiry does not resolve dispute. | Duration and escalation policy TBD. |
| Q-ODR-040 | `CONFIRMED_PAID`, `CONFIRMED_UNPAID`, `INCONCLUSIVE` are examination outcomes, not Attempt statuses. | Mapping is governed separately by Q-ODR-041. |
| Q-ODR-041 | `CONFIRMED_PAID` permits cash Attempt `SUCCESS` after authorized approval and system validation. `CONFIRMED_UNPAID` makes Attempt unsuccessful and does not settle Order. `INCONCLUSIVE` leaves Payment `DISPUTED`. Order `PAID` still requires one completing Attempt. | Exact unsuccessful status and state mapping TBD. |
| Q-ODR-042 | Resolved dispute may reopen for material new evidence or proven examination error with authorized approval; preserve reasons, evidence and prior history. | Reopen state and evidence criteria TBD. |
| Q-ODR-043 | One completing Attempt per Order. Multiple successes are exceptions; other Attempts are reviewed, no double settlement/count and no automatic refund. | Exception and refund/accounting disposition TBD. |
| Q-ODR-044 | First valid Attempt successfully validated is completing Attempt; other successes enter exception review; selection is consistent and recorded. | Reliable validation ordering design TBD. |
| Q-ODR-045 | Equal validation times are resolved by unique internal record-order identity, consistently and without arbitrary alteration. | Identity generation and enforcement TBD. |
| Q-ODR-046 | No new Attempt starts after Order `PAID`; late result from pre-existing Attempt is retained and successful result goes to exception review; completing Attempt is not auto-replaced. | Technical prevention and exception handling TBD. |
| Q-ODR-047 | Other pending Attempts become `SUPERSEDED` after settlement and cease to be active; retain original history and review late successes as exceptions. | State/history representation TBD. |
| Q-ODR-048 | Late success on `SUPERSEDED` is recorded as `LATE_PAYMENT_EVENT`, without silently overwriting `SUPERSEDED`; exception review; no automatic Order settlement or replacement; audit all actions. | Event storage, audit controls and disposition TBD. |

**Consistency:** Q-ODR-032–048 are mutually reconciled in the dated payment lifecycle report. `SUCCESS` alone does not imply Order `PAID`; `DISPUTED` is neither paid nor failed; examination results are not Attempt statuses; `SUPERSEDED` remains historical when a separate late event is recorded. All activity remains simulated. No provider, money movement, final schema, role/RBAC design or implementation is approved.

**Preserved status:** TD-16 PROPOSED / NOT APPROVED; TD-08/09 BLOCKED; TD17-01 PENDING; TD-17 PARTIAL APPROVALS ONLY; CR-01–CR-12 OPEN; CR-09/CR-10 UNASSESSED; G01–G10 NOT MET; Independent Specialist Validation PENDING; Phase 8 NOT CLOSED; Technical Implementation NOT AUTHORIZED.

## 12. Q-ODR-006 / 8B-DEC-006 Addendum (15 Desember 2026)

| Field | Value |
|---|---|
| Question ID | Q-ODR-006 |
| Decision ID | 8B-DEC-006 |
| Related references | D-25 (tariff context), TD-11 |
| Owner Decision | **A ? Versioned Pricing Master + Immutable Fare Snapshot per Order** |
| Status | RECORDED |
| Decision date | 15 Desember 2026 |
| Reason | Riwayat tarif perlu dapat ditelusuri dan harga pesanan yang telah terbentuk harus tetap konsisten dengan aturan tarif yang berlaku ketika pesanan dibuat. |

**Meaning recorded (conceptual):**
1. Pricing Master menyimpan aturan tarif sebagai versi yang dapat ditelusuri.
2. Setiap versi aturan tarif memiliki identitas versi dan informasi masa berlaku secara konseptual.
3. Ketika pesanan dibuat dan harga dihitung, sistem mencatat Fare Snapshot yang merepresentasikan aturan tarif yang digunakan.
4. Fare Snapshot pesanan yang sudah terbentuk bersifat immutable secara konseptual: perubahan Pricing Master tidak mengubah snapshot pesanan sebelumnya.
5. Riwayat harga pesanan harus dapat ditelusuri berdasarkan versi aturan tarif yang digunakan.
6. Perubahan tarif berlaku untuk pesanan berikutnya sesuai aturan masa berlaku yang kelak ditetapkan.
7. Snapshot merupakan catatan historis harga dan aturan yang diterapkan, bukan sekadar referensi ke tarif terbaru.

**Decision boundaries (not approved by this record):**
- Nominal tarif untuk Ojek, Mobil, Makanan, atau Kirim.
- Formula tarif, komponen biaya, biaya minimum, biaya tambahan, diskon, pajak, atau pembulatan.
- Struktur final Pricing Master atau Fare Snapshot.
- Tipe data, PK, FK, unique constraint, index, nullability, atau relasi fisik.
- Strategi teknis versioning, penomoran versi, atau mekanisme aktivasi versi.
- Strategi penyimpanan dan retensi snapshot secara fisik.
- SQL, DDL, migration, seed, fixture, atau implementasi backend.
- Perubahan keputusan payment, commission, earnings, atau Wallet.

Tidak ada nominal, formula, atau contoh tarif yang ditambahkan sebagai keputusan Owner.

**Consistency:** Q-ODR-004 stays Shared Order Header with Service-Specific Detail Tables (conceptual). Q-ODR-005 stays Order/Payment lifecycle separation (conceptual). This record does **not** establish final physical relations between `orders`, Pricing Master, Fare Snapshot, `payments`, or other entities. Q-ODR-007 (commission/earnings) remains undecided. Q-ODR-008 has since been recorded as OPTION A (conceptual Wallet scope only).

**Gates/status unchanged:** TD-16 PROPOSED / NOT APPROVED; TD17-01 PENDING; TD-17 partial approvals only; TD-08/TD-09 BLOCKED; CR-01..CR-12 OPEN (CR-09/CR-10 UNASSESSED); G01-G10 NOT MET; Independent Specialist Validation PENDING; Phase 8 technical implementation NOT AUTHORIZED.

**Other questions:** Q-ODR-001..Q-ODR-005 unchanged. Q-ODR-007..Q-ODR-021 remain undecided except where a formal recorded decision already exists in this record.

**Audit note:** Documentation-only recording. No source code/config/.env/secret/database/data changes. No migration/seed/fixture/db connection/destructive test. No technical implementation performed.

## 13. Q-ODR-007 / 8B-DEC-007 Addendum (15 December 2026)

| Field | Value |
|---|---|
| Question ID | Q-ODR-007 |
| Decision ID | 8B-DEC-007 |
| Related references | TD-15, existing driver earnings/commission decision references |
| Owner Decision | **A - Percentage-Based Platform Commission from Order Base Value** |
| Status | RECORDED |
| Decision date | 15 December 2026 |
| Reason (exact) | "Saya memilih model persentase agar komisi lebih fleksibel mengikuti nilai pesanan." |

**Meaning recorded (conceptual):**
1. Platform commission is conceptually calculated using a percentage-based model.
2. The calculation uses an order base value that must be formally defined in a later design decision.
3. Driver earnings are conceptually derived from the applicable order value after applicable platform commission and other formally approved adjustments.
4. Commission and driver earnings must be traceable to the relevant order and applicable calculation rules.
5. Historical earnings and commission records must remain traceable to the rules applied when they were established.
6. This decision does not establish actual percentages, monetary amounts, calculation formulas, rounding rules, or settlement rules.

**Explicitly pending (not decided by this record):**
- Commission percentage.
- Definition and components of the order base value.
- Whether service fees, delivery fees, discounts, promotions, taxes, or other adjustments are included or excluded.
- Rounding and precision rules.
- Cancellation and refund treatment.
- Driver earnings adjustment rules.
- Cash settlement and payment settlement procedures.
- Commission versioning and effective-date implementation details.

**Decision boundaries (not approved by this record):**
- Actual commission percentage, monetary amount, calculation formula, rounding rule, or settlement rule.
- Final physical structure/types/PK/FK/constraint/index/nullability.
- SQL, DDL, migration, seed, fixture, or backend implementation of fare/commission/earnings/settlement.
- Changes to Q-ODR-001..Q-ODR-006, including the separate pricing snapshot decision (Q-ODR-006).

**Consistency:** Q-ODR-004 remains Shared Order Header with Service-Specific Detail Tables (conceptual). Q-ODR-005 remains Order/Payment lifecycle separation (conceptual). Q-ODR-006 remains Versioned Pricing Master + Immutable Fare Snapshot per Order (conceptual). This record does **not** establish final physical relations between `orders`, Fare Snapshot, `payments`, driver earnings, commission records, or other entities. Q-ODR-008 has been recorded as OPTION A (conceptual scope only). Q-ODR-009..Q-ODR-021 remain undecided.

**Gates/status unchanged:** TD-16 PROPOSED / NOT APPROVED; TD17-01 PENDING; TD-17 partial approvals only; TD-08/TD-09 BLOCKED; CR-01..CR-12 OPEN (CR-09/CR-10 UNASSESSED); G01-G10 NOT MET; Independent Specialist Validation PENDING; Phase 8 technical implementation NOT AUTHORIZED.

**Audit note:** Documentation-only recording. No source code/config/.env/secret/database/data changes. No migration/seed/fixture/db connection/destructive test. No technical implementation performed.

## 14. Q-ODR-008 / 8B-DEC-008 Addendum (15 December 2026)

| Field | Value |
|---|---|
| Question ID | Q-ODR-008 |
| Decision ID | 8B-DEC-008 |
| Related references | OD-8-10, 8B-DEC-005, TD-17 |
| Owner Decision | **A - Approve OJEK Wallet as a conceptual system scope** |
| Status | RECORDED |
| Decision date | 15 December 2026 |
| Reason (exact) | "Wallet internal diperlukan sebagai fitur sistem, dengan seluruh saldo, top-up, pembayaran, dan penarikan tetap berupa simulasi." |

**Approved conceptual scope:**
1. Internal OJEK Wallet for customers.
2. Simulated wallet balance.
3. Simulated top-ups through bank transfer and external e-wallet methods.
4. Simulated order payments using internal Wallet.
5. Simulated wallet withdrawals.
6. Conceptual wallet transaction history.
7. Wallet transactions must remain distinguishable from order payment lifecycle records.

The wallet balance is conceptually withdrawable, but all balance changes and withdrawals remain simulated.

**Strict simulation boundary (not approved by this record):**
- No real money movement.
- No real bank transfer integration.
- No real QRIS integration.
- No real external e-wallet provider integration.
- No payment gateway activation.
- No real withdrawal or settlement.
- No real financial account or banking credentials.
- No real payment transaction processing.

No external financial provider is operational by this decision.

**Explicitly pending (not decided by this record):**
- Wallet ledger schema and wallet account schema.
- Debit/credit accounting rules.
- Balance consistency and reconciliation rules.
- Top-up limits and withdrawal limits.
- Administrative fees.
- Refund rules and transaction reversal rules.
- Settlement rules.
- Payment and wallet transaction status catalogs.
- Idempotency and concurrency implementation.
- Security controls and authorization implementation.
- Physical database relationships or constraints.

**Decision boundaries:** This record ratifies conceptual product scope only. It does **not** approve wallet schema/ledger, financial integrations, real-money processing, settlement, implementation, or any change to TD/CR/gate statuses. It does not approve a physical database schema, SQL/DDL, migration, seed/fixture, backend implementation, or financial transaction records.

**Consistency:** Q-ODR-001..Q-ODR-007 remain unchanged in meaning. Q-ODR-005 keeps Order and Payment lifecycles separate; this decision makes the previously conditional Wallet domain an approved conceptual scope, still distinct from order payment lifecycle records. Q-ODR-009..Q-ODR-021 remain undecided.

**Gates/status unchanged:** TD-16 PROPOSED / NOT APPROVED; TD17-01 PENDING; TD-17 partial approvals only; TD-08/TD-09 BLOCKED; CR-01..CR-12 OPEN (CR-09/CR-10 UNASSESSED); G01-G10 NOT MET; Independent Specialist Validation PENDING; Phase 8 technical implementation NOT AUTHORIZED.

**Audit note:** Documentation-only recording. No source code/config/.env/secret/database/data changes. No migration/seed/fixture/db connection/destructive test. No technical implementation performed.

## 15. Q-ODR-009..Q-ODR-021 Addendum (15 December 2026)

| Field | Value |
|---|---|
| Question IDs | Q-ODR-009 through Q-ODR-021 |
| Decision IDs | 8B-DEC-009, 8B-DEC-010, 8B-DEC-011, 8B-DEC-012, 8B-DEC-013, 8B-DEC-014, 8B-DEC-015, 8B-DEC-016/TD17-01 appointment, 8B-DEC-017, 8B-DEC-019, 8B-DEC-020, 8B-DEC-022, 8B-DEC-021 |
| Status | RECORDED |
| Decision date | 15 December 2026 |
| Owner reason (exact, package) | "Saya menyetujui paket rekomendasi Q-ODR-009 sampai Q-ODR-021 dengan tetap mempertahankan seluruh batasan, dependensi, dan gate implementasi." |

| Question | Owner Choice | Decision Subject | Key boundaries (recorded) |
|---|---|---|---|
| Q-ODR-009 | OPTION A | Rating remains deferred / INACTIVE_MVP | No activation, schema, rating calculation, or fabricated rating data. |
| Q-ODR-010 | OPTION A | Merchant managed by Admin; no independent Merchant account in current scope | No independent Merchant account/login; no additional permissions invented. |
| Q-ODR-011 | OPTION A | Minimal Driver document metadata and controlled private-storage references | No sensitive contents in logs/ordinary responses; no actual storage implementation. |
| Q-ODR-012 | OPTION A | Four primary roles: Customer, Driver, Admin, Manager read-only | Manager read-only for operational data; no permission/access middleware implementation. |
| Q-ODR-013 | OPTION A | Authentication lifecycle remains deferred / BLOCKED | Owner selected A (not B). No auth design/password/OTP/session/credential runtime work. |
| Q-ODR-014 | OPTION A | Security and Operations as audit co-owners with clear accountability and reviewer separation | Conceptual only; no individual appointments, retention periods, or operational audit controls invented. |
| Q-ODR-015 | OPTION A | In-app notifications only | No external push/SMS/WhatsApp/email/provider activation. |
| Q-ODR-016 | OPTION A | Assign TD17-01 custodian: Bachtiar Dwi Indrianto | Coordination/environment confirmation only. No DB activation/admin/credential/secret/production access/schema/DDL/migration/implementation/gate change. No fabricated acceptance/environment-readiness evidence. |
| Q-ODR-017 | OPTION A | Query-on-demand reporting | Manager CSV limited to actual/available/permitted data for approved MGR-003, MGR-004, MGR-005, MGR-006, MGR-007, MGR-010 when implemented/available. No fabricated rows/totals/metrics; no materialized reporting infrastructure implementation. |
| Q-ODR-018 | OPTION A | Establish privacy lifecycle policy framework before implementation | Covers collection, purpose/use, access, storage, retention, deletion, accountability. No retention durations or legal/compliance approval claimed. |
| Q-ODR-019 | OPTION A | Prepare synthetic-data provenance and isolation evidence package | Covers provenance, separation from real personal/financial data, test-data isolation, traceability. No false claims of real transactions/integrations. Synthetic business data not labeled DEMO solely because synthetic; simulated functionality still disclosed. |
| Q-ODR-020 | OPTION A | Proceed with independent specialist reviewer appointment | Reviewer identity supplied as "-" is NOT YET IDENTIFIED / PENDING. Acceptance PENDING. Actual independent validation PENDING. No appointment/validation claimed; no CR closed; no G01-G10 change. |
| Q-ODR-021 | OPTION A | Dependency-based readiness sequence; independent documentation tasks may proceed in parallel | TD17-01 depends on custodian coordination and environment confirmation. TD-16/TD-17 remain subject to evidence/review/approval. No technical implementation auto-authorized. |

**Q-ODR-020 recording rule (explicit):** "-" is not a reviewer identity. Decision to proceed is recorded; reviewer identity, acceptance, and actual validation remain PENDING. This does not close CRs, satisfy G01-G10, or constitute independent validation.

**Q-ODR-013 recording rule (explicit):** Owner selected OPTION A (deferred/BLOCKED). Previously recommended Option B was not selected and is not substituted.

**Consistency:** Q-ODR-001..Q-ODR-008 remain unchanged in meaning and retain their recorded reasons. Q-ODR-009..Q-ODR-021 are now recorded as OPTION A per this package. No additional Owner decisions inferred.

**Gates/status unchanged:** CR-01..CR-12 OPEN; CR-09/CR-10 UNASSESSED; G01-G10 NOT MET; TD-08/TD-09 BLOCKED; TD-16 PROPOSED / NOT APPROVED; TD17-01 remains pending/readiness (custodian recorded for coordination only; environment confirmation evidence still required and reviewed); TD-17 partial approvals only; Independent Specialist Validation PENDING; Phase 8 technical implementation NOT AUTHORIZED.

**Audit note:** Documentation-only recording. No source code/config/.env/secret/database/data changes. No migration/seed/fixture/db connection/destructive test. No technical implementation performed.
