# Phase 7C Database Decision Preparation

**Project:** OJEK ONLINE
**Tanggal:** 13 Desember 2026
**Cakupan:** persiapan keputusan database. Dokumen read-only, tanpa implementasi.
**Status dokumen:** **READY WITH OPEN DECISIONS**
**Batas:** dokumen ini tidak menyetujui schema, tidak memilih dependency, tidak mengaktifkan database, dan tidak membuka gate. Implementasi Phase 7C tetap **BLOCKED** sampai keputusan pemilik tercatat.

---

## 1. Ringkasan Eksekutif

Repository sudah memiliki dokumen kebutuhan, kontrak API, rancangan database kandidat, dan fondasi backend non-persisten yang fail-closed. Repository belum memiliki schema fisik, migration file, driver MySQL, ORM, query builder, migration tool, atau koneksi database yang aktif.

Fakta utama:

- `BackEnd/src/db` hanya berisi `schemaManifest.js`, `migrationPlan.js`, dan `databaseClient.js`. Tidak ada direktori `migrations`.
- `schemaManifest.js` mencatat 11 core tables, 7 proposed supporting tables, 6 proposed CR-001 tables, dan 5 deferred tables.
- `migrationPlan.js` mencatat 5 batch. Semua batch `executed: false`. `migrationToolConfigured`, `migrationExecutionAllowed`, dan `ddlExecutionAllowed` semuanya `false`.
- `databaseClient.js` tidak membuka koneksi. `query`, `withTransaction`, dan `runMigrations` selalu melempar `501`.
- `DB_CONVENTIONS` masih kandidat: `td16Status: 'PROPOSED'` dan `td17Status: 'TBD'`.
- `package.json` backend hanya memuat `cors`, `dotenv`, `express`, dan `helmet`. Tidak ada dependency database.
- Runtime `PAYMENT_METHODS` hanya berisi `CASH`, sementara scope produk final mencakup Tunai, QRIS, dan E-Wallet eksternal. Ini konflik implementasi terhadap keputusan produk, bukan izin menambah metode sekarang.
- OJEK Wallet internal tetap di luar MVP dan tidak dibuka kembali dalam dokumen ini.

Kesimpulan persiapan:

1. TD-16 dapat direkomendasikan secara teknis per kelompok tabel, tetapi belum boleh dianggap disetujui. Beberapa kelompok bergantung pada TD lain yang masih `TBD`.
2. TD-17 dapat direkomendasikan sebagai arah teknis, tetapi pilihan final driver, ORM, migration tool, dan testing wajib diputuskan pemilik teknis.
3. Policy konseptual identitas, OTP, password, dan sesi telah disetujui melalui Owner Decision Record Revision 9. Tipe uang, relasi lifecycle, retensi, dokumen privat, kendaraan, serta rating dan pengaduan tetap memerlukan keputusan eksplisit; detail teknis dan gate autentikasi juga tetap terbuka.
4. Tidak ada dasar untuk membuat DDL, migration, seed, backup, restore, atau koneksi MySQL pada tahap ini.

**Status:** READY WITH OPEN DECISIONS. Dokumen siap ditinjau pemilik. Implementasi belum boleh dimulai.

---

## 2. Kondisi Database Saat Ini

### 2.1 Dokumen yang dibaca penuh

Dokumen berikut ditemukan dan dibaca:

| Dokumen | Fungsi dalam analisis |
|---|---|
| `documentation/PHASE_7A_BACKEND_DATABASE_AUDIT_BLUEPRINT_REPORT.md` | Audit awal backend dan database, temuan readiness, roadmap. |
| `documentation/PHASE_7A_REVIEW_DECISION_RESOLUTION_REPORT.md` | Keputusan review, kelompok keputusan A-F, syarat 7C. |
| `documentation/PHASE_7B_BACKEND_FOUNDATION_REPORT.md` | Kondisi fondasi non-persisten setelah 7B. |
| `documentation/DATABASE.md` | Entity catalog, ERD, struktur tabel kandidat, index, lifecycle, seed, migration strategy, TBD. |
| `documentation/API_SPECIFICATION.md` | Envelope, auth, endpoint gated, daftar TBD, addendum payment dan CR-001. |
| `documentation/PRD_SistemTransportasiOnline.md` | Requirement, entitas minimum, status order, payment scope, delivery plan, keputusan D-01 sampai D-25. |
| `documentation/TECHNICAL_PLAN.md` | Arsitektur, rancangan database, state machine, register TD-01 sampai TD-37, CR-001. |
| `documentation/REQUIREMENT_TECHNICAL_RECONCILIATION.md` | Urutan otoritas requirement, konflik C-01 sampai C-13, keputusan terbuka. |
| `documentation/DESIGN_FREEZE_FINAL.md` | Empat aplikasi, payment methods, wallet internal di luar MVP, Manager read-only. |
| `documentation/MASTER_FEATURE_LIST_FINAL.md` | MF-01 sampai MF-25 sebagai baseline fitur. |
| `BackEnd/src/db/schemaManifest.js` | Manifest runtime tables dan konvensi kandidat. |
| `BackEnd/src/db/migrationPlan.js` | Batch, gate per batch, guard fail-closed. |
| `BackEnd/src/db/databaseClient.js` | Perilaku stub database. |
| `BackEnd/src/config/constants.js` | Kode layanan, status, gate Phase 0, payment methods runtime. |

Dokumen pendukung yang juga diperiksa: `PHASE_7B_DECISION_ALIGNMENT_NOTES.md`, `SYNTHETIC_DATA_POLICY_DRAFT.md`, `MANAGER_CSV_EXPORT_POLICY.md`, `FEATURE_TO_SCREEN_MATRIX_FINAL.md`, `IMPLEMENTATION_READINESS_AUDIT.md`.

### 2.2 Dokumen yang tidak ditemukan

| Dokumen | Status | Konsekuensi |
|---|---|---|
| `documentation/DATABASE_SPECIFICATION.md` | Tidak ditemukan | Tidak ada spesifikasi DDL final yang dapat dianggap sumber resmi. |
| `PRD.md` | Tidak ditemukan | Rujukan lama ke `PRD.md` tidak dapat diverifikasi. Dokumen kanonis yang tersedia adalah `PRD_SistemTransportasiOnline.md`. |

Tidak ada isi yang dikarang untuk dua dokumen yang tidak ditemukan tersebut.

### 2.3 Struktur repository yang terverifikasi

| Lokasi | Isi terverifikasi |
|---|---|
| `BackEnd/src/db/` | `schemaManifest.js`, `migrationPlan.js`, `databaseClient.js`. Tidak ada `migrations/`. |
| `BackEnd/package.json` | Dependency runtime: `cors`, `dotenv`, `express`, `helmet`. Tidak ada driver atau ORM. |
| `BackEnd/src/config/constants.js` | `SERVICE_CODES` berisi OJEK, MOBIL, FOOD, DELIVERY. `PAYMENT_METHODS` hanya `CASH`. |
| `documentation/` | Dokumen requirement, kontrak, laporan fase, kebijakan, dan rancangan database tersedia. |

### 2.4 Fakta runtime database

- `createDatabaseClient()` mengembalikan client dengan `active: false`.
- Setiap operasi database melempar `501` dengan gate `TD-16` dan `TD-17`.
- `getMigrationPlanStatus()` melaporkan `migrationToolConfigured: false`, `migrationExecutionAllowed: false`, dan `ddlExecutionAllowed: false`.
- Tidak ada file `.env` yang dibuat atau diubah pada fase ini.
- Readiness memang fail-closed dan mengembalikan `503` selama database dan integrasi nonaktif.

### 2.5 Konvensi kandidat yang tercatat

| Aspek | Nilai kandidat | Status |
|---|---|---|
| RDBMS | MySQL 8.0 atau 8.4 | Rekomendasi, belum final. |
| Engine | InnoDB | Rekomendasi. |
| Charset | `utf8mb4` dengan `utf8mb4_unicode_ci` | Rekomendasi. |
| Timestamp | `DATETIME(3)` UTC | Rekomendasi. |
| Primary key | `BIGINT UNSIGNED AUTO_INCREMENT` | Kandidat. |
| Uang | `DECIMAL(12,2)` | Kandidat. |
| Koordinat | `DECIMAL(10,7)` | Kandidat. |
| Status | `VARCHAR(32)` dengan `CHECK` | Kandidat. |
| TD-16 | `PROPOSED` | Belum disetujui. |
| TD-17 | `TBD` | Belum diputuskan. |

---

## 3. Analisis TD-16 per Kelompok Tabel

### 3.0 Cara membaca analisis

Setiap kelompok memakai urutan yang sama:

- **Fakta dokumentasi:** apa yang tertulis di sumber.
- **Kondisi repository:** apa yang benar-benar ada di manifest dan batch.
- **Analisis teknis:** implikasi desain.
- **Rekomendasi:** usulan teknis, bukan persetujuan.
- **Keputusan pemilik:** hal yang harus disahkan.

TD-16 tetap `PROPOSED`. Rekomendasi di bawah tidak mengubah status tersebut.

### 3.1 Identitas dan akses

**Entitas:** `users`, `otp_challenges`, `user_sessions`.

**Keputusan konseptual Owner (Revision 9).** Nomor HP dan email wajib secara konseptual saat registrasi; registrasi selesai setelah salah satu identitas berhasil diverifikasi dan login menggunakan identitas yang telah diverifikasi. Argon2id adalah pilihan algoritma password konseptual. Keputusan tersebut tidak menetapkan nullability fisik, constraint, storage, konfigurasi Argon2id, atau desain tabel.

**Kondisi repository/source.** Ketiganya tercantum dalam manifest/batch `0001`. `requiredGates` batch saat ini hanya mencatat `TD-16` dan `TD-17`; TD-08/09 tidak tercantum sebagai gate source pada batch. Fakta ini tidak menutup gate domain TD-08/09 atau mengizinkan penggunaan runtime.

**Rekomendasi teknis (belum disetujui sebagai schema).** Primary key `BIGINT UNSIGNED`, unique identity fields, relasi, nullability, constraint, expiry/attempt columns, session storage, dan perilaku delete merupakan kandidat analisis saja. Rekomendasi `otp_challenges.user_id` nullable untuk pra-registrasi atau opsi cascade tidak menjadi ketentuan DDL.

Kandidat kunci dan constraint:

| Objek | Kandidat |
|---|---|
| PK | `users.id`, `otp_challenges.id`, `user_sessions.id` |
| FK | `otp_challenges.user_id -> users.id`, `user_sessions.user_id -> users.id` |
| Unique | `users.no_hp`, `users.email`, `user_sessions.refresh_token_hash` |
| Index | `users(role, status_akun)`, `otp_challenges(identity_value, purpose, created_at)`, `user_sessions(user_id, revoked_at, expires_at)` |
| Nullable | Belum diputuskan; kandidat nullability di atas bukan schema yang disetujui |
| Non-null | `users.role`, `users.status_akun`, `user_sessions.expires_at` |

**Dependency yang masih terbuka.** TD-08/09 tetap implementation/domain gates; TD-16 diperlukan untuk persetujuan struktur schema, TD-17 untuk teknologi database dan migration, TD-19 untuk retensi OTP/sesi dan kategori terkait, TD-18 untuk provider notifikasi bila relevan, serta TD-29 dan TD-10/26 untuk akses dan role/provisioning sesuai cakupan. Detail keamanan produksi, provider/kredensial, storage, kebijakan teknis dan recovery tetap OPEN/TBD.

**Status gate dan batas implementasi.** Gate source/migration batch `0001` saat ini tetap TD-16/TD-17. Jangan mengubah `requiredGates` berdasarkan rekomendasi dokumen ini. TD-08/09 tetap BLOCKED untuk implementasi meskipun policy konseptual telah disetujui. Nullability, constraint, storage, struktur tabel, DDL dan migration belum disetujui; Phase 7C tetap BLOCKED.

### 3.2 Customer

**Entitas:** `users` dengan role `customer`. Tidak ada tabel customer terpisah pada rancangan inti.

**Fakta dokumentasi.** PRD menetapkan profil Pelanggan, alamat tersimpan, dan favorit sebagai kebutuhan final. `DATABASE.md` belum menetapkan tabel `saved_addresses` atau `favorites`; addendum hanya menyebut kandidat konseptual.

**Kondisi repository.** Tidak ada tabel customer khusus, `saved_addresses`, atau `favorites` di manifest maupun batch.

**Analisis teknis.** Menyatukan customer pada `users` sudah cukup untuk MVP awal. Alamat tersimpan dan favorit memerlukan entitas sendiri agar tidak menambah kolom JSON yang sulit divalidasi. Relasi yang disarankan: `users 1:N saved_addresses`, dengan ownership ketat. Menambah tabel ini sebelum keputusan field dan batas jumlah akan menciptakan schema yang rapuh.

**Rekomendasi.** Pertahankan `users` sebagai identitas customer. Tunda `saved_addresses` dan `favorites` dari batch MVP sampai TD-16 dan keputusan field selesai. Jika nanti disetujui, gunakan FK `user_id` dengan `ON DELETE RESTRICT` dan soft delete, bukan cascade.

**Keputusan pemilik.** Apakah alamat tersimpan dan favorit masuk batch MVP atau fase berikutnya. Ini belum dapat direkomendasikan sebagai final.

### 3.3 Driver dan kendaraan

**Entitas:** `drivers`, `vehicles`, `driver_documents`.

**Fakta dokumentasi.** `drivers` berelasi 1:1 dengan `users` ber-role driver. `vehicles` 1:N dari `drivers`. `driver_documents` 1:N dari `drivers`, dengan nomor dokumen terenkripsi dan file storage privat. `drivers.active_vehicle_id`, `vehicles.service_id`, dan `vehicles.verification_status` masih `Proposed/TBD` karena TD-36. Dokumen juga memakai `ON DELETE RESTRICT` untuk `drivers` dan `vehicles`, serta `SET NULL` untuk `active_vehicle_id`.

**Kondisi repository.** Ketiganya ada di `CORE_TABLES` dan batch `0002`. Gate batch `0002` sudah mencakup `TD-16`, `TD-17`, `TD-27`, dan `TD-36`. `TD-37` belum tercantum padahal `last_location_updated_at` dipakai untuk freshness.

**Analisis teknis.** Ada risiko circular reference antara `drivers.active_vehicle_id` dan `vehicles.driver_id`. MySQL mengizinkan ini dengan FK nullable, tetapi urutan pembuatan tabel dan penambahan constraint harus diatur. Alternatif yang lebih sederhana adalah kolom `is_active` di `vehicles` dengan partial unique constraint, tetapi MySQL tidak mendukung partial unique index secara langsung. Opsi lain adalah tabel relasi `driver_active_vehicles` dengan unique `driver_id`. Pilihan ini harus mengikuti TD-36.

Kandidat constraint:

| Objek | Kandidat |
|---|---|
| Unique | `drivers.user_id`, `vehicles.plat_nomor` |
| FK | `drivers.user_id -> users.id`, `vehicles.driver_id -> drivers.id`, `driver_documents.driver_id -> drivers.id`, `drivers.active_vehicle_id -> vehicles.id` |
| Index | `drivers(status_verifikasi, status_ketersediaan, last_location_updated_at)`, `vehicles(driver_id, service_id, verification_status)`, `driver_documents(driver_id, jenis_dokumen, status_verifikasi)` |
| Delete | `RESTRICT` untuk histori; `SET NULL` hanya untuk referensi opsional. |

**Rekomendasi.** Setujui `drivers` dan `driver_documents` dengan penyesuaian TD-36 dan TD-37. Tunda finalisasi `vehicles` sampai model kendaraan aktif disahkan. Jangan memakai `ON DELETE CASCADE` dari `drivers` ke `vehicles` atau dokumen, karena histori dan audit dapat hilang.

**Keputusan pemilik.** TD-36 untuk model kendaraan aktif, verifikasi per kendaraan, dan kecocokan service. TD-27 untuk storage dokumen. TD-37 untuk lifecycle lokasi.

### 3.4 Layanan dan harga

**Entitas:** `services`, kandidat `service_pricing_versions`.

**Fakta dokumentasi.** `services` menyimpan empat kode resmi OJEK, MOBIL, FOOD, DELIVERY. Kolom tarif masih menunggu TD-11. `service_pricing_versions` hanya `Proposed/Opsional` dan bergantung pada TD-11.

**Kondisi repository.** `services` ada di `CORE_TABLES` dan batch `0001`. `service_pricing_versions` ada di `DEFERRED_TABLES` dengan gate `TD-11`, bukan di batch.

**Analisis teknis.** Menyimpan tarif langsung di `services` membuat histori perubahan tarif hilang. Snapshot harga pada `orders.pricing_snapshot_json` dapat menutupi kebutuhan histori transaksi, tetapi tidak cukup untuk audit perubahan tarif. Tabel versi tarif berguna jika Admin dapat mengubah tarif dan laporan harus mereproduksi harga saat order dibuat.

**Rekomendasi.** Setujui `services` dengan empat kode resmi. Jangan mengisi tarif final sebelum TD-11. Tunda `service_pricing_versions` sampai terbukti dibutuhkan atau sampai audit tarif menjadi requirement. Jika disetujui, gunakan `service_id`, `effective_from`, `effective_to`, dan status publikasi, dengan unique yang mencegah periode tumpang tindih.

**Keputusan pemilik.** TD-11 untuk formula dan komponen tarif. Keputusan terpisah apakah histori tarif memerlukan tabel versi.

### 3.5 Order dan matching

**Entitas:** `orders`, `order_offers`, `order_status_history`.

**Fakta dokumentasi.** `orders` adalah transaksi utama. `order_offers` mencatat penawaran per driver dan mencegah tawaran ganda. `order_status_history` mencatat transisi status. Unique `(customer_id, idempotency_key)` mencegah order ganda. State machine masih `Proposed` dan bergantung pada TD-12 dan TD-13.

**Kondisi repository.** `orders` ada di `CORE_TABLES` dan batch `0001`. `order_offers` dan `order_status_history` ada di `PROPOSED_SUPPORTING_TABLES`; `order_status_history` masuk batch `0001` dan `order_offers` masuk batch `0002`. Gate batch belum memuat `TD-12` dan `TD-13`.

**Analisis teknis.** `order_offers` dibutuhkan untuk matching atomik. Tanpa tabel ini, klaim driver bersamaan sulit dicegah hanya dengan `orders.driver_id`. Unique `(order_id, driver_id)` perlu mempertimbangkan re-offer. `order_status_history` harus append-only dan tidak boleh dihapus aplikasi. `orders.status_pesanan` memuat `DRIVER_ARRIVED` di dokumen, tetapi runtime `ORDER_STATUSES` tidak memuatnya karena masih gated.

Kandidat constraint:

| Objek | Kandidat |
|---|---|
| PK | `BIGINT UNSIGNED` untuk ketiga tabel. |
| FK | `orders.customer_id -> users.id`, `orders.driver_id -> drivers.id` (nullable), `orders.vehicle_id -> vehicles.id` (nullable), `orders.service_id -> services.id`, `orders.promo_id -> promos.id` (nullable), `order_offers.order_id -> orders.id`, `order_status_history.order_id -> orders.id` |
| Unique | `orders(customer_id, idempotency_key)`, `order_offers(order_id, driver_id)`, `order_status_history(order_id, created_at)` bukan unique, cukup index. |
| Index | `orders(status_pesanan, waktu_pesan)`, `orders(customer_id, waktu_pesan)`, `orders(driver_id, waktu_pesan)`, `order_offers(status_penawaran, expires_at)` |
| Delete | `RESTRICT` untuk semua histori order. |

**Rekomendasi.** Setujui `orders` dan `order_status_history` sebagai fondasi. Setujui `order_offers` setelah TD-12 menetapkan aturan penawaran, timeout, dan re-offer. Tambahkan `TD-12` dan `TD-13` sebagai gate batch `0002` sebelum eksekusi. Jangan memasukkan `DRIVER_ARRIVED` ke runtime enum sampai TD-13 atau D-23 disetujui.

**Keputusan pemilik.** TD-12 untuk matching dan timeout. TD-13 untuk state machine, pembatalan, dan `DRIVER_ARRIVED`.

### 3.6 Payment

**Entitas:** `payments`, kandidat `payment_attempts`.

**Fakta dokumentasi.** `payments` berelasi 1:1 dengan `orders` melalui `order_id UNIQUE`. Metode final adalah Tunai, QRIS, dan E-Wallet eksternal setelah layanan selesai. Status pembayaran terpisah dari status order. `payment_attempts` adalah kandidat untuk timeout lima menit, retry, dan fallback Tunai. Provider, webhook, signature, settlement, dan idempotensi belum disetujui.

**Kondisi repository.** `payments` ada di `CORE_TABLES` dan batch `0001`. `payment_attempts` ada di `DEFERRED_TABLES` dengan gate `TD-34`, tidak di batch. Runtime `PAYMENT_METHODS` hanya `CASH`.

**Analisis teknis.** `payments` 1:1 cukup untuk satu catatan pembayaran efektif per order. Namun QRIS dan E-Wallet memerlukan banyak attempt. Karena itu `payment_attempts` harus 1:N ke `payments` atau ke `orders`, bukan menggantikan `payments`. Unique `payments.order_id` tetap dipertahankan sebagai satu record finansial utama. Nominal tidak boleh berasal dari klien.

Kandidat constraint:

| Objek | Kandidat |
|---|---|
| PK/FK | `payments.id`, `payments.order_id -> orders.id` unik. |
| Unique | `payments.order_id`. |
| Index | `payments(status_pembayaran, waktu_bayar)`, `payment_attempts(order_id, status, expires_at)`, `payment_attempts(idempotency_key)` unik. |
| Nullable | `payments.confirmed_by`, `waktu_bayar`, `id_transaksi_gateway`. |
| Non-null | `payments.jumlah`, `status_pembayaran`, `created_at`. |

**Rekomendasi.** Setujui `payments` sebagai record pembayaran per order. Tunda `payment_attempts` sampai TD-17, TD-34, dan CR001-TBD-08/09 selesai. Jangan memperluas `PAYMENT_METHODS` runtime hanya karena scope produk sudah final; integrasi tetap gated. Jangan menyamakan `COMPLETED` dengan `PAID`.

**Keputusan pemilik.** TD-14 untuk konfirmasi Tunai. TD-34 untuk metode digital dan revisi register. CR001-TBD-08/09 untuk provider, attempt, retry, dan webhook.

### 3.7 Konfirmasi Tunai

**Entitas:** `payments` dengan `confirmed_by`, `waktu_bayar`, dan `status_pembayaran`.

**Fakta dokumentasi.** Tunai adalah metode aktif MVP, tetapi aktor, waktu, bukti, dan sengketa konfirmasi masih `TBD` pada TD-14. Endpoint `cash-confirm` harus mengembalikan `501` sampai TD-14 disetujui. `COMPLETED` tidak otomatis `PAID`.

**Kondisi repository.** `confirmed_by` dan `waktu_bayar` ada di rancangan, tetapi tidak ada tabel event konfirmasi atau bukti. Batch `0001` memasukkan `payments` tanpa gate TD-14.

**Analisis teknis.** Jika konfirmasi hanya mengubah kolom di `payments`, jejak siapa mengonfirmasi dan kapan dapat hilang saat koreksi. `audit_logs` dapat menutupi sebagian, tetapi bukti dan sengketa mungkin memerlukan entitas sendiri. Idempotensi konfirmasi juga harus dijaga.

**Rekomendasi.** Jangan menambahkan kolom atau tabel konfirmasi sebelum TD-14. Jika TD-14 disetujui, pertimbangkan record konfirmasi append-only dengan referensi payment, aktor, waktu, metode bukti, dan status. `payments.status_pembayaran` tetap sumber status efektif.

**Keputusan pemilik.** TD-14 secara penuh. Ini release gate yang tidak dapat digantikan rekomendasi teknis.

### 3.8 Komisi dan pendapatan driver

**Entitas:** `driver_earnings`.

**Fakta dokumentasi.** `driver_earnings` maksimum satu baris per order melalui `order_id UNIQUE`. Nilai `tarif_bruto`, `komisi_perusahaan`, dan `pendapatan_driver` tidak boleh diisi final sebelum TD-15. Status awal `PENDING_RULE`.

**Kondisi repository.** Ada di `CORE_TABLES` dan batch `0002`. Gate batch tidak memuat TD-15, sehingga record dapat dibuat tanpa formula final.

**Analisis teknis.** Membuat baris `driver_earnings` dengan nilai `NULL` dan status `PENDING_RULE` masih dapat diterima sebagai placeholder. Namun batch tidak boleh mengisi angka atau menjalankan perhitungan. Unique `order_id` sudah tepat. Pembulatan harus mengikuti kebijakan yang sama dengan tipe uang.

**Rekomendasi.** Setujui struktur tabel, tetapi wajibkan `status_pendapatan = 'PENDING_RULE'` dan nilai `NULL` sampai TD-15. Tambahkan TD-15 sebagai gate untuk pengisian nilai. Jangan membuat perhitungan di application layer sebelum formula disahkan.

**Keputusan pemilik.** TD-15 untuk formula komisi, pembulatan, waktu pengakuan, dan perlakuan pembatalan.

### 3.9 Merchant dan menu

**Entitas:** `merchants`, `menu_items`.

**Fakta dokumentasi.** Makanan adalah layanan resmi. Model merchant, onboarding, penanggung jawab, dan operasi menu masih `CR001-TBD-01`. Harga menu berasal dari backend. Tidak ada portal merchant terpisah.

**Kondisi repository.** Keduanya ada di `PROPOSED_CR001_TABLES` dan batch `0005`. Batch `0005` memerlukan seluruh `CR001-TBD-01..11`.

**Analisis teknis.** `merchants 1:N menu_items` adalah model minimum. Status operasional merchant, ownership, dan availability menu belum ditetapkan. Snapshot nama dan harga pada item pesanan wajib agar histori tidak berubah saat menu diedit. Delete harus soft delete atau nonaktif, bukan cascade ke order historis.

**Rekomendasi.** Setujui entitas konseptual, tetapi jangan menetapkan kolom final sebelum CR001-TBD-01. Minimal kandidat: `merchants(id, name, status, created_at, updated_at)` dan `menu_items(id, merchant_id, name, description, price, availability, created_at, updated_at)`. Tambahkan `UNIQUE(merchant_id, name)` hanya jika aturan menu mengizinkan.

**Keputusan pemilik.** CR001-TBD-01 untuk lifecycle merchant dan operasi menu. CR001-TBD-02 untuk harga.

### 3.10 Delivery

**Entitas:** `shipment_details`, private shipment media.

**Fakta dokumentasi.** Kirim adalah layanan resmi. Detail kiriman memakai `orders` bersama. `shipment_details` 1:0..1 ke `orders`. Jenis barang, dimensi, berat, nilai, foto, nama penerima, dan retensi masih TBD. Bukti foto dan nama penerima adalah requirement final.

**Kondisi repository.** `shipment_details` ada di `PROPOSED_CR001_TABLES` dan batch `0005`. Belum ada entitas media privat di manifest.

**Analisis teknis.** `package_attributes_json` fleksibel, tetapi validasi dan query menjadi sulit. Sebaiknya field inti yang sudah pasti dipisahkan dan atribut tambahan disimpan sebagai JSON tervalidasi. Bukti pengiriman harus berupa object key privat, bukan URL publik.

**Rekomendasi.** Setujui `shipment_details` secara konseptual dengan `order_id UNIQUE`, `package_description`, `package_attributes_json`, dan referensi media privat. Tunda detail barang dan bukti sampai CR001-TBD-04/06/11 serta TD-27/28. Jangan menetapkan enum atau batas angka sekarang.

**Keputusan pemilik.** CR001-TBD-03/04/06/11 dan TD-27/28.

### 3.11 Promo

**Entitas:** `promos`, `promo_redemptions`.

**Fakta dokumentasi.** Promo adalah scope resmi untuk empat layanan. `promos` sudah ada di rancangan inti. `promo_redemptions` adalah ledger kandidat dengan `UNIQUE(promo_id, order_id)` dan tanpa `UNIQUE(order_id)` karena stacking TBD. Aturan eligibility, kuota, stacking, reversal, dan fase masih `CR001-TBD-07/10`.

**Kondisi repository.** `promos` ada di `CORE_TABLES` dan batch `0001`. `promo_redemptions` ada di `PROPOSED_CR001_TABLES` dan batch `0005`. `DATABASE.md` masih menulis `promos` tidak aktif pada Fase 1 dan `status_aktif` wajib `FALSE` di MVP.

**Analisis teknis.** Ada konflik dokumentasi. Scope produk Promo sudah final, tetapi rancangan database masih memperlakukannya sebagai nonaktif. Batch `0001` memasukkan `promos` tanpa gate CR001-TBD. Ini dapat menciptakan tabel yang tidak dapat dipakai secara operasional, atau sebaliknya dianggap aktif sebelum aturan siap.

**Rekomendasi.** Pertahankan `promos` sebagai entitas resmi, tetapi jangan mengaktifkan publikasi atau redemption sebelum CR001-TBD-07/10. Perbaiki kontradiksi status aktif secara eksplisit di dokumen setelah keputusan. Jangan memasukkan `promo_redemptions` ke batch MVP sebelum aturan ledger dan stacking disahkan.

**Keputusan pemilik.** CR001-TBD-07/08/10, ditambah keputusan apakah `promos` boleh berada di batch `0001` dengan status nonaktif atau harus menunggu batch terpisah.

### 3.12 Notifikasi

**Entitas:** `notifications`.

**Fakta dokumentasi.** Notifikasi in-app disimpan di `notifications`. Kanal push dan SMS bergantung pada TD-18. Payload dilarang memuat kredensial, OTP, atau PII berlebih. Device token hanya diperlukan jika push provider disahkan.

**Kondisi repository.** Ada di `PROPOSED_SUPPORTING_TABLES` dan batch `0001`. Gate batch tidak memuat TD-18.

**Analisis teknis.** Tabel in-app dapat dibuat tanpa provider eksternal. `channel` sebaiknya dibatasi pada `IN_APP` sampai TD-18. `payload_json` harus disanitasi. Retensi notifikasi belum ditetapkan.

**Rekomendasi.** Setujui `notifications` untuk in-app. Batasi `channel` pada `IN_APP` di MVP. Tunda `device_tokens` dan push. Tambahkan TD-18 sebagai gate jika kanal eksternal diaktifkan.

**Keputusan pemilik.** TD-18 untuk kanal dan provider. TD-19 untuk retensi.

### 3.13 Audit log

**Entitas:** `audit_logs`.

**Fakta dokumentasi.** Audit log adalah requirement. Tabel harus append-only. Akun aplikasi hanya boleh `SELECT` dan `INSERT`, tanpa `UPDATE` atau `DELETE`. Retensi dan redaksi masih TBD.

**Kondisi repository.** Ada di `PROPOSED_SUPPORTING_TABLES` dan batch `0001`. Belum ada implementasi persistence atau grant database.

**Analisis teknis.** `target_id BIGINT` membatasi audit untuk entitas dengan PK numerik. `old_values_json` dan `new_values_json` harus disanitasi. Tanpa grant database yang ketat, append-only hanya menjadi kesepakatan aplikasi. Retensi dan legal hold belum ditetapkan.

**Rekomendasi.** Setujui `audit_logs` sebagai tabel append-only. Wajibkan grant minimal dan larangan update/delete untuk akun aplikasi. Jangan menyimpan password, token, OTP, atau nomor dokumen mentah. Tunda partisi dan retensi sampai TD-19.

**Keputusan pemilik.** TD-16 untuk struktur, TD-19 untuk retensi, TD-29 untuk akses baca.

### 3.14 Rating dan pengaduan (TD-21)

**Entitas:** `ratings`, `complaints`.

**Fakta dokumentasi.** Rating dua arah bersifat opsional dan tidak boleh menjadi syarat penyelesaian order. Model lama satu rating per order sudah superseded. `complaints` menerima pelapor customer atau driver, dengan tindak lanjut Admin. Detail acceptance, permission, dan schema masih TD-21.

**Kondisi repository.** `ratings` berada di `DEFERRED_TABLES` dengan status `INACTIVE_MVP` dan gate `TD-21`, tidak berada di `CORE_TABLES`, dan tidak ada di batch mana pun. `complaints` berada di `CORE_TABLES` dan batch `0003` dengan gate `TD-21`.

**Analisis teknis.** Rating dua arah memerlukan `order_id`, `rater_id`, `ratee_id`, `rater_role`, `score`, dan komentar opsional, dengan unique per pasangan arah. Model satu `order_id UNIQUE` tidak cukup. Pengaduan memerlukan intake customer dan driver, status, handler, resolusi, dan audit. Keduanya harus dipisahkan dari Bantuan.

**Rekomendasi.** Pertahankan `ratings` deferred dan jangan buat DDL sampai TD-21 selesai. Setujui `complaints` secara struktural, tetapi gate intake dan permission tetap TD-21. Jangan menjadikan rating syarat `COMPLETED`.

**Keputusan pemilik.** TD-21 untuk model rating dua arah, acceptance pengaduan, permission, dan retensi. Ini masih terbuka.

### 3.15 Ringkasan TD-16

| Kelompok | Entitas | Rekomendasi teknis | Gate utama | Batch kandidat |
|---|---|---|---|---|
| Identitas | users, otp_challenges, user_sessions | Policy konseptual TD-08/09 Owner-approved Revision 9; schema dan runtime tetap gated | TD-08, TD-09, TD-16, TD-17 serta dependency sesuai cakupan | 0001 |
| Customer | users | Pertahankan, tunda alamat tersimpan | TD-16 | 0001 |
| Driver | drivers, vehicles, driver_documents | Setujui driver dan dokumen, tunda model kendaraan | TD-27, TD-36, TD-37 | 0002 |
| Layanan | services, service_pricing_versions | Setujui services, tunda versi tarif | TD-11 | 0001 |
| Order | orders, order_offers, order_status_history | Setujui orders dan history, tunda offers | TD-12, TD-13 | 0001, 0002 |
| Payment | payments, payment_attempts | Setujui payments, tunda attempts | TD-14, TD-34 | 0001 |
| Tunai | payments | Tunda sampai TD-14 | TD-14 | 0001 |
| Komisi | driver_earnings | Setujui struktur, isi NULL | TD-15 | 0002 |
| Merchant | merchants, menu_items | Konseptual, detail TBD | CR001-TBD-01/02 | 0005 |
| Delivery | shipment_details | Konseptual, detail TBD | CR001-TBD-03/04/06/11 | 0005 |
| Promo | promos, promo_redemptions | Pertahankan scope, gate aturan | CR001-TBD-07/08/10 | 0001, 0005 |
| Notifikasi | notifications | Setujui in-app | TD-18 | 0001 |
| Audit | audit_logs | Setujui append-only | TD-19, TD-29 | 0001 |
| Rating dan pengaduan | ratings, complaints | Ratings deferred, complaints gated | TD-21 | 0003 |

---

## 4. Analisis TD-17

TD-17 mencakup MySQL driver, ORM atau query builder bila diperlukan, migration tool, versioning, rollback, migration testing, dan isolated database testing. Semua pilihan di bawah adalah rekomendasi. Tidak ada dependency yang dipasang dan `package.json` tidak diubah.

### 4.1 MySQL driver

| Aspek | Penilaian |
|---|---|
| Opsi | `mysql2`, `mysql` lama, atau driver bawaan ORM. |
| Pros `mysql2` | Promise API, prepared statement, connection pool, dukungan MySQL 8, mature, ringan. |
| Cons `mysql2` | Tetap perlu repository layer dan validasi manual. |
| Dampak Express 5/ESM | Kompatibel dengan ESM melalui import. Tidak menambah runtime HTTP. |
| Kompleksitas perawatan | Rendah sampai sedang. |
| Risiko keamanan | Rendah jika prepared statement dipakai konsisten dan kredensial tidak masuk kode. |
| Kesesuaian | Tinggi untuk modular monolith Express 5. |
| Rekomendasi | `mysql2` dengan promise API, bukan `mysql` lama. |
| Alasan | Kontrol SQL eksplisit, footprint kecil, dan cocok dengan gaya backend saat ini. |

**Keputusan pemilik.** Setujui driver sebelum dependency ditambahkan. Status TD-17 tetap TBD sampai keputusan tercatat.

### 4.2 ORM atau query builder

| Aspek | Penilaian |
|---|---|
| Opsi | Raw SQL dengan `mysql2`, Knex query builder, Prisma, Sequelize, Drizzle. |
| Pros raw SQL | Transparan, mudah diaudit, tidak ada magic, cocok untuk DDL yang sensitif. |
| Cons raw SQL | Repository dan mapping manual, lebih banyak boilerplate. |
| Pros Knex | Query builder matang, migration runner terintegrasi, mendukung MySQL. |
| Cons Knex | Masih CommonJS, perlu penyesuaian ESM, abstraksi dapat menyembunyikan query. |
| Pros Prisma | Type safety dan tooling kuat. |
| Cons Prisma | Engine binary, generate step, berat untuk backend minimal, DDL dikelola terpisah. |
| Dampak Express 5/ESM | Raw `mysql2` paling sederhana. Knex dapat diimpor. Prisma menambah build dan runtime. |
| Kompleksitas perawatan | Raw SQL rendah, Knex sedang, Prisma tinggi untuk tim kecil. |
| Risiko keamanan | Raw SQL aman bila prepared statement wajib. ORM tidak otomatis aman. |
| Kesesuaian | Raw SQL dengan repository tipis paling sesuai untuk MVP yang masih banyak gate. |
| Rekomendasi | Gunakan `mysql2` dengan repository layer tipis. Tunda ORM penuh sampai domain stabil. |
| Alasan | Schema masih berubah dan keputusan masih terbuka. ORM penuh akan mengunci model terlalu dini. |

**Keputusan pemilik.** Pilihan ORM atau query builder adalah keputusan teknis pemilik. Rekomendasi ini bukan persetujuan.

### 4.3 Migration tool

| Aspek | Penilaian |
|---|---|
| Opsi | Knex migrations, Umzug, dbmate, Flyway, Liquibase, Prisma Migrate. |
| Pros Knex/Umzug | Ringan, dapat memakai file SQL, cocok dengan Node ESM. |
| Cons Knex/Umzug | Perlu konvensi timestamp, checksum, dan guard sendiri. |
| Pros dbmate | Sederhana, file SQL, tracking table, cocok untuk MySQL. |
| Cons dbmate | Binary eksternal, perlu instalasi dan dokumentasi operasional. |
| Pros Flyway/Liquibase | Fitur enterprise, audit, dan rollback. |
| Cons Flyway/Liquibase | Berat, JVM, overhead untuk proyek kecil. |
| Dampak Express 5/ESM | Tool Node lebih mudah diintegrasikan ke script `npm`. Tool eksternal dipanggil dari CI. |
| Kompleksitas perawatan | Umzug atau dbmate sedang. Flyway/Liquibase tinggi. |
| Risiko keamanan | Tool harus memakai kredensial terpisah dan tidak berjalan otomatis di production tanpa approval. |
| Kesesuaian | File SQL bernomor dengan runner ringan paling sesuai. |
| Rekomendasi | File SQL bernomor plus Umzug atau dbmate, dengan tabel `schema_migrations` dan checksum. |
| Alasan | DDL tetap eksplisit dan dapat direview, sementara tracking dan rollback terkendali. |

**Keputusan pemilik.** Pilih tool final setelah TD-17 disetujui. Jangan memasang tool sekarang.

### 4.4 Migration versioning

| Aspek | Penilaian |
|---|---|
| Rekomendasi | Nomor urut empat digit, nama deskriptif, file immutable setelah diterapkan, checksum tercatat. |
| Pros | Urutan jelas, replay aman, konflik mudah dideteksi. |
| Cons | Perlu disiplin tinggi dan code review. |
| Dampak ESM | Tidak ada dampak langsung. |
| Perawatan | Rendah jika konvensi ditegakkan di CI. |
| Keamanan | Mencegah migrasi tak dikenal atau file yang diubah setelah diterapkan. |
| Kesesuaian | Tinggi. |
| Keputusan pemilik | Setujui konvensi versioning sebagai bagian TD-17. |

### 4.5 Rollback

| Aspek | Penilaian |
|---|---|
| Rekomendasi | Down script untuk development dan staging. Production memakai forward-only dan restore teruji. |
| Pros | Aman untuk data finansial, menghindari rollback destruktif. |
| Cons | Perbaikan production harus melalui migrasi kompensasi. |
| Dampak ESM | Tidak ada. |
| Perawatan | Sedang. |
| Keamanan | Tinggi jika backup dan restore drill wajib. |
| Kesesuaian | Tinggi untuk data order dan payment. |
| Keputusan pemilik | TD-19 untuk backup, RPO, RTO, dan prosedur restore. |

### 4.6 Migration testing

| Aspek | Penilaian |
|---|---|
| Rekomendasi | Uji apply dari database kosong, apply bertahap, checksum, constraint, dan rollback development. |
| Pros | Menangkap error DDL dan urutan FK sebelum staging. |
| Cons | Memerlukan MySQL terisolasi dan waktu CI. |
| Dampak ESM | Tidak ada. |
| Perawatan | Sedang. |
| Keamanan | Test tidak boleh memakai data nyata. |
| Kesesuaian | Wajib sebelum batch dieksekusi. |
| Keputusan pemilik | Setujui lingkungan test dan batas data sintetis. |

### 4.7 Isolated database testing

| Aspek | Penilaian |
|---|---|
| Rekomendasi | Database atau schema terpisah per pipeline, transaction rollback per test, seed sintetis, dan cleanup. |
| Pros | Test tidak saling mengotori, aman dari data nyata. |
| Cons | Perlu layanan MySQL di CI, biaya, dan waktu. |
| Dampak ESM | Tidak ada. |
| Perawatan | Sedang. |
| Keamanan | Tinggi jika kredensial test terpisah dan tidak pernah production. |
| Kesesuaian | Wajib untuk Phase 7C. |
| Keputusan pemilik | Kebijakan data sintetis masih DRAFT dan NEEDS OWNER CONFIRMATION. |

### 4.8 Ringkasan TD-17

| Keputusan | Rekomendasi | Status |
|---|---|---|
| MySQL versi | 8.0 atau 8.4, pilih satu saat implementasi | TBD |
| Driver | `mysql2` | Rekomendasi |
| ORM/query builder | Repository tipis dengan raw SQL | Rekomendasi |
| Migration tool | File SQL bernomor dengan Umzug atau dbmate | Rekomendasi |
| Versioning | Nomor urut, immutable, checksum | Rekomendasi |
| Rollback | Down untuk dev, forward-only untuk production | Rekomendasi |
| Migration test | Apply from zero dan bertahap di MySQL terisolasi | Rekomendasi |
| Isolated DB test | Schema terpisah, seed sintetis, cleanup | Rekomendasi |

---

## 5. Rekomendasi per Kelompok Tabel

| Kelompok | Keputusan yang disarankan | Gate yang harus ditutup | Risiko jika ditunda |
|---|---|---|---|
| Identitas | Pertahankan kandidat users, otp_challenges, user_sessions; policy konseptual TD-08/09 tercatat Revision 9 | TD-08, TD-09, TD-16, TD-17; residual provider/security dan persetujuan schema tetap terbuka | Auth runtime dan schema tidak boleh dibuat sebelum gate terkait terpenuhi. |
| Customer | Pertahankan users, tunda alamat tersimpan | TD-16 | Profil dan alamat tetap tidak konsisten. |
| Driver dan kendaraan | Setujui drivers dan driver_documents, tunda model kendaraan | TD-27, TD-36, TD-37 | Driver multi-kendaraan dapat salah pasang layanan. |
| Layanan dan harga | Setujui services, tunda versi tarif | TD-11 | Tarif final tidak dapat dihitung atau diaudit. |
| Order dan matching | Setujui orders dan history, tunda offers | TD-12, TD-13 | Klaim ganda dan status tidak konsisten. |
| Payment | Setujui payments, tunda attempts | TD-14, TD-34 | Status pembayaran dan retry tidak dapat dibedakan. |
| Tunai | Tunda sampai TD-14 | TD-14 | `PAID` dapat tercatat tanpa dasar operasional. |
| Komisi | Setujui struktur, isi NULL | TD-15 | Laporan pendapatan dapat menampilkan angka palsu. |
| Merchant dan menu | Setujui konsep, detail TBD | CR001-TBD-01/02 | Makanan tidak dapat dioperasikan. |
| Delivery | Setujui konsep, detail TBD | CR001-TBD-03/04/06/11 | Bukti kirim dan jenis barang tidak terlindungi. |
| Promo | Pertahankan scope, gate aturan | CR001-TBD-07/08/10 | Redemption ganda atau kuota bocor. |
| Notifikasi | Setujui in-app | TD-18 | Kanal eksternal tidak dapat dipilih. |
| Audit | Setujui append-only | TD-19, TD-29 | Jejak sensitif dapat diubah atau hilang. |
| Rating dan pengaduan | Ratings deferred, complaints gated | TD-21 | Model rating lama dapat terkunci kembali. |

Rekomendasi ini tidak mengubah `CORE_TABLES`, batch, atau gate pada source.

---

## 6. Tipe Uang

**Fakta dokumentasi.** Technical Plan dan DATABASE.md melarang `FLOAT` atau `DOUBLE` dan mengusulkan `DECIMAL(12,2)` atau unit minor `BIGINT`. Formula tarif, pembulatan, dan komisi masih TD-11 dan TD-15.

**Kondisi repository.** `DB_CONVENTIONS.moneyType` adalah `DECIMAL(12,2)`. Belum ada implementasi pembulatan.

**Analisis teknis.** Rupiah umumnya tidak memakai pecahan sen, tetapi `DECIMAL(12,2)` memberi ruang untuk diskon persentase dan pembulatan. `BIGINT` unit minor menghindari kesalahan floating point dan lebih cepat, tetapi memerlukan konversi konsisten di API. `DECIMAL` lebih mudah dibaca dan diaudit.

Rekomendasi:

1. Gunakan `DECIMAL(12,2)` untuk nominal uang pada database.
2. Gunakan string desimal pada API, bukan number floating point.
3. Tetapkan pembulatan `HALF_UP` pada batas transaksi yang disetujui, bukan di setiap operasi.
4. Simpan persentase promo terpisah dari nominal, karena satu kolom `nilai_potongan` tidak cukup untuk `FIXED` dan `PERCENTAGE`.
5. Jangan menetapkan nominal final sebelum TD-11, TD-14, dan TD-15.

**Keputusan pemilik.** Setujui tipe uang dan kebijakan pembulatan. Formula dan nilai tetap menunggu TD-11 dan TD-15.

---

## 7. Relasi dan Lifecycle

**Fakta dokumentasi.** `orders.status_pesanan` dan `payments.status_pembayaran` adalah dua state machine terpisah. `COMPLETED` tidak sama dengan `PAID`. Konfirmasi Tunai menunggu TD-14.

**Kondisi repository.** Runtime order statuses tidak memuat `DRIVER_ARRIVED`. Runtime payment statuses tidak memuat `FAILED`, sedangkan rancangan database memuat keduanya. `payments.order_id` unik.

**Analisis teknis.** Relasi utama:

| Relasi | Kandidat | Catatan |
|---|---|---|
| users ke orders | 1:N | Customer pemilik order. |
| drivers ke orders | 0..1:N | Driver nullable sampai assignment. |
| orders ke payments | 1:1 | Satu record payment efektif. |
| payments ke payment_attempts | 1:N | Kandidat, belum disetujui. |
| orders ke driver_earnings | 1:0..1 | Maksimum satu baris. |
| orders ke complaints | 1:N | Pelapor customer atau driver. |
| orders ke ratings | 1:0..1 atau 1:N | Tergantung model dua arah TD-21. |

Aturan lifecycle yang disarankan:

- `COMPLETED` hanya menutup perjalanan.
- `PAID` hanya berubah melalui konfirmasi yang disetujui.
- `CANCELLED` tanpa biaya tidak boleh muncul sebagai transaksi aktif.
- `CANCELLED` dengan biaya harus memiliki nominal dari server.
- `NO_DRIVER` tidak boleh menghasilkan pendapatan.
- Koreksi finansial harus melalui audit dan tidak menimpa histori.
- Delete finansial wajib `RESTRICT` atau soft delete.

**Rekomendasi.** Pertahankan pemisahan status. Jangan menambahkan `FAILED` ke runtime atau `DRIVER_ARRIVED` ke enum sebelum keputusan terkait. Jangan menjadikan `payments.status_pembayaran` turunan otomatis dari `orders.status_pesanan`.

**Keputusan pemilik.** TD-13 untuk state, TD-14 untuk konfirmasi, TD-34 untuk status digital, TD-21 untuk rating.

---

## 8. Retensi dan Deletion (TD-19)

**Fakta dokumentasi.** Kebijakan retensi, privasi lokasi, dan penghapusan data masih D-20 dan TD-19. `DATABASE.md` menyarankan partisi atau arsip `driver_locations` setelah retensi disahkan. Backup harian dan restore drill adalah requirement NFR.

**Kondisi repository.** Belum ada kebijakan retensi final, partisi, job purge, atau backup.

**Analisis teknis.** Data yang memerlukan kebijakan berbeda:

| Data | Sensitivitas | Rekomendasi arah |
|---|---|---|
| `driver_locations` | Tinggi, volume besar | Retensi pendek, arsip atau partisi, purge terjadwal. |
| `driver_documents` | Tinggi | Simpan selama akun aktif dan kewajiban hukum, akses diaudit. |
| `orders` dan `payments` | Finansial | Retensi panjang, tidak hard delete. |
| `audit_logs` | Forensik | Append-only, retensi dan legal hold ditetapkan. |
| `notifications` | Rendah | Retensi pendek, purge aman. |
| `user_sessions` | Keamanan | Hapus setelah revoked dan expired. |
| `otp_challenges` | Keamanan | Hapus setelah expired dan tidak dipakai. |
| `shipment_details` dan bukti foto | PII | Retensi terbatas, akses privat. |
| `complaints` | PII | Retensi kasus dan bukti ditetapkan. |

**Rekomendasi.** Tetapkan kategori retensi, dasar hukum, dan pemilik data sebelum DDL final. Gunakan soft delete untuk akun dan data operasional. Hard delete hanya untuk data turunan yang aman seperti session dan OTP. Jangan memakai cascade dari `users` ke order, payment, atau audit.

**Keputusan pemilik.** TD-19 dan D-20. Ini belum dapat direkomendasikan sebagai angka final.

---

## 9. Dokumen Privat (TD-27)

**Fakta dokumentasi.** `driver_documents.file_storage_key` adalah referensi private storage, bukan URL publik. Nomor dokumen dan STNK dienkripsi AES-256-GCM. Akses Admin harus diaudit. Penyedia storage dan mekanisme stream atau signed URL masih TD-27.

**Kondisi repository.** Belum ada adapter storage aktif. Semua integrasi masih stub.

**Analisis teknis.** Menyimpan file di database tidak disarankan. Object storage privat dengan signed URL berumur pendek lebih aman. `file_storage_key` harus tidak mengandung PII. MIME type, ukuran, checksum, dan versi dokumen perlu divalidasi. Setiap akses harus menghasilkan audit log.

**Rekomendasi.** Gunakan private object storage, signed URL berumur pendek, validasi MIME dan ukuran, serta audit akses. Jangan menyimpan URL publik. Jangan mengaktifkan upload sebelum TD-27 dan TD-19 selesai. Jika provider belum dipilih, tetap gunakan adapter stub yang menolak operasi.

**Keputusan pemilik.** TD-27 untuk provider dan model akses. TD-19 untuk retensi file.

---

## 10. Kendaraan (TD-36)

**Fakta dokumentasi.** Satu driver dapat memiliki banyak kendaraan. Mekanisme kendaraan aktif, verifikasi per kendaraan, dan kecocokan service masih TD-36. `active_vehicle_id` adalah kandidat.

**Kondisi repository.** `vehicles` ada di batch `0002` dengan gate TD-36. Batch belum memiliki model final.

**Analisis teknis.** Tiga opsi:

| Opsi | Pros | Cons |
|---|---|---|
| `drivers.active_vehicle_id` | Langsung, mudah dibaca. | Circular FK, validasi kepemilikan di backend. |
| `vehicles.is_active` | Tidak ada circular FK. | Sulit menjamin hanya satu aktif per driver di MySQL. |
| Tabel `driver_active_vehicles` | Dapat memakai unique `driver_id`, histori jelas. | Menambah tabel dan join. |

**Rekomendasi.** Pilih satu model setelah TD-36. Jika memilih `active_vehicle_id`, wajib validasi transaksi bahwa kendaraan milik driver dan berstatus `APPROVED`. Jika memilih tabel relasi, gunakan unique `driver_id` dan riwayat perubahan. Jangan mengaitkan FOOD atau DELIVERY ke kendaraan tanpa CR001-TBD-03.

**Keputusan pemilik.** TD-36.

---

## 11. Rating dan Pengaduan (TD-21)

**Fakta dokumentasi.** Rating dua arah opsional adalah scope final. Schema, acceptance, permission, dan retensi masih TD-21. Pengaduan customer dan driver adalah scope final, tetapi intake dan tindak lanjut teknis masih gated.

**Kondisi repository.** `ratings` deferred dengan `INACTIVE_MVP` dan TD-21, tidak ada di batch. `complaints` ada di batch `0003` dengan TD-21.

**Analisis teknis.** Rating dua arah memerlukan pasangan rater dan ratee. Unique yang disarankan adalah `(order_id, rater_id, rater_role)`. Rating tidak boleh memblokir `COMPLETED`. Pengaduan memerlukan status, kategori, deskripsi, handler, resolusi, dan audit. Bantuan, SOS, dan pengaduan harus dipisahkan.

**Rekomendasi.** Pertahankan `ratings` deferred. Setujui `complaints` secara struktur, tetapi jangan membuka intake sebelum TD-21. Jangan memakai model satu rating per order dari dokumen historis. Jangan menambahkan rating ke batch mana pun sampai TD-21 ditutup.

**Keputusan pemilik.** TD-21.

---

## 12. Keputusan yang Perlu Persetujuan Pemilik

| ID | Keputusan | Pemilik | Menghambat | Rekomendasi |
|---|---|---|---|---|
| TD-16 | Schema dan tabel kandidat | Pemilik proyek, backend | 7C | Setujui per kelompok, bukan seluruh entitas sekaligus. |
| TD-17 | Driver, ORM, migration tool, testing | Pemilik teknis, infrastruktur | 7C | `mysql2`, repository tipis, SQL bernomor, test terisolasi. |
| TD-19 | Retensi, backup, RPO, RTO | Hukum, keamanan, infrastruktur | 7C | Tetapkan kategori retensi dan restore drill. |
| TD-21 | Rating dua arah dan pengaduan | Produk, dukungan, backend | 7C | Ratings deferred, complaints gated. |
| TD-27 | Private storage dokumen | Backend, keamanan, infrastruktur | 7C | Object storage privat dan signed URL. |
| TD-36 | Kendaraan aktif dan verifikasi | Produk, operasional, backend | 7C | Pilih satu model invariant. |
| TD-11 | Formula tarif dan pembulatan | Manajemen, bisnis, keuangan | 7E | Jangan isi tarif final sebelum disetujui. |
| TD-14 | Konfirmasi Tunai | Operasional, keuangan | 7E | Jangan aktifkan `PAID` otomatis. |
| TD-15 | Komisi dan pendapatan | Manajemen, keuangan | 7E | Tetap `PENDING_RULE`. |
| TD-34 | Revisi register payment digital | Pemilik teknis | 7E | Catat konflik, jangan ubah status tanpa keputusan. |
| TD-08/09 | Identitas, OTP, sesi | Produk, backend, keamanan | 7D | Policy konseptual Owner-approved Revision 9; selesaikan residual teknis/provider/security. Nullability dan schema tetap TD-16/17. |
| TD-26/10/29 | Role dan permission | Operasional, keamanan | 7D | Default-deny dan Manager read-only. |
| TD-23 | KPI Manager | Manajemen, produk | 7H | Gunakan agregasi faktual, tanpa angka simulasi. |
| TD-18/22 | Notifikasi dan Bantuan | Produk, dukungan, hukum | 7E/7H | In-app dulu, kontak tanpa nomor fiktif. |
| TD-32 | Fraud flags | Produk, operasional | 7H | Tetap nonaktif. |
| TD-37 | Lifecycle lokasi | Produk, keamanan | 7F | Tetapkan freshness dan retensi. |
| CR001-TBD-01..11 | Merchant, tarif, kendaraan, barang, komisi, refund, promo, integrasi, fase, state | Produk dan teknis | 7E-7H | Jangan menebak nilai atau aturan. |
| Refund/void/sengketa | Kebijakan setelah pembayaran digital | Pemilik proyek | Release | `NEEDS OWNER APPROVAL`, jangan pilih default. |
| Kebijakan data sintetis | Batas data uji | Pemilik proyek | 7C test | DRAFT, NEEDS OWNER CONFIRMATION. |

Keputusan yang sudah final dan tidak dibuka kembali: empat aplikasi, satu backend, empat layanan resmi, Tunai/QRIS/E-Wallet eksternal sebagai scope produk, pembayaran pascalayanan, OJEK Wallet internal di luar MVP, Manager read-only, CSV bersyarat, dan baseline 72 screen.

---

## 13. Risiko Penundaan

| Risiko | Dampak | Mitigasi |
|---|---|---|
| Schema berubah setelah DDL dibuat | Rework migration dan data | Selesaikan TD-16 dan TD-17 sebelum DDL. |
| Tipe uang atau pembulatan tidak konsisten | Selisih finansial dan sengketa | Tetapkan tipe dan pembulatan sebelum transaksi. |
| `COMPLETED` disamakan dengan `PAID` | Status pembayaran palsu | Pertahankan pemisahan dan gate TD-14. |
| Data lokasi menumpuk | Biaya storage dan risiko privasi | Tetapkan TD-19 dan TD-37 sebelum tracking aktif. |
| Dokumen privat terekspos | Pelanggaran UU PDP | Private storage, signed URL, audit akses. |
| Kendaraan aktif tidak unik | Driver salah layanan | Selesaikan TD-36 dengan invariant yang dapat diuji. |
| Rating kembali ke model lama | Kontrak dua arah hilang | Pertahankan deferred dan TD-21. |
| Migration tool dipilih terlambat | CI dan rollback tidak siap | Putuskan TD-17 sebelum batch pertama. |
| Test database memakai data nyata | Kebocoran data | Wajibkan data sintetis dan database terisolasi. |
| Gate batch tidak lengkap | Migrasi lolos sebelum keputusan | Audit `requiredGates` per batch sebelum eksekusi. |
| Promo dianggap aktif karena scope final | Redemption tanpa aturan | Pisahkan scope produk dari aktivasi operasional. |

---

## 14. Urutan Implementasi yang Diusulkan

Urutan ini adalah rekomendasi setelah keputusan, bukan izin eksekusi.

1. Pemilik menyetujui TD-16 dan TD-17 secara tertulis.
2. Pemilik menutup TD-19, TD-21, TD-27, dan TD-36 untuk lingkup 7C.
3. Tim menyusun data dictionary final per tabel, termasuk PK, FK, nullable, unique, index, dan delete rule.
4. Tim memilih dan memasang driver serta migration tool pada fase implementasi yang sah.
5. Tim membuat migration file untuk batch `0001` dan menguji apply from zero di MySQL terisolasi.
6. Tim menambahkan test constraint, idempotency, dan gate batch.
7. Tim mengulang untuk batch `0002` sampai `0005` sesuai gate masing-masing.
8. Tim menyiapkan backup, restore drill, dan prosedur rollback sebelum staging.
9. Tim menjalankan review keamanan, privasi, dan performa.
10. Tidak ada batch yang dieksekusi sebelum seluruh gate batch tersebut disetujui.

Batch yang ada saat ini:

| Batch | Tabel | Gate tercatat |
|---|---|---|
| 0001 | users, otp_challenges, user_sessions, services, promos, orders, payments, order_status_history, notifications, support_configs, audit_logs | TD-16, TD-17 |
| 0002 | drivers, vehicles, driver_documents, order_offers, driver_locations, driver_earnings | TD-16, TD-17, TD-27, TD-36 |
| 0003 | complaints | TD-16, TD-17, TD-21 |
| 0004 | views laporan | TD-16, TD-17, TD-23 |
| 0005 | merchants, menu_items, food_orders, food_order_items, shipment_details, promo_redemptions | TD-16, TD-17, CR001-TBD-01..11 |

Catatan: gate batch di atas adalah kondisi source saat ini. Beberapa gate domain belum tercantum, misalnya TD-08, TD-09, TD-11, TD-12, TD-13, TD-14, TD-15, TD-18, TD-19, TD-37, dan TD-29. Penambahan gate tersebut memerlukan perubahan source pada fase implementasi yang disetujui, bukan pada dokumen ini.

---

## 15. Checklist Persetujuan

### 15.1 Keputusan produk dan teknis

- [ ] TD-16 disetujui per kelompok tabel, bukan seluruh entitas sekaligus.
- [ ] TD-17 disetujui untuk driver, query layer, migration tool, versioning, rollback, dan testing.
- [ ] TD-19 disetujui untuk retensi, backup, RPO, RTO, dan restore drill.
- [ ] TD-21 disetujui untuk rating dua arah dan pengaduan.
- [ ] TD-27 disetujui untuk private storage dan akses dokumen.
- [ ] TD-36 disetujui untuk kendaraan aktif dan verifikasi.
- [ ] Tipe uang dan pembulatan disetujui.
- [ ] Kebijakan data sintetis disetujui.
- [ ] Refund, void, dan sengketa pembayaran digital disetujui atau tetap dinyatakan di luar lingkup.

### 15.2 Gate sebelum implementasi

- [ ] Selesaikan residual technical/open items TD-08/TD-09 (provider, keamanan produksi, storage/konfigurasi dan recovery sesuai cakupan); policy konseptual telah disetujui pada Revision 9, tetapi gate implementasi tetap BLOCKED.
- [ ] TD-11 disetujui untuk tarif.
- [ ] TD-12 dan TD-13 disetujui untuk matching dan state.
- [ ] TD-14 disetujui untuk konfirmasi Tunai.
- [ ] TD-15 disetujui untuk komisi.
- [ ] TD-18 dan TD-22 disetujui untuk notifikasi dan Bantuan.
- [ ] TD-23 disetujui untuk KPI Manager.
- [ ] TD-29 disetujui untuk permission granular.
- [ ] TD-34 direvisi secara eksplisit tanpa mengubah status secara otomatis.
- [ ] CR001-TBD-01..11 diselesaikan sesuai lingkup.
- [ ] OJEK Wallet internal tetap di luar MVP.
- [ ] QRIS dan E-Wallet eksternal tetap scope produk, tetapi integrasi tetap gated.

### 15.3 Batas yang dipertahankan

- [ ] Tidak ada schema SQL yang dibuat atau diubah.
- [ ] Tidak ada tabel, kolom, index, FK, atau constraint yang dibuat.
- [ ] Tidak ada driver, ORM, query builder, atau migration tool yang dipasang.
- [ ] `DB_ENABLED` tidak diaktifkan.
- [ ] Tidak ada migration yang dibuat atau dijalankan.
- [ ] Tidak ada koneksi MySQL.
- [ ] Tidak ada query, seed, backup, atau restore.
- [ ] Tidak ada perubahan gate atau status approval.
- [ ] Tidak ada implementasi auth atau domain API.
- [ ] Tidak ada perubahan frontend.
- [ ] Semua perubahan worktree pengguna dipertahankan.

---

## Catatan Akhir

### Dokumen yang dibaca

Seluruh dokumen yang tercantum pada Bagian 2.1 dibaca. Dokumen pendukung yang tercantum juga diperiksa.

### Dokumen yang tidak ditemukan

`documentation/DATABASE_SPECIFICATION.md` dan `PRD.md` tidak ditemukan. Tidak ada isi yang dikarang untuk keduanya.

### File yang dibuat atau diubah

Hanya file ini yang dibuat: `documentation/PHASE_7C_DATABASE_DECISION_PREPARATION.md`. Tidak ada source code, dependency, schema, migration, konfigurasi, atau gate yang diubah.

### Konflik dokumentasi yang tercatat

1. Runtime `PAYMENT_METHODS` hanya `CASH`, sedangkan scope produk mencakup QRIS dan E-Wallet eksternal. TD-34 masih mencatat nonaktif MVP. Revisi register masih NEEDS OWNER CONFIRMATION.
2. `DATABASE.md` menulis `promos` tidak aktif pada Fase 1 dan `status_aktif` wajib `FALSE`, sedangkan Promo adalah scope resmi. Aturan dan fase masih CR001-TBD-07/10.
3. Runtime `ORDER_STATUSES` tidak memuat `DRIVER_ARRIVED`, sedangkan rancangan database memuatnya. TD-13 dan D-23 masih TBD.
4. Runtime `PAYMENT_STATUSES` tidak memuat `FAILED`, sedangkan rancangan database memuatnya. Perlu penyelarasan saat TD-17 dan TD-34 disetujui.
5. Dokumen historis rating memakai satu rating per order, sedangkan runtime manifest sudah memindahkan `ratings` ke deferred dengan TD-21. Perbaikan runtime hanya metadata kontrol. TD-21 tetap terbuka.
6. Batch `0001` memuat `promos` tanpa gate CR001-TBD. Ini perlu ditinjau sebelum migrasi.
7. Beberapa gate domain belum tercantum pada batch, termasuk TD-08, TD-09, TD-11, TD-12, TD-13, TD-14, TD-15, TD-18, TD-19, TD-29, dan TD-37.
8. Kontrak API lama masih menyebut penolakan metode non-tunai di MVP, sedangkan addendum menyatakan metode digital sebagai scope produk final. Implementasi tetap gated.

### Keputusan yang belum dapat direkomendasikan sebagai final

- Nominal tarif, formula, dan pembulatan sampai TD-11.
- Aktor, bukti, dan sengketa konfirmasi Tunai sampai TD-14.
- Formula komisi dan pendapatan sampai TD-15.
- Retensi dan deletion policy sampai TD-19.
- Model rating dua arah dan acceptance pengaduan sampai TD-21.
- Provider private storage dan model akses sampai TD-27.
- Model kendaraan aktif sampai TD-36.
- Lifecycle lokasi sampai TD-37.
- Provider payment digital, retry maksimum, webhook, dan settlement sampai TD-34 dan CR001-TBD-08/09.
- Refund, void, dan sengketa sampai persetujuan pemilik.
- Kebijakan data sintetis sampai persetujuan pemilik.

### Konfirmasi batas

Tidak ada source code, dependency, schema, migration, database, gate, status approval, auth, domain API, atau frontend yang diubah. Worktree pengguna dipertahankan. Tidak ada koneksi MySQL, query, seed, backup, atau restore yang dijalankan.

### Status

**READY WITH OPEN DECISIONS.**

Dokumen siap ditinjau pemilik. Implementasi Phase 7C tetap **BLOCKED** sampai keputusan pada Bagian 12 dan checklist Bagian 15 disetujui. Tidak ada pekerjaan implementasi yang dimulai oleh dokumen ini.
