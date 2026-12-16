# DATABASE SCOPE & OWNER DECISION
## Tahap 2D — Proyek OJEK ONLINE

**Tanggal:** 9 Desember 2026  
**Status:** Dokumen keputusan ruang lingkup untuk ditinjau pemilik proyek. Bukan persetujuan TD, spesifikasi DDL, atau izin implementasi.

### Label status

- **CONFIRMED** — keputusan yang memang tercatat telah disetujui dalam sumber proyek.
- **PROPOSED** — rancangan yang masih menunggu persetujuan.
- **TBD** — belum diputuskan.
- **RECOMMENDED** — usulan teknis dokumen ini; bukan keputusan pemilik.
- **BLOCKED** — jangan implementasikan sebelum gate terkait disetujui.

## 1. Status Kesiapan Database

**RECOMMENDED assessment: NOT READY for persistence or migrations.** Keputusan TD-16 masih `Proposed`; TD-17, TD-26, dan TD-27 masih `TBD`. `DATABASE.md` berstatus draft untuk ditinjau. `schemaManifest.js` adalah inventaris/kandidat, bukan daftar migrasi MVP yang telah disetujui. `migrationPlan.js` hanya rencana statis lima batch, semuanya `executed: false`; belum ada migration files atau driver/migration tool. `databaseClient.js` adalah stub yang menolak query/transaksi/migrasi. `DB_ENABLED=false` pada `.env.example`, dan konfigurasi default di `env.js` juga `false`.

Backend saat ini tidak mencantumkan MySQL driver, Knex, Prisma, atau Sequelize di `BackEnd/package.json`. Jadi rekomendasi MySQL 8.4 LTS + Knex + mysql2 belum berarti koneksi atau persistence sudah disiapkan.

### Batas produk untuk proposal ini

- **Pra-Final Lock (superseded untuk scope produk):** keputusan lama memfokuskan operasi awal pada Ojek/Mobil dan menyebut non-tunai tidak aktif. Final Requirement Lock menetapkan empat layanan serta Tunai/QRIS/E-Wallet eksternal pascalayanan. Status teknis/migrasi tetap terbuka.
- **CONFIRMED:** kode layanan resmi produk adalah OJEK, MOBIL, FOOD, DELIVERY. Status resmi kode tidak menetapkan fase aktivasi.
- **TBD / BLOCKED:** fase operasi Makanan/Kirim, tarifnya, merchant, kendaraan/matching Kirim, ketentuan Promo, dan pembayaran layanan baru tetap TBD CR-001. Proposal ini tidak memasukkannya ke migrasi MVP.
- **TBD / BLOCKED:** tarif Ojek/Mobil (TD-11), matching (TD-12), pembatalan/state (TD-13), konfirmasi lunas Tunai (TD-14), komisi/pendapatan (TD-15), retensi (TD-28), dan pemilihan kendaraan/lifecycle lokasi (TD-36/37) masih membatasi bagian alur terkait.

## 2. Rekomendasi Ruang Lingkup Tabel MVP

> **RECOMMENDED, pending owner approval:** daftar berikut adalah kandidat persistence minimum untuk alur Ojek/Mobil dan kebutuhan pendukung yang terdokumentasi. Daftar ini bukan keputusan TD-16 dan tidak boleh langsung dipakai sebagai migration batch. Setiap baris tetap terikat dependency dan persetujuan tabel per tabel.

### Kandidat inti Ojek/Mobil

| Tabel | Fungsi MVP yang terdokumentasi | Status saat ini | Dependency / gate | Usulan ruang lingkup |
|---|---|---|---|---|
| `users` | Akun Customer, Driver, Admin, Manager; identitas dan akses | Entitas konseptual; belum disetujui migrasi | TD-08/09, TD-16, TD-26, TD-29 | **RECOMMENDED:** kandidat MVP. Registrasi publik tetap Customer/Driver; role istimewa melalui provisioning terkendali. |
| `drivers` | Profil dan status verifikasi/ketersediaan Driver | Entitas konseptual | TD-16, TD-36/37 | **RECOMMENDED:** kandidat MVP setelah atribut kendaraan dan freshness lokasi dibatasi sesuai keputusan terkait. |
| `vehicles` | Kendaraan Driver untuk Ojek/Mobil | Entitas konseptual; atribut selection/verification TBD | TD-16, TD-36 | **RECOMMENDED:** kandidat MVP; jangan mengasumsikan pilihan kendaraan, status verifikasi, atau mapping service sebelum TD-36. |
| `driver_documents` | Metadata dokumen Driver dan status verifikasi Admin | Entitas konseptual; penyimpanan privat belum dipilih | TD-16, TD-27, TD-29, TD-28 | **BLOCKED** untuk upload nyata sampai TD-27; tabel metadata hanya setelah storage key, akses, audit, retensi dan delete policy disetujui. |
| `services` | Katalog dan parameter layanan/tarif | Entitas konseptual; tarif/aktivasi TBD | TD-11, TD-16; fase CR-001 TBD | **RECOMMENDED:** tabel katalog dapat mendukung kode resmi; untuk operasi MVP hanya Ojek/Mobil yang dapat diaktifkan setelah aturan tarif disahkan. Jangan seed/aktifkan FOOD/DELIVERY sebelum fase disetujui. |
| `orders` | Order, snapshot biaya, assignment, status perjalanan | Entitas konseptual; lifecycle dan pricing belum final | TD-11, TD-12, TD-13, TD-16, TD-36/37 | **RECOMMENDED:** tabel inti MVP, tetapi transaksi nyata tetap blocked oleh gate yang relevan; tidak menetapkan status atau field baru. |
| `driver_locations` | Posisi terkini/histori untuk matching dan tracking | Entitas konseptual; retensi/lifecycle TBD | TD-16, TD-28, TD-37 | **RECOMMENDED:** kandidat MVP hanya dengan minimalisasi data dan retensi yang disetujui; lokasi stale/offline tidak boleh diperlakukan sebagai posisi live. |
| `payments` | Catatan metode/status pembayaran terpisah dari status order | Entitas konseptual | TD-14/16/34 | Candidate untuk Tunai, QRIS, E-Wallet eksternal setelah selesai. Requirement final; schema dan integrasi tetap GATED. Order selesai tidak otomatis `PAID`; konfirmasi Tunai menunggu detail TD-14. |

### Tabel pendukung kandidat MVP — masih Proposed

| Tabel | Kebutuhan | Status / dependency | Usulan |
|---|---|---|---|
| `order_offers` | Penawaran, accept/reject/timeout, matching anti-claim ganda | **PROPOSED**, TD-12/13 dan TD-16 | Kandidat MVP karena matching adalah alur Ojek/Mobil; jangan implementasikan sebelum timeout, retry, state dan transaction gate disetujui. |
| `order_status_history` | Riwayat transisi order dan actor | **PROPOSED**, TD-13/16 | Kandidat MVP untuk jejak status; perubahan history sebaiknya atomik dengan perubahan order setelah state disahkan. |
| `audit_logs` | Jejak aksi sensitif (verifikasi, role, dokumen, perubahan operasional) | **PROPOSED**, TD-16/19/27/29 | Rekomendasikan mekanisme audit sebelum aksi sensitif aktif. Keputusan apakah tabel khusus atau mekanisme lain tetap TD-16; jangan mengasumsikan payload/retensi. |
| `otp_challenges` | Tantangan OTP, expiry, attempt dan resend | **PROPOSED**, TD-08/16 | OTP adalah kebutuhan MVP, tetapi datastore MySQL vs alternatif, identitas, kanal, TTL dan rate controls belum diputuskan. Jangan menetapkan tabel MySQL sebelum itu. |
| `user_sessions` | Session/refresh token dan revocation | **PROPOSED**, TD-09/16/26 | Kandidat hanya jika model sesi yang disetujui memerlukan persistence database; lifecycle, rotation/recovery, dan data minimization perlu keputusan. |
| `notifications` | Riwayat notifikasi in-app | **PROPOSED**, TD-18/16 | Kandidat bila kontrak `GET /notifications` termasuk MVP; simpan in-app terpisah dari push/SMS. Kanal/provider tetap gated. |

## 3. Tabel Ditunda, Proposed/TBD, dan Opsional

| Tabel | Klasifikasi sumber | Dependency | Rekomendasi ruang lingkup |
|---|---|---|---|
| `driver_earnings` | Entitas inti konseptual; nilai finansial belum final | TD-15, TD-16 | **BLOCKED:** jangan menghitung/mengisi komisi atau pendapatan bersih sampai formula, pembulatan, waktu pengakuan, dan perlakuan pembatalan disetujui. |
| `complaints` | Entitas inti konseptual; penerimaan/aktor berkonflik di pemetaan PRD | TD-21, TD-16 | **BLOCKED:** tahan tabel/endpoint intake sampai owner menetapkan Customer vs Driver, hubungan dengan Bantuan, dan acceptance. Tindak lanjut Admin yang disetujui perlu audit. |
| `promos` | Entitas historis inti; Promo adalah scope CR-001 | CR001-TBD-07/08/10, TD-16 | **BLOCKED from MVP migration:** aturan eligibility, stacking, kuota, reservasi/reversal, layanan dan fase belum disetujui. Jangan aktifkan Promo atau diskon. |
| `ratings` | Entitas konseptual; keputusan produk menetapkan rating Customer–Driver opsional dua arah | TD-16/21 | Schema/retensi belum disahkan; manifest/migration conflict batch 0005 tanpa gate TD-21 tetap harus diperbaiki sebelum migrasi. Opsional bukan berarti wajib aktif atau boleh dimigrasikan. |
| `support_configs` | Tabel pendukung **PROPOSED** | TD-22/16 | Opsional untuk konfigurasi Bantuan; nilai kontak dan permission belum disetujui. Jangan memasukkan kontak dummy. |
| `merchants`, `menu_items`, `food_orders`, `food_order_items` | CR-001 **PROPOSED** | CR001-TBD-01/02/06/10/11, TD-16 | Tunda dari migrasi MVP; operasi Makanan, merchant lifecycle, harga, state, dan cardinality belum diputuskan. |
| `shipment_details` | CR-001 **PROPOSED** | CR001-TBD-03/04/06/10/11, TD-16 | Tunda; detail paket, kendaraan, barang yang diizinkan, kontak, retensi, dan state belum disahkan. |
| `promo_redemptions` | CR-001 **PROPOSED** | CR001-TBD-07/08/10, TD-16 | Tunda sampai aturan Promo dan transaksi/kuota disetujui. |
| `activity_flags` | **TBD**, deferred manifest | TD-32 | **BLOCKED:** fraud signal manual vs otomatis, lifecycle dan akses belum ditetapkan. |
| `payment_attempts` | Kandidat entity; model schema belum final | TD-16/17/34, CR001-TBD-08/09 | Requirement timeout 5 menit/retry/fallback final; provider, callback, idempotensi dan max retry terbuka. GATED, bukan penundaan scope produk ke Fase 2. |
| `manager_reports` | **PROPOSED_OPTIONAL**, deferred manifest | TD-10/23/29 | Tidak perlu tabel materialisasi pada MVP awal; Manager tetap read-only. Pertimbangkan query agregat/DB view hanya setelah definisi KPI dan hak akses disetujui. |
| `service_pricing_versions` | **PROPOSED_OPTIONAL**, deferred manifest | TD-11 | Tunda; kebutuhan histori dapat ditinjau setelah tarif dan kebutuhan audit disahkan. |

> `CORE_TABLES` berarti daftar konseptual di manifest, bukan status “approved MVP”. Pencantuman `promos`, `ratings`, atau `driver_earnings` pada inventaris tidak memberi izin migrasi atau aktivasi.

## 4. Matriks Hubungan Antartabel

Hubungan di bawah merangkum rancangan yang sudah tertulis; bukan persetujuan FK atau deletion policy final.

| Relasi terdokumentasi | Kebutuhan integritas | Gate / catatan |
|---|---|---|
| `users` 1 — 0..1 `drivers`; `drivers` 1 — N `vehicles`, `driver_documents`, `driver_locations` | Akun/profil dan kepemilikan data Driver | Role/provisioning TD-26; pemilihan kendaraan TD-36; lokasi TD-37. |
| `users` 1 — N `orders` sebagai Customer; `drivers` 0..1 — N `orders`; `services` 1 — N `orders`; order memiliki `vehicle` opsional sesuai rancangan | FK dan validasi owner/assignment di backend | TD-11/12/13/36. Jangan menganggap semua service aktif. |
| `orders` 1 — N `order_offers`, `order_status_history`, `driver_locations`; `drivers` 1 — N `order_offers` | Matching, kronologi state, tracking | TD-12/13/28/37. Mutasi klaim/status perlu transaksi atomik setelah gate. |
| `orders` 1 — 1 `payments`; `orders` 0..1 — 1 `driver_earnings` | Pisahkan lifecycle perjalanan, pembayaran, dan earnings | `PAID` menunggu TD-14; nilai earnings menunggu TD-15. |
| `driver_documents` N — 1 `drivers`; verifier N — 1 `users` | Akses per pemilik dan Admin berizin | File di luar MySQL pada private storage; TD-27/29 menentukan akses dan audit. |
| `orders` 1 — N `complaints`; `users` sebagai reporter/handler | Riwayat aduan dan tindak lanjut | TD-21 menentukan penerimaan/aktor; handler tidak berarti Manager memiliki write access. |
| `users` 1 — N `user_sessions`/`notifications`; order optional pada notification | Sesi dan notifikasi terkait akun | TD-09/18; FK/cascade dan retensi perlu disetujui. |
| CR-001 `merchants` 1 — N `menu_items`; order Makanan ke `food_orders`/`food_order_items`; `shipment_details` ke order; Promo ke redemption | Relasi masih berdasarkan rancangan CR-001 | Jangan memilih one-vs-many merchant per order, optionality, atau FK delete rule sebelum CR001-TBD dan TD-16. |

**RECOMMENDED:** finalkan FK, nullability, unique constraints, index, dan aturan delete/anonymization di TD-16 table-by-table setelah aturan lifecycle dan retensi terkait disetujui. Jangan menambahkan constraint bisnis baru dari proposal ini.

## 5. Data Sensitif dan Perlindungan

- `users`: password hanya hash; nomor HP/email dan role perlu akses minimum. OTP tidak boleh plaintext. Identitas dan kanal OTP masih TD-08.
- `driver_documents`: KTP/SIM/STNK dan nomor dokumen sangat sensitif. `DATABASE.md` mensyaratkan nomor terenkripsi AES-256-GCM dan file privat tanpa URL publik; TD-27 harus memilih provider, key handling, authorized Admin access, expiry/access method, audit, retensi dan delete. **Jangan unggah dokumen nyata sekarang.**
- `orders`/`driver_locations`: alamat dan koordinat mengungkap perjalanan/lokasi individu. Batasi akses berdasar assignment/owner, jangan berikan lokasi mentah kepada Manager, tetapkan retensi dan penghapusan melalui TD-28/37.
- `payments`: jangan simpan data kartu/instrumen pembayaran; hanya metode/status cash dalam scope ini. Jangan membuat status `PAID` tanpa keputusan TD-14.
- `audit_logs`: jangan mencatat password, OTP, bearer/refresh token, atau payload dokumen; redaksi, retention dan hak baca masih perlu diputuskan.
- Manager dashboard: default read-only dan agregat. Otorisasi harus di backend, bukan hanya disembunyikan di UI; jangan expose dokumen atau PII mentah.
- Dummy/fixture harus terpisah dari data transaksi nyata dan tidak boleh masuk laporan produksi.

## 6. Konsistensi Database, API, dan PRD

1. **Empat kode vs operasi:** Final Lock menetapkan OJEK, MOBIL, FOOD, DELIVERY sebagai empat layanan resmi. Fase dan kesiapan operasional Makanan/Kirim tetap TBD-10. Kontrak legacy Ojek/Mobil yang CASH-only tidak menggambarkan keseluruhan requirement payment baru; integrasi semua layanan tetap gated sampai keputusan teknis/operasional.
2. **Pembayaran:** API membatasi metode Ojek/Mobil ke `CASH`, menolak non-tunai MVP, dan menyediakan placeholder konfirmasi lunas yang nonaktif sebelum TD-14. Order `COMPLETED` tidak berarti payment `PAID`. Migration/persistence tidak boleh menyiratkan settlement final.
3. **Tarif dan lifecycle:** API meng-gate estimasi tarif final ke TD-11, matching ke TD-12, transisi/pembatalan ke TD-13. Adanya tabel `orders` tidak membuka gate ini.
4. **Earnings:** API hanya boleh mengembalikan komisi/pendapatan final setelah TD-15. Tabel `driver_earnings` tidak perlu masuk MVP persistence sebelum aturan pencatatan disetujui.
5. **Keluhan dan Bantuan:** PRD/Technical Plan mencatat bahwa pemetaan FR-20 dan AC-P11 (Bantuan) tidak membuktikan formulir keluhan diterima. Endpoint keluhan gated TD-21; jangan menyamakan `support_configs` dengan `complaints`.
6. **Rating dan Promo:** rating dua arah opsional merupakan requirement final; schema/gate migrasi belum diputus. Promo resmi untuk empat layanan; rules dan fase aktivasi TBD. Requirement final tidak mengaktifkan tabel.
7. **Kontrak bukan bukti implementasi:** API specification adalah kontrak teknis/draft; route/schema yang didefinisikan tidak berarti database atau seluruh fitur berjalan.

## 7. Rekomendasi Keputusan TD

### TD-16 — Struktur database

**Status saat ini: PROPOSED.** `TECHNICAL_PLAN.md` mendefinisikan TD-16 sebagai tujuh tabel pendukung; keputusan ruang lingkup ini juga memerlukan pemilihan tabel MVP dan finalisasi skema konseptual. **RECOMMENDED:** pemilik menyetujui tabel satu per satu (termasuk daftar eksplisit MVP, deferred, dan nonaktif), hubungan, keys, indexes, nullability, lifecycle, retention dan deletion policy. Jangan menyetujui seluruh 12 entitas inti sebagai satu paket.

### TD-17 — Engine dan tooling

**Status saat ini: TBD.** **RECOMMENDED:** MySQL 8.4 LTS + Knex + mysql2, arsitektur Frontend → Express API → MySQL; client tidak terhubung langsung ke database. Verifikasi patch/support cloud setelah provider dan region ditentukan. Ini rekomendasi, bukan persetujuan atau konfigurasi aktif.

### TD-26 — Role dan provisioning

**Status saat ini: TBD.** **RECOMMENDED:** satu role per akun konsisten dengan `users.role`, empat aplikasi, dan RBAC backend saat ini. Public signup hanya Customer/Driver. Admin/Manager dibuat melalui provisioning yang disetujui owner, tercatat/audited, dan dapat dinonaktifkan/revokasi sesinya. Jangan aktifkan public signup untuk role privileged. Manager tetap read-only, data agregat, tanpa dokumen Driver atau mutasi operasional. Pemilik tetap perlu memilih model dan prosedur provisioning/recovery.

### TD-27 — Dokumen privat

**Status saat ini: TBD.** `DATABASE.md` dan API menetapkan private storage, bukan URL publik; implementasi/stub belum aktif. **RECOMMENDED:** pilih private object storage untuk deployment online hanya setelah provider, biaya, region, encryption/key ownership, proxy vs short-lived signed URL, access audit, retensi, delete dan backup disepakati. Jangan mengaktifkan upload dokumen nyata.

## 8. Audit Gate dan Kesiapan Migrasi

| Temuan aktual | Rekomendasi perbaikan (tanpa perubahan kode pada tahap ini) |
|---|---|
| `CORE_TABLES` mencampur inventaris 12 entitas konseptual dengan pemahaman “core” yang dapat disalahartikan sebagai MVP migration approval; `ratings` ada di daftar ini. | Pisahkan inventory konseptual dari `approvedMvpTables`, Proposed, deferred/nonactive; tabel harus punya status per keputusan. |
| `getMigrationPlanStatus()` mengembalikan `migrationToolLocked: false`, walau driver/tool belum ada dan client tetap melempar `MIGRATION_TOOL_NOT_CONFIGURED`. | Ganti sinyal ambigu dengan `migrationToolConfigured` dan `migrationExecutionAllowed` yang independen; keduanya false sampai prasyarat masing-masing terverifikasi. |
| `assertMigrationAllowed()` hanya menguji dua boolean TD-16/17, tidak membaca batch `requiredGates`. | Validasi gate batch yang diminta terhadap registry persetujuan; batch tak dikenal/missing gate harus ditolak. |
| Batch `0005_cr001_and_phase2_deferred` berisi enam tabel CR-001 dan `ratings`, tetapi `requiredGates` tidak menyertakan TD-21. | Keluarkan `ratings` dari MVP batch; deferred/nonactive perlu gate TD-21 dan release decision tersendiri. Jangan membuka CR-001 batch dengan approval umum TD-16/17 saja. |
| `pendingDecisions` hanya memuat TD-16/17, sementara batch lain mensyaratkan TD-27/36/21/23 dan CR001-TBD-01..11. | Derive daftar pending dari seluruh dependency tabel/batch serta status keputusan; status unknown tidak dianggap approved. |
| Gate belum fail-closed: argumen boolean yang dihilangkan default false saat ini, tetapi setelah keduanya true helper bisa meloloskan tanpa memeriksa requirement batch. | Butuh registry eksplisit `approved`, `pending`, `rejected/unknown`; missing, unknown, false, atau batch tanpa definisi harus memblokir. Jangan membangun eksekutor DDL sebelum ini dan owner approvals selesai. |

Tes setelah otorisasi perubahan kode: cakupan per batch untuk setiap gate, satu gate hilang/unknown menolak, ratings tidak ada di batch MVP, CR-001 tidak lolos dengan approval umum, pending list mengandung semua gate yang belum disetujui, default/unknown fail-closed, serta database/client status tetap nonaktif. Tahap ini tidak membuat kode atau menjalankan test.

## 9. Matriks Keputusan dan Risiko yang Terbuka

| Keputusan | Status | Dependency keputusan | Risiko jika belum diputuskan |
|---|---|---|---|
| TD-16 — tabel dan struktur | **PROPOSED** | TD-08/09/11–16/18–19/21–23/27–29/36–37; CR001-TBD terkait | Salah memasukkan tabel/status, biaya perubahan skema, integritas dan audit tidak konsisten. |
| TD-17 — MySQL/tooling | **TBD** | Provider cloud/region, patch support, runtime, backup/restore, test engine | Tidak dapat membuktikan kompatibilitas, transaksi, migration/rollback, atau kesiapan recovery. |
| TD-26 — role/provisioning | **TBD** | TD-08/09/10/29, users/session schema | Admin/Manager account orphan/terlalu luas; model role salah; Manager mendapat akses tulis/PII. |
| TD-27 — file privat | **TBD** | TD-19/28/29, provider, key management dan audit | File dokumen bocor, kehilangan file, akses lintas instance gagal, retensi/penghapusan tidak dapat dibuktikan. |
| TD-11/12/13 | **TBD** | Pricing, matching, state/cancellation | Order nyata tidak konsisten atau race; nominal/biaya/status tidak sah. |
| TD-14/15 | **TBD** | Cash settlement dan accounting rules | Payment dianggap lunas tanpa bukti; earnings/commission salah atau menyesatkan. |
| TD-21/28/32/34/36/37 | **TBD/deferred** | Complaint, retention, fraud, gateway, vehicle, location | Fitur/retensi/privacy tidak dapat diaktifkan aman; scope bocor ke MVP. |
| CR001-TBD-01..11 | **TBD** | Merchant, food, shipment, pricing, promo, payment, integrations, release | Tabel CR-001 salah cardinality atau mengunci aturan bisnis yang belum disetujui. |

## 10. Checklist Persetujuan Pemilik Proyek

- [ ] Setujui daftar tabel MVP satu per satu pada §2; tandai tabel yang dikecualikan.
- [ ] Setujui final field/key/FK/index/nullability dan deletion/retention per tabel dalam TD-16.
- [ ] Tegaskan layanan aktif MVP adalah Ojek/Mobil; tentukan cara katalog menampilkan FOOD/DELIVERY tanpa mengaktifkan transaksinya.
- [ ] Tutup dependency Ojek/Mobil yang diperlukan (TD-11/12/13/14/15/36/37) atau secara eksplisit tetapkan scope yang diblokir.
- [ ] Putuskan datastore OTP/session dan apakah masing-masing menjadi tabel MySQL (TD-08/09).
- [ ] Putuskan audit mechanism dan complaint intake/scope (TD-16/21/29).
- [ ] Setujui/konfirmasi TD-17: MySQL 8.4 LTS, Knex, mysql2; cloud provider/region, patch, migration, backup/restore, rollback, test engine.
- [ ] Putuskan TD-26: satu vs multi-role dan provisioning/activation/deactivation/recovery Admin/Manager; pertahankan Manager read-only.
- [ ] Putuskan TD-27: storage provider, private access path, encryption/key owner, audit, retention/delete dan backup.
- [ ] Setujui tabel/tahap CR-001 secara terpisah setelah CR001-TBD yang terkait selesai; jangan menganggap approval katalog sebagai approval transaksi.
- [ ] Konfirmasi gate implementasi: belum ada DDL/migration sampai seluruh keputusan dan kesiapan tooling dicatat secara eksplisit.

## 11. Langkah Berikutnya Setelah Persetujuan

1. Minta pemilik proyek mengisi checklist dan merekam status, tanggal, serta ruang lingkup setiap keputusan; rekomendasi dokumen ini tetap bukan approval.
2. Reconcile `DATABASE.md`, API dan PRD untuk layanan aktif, `ratings`, complaint-vs-support, serta migrasi yang dikehendaki.
3. Jika dan hanya jika kode gate diizinkan terpisah, perbaiki manifest/migration plan agar inventory, approval, tool readiness, dan execution permission berbeda; tambahkan tes fail-closed.
4. Finalisasi provider dan TD-17/26/27; kemudian lakukan review spesifikasi skema dan backup/restore plan.
5. Minta persetujuan terpisah sebelum migration file, DDL, pembuatan database online, atau aktivasi persistence.

**Status akhir tahap ini:** rekomendasi ruang lingkup disiapkan untuk keputusan owner. Tidak ada keputusan TD yang diubah atau diasumsikan disetujui.

## 12. Referensi yang Dicocokkan

- `documentation/DATABASE.md` — §B scope/aktor/proteksi, §C teknologi, §D security/transaction, §E ERD, §7 tabel inti dan pendukung, bagian CR-001.
- `documentation/API_SPECIFICATION.md` — kontrak Ojek/Mobil vs CR-001, `GET /services`, payment `CASH`, gate TD-11/12/13/14/15/21/27/36/37, Manager permissions, dan gap register.
- `documentation/PRD_SistemTransportasiOnline.md` — MVP, fase dan availability, pembayaran Tunai, ratings, complaints, Manager, CR-001 dan CR001-TBD-01..11.
- `documentation/TECHNICAL_PLAN.md` — arsitektur, tabel §7, gate transaksi/security, TD register (TD-11..17, TD-21, TD-26..29, TD-32/34/36/37), dependency/crosswalk.
- `documentation/IMPLEMENTATION_BLUEPRINT.md` — repository audit dan pilihan tooling yang pernah diusulkan; temuan lokal lama bukan bukti dukungan cloud saat ini.
- `documentation/DATABASE_DECISION_PROPOSAL.md` dan `documentation/DATABASE_DECISION_READINESS_TAHAP_2B.md` — proposal/readiness terdahulu, dipakai sebagai konteks tambahan dan diverifikasi terhadap sumber terkini.
- `documentation/CHANGE_REQUEST_CR-001_FINAL_REPORT.md` dan `documentation/CHANGE_REQUEST_CR-001_RECONCILIATION_REPORT.md` — scope CR-001 dan batas keputusan yang belum selesai.
- `BackEnd/src/db/schemaManifest.js`, `BackEnd/src/db/migrationPlan.js`, `BackEnd/src/db/databaseClient.js`, `BackEnd/src/config/env.js`, `BackEnd/src/config/constants.js`, `BackEnd/.env.example`, dan `BackEnd/package.json` — status implementasi aktual.


## Addendum Final Requirement Lock (9 Desember 2026)

Status lama pada bagian ini yang menyebut hanya Tunai Ojek/Mobil atau menempatkan non-tunai, Promo, rating, chat/SOS sebagai Fase 2 adalah catatan keputusan pra-lock dan **superseded untuk scope produk**. Status schema/tabel di bawah tetap proposal; addendum ini bukan approval TD-16/17/27 dan bukan izin migrasi.

- Kode katalog resmi tetap OJEK, MOBIL, FOOD, DELIVERY; Promo termasuk empat layanan.
- Requirement payment adalah Tunai, QRIS, E-Wallet eksternal pascalayanan, timeout digital lima menit, retry dan fallback Tunai. Provider/webhook, max retry, idempotensi, dan persetujuan refund/void/sengketa tidak diselesaikan di sini.
- Rating dua arah opsional, bukti Kirim foto/nama penerima, chat teks/location sharing, SOS dasar, Bantuan/pengaduan, alamat tersimpan/favorit, dan Audit Log termasuk scope produk.
- Manager tidak mendapat akses mutasi operasional atau detail PII yang tidak diperlukan. Ekspor CSV read-only dapat tersedia secara bersyarat sesuai `MANAGER_CSV_EXPORT_POLICY.md`; permission, sumber/field, dan gate tetap berlaku.
- Makanan/Kirim/Promo sebagai feature scope bukan berarti operation phase/activation disetujui. CR001-TBD-10 tetap pada jadwal dan kriteria aktivasi.
