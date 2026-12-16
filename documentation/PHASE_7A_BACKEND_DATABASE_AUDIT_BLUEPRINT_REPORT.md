# Phase 7A: Backend & Database Audit and Blueprint

**Project:** OJEK ONLINE
**Tanggal audit:** 13 Desember 2026
**Cakupan:** `BackEnd/`, `documentation/DATABASE.md`, kontrak API, dan kebutuhan integrasi empat frontend
**Mode:** Audit dan blueprint READ-ONLY. Tidak ada perubahan backend, schema, migrasi, frontend, API, dependency, gate, atau dataset.
**Keputusan akhir:** **BLOCKED untuk implementasi Phase 7B sampai pemilik meninjau laporan ini dan menyelesaikan keputusan yang tercantum di Bagian 11.** Blueprint arsitektur boleh direview, tetapi bukan persetujuan teknologi, schema, migrasi, atau integrasi.

---

## 1. Ringkasan Eksekutif

Repository memiliki fondasi backend Node.js/Express yang rapi dan dokumentasi kontrak yang luas, tetapi belum memiliki layanan domain yang benar-benar terhubung ke database. Kondisi objektif saat audit:

- Backend berjalan sebagai modular monolith Express 5 (ESM) dengan entry `src/server.js`. Dependency runtime hanya `cors`, `dotenv`, `express`, dan `helmet`.
- 19 modul domain terdaftar di bawah `/api/v1`, tetapi hampir seluruh route bisnis berakhir di handler gate (501/422/403) atau permission default-deny. Yang benar-benar mengembalikan data hanya health check dan beberapa respons katalog/konfigurasi statis.
- Database selalu fail-closed. `createDatabaseClient()` mengembalikan `active: false` dan semua operasi `query`, `withTransaction`, dan `runMigrations` melempar 501. Tidak ada driver MySQL, ORM, migration tool, file DDL, atau migration file.
- `DB_ENABLED=false` pada `.env.example`. Tidak ditemukan `BackEnd/.env`. MySQL lokal 8.0.30 terpasang, tetapi tidak terdeteksi service atau listener port 3306/3307 saat audit. Ini pemeriksaan mesin lokal, bukan bukti kondisi lingkungan lain.
- Empat frontend belum terhubung ke backend. Pelanggan dan Driver memakai repository demo lokal, Admin memakai fixture demo tanpa API client (`src/api` dan `src/config` kosong), Manager memakai `apiRequest()` yang selalu melempar error. URL `API_BASE_URL` di Flutter hanya konfigurasi, bukan bukti request aktif.
- Integrasi eksternal (maps, OTP, push, private storage) hanya stub yang melaporkan inactive.
- Validasi aman yang dijalankan: `node --check src/server.js` PASS, dan 34 test dari 6 suite PASS tanpa kegagalan. Tes ini menguji fondasi, health, kontrak/gate, auth/RBAC, DB gate, dan regresi keamanan. Tes tersebut bukan bukti operasional MySQL, migrasi, atau alur domain.

**Kesimpulan:** fondasi transport, keamanan dasar, dan gate sudah ada, namun backend belum siap menerima implementasi fitur. Urutan yang benar adalah menutup keputusan gate dan kontrak data lebih dulu, baru membangun persistence, auth, dan API per domain. Tidak ada pekerjaan Phase 7B yang dimulai oleh laporan ini.

---

## 2. Kondisi Backend

### 2.1 Stack dan dependensi

`BackEnd/package.json` mendefinisikan package ESM `ojek-online-backend` dengan entry `src/server.js` dan scripts `start`, `dev`, `check` (`node --check src/server.js`), dan `test` (`node --test`). Tidak ada driver MySQL (`mysql2`), ORM/query builder (Knex, Sequelize, Prisma), migration tool, atau HTTP test client tambahan. Ketiadaan ini konsisten dengan status database yang belum diaktifkan, bukan rekomendasi untuk menambah dependency sekarang.

### 2.2 Entry point, middleware, dan routing

`src/app.js` menyusun urutan middleware berikut:

1. `requestIdMiddleware` untuk korelasi request.
2. `createRequestLogger()` yang mencatat method, path tanpa query string, status, role, dan durasi.
3. Helmet dengan CSP `default-src 'none'` dan CORS allowlist.
4. `express.json({ limit: '100kb' })`.
5. Health router pada `/` dan `/api/v1`.
6. 18 router domain di bawah `config.apiPrefix` (`/api/v1`).
7. `notFoundHandler` lalu `errorHandler`.

CORS default hanya `http://localhost:5173` dan `http://localhost:5174`. Nilai ini konfigurasi pengembangan, bukan bukti klien sudah terhubung. Tidak ditemukan `.gitignore` khusus di `BackEnd`; pengelolaan secret untuk deployment masih harus diputuskan dan tidak boleh disimpan di repository.

### 2.3 Modul domain dan status aktual

| Status | Modul | Bukti / makna |
|---|---|---|
| Aktif, data statis | `health`, `pricing` (`GET /services`), `support` (`/support/config`) | Health melaporkan status proses dan DB/integrasi nonaktif. Katalog layanan mengembalikan `OJEK`, `MOBIL`, `FOOD`, `DELIVERY` dengan `isAvailableForNewOrders:false`. Support mengembalikan nilai belum dikonfigurasi/null. |
| Terdaftar, gated | `auth`, `customers`, `drivers`, `vehicles`, `locations`, `orders`, `matching`, `trips`, `cancellations`, `payments`, `earnings`, `history`, `notifications`, `cr001` | Menggunakan `createTbdFeatureHandler` (501) atau `createCr001BlockedHandler` (422). Tidak ada CRUD/persistence. |
| Terdaftar, default-deny | `admin` | `requirePermission` menuntut permission yang disahkan dan ada di token. Default set kosong menolak. |
| Terdaftar, read-only ketat | `manager` | GET/HEAD saja pada namespace `/manager`; report gated 501 dan export 403. |

Daftar route yang terdaftar bukan bukti endpoint siap pakai. Contoh yang mudah disalahartikan: `/auth/sessions`, `/orders`, `/orders/:id/cancellations`, `/payments`, `/admin/driver-verifications/:id/decision`, `/manager/reports/:type`, dan seluruh route CR-001 (`/catalog/food/merchants`, `/orders/food`, `/orders/deliveries`, `/promos`).

### 2.4 Middleware autentikasi, otorisasi, dan validasi

- `authenticate.js` dapat memverifikasi JWT HS256 (signature, expiry, `nbf`, issuer, audience) bila secret tersedia. Callback `isSessionRevoked` default `async () => false`, sehingga pencabutan sesi tidak benar-benar diperiksa.
- `authorize.js` menyediakan `requireRole`, `requireClientType`, `requireManagerReadOnly`, dan `requirePermission` (default-deny).
- `validate.js` memakai validator fungsi ringan yang mengembalikan `{ valid, value, errors }`, menunggu keputusan library schema (TD-26).
- `rateLimiter.js` adalah in-memory per ip+path dengan `maxBuckets` dan eviction, cukup untuk Tahap 0 tetapi tidak untuk multi-instance.
- `errorHandler.js` menghasilkan envelope error standar dan menangani `INVALID_JSON`.
- `requestLogger.js` sengaja membuang query string agar token/OTP tidak ikut tercatat.

Middleware ini fondasi yang baik, tetapi bukan autentikasi end-to-end. Penerbitan login, penyimpanan sesi, rotasi refresh, revocation, provisioning role, dan permission registry belum ada.

### 2.5 Integrasi eksternal

`src/integrations/` berisi `maps/mapProvider.js`, `otp/otpProvider.js`, `notifications/pushProvider.js`, dan `storage/privateDocumentStorage.js`. Semuanya stub yang melaporkan inactive dan tidak menghubungi layanan nyata. Tidak ada bukti maps, OTP, push, storage, atau payment gateway beroperasi.

### 2.6 Test dan tooling

6 suite Node test (`foundation`, `health`, `contractsAndGates`, `authAndRbac`, `dbGates`, `securityReview`) berisi 34 test, semuanya PASS. Test mencakup gate/middleware/health, JWT claims, sanitasi `X-Request-Id`, batas rate limiter, validasi ketat, dan status stub. Tidak ada integration test database, migration test, atau contract test terhadap frontend, karena objeknya belum ada.

---

## 3. Kondisi Database

### 3.1 Runtime dan konfigurasi

- `DB_ENABLED=false` pada `.env.example` dan default konfigurasi.
- `createDatabaseClient()` mengembalikan `getStatus().active = false`. `query`, `withTransaction`, dan `runMigrations` selalu melempar 501. Bahkan bila env mengaktifkan DB, fungsi tetap menolak dengan `MIGRATION_TOOL_NOT_CONFIGURED`.
- Tidak ada SQL DDL atau migration file di backend.
- MySQL Community 8.0.30 terpasang lokal, tetapi service/listener tidak terdeteksi saat audit. `DATABASE_SCOPE_DECISION.md` menyebut dirinya dokumen ruang lingkup untuk review, bukan persetujuan TD, DDL, atau izin implementasi. Status dokumen: NOT READY untuk persistence/migrasi.

### 3.2 Manifest schema (`src/db/schemaManifest.js`)

- `CORE_TABLES` (12): `users`, `drivers`, `vehicles`, `driver_documents`, `services`, `promos`, `orders`, `driver_locations`, `payments`, `driver_earnings`, `ratings`, `complaints`.
- `PROPOSED_SUPPORTING_TABLES` (7): `order_offers`, `order_status_history`, `audit_logs`, `otp_challenges`, `user_sessions`, `notifications`, `support_configs`.
- `PROPOSED_CR001_TABLES` (6): `merchants`, `menu_items`, `food_orders`, `food_order_items`, `shipment_details`, `promo_redemptions`.
- `DEFERRED_TABLES` memuat `ratings` sebagai `INACTIVE_MVP` dengan gate TD-21.

Manifest ini inventaris kandidat, bukan schema yang disahkan. Konvensi kandidat mencantumkan MySQL 8.0/8.4, InnoDB, `utf8mb4`, `DATETIME(3)` UTC, `BIGINT UNSIGNED`, `DECIMAL(12,2)`, serta status `VARCHAR(32)+CHECK`. `td16Status` masih PROPOSED, `td17Status` TBD, dan eksekusi DDL dinyatakan tidak diizinkan.

### 3.3 Migration plan (`src/db/migrationPlan.js`) dan inkonsistensinya

Terdapat 5 batch (`0001` sampai `0005`), semuanya `executed: false`. Audit menemukan empat masalah yang harus diselesaikan sebelum migrasi diizinkan:

1. `getMigrationPlanStatus()` melaporkan `migrationToolLocked: false`, padahal package tidak memiliki driver/tool dan `databaseClient.js` menolak semua operasi karena tool belum dikonfigurasi. Label ini berpotensi memberi kesan tool sudah dipilih.
2. `assertMigrationAllowed()` hanya memeriksa dua boolean, TD-16 dan TD-17. Fungsi ini tidak mengevaluasi `requiredGates` per batch, sehingga approval kedua gate itu saja belum cukup untuk batch yang mensyaratkan TD-27, TD-36, TD-21, TD-23, atau CR001-TBD.
3. `pendingDecisions` hanya memuat TD-16 dan TD-17, sehingga status ringkas tidak memaparkan gate spesifik per batch.
4. `ratings` ada di `CORE_TABLES` sekaligus `DEFERRED_TABLES` (TD-21), tetapi batch `0005_cr001_and_phase2_deferred` memasukkannya tanpa mencantumkan TD-21 pada `requiredGates`.

Temuan yang sama tercatat di `TECHNICAL_DECISION_REVIEW_TAHAP_2C.md` dan `DATABASE_SCOPE_DECISION.md`. Ini blocker blueprint, bukan perubahan keputusan gate. Manifest, validator, dan test tidak diubah pada Phase 7A.

### 3.4 Entitas, relasi, dan constraint di `DATABASE.md`

`DATABASE.md` memuat katalog entitas, field konseptual, relasi, dan strategi migrasi. Ringkasan relasi kandidat:

- `users` ke `drivers` (1:0..1) melalui `drivers.user_id UNIQUE`.
- `drivers` ke `vehicles` dan `driver_documents` (1:N). Pemilihan kendaraan aktif dan verifikasi per kendaraan menunggu TD-36.
- `users` ke `orders` (customer), `orders` ke `payments`, `order_status_history`, dan `driver_earnings` (tunduk TD-14/15).
- `merchants` ke `menu_items`, lalu `food_orders` ke `food_order_items` dan `shipment_details` untuk DELIVERY.
- `promos` ke `orders` dan `promo_redemptions` hanya setelah aturan Promo disahkan.
- `audit_logs`, `notifications`, `complaints`, dan `ratings` dengan actor/subject sesuai kebijakan akses dan retensi.

PK/FK, nullability, unique/index, delete policy, status CHECK, transaction isolation, dan angka uang belum final. Khusus pembayaran, dokumen menyebut state order dan payment terpisah, tetapi cardinality satu-ke-satu dan payment attempt belum disahkan. `COMPLETED` tidak boleh disimpulkan sebagai `PAID`.

### 3.5 Gap menuju schema executable

Belum ada: DDL final, migration file, konvensi tipe uang dan pembulatan, indeks berbasis query nyata, foreign key action final, data dictionary tervalidasi, strategi concurrency, seed sintetis, dan backup/restore plan. Tanpa itu, membuat schema sekarang berisiko mengunci keputusan bisnis yang masih TBD.

---

## 4. Temuan dan Risiko

| No | Temuan | Tingkat | Dampak |
|---|---|---|---|
| 1 | Status migration misleading dan validator gate tidak lengkap | HIGH | `migrationToolLocked:false` bertentangan dengan tool yang belum dipilih; approval TD-16/17 saja tidak cukup. DDL harus tetap dilarang. |
| 2 | Konflik `ratings` / TD-21 | HIGH | Tabel dideklarasikan core sekaligus deferred, dan masuk batch tanpa gate TD-21. |
| 3 | Belum ada persistence driver/service | HIGH | Route terdaftar dapat disalahartikan sebagai endpoint siap pakai. |
| 4 | Auth/session belum end-to-end | HIGH | JWT verification helper tidak menggantikan login, provisioning, session persistence/revocation, atau permission registry. |
| 5 | Definisi status dan uang belum final | HIGH | Risiko menandai pembayaran lunas, membentuk harga/komisi, atau membuat laporan finansial tanpa dasar. |
| 6 | Privasi dan lifecycle data berisiko tinggi | HIGH | Lokasi, dokumen driver, sesi, log, dan payment metadata butuh aturan retensi sebelum disimpan. |
| 7 | Kontrak data CR-001 belum final | HIGH | Merchant, food order, delivery, promo, refund, dan payment provider berpotensi mengubah relasi/state. |
| 8 | Konfigurasi client bisa disangka integrasi | MEDIUM | Flutter punya base URL default tetapi repository lokal; Admin memakai fixture; Manager API disabled. |
| 9 | MySQL lokal vs rekomendasi | MEDIUM | Client/server lokal 8.0.30; 8.4 masih rekomendasi. Jangan simpulkan compatibility dari executable. |
| 10 | Environment dan release ops belum tervalidasi | MEDIUM | `.env.example` tidak menggantikan secret manager, TLS, backup, monitoring, atau deployment control. |

Risiko turunan: route gated yang dihitung sebagai "sudah ada API" dapat menyesatkan perencanaan frontend; test yang lulus dapat disalahartikan sebagai kesiapan domain; dan data sintetis tanpa skema final berisiko menghasilkan relasi yang tidak konsisten.

---

## 5. Pemetaan API Empat Aplikasi

### 5.1 Aplikasi Pelanggan (Flutter)

Kebutuhan kontrak: akun/OTP, Ojek dan Mobil, Makanan, Kirim Barang, Promo, quote/order, perjalanan/lokasi, payment, riwayat, dan account.

Kondisi aktual: repository lokal demo untuk auth, home, ride, food, delivery, promo, payment, dan account. `AppConfig.apiBaseUrl` default `http://10.0.2.2:3000/api/v1`, tetapi source yang diperiksa tidak menunjukkan HTTP client atau pemanggilan aktif. Tidak ditemukan backend connected.

Catatan scope: PRD §14 mengecualikan OJEK Wallet/saldo internal. QRIS dan E-Wallet eksternal pascalayanan adalah metode pembayaran produk yang berbeda, bukan saldo dalam aplikasi. Kebutuhan "wallet" harus diklarifikasi sebelum schema atau endpoint dirancang.

### 5.2 Aplikasi Driver (Flutter)

Kebutuhan kontrak: onboarding, profil/verifikasi/kendaraan, status operasional, offer/order, perjalanan, lokasi, riwayat, dan pendapatan.

Kondisi aktual: memakai `LocalDriverDemoRepository`. Config menyimpan URL API default dan flag stub (`isMapStub`, `isOtpStub`, `isForegroundLocationStub`, `isDocumentStorageStub`) yang semuanya `true`. Route backend terkait terdaftar tetapi gated oleh auth, DB, TD-27/36/37, matching/state, dan TD-14/15.

### 5.3 Aplikasi Admin (React Web)

Kebutuhan kontrak: pengguna/driver, order/payment, layanan/tarif, laporan, dokumen, keluhan, dan audit sesuai permission.

Kondisi aktual: route/page demo dan fixture lokal di `src/demo`. Direktori `src/api` dan `src/config` kosong, jadi tidak ada API client yang dapat dihubungi. Endpoint Admin backend menuntut permission default-deny lalu masih gated. Mutasi memerlukan TD-10/26/29 dan gate domain terkait.

### 5.4 Aplikasi Manager (React Web)

Kebutuhan kontrak: analitik dan laporan read-only, serta CSV bersyarat dari data aktual yang disetujui.

Kondisi aktual: `MANAGER_API_STATUS = 'DISABLED_IN_DEMO'` dan `apiRequest()` selalu melempar error. Halaman memakai data demo/empty state dan menampilkan catatan gate (misalnya TD-23 untuk ekspor). Backend membatasi Manager ke GET/HEAD; report 501 dan export 403. CSV hanya dapat diaktifkan setelah sumber, definisi KPI, permission/auth, privasi, dan gate disetujui.

### 5.5 Kontrak lintas client yang harus dibakukan sebelum wiring

- Base URL per environment dan penanda environment.
- Header client type dan format auth/session.
- Envelope request/response/error yang sama.
- Pagination, filtering/sorting allowlist, dan batas payload.
- Idempotency untuk order dan payment.
- Ownership scoping per customer/driver.
- Perilaku offline, retry, dan error yang dapat ditampilkan.

### 5.6 Peta endpoint backend terdaftar per domain

| Domain | Prefix/route terdaftar | Status |
|---|---|---|
| Auth | `/auth/registrations`, `/auth/otp/verify`, `/auth/otp/resend`, `/auth/sessions`, `/auth/sessions/refresh`, `/auth/password-reset/*`, `/auth/sessions/current` | Gated 501 |
| Customer | `/customers` (GET/PATCH) | Gated |
| Driver/vehicle | `/drivers`, `/vehicles` | Gated |
| Location | `/locations` | Gated |
| Pricing | `/services`, quote | Katalog statis; quote gated |
| Orders | `/orders`, status, food, deliveries | Gated / 422 CR-001 |
| Matching/trip/cancel | `/matching`, `/trips`, `/orders/:id/cancellations` | Gated |
| Payment/earning | `/payments`, `/earnings` | Gated |
| History/notification/support | `/history`, `/notifications`, `/support/config` | Gated; support statis |
| Admin | `/admin/dashboard`, `/admin/orders`, `/admin/payments`, `/admin/users`, `/admin/drivers`, `/admin/driver-verifications`, `/admin/services/:id`, `/admin/pricing/:id`, `/admin/activity-flags`, laporan | Default-deny + gated |
| Manager | `/manager/dashboard`, `/manager/reports/:type`, `/manager/reports/:type/export` | Read-only; 501 / export 403 |
| CR-001 | `/catalog/food/merchants`, `/catalog/food/merchants/:id/menu`, `/orders/food`, `/orders/:id/food-details`, `/orders/deliveries`, `/orders/:id/shipment-details`, `/promos` | 422 blocked |

Tabel ini menunjukkan route yang ada di source, bukan ketersediaan fungsional.

---

## 6. Audit Gates dan Aturan Bisnis

### 6.1 Gate yang menghambat

Status diambil dari Technical Plan §22 dan addendum Final Requirement Lock. Status tidak diubah oleh laporan ini.

| Gate | Status terdokumentasi | Dampak backend/database |
|---|---|---|
| TD-08 | OTP/provider belum selesai | Registrasi/verifikasi dan challenge storage/channel belum operasional. |
| TD-09 | Proposed/TBD | Strategi token/cookie, expiry, refresh/revocation, login belum dikunci. |
| TD-10 | Read-only default confirmed; permission granular TBD | Manager mutasi dilarang; export hanya bersyarat. |
| TD-11 | TBD | Tarif/quote, price snapshot, dan nominal tidak boleh dihitung tanpa formula, expiry, pembulatan. |
| TD-12 | TBD | Aturan matching driver/order belum final. |
| TD-13 | TBD | State machine order, pembatalan, dan transisi belum disahkan. |
| TD-14 | TBD (release gate) | Konfirmasi pembayaran Tunai (aktor, waktu, bukti/sengketa); `COMPLETED` bukan `PAID`. |
| TD-15 | TBD (release gate) | Komisi, net earning, rounding, recognition, cancellation/refund; laporan finansial blocked. |
| TD-16 | Proposed | Persetujuan schema/tabel dan storage design sebelum DDL/migrasi. |
| TD-17 | TBD | Versi MySQL, query/ORM, migration/test tooling belum dipilih. |
| TD-18 | TBD | Notifikasi/push lifecycle belum final. |
| TD-19 | TBD | Backup frequency, retention, copy location, RPO/RTO belum ditetapkan. |
| TD-21 | Scope produk diselaraskan; schema/acceptance tetap terbuka | Ratings, complaints, dan Promo tidak otomatis approved; migrasi `ratings` harus menghormati TD-21. |
| TD-23 | TBD | KPI Manager, source, periode, timezone, agregasi belum final. |
| TD-26 | TBD | Single/multi role dan provisioning Admin/Manager belum dipilih. |
| TD-27 | TBD | Private driver-document storage/access/retention belum dipilih. |
| TD-28 | TBD | Privacy, location retention/precision, dan deletion policy belum lengkap. |
| TD-29 | Permission matrix TBD; MFA Proposed | Authorization granular Admin/Manager/API/export belum aktif. |
| TD-34 | Status lama konflik dengan requirement produk final | QRIS/E-Wallet pascalayanan adalah requirement produk; provider, attempts, callback, retry/idempotency, settlement masih gated. Perlu revisi eksplisit. |
| TD-36 | Belum disetujui | Pemilihan kendaraan aktif dan verifikasi per kendaraan. |
| TD-37 | Belum disetujui | Lifecycle lokasi/tracking online. |
| CR001-TBD-01..11 | Sebagian TBD | Merchant/menu, Food/Kirim pricing/state, matching Kirim, allowed goods, komisi, cancellation/refund, Promo, payment, third-party, rollout, merchant role. |

Gate lain yang relevan: TD-07 maps, TD-22 support/safety, dan TD-32 fraud scope. Tidak ada gate yang dibuka di Phase 7A.

### 6.2 Aturan bisnis yang diaudit

| Area | Kondisi terdokumentasi | Konsekuensi teknis |
|---|---|---|
| Tarif/komisi | Formula tarif (TD-11) dan komisi/earning (TD-15) belum final | Harga, total, komisi, dan laporan tidak boleh dihitung atau ditampilkan sebagai angka final. |
| Matching dan status order | State machine dan aturan matching (TD-12/13) belum disahkan | Transisi status, klaim offer, dan pembatalan tidak boleh diimplementasikan sebagai aturan final. |
| Pembayaran Tunai | Konfirmasi pembayaran tunai (TD-14) belum ditetapkan | `COMPLETED` tidak sama dengan `PAID`; status pembayaran butuh bukti, bukan asumsi. |
| Payment/QRIS/E-Wallet | Provider dan kontrak payment belum disetujui (TD-34) | Tidak ada gateway, callback, retry, idempotency, atau settlement aktif. Data kartu tidak disimpan. |
| Promo | Aturan pemakaian dan redemption TBD | Promo hanya boleh dirancang setelah rule, eligibility, dan perhitungan diskon disahkan. |
| Makanan/Kirim | Lifecycle merchant, pricing, state, allowed goods, cancellation/refund TBD (CR001) | Endpoint katalog/food/delivery tetap 422 sampai aturan disahkan. |
| Admin/Manager | Admin permission granular TBD; Manager read-only final | Admin default-deny; Manager GET/HEAD, tanpa mutasi operasional, export 403. |
| Data Manager | Sumber, KPI, periode, timezone, agregasi, dan kolom belum ditetapkan (TD-23) | Dashboard/report/CSV tidak boleh menampilkan angka final atau mengekspor dataset. |
| Wallet | PRD mengecualikan saldo internal | Jangan merancang ledger/saldo internal tanpa keputusan pemilik. |

---

## 7. Rekomendasi Arsitektur (untuk review, bukan keputusan)

1. Pertahankan satu modular monolith Express dengan boundary domain dan API versioning `/api/v1`. Jangan pecah ke service eksternal tanpa kebutuhan dan gate.
2. Pisahkan route/transport, application service, domain rules, dan repository. Hanya repository yang mengakses DB. Route menjadi adapter, bukan tempat aturan bisnis.
3. Pertahankan kode layanan resmi `OJEK`, `MOBIL`, `FOOD`, `DELIVERY` sebagai katalog produk. Katalog bukan izin aktivasi flow.
4. Jangan memilih versi MySQL/ORM/migration tool dari proposal. Minta keputusan TD-16/17 eksplisit, lalu validasi runtime, backup, dan test strategy sebelum dependency atau DDL.
5. Jadikan permission server-side default-deny. Manager read-only di route dan query boundary, Admin granular per aksi, Customer/Driver ownership-scoped.
6. Terapkan transaksi, idempotency, audit, locking/constraint, dan state transition server-side setelah aturan disahkan. Jangan percaya total, role, permission, atau user ID dari body klien.
7. Tempatkan integrasi eksternal di adapter yang nonaktif secara default. Kredensial dan verifikasi callback hanya setelah kontrak disetujui.
8. Tetapkan observability, backup/restore, retention, secret management, deployment, dan rollback sebelum rilis.
9. Dokumentasikan status adapter per client (demo, mock, atau backend) agar konfigurasi URL tidak disalahartikan sebagai integrasi.

Rancangan evolusi folder (bukan permintaan refactor pada Phase 7A):

```text
BackEnd/src/
  app.js
  server.js
  config/                 # parsing env, feature/gate configuration
  http/                   # router registration, envelopes, transport adapters
  middlewares/            # authn, authz, validation, request context, limits
  modules/<domain>/
    <domain>.routes.js
    <domain>.controller.js
    <domain>.service.js
    <domain>.repository.js
    <domain>.schema.js    # validated input/output contract
    <domain>.policy.js    # domain permission/state policy
  db/
    client/               # driver adapter, hanya setelah TD-17
    migrations/           # versioned migrations, hanya setelah approval
    seeds/                # synthetic-only, direview terpisah di Phase 10
  integrations/<provider>/ # gated adapters
  jobs/                   # expiry/reconciliation setelah requirement diputuskan
  utils/
```

---

## 8. Rekomendasi Schema Database (kandidat)

Urutan desain, bukan schema final:

1. **Identity/access:** user/account, role model/provisioning, session/revocation, OTP challenge sesuai TD-08/09/26/29. Pisahkan kredensial dan PII. Hindari role istimewa melalui registrasi publik.
2. **Service/order foundation:** `services`, `orders`, idempotency record, `order_status_history`. Field quote/price hanya setelah tarif dan lifecycle ditetapkan. FK ke customer dan service. Assignment driver dipisah bila matching mengharuskan.
3. **Driver operations:** `drivers`, `vehicles`, metadata dokumen privat, `order_offers`, `driver_locations`. Simpan dokumen di private storage, bukan blob publik. Akses dan retensi mengikuti TD-27/28/37.
4. **Payment:** `payments` dengan state independen dari order. Payment attempt, settlement, dan webhook dedupe hanya setelah TD-14/34 dan kontrak provider. Tidak menyimpan data kartu. `PAID` butuh bukti event tervalidasi.
5. **Financial ledger/reporting:** earning/commission snapshot atau ledger baru setelah definisi TD-15, pembulatan, pengakuan, pembatalan, dan refund disahkan. Query Manager hanya agregat terizinkan setelah TD-10/23/29.
6. **Admin/support/audit:** `complaints`, `audit_logs`, `notifications`, `support_configs` berdasarkan scope, permission, kanal, retensi, dan redaction yang disahkan.
7. **CR-001:** merchant/menu/food order/items/shipment/promo redemption hanya setelah merchant lifecycle, pricing, state, cancellation/refund, Promo, role, dan phase release ditentukan.

Setiap relasi harus menetapkan PK/FK, nullability, unique/index dengan alasan query, delete/archive policy, constraint, concurrency invariant, timestamp UTC, dan migration upgrade/rollback. Angka uang memakai decimal atau integer minor unit hanya setelah konvensi dan pembulatan disetujui. Jangan memilih tipe final dari kandidat manifest saja.

Data sintetis final belum dibuat pada tahap ini. Ketika population disetujui: gunakan identitas fiktif/non-routable, referential integrity lengkap, timestamp konsisten UTC, dan jangan menyebut record fiktif sebagai transaksi nyata. Jelaskan secara jujur bila suatu fitur (OTP, pembayaran, GPS, notifikasi) disimulasikan. Pisahkan "belum tersedia" dari nilai terukur nol.

---

## 9. Security dan Privasi

**Kontrol yang sudah ada:** Helmet/CSP, CORS allowlist, request ID, logger tanpa query string, payload JSON 100 KB, rate limiter in-memory, middleware validasi, JWT signature helper dengan pemeriksaan issuer/audience/nbf, dan regresi keamanan yang diuji.

**Yang belum ada dan menjadi syarat:** autentikasi end-to-end, persistence sesi dan revocation, provisioning role, permission registry, database, HTTPS/deployment policy, secret provisioning, storage privat nyata, audit trail, dan keputusan retensi.

**Prinsip yang direkomendasikan:**

- Least privilege dan permission default-deny untuk empat client.
- Pemeriksaan ownership di server, bukan hanya di UI.
- Minimisasi response dan redaction PII; jangan mengirim stack, secret, token, OTP, atau dokumen dalam error/log.
- Password hashing dan lifecycle sesi mengikuti keputusan auth (TD-09).
- Lokasi driver dan dokumen identitas adalah data berisiko tinggi. Simpan/akses hanya saat lifecycle, tujuan, retensi, dan mekanisme privat ditentukan (TD-27/28/37).
- Rate limiting yang tahan multi-instance sebelum produksi.
- Backup, restore drill, retensi, dan deletion policy (TD-19) sebelum rilis.
- CSV Manager dibatasi ke dataset, kolom, dan permission yang disetujui. Serializer yang ada bukan izin ekspor.

Kontrol yang ada bukan bukti kesiapan produksi. Security review final harus menjadi bagian dari roadmap 7I.

---

## 10. Roadmap Phase 7B–7I

Roadmap ini usulan urutan untuk direview. Tidak ada subfase yang dimulai. Setiap subfase bergantung pada persetujuan gate di Bagian 11.

### 7B: Backend Foundation

**Tujuan:** menyiapkan fondasi backend yang aman dan konsisten sebelum persistence dan fitur.

**Lingkup:**
- Finalisasi struktur layer (route, controller, service, repository, schema, policy) tanpa refactor besar yang belum perlu.
- Standarkan envelope request/response/error, versioning, pagination, filtering/sorting allowlist, dan batas payload.
- Perbaiki observability: request ID, logging terstruktur, health/readiness terpisah, dan konfigurasi environment yang tervalidasi.
- Tetapkan konvensi test dan CI backend.
- Selesaikan temuan status migration dan validator gate (tanpa menjalankan migrasi).

**Exit criteria:** arsitektur layer dan konvensi API tertulis disetujui; health/readiness tidak menyesatkan; validator gate membaca `requiredGates` per batch; test fondasi lulus; tidak ada secret di repo; tidak ada domain yang dibuka.

**Gate:** TD-16/17 untuk arah jangka panjang, tetapi 7B hanya fondasi non-persisten.

### 7C: Database Schema & Migration

**Tujuan:** menghasilkan schema dan migration yang disetujui, aman, dan dapat diuji.

**Lingkup:**
- Finalkan ERD/DDL per domain berdasarkan gate yang disetujui.
- Tetapkan PK/FK, nullability, index, constraint, delete/archive policy, dan tipe uang.
- Susun data dictionary dan migration plan bernomor dengan script rollback.
- Selesaikan konflik `ratings`/TD-21 dan pemetaan gate per batch.
- Siapkan backup/restore dan isolation/concurrency plan.
- Migration dry-run pada DB non-produksi setelah otorisasi implementasi.

**Exit criteria:** schema disetujui per tabel; gate per batch di-enforce; rollback teruji; tidak ada migrasi dijalankan pada produksi; tidak ada tabel domain yang gate-nya belum lulus.

**Gate:** TD-16, TD-17, TD-19, TD-21, TD-27, TD-36.

### 7D: Auth & Authorization

**Tujuan:** autentikasi dan otorisasi end-to-end untuk empat client.

**Lingkup:**
- Implementasi identitas/login/OTP sesuai provider atau simulasi yang disetujui (TD-08/09).
- Session lifecycle: penerbitan, rotasi refresh, expiry, revocation, dan storage.
- Provisioning role dan permission registry (TD-26/29).
- Resource ownership untuk Customer/Driver; Admin granular; Manager read-only.
- Negative test untuk setiap route dan client type.

**Exit criteria:** alur nyata vs simulasi dinyatakan jujur; expiry/revocation diuji; empat client terisolasi; default-deny dan Manager no-mutation teruji; tidak ada token/permission yang dipercaya dari body.

**Gate:** TD-08, TD-09, TD-26, TD-29.

### 7E: API Customer

**Tujuan:** API pelanggan yang terhubung ke persistence dan kontrak yang disetujui.

**Lingkup:**
- Akun/profil, katalog layanan, quote/order (setelah tarif), riwayat.
- Ojek/Mobil lifecycle sesuai state machine yang disahkan.
- Promo hanya setelah aturan disahkan.
- Payment intent/status tanpa klaim pelunasan palsu.
- Food/Delivery tetap 422 sampai CR-001 disahkan.

**Exit criteria:** kontrak tervalidasi; state transition, ownership, idempotency, dan error diuji; fitur belum aktif tetap gated; tidak ada nominal final tanpa TD-11/15.

**Gate:** TD-11, TD-12, TD-13, TD-14, TD-15, TD-21, CR001.

### 7F: API Driver

**Tujuan:** API driver yang mendukung onboarding, operasional, dan earning sesuai gate.

**Lingkup:**
- Profil, kendaraan, dan dokumen privat (TD-27/36/37).
- Status operasional, offer/matching, trip, dan location sesuai TD-12/13/37.
- Riwayat dan earning hanya setelah TD-14/15.
- Negative test untuk driver belum `APPROVED` dan akses lintas driver.

**Exit criteria:** dokumen tidak terekspos publik; location lifecycle dan retensi disetujui; matching/state teruji; earning tidak diklaim final tanpa TD-15.

**Gate:** TD-12, TD-13, TD-14, TD-15, TD-27, TD-36, TD-37.

### 7G: API Admin

**Tujuan:** API operasional Admin dengan permission granular dan audit.

**Lingkup:**
- Pengguna/driver, verifikasi dokumen, order/payment monitoring.
- Layanan/tarif dan konfigurasi yang disetujui.
- Laporan, keluhan, aktivitas, dan audit sesuai TD-23/29.
- Setiap mutasi memerlukan permission spesifik dan audit trail.

**Exit criteria:** default-deny teruji per aksi; audit trail tersedia; aksi sensitif (verifikasi, perubahan tarif, koreksi status) memiliki kontrol dan alasan; tidak ada aksi tanpa permission.

**Gate:** TD-10, TD-23, TD-26, TD-29, TD-22.

### 7H: API Manager Read-only

**Tujuan:** API Manager read-only dan CSV bersyarat dari data yang disetujui.

**Lingkup:**
- Dashboard/report agregat setelah definisi KPI, periode, timezone, dan source (TD-23).
- Query read-only dengan field allowlist.
- CSV/export terpisah dengan permission, dataset, dan redaction yang disetujui.
- Negative test untuk mutasi dan export tanpa izin.

**Exit criteria:** hanya GET/HEAD; agregasi sesuai definisi yang disetujui; export default-deny sampai gate lulus; tidak ada data PII di luar cakupan; tidak ada angka final tanpa sumber.

**Gate:** TD-10, TD-19 (retensi), TD-23, TD-29.

### 7I: Backend Integration QA

**Tujuan:** validasi akhir backend sebelum integrasi frontend dan release readiness.

**Lingkup:**
- Contract test lintas empat client.
- Integration test database dan migration.
- Security/privacy review, authorization negatif, rate limiting, dan secret handling.
- Load/performance sesuai target yang disetujui.
- Recovery drill dan observability check.
- Verifikasi bahwa mode demo/mock/backend tidak menyesatkan.

**Exit criteria:** seluruh release gate ditandatangani; test dan bukti monitoring/restore tersedia; tidak ada transaksi/provider sungguhan tanpa persetujuan; frontend memakai kontrak yang sama dan role isolation teruji. Dataset sintetis final tetap di Phase 10 Final QA & Data Population.

**Gate:** seluruh gate domain yang diaktifkan, TD-19, TD-29.

---

## 11. Keputusan yang Butuh Persetujuan

| No | Keputusan | Pilihan/ketergantungan | Pemilik keputusan |
|---|---|---|---|
| 1 | Teknologi database dan migration tool | Versi MySQL, driver/ORM, tool migrasi, test DB (TD-16/17) | Pemilik proyek |
| 2 | Schema core dan tabel pendukung | Setujui/tolak 12 core, 7 supporting, 6 CR-001; selesaikan `ratings`/TD-21 | Pemilik proyek |
| 3 | Aturan gate per batch migrasi | `requiredGates` per batch, status `migrationToolLocked`, `pendingDecisions` | Pemilik proyek |
| 4 | Auth/session/provisioning | TD-08/09/26/29: OTP, token/cookie, expiry, revocation, role model | Pemilik proyek |
| 5 | Tarif, komisi, dan uang | TD-11/15: formula, pembulatan, recognition, refund | Pemilik produk |
| 6 | Pembayaran | TD-14/34: tunai, QRIS/E-Wallet, provider, callback, settlement | Pemilik produk |
| 7 | Privasi dan retensi | TD-19/27/28: dokumen, lokasi, session, log, backup | Pemilik proyek |
| 8 | CR-001 lifecycle | Merchant, food/delivery pricing/state, promo, refund, rollout | Pemilik produk |
| 9 | Manager reporting | TD-23: KPI, source, periode, timezone, kolom, export permission | Pemilik produk |
| 10 | Wallet internal | Konfirmasi apakah saldo internal masuk scope atau tetap di luar PRD §14 | Pemilik produk |
| 11 | Prioritas endpoint Phase 7 | Urutan domain dan scope minimum MVP untuk 7E–7H | Pemilik proyek |

Tidak ada nilai bisnis TBD yang ditetapkan oleh laporan ini. Tidak ada gate yang dibuka.

---

## 12. Checklist Kesiapan Phase 7B

### 12.1 Checklist keputusan dan kontrak

- [ ] Laporan Phase 7A direview dan diterima pemilik.
- [ ] Keputusan pada Bagian 11 memiliki status tertulis (approved/rejected/deferred).
- [ ] TD-16/17 disetujui atau arah implementasi persistence dinyatakan eksplisit.
- [ ] Konflik `ratings`/TD-21 diselesaikan.
- [ ] `requiredGates` per batch dan `pendingDecisions` diperbaiki sebelum migrasi.
- [ ] Kontrak API lintas empat client dibakukan.
- [ ] Scope minimum MVP dan prioritas domain disetujui.
- [ ] Status TD-34 dan wallet internal diklarifikasi.

### 12.2 Checklist teknis minimum

- [ ] Konvensi layer dan envelope API disetujui.
- [ ] Health/readiness dipisahkan dan tidak menyesatkan.
- [ ] Tidak ada secret di repository; secret management disetujui.
- [ ] Test fondasi backend lulus setelah perubahan 7B.
- [ ] Tidak ada domain, endpoint, migration, atau dependency yang dibuka tanpa gate.
- [ ] Status demo/mock/backend per frontend terdokumentasi.

### 12.3 Bukti pemeriksaan Phase 7A

| Pemeriksaan | Hasil | Batas cakupan |
|---|---|---|
| `node --test src/tests/*.test.js` di `BackEnd/` | **PASS, 34 test, 6 suite, 0 gagal** | Node test bawaan; menguji gate/middleware/health/kontrak lokal. Bukan bukti MySQL, migrasi, atau alur domain. |
| `node --check src/server.js` | **PASS** | Syntax entrypoint saja. |
| Source scan route, DB client, integrations | **PASS untuk fail-closed; BLOCKED untuk kesiapan domain** | Health aktif; domain routes gated; DB dan integration stubs tidak aktif. |
| Dependency scan package backend | **PASS, tidak ada driver/ORM/migration tool** | Konsisten dengan belum adanya persistence. |
| MySQL service/listener lokal | **TIDAK TERDETEKSI** saat audit | Pemeriksaan service dan port 3306/3307; tidak memulai server. |
| Frontend contract/network scan | **Tidak ditemukan request HTTP aktif** | Admin fixtures, Flutter repository demo, Manager API disabled. Source-level, bukan seluruh build/runtime. |
| Migration/schema execution | **TIDAK DIJALANKAN** | Dilarang dalam scope audit. |

Lint dan production build tidak dijalankan karena tidak ada perubahan source dan package backend tidak mendefinisikan script lint/build. Browser QA frontend tidak termasuk target Phase 7A.

### 12.4 Bukti referensi yang diperiksa

- `BackEnd/package.json`, `.env.example`, `src/app.js`, `src/server.js`, `src/config/env.js`, `src/config/constants.js`.
- `BackEnd/src/db/databaseClient.js`, `schemaManifest.js`, `migrationPlan.js`.
- Middleware auth/authorize/validate/security/error/request logging; 19 route module; integration stubs; 6 test suite.
- `documentation/DATABASE.md`, `DATABASE_SCOPE_DECISION.md`, `DATABASE_DECISION_PROPOSAL.md`, `DATABASE_DECISION_READINESS_TAHAP_2B.md`, `TECHNICAL_DECISION_REVIEW_TAHAP_2C.md`.
- `documentation/API_SPECIFICATION.md`, `TECHNICAL_PLAN.md`, `IMPLEMENTATION_PLAN.md`, `PRD_SistemTransportasiOnline.md`, `CHANGE_REQUEST_CR-001_*`, `MASTER_FEATURE_LIST_FINAL.md`, `FEATURE_TO_SCREEN_MATRIX_FINAL.md`, `MANAGER_CSV_EXPORT_POLICY.md`.
- `FrontEnd/pelanggan/lib/core/config/app_config.dart` dan repository demo per fitur; `FrontEnd/driver/lib/core/config/app_config.dart` dan `driver_demo_repository.dart`; `FrontEnd/Admin/src/demo/adminDemoFixtures.js` serta route/page; `FrontEnd/Manager/src/api/client.js` dan halaman report.

### 12.5 Batas pekerjaan dan keputusan akhir

Phase 7A hanya menghasilkan audit dan blueprint ini. Tidak ada perubahan backend, schema, migrasi, frontend, API, dependency, gate, atau dataset. Tidak ada klaim bahwa backend operasional, database terhubung, autentikasi aktif, pembayaran nyata, GPS, OTP/provider, notifikasi eksternal, atau CSV siap digunakan.

**Keputusan:** **BLOCKED untuk implementasi Phase 7B dan otorisasi persistence sampai pemilik meninjau laporan ini dan menyelesaikan keputusan di Bagian 11.** Blueprint boleh direview sebagai bahan keputusan. Prioritas blocker: (1) schema/tool TD-16/17 dan pemrosesan gate per batch; (2) konflik `ratings`/TD-21; (3) auth/session/provisioning/permission; (4) pembayaran/tarif/komisi; (5) privasi/retensi; (6) CR-001 lifecycle dan status TD-34; (7) klarifikasi wallet internal.

Tidak ada pekerjaan Phase 7B dimulai oleh laporan ini. Berhenti di sini dan tunggu review.
