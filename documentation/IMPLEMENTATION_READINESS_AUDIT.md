# OJEK ONLINE — Implementation Readiness Audit

**Tanggal audit:** 9 Desember 2026  
**Mode:** inspeksi repository lokal, READ-ONLY  
**Baseline desain:** Design Freeze Final, Customer 27 / Driver 18 / Admin 17 / Manager 10 = 72 screen; Urban Prestige — Burnished Amber  
**Status keseluruhan:** **BLOCKED untuk implementasi MVP end-to-end**

## Lingkup dan metode

Audit memeriksa file yang tersedia di workspace: source backend dan frontend, route inventory, konfigurasi contoh, dokumen produk/teknis/API/database dan catatan keputusan terbaru. Tidak ada build, test, API call, koneksi database, migration, atau aktivasi `DB_ENABLED` yang dijalankan. Karena itu hasil runtime/build/test adalah **UNKNOWN**. Status ini didasarkan pada source dan dokumen yang benar-benar ditemukan, bukan pada ringkasan percakapan.

Pada saat audit dimulai, working tree berisi banyak perubahan tracked dan untracked di backend, frontend, `artifacts/`, dan dokumentasi. Seluruh pekerjaan tersebut dipertahankan. Satu-satunya file yang dibuat dalam audit ini adalah laporan ini; source, konfigurasi, baseline 72 screen, API, database, dan status TD tidak diubah.

Keputusan dalam permintaan audit ini (timeout pembayaran digital 5 menit, retry dan fallback Tunai, bukti kirim foto/nama penerima, chat teks/berbagi lokasi/SOS dasar/Bantuan/pengaduan MVP, alamat/favorit, Audit Log, serta keputusan Final Requirement Lock sebelumnya) diperlakukan sebagai keputusan pemilik yang sudah diberikan untuk audit ini. Dokumen lokal belum seluruhnya mencatat keputusan tambahan tersebut. Audit tidak meminta persetujuan ulang dan tidak mengubah status TD.

## 1. Ringkasan kesiapan

| Area | Status | Bukti dan keadaan aktual |
|---|---|---|
| Backend | **PARTIAL** | Express app, modul route, middleware validasi/error/auth, logger, dan integration registry tersedia. Mayoritas operasi bisnis berakhir pada handler TD/CR-001 gated; koneksi/persistence belum ada. `BackEnd/src/app.js:30-76`, `BackEnd/src/db/databaseClient.js:7-37`, `BackEnd/src/modules/orders/orders.routes.js:64-87`. |
| Database | **BLOCKED** | `DB_ENABLED` default false; database client menolak query/transaksi/migrasi; manifest dan migration plan bersifat deklaratif; tidak ditemukan file `.sql` atau migration tool. `BackEnd/src/config/env.js:79`, `BackEnd/.env.example:12`, `BackEnd/src/db/databaseClient.js:7-37`, `BackEnd/src/db/migrationPlan.js:4-83`. |
| API | **PARTIAL** | Route dan validasi tersedia, tetapi order, matching, status perjalanan, pembayaran, admin, manager, dan CR-001 banyak berakhir 501/403 gated. API specification berstatus draft; route bukan bukti semua kontrak aktif. `BackEnd/src/modules/*`, `documentation/API_SPECIFICATION.md:1-20`. |
| Customer | **PARTIAL** | Ada 24 route spec dan home/foundation; baseline meminta 27. Pembayaran QRIS, otorisasi E-Wallet, dan status pembayaran final tidak ada di inventory Flutter. `FrontEnd/pelanggan/lib/core/router/customer_routes.dart:57-265`; `documentation/FEATURE_TO_SCREEN_MATRIX_FINAL.md:10-40`. |
| Driver | **PARTIAL** | Ada 18 route spec dan home/foundation sesuai jumlah baseline; layar masih foundation/stub, bukan integrasi layanan. `FrontEnd/driver/lib/core/router/driver_routes.dart:51-207`; `FrontEnd/driver/lib/core/router/app_router.dart:1-24`. |
| Admin | **PARTIAL** | Ada 14 route spec, sedangkan baseline final meminta 17. ADM-015–017 belum ada di route inventory; sebagian operasi gated. `FrontEnd/Admin/src/routes/adminRoutes.js:1-161`; `FrontEnd/Admin/src/pages/AdminFoundationPage.jsx:1-120`. |
| Manager | **PARTIAL** | Ada 9 route spec, baseline final meminta 10. MGR-010 belum ada di route inventory; API laporan gated. UI memuat label read-only. `FrontEnd/Manager/src/routes/managerRoutes.js:1-103`; `FrontEnd/Manager/src/pages/ManagerFoundationPage.jsx:31`; `BackEnd/src/modules/manager/manager.routes.js:32-90`. |
| Keamanan | **PARTIAL** | Ada pemeriksaan JWT, role/client type, default-deny permission, Manager GET/HEAD guard, request ID, rate limiting, Helmet/CORS, dan redaksi sebagian field. Sesi/identity issuance, permission registry, audit persistence, payment webhook, database, dan storage nyata belum aktif. `BackEnd/src/middlewares/authenticate.js`, `authorize.js:4-120`, `app.js:39-48`, `utils/audit.js:1-73`. |
| Infrastruktur/distribusi | **BLOCKED** untuk rilis online | `.env.example` tersedia, tetapi DB/provider masih stub. Tidak ditemukan SQL migration, Dockerfile, compose, workflow CI, atau berkas konfigurasi deploy yang dicari. Keadaan layanan eksternal dan build/distribusi aktual **UNKNOWN** karena tidak dijalankan. |

### Status keputusan terbaru vs dokumentasi lokal

Baseline 72 layar tercatat di `documentation/DESIGN_FREEZE_FINAL.md:9-20`, matrix di `documentation/FEATURE_TO_SCREEN_MATRIX_FINAL.md:10-106`, dan Master Feature List di `documentation/MASTER_FEATURE_LIST_FINAL.md:1-35`. Namun MFL/matrix serta PRD lokal belum memuat sebagian keputusan yang disebut di permintaan audit, seperti timeout/retry pembayaran digital, fallback Tunai, bukti foto/nama penerima, chat, berbagi lokasi, SOS dasar, alamat/favorit, dan cakupan pengaduan MVP. PRD masih menyebut chat/SOS/rating mengikuti keputusan lama dan cakupan pengaduan perlu validasi (`documentation/PRD_SistemTransportasiOnline.md:121-126, 511-526`). Ini **konflik sinkronisasi dokumentasi**, bukan alasan meminta persetujuan ulang.

## 2. Status aplikasi dan kesesuaian screen

| Aplikasi | Baseline | Inventory source yang ditemukan | Status implementasi |
|---|---:|---:|---|
| Customer Flutter | 27 | 24 route spec (komentar source juga menyebut 24); kekurangan 3 terhadap baseline | **PARTIAL** — `customer_routes.dart:57-265`; `app_router.dart:6-24` menggunakan satu `CustomerHomeScreen` dan `CustomerFoundationScreen` untuk route lain. Tidak ada route QRIS/E-Wallet/status pembayaran dalam inventory. |
| Driver Flutter | 18 | 18 route spec | **PARTIAL** — hitungan cocok, tetapi `app_router.dart:6-24` memakai home khusus dan foundation generik untuk screen lain. OTP, lokasi, dokumen, push dan alur operasional memiliki stub/gate. |
| Admin React | 17 | 14 route spec (`ADM-001..014`) | **PARTIAL** — `adminRoutes.js:1-161`; ADM-015 Manajemen Merchant, ADM-016 Menu Makanan, ADM-017 Promo tidak terpetakan. Dashboard menampilkan inventory 14 layar dan metrik “Menunggu API” (`AdminDashboardPage.jsx:52-130`). |
| Manager React | 10 | 9 route spec (`MGR-001..009`) | **PARTIAL** — `managerRoutes.js:1-103`; MGR-010 tidak ada. Dashboard menyebut inventory 9 layar dan data menunggu API (`ManagerDashboardPage.jsx:52-122`). |

Matrix final 72 layar menjadi sumber acuan audit, bukan angka inventory code lama. Gap di atas harus diselesaikan saat implementasi route/UI dengan mempertahankan baseline dan tanpa membuat perubahan desain Stitch.

State Loading/Empty/Error/Offline dan Retry ada sebagai komponen/foundation/simulasi, tetapi belum terhubung konsisten dengan request fitur nyata: Customer `foundation_screen.dart:61-189`, Driver `driver_foundation_screen.dart:60-177`, Admin `AdminFoundationPage.jsx:69-106`, Manager `ManagerFoundationPage.jsx:66-103`. Client Admin/Manager hanya memiliki helper generik dan pemeriksaan `/health`; tidak ditemukan pemakaian API fitur selain health (`FrontEnd/Admin/src/api/client.js:1-41`, `AdminDashboardPage.jsx:3-120`, padanannya di Manager). Flutter tidak memiliki dependency HTTP pada `pubspec.yaml` dan tidak ditemukan client API Flutter di `lib/`.

Token visual Burnished Amber hadir pada token web dan tema Flutter, misalnya `FrontEnd/Admin/src/styles/tokens.css:1-40`, `FrontEnd/Manager/src/styles/tokens.css:1-40`, `FrontEnd/pelanggan/lib/core/theme/app_colors.dart:1-20`, dan `FrontEnd/driver/lib/core/theme/app_colors.dart:1-20`. Kesesuaian build/render aktual **UNKNOWN** karena audit tidak menjalankan aplikasi.

## 3. Backend

**Status: PARTIAL sebagai fondasi; BLOCKED untuk transaksi MVP.**

- Struktur modular tersedia di `BackEnd/src/modules/` untuk auth, customer, driver, kendaraan, lokasi, pricing, orders, matching, trips, cancellation, payments, earnings, history, notifications, support, Admin, Manager dan CR-001; semuanya diregistrasi oleh `BackEnd/src/app.js:10-28, 54-76`.
- Validasi request, ukuran JSON 100 KB, rate limiter, request ID, logging, Helmet/CORS, error envelope, JWT verifier, role/client type guard, dan idempotency-key guard sudah memiliki source. Ini adalah kontrol fondasi, bukan bukti semua jalur aman/aktif.
- Auth route registrasi/OTP/login/refresh/reset/logout berakhir di gate TD-08/09/16/17 (`BackEnd/src/modules/auth/auth.routes.js:18-200`). Middleware dapat memverifikasi token, tetapi penerbitan sesi dan pencabutan sesi persisten belum aktif (`authenticate.js`; `databaseClient.js`). Status login end-to-end: **BLOCKED**.
- Tariff estimate dibatasi TD-11/07; order memakai Tunai saja dan berakhir di TD-11/12/16 (`pricing.routes.js:42-83`, `orders.routes.js:26-87`). TD-34 di source menolak QRIS/E-Wallet (`orders.routes.js:64-70`), bertentangan dengan keputusan pemilik terbaru.
- Matching, accept/reject, transisi perjalanan dan pembatalan tervalidasi bentuk payload-nya tetapi ditahan TD-12/13/16 (`matching.routes.js:21-64`, `trips.routes.js:25-75`, `cancellations.routes.js:15-49`). Tidak ada service/repository/worker matching yang ditemukan pada inventory source.
- Tunai: endpoint konfirmasi tersedia sebagai placeholder 501 menunggu TD-14; digital payment attempt, webhook, timeout 5 menit, retry dan fallback Tunai belum ditemukan. `payments.routes.js:11-42`; `orders.routes.js:64-70`.
- Empat layanan: daftar kode/route CR-001 tersedia, tetapi katalog Makanan, order Makanan/Kirim dan Promo semuanya blocked handler CR001-TBD (`cr001.routes.js:30-190`). Business logic empat layanan: **BLOCKED**.
- Bantuan memiliki respons konfigurasi placeholder; pengaduan intake/tindak lanjut ter-gate TD-21/29 (`support.routes.js:22-111`). Tidak ditemukan modul chat atau SOS di `BackEnd/src/modules/`.
- Log request tersedia, namun `buildAuditEntry()` hanya membuat objek tersanitasi dan tidak dipanggil oleh sink/persistence yang ditemukan (`BackEnd/src/utils/audit.js:35-73`). Audit log operasional: **PARTIAL/BLOCKED**.

## 4. Database dan model data

**Status: BLOCKED; belum ada persistence atau migrasi.**

`databaseClient.js:7-37` selalu menolak operasi database; default `DB_ENABLED=false` ada di `config/env.js:79` dan `.env.example:12`. `BackEnd/package.json:13-18` tidak memuat driver MySQL/ORM/query builder. `BackEnd/src/db/migrationPlan.js:4-57` hanya deklarasi lima batch dengan `executed:false`; tidak ada `.sql` atau migration directory pada file repository yang ditemukan. `DATABASE_DECISION_READINESS_TAHAP_2B.md:6-20` juga mencatat gate TD-16/17 dan isu migration plan.

| Kebutuhan data | Keadaan yang ditemukan | Status |
|---|---|---|
| Customer, Driver, Admin, Manager | `users`/`drivers` ada sebagai entitas konseptual; role/provisioning dan sesi masih TD-08/09/26/29. | **PARTIAL/BLOCKED** |
| Merchant, menu, food order/items | Hanya proposed (`schemaManifest.js:30-36`); merchant lifecycle, kardinalitas dan status belum diputuskan pada dokumen lokal. Tidak ada portal Merchant terpisah pada baseline. | **BLOCKED** |
| Kirim Barang | `shipment_details` proposed; dokumen lokal belum memasukkan bukti foto/nama penerima yang kini menjadi requirement eksplisit. Storage/retensi/akses belum tersedia. | **BLOCKED** |
| Promo/redemption | `promos` tercatat konseptual dan `promo_redemptions` proposed; rule dan redemption blocked. | **BLOCKED** |
| Tunai/QRIS/E-Wallet | `payments` konseptual untuk Tunai; metode digital didokumentasikan Fase 2. Tidak ada `payment_attempts` aktif/schema yang disetujui. | **BLOCKED** |
| Rating dua arah | `ratings` muncul di `CORE_TABLES`, sekaligus `INACTIVE_MVP` di `DEFERRED_TABLES`; migration batch 0005 memasukkannya tanpa TD-21 (`schemaManifest.js:3-15, 40-44`; `migrationPlan.js:52-56`). Keputusan rating opsional terbaru belum direkonsiliasi ke skema. | **BLOCKED** |
| Pengaduan | `complaints` konseptual; database decision readiness menyebut intake Customer/Driver bergantung TD-21. Requirement pemilik kini memasukkannya ke MVP. | **BLOCKED** |
| Chat, SOS, alamat tersimpan, favorit | Tidak ditemukan tabel/entity atau migration untuk kebutuhan tersebut dalam manifest/plan. | **NOT STARTED** |
| Audit log | `audit_logs` proposed; helper kode belum menulis ke storage. | **BLOCKED** |
| Pencegahan duplikasi transaksi | Order idempotency-key guard ada; payment-attempt idempotency, webhook deduplication dan transaction/unique constraints belum ada. | **PARTIAL/BLOCKED** |

Isu gate yang sudah dicatat pada `DATABASE_DECISION_READINESS_TAHAP_2B.md:12-20`: `migrationToolLocked:false` walau tool tidak tersedia; `assertMigrationAllowed()` hanya memeriksa TD-16/17, bukan gate per batch; `ratings` berada dalam batch tanpa TD-21; `pendingDecisions` hanya TD-16/17. Status migration dalam runtime: **UNKNOWN** (tidak dijalankan), sedangkan source menyatakan seluruh batch `executed:false`.

## 5. API

**Status: PARTIAL sebagai katalog route/contract; belum menjadi API fitur MVP aktif.**

- API Specification `v0.2` menyatakan draft dan menggambarkan beberapa service sebagai proposed/blocked (`documentation/API_SPECIFICATION.md:1-20`).
- Middleware request validation dan error envelope tersedia. Banyak handler route tidak mengakses repository dan mengembalikan blocked/TBD 501; contoh orders, payment, matching, status, CR-001 di bagian backend.
- Request/response lengkap dan konsisten untuk requirement baru **UNKNOWN / tidak tersedia** bagi: timeout digital 5 menit, retry/fallback Tunai, `payment_attempts`, webhook, bukti foto/nama penerima, chat, live-location sharing, SOS, saved address/favorites, rating optional, dan intake complaint yang baru disetujui.
- Role checks ada di sebagian route; Manager namespace dijaga GET/HEAD oleh `requireManagerReadOnly()` (`authorize.js:38-61`) dan export ditolak 403 (`manager.routes.js:76-90`). Namun laporan/dashboard manager masih 501 pada TD-23/15/16 (`manager.routes.js:34-74`). Granular Admin permission default-deny sampai disetujui (`authorize.js:65-83`), sehingga beberapa route tidak dapat beroperasi.
- Status layanan dan pembayaran dimodelkan berbeda dalam dokumen konseptual, tetapi runtime workflow persistence/transisi belum ada. API khusus gateway/webhook tidak ditemukan; API spec menyebut webhook nonaktif Fase 2 pada versi lama (`API_SPECIFICATION.md:3567-3576`), bertentangan dengan keputusan digital payment MVP terbaru.

## 6. Keamanan

**Status: PARTIAL; belum dapat dinyatakan aman untuk produksi.**

- Positif: token JWT diverifikasi; role, tipe client, status akun, `sid`, dan callback revocation diperiksa (`authenticate.js`); endpoint dapat dibatasi role/client; Manager write methods ditolak di backend (`authorize.js:4-61`).
- Batas aktual: auth issuance/session/revocation masih gated; database/session revoke belum tersedia; granular permission map dan provisioning role belum disahkan/diimplementasikan. `requirePermission()` menggunakan allowlist approval kosong secara default (`authorize.js:65-83`).
- Audit helper meredaksi beberapa secret namun tidak persist; audit log merupakan dependency penting untuk mutasi Admin, pembayaran, dokumen, role, keluhan, dan SOS.
- Penyimpanan dokumen/foto nyata belum aktif; provider stub TD-27. Retensi lokasi, bukti kirim, audit, dan payment attempts belum ditetapkan secara teknis. Kontrol akses object storage/webhook tidak ditemukan.
- Manager 100% Read-Only requirement cocok dengan guard backend pada method API dan export gated; database-level read-only/user grants **UNKNOWN** karena belum ada DB.
- Build/review keamanan runtime, dependency audit, TLS, rate-limit lintas instance, CSP/CORS production, secret-store, webhook signature/replay protection: **UNKNOWN** atau belum ditemukan konfigurasi source yang membuktikannya.

## 7. Infrastruktur dan distribusi

| Komponen | Status | Bukti |
|---|---|---|
| Environment | **PARTIAL** | Contoh config ada; `.env.example` kosong untuk JWT secrets dan `DB_ENABLED=false` (`BackEnd/.env.example:12,27-28`). File `.env` lokal yang diperiksa tidak ditemukan; secret manager/production env **UNKNOWN**. |
| Database/service | **BLOCKED** | Client stub; tidak ada driver, DDL, atau migration tool. Status service database aktual **UNKNOWN** karena tidak diperiksa/dijalankan. |
| File storage | **BLOCKED** | `privateDocumentStorage` hanya stub inactive TD-27; default `local_private` tidak membuktikan storage deployment (`BackEnd/src/integrations/storage/privateDocumentStorage.js`). |
| GPS/peta | **BLOCKED** | Provider map inactive TD-07; update/tracking routes gated TD-37/28/06 (`integrations/maps/mapProvider.js`, `modules/locations/locations.routes.js:20-82`). |
| Notifikasi | **BLOCKED** | Push provider stub inactive TD-18; route notifikasi gated TD-18/16 (`integrations/notifications/pushProvider.js`, `modules/notifications/notifications.routes.js:13-51`). |
| Payment gateway | **NOT STARTED** | Tidak ditemukan package/provider/config/webhook/payment-attempt implementation; digital payment baru keputusan pemilik terbaru. Integrasi/merchant/acquirer tetap belum dapat diidentifikasi dari file. |
| CI/CD dan online deployment | **NOT STARTED / UNKNOWN** | Pencarian repository tidak menemukan `.github/workflows`, Dockerfile/compose, atau target deploy pada file yang diperiksa. Build dan distribusi tidak dijalankan; kesiapan online aktual **UNKNOWN**. |

## 8. Technical Decision yang terdampak

Status di kolom kedua adalah status yang masih tertulis di dokumen teknis terbaru yang ditemukan (`TECHNICAL_PLAN.md:749-784`, ditambah `DATABASE_SCOPE_DECISION.md` dan dokumen readiness). Status tersebut **tidak diubah** oleh audit ini. “Terdampak” berarti butuh rekonsiliasi teknis terhadap requirement pemilik; tidak berarti requirement pemilik perlu disetujui ulang.

| TD | Status tercatat saat ini | Requirement/dampak dan bukti |
|---|---|---|
| TD-01 | Non-tunai dinonaktifkan pada MVP: Confirmed | Bertentangan langsung dengan Tunai/QRIS/E-Wallet MVP. `TECHNICAL_PLAN.md:748`; payment code dan API spec juga CASH-only. |
| TD-03 | Tunai aktif: Confirmed | Sequencing baru mengharuskan settlement setelah layanan selesai; mekanisme konfirmasi Tunai tetap TD-14. `TECHNICAL_PLAN.md:750-751,761`. |
| TD-06 | TBD | Realtime offer/tracking; dibutuhkan untuk berbagi lokasi dan kemungkinan chat teks/SOS. `TECHNICAL_PLAN.md:753`. |
| TD-07 | TBD | Provider peta/geocoding/rute/ETA untuk order, Kirim, berbagi lokasi dan SOS. `TECHNICAL_PLAN.md:754`. |
| TD-08 | TBD | OTP/identity untuk akses semua app dan data saved address/favorite. `TECHNICAL_PLAN.md:755`. |
| TD-09 | Proposed/TBD | Session/revocation dibutuhkan untuk semua fitur berautentikasi. `TECHNICAL_PLAN.md:756`. |
| TD-10 | Read-only Manager Confirmed; matrix/edit/export TBD | Requirement Manager 100% Read-Only menutup ruang mutasi; matriks granular dan ekspor perlu tetap konsisten. `TECHNICAL_PLAN.md:757`. |
| TD-11 | TBD | Tarif Ojek/Mobil dan server quote; tarif Makanan/Kirim masih CR001-TBD-02. `TECHNICAL_PLAN.md:758`; PRD `:959-962`. |
| TD-12 | TBD | Matching Ojek/Mobil, timeout/retry Driver; Kirim matching CR001-TBD-03. `TECHNICAL_PLAN.md:759`; PRD `:961-963`. |
| TD-13 | Proposed/TBD | State/status, cancellation/fees, `DRIVER_ARRIVED`, payment sequencing; pembatalan/refund tetap belum ditetapkan. `TECHNICAL_PLAN.md:760`; PRD `:959-965`. |
| TD-14 | TBD release gate | Konfirmasi Tunai setelah service completion; digital retry/fallback harus tidak menyamakan COMPLETED dan PAID. `TECHNICAL_PLAN.md:761`; `payments.routes.js:28-42`. |
| TD-15 | TBD release gate | Komisi empat layanan dan pendapatan setelah metode pembayaran diperluas. `TECHNICAL_PLAN.md:762`; PRD `:963`. |
| TD-16 | Proposed | Model/tabel untuk payment attempts, ratings, complaints, chat, SOS, addresses/favorites, POD dan Audit Log perlu direkonsiliasi table-by-table. `TECHNICAL_PLAN.md:763`; `DATABASE_SCOPE_DECISION.md:30-73`. |
| TD-17 | TBD | DB engine, driver/query/migration tooling dan transaksi/idempotensi payment. `TECHNICAL_PLAN.md:764`; `BackEnd/package.json:13-18`. |
| TD-18 | TBD | Event delivery untuk payment, chat, SOS, complaint, layanan dan notifikasi. `TECHNICAL_PLAN.md:765`. |
| TD-19 | TBD | Retensi/backup lokasi, foto POD, audit dan payment attempts. `TECHNICAL_PLAN.md:766`. |
| TD-21 | Deskripsi/status ambigu pada plan; DB docs menyebut rating inactive dan complaint intake blocked | Keputusan baru membuat rating dua arah opsional dan pengaduan MVP; formal scope/acceptance/API/schema harus diselaraskan tanpa mengganti status TD otomatis. `TECHNICAL_PLAN.md:768`; `DATABASE_SCOPE_DECISION.md:61-64`; PRD `:511-526`. |
| TD-22 | TBD | Chat, share location, SOS dasar, Bantuan, nomor/support workflow dan isi akun. `TECHNICAL_PLAN.md:769`. |
| TD-23 | TBD | KPI empat layanan, payment attempts/settlement, promo, rating dan report; Manager tetap hanya agregat baca-saja. `TECHNICAL_PLAN.md:770`. |
| TD-24 | TBD | Hosting/CI/CD/observability/SLO untuk aplikasi online dan callback payment. `TECHNICAL_PLAN.md:771`. |
| TD-25 | Label fase roadmap Confirmed; jadwal/aktivasi F2 TBD | Keputusan empat layanan untuk MVP mengubah asumsi fase lama; perlu kriteria aktivasi tanpa meminta ulang keputusan cakupan. `TECHNICAL_PLAN.md:772`; `DATABASE_SCOPE_DECISION.md:23-25`. |
| TD-26 | TBD | Role cardinality/provisioning; memberi akses Merchant tidak disetujui karena tidak ada portal terpisah; Manager tetap no-write. `TECHNICAL_PLAN.md:773`. |
| TD-27 | TBD | Storage privat untuk dokumen Driver dan foto bukti serah terima. `TECHNICAL_PLAN.md:774`; storage adapter inactive. |
| TD-28 | TBD | Retensi lokasi, bukti pengiriman, alamat tersimpan, chat/lokasi dan audit. `TECHNICAL_PLAN.md:775`. |
| TD-29 | Matriks TBD; MFA Proposed | Permission setiap role, Admin/complaint/payment operations, Manager 100% read-only dan akses data sensitif. `TECHNICAL_PLAN.md:776`. |
| TD-31 | Confirmed working baseline; PRD/dokumen tetap draft | Tambahan requirement pemilik mengubah baseline acceptance teknis; dokumen lokal perlu crosswalk baru, status tidak diubah. `TECHNICAL_PLAN.md:778`; PRD header/status. |
| TD-33 | TBD | Kapasitas/definisi beban; ruang lingkup empat layanan, retries, chat/location increases workload. `TECHNICAL_PLAN.md:780`. |
| TD-34 | Non-tunai nonaktif MVP Confirmed; aktivasi F2 TBD | Konflik langsung dengan QRIS/E-Wallet, timeout 5 menit, retry/fallback Tunai yang kini disetujui. `TECHNICAL_PLAN.md:781`; `orders.routes.js:64-70`; `schemaManifest.js:43`. |
| TD-35 | TBD | Dokumen desain dan token; baseline Urban Prestige serta 72 screens kini normatif, sementara scaffold inventory code masih lama. `TECHNICAL_PLAN.md:782`; `DESIGN_FREEZE_FINAL.md:9-20`. |
| TD-36 | TBD | Kelayakan kendaraan, service mapping dan kendaraan Kirim. `TECHNICAL_PLAN.md:783`; CR001-TBD-03. |
| TD-37 | TBD | Lifecycle GPS, izin/background/offline/stale/replay untuk tracking, sharing lokasi dan SOS. `TECHNICAL_PLAN.md:784`. |

TD-02, TD-04/05, TD-20, TD-30, TD-32 dan requirement sumber skala umum tidak berubah langsung dari keputusan yang diaudit; gate mereka tetap sesuai dokumen. Ini bukan perubahan status atau penutupan TD.

## 9. CR-001-TBD yang masih relevan

Register PRD masih memuat `CR001-TBD-01..11` (`PRD_SistemTransportasiOnline.md:950-963`). Keputusan pemilik terbaru menyelesaikan cakupan produk tertentu, tetapi tidak menetapkan seluruh detail operasional/teknis; status register tidak diubah di audit ini.

| ID | Isu tersisa setelah keputusan terbaru | Status audit |
|---|---|---|
| 01 | Merchant lifecycle, onboarding, penanggung jawab, operating model/menu; tanpa portal Merchant terpisah | **BLOCKED** untuk operasi/persistence sampai model internal ditetapkan |
| 02 | Tarif Makanan dan biaya/tarif Kirim | **BLOCKED** |
| 03 | Kendaraan/matching Kirim | **BLOCKED** |
| 04 | Batas jenis/ukuran/berat/nilai/barang terlarang; bukti foto/nama penerima sudah requirement, tetapi schema/storage/policy belum ada | **PARTIAL/BLOCKED** |
| 05 | Komisi/pembagian hasil empat layanan | **BLOCKED** |
| 06 | Pembatalan dan biaya per layanan; refund, void, sengketa digital tetap **NEEDS OWNER APPROVAL** | **NEEDS OWNER APPROVAL** untuk kebijakan refund digital; selebihnya **BLOCKED** |
| 07 | Promo eligibility, stacking, kuota, limit, periode, reservation/expiry/reversal | **BLOCKED** walau cakupan promo empat layanan telah disetujui |
| 08 | Pembayaran Makanan/Kirim, interaksi promo dan pembayaran, gateway/attempt/retry/fallback details | Metode, timeout 5 menit, retry dan fallback Tunai adalah keputusan pemilik; provider/webhook/persistence tetap **BLOCKED** |
| 09 | Provider/integrasi Merchant, peta, pembayaran, notifikasi dan pihak ketiga | **BLOCKED** |
| 10 | Fase/kriteria aktivasi layanan dan Promo | Cakupan MVP empat layanan telah diputuskan; activation criteria/technical release gates masih **BLOCKED** |
| 11 | Status khusus dan peran merchant dalam alur internal | Tanpa portal terpisah tidak menentukan hak internal; lifecycle tetap **BLOCKED** |

## 10. Blocker sebelum implementasi fitur terkait

1. **Rekonsiliasi dokumentasi requirement:** PRD/MFL/matrix/API/DB masih menunjukkan pembayaran non-tunai, rating, complaint, chat/SOS, POD dan feature scope yang berbeda dari keputusan pemilik terbaru. Catat keputusan yang sudah diberikan tanpa meminta persetujuan ulang; jangan mengubah status TD otomatis.
2. **Database gate:** TD-16/17 belum selesai, no driver/tool/DDL, `DB_ENABLED=false`; jangan jalankan migrasi.
3. **Order core:** tarif, matching, state machine, cancellation, transaksi/idempotensi dan assignment belum aktif (TD-11/12/13/36/37).
4. **Payment:** runtime hanya CASH dan konfirmasi CASH gated; digital provider, payment attempts, webhook signature/replay, 5-minute timeout, retry, fallback, reconciliation serta status settlement belum ada (TD-01/14/17/34, CR001-TBD-08/09). Refund/void/dispute digital: **NEEDS OWNER APPROVAL**.
5. **Layanan tambahan:** Merchant/Makanan/Kirim/Promo route diblokir dan schema proposed; prices, matching, package evidence/storage and redemption rules unresolved (CR001-TBD-01..11).
6. **Auth and role:** OTP/session issuance, provisioning, Admin permission registry and identity storage not active (TD-08/09/26/29).
7. **Sensitive features:** private file storage, retention/deletion, audit persistence, support/SOS/contact handling and notification channels not active (TD-18/19/22/27/28).
8. **Frontend coverage:** app route inventory totals 65, not the 72-screen baseline (24+18+14+9); feature API clients are not connected beyond web health check.
9. **Reporting/operations:** Manager metrics, formulas, period/timezone, data access and aggregates gated (TD-10/23/29); no Manager write privilege may be introduced.
10. **Release infrastructure:** deploy target, production environment/secrets, private storage, mapping/payment providers, monitoring and distribution pipeline not evidenced; runtime readiness unknown.

## 11. Urutan implementasi MVP yang direkomendasikan

Urutan ini adalah rekomendasi berdasarkan dependency yang ditemukan, bukan status approval baru:

1. Sinkronkan requirement yang telah disetujui ke PRD/MFL/matrix/API/DB decision record; pertahankan 72 screen dan 100% Manager Read-Only. Rekonsiliasi TD tanpa mengubah statusnya otomatis.
2. Tutup pilihan teknis/auth/security dasar (TD-07/08/09/16/17/26/29), setup environment dan database yang disetujui; baru siapkan migrasi setelah otorisasi terpisah. Jangan aktifkan DB saat audit.
3. Implementasikan dan verifikasi auth/session, role/provisioning, permission/default-deny, logging/audit persistence, private storage dan retensi minimum.
4. Implementasikan order Ojek/Mobil: harga/quote, matching atomik, status, cancellation, GPS/tracking, penyelesaian, lalu Tunai dan komisi sesuai keputusan teknis terkait.
5. Tambahkan QRIS/E-Wallet sesuai keputusan pemilik: attempt idempotency, expiry 5 menit, retry/fallback Tunai, webhook verification dan settlement. Tahan refund/void/dispute sampai keputusan `NEEDS OWNER APPROVAL` didapat.
6. Implementasikan Makanan dan Kirim, merchant/menu internal tanpa portal terpisah, bukti foto/nama penerima, Promo lintas layanan, serta status/pembayaran setelah aturan CR-001 dan persistence direkonsiliasi.
7. Implementasikan rating opsional, pengaduan, chat teks, berbagi lokasi, SOS dasar, Bantuan, alamat/favorit serta notifikasi sesuai retensi, permission dan provider.
8. Lengkapi Customer 27, Driver 18, Admin 17, Manager 10 route/UI dari baseline; integrasikan API dan pastikan state loading/empty/error/offline/retry berasal dari kondisi nyata. Manager hanya baca.
9. Lengkapi definisi KPI/report dan permission Manager, lalu lakukan integrasi/keamanan/UAT dan deploy/distribusi setelah toolchain dan environment ditetapkan.

## 12. Pekerjaan yang sudah ada dan tidak perlu diulang

- Struktur empat aplikasi frontend dan Express backend sudah tersedia.
- Ada route inventory/foundation scaffold: Customer 24, Driver 18, Admin 14, Manager 9; ketidaksesuaian jumlah telah diidentifikasi, sehingga scaffold existing dapat dilanjutkan dan tidak perlu dibuat ulang dari nol.
- Ada middleware request ID, request logger, security headers/CORS, error handling, validation, JWT verification, role/client guards, default-deny permission, rate limiting dan idempotency-key validation.
- Ada service stubs eksplisit untuk Maps, OTP, push notification dan private storage; jangan anggap provider aktif.
- Ada route contracts/gates untuk order, matching, trip/cancellation, payment Tunai, Admin/Manager, Makanan/Kirim/Promo; reuse sebagai input rekonsiliasi, bukan bukti business logic berjalan.
- Ada DB schema manifest, static migration plan dan readiness/proposal docs; tidak perlu membuat proposal inventaris baru, tetapi status/gate dan model perlu direkonsiliasi.
- Baseline Design Freeze Final, Master Feature List dan Feature-to-Screen Matrix tersedia dan harus dipertahankan; tidak perlu mengulang desain Stitch.
- Test files ditemukan (`BackEnd/src/tests/` dan test widget), tetapi tidak dijalankan. Hasil pass/fail **UNKNOWN**.

## 13. Rekomendasi keputusan pemilik proyek

Tidak diperlukan persetujuan ulang untuk keputusan yang secara eksplisit dinyatakan telah disetujui dalam permintaan audit. Rekomendasi pemilik adalah mengarahkan rekonsiliasi dokumentasi/teknis berikut tanpa mengubah status TD secara otomatis:

1. Catat keputusan langsung terbaru ke PRD dan Master Feature List/Matrix sebagai update dokumentasi resmi, khususnya digital payment timeout/retry/fallback, POD, chat/location/SOS, complaints, addresses/favorites dan Audit Log.
2. Minta pemilik teknis memetakan efek requirement tersebut ke TD-01/03/06–19/21–29/31/33–37 dan CR001-TBD; tandai konflik TD-01/34 dengan pembayaran digital MVP secara terbuka sampai pemilik menetapkan record teknisnya.
3. Tetapkan kebutuhan implementasi pembayaran eksternal (provider/acquirer, credential custody, callback/security, settlement, timeout/retry/fallback) tanpa mengubah keputusan kebijakan refund yang masih terbuka.
4. Putuskan field/retensi/permission untuk foto bukti kirim, lokasi yang dibagi, chat, SOS, saved addresses/favorites dan audit trail sebelum DDL/API implementasi terkait.
5. Tetapkan satu rencana aktualisasi screen routes terhadap matrix final 72 tanpa menambah/menghapus screen dan tanpa mengubah desain Stitch.
6. Pertahankan `NEEDS OWNER APPROVAL` untuk refund, void, dan sengketa setelah pembayaran digital terverifikasi; selesaikan sebelum alur tersebut diimplementasikan.

## Kesimpulan

**MVP end-to-end: BLOCKED.** Repository memiliki fondasi yang berguna dan beberapa kontrol keamanan/gate, tetapi fitur bisnis belum tersambung ke persistence, provider, API nyata, atau seluruh route baseline. Tidak ada migrasi yang dilakukan atau direkomendasikan saat audit ini berlangsung. Hasil build/test/runtime tetap **UNKNOWN**. Implementasi menunggu penyelesaian blocker teknis dan sinkronisasi dokumen terhadap keputusan pemilik yang sudah diberikan.
