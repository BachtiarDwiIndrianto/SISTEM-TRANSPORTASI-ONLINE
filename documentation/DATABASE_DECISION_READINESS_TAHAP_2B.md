# Tahap 2B - Database Decision Readiness

**Tanggal pemeriksaan:** 9 Desember 2026  
**Status:** laporan kesiapan keputusan; bukan persetujuan skema, bukan spesifikasi final, dan bukan izin implementasi MySQL.

## 1. Database readiness assessment

Database belum siap untuk implementasi persistence. `DATABASE.md` berstatus draft, TD-16 masih Proposed, TD-17/26/27 masih TBD, dan tidak ditemukan `DATABASE_SPECIFICATION.md`. `schemaManifest.js` hanya mencatat entitas serta konvensi rancangan; belum ada skema DDL. `databaseClient.js` tidak membuka koneksi: operasi query, transaksi, dan migrasi selalu berhenti dengan error sampai gate dibuka dan tooling tersedia.

Pemeriksaan ini tidak menjalankan DDL atau migrasi dan tidak mengubah status keputusan. Status `DB_ENABLED` tetap default `false`; sekalipun nilainya dinyalakan, database client saat ini tetap tidak menjalankan persistence.

### Ketidaksesuaian readiness yang harus diselesaikan sebelum migrasi

- `getMigrationPlanStatus()` mengembalikan `migrationToolLocked: false`, sementara TD-17 belum diputuskan dan `databaseClient.js` menyatakan driver/migration tool belum dikonfigurasi. Nama/arti flag perlu diperjelas agar tidak terbaca sebagai kesiapan migrasi.
- `MIGRATION_BATCHES` mencatat `requiredGates` per batch, tetapi `assertMigrationAllowed()` hanya memeriksa TD-16 dan TD-17. Belum ada pemeriksaan otomatis terhadap seluruh gate batch sebelum eksekusi.
- Batch `0005_cr001_and_phase2_deferred` memasukkan `ratings`, tetapi gate batch hanya memuat TD-16, TD-17, dan CR001-TBD-01..11. `ratings` sendiri tercatat nonaktif MVP dan terkait TD-21. Daftar gate tersebut belum konsisten.
- `CORE_TABLES` menghitung `ratings` sebagai salah satu dari 12 entitas inti konseptual; `DEFERRED_TABLES` sekaligus menyatakan `ratings` nonaktif MVP. Migration plan menunda tabel itu ke batch 0005. Label “core” perlu dibedakan dari “boleh dibuat pada migrasi MVP”.
- `pendingDecisions` pada status migration hanya menampilkan TD-16 dan TD-17, bukan gate lain yang dicantumkan per batch seperti TD-21, TD-27, TD-36, TD-23, atau CR001-TBD. Status ringkas tersebut belum menggambarkan seluruh prasyarat.

Semua poin ini adalah isu dokumentasi dan kesiapan gate; tidak ada yang diperbaiki dengan mengubah status keputusan dalam laporan ini.

## 2. Matriks tabel dan status persetujuan

Status “inti” di bawah berarti entitas konseptual dari 12 tabel pada `Laporan Project.docx`, bukan persetujuan atas seluruh kolom atau DDL final. `DATABASE.md` sendiri masih draft dan beberapa atribut/lifecycle inti merujuk keputusan terbuka.

| Kelompok/status | Entitas | Kondisi persetujuan dan batasan |
|---|---|---|
| Inti konseptual; skema final belum disahkan | `users` | Identitas/password bergantung TD-08; role/provisioning bergantung TD-26. |
| Inti konseptual; skema final belum disahkan | `drivers` | Pemilihan kendaraan bergantung TD-36; lifecycle lokasi bergantung TD-37. |
| Inti konseptual; atribut tertentu Proposed/TBD | `vehicles` | `service_id`, status verifikasi, dan kendaraan aktif bergantung TD-36. |
| Inti konseptual; penyimpanan TBD | `driver_documents` | Referensi storage privat, akses, dan retensi bergantung TD-27; identitas dokumen sensitif perlu perlindungan sesuai rancangan. |
| Inti konseptual; parameter/release belum lengkap | `services` | Empat kode resmi adalah OJEK, MOBIL, FOOD, DELIVERY. Tarif Ojek/Mobil bergantung TD-11; kesiapan rilis FOOD/DELIVERY tetap CR001-TBD-10. |
| Entitas resmi CR-001; aturan TBD | `promos` | Promo termasuk scope produk. Eligibility, kuota, stacking, periode dan redemption belum diputuskan (CR001-TBD-07/08). |
| Inti konseptual; state dan harga belum final | `orders` | Formula tarif, matching, transisi status, pembatalan, dan beberapa atribut bergantung TD-11/12/13 serta TBD CR-001. |
| Inti konseptual; retensi TBD | `driver_locations` | Retensi/arsip dan privasi bergantung TD-28; lifecycle izin, offline/stale/replay bergantung TD-37. |
| Inti konseptual; mutasi pembayaran dibatasi | `payments` | Tunai dipertahankan untuk MVP; konfirmasi `PAID` bergantung TD-14. Non-tunai/payment-attempt Fase 2 bergantung TD-34. |
| Inti konseptual; nilai final diblokir | `driver_earnings` | Formula komisi/pendapatan bersih bergantung TD-15; KPI dan akses Manajer juga bergantung TD-23/29. |
| Inti historis tetapi nonaktif MVP | `ratings` | Tidak diaktifkan untuk MVP; tercatat terkait TD-21 dan Fase 2. Posisi di batch migrasi perlu diselaraskan dengan gate-nya. |
| Inti konseptual; scope pengajuan TBD | `complaints` | Penanganan Admin tercatat; cakupan pengajuan Pelanggan/Driver bergantung TD-21. |
| Proposed, menunggu TD-16 | `order_offers`, `order_status_history`, `audit_logs`, `otp_challenges`, `user_sessions`, `notifications`, `support_configs` | Tujuh tabel pendukung pada Technical Plan. Beberapa juga menunggu TD-08/09/12/13/18/22; `otp_challenges` dapat berada di MySQL atau Redis menurut keputusan TD-08. |
| Proposed CR-001; menunggu CR001-TBD dan TD-16 | `merchants`, `menu_items`, `food_orders`, `food_order_items`, `shipment_details`, `promo_redemptions` | Rancangan ada di bagian CR-001 `DATABASE.md`; relasi, field, lifecycle, dan layanan terkait belum disetujui penuh. |
| TBD / tidak masuk skema inti MVP saat ini | `activity_flags` | Menunggu TD-32 (sinyal dan cakupan review manual/otomatis). |
| Proposed opsional | `service_pricing_versions`, `manager_reports` | Bukan kebutuhan awal yang disetujui; `manager_reports` bergantung kebutuhan terukur dan TD-23. |
| TBD Fase 2 | `payment_attempts` | Bergantung keputusan gateway/non-tunai TD-34 dan kebutuhan retry provider. |

### CR001-TBD yang mempengaruhi persistence

Dokumen mencatat CR001-TBD-01 merchant/menu dan operating model; 02 tarif Makanan/Kirim; 03 kendaraan/matching Kirim; 04 batas barang; 05 komisi; 06 pembatalan/refund; 07 aturan/kuota/limit/periode Promo; 08 pembayaran layanan baru dan interaksi Promo; 09 integrasi pihak ketiga; 10 fase rilis; 11 state order/peran merchant. Enam tabel Proposed CR-001 tidak boleh dianggap disetujui hanya karena rancangan entitasnya sudah tertulis.

## 3. Kebutuhan database yang tercatat

Ringkasan berikut mengutip kebutuhan dari `DATABASE.md`; ini bukan DDL dan tidak menambahkan aturan bisnis.

### Entitas, relasi, dan key

- Rancangan memakai 12 entitas inti konseptual dan tujuh tabel pendukung Proposed, ditambah enam tabel Proposed CR-001.
- Relasi utama yang terdokumentasi: `users` ke `drivers` 1:0..1; `drivers` ke `vehicles` dan `driver_documents` 1:N; `users` ke `orders` 1:N; `services` ke `orders` 1:N; `orders` ke `payments` 1:1; `orders` ke `driver_earnings` 1:0..1; serta order ke offer/history/location/complaint sesuai kardinalitas yang dirinci dokumen.
- Untuk CR-001, rancangan memakai `orders` bersama dengan detail opsional `food_orders` atau `shipment_details`; `food_orders` ke `food_order_items`; `merchants` ke `menu_items`; dan ledger `promo_redemptions` yang mereferensikan promo, customer, serta order. Cardinality merchant/order dan stacking Promo tetap kondisional/TBD.
- Kandidat PK yang dicatat adalah `BIGINT UNSIGNED AUTO_INCREMENT`; `UUID` atau ID publik non-sekuensial masih pilihan TD-17. Karena itu belum ada keputusan tipe key final.
- FK yang didokumentasikan umumnya menjaga referensi dan mencegah penghapusan transaksi berantai. Namun pilihan `ON DELETE` tidak seragam pada rancangan: tabel transaksi/audit memakai RESTRICT, sedangkan beberapa relasi sesi/notifikasi menggunakan CASCADE atau SET NULL. Kebijakan retensi dan kebutuhan audit perlu diperiksa per entitas sebelum skema disahkan.

### Unique constraints dan indeks yang dirancang

Kandidat unique yang tercantum meliputi `users.no_hp` dan `users.email` (nullability menunggu TD-08), `drivers.user_id`, `vehicles.plat_nomor`, `services.kode_layanan`, `promos.kode_promo`, `(orders.customer_id, orders.idempotency_key)`, `(order_offers.order_id, driver_id)`, `payments.order_id`, `driver_earnings.order_id`, dan `ratings.order_id` (nonaktif MVP). CR-001 mengusulkan `food_orders.order_id`, `shipment_details.order_id`, serta `(promo_id, order_id)` pada redemption. Batas penggunaan promo per order tidak boleh dipaksakan dengan unique `order_id` karena stacking TBD.

Indeks utama yang tercatat mencakup identitas/role akun; verifikasi, ketersediaan dan kesegaran lokasi Driver; kendaraan per Driver/layanan/status; antrean dokumen; idempotency dan status/waktu order; offer per Driver/status/expiry; history per order/waktu; lokasi per Driver/waktu dan order/waktu; pembayaran per status/waktu; pendapatan per Driver/waktu; antrean keluhan; notifikasi per user/read/time; serta audit per target, aktor, dan aksi. Indeks CR-001 untuk merchant/menu/order/redemption masih Proposed. Semua daftar ini perlu divalidasi terhadap query aktual dan versi MySQL terpilih sebelum dibuat.

### Lifecycle, transaksi, audit, lokasi, dan dokumen privat

- Lifecycle yang dirancang mencakup akun `PENDING_OTP`/`ACTIVE`/`SUSPENDED`/`BLOCKED`/`DELETED`; verifikasi Driver dan dokumen; status order; status offer; serta pemisahan status order dari status pembayaran. Nilai transisi yang masih TBD harus tetap menjadi gate, bukan dianggap final hanya karena ditulis sebagai rancangan.
- Transaksi atomik yang diperlukan oleh rancangan: membuat order bersama pembayaran dan idempotency; klaim offer/order secara bersamaan dengan version check dan perubahan ketersediaan Driver; dan, bila aturan CR-001 disetujui, pencatatan/reservasi redemption Promo yang konsisten dengan order. Batas transaksi dan isolation level belum diputuskan melalui tooling DB.
- `audit_logs` dan `order_status_history` dirancang append-only secara akses aplikasi/database dan memerlukan kebijakan retensi/akses. `audit_logs` sendiri masih Proposed TD-16; rancangan hak akses database belum diuji karena belum ada database.
- `driver_locations` diperkirakan tumbuh cepat dengan frekuensi rancangan 3–5 detik per Driver aktif. Retensi, purge/arsip/partisi, presisi, serta akses data mentah menunggu TD-28 dan lifecycle lokasi TD-37.
- Dokumen KTP/SIM/STNK dirancang tidak disimpan sebagai blob MySQL atau URL publik. `driver_documents` menyimpan referensi privat `file_storage_key` dan metadata; storage provider, akses Admin berizin, mekanisme proxy/signed URL, masa berlaku akses, retensi dan penghapusan menunggu TD-27.

## 4. Matriks keputusan TD

Rekomendasi di bawah adalah masukan teknis untuk pemilik, bukan keputusan yang sudah disetujui.

| Keputusan | Kondisi saat ini | Pilihan yang perlu diputuskan | Rekomendasi teknis | Dampak jika belum diputuskan | Status persetujuan |
|---|---|---|---|---|---|
| **TD-16 — struktur database** | Tujuh tabel pendukung berstatus Proposed; `DATABASE.md` draft. | Setujui/tolak tiap tabel pendukung; field, key, FK, deletion policy, status, lifecycle, serta lokasi OTP MySQL atau Redis yang konsisten dengan TD-08. | Putuskan per tabel dan field dengan trace ke requirement; pisahkan persetujuan entitas konseptual dari persetujuan skema final. Pertahankan ratings nonaktif MVP dan tetapkan gate khususnya. | ERD, migrasi, dan batas data backend tidak dapat dikunci; skema berisiko berubah setelah data tersimpan. | **Proposed; belum disetujui.** |
| **TD-17 — MySQL/tooling** | MySQL sebagai RDBMS tercatat Confirmed pada TD-01; versi, driver/query builder, migration tool, dan DB test TBD. Dokumen mengusulkan MySQL 8.0/8.4, InnoDB, `utf8mb4`, `BIGINT UNSIGNED`, `DATETIME(3)` UTC, `DECIMAL`, dan `VARCHAR + CHECK`, tetapi semua detail tersebut belum final. | Versi MySQL yang dipatok; `mysql2` langsung vs Knex/Prisma/Sequelize (opsi yang disebut dokumen); tool migrasi dan strategi test DB. | Pilih satu jalur yang menyediakan parameterized query, transaksi eksplisit, locking/constraint yang dibutuhkan, test terhadap engine/version target, dan migrasi yang dapat diaudit. Verifikasi versi dan dukungan operasional sebelum pemilik mengunci target. | Sintaks/constraint, transaksi, test integrasi, operasi deployment, dan prosedur rollback tidak dapat difinalkan. | **TBD; belum disetujui.** |
| **TD-26 — role/provisioning** | Model `users.role` satu nilai (`customer`, `driver`, `admin`, `manager`) ada di rancangan; satu-role vs multi-role dan provisioning Admin/Manajer masih TBD. Pendaftaran publik kode saat ini dibatasi customer/driver. | Satu role per akun atau multi-role; proses pembuatan, verifikasi, penonaktifan, pemulihan, serta audit akun Admin/Manajer. | Jika pemilik memastikan akun terpisah per aplikasi dan tidak ada kebutuhan multi-role, satu role per akun paling sesuai dengan skema sederhana sekarang; akun istimewa harus melalui provisioning terkontrol, tidak melalui signup publik. Perubahan ini tetap perlu persetujuan. | Skema role, unique/relasi role, akses Admin/Manajer, dan lifecycle akun tidak dapat dikunci; risiko privilege escalation atau provisioning tanpa audit. | **TBD; belum disetujui.** |
| **TD-27 — private document storage** | Metadata privat `file_storage_key` dirancang, file tidak boleh berupa blob DB/public URL; provider, akses Admin, dan retensi TBD. Implementasi integrasi saat ini hanya stub `local_private`, belum persistence storage. | Private object storage atau private filesystem; akses melalui backend proxy atau signed URL singkat; enkripsi, key management, retention/deletion, dan audit akses. | Untuk deployment multi-instance, evaluasi private object storage dengan akses privat dan jalur unduh terotorisasi; filesystem lokal hanya untuk development atau deployment satu-node yang memiliki backup/akses terkelola. Setujui pola akses, enkripsi, retensi, dan audit sebelum unggah nyata. | Upload/verifikasi dokumen tidak dapat diaktifkan; risiko data publik, kehilangan file, akses berlebih, serta metadata DB menunjuk file yang tidak tersedia. | **TBD; belum disetujui.** |

## 5. Rekomendasi teknis dan risiko/dependency

1. Minta persetujuan TD-16/17/26/27 beserta keputusan terkait yang menjadi dependency tabel (khususnya TD-08/09, TD-11–15, TD-21/23, TD-28/29, TD-36/37, dan CR001-TBD-01..11). Jangan membuat DDL sebelum field/status/lifecycle yang relevan cukup final.
2. Sebelum implementasi migration runner, ubah rancangan kontrol agar batch-specific required gates benar-benar diverifikasi; dokumentasikan status tool secara tidak ambigu; dan pastikan batch ratings tunduk pada TD-21. Perubahan kode tersebut menunggu persetujuan tahap implementasi.
3. Pertahankan unique idempotency order, FK yang menjaga histori, transaksi atomik untuk klaim, serta indeks GPS/time dan order/status sebagai kandidat rancangan; validasi semuanya terhadap query dan volume aktual sebelum migration.
4. Tetapkan retensi `driver_locations`, dokumen, sesi, notifikasi, dan audit log bersama pemilik privasi/operasional. Jangan mengasumsikan partisi, masa simpan, atau penghapusan otomatis tanpa keputusan.
5. Kunci metode dan target private storage serta threat model sebelum mengaktifkan dokumen. Uji akses pemilik/Admin, expiry link/proxy, pencatatan audit, backup, restore, dan penghapusan.
6. Uji migration dan transaksi hanya pada database development/test dengan engine dan versi yang diputuskan; sediakan backup/restore dan prosedur rollback. Test suite backend saat ini belum menjadi bukti integrasi MySQL karena database client belum memiliki driver dan persistence.

## 6. Audit Git dan perubahan lokal

Working tree saat pemeriksaan sudah memiliki perubahan lokal yang belum di-commit. `git status --short` menunjukkan perubahan pada `BackEnd/package.json` dan lockfile, banyak perubahan dan file baru di `BackEnd/src/`, perubahan pada empat aplikasi FrontEnd, perubahan dokumentasi yang sudah ada termasuk `DATABASE.md`, `API_SPECIFICATION.md`, `TECHNICAL_PLAN.md` dan Design Freeze, serta direktori/berkas baru seperti `artifacts/`, `documentation/backups/`, blueprint/plan, dan laporan CR-001. Status memperlihatkan perubahan unstaged (` M`) dan item untracked (`??`); tidak ada reset, penghapusan, atau commit yang dilakukan pada pekerjaan ini.

`DATABASE_SPECIFICATION.md` tidak ditemukan. Berkas laporan ini ditambahkan sebagai dokumen baru dan tidak mengubah `DATABASE.md`, Design Freeze, FrontEnd, keputusan TD, ataupun konfigurasi persistence.

## 7. Keputusan yang perlu dimintakan kepada pemilik proyek

- TD-16: persetujuan atau penolakan per tabel pendukung dan struktur finalnya; termasuk keputusan lokasi OTP dan status ratings untuk migrasi.
- TD-17: versi MySQL, driver/query builder, migration tool, serta target dan strategi integration test DB.
- TD-26: satu role atau multi-role per akun; proses provisioning dan lifecycle akun Admin/Manajer.
- TD-27: provider private storage, metode akses, enkripsi/key management, masa simpan, dan audit akses dokumen.
- Dependency yang perlu ditutup atau dicatat eksplisit sebagai pengecualian sebelum tabel terkait dibuat: TD-08/09, TD-11/12/13, TD-14/15, TD-21/23, TD-28/29, TD-36/37, dan CR001-TBD-01..11.

**Status akhir:** readiness report selesai; persistence belum siap diaktifkan. Berhenti di tahap keputusan. Implementasi MySQL, DDL, dan migrasi menunggu persetujuan pemilik proyek.

## Addendum sinkronisasi requirement (9 Desember 2026)

Readiness dan proposal database ini mendahului Final Requirement Lock. Catatan “Tunai saja/non-tunai Fase 2”, rating `INACTIVE_MVP`, complaint intake belum diputus sebagai scope, serta chat/SOS/alamat belum masuk MVP adalah konflik dokumentasi yang superseded untuk scope produk. Status TD, Proposed/TBD/Gated schema, tooling, batch dan gate migrasi tetap tidak berubah. `ratings` pada batch 0005 tanpa gate TD-21 tetap temuan kontrol yang harus diselesaikan sebelum ada migration; addendum ini tidak mengubah batch tersebut.

Requirement final yang kini memerlukan pemetaan data konseptual meliputi payment attempts digital dengan timeout 5 menit/retry/fallback, promo untuk empat layanan, rating opsional, bukti Kirim foto/nama penerima, pesan/lokasi sharing, complaints/support/SOS, saved addresses/favorites, dan audit logs. Rincian entitas, ownership, akses dan retensi berada pada `DATABASE.md` §Addendum Pemetaan Konseptual Final Requirement Lock. Tidak ada kandidat entitas yang otomatis menjadi schema final atau tabel yang boleh dimigrasikan.
