# Phase 7C Review: Decision Resolution dan Kesiapan Keputusan Database

**Project:** OJEK ONLINE
**Tanggal:** 14 Desember 2026
**Mode:** READ-ONLY REVIEW + DECISION DOCUMENTATION
**Status awal:** Phase 7C IMPLEMENTATION BLOCKED
**Status akhir:** **OWNER DECISIONS TD-08 AND TD-09 RECORDED — PHASE 7C IMPLEMENTATION STILL BLOCKED**
**Revisi:** 9 (pencatatan keputusan konseptual Owner TD-08 dan TD-09)

**Batas dokumen:** dokumen ini meninjau rekomendasi dan mencatat keputusan pemilik yang dinyatakan eksplisit. Pencatatan persetujuan konseptual TD-08/09 tidak menyetujui skema fisik, endpoint, provider atau konfigurasi produksi, tidak mengubah gate lain, dan bukan izin implementasi. Implementasi database tetap diblokir.

---

## 1. Executive Summary

Review ini memeriksa `documentation/PHASE_7C_DATABASE_DECISION_PREPARATION.md` terhadap sumber kanonis dan kondisi repository yang sebenarnya. Hasilnya:

1. Dokumen persiapan 7C akurat pada fakta runtime: 11 core tables, 7 proposed supporting tables, 6 proposed CR-001 tables, 5 deferred tables, 5 batch, dan database client yang selalu menolak operasi dengan `501`.
2. Pemilik menyetujui TD17-02 sampai TD17-08 sesuai batas Owner Decision Record. TD17-01, MySQL 8.4 sebagai kandidat versi utama, tetap `ENVIRONMENT CONFIRMATION REQUIRED`; persetujuan parsial tidak mengizinkan instalasi dependency atau migration.
3. Pemilik menyetujui MONEY-01 (`DECIMAL(12,2)`, string desimal di API, tanpa FLOAT/DOUBLE) dan MONEY-02 (pembulatan `HALF_UP` pada batas transaksi). Formula tarif, komisi, dan diskon tetap TBD melalui MONEY-03 dan keputusan bisnis terkait.
4. TD-16 dapat dipetakan per kelompok tabel dengan 13 kelompok unik: 2 RECOMMENDED FOR APPROVAL, 8 CONDITIONAL, 2 BLOCKED, 1 DEFERRED, dan 0 TBD. Angka ini sama dengan matriks Bagian 5 dan matriks keputusan Bagian 12. Status kelompok tidak otomatis menyetujui setiap tabel di dalam kelompok. `service_pricing_versions` dan `payment_attempts` tetap deferred; `promo_redemptions` berstatus BLOCKED/GATED sebagai proposed CR-001, bukan deferred.
5. Ada 17 ID TD dengan gate atau bagian keputusan yang masih terbuka. TD-08 dan TD-09 kini memiliki keputusan konseptual Owner-approved pada Bagian 12.6, tetapi provider, skema, kebijakan retensi/privasi/akses, dan implementasinya tetap TBD/BLOCKED. Hitungan 17 adalah ID keputusan yang masih memiliki bagian/gate terbuka, bukan pernyataan bahwa tidak ada keputusan parsial pada TD-08/09. TD-17 tetap persetujuan parsial: TD17-02 sampai TD17-08 disetujui; TD17-01 berstatus PENDING — ENVIRONMENT CONFIRMATION REQUIRED. MONEY-01/02 disetujui dan MONEY-03 tetap TBD. Selain itu, 11 CR001-TBD, kebijakan refund, void, dispute, dan kebijakan data sintetis masih terbuka. Rincian ada di Bagian 8 dan 12.
6. Tiga belas konflik dokumentasi masih terbuka. Yang paling berdampak adalah metode pembayaran runtime yang hanya `CASH`, status `promos` yang masih ditulis nonaktif, gate domain yang belum tercantum pada batch migrasi, konflik pemetaan gate CR001-TBD, dan sinkronisasi aturan auth TD-08/09 yang baru disetujui secara konseptual.
7. Tidak ada source code, dependency, schema, migration, gate, atau database yang diubah. Revisi ini hanya mengubah laporan target yang sudah ada pada baseline worktree.
8. Revision 2 mengoreksi gate Promo, melengkapi dependency FK `orders`, memisahkan penyimpanan notifikasi in-app dari kanal push dan SMS, menegaskan status per tabel, serta memisahkan makna status pembayaran dari keputusan teknologi TD-17.
9. Revision 3 memverifikasi definisi CR001-TBD-06 sampai CR001-TBD-11 langsung dari register kanonis, mengoreksi pemetaan 06 dan 11, serta menambahkan dependency `promos`, `orders`, dan `promo_redemptions`. Konflik sumber yang tersisa dicatat di Bagian 8.3 dan Bagian 9.
10. Revision 4 menyelaraskan TD-19 dengan kategori data, menegaskan bahwa `promo_redemptions` bukan tabel deferred, membatasi rekomendasi Customer pada penggunaan entitas `users`, dan memisahkan empat gate `payment_attempts` sesuai fungsinya.
11. Revision 5 mencatat persetujuan pemilik atas TD17-02 sampai TD17-08 sesuai batas masing-masing, serta MONEY-01 dan MONEY-02. TD17-01 dan MONEY-03 tetap belum disetujui; persetujuan parsial ini tidak membuka gate implementasi.
12. Revision 6 menyelaraskan pemetaan TD-19, TD-27, dan TD-28 dengan kategori data dan gate per batch, memisahkan status TBD dari konfirmasi lingkungan yang pending, dan mencatat bukti hash serta perbandingan worktree aktual.
13. Revision 7 menambahkan TD-28 ke tabel keputusan TBD, membatasi TD-27 pada `audit_logs` secara kondisional untuk akses file/objek privat, dan menyamakan teks status akhir dengan header. Keputusan dan gate lain tidak berubah.
14. Revision 8 mencatat hasil Owner Review RAT-01: `ratings` tetap DEFERRED/`INACTIVE_MVP` dan tidak masuk batch migration; `complaints` berstatus CONDITIONAL dan tetap di batch 0003. Penggunaan `complaints` tetap tertutup sampai TD-21, TD-19, TD-29, TD-16, dan TD-17 terpenuhi. Klasifikasi serta gate kelompok lain tidak berubah.
15. Revision 9 mencatat keputusan konseptual Owner TD-08/09 untuk identitas, OTP, password, sesi/perangkat, keamanan akun, penghapusan akun, serta Admin/Manajer. Provider, legal/privacy, schema, database/migration, permission detail, dan implementasi tetap TBD/BLOCKED; tidak ada integrasi atau endpoint yang diaktifkan.

**Kesimpulan:** Phase 7C-Review mencatat sebagian keputusan pemilik. Implementasi tetap **BLOCKED** sampai keputusan yang tersisa dan seluruh gate relevan pada Bagian 10 serta Bagian 12 disetujui.

### Riwayat Revisi

| Revisi | Catatan |
|---|---|
| 1 | Menyusun rekomendasi TD-17, tipe uang, dan klasifikasi kelompok TD-16. |
| 2 | Menyelaraskan gate Promo, dependency FK `orders`, status notifikasi, dan lifecycle payment. |
| 3 | Memverifikasi CR001-TBD-06 sampai CR001-TBD-11 dan mencatat dependency Promo. |
| 4 | Memetakan TD-19 per kategori, membedakan `promo_redemptions` dari tabel deferred, memperjelas penggunaan Customer/`users`, dan menetapkan gate `payment_attempts`. |
| 5 | Mencatat persetujuan pemilik TD17-02 sampai TD17-08 (TD17-08 hanya pendekatan pengujian) serta MONEY-01/02. TD17-01 dan MONEY-03 tetap belum disetujui; implementasi tetap BLOCKED. |
| 6 | Audit akhir TD-19, TD-27, TD-28, status TBD/pending, dan bukti validasi worktree; implementasi tetap BLOCKED. |
| 7 | Memperbaiki daftar TD-28 TBD, cakupan kondisional TD-27 pada audit log, dan menyamakan status akhir dengan header; implementasi tetap BLOCKED. |
| 8 | Mencatat Owner Review RAT-01: `ratings` DEFERRED/`INACTIVE_MVP`; `complaints` CONDITIONAL di batch 0003 dan belum boleh digunakan sebelum gate terkait terpenuhi. |
| 9 | Mencatat keputusan konseptual Owner TD-08/09 dan mempertahankan isu terbuka serta gate implementasi. |
---

## 2. Dokumen dan Source yang Diperiksa

### 2.1 Dokumen yang ditemukan dan dibaca

| Dokumen | Peran dalam review |
|---|---|
| `documentation/PHASE_7A_REVIEW_DECISION_RESOLUTION_REPORT.md` | Keputusan review 7A, kelompok keputusan A sampai F, syarat 7C. |
| `documentation/PHASE_7B_BACKEND_FOUNDATION_REPORT.md` | Kondisi fondasi backend non-persisten setelah 7B. |
| `documentation/PHASE_7C_DATABASE_DECISION_PREPARATION.md` | Objek review utama. |
| `documentation/DATABASE.md` | Entity catalog, ERD, struktur tabel kandidat, relasi, lifecycle, index, keamanan, catatan supersession. |
| `documentation/API_SPECIFICATION.md` | Envelope, auth, endpoint gated, TBD register, addendum payment dan CR-001. |
| `documentation/PRD_SistemTransportasiOnline.md` | Requirement, entitas minimum, status order, payment scope, delivery plan, keputusan D-01 sampai D-25. |
| `documentation/TECHNICAL_PLAN.md` | Arsitektur, rancangan database, state machine, register TD-01 sampai TD-37, CR001-TBD. |
| `documentation/REQUIREMENT_TECHNICAL_RECONCILIATION.md` | Urutan otoritas, konflik C-01 sampai C-13, keputusan terbuka, persetujuan yang diperlukan. |
| `documentation/CHANGE_REQUEST_CR-001_FINAL_REPORT.md` | Riwayat perubahan CR-001 dan batas bahwa keputusan operasional rinci tetap TBD. |
| `documentation/DESIGN_FREEZE_FINAL.md` | Empat aplikasi, payment methods, wallet internal di luar MVP, Manager read-only, CSV bersyarat. |
| `documentation/MASTER_FEATURE_LIST_FINAL.md` | MF-01 sampai MF-25 sebagai baseline fitur final. |
| `documentation/SYNTHETIC_DATA_POLICY_DRAFT.md` | Kebijakan data sintetis, status DRAFT dan NEEDS OWNER CONFIRMATION. |
| `documentation/MANAGER_CSV_EXPORT_POLICY.md` | Batas ekspor CSV Manager, gate data, larangan data contoh. |
| `documentation/PHASE_7A_BACKEND_DATABASE_AUDIT_BLUEPRINT_REPORT.md` | Temuan audit awal dan roadmap. |
| `documentation/PHASE_7B_DECISION_ALIGNMENT_NOTES.md` | Catatan penyelarasan manifest runtime setelah 7B. |

### 2.2 Source code yang diperiksa

| File | Isi yang diverifikasi |
|---|---|
| `BackEnd/src/db/schemaManifest.js` | `CORE_TABLES` 11, `PROPOSED_SUPPORTING_TABLES` 7, `PROPOSED_CR001_TABLES` 6 termasuk `promo_redemptions`, `DEFERRED_TABLES` 5 termasuk `payment_attempts`, `DB_CONVENTIONS` kandidat. |
| `BackEnd/src/db/migrationPlan.js` | 5 batch; `promo_redemptions` masuk batch 0005 dan `payment_attempts` tidak masuk batch executable; `requiredGates` per batch, registry `KNOWN_GATES`, guard fail-closed, status plan. |
| `BackEnd/src/db/databaseClient.js` | Client `active: false`, `query`, `withTransaction`, dan `runMigrations` selalu melempar `501`. |
| `BackEnd/src/config/constants.js` | `SERVICE_CODES` 4, `PAYMENT_METHODS` hanya `CASH`, `ORDER_STATUSES`, `PAYMENT_STATUSES`, `PHASE0_GATES`. |
| `BackEnd/package.json` | Dependency runtime hanya `cors`, `dotenv`, `express`, `helmet`. Tidak ada driver, ORM, atau migration tool. |
| `BackEnd/src/db/` | Tidak ada direktori `migrations`. Hanya tiga file manifest, plan, dan client. |

### 2.3 Dokumen yang tidak ditemukan

| Dokumen | Status | Konsekuensi |
|---|---|---|
| `documentation/DATABASE_SPECIFICATION.md` | Tidak ditemukan | Tidak ada spesifikasi DDL final yang dapat dianggap sumber resmi. |
| `PRD.md` | Tidak ditemukan | Rujukan lama tidak dapat diverifikasi. Dokumen kanonis yang tersedia adalah `PRD_SistemTransportasiOnline.md`. |

Tidak ada isi yang dikarang untuk dua dokumen tersebut.

---

## 3. Keputusan TD-17

Bagian ini memuat rekomendasi teknis dan keputusan pemilik yang dicatat pada Revision 5. TD17-02 sampai TD17-08 disetujui sesuai batas di Bagian 12; TD17-01 tetap menunggu konfirmasi lingkungan. Persetujuan ini tidak memasang dependency dan tidak mengubah `package.json`.

### 3.1 Versi MySQL

| Aspek | Penilaian |
|---|---|
| Kandidat | MySQL 8.4 sebagai kandidat utama. MySQL 8.0 belum ditetapkan sebagai alternatif otomatis. |
| Fakta | `DB_CONVENTIONS.recommendedVersions` mencantumkan `8.0` dan `8.4` tanpa urutan prioritas. Repo belum memiliki server, konfigurasi, atau hasil uji database. |
| Analisis | MySQL 8.4 berada pada jalur LTS Oracle. MySQL 8.0 mendekati akhir siklus dukungan utamanya. Fitur yang dibutuhkan proyek (InnoDB, `CHECK` constraint, `DATETIME(3)`, `utf8mb4`, window function untuk laporan) tersedia di keduanya. Dukungan resmi, kompatibilitas driver, hosting, lingkungan kampus, dan prosedur deployment belum diverifikasi. |
| Rekomendasi | MySQL 8.4 untuk instalasi baru. Versi final belum ditetapkan. Pemakaian MySQL 8.0 hanya boleh diputuskan setelah lingkungan target diketahui, bukan sebagai fallback otomatis. |
| Status lingkungan | **ENVIRONMENT CONFIRMATION REQUIRED.** Versi server, dukungan resmi, dan kompatibilitas driver di lingkungan target belum dikonfirmasi. |
| Risiko | Menetapkan versi tanpa memeriksa lingkungan dapat memblokir deployment atau memaksa downgrade setelah schema dibuat. |
| Keputusan pemilik | Konfirmasi versi dan dukungan server di lingkungan target. Jangan mengklaim versi tertentu sudah tersedia atau sudah diuji. |

### 3.2 Driver MySQL

| Aspek | Penilaian |
|---|---|
| Opsi | `mysql2`, driver `mysql` lama, atau driver bawaan ORM |
| Fakta | Belum ada driver pada dependency. |
| Pros `mysql2` | Promise API native, prepared statement, connection pool, dukungan MySQL 8, dipakai luas, footprint kecil. |
| Cons `mysql2` | Tidak ada mapping otomatis. Semua query dan validasi ditulis manual. |
| Dampak Express 5/ESM | Kompatibel penuh melalui `import`. Tidak menambah lapisan HTTP. |
| Kompleksitas perawatan | Rendah sampai sedang. |
| Risiko keamanan | Rendah bila prepared statement wajib, kredensial hanya dari environment, dan `multipleStatements` dimatikan. |
| Kesesuaian | Tinggi untuk modular monolith Express 5. |
| Rekomendasi | `mysql2` Promise API dengan `supportBigNumbers: true` dan `bigNumberStrings: true` agar `BIGINT` di atas 2^53 tidak kehilangan presisi. Timezone koneksi `+00:00`. `multipleStatements: false`. |
| Keputusan pemilik | **APPROVED (TD17-02) untuk driver/API.** Opsi koneksi tetap rincian teknis; persetujuan ini tidak memasang dependency atau mengaktifkan koneksi database. |

Catatan teknis: `BIGINT UNSIGNED` primary key melewati batas aman `Number` JavaScript pada nilai besar. Serialisasi ID sebagai string di API harus ditetapkan bersama keputusan driver, bukan ditambal kemudian.

### 3.3 ORM atau query builder

| Aspek | Penilaian |
|---|---|
| Opsi | Raw SQL dengan `mysql2`, Knex, Prisma, Sequelize, Drizzle |
| Fakta | Runtime backend saat ini tidak memakai ORM. Semua layer domain masih stub. |
| Pros raw SQL | Transparan, mudah diaudit, cocok untuk DDL sensitif dan query laporan. |
| Cons raw SQL | Boilerplate repository dan mapping manual. |
| Pros Prisma | Type safety dan tooling kuat. |
| Cons Prisma | Engine binary, generate step, model schema ganda, berat untuk backend minimal. |
| Pros Knex | Query builder matang dan migration runner terintegrasi. |
| Cons Knex | Riwayat CommonJS, abstraksi dapat menyembunyikan query, dan migration runner tumpang tindih dengan pilihan tool. |
| Dampak Express 5/ESM | Raw `mysql2` paling sederhana. ORM menambah build step atau runtime. |
| Kompleksitas perawatan | Raw SQL rendah, query builder sedang, ORM penuh tinggi untuk tim kecil. |
| Risiko keamanan | ORM tidak otomatis aman. Prepared statement tetap wajib pada semua jalur. |
| Kesesuaian | Repository tipis dengan raw SQL paling sesuai selama schema masih banyak gate. |
| Rekomendasi | Repository tipis per domain dengan raw SQL terparameterisasi. Satu modul koneksi, satu helper transaksi, dan tidak ada query di route layer. |
| Keputusan pemilik | **APPROVED (TD17-03 dan TD17-04):** repository tipis dengan raw SQL terparameterisasi; tidak memakai ORM pada tahap ini. ORM dapat ditinjau ulang setelah domain stabil melalui keputusan terpisah. |

### 3.4 Migration tool

| Aspek | Penilaian |
|---|---|
| Opsi | Umzug, dbmate, Knex migrations, Flyway, Liquibase, Prisma Migrate |
| Fakta | `migrationPlan.js` sudah memiliki guard batch dan gate. `migrationToolConfigured: false`. Tidak ada direktori `migrations`. |
| Pros Umzug | Library npm murni, dapat dipanggil dari script Node, file SQL tetap eksplisit, mudah dihubungkan ke guard yang sudah ada. |
| Cons Umzug | Tidak menyimpan checksum secara bawaan. Perlu storage table kustom dan langkah verifikasi. |
| Pros dbmate | Binary tunggal, file SQL, tabel tracking sederhana, mudah dipakai di CI. |
| Cons dbmate | Perlu instalasi binary eksternal dan dokumentasi operasional tambahan. |
| Pros Flyway/Liquibase | Audit, versioning, dan rollback matang. |
| Cons Flyway/Liquibase | Butuh JVM dan overhead besar untuk proyek kecil. |
| Dampak Express 5/ESM | Umzug paling mudah diintegrasikan karena satu ekosistem Node. |
| Kompleksitas perawatan | Umzug sedang. dbmate sedang. Flyway/Liquibase tinggi. |
| Risiko keamanan | Tool harus memakai kredensial terpisah, tidak berjalan otomatis di production, dan menolak migrasi tanpa gate. |
| Rekomendasi | Umzug dengan file SQL bernomor sebagai pilihan utama. dbmate sebagai alternatif bila operasi lebih memilih binary tunggal. |
| Keputusan pemilik | **APPROVED (TD17-05):** Umzug sebagai tool utama dan dbmate sebagai alternatif. Persetujuan pilihan tool tidak memasang tool atau mengizinkan migration dijalankan. |

Catatan teknis: apa pun tool yang dipilih, `assertMigrationAllowed` tetap menjadi gerbang pertama. Tool tidak boleh dijalankan langsung tanpa melewati guard batch dan gate.

### 3.5 Versioning migration

| Aspek | Rekomendasi |
|---|---|
| Format nama | Empat digit urut, garis bawah, deskripsi singkat, contoh `0001_core_and_customer_foundation.sql` |
| Immutability | File tidak boleh diubah setelah diterapkan pada environment mana pun |
| Checksum | SHA-256 isi file disimpan di tabel tracking dan diverifikasi sebelum apply |
| Urutan | Naik monoton, tanpa nomor yang dipakai ulang |
| Status | **APPROVED (TD17-06)** sebagai pendekatan versioning; belum menjadi izin membuat atau menjalankan migration. |

Alasan: file immutable dan checksum mencegah perbedaan schema antar environment yang sering menjadi sumber insiden.

### 3.6 Rollback

| Aspek | Rekomendasi |
|---|---|
| Development | Rollback untuk iterasi lokal |
| Staging | Prosedur rollback staging masih perlu ditetapkan |
| Production | Forward-only. Perbaikan melalui migrasi kompensasi, bukan rollback destruktif |
| Backup | Restore teruji wajib sebelum batch production pertama |
| Status | **APPROVED (TD17-07)** untuk rollback development dan production forward-only. Prosedur staging serta backup/restore tetap perlu ditetapkan; backup/restore bergantung TD-19. |

Alasan: data order dan payment tidak boleh hilang karena rollback. Rollback destruktif pada tabel finansial tidak dapat diterima.

### 3.7 Migration testing dan isolated database

| Aspek | Rekomendasi |
|---|---|
| Apply from zero | Bangun schema dari database kosong pada setiap pipeline |
| Apply bertahap | Uji apply per batch, bukan hanya seluruh rangkaian |
| Constraint test | Uji unique, foreign key, `CHECK`, dan nullability yang disetujui |
| Rollback test | Uji down script pada development dan staging |
| Isolasi | Schema atau database terpisah per pipeline, kredensial test terpisah |
| Data | Data sintetis hanya untuk pendekatan pengujian migration yang terisolasi; kebijakan formal proyek masih DRAFT dan menunggu persetujuan tersendiri |
| Cleanup | Database dihapus atau direset setelah pipeline |
| Status | **APPROVED (TD17-08) - APPROACH ONLY:** database terisolasi dan data sintetis disetujui sebagai pendekatan pengujian migration. Rincian apply-from-zero, batch, constraint, dan rollback tetap rekomendasi; kebijakan umum data sintetis menunggu persetujuan pemilik. |

### 3.8 Ringkasan keputusan TD-17

| Item | Rekomendasi | Klasifikasi |
|---|---|---|
| Versi MySQL | 8.4 kandidat utama, versi final menunggu ENVIRONMENT CONFIRMATION REQUIRED | Rekomendasi teknis, keputusan lingkungan belum ada |
| Driver | `mysql2` Promise API | APPROVED (TD17-02); dependency belum dipasang |
| Query layer | Repository tipis, raw SQL terparameterisasi | APPROVED (TD17-03) |
| ORM | Tidak dipakai pada tahap ini | APPROVED (TD17-04) |
| Migration tool | Umzug dengan file SQL bernomor; dbmate alternatif | APPROVED (TD17-05); tool belum dipasang |
| Versioning | Empat digit, immutable, checksum SHA-256 | APPROVED (TD17-06); belum menjadi izin migration |
| Rollback | Development rollback, production forward-only; prosedur staging masih perlu ditetapkan | APPROVED (TD17-07) hanya untuk development dan production |
| Testing | MySQL terisolasi dan data sintetis untuk pengujian migration; rincian apply-from-zero, batch, constraint, dan rollback | APPROVED - APPROACH ONLY untuk isolasi dan data sintetis; rincian lain tetap rekomendasi |

TD-17 masih **TBD** pada manifest karena TD17-01 belum mendapat konfirmasi lingkungan dan persetujuan parsial pada TD17-02 sampai TD17-08 tidak mengesahkan seluruh gate TD-17 atau mengizinkan implementasi.

---

## 4. Keputusan Tipe Uang

### 4.1 Perbandingan

| Kriteria | `DECIMAL(12,2)` | `BIGINT` unit minor |
|---|---|---|
| Ketepatan | Eksak untuk dua desimal | Eksak untuk bilangan bulat |
| Batas nilai | 9.999.999.999,99 | Bergantung skala, praktis sangat besar |
| Keterbacaan SQL | Tinggi, nilai langsung terbaca | Rendah, perlu konversi mental |
| Risiko floating point | Tidak ada bila tidak dikonversi ke `Number` | Tidak ada |
| Kebutuhan konversi | Rendah | Tinggi di setiap lapisan |
| Dukungan `SUM` dan laporan | Langsung | Perlu pembagian atau label unit |
| Kecocokan Rupiah | Cukup, meski Rupiah jarang memakai sen | Cukup |

### 4.2 Rekomendasi dan keputusan pemilik

1. **MONEY-01 APPROVED:** gunakan `DECIMAL(12,2)` untuk kolom uang yang kelak disetujui melalui TD-16.
2. Jangan gunakan `FLOAT` atau `DOUBLE` untuk uang pada database, API, atau perhitungan.
3. Serialisasi API memakai string desimal, misalnya `"25000.00"`, bukan number floating point.
4. Di sisi Node, gunakan `bigNumberStrings` atau library desimal bila perhitungan melibatkan pecahan. Jangan mengandalkan `Number` untuk akumulasi uang.
5. **MONEY-02 APPROVED:** gunakan pembulatan `HALF_UP` pada batas transaksi. Formula tarif, komisi, diskon, dan nilai bisnis tetap harus disepakati.
6. Simpan persentase diskon terpisah dari nominal potongan. Satu kolom potongan tidak cukup untuk tipe `FIXED` dan `PERCENTAGE`.

### 4.3 Pemisahan yang wajib dijaga

| Disetujui sebagai keputusan teknis | Masih menunggu keputusan bisnis |
|---|---|
| MONEY-01: `DECIMAL(12,2)`, string desimal di API, tanpa FLOAT/DOUBLE | Formula tarif, TD-11 |
| Serialisasi string desimal | Komisi dan pendapatan, TD-15 |
| Larangan floating point | Aturan diskon dan stacking, CR001-TBD-07 |
| MONEY-02: pembulatan `HALF_UP` pada batas transaksi | Formula bisnis dan penerapan nilai tarif, komisi, atau diskon |

Persetujuan MONEY-01 dan MONEY-02 tidak mengizinkan DDL sebelum TD-16 disetujui dan tidak menetapkan formula tarif, komisi, diskon, persentase, atau nominal. MONEY-03 tetap TBD; keputusan bisnis terkait tetap menunggu TD-11, TD-15, dan persetujuan pihak berwenang.

---

## 5. Matriks TD-16 per Kelompok Tabel

Kategori yang dipakai: **RECOMMENDED FOR APPROVAL**, **CONDITIONAL**, **DEFERRED**, **BLOCKED**, **TBD**. Status di bawah adalah rekomendasi review, bukan persetujuan pemilik dan bukan perubahan manifest.

**Rekap kategori (13 kelompok, masing-masing dihitung satu kali):**

| Kategori | Jumlah | Kelompok |
|---|---|---|
| RECOMMENDED FOR APPROVAL | 2 | Customer, Notifikasi |
| CONDITIONAL | 8 | Identitas dan akses, Driver dan kendaraan, Layanan dan tarif, Order dan matching, Payment, Komisi, Promo, Audit log |
| BLOCKED | 2 | Merchant dan menu, Delivery |
| DEFERRED | 1 | Rating dan pengaduan |
| TBD | 0 | Tidak ada kelompok tanpa status |
| **Total** | **13** | Sama dengan jumlah baris matriks |

| No | Kelompok | Entitas | Status | Alasan | Gate penentu | Batch |
|---|---|---|---|---|---|---|
| 1 | Identitas dan akses | `users`, `otp_challenges`, `user_sessions` | CONDITIONAL | Policy konseptual identitas/OTP/sesi dicatat disetujui pada Bagian 12.6; nullability dan bentuk fisik, provider, retensi, privasi, permission, detail keamanan dan implementasi masih gated. `otp_challenges.user_id` yang nullable tetap hanya usulan struktur untuk alur pra-registrasi. | TD-08/09 untuk gate implementasi dan detail terbuka; TD-16, TD-17, TD-19, TD-28, TD-29 | 0001 |
| 2 | Customer | `users` role customer | RECOMMENDED FOR APPROVAL | Rekomendasi terbatas pada keputusan konseptual agar customer menggunakan entitas `users`, bukan tabel customer baru. Ini belum menjadi persetujuan pemilik dan bukan persetujuan tabel fisik `users` atau identitas. Alamat tersimpan dan favorit tidak ada di manifest dan tetap DEFERRED. | TD-16; identitas `users` mengikuti kelompok 1 | 0001 |
| 3 | Driver dan kendaraan | `drivers`, `vehicles`, `driver_documents`, `driver_locations` | CONDITIONAL | Model kendaraan aktif, verifikasi per kendaraan, dan kecocokan layanan belum diputuskan. TD-19 berlaku pada retensi `driver_documents`, `driver_locations`, dan `driver_earnings` sesuai kategori; TD-27 hanya untuk private storage `driver_documents`; TD-28 untuk privasi `driver_locations`; TD-36 untuk kendaraan aktif; TD-37 untuk lifecycle lokasi. | TD-16, TD-17, TD-19 (kategori terkait), TD-27 (`driver_documents`), TD-28 (`driver_locations`), TD-36, TD-37 | 0002 |
| 4 | Layanan dan tarif | `services`, `service_pricing_versions` | CONDITIONAL | Empat kode layanan resmi dapat diterima. Kolom tarif menunggu TD-11. Tabel versi tarif DEFERRED dan belum terbukti dibutuhkan. | TD-11, TD-16, TD-17 | 0001 |
| 5 | Order dan matching | `orders`, `order_offers`, `order_status_history` | CONDITIONAL | `orders` dan `order_status_history` dapat diterima. `order_offers` bergantung aturan matching dan timeout. State machine belum final; TD-19 adalah dependency retensi/backup/pemulihan bagi order dan histori, bukan gate DDL universal. | TD-11, TD-12, TD-13, TD-16, TD-17; TD-19 untuk retensi/backup/pemulihan order dan histori | 0001, 0002 |
| 6 | Payment | `payments`, `payment_attempts` | CONDITIONAL | `payments` 1:1 per order dapat diterima sebagai record finansial utama. `payment_attempts` DEFERRED dengan gate TD-16, TD-17, TD-34, CR001-TBD-08, serta TD-19 untuk retensi finansial. QRIS dan E-Wallet eksternal tetap scope produk, tetapi belum terintegrasi atau aktif. | `payments`: TD-14, TD-16, TD-17, TD-19, TD-34; `payment_attempts`: TD-16, TD-17, TD-19, TD-34, CR001-TBD-08 | 0001 |
| 7 | Komisi | `driver_earnings` | CONDITIONAL | Struktur dan `UNIQUE(order_id)` dapat diterima. Nilai wajib `NULL` dengan status `PENDING_RULE` sampai TD-15. Retensi finansial menunggu TD-19. | TD-15, TD-16, TD-17, TD-19 | 0002 |
| 8 | Merchant dan menu | `merchants`, `menu_items` | BLOCKED | Model merchant, onboarding, dan operasi menu belum ditetapkan. Batch 0005 menuntut seluruh CR001-TBD. Status BLOCKED tidak mengubah kategori retensi data lain dalam batch. | CR001-TBD-01, CR001-TBD-02, TD-16, TD-17 | 0005 |
| 9 | Delivery | `shipment_details`, media bukti | BLOCKED | Detail barang, bukti foto, nama penerima, dan retensi belum diputuskan. Tidak ada entitas media privat di manifest. TD-19 berlaku untuk retensi kategori kiriman/bukti; TD-27/28 dibatasi pada private storage, privasi dan akses media bukti jika berlaku. Konflik pemetaan gate retensi bukti tetap BLOCKED. | CR001-TBD-03/04/11, TD-16, TD-17; TD-19 untuk retensi; TD-27/28 untuk media sesuai cakupan; lihat Bagian 8.3 | 0005 |
| 10 | Promo | `promos`, `promo_redemptions` | CONDITIONAL | Promo adalah scope resmi, tetapi publikasi, eligibility, kuota, dan stacking belum ditetapkan. `promos` conditional; `promo_redemptions` BLOCKED/GATED dan bukan deferred. TD-19 berlaku pada retensi ledger redemption, bukan otomatis pada tabel konfigurasi `promos`. | `promos`: CR001-TBD-07, TD-16, TD-17; CR001-TBD-10 untuk aktivasi. `promo_redemptions`: TD-16, TD-17, TD-19, CR001-TBD-07; CR001-TBD-08 bila berinteraksi dengan pembayaran; CR001-TBD-10 untuk aktivasi sesuai gate batch saat ini | 0001, 0005 |
| 11 | Notifikasi | `notifications` | RECOMMENDED FOR APPROVAL | Struktur penyimpanan notifikasi in-app dapat direkomendasikan. TD-18 mencakup provider dan pemetaan kanal in-app, push, dan SMS per peristiwa, sehingga aktivasi kanal tetap TBD. TD-19 diperlukan untuk aturan purge sebelum produksi. | TD-16, TD-17, TD-18, TD-19 | 0001 |
| 12 | Audit log | `audit_logs` | CONDITIONAL | Append-only dan grant minimal dapat ditetapkan sekarang. TD-19 berlaku pada retensi/legal hold dan TD-29 pada pembaca; TD-27 hanya bila event akses file termasuk dalam isi audit yang diverifikasi. | TD-16, TD-17, TD-19, TD-29; TD-27 kondisional untuk event akses file | 0001 |
| 13 | Rating dan pengaduan | `ratings`, `complaints` | DEFERRED (kelompok; `ratings` saja) | `ratings` berstatus DEFERRED/`INACTIVE_MVP` dan tidak berada di batch mana pun. `complaints` bukan DEFERRED: tercantum di batch 0003 dan menunggu lifecycle TD-21, retensi TD-19, serta akses TD-29 sebelum penggunaan. Status DEFERRED kelompok tidak mengubah status tabel `complaints`. | `ratings`: TD-16/21 jika diajukan kembali; `complaints`: TD-16/17/21, TD-19 untuk retensi dan TD-29 untuk akses | 0003 (`complaints` saja) |

Kolom Batch merujuk pada `migrationPlan.js` saat ini. Usulan pemisahan konseptual ada di Bagian 10.3 dan tidak mengubah batch pada source.

### 5.1 Catatan per kelompok

**Identitas dan akses.** Keputusan konseptual Owner TD-08/09 tercatat pada Bagian 12.6: nomor HP dan email wajib saat registrasi, salah satu identitas terverifikasi menyelesaikan registrasi, dan hanya identitas terverifikasi yang dapat dipakai login atau menerima OTP. Owner juga menetapkan policy OTP, password, sesi, perangkat, pemulihan, dan penghapusan pada tingkat konseptual. Hal itu tidak menyetujui bentuk fisik `users`, `otp_challenges`, atau `user_sessions`, provider maupun konfigurasi produksi. `users` menjadi parent banyak relasi, sehingga penghapusan harus menjaga relasi order dan audit; implementasi penghapusan menunggu TD-19/28. `otp_challenges` memerlukan kebijakan purge sesuai TD-19 tanpa menyentuh audit. TD-08/09 tetap dicantumkan sebagai gate implementasi/domain pada Bagian 10 karena detail provider, keamanan, schema, dan autentikasi produksi belum ditutup.

**Customer.** Rekomendasi RECOMMENDED FOR APPROVAL hanya mencakup keputusan konseptual bahwa customer memakai entitas `users`, bukan tabel customer baru. Rekomendasi itu tidak menyetujui tabel fisik `users` secara menyeluruh. Kebijakan konseptual login/OTP/password yang disetujui pada Bagian 12.6 tidak menetapkan nullability atau desain fisik `users`/challenge/session. Akses tetap memerlukan TD-29; desain schema TD-16/TD-17, retensi/penghapusan TD-19/28, dan gate implementasi autentikasi tetap tertutup. Alamat tersimpan dan favorit akan menambah tabel baru. Jika nanti disetujui, relasinya `users 1:N saved_addresses` dengan ownership ketat dan `ON DELETE RESTRICT`, bukan cascade.

**Driver dan kendaraan.** Ada risiko circular reference antara `drivers.active_vehicle_id` dan `vehicles.driver_id`. Ini dibahas di Bagian 6.4. `driver_documents` mengandung PII dan bergantung pada TD-19 untuk retensi/penghapusan serta TD-27 untuk private storage. `driver_locations` memerlukan TD-19 untuk retensi/arsip/purge, TD-28 untuk privasi, dan TD-37 untuk lifecycle. TD-27/28 tidak berlaku otomatis pada seluruh tabel Driver.

**Layanan dan tarif.** `services` memuat empat kode resmi. Tarif yang disimpan langsung di `services` akan kehilangan histori perubahan. Snapshot harga pada order menutupi kebutuhan transaksi, tetapi tidak menutupi audit perubahan tarif. Tabel versi tarif hanya diperlukan jika audit tarif menjadi requirement.

**Order dan matching.** `order_offers` dibutuhkan untuk pencegahan klaim ganda. Tanpa tabel ini, konkurensi hanya dapat ditangani dengan pessimistic lock pada `orders`, yang lebih rapuh. `order_status_history` harus append-only. Retensi `orders` dan `order_status_history` menunggu TD-19.

**Payment.** `payments.order_id` unik dipertahankan. Banyak attempt pembayaran digital harus menjadi child record, bukan menggantikan `payments`. Nominal wajib berasal dari server. `payment_attempts` tetap DEFERRED dan tidak mengikuti status `payments`; gate-nya TD-16 untuk struktur, TD-17 untuk teknologi dan migration, TD-34 untuk integrasi digital, serta CR001-TBD-08 untuk detail attempt, retry, idempotensi, callback, settlement, dan interaksi Promo. Tidak ada gate yang menggantikan gate lain. Retensi `payments` menunggu TD-19.

**Komisi.** Struktur boleh dibuat, isi tidak. `tarif_bruto`, `komisi_perusahaan`, dan `pendapatan_driver` tidak boleh diisi sebelum TD-15.

**Merchant dan menu.** Model minimum adalah `merchants 1:N menu_items`. Snapshot nama dan harga pada item pesanan wajib agar histori tidak berubah saat menu diedit. Hapus data harus nonaktif, bukan cascade ke order historis.

**Delivery.** Field inti yang sudah pasti sebaiknya dipisahkan dari atribut tambahan. Atribut tambahan boleh berupa JSON tervalidasi. Bukti pengiriman harus berupa object key privat, bukan URL publik. Retensi bukti belum memiliki gate CR001 yang konsisten; lihat Bagian 8.3.

**Promo.** Konflik status aktif harus diselesaikan sebelum batch 0001 dieksekusi. Scope produk yang resmi tidak sama dengan izin aktivasi operasional. CR001-TBD-07 mengatur aturan Promo, CR001-TBD-08 hanya menyangkut interaksi dengan pembayaran, dan CR001-TBD-10 mengatur aktivasi. `promo_redemptions` adalah proposed CR-001 yang BLOCKED/GATED; tabel ini bukan bagian `DEFERRED_TABLES`. Retensi histori redemption tetap menunggu TD-19.

**Notifikasi.** Batasi `channel` pada `IN_APP` selama TD-18 belum disetujui. `payload_json` harus disanitasi dan tidak memuat OTP, token, atau PII berlebih. TD-19 menetapkan aturan purge sebelum produksi; TD-18 tetap penentu provider dan pemetaan kanal.

**Audit log.** `target_id BIGINT` membatasi audit pada entitas ber-PK numerik. Nilai lama dan baru harus disanitasi. Tanpa grant database yang ketat, append-only hanya kesepakatan aplikasi. TD-19 mengatur retensi/legal hold dan TD-29 pembaca; TD-27 hanya relevan bila event akses file memang dicatat, bukan gate universal `audit_logs`.

**Rating dan pengaduan (Owner Review RAT-01, Revision 8).** `ratings` tetap DEFERRED/`INACTIVE_MVP` dan tidak masuk batch migration; keputusan ini tidak mengubah kebutuhan TD-16/19/21 apabila rating diajukan kembali. `complaints` berstatus CONDITIONAL dan tetap di batch 0003, bukan DEFERRED. `complaints` belum boleh digunakan sampai TD-21 (lifecycle), TD-19 (retensi), TD-29 (akses), TD-16 (persetujuan struktur), dan TD-17 (teknologi/migration) terpenuhi. Rating dua arah memerlukan pasangan rater dan ratee. Model lama satu rating per order tidak boleh dihidupkan kembali. Rating tidak boleh menjadi syarat `COMPLETED`.

### 5.2 Status tabel dan status kelompok

Status kelompok tidak otomatis menyetujui seluruh tabel di dalam kelompok tersebut. **DEFERRED** hanya berarti tabel tercantum pada `DEFERRED_TABLES` manifest. **BLOCKED/GATED** berarti tabel belum boleh dibuat karena gate atau approval belum terpenuhi; status ini tidak menyebut tabel sebagai deferred. Kelompok CONDITIONAL dapat memuat tabel yang strukturnya dapat diterima, tabel DEFERRED, dan tabel BLOCKED/GATED. Rekomendasi untuk satu tabel tidak berlaku untuk tabel lain dalam kelompok yang sama.

| Kelompok | Tabel direkomendasikan | Tabel conditional | Tabel deferred | Tabel blocked | Gate yang masih diperlukan |
|---|---|---|---|---|---|
| Identitas dan akses | Tidak ada | `users` untuk identitas, `otp_challenges`, `user_sessions` | Tidak ada | Tidak ada | TD-08/09: gate implementasi/provider/keamanan tetap terbuka setelah keputusan konseptual; TD-16/17 schema/migration, TD-19 retensi, TD-28 privasi/penghapusan, TD-29 permission |
| Customer | Rekomendasi konseptual: customer memakai entitas `users` | Tidak ada | Tidak ada | Tidak ada | Hanya penggunaan entitas yang direkomendasikan; owner-approved policy autentikasi tidak menyetujui tabel fisik. Schema mengikuti Identitas dan akses/TD-16/17; retensi/penghapusan TD-19/28; akses TD-29 |
| Driver dan kendaraan | Tidak ada | `drivers`, `vehicles`, `driver_documents`, `driver_locations` | Tidak ada | Tidak ada | TD-16, TD-17, TD-19, TD-27, TD-28, TD-36, TD-37 |
| Layanan dan tarif | Tidak ada | `services` | `service_pricing_versions` | Tidak ada | TD-11, TD-16, TD-17 |
| Order dan matching | Tidak ada | `orders`, `order_status_history`, `order_offers` | Tidak ada | Tidak ada | TD-11, TD-12, TD-13, TD-16, TD-17, TD-19 |
| Payment | Tidak ada | `payments` | `payment_attempts` | Tidak ada | `payments`: TD-14, TD-16, TD-17, TD-19, TD-34; `payment_attempts`: TD-16, TD-17, TD-19, TD-34, CR001-TBD-08 |
| Komisi | Tidak ada | `driver_earnings` | Tidak ada | Tidak ada | TD-15, TD-16, TD-17, TD-19 |
| Merchant dan menu | Tidak ada | Tidak ada | Tidak ada | `merchants`, `menu_items`, `food_orders`, `food_order_items` | CR001-TBD-01, CR001-TBD-02, CR001-TBD-11, TD-16 |
| Delivery | Tidak ada | Tidak ada | Tidak ada | `shipment_details`, media bukti yang belum ada di manifest | CR001-TBD-03/04/11, TD-16, TD-17, TD-19, TD-27, TD-28; gate retensi bukti BLOCKED, lihat Bagian 8.3 |
| Promo | Tidak ada | `promos` | Tidak ada | `promo_redemptions` sebagai proposed CR-001 pada batch 0005 | `promos`: CR001-TBD-07, TD-16, TD-17; CR001-TBD-10 untuk aktivasi. `promo_redemptions`: TD-16, TD-17, TD-19, CR001-TBD-07; CR001-TBD-08 bila berinteraksi dengan pembayaran; CR001-TBD-10 untuk aktivasi sesuai gate batch saat ini |
| Notifikasi | `notifications` untuk struktur in-app | Tidak ada | Tidak ada | Tidak ada | TD-16, TD-17, TD-18, TD-19 |
| Audit log | Tidak ada | `audit_logs` | Tidak ada | Tidak ada | TD-16, TD-17, TD-19, TD-29; TD-27 hanya jika event audit mencakup akses file atau objek privat |
| Rating dan pengaduan | Tidak ada | `complaints` untuk struktur, intake tetap tertutup | `ratings` | Tidak ada | `complaints`: TD-16, TD-17, TD-19, TD-21, TD-29; `ratings`: TD-16, TD-21 |

Catatan status tabel:

1. `service_pricing_versions` tercatat pada `DEFERRED_TABLES` dengan status `PROPOSED_OPTIONAL` dan gate TD-11. Status kelompok Layanan dan tarif yang CONDITIONAL tidak menaikkan status tabel ini.
2. `payment_attempts` tercatat pada `DEFERRED_TABLES` dengan status `TBD_PHASE_2` dan gate manifest TD-34. Sebelum tabel itu dapat dipertimbangkan untuk implementasi, TD-16 harus menyetujui struktur schema, TD-17 harus menyetujui teknologi database dan migration, TD-34 harus memutus integrasi pembayaran digital, dan CR001-TBD-08 harus memutus detail teknis payment/attempt. Keempat gate memiliki fungsi berbeda dan tidak saling menggantikan. Status kelompok Payment yang CONDITIONAL hanya berlaku untuk `payments`.
3. `promo_redemptions` adalah tabel proposed CR-001 pada batch 0005, bukan anggota `DEFERRED_TABLES`. Statusnya BLOCKED/GATED karena approval dan gate batch CR-001 belum terpenuhi. CR001-TBD-07 mengatur aturan Promo/redemption; CR001-TBD-08 berlaku untuk interaksi pembayaran; CR001-TBD-10 mengatur fase aktivasi dan menjadi gate batch menurut plan saat ini, tetapi bukan pengganti gate aturan atau persetujuan schema.
4. `complaints` berstatus CONDITIONAL dan tetap berada pada batch 0003; tabel ini bukan DEFERRED. Struktur maupun intake belum boleh digunakan sampai TD-21, TD-19, TD-29, TD-16, dan TD-17 terpenuhi. Retensi, penghapusan, dan legal hold untuk data kasus mengikuti TD-19; permission mengikuti TD-29. `ratings` tetap DEFERRED/`INACTIVE_MVP` dan tidak masuk batch migration.
5. `users` muncul pada dua kelompok karena tabelnya sama. Identitas dan akses tetap CONDITIONAL. Rekomendasi Customer hanya mengusulkan penggunaan entitas `users` untuk customer, bukan persetujuan tabel fisik atau struktur identitasnya.

### 5.3 Notifikasi in-app dan kanal eksternal

`notifications` adalah tabel penyimpanan inbox in-app: baris pesan, status baca, dan referensi user. Struktur ini dapat direkomendasikan tanpa provider eksternal. Retensi dan purge isi notifikasi tetap bergantung TD-19 sesuai kategori data yang disimpan; TD-18 mengatur provider dan pemetaan kanal.

Pengiriman push, SMS, atau kanal eksternal adalah keputusan berbeda. Pengiriman membutuhkan provider, kredensial, device token, template, retry, delivery guarantee, consent, dan pemetaan kanal per peristiwa. Semua itu berada dalam TD-18 yang berstatus TBD.

Definisi resmi TD-18 adalah penyedia notifikasi dan pemetaan kanal in-app, push, dan SMS per peristiwa. Karena itu, rekomendasi tabel `notifications` hanya menyetujui struktur penyimpanan in-app. Persetujuan tersebut tidak mengaktifkan push atau SMS, tidak memilih provider, dan tidak menetapkan kanal per event. Notifikasi in-app juga belum boleh disebut aktif sebelum TD-18 dan implementasi disetujui.

Status tabel lain mengikuti Bagian 5.2: `promo_redemptions` adalah BLOCKED/GATED sebagai proposed CR-001 pada batch 0005 dan bukan DEFERRED; keputusan notifikasi in-app tidak mengubah status tabel tersebut.

---

## 6. Keputusan PK/FK, Index, Unique, Nullability, dan Deletion Policy

Semua butir adalah rekomendasi untuk data dictionary nanti. Tidak ada tabel, kolom, index, atau constraint yang dibuat pada tahap ini.

### 6.1 Primary key dan foreign key

| Objek | Rekomendasi | Alasan |
|---|---|---|
| Semua tabel | `BIGINT UNSIGNED AUTO_INCREMENT` | Konsisten, cukup besar, dan sesuai konvensi kandidat |
| `users.id` | PK | Parent identitas |
| `drivers.user_id` | FK ke `users.id`, unik | Relasi 1:1 driver dan akun |
| `vehicles.driver_id` | FK ke `drivers.id` | 1:N kendaraan |
| `driver_documents.driver_id` | FK ke `drivers.id` | 1:N dokumen |
| `orders.customer_id` | FK ke `users.id` | Pemilik order |
| `orders.driver_id` | FK ke `drivers.id`, nullable | Nullable sampai assignment |
| `orders.service_id` | FK ke `services.id` | Empat layanan resmi |
| `orders.promo_id` | FK ke `promos.id`, nullable | Pemakaian promo belum final |
| `payments.order_id` | FK ke `orders.id`, unik | Satu record pembayaran efektif |
| `driver_earnings.order_id` | FK ke `orders.id`, unik | Maksimum satu baris per order |
| `order_offers.order_id` | FK ke `orders.id` | Penawaran per order |
| `order_status_history.order_id` | FK ke `orders.id` | Histori transisi |
| `complaints.order_id` | FK ke `orders.id` | Pengaduan terkait order |
| `notifications.user_id` | FK ke `users.id` | Penerima notifikasi |
| `audit_logs.actor_id` | FK ke `users.id`, nullable | Null bila sistem |

### 6.2 Unique constraints

| Constraint | Rekomendasi | Catatan |
|---|---|---|
| `users.no_hp` | Unique | Identitas login utama |
| `users.email` | Unique bila dipakai | Nullable dan unique parsial perlu keputusan TD-08 |
| `drivers.user_id` | Unique | Satu akun satu profil driver |
| `vehicles.plat_nomor` | Unique | Normalisasi format nomor wajib |
| `payments.order_id` | Unique | Pencegahan pembayaran ganda |
| `driver_earnings.order_id` | Unique | Pencegahan pendapatan ganda |
| `orders(customer_id, idempotency_key)` | Unique | Pencegahan order ganda saat retry |
| `order_offers(order_id, driver_id)` | Unique | Perlu ditinjau bila re-offer diizinkan |
| `user_sessions.refresh_token_hash` | Unique | Pencegahan token ganda |
| `shipment_details.order_id` | Unique | Relasi 1:0..1 |
| `promo_redemptions(promo_id, order_id)` | Unique | Bukan `UNIQUE(order_id)` karena stacking TBD |

### 6.3 Index

| Index | Tujuan |
|---|---|
| `users(role, status_akun)` | Daftar akun per role dan status |
| `orders(status_pesanan, waktu_pesan)` | Monitoring order aktif |
| `orders(customer_id, waktu_pesan)` | Riwayat customer |
| `orders(driver_id, waktu_pesan)` | Riwayat driver |
| `order_offers(status_penawaran, expires_at)` | Matching dan timeout |
| `driver_locations(driver_id, created_at)` | Tracking dan freshness |
| `payments(status_pembayaran, waktu_bayar)` | Rekonsiliasi pembayaran |
| `notifications(user_id, read_at, created_at)` | Inbox in-app |
| `audit_logs(entity_type, entity_id, created_at)` | Penelusuran audit |
| `complaints(status, created_at)` | Antrian tindak lanjut |
| `driver_documents(driver_id, jenis_dokumen, status_verifikasi)` | Verifikasi dokumen |

Hindari index berlebih pada tabel tulis tinggi. Index ditinjau setelah query nyata tersedia, bukan ditebak.

### 6.4 Nullability dan circular FK kendaraan

| Kolom | Nullability yang disarankan | Alasan |
|---|---|---|
| `users.no_hp`, `users.email`, `users.password_hash` | Menunggu TD-08 | Metode login belum final |
| `otp_challenges.user_id` | Nullable | Alur pra-registrasi |
| `orders.driver_id` | Nullable | Belum ada driver saat order dibuat |
| `payments.confirmed_by`, `payments.waktu_bayar`, `payments.id_transaksi_gateway` | Nullable | Belum dikonfirmasi |
| `drivers.active_vehicle_id` | Nullable | Driver dapat belum punya kendaraan aktif |
| `audit_logs.actor_id` | Nullable | Aksi sistem |

Circular FK kendaraan memiliki tiga opsi:

| Opsi | Pros | Cons |
|---|---|---|
| `drivers.active_vehicle_id` dengan FK nullable | Langsung dan mudah dibaca | Circular FK, perlu urutan DDL dua tahap, kepemilikan harus divalidasi di backend |
| `vehicles.is_active` | Tidak ada circular FK | Sulit menjamin hanya satu kendaraan aktif per driver di MySQL tanpa partial unique index |
| Tabel relasi `driver_active_vehicles` | Invariant dapat dijaga dengan `UNIQUE(driver_id)`, histori jelas | Menambah satu tabel dan join |

Rekomendasi teknis: condong ke tabel relasi karena invariant satu kendaraan aktif dapat diuji tanpa circular FK. Jika pemilik memilih `active_vehicle_id`, constraint harus ditambahkan pada migrasi terpisah setelah kedua tabel ada, dan backend wajib memvalidasi bahwa kendaraan milik driver dan berstatus `APPROVED`. Keputusan akhir adalah TD-36.

### 6.5 Deletion policy

| Data | Rekomendasi | Larangan |
|---|---|---|
| `users` | Pertahankan relasi dan data historis; bentuk penghapusan/anonimisasi menunggu TD-19/TD-28 | Hard delete yang memutus order dan audit |
| `orders`, `payments`, `driver_earnings` | `RESTRICT`; retensi dan penghapusan mengikuti TD-19 | Cascade dari `users` atau `drivers` |
| `audit_logs`, `order_status_history` | Append-only | `UPDATE` dan `DELETE` dari akun aplikasi |
| `driver_locations` | Arsip atau purge sesuai TD-19 dan TD-37 | Menyimpan tanpa batas |
| `user_sessions`, `otp_challenges` | Purge hanya menurut lifecycle TD-08/09 dan retensi TD-19 | Menyimpan token atau OTP melewati kebijakan yang disetujui |
| `driver_documents` | Retensi dan penghapusan menunggu TD-19; akses media privat mengikuti TD-27 | URL publik |
| `notifications` | Purge menurut kategori isi dan kebijakan TD-19 | Menyimpan PII berlebih atau menganggap semua notifikasi punya retensi sama |
| `complaints` | Retensi kasus sesuai TD-19, lifecycle TD-21, dan akses TD-29 | Menghapus bukti saat kasus berjalan |
| `vehicles`, `driver_documents` | Nonaktif atau `RESTRICT` | Cascade dari `drivers` |

Prinsip: cascade hanya untuk data turunan murni. Data finansial, audit, dan bukti tidak pernah dihapus berantai.

### 6.6 Lifecycle order dan payment

| Aturan | Rekomendasi | Status |
|---|---|---|
| `orders.status_pesanan` dan `payments.status_pembayaran` | Dua state machine terpisah | Dipertahankan |
| `COMPLETED` | Hanya menutup perjalanan | Dipertahankan |
| `PAID` | Hanya berubah melalui konfirmasi yang disetujui | Menunggu TD-14 |
| Derivasi otomatis `PAID` dari `COMPLETED` | Dilarang | Dipertahankan |
| `DRIVER_ARRIVED` | Tidak ditambahkan ke runtime enum | Menunggu TD-13 dan D-23 |
| `FAILED` pada payment | Tidak ditambahkan ke runtime enum | Menunggu keputusan lifecycle pembayaran digital melalui TD-34 dan CR001-TBD-08. TD-17 hanya menyangkut teknologi penyimpanan dan migrasi. |
| `payment_attempts` | Tetap DEFERRED pada manifest | TD-16 menyetujui struktur schema; TD-17 menyetujui teknologi database dan migration; TD-34 memutus integrasi pembayaran digital; CR001-TBD-08 memutus detail teknis payment/attempt dan interaksi Promo. TD-19 menetapkan retensi kategori finansial. Kelima gate memiliki fungsi berbeda dan tidak saling menggantikan. |
| `VOID` | Sudah ada di enum runtime, kebijakan belum disetujui | Perlu penyelarasan eksplisit |
| Koreksi finansial | Melalui audit, tidak menimpa histori | Rekomendasi |

Status pembayaran memiliki tiga lapis keputusan yang berbeda:

1. Makna lifecycle dan status, termasuk `FAILED`, `VOID`, dan `PAID`: TD-14 untuk Tunai, TD-34 dan CR001-TBD-08 untuk pembayaran digital, serta keputusan refund, void, dan dispute.
2. Metode dan integrasi pembayaran: TD-34, CR001-TBD-08, dan CR001-TBD-09 untuk integrasi pihak ketiga.
3. Teknologi penyimpanan dan migrasi: TD-17.

TD-17 diperlukan agar status dapat disimpan dan dimigrasikan, tetapi TD-17 tidak menentukan arti bisnis `FAILED`. Menambahkan `FAILED` ke runtime enum tetap menunggu lapis pertama dan tidak dilakukan pada revisi ini. `payment_attempts` tetap DEFERRED dan tidak dapat dipertimbangkan untuk implementasi sampai TD-16, TD-17, TD-34, dan CR001-TBD-08 masing-masing diselesaikan; tidak satu pun menggantikan yang lain.

### 6.7 Audit log append-only

1. Tabel `audit_logs` hanya menerima `INSERT` dan `SELECT`.
2. Akun aplikasi tidak memiliki hak `UPDATE` atau `DELETE`.
3. Nilai sensitif disanitasi sebelum ditulis.
4. Retensi, partisi, dan legal hold menunggu TD-19.
5. Akses baca Manager dan Admin menunggu TD-29.

### 6.8 Rating dua arah

Model kandidat: `order_id`, `rater_id`, `ratee_id`, `rater_role`, `score`, `comment`, `created_at`, dengan `UNIQUE(order_id, rater_id)` dan rentang skor yang divalidasi. Model ini tetap **DEFERRED** sampai TD-21 disetujui.

---

## 7. Keputusan Teknis yang Dapat Ditetapkan sebagai Rekomendasi

Bagian ini memuat hal yang review ini nilai layak direkomendasikan. Kata "dapat ditetapkan" berarti dapat diajukan sebagai rekomendasi, bukan sudah disetujui pemilik.

### 7.1 Matriks ketergantungan TD-16

| Kelompok butir | Butir | Status |
|---|---|---|
| Dapat direkomendasikan secara teknis | Konvensi PK `BIGINT UNSIGNED AUTO_INCREMENT` dan serialisasi ID sebagai string | Rekomendasi teknis |
| Dapat direkomendasikan secara teknis | Konvensi FK dengan `RESTRICT` untuk histori dan `SET NULL` hanya untuk referensi opsional | Rekomendasi teknis |
| Dapat direkomendasikan secara teknis | Penggunaan index berdasarkan query nyata, bukan tebakan | Rekomendasi teknis |
| Dapat direkomendasikan secara teknis | Prinsip unique constraint pada kunci bisnis yang sudah pasti | Rekomendasi teknis |
| Dapat direkomendasikan secara teknis | Pemisahan lifecycle `orders` dan `payments`, `COMPLETED` tidak sama dengan `PAID` | Dipertahankan dari dokumen |
| Dapat direkomendasikan secara teknis | Prinsip soft delete untuk data operasional dan `RESTRICT` untuk data finansial | Rekomendasi teknis |
| Tetap membutuhkan keputusan atau gate | Nullability identitas | TD-08 |
| Tetap membutuhkan keputusan atau gate | Sesi dan token | TD-09 |
| Tetap membutuhkan keputusan atau gate | Konfirmasi pembayaran Tunai | TD-14 |
| Tetap membutuhkan keputusan atau gate | Makna status pembayaran digital termasuk `FAILED` | TD-34 dan CR001-TBD-08; TD-17 bukan penentu makna status |
| Tetap membutuhkan keputusan atau gate | Integrasi pembayaran pihak ketiga | TD-34 dan CR001-TBD-09 |
| Tetap membutuhkan keputusan atau gate | Rating dan pengaduan | TD-21 |
| Tetap membutuhkan keputusan atau gate | Permission dan akses | TD-29 |
| Tetap membutuhkan keputusan atau gate | Kendaraan aktif | TD-36 |
| Tetap membutuhkan keputusan atau gate | Lifecycle lokasi | TD-37 |
| Tetap membutuhkan keputusan atau gate | Retensi dan penghapusan | TD-19 |

Rekomendasi teknis pada tabel di atas tidak memberi izin membuat tabel, kolom, index, atau constraint. Butir yang bergantung pada gate tetap tidak boleh diimplementasikan sebelum gate ditutup.

### 7.2 Daftar rekomendasi teknis

| No | Rekomendasi | Dasar | Klasifikasi |
|---|---|---|---|
| 1 | MySQL 8.4 sebagai kandidat utama; versi final menunggu konfirmasi lingkungan | Fitur cukup dan 8.4 berada di jalur LTS | Rekomendasi teknis |
| 2 | `mysql2` Promise API dengan big number string | Kontrol SQL, presisi ID | Rekomendasi teknis |
| 3 | Repository tipis, raw SQL terparameterisasi, query tidak di route | Auditabilitas dan keamanan | Rekomendasi teknis |
| 4 | Umzug dengan file SQL bernomor sebagai migration tool utama | Satu ekosistem Node, integrasi guard | Rekomendasi teknis |
| 5 | Migration immutable dengan checksum SHA-256 | Konsistensi antar environment | Rekomendasi teknis |
| 6 | Development rollback, production forward-only | Melindungi data finansial | Rekomendasi teknis |
| 7 | MySQL terisolasi dan data sintetis untuk test migrasi | Mencegah kontaminasi data nyata | Rekomendasi teknis, kebijakan data menunggu pemilik |
| 8 | `DECIMAL(12,2)` untuk uang, string desimal di API, tanpa floating point | Ketepatan dan keterbacaan | Rekomendasi teknis |
| 9 | `BIGINT UNSIGNED` PK dan FK, ID diserialisasi sebagai string | Konsistensi dan presisi JavaScript | Rekomendasi teknis |
| 10 | `DATETIME(3)` UTC dan koneksi `+00:00` | Konsistensi waktu | Rekomendasi teknis |
| 11 | `utf8mb4` dan `utf8mb4_unicode_ci` | Dukungan teks penuh | Rekomendasi teknis |
| 12 | `VARCHAR(32)` plus `CHECK` untuk status | Terbaca dan dapat divalidasi | Rekomendasi teknis |
| 13 | Unique `users.no_hp`, `drivers.user_id`, `payments.order_id`, `driver_earnings.order_id`, `orders(customer_id, idempotency_key)` | Mencegah duplikasi kritis | Rekomendasi teknis |
| 14 | Deletion `RESTRICT` dan soft delete untuk data operasional dan finansial | Menjaga histori | Rekomendasi teknis |
| 15 | `audit_logs` dan `order_status_history` append-only | Kebutuhan audit | Rekomendasi teknis, retensi menunggu TD-19 |
| 16 | `COMPLETED` tidak sama dengan `PAID` | Dua state machine terpisah | Dipertahankan dari dokumen |
| 17 | Struktur notifikasi in-app saja; kanal push dan SMS menunggu TD-18 | Menghindari provider yang belum disetujui | Rekomendasi teknis |
| 18 | `driver_earnings` diisi `NULL` dengan `PENDING_RULE` sampai TD-15 | Menghindari angka palsu | Rekomendasi teknis |
| 19 | `ratings` tetap deferred dan tidak masuk batch mana pun | TD-21 masih terbuka | Dipertahankan |
| 20 | Tabel relasi `driver_active_vehicles` sebagai opsi teknis yang paling mudah diuji | Invariant satu kendaraan aktif | Rekomendasi teknis, keputusan akhir TD-36 |

Rekomendasi di atas tidak mengubah `CORE_TABLES`, batch, gate, atau status TD pada source.

Persetujuan TD17-02 sampai TD17-08 dan MONEY-01/02 dicatat pada Bagian 12. Persetujuan tersebut tidak mengubah rekomendasi lain, tidak mengesahkan seluruh TD-17, dan tidak memberi izin implementasi.

---

## 8. Keputusan yang Tetap TBD

Perhitungan status TD memakai ID unik yang masih memiliki keputusan/gate terbuka, bukan jumlah baris atau subkeputusan: **17 TD masih memiliki bagian/gate TBD atau BLOCKED** (`TD-08`, `TD-09`, `TD-11`, `TD-12`, `TD-13`, `TD-14`, `TD-15`, `TD-18`, `TD-19`, `TD-21`, `TD-23`, `TD-27`, `TD-28`, `TD-29`, `TD-34`, `TD-36`, `TD-37`). TD-08 dan TD-09 memuat keputusan konseptual yang disetujui pada Bagian 12.6 tetapi tetap dihitung karena provider, legal/privacy, desain fisik, keamanan implementasi, dan gate terkait belum ditutup. TD-28 tetap TBD karena register kanonis menandainya demikian dan tidak ada keputusan pemilik untuk itu. TD-17 dihitung terpisah sebagai persetujuan parsial: TD17-02 sampai TD17-08 approved dan TD17-01 **PENDING — ENVIRONMENT CONFIRMATION REQUIRED**, bukan TBD dan bukan TD-17 yang sepenuhnya approved. MONEY-01/02 approved; MONEY-03 TBD.

| ID | Cakupan | Alasan tetap TBD | Tidak boleh diisi sekarang |
|---|---|---|---|
| TD-08 | OTP dan identitas | Policy konseptual disetujui pada Bagian 12.6; provider eksternal, legal/privacy, desain fisik, keamanan produksi, dan implementasi tetap terbuka | Nama/biaya/provider, konfigurasi produksi, nullability dan bentuk fisik identitas |
| TD-09 | Password, sesi, token, dan keamanan akun | Policy konseptual disetujui pada Bagian 12.6; desain fisik, detail keamanan, permission dan implementasi tetap terbuka | Skema session/password history, konfigurasi produksi, detail permission dan recovery yang belum diputuskan |
| TD-11 | Tarif | Komponen, formula, dan pembulatan belum disetujui | Angka tarif, komponen biaya |
| TD-12 | Matching | Aturan penawaran, timeout, dan re-offer belum final | Radius, timeout, jumlah offer |
| TD-13 | State machine | Transisi, pembatalan, dan `DRIVER_ARRIVED` belum final | Enum final, aturan batal |
| TD-14 | Konfirmasi Tunai | Aktor, bukti, dan sengketa belum disetujui | Siapa yang menandai `PAID` |
| TD-15 | Komisi | Formula, pembulatan, dan perlakuan batal belum disetujui | Persentase, nilai pendapatan |
| TD-18 | Penyedia notifikasi dan pemetaan kanal | Provider serta pemetaan in-app, push, dan SMS per peristiwa belum disetujui | Provider, device token, template |
| TD-19 | Retensi, backup, dan pemulihan | Cakupan retensi per kategori data, lokasi/frekuensi backup, RPO, RTO, dan restore drill belum disetujui | Durasi simpan, jadwal/frekuensi backup, RPO, RTO |
| TD-21 | Rating dan pengaduan | Model dua arah, acceptance, permission, dan retensi belum disetujui | Skema rating, alur pengaduan |
| TD-23 | KPI Manager | Definisi metrik dan sumber data belum disetujui | Rumus KPI, angka target |
| TD-27 | Private storage | Provider dan model akses belum disetujui | Bucket, signed URL, enkripsi |
| TD-28 | Retensi, arsip, presisi, privasi, dan penghapusan data lokasi | Register kanonis tetap TBD; lifecycle lokasi dan threshold freshness dipisah ke TD-37. Tidak ada durasi atau presisi yang ditetapkan di sini. | Kebijakan retensi/arsip, presisi, privasi, dan penghapusan `driver_locations` |
| TD-29 | Permission granular | Matriks izin Admin dan Manager belum disetujui | Daftar permission |
| TD-34 | Payment digital | Provider, webhook, settlement, refund, void, dispute belum disetujui | Provider, batas jumlah retry, signature |
| TD-36 | Kendaraan aktif | Model aktif, verifikasi per kendaraan, kecocokan layanan belum disetujui | Kolom penentu kendaraan aktif |
| TD-37 | Lifecycle lokasi | Freshness, retensi, dan purge belum disetujui | TTL, interval update |
| CR001-TBD-01 | Lifecycle merchant | Onboarding dan operasi merchant belum ditetapkan | Status merchant, ownership |
| CR001-TBD-02 | Harga menu | Sumber dan aturan harga belum ditetapkan | Kolom harga final |
| CR001-TBD-03 | Kendaraan untuk FOOD dan DELIVERY | Kebutuhan kendaraan per layanan belum ditetapkan | Relasi kendaraan dan layanan |
| CR001-TBD-04 | Detail kiriman | Jenis barang, dimensi, berat, nilai belum ditetapkan | Field wajib kiriman |
| CR001-TBD-05 | Komisi per layanan | Perbedaan komisi antar layanan belum ditetapkan | Tarif komisi per layanan |
| CR001-TBD-06 | Pembatalan, biaya, refund, sengketa per layanan | Aturan pembatalan, komponen biaya, refund, dan sengketa per layanan belum ditetapkan | Nilai biaya, alur refund |
| CR001-TBD-07 | Promo | Eligibility, kuota, stacking, limit, periode, reservasi, expiry, kalkulasi, dan reversal belum ditetapkan | Aturan redemption dan reversal |
| CR001-TBD-08 | Detail teknis payment dan interaksi Promo | Provider, protokol, jumlah retry maksimum, idempotensi, callback, settlement, serta interaksi Promo dengan pembayaran belum ditetapkan. Timeout lima menit, retry, dan fallback Tunai sudah final sebagai requirement. | Endpoint, batas jumlah retry, signature |
| CR001-TBD-09 | Integrasi pihak ketiga | Integrasi merchant, peta, pembayaran, notifikasi, dan pihak ketiga belum ditetapkan | Provider dan endpoint integrasi |
| CR001-TBD-10 | Fase operasi dan aktivasi | Urutan, kriteria kesiapan, dan rollout tiap layanan serta Promo belum ditetapkan | Tanggal dan fase aktivasi |
| CR001-TBD-11 | Status order khusus dan peran merchant | Status order khusus FOOD/DELIVERY dan peran merchant dalam alur belum ditetapkan | Enum status dan alur merchant |
| Refund, void, dispute | Kebijakan pasca pembayaran digital | Belum ada persetujuan pemilik | Default kebijakan |
| Data sintetis | Batas dan pelabelan data uji | Masih DRAFT, NEEDS OWNER CONFIRMATION | Aturan final dataset uji |

Daftar ini tidak boleh ditutup dengan asumsi, nilai contoh, atau default yang belum disahkan.

Definisi CR001-TBD-06 sampai CR001-TBD-11 diverifikasi ulang terhadap register kanonis. Hasil dan konflik sumber dicatat di Bagian 8.3.

### 8.1 TD-19 per kategori data

TD-19 tetap TBD. Kebutuhan retensi mengikuti jenis data dan fungsinya; daftar ini tidak menetapkan durasi, jadwal backup, RPO, RTO, atau nilai default. TD-19 menjadi dependency untuk implementasi/penggunaan produksi kategori berikut:

| Kategori data | Tabel atau media terkait | Dependency dan batas keputusan |
|---|---|---|
| Identitas dan penghapusan akun | `users` | TD-19/TD-28 untuk retensi, penghapusan, dan anonimisasi; TD-08/09 menentukan data identitas dan lifecycle autentikasi. |
| OTP dan sesi/kredensial | `otp_challenges`, `user_sessions` | TD-08/09 menentukan lifecycle OTP/sesi; TD-19 menetapkan retensi/purge. Tidak menetapkan expiry atau masa sesi. |
| Dokumen driver | `driver_documents` | TD-19 untuk retensi/penghapusan; TD-27 untuk private storage. |
| Lokasi driver | `driver_locations` | TD-19 untuk retensi/arsip/purge; TD-37 untuk lifecycle lokasi; TD-28 untuk perlindungan privasi. |
| Bukti pengiriman dan detail kiriman | Media bukti privat yang belum ada di manifest; `shipment_details` | TD-19 untuk retensi/penghapusan; TD-27/28 untuk storage dan akses. Pemetaan CR-001 bukti tetap BLOCKED karena konflik sumber pada Bagian 8.3. |
| Transaksi dan histori order | `orders`, `order_status_history` | Data historis untuk transaksi/sengketa; TD-19 menentukan retensi, backup, dan pemulihan. |
| Pembayaran dan pendapatan | `payments`, `driver_earnings`, `payment_attempts` bila kelak disetujui | Data finansial dan histori attempt; TD-19 menentukan retensi, backup, dan pemulihan. Formula/konfirmasi tetap TD-14/15. |
| Audit dan akses data | `audit_logs` | TD-19 untuk retensi/legal hold; TD-27 untuk event akses file bila berlaku; TD-29 untuk pembaca. |
| Kasus dukungan | `complaints` | TD-19 untuk retensi bukti/kasus; TD-21 untuk lifecycle; TD-29 untuk akses. |
| Isi notifikasi | `notifications` | Retensi sesuai kategori isi dan PII; TD-18 mengatur kanal/provider, bukan masa simpan. |
| Ledger promo | `promo_redemptions` | Retensi histori/reversal mengikuti TD-19; aturan redemption tetap CR001-TBD-07 dan detail interaksi pembayaran CR001-TBD-08. Tabel tetap BLOCKED/GATED. |
| Rating opsional | `ratings` bila kelak disetujui | Tabel saat ini DEFERRED dan tidak ada di batch; jika diusulkan kembali, retensi/penghapusan perlu ditentukan melalui TD-19 bersama detail TD-21. |

TD-19 juga mencakup backup dan pemulihan lintas data, tetapi cakupannya tidak membuat semua tabel memiliki masa simpan yang sama. Sumber berbeda menyebut backup harian atau terjadwal tanpa keputusan tunggal; frekuensi, lokasi, RPO, RTO, durasi retensi, dan prosedur restore tetap TBD sampai pemilik menyetujuinya.

### 8.2 Batas produk yang dipertahankan

1. Empat aplikasi tetap Customer, Driver, Admin, dan Manager.
2. Empat layanan tetap OJEK, MOBIL, FOOD, dan DELIVERY.
3. Tunai, QRIS, dan E-Wallet eksternal adalah scope produk. Keberadaannya bukan bukti integrasi aktif atau izin transaksi nyata.
4. OJEK Wallet internal tetap di luar MVP dan tidak dibuka kembali.
5. Manager tetap read-only. CSV Manager hanya memuat data aktual yang diizinkan, tanpa data sintetis atau contoh.
6. FOOD dan DELIVERY tetap mengikuti gate CR-001.
7. Data uji memakai data sintetis, dan kebijakan formalnya masih menunggu persetujuan pemilik.
8. Tidak ada klaim bahwa database, payment digital, atau integrasi lain sudah aktif.

### 8.3 Verifikasi definisi CR001-TBD dan konflik sumber

Definisi berikut dibaca langsung dari register kanonis, bukan dari ringkasan revisi sebelumnya.

| ID | Definisi kanonis | Sumber utama | Batas pemakaian gate |
|---|---|---|---|
| CR001-TBD-06 | Pembatalan, biaya, refund, dan sengketa per layanan | `PRD_SistemTransportasiOnline.md` 15.4; `TECHNICAL_PLAN.md` 23.6 | Untuk pembatalan dan refund tingkat layanan. Bukan gate umum settlement pembayaran digital. |
| CR001-TBD-07 | Rules operasional Promo: eligibility, stacking, kuota, limit, periode, reservasi, expiry, kalkulasi, dan reversal | `PRD_SistemTransportasiOnline.md` 15.4; `TECHNICAL_PLAN.md` 23.6 dan addendum | Gate utama aturan Promo dan redemption. |
| CR001-TBD-08 | Detail teknis dan provider payment Makanan/Kirim serta interaksi Promo dengan pembayaran. Addendum menambahkan provider, protokol, attempt, jumlah retry maksimum, idempotensi, callback, settlement, dan interaksi refund/void/sengketa sebagai bagian yang masih TBD. Timeout lima menit, retry, dan fallback Tunai sudah final sebagai requirement. | `PRD_SistemTransportasiOnline.md` 15.4; `TECHNICAL_PLAN.md` 23.6 dan addendum | Gate teknis payment. Refund, void, dan sengketa pembayaran digital terverifikasi tetap memerlukan persetujuan pemilik. |
| CR001-TBD-09 | Integrasi merchant, peta, pembayaran, notifikasi, dan pihak ketiga | `PRD_SistemTransportasiOnline.md` 15.4; `TECHNICAL_PLAN.md` 23.6 | Gate integrasi pihak ketiga, bukan gate aturan Promo. |
| CR001-TBD-10 | Fase operasi dan kriteria aktivasi tiap layanan/Promo | `PRD_SistemTransportasiOnline.md` 15.4; `TECHNICAL_PLAN.md` addendum | Gate aktivasi operasional, bukan gate pembuatan tabel atau aturan Promo. |
| CR001-TBD-11 | Status order khusus dan peran merchant dalam alur | `PRD_SistemTransportasiOnline.md` 15.4; `TECHNICAL_PLAN.md` 23.6 | Gate alur order FOOD/DELIVERY dan peran merchant. |

Konflik sumber yang masih terbuka:

| Konflik | Sumber yang bertentangan | Akibat | Tindakan |
|---|---|---|---|
| CR001-TBD-06 juga dikutip untuk retensi bukti kirim | Register 06 menyatakan pembatalan, biaya, refund, dan sengketa. `REQUIREMENT_TECHNICAL_RECONCILIATION.md` C-07 mengutip CR001-TBD-04/06 untuk bukti kirim dan retensinya. | Pemetaan gate bukti kirim tidak dapat dipastikan dari register. | Jangan memakai 06 sebagai gate bukti kirim. Retensi bukti tetap TBD di bawah TD-19, TD-27, dan TD-28. Pemetaan gate bukti kirim berstatus **BLOCKED**. |

Konflik di atas dicatat sebagai konflik 12 pada Bagian 9. Bagian yang tidak dapat diverifikasi tidak diisi dengan asumsi.

---

## 9. Konflik Dokumentasi yang Masih Terbuka

| No | Konflik | Sumber yang bertentangan | Dampak | Tindakan yang disarankan |
|---|---|---|---|---|
| 1 | Metode pembayaran runtime hanya `CASH`, sedangkan scope produk mencakup Tunai, QRIS, dan E-Wallet eksternal | `constants.js` berbanding DESIGN FREEZE dan PRD | Endpoint dan validasi dapat menolak metode yang secara produk sah | Jangan perluas enum sekarang. Catat revisi TD-34 sebagai keputusan pemilik. |
| 2 | TD-34 masih mencatat payment digital nonaktif di MVP, sedangkan Final Requirement Lock menyatakan scope produk | Register TD berbanding dokumen keputusan | Status register tidak mencerminkan keputusan produk | Revisi register secara eksplisit, tanpa mengubah status otomatis |
| 3 | `DATABASE.md` menulis `promos` tidak aktif pada Fase 1 dan `status_aktif` wajib `FALSE`, sedangkan Promo adalah scope resmi | `DATABASE.md` berbanding PRD dan CR-001 | Tabel dapat dibuat dalam keadaan yang bertentangan dengan scope | Pisahkan scope produk dari izin aktivasi operasional |
| 4 | Runtime `ORDER_STATUSES` tidak memuat `DRIVER_ARRIVED`, rancangan database memuatnya | `constants.js` berbanding `DATABASE.md` | Status dapat berbeda antara aplikasi dan schema | Selaraskan setelah TD-13 dan D-23 disetujui |
| 5 | Runtime `PAYMENT_STATUSES` tidak memuat `FAILED`, rancangan database memuatnya | `constants.js` berbanding `DATABASE.md` | Retry dan kegagalan pembayaran tidak dapat direpresentasikan | Selaraskan setelah makna status digital diputuskan melalui TD-34 dan CR001-TBD-08; TD-17 hanya untuk penyimpanan |
| 6 | Runtime `PAYMENT_STATUSES` memuat `VOID`, sedangkan kebijakan void belum disetujui | `constants.js` berbanding keputusan refund, void, dispute | Enum dapat dipakai sebelum ada aturan | Jangan pakai `VOID` sampai keputusan tercatat |
| 7 | Batch 0001 memuat `promos` tanpa gate CR001 | `migrationPlan.js` berbanding register CR001 | Migrasi dapat membuat tabel promo sebelum aturan siap | Tinjau gate batch dan pemetaan CR001-TBD-07; CR001-TBD-10 tetap gate aktivasi operasional, bukan gate pembuatan tabel |
| 8 | Beberapa gate domain tidak tercantum pada batch | `migrationPlan.js` berbanding register TD | Batch dapat lolos tanpa keputusan domain | Audit `requiredGates` pada fase implementasi yang disetujui |
| 9 | Kontrak API lama menyebut penolakan metode non-tunai di MVP, addendum menyatakan metode digital sebagai scope produk | `API_SPECIFICATION.md` bagian lama berbanding addendum | Frontend dan backend dapat berbeda persepsi | Ikuti addendum, integrasi tetap gated |
| 10 | Dokumen historis rating memakai satu rating per order, manifest runtime sudah deferred | `DATABASE.md` berbanding `schemaManifest.js` | Pembaca lama dapat menganggap model satu rating masih berlaku | Catatan supersession sudah ada, TD-21 tetap terbuka |
| 11 | `DB_CONVENTIONS.recommendedVersions` mencantumkan 8.0 dan 8.4 tanpa urutan prioritas | `schemaManifest.js` | Pilihan versi dapat tidak konsisten antar environment | Rekomendasi 8.4 sebagai kandidat utama dengan `ENVIRONMENT CONFIRMATION REQUIRED` dicatat di Bagian 3.1 |
| 12 | CR001-TBD-06 dikutip untuk bukti dan retensi kirim, sedangkan register kanonis menetapkannya untuk pembatalan, biaya, refund, dan sengketa per layanan | Register `PRD_SistemTransportasiOnline.md` 15.4 berbanding `REQUIREMENT_TECHNICAL_RECONCILIATION.md` C-07 | Gate bukti kirim tidak dapat dipastikan dari register | Jangan memakai 06 sebagai gate bukti kirim. Retensi bukti tetap TBD di bawah TD-19, TD-27, dan TD-28. Pemetaan gate bukti kirim berstatus **BLOCKED**. |
| 13 | Source auth masih menandai identitas/kanal/expiry/provider TD-08 dan strategi sesi TD-09 sebagai TBD atau Proposed, sementara Owner Decision Record Revision 9 telah menyetujui policy konseptual; algoritme password di dokumen sumber juga masih menawarkan Argon2id atau bcrypt | Owner Decision Record Revision 9 berbanding bagian lama `PRD_SistemTransportasiOnline.md`, `API_SPECIFICATION.md`, `TECHNICAL_PLAN.md`, dan sketsa `DATABASE.md` | Pembaca dapat mengira pilihan policy masih belum dibuat atau menganggap sketsa API/schema sudah disetujui/aktif | Keputusan Revision 9 berlaku untuk policy konseptual saja. Sinkronkan dokumen dan desain pada pekerjaan dokumentasi/implementasi berwenang; jangan membuka TD-16/17/19/28/29 atau mengaktifkan provider/API. |

Konflik di atas tidak diubah pada source. Semuanya dicatat untuk keputusan pemilik.

---

## 10. Gate yang Menghalangi Implementasi

### 10.1 Gate utama

| Gate | Menghalangi | Alasan |
|---|---|---|
| TD-16 | Seluruh DDL | Struktur schema belum disetujui |
| TD-17 | Seluruh DDL dan migrasi | Tooling dan testing belum dipilih |
| TD-19 | Retensi/backup/restore kategori data terkait | Kebijakan belum disetujui; dependency penggunaan produksi mengikuti kategori pada Bagian 8.1, bukan gate DDL universal |
| TD-21 | `ratings` dan intake `complaints` | Model dan acceptance belum final |
| TD-27 | Private storage `driver_documents` dan media bukti | Provider belum dipilih; untuk `audit_logs` hanya jika event akses file memang dicatat |
| TD-36 | `vehicles` dan kendaraan aktif | Invariant kendaraan belum ditetapkan |
| CR001-TBD-01..11 | Batch 0005 | Seluruh gate CR-001 dibutuhkan batch |
| TD-08, TD-09 | Batch 0001 praktis; auth/API tetap gated | Kebijakan konseptual Owner sudah dicatat pada Bagian 12.6, tetapi provider/configuration produksi, desain schema, security implementation, dan jalur autentikasi belum disetujui atau diaktifkan. TD-09 tetap gate meskipun policy sesi telah dipilih. |
| TD-11, TD-12, TD-13 | Batch 0001 dan 0002 praktis | Tarif, matching, dan state belum final |
| TD-14, TD-15 | `payments` dan `driver_earnings` | Konfirmasi Tunai dan komisi belum final |
| TD-18 | Penyedia dan pemetaan kanal notifikasi | Provider serta pemetaan kanal per peristiwa belum disetujui |
| TD-23 | Batch 0004 | KPI Manager belum ditetapkan |
| TD-29 | Permission dan akses baca | Matriks izin belum ditetapkan |
| TD-34 | Integrasi pembayaran digital; salah satu gate `payment_attempts` | Provider dan protokol belum disetujui. `payment_attempts` juga memerlukan TD-16, TD-17, dan CR001-TBD-08; gate tersebut memiliki fungsi berbeda. |
| TD-37 | `driver_locations` | Lifecycle lokasi belum ditetapkan; retensi/purge tetap TD-19 dan privasi TD-28 |
| Data sintetis | Test migrasi | Kebijakan formal belum disetujui |

### 10.2 Gate tercatat per batch saat ini dan kesenjangan domain

Kolom requiredGates menyalin gate yang benar-benar tercatat pada `migrationPlan.js`. Kebutuhan lain di bawah adalah ketergantungan domain untuk menyetujui implementasi atau penggunaan produksi, bukan pernyataan bahwa semuanya merupakan gate DDL source. TD-19 berlaku per kategori retensi/backup/pemulihan; bukan prasyarat DDL universal. Gate tingkat batch dapat menjangkau domain berbeda, sehingga satu status batch tidak menyamakan kategori atau kebutuhan semua tabel di dalamnya.

| Batch dan tabel | `requiredGates` pada source saat ini (DDL/migration) | Gate/dependency lain yang belum tercatat dan fungsinya | TD-19: kategori dan penggunaan produksi | Risiko sebelum keputusan terkait disetujui |
|---|---|---|---|---|
| 0001: `users`, `otp_challenges`, `user_sessions`, `services`, `promos`, `orders`, `payments`, `order_status_history`, `notifications`, `support_configs`, `audit_logs` | TD-16, TD-17 | Policy konseptual TD-08/09 telah disetujui, tetapi detail provider, legal/privacy, keamanan, schema dan autentikasi produksi tetap gated; TD-11 untuk tarif/order; TD-14 untuk konfirmasi Tunai; TD-18 untuk kanal/provider notifikasi; TD-29 untuk pembaca audit; CR001-TBD-07 untuk aturan Promo. Ini adalah keputusan domain/use; CR001-TBD-10 mengatur fase aktivasi, bukan struktur tabel. | `users` (bersama TD-28), OTP/sesi, order/histori, payments, isi notifications, audit_logs (retensi/legal hold). Tidak otomatis berlaku untuk `services`, konfigurasi `promos`, atau `support_configs`. | Batch gabungan dapat dibuat atau dipakai sebelum aturan identitas, transaksi, pembayaran, notifikasi, audit, dan Promo masing-masing matang; gate source saat ini tidak mencatat semua keputusan domain tersebut. |
| 0002: `drivers`, `vehicles`, `driver_documents`, `order_offers`, `driver_locations`, `driver_earnings` | TD-16, TD-17, TD-27, TD-36 | TD-12/13 untuk matching/state order offers; TD-15 untuk formula earnings; TD-37 untuk lifecycle lokasi. TD-27 tercatat pada tingkat batch, tetapi cakupan datanya private storage `driver_documents`, bukan seluruh tabel Driver. TD-28 berlaku pada privasi `driver_locations`, bukan seluruh batch. | `driver_documents` untuk retensi/penghapusan; `driver_locations` untuk retensi/arsip/purge bersama TD-28/37; `driver_earnings` untuk retensi finansial. | Gate batch menyatukan storage dokumen, kendaraan, matching, lokasi, dan pendapatan; penerapan gate batch secara luas dapat menyamarkan perbedaan domain dan penggunaan produksi. |
| 0003: `complaints` | TD-16, TD-17, TD-21 | TD-29 untuk pembaca/akses; TD-21 menentukan lifecycle pengaduan. Keduanya dependency penggunaan/akses, bukan `requiredGates` tambahan pada source. | Retensi kasus dan bukti pengaduan bergantung TD-19; TD-21 lifecycle, TD-29 akses. | Pengumpulan kasus/bukti tanpa aturan retensi dan akses yang disetujui menimbulkan risiko paparan atau penyimpanan tanpa batas yang ditetapkan. |
| 0004: views laporan | TD-16, TD-17, TD-23 | TD-29 untuk permission dan akses Manager. Ini dependency akses/penggunaan laporan. | Tidak menambahkan TD-19 otomatis ke view. Retensi data sumber mengikuti kategorinya; sumber yang diperiksa tidak menetapkan kebutuhan retensi tersendiri bagi view laporan. | Laporan dapat membuka data di luar permission atau memuat agregat sebelum definisi dan aksesnya disetujui. |
| 0005: `merchants`, `menu_items`, `food_orders`, `food_order_items`, `shipment_details`, `promo_redemptions` | TD-16, TD-17, CR001-TBD-01..11 | TD-27 untuk private storage media bukti dan TD-28 untuk privasi/pembatasan akses media jika relevan; CR001-TBD-07 untuk redemption, CR001-TBD-08 bila berinteraksi dengan pembayaran, CR001-TBD-10 untuk fase operasi/aktivasi. Seluruh CR001-01..11 tercatat oleh source batch, tetapi cakupan gate tiap domain berbeda; CR001-TBD-06 tetap konflik untuk retensi bukti. | `shipment_details`/media bukti dan ledger `promo_redemptions` sesuai kategori. Tidak menerapkan retensi yang sama pada merchant/menu/food order secara otomatis tanpa pemetaan kategori tersendiri. | Batch menggabungkan Merchant, Food, Delivery, media privat dan Promo. Risiko khusus media bukti tetap BLOCKED karena konflik pemetaan CR001-TBD-06; redemption tetap BLOCKED/GATED. |

Untuk Batch 0004, view yang tidak menyimpan data tersendiri mengikuti retensi sumber; tidak ditemukan keputusan kanonis yang memberi view kebutuhan retensi mandiri. Kesenjangan dan pengelompokan di atas hanya dicatat untuk review. `migrationPlan.js` tidak diubah.

### 10.3 Usulan pemisahan batch konseptual

Batch 0001 saat ini memuat 11 tabel dari beberapa domain dengan hanya dua gate tercatat. Satu gate domain yang belum disetujui memblokir seluruh batch, dan satu migrasi besar lebih sulit diuji, direview, serta di-rollback. Pemisahan berikut adalah usulan konseptual. Nomor batch final belum ditetapkan.

| Kelompok konseptual | Isi | Alasan pemisahan atau penggabungan | Gate yang diperlukan | Ketergantungan FK | Risiko bila dijalankan lebih awal |
|---|---|---|---|---|---|
| Identity dan session | `users`, `otp_challenges`, `user_sessions` | Gate identitas dan sesi berbeda dari domain transaksi. Policy TD-08/09 sudah disetujui secara konseptual, tetapi tabel ini menjadi parent banyak relasi dan detail implementasi tetap terbuka. | TD-08/09 untuk detail/gate implementasi; TD-16, TD-17; TD-19 untuk retensi, TD-28 untuk privasi/penghapusan `users`, TD-29 untuk permission | `otp_challenges` dan `user_sessions` bergantung pada `users` | Skema atau autentikasi dapat dibangun tanpa provider, retensi, privacy, security, dan approval fisik yang lengkap |
| Service catalog dan pricing | `services` dan kandidat tabel versi tarif | Katalog layanan stabil, tarif bergantung TD-11. Penggabungan dengan order mencampur data referensi dan transaksi. | TD-11, TD-16, TD-17 | `orders.service_id` bergantung pada `services` | Tarif dapat dianggap final padahal formula belum disetujui |
| Orders dan order history | `orders`, `order_status_history`, `order_offers` | Inti transaksi dan state machine. Dapat dipisah dari payment karena lifecycle berbeda. | TD-11, TD-12, TD-13, TD-16, TD-17; TD-19 untuk retensi/backup/pemulihan order dan histori | `orders` bergantung pada `users`, `services`, `drivers`, dan `promos` | Status, matching, snapshot harga, atau kebijakan histori dapat berubah setelah tabel dibuat |
| Payments | `payments` | Memisahkan data finansial dari pembuatan order dan memudahkan audit. | TD-14, TD-16, TD-17, TD-34; TD-19 untuk retensi finansial/backup/pemulihan | `payments.order_id` bergantung pada `orders` | `PAID` dapat tercatat tanpa aturan konfirmasi Tunai atau kebijakan retensi finansial |
| Payment attempts digital | `payment_attempts` tetap DEFERRED dan tidak berada dalam batch executable saat ini | Candidate child record memerlukan keputusan terpisah dari tabel `payments`. | TD-16 untuk struktur schema; TD-17 untuk teknologi database/migration; TD-34 untuk integrasi digital; CR001-TBD-08 untuk detail teknis payment/attempt; TD-19 untuk retensi finansial. Keempat gate persetujuan dan TD-19 memiliki fungsi berbeda. | Bila kelak disetujui, attempt bergantung pada payment/order sesuai schema final; relasi belum final. | Attempt/retry tercatat tanpa detail teknis, integrasi, dan retensi yang disetujui |
| Notifications dan support config | `notifications`, `support_configs` | Keduanya config dan pesan, bukan transaksi. Gate kanal, retensi isi, dan konten dukungan berbeda. | TD-16, TD-17, TD-18; TD-19 untuk retensi notifikasi sesuai payload/PII; TD-22 untuk support config | `notifications.user_id` bergantung pada `users` | Kanal eksternal atau kontak dukungan dapat berisi nilai placeholder; notifikasi dapat menyimpan PII tanpa aturan retensi |
| Audit logs | `audit_logs` | Membutuhkan grant append-only dan kebijakan retensi tersendiri. | TD-16, TD-17; TD-19 retensi/legal hold; TD-29 pembaca; TD-27 kondisional hanya bila event akses file dicatat | `audit_logs.actor_id` bergantung pada `users`, nullable | Retensi, legal hold, dan hak akses dapat ditetapkan setelah tabel berisi data |
| Promotions | `promos`; `promo_redemptions` tetap BLOCKED/GATED pada batch 0005 dan bukan deferred | Scope produk resmi, tetapi aturan aktivasi dan redemption belum final. `promos` dan ledger redemption memiliki status serta kategori retensi berbeda. | `promos`: CR001-TBD-07, TD-16, TD-17; CR001-TBD-10 untuk aktivasi. `promo_redemptions`: TD-16, TD-17, TD-19, CR001-TBD-07; CR001-TBD-08 bila berinteraksi dengan pembayaran; CR001-TBD-10 untuk aktivasi sesuai plan batch. | `orders.promo_id` bergantung pada `promos`, nullable; `promo_redemptions` bergantung pada `promos`, `orders`, dan `users` | Redemption dapat berjalan tanpa aturan kuota/stacking, ledger tidak memiliki keputusan retensi, atau dibuat sebelum seluruh parent siap |

Gate Promo tidak memakai seluruh keputusan payment. CR001-TBD-07 mengatur eligibility, kuota, stacking, limit, periode, dan reversal. CR001-TBD-10 mengatur fase operasi dan kriteria aktivasi. CR001-TBD-08 hanya relevan bila promo berinteraksi dengan pembayaran digital. CR001-TBD-09 adalah integrasi pihak ketiga dan bukan gate struktur promo.

Ketergantungan antar kelompok: identity harus lebih dulu karena menjadi parent `users`; `services`, `drivers`, dan `promos` harus tersedia sebelum FK `orders` dibuat; `orders` harus tersedia sebelum FK payments dan `promo_redemptions` dibuat. `promo_redemptions` juga membutuhkan parent `users`. Audit dan notifications membutuhkan `users`. Dependency parent ini tetap berlaku walaupun FK ditambahkan dalam migration bertahap. Menjalankan kelompok induk tanpa aturan domainnya sendiri tetap tidak mengizinkan pemakaian aplikasi.

Ketentuan:

1. Usulan ini konseptual. Nomor batch final, isi tabel, dan urutan tidak ditetapkan sebelum seluruh dependency dan gate diverifikasi.
2. Pemisahan dilakukan hanya jika dependency FK tetap dapat dipenuhi. Jika dua kelompok harus dibuat dalam urutan yang sama dan gate sudah lengkap, penggabungan dapat dipertahankan.
3. Tidak ada batch yang dijalankan sebelum gate kelompoknya sendiri ditutup.
4. `migrationPlan.js`, `schemaManifest.js`, dan `databaseClient.js` tidak diubah pada tahap review ini.

### 10.4 Ketergantungan FK `orders` dan dua pendekatan urutan

`orders` bukan hanya bergantung pada identity dan services. Tabel ini memiliki empat kandidat parent:

| Kolom | Parent | Nullability | Konsekuensi |
|---|---|---|---|
| `orders.customer_id` | `users` | NOT NULL | `users` harus ada sebelum order dibuat |
| `orders.service_id` | `services` | NOT NULL | `services` harus ada sebelum order dibuat |
| `orders.driver_id` | `drivers` | NULL | Parent tetap harus ada untuk FK. Null berarti driver belum ditetapkan. |
| `orders.promo_id` | `promos` | NULL | Parent tetap harus ada untuk FK. Null berarti order tanpa promo. |

Dua pendekatan konseptual:

| Pendekatan | Urutan | Kelebihan | Kekurangan dan risiko |
|---|---|---|---|
| Semua parent lebih dulu | `users` lalu `drivers`, `services`, dan `promos`, kemudian `orders` | Semua FK dideklarasikan saat `CREATE TABLE`. Integritas referensial berlaku sejak baris pertama. | Gate `drivers` dan `promos` memblokir pembuatan `orders`. Jalur kritis lebih panjang. Nullable `driver_id` dan `promo_id` tidak menghapus kebutuhan parent. |
| FK bertahap | `orders` dibuat dengan FK `customer_id` dan `service_id`; `driver_id` dan `promo_id` menjadi kolom ber-index; FK keduanya ditambahkan pada migration terpisah setelah parent tersedia | `orders` dapat dibuat lebih awal dan cocok dengan kolom nullable | Ada jendela tanpa integritas referensial. Nilai orphan dapat masuk. `ALTER TABLE` dapat gagal jika data lama tidak valid. MySQL DDL tidak transaksional sehingga kegagalan parsial harus ditangani manual. |

Dampak terhadap migration:

1. Pada pendekatan semua parent lebih dulu, urutan wajib menghormati `drivers.user_id` ke `users` dan `orders` ke seluruh parent. Satu parent yang belum disetujui menunda seluruh kelompok order.
2. Pada pendekatan FK bertahap, migration penambahan FK harus berjalan setelah data dibersihkan dan divalidasi. Migration ini tidak boleh dijalankan sebelum parent ada dan gate-nya ditutup.
3. `driver_id` dan `promo_id` yang nullable tidak boleh diisi nilai placeholder. Null berarti relasi belum ada, bukan izin memakai ID yang tidak valid.
4. MySQL tidak mendukung DDL transaksional. Setiap langkah harus dapat diperiksa ulang dan tidak boleh mengandalkan rollback otomatis.

Laporan ini tidak memilih salah satu pendekatan. Pilihan akhir menunggu TD-16, TD-12, TD-13, TD-34, CR001-TBD-07, dan CR001-TBD-10. Jika pendekatan FK bertahap dipilih, validasi data dan urutan migration wajib disetujui sebelum eksekusi.

### 10.5 Ketergantungan `promo_redemptions`

`DATABASE.md` menuliskan `promo_redemptions` sebagai tabel proposed dengan `promo_id` FK, `customer_id` FK ke `users`, dan `order_id` FK ke `orders`. Definisi ini belum final, tetapi dependency konseptualnya dapat diperiksa sekarang.

| Kolom | Parent | Konsekuensi |
|---|---|---|
| `promo_id` | `promos` | `promos` harus ada sebelum FK redemption dibuat |
| `customer_id` | `users` | `users` harus ada sebelum FK redemption dibuat |
| `order_id` | `orders` | `orders` harus ada sebelum FK redemption dibuat |

Jika dependency aktual sesuai definisi di atas, urutan konseptual yang perlu dievaluasi adalah `users` bersama parent lain terlebih dahulu, lalu `promos` sebelum FK `orders.promo_id`, kemudian `orders` sebelum FK `promo_redemptions.order_id`, dan `promo_redemptions` setelah FK ke `promos`, `orders`, serta `users` dapat dipenuhi. Urutan itu hanya bahan evaluasi, bukan urutan final atau nomor batch baru. Tiga ketentuan penting:

1. `promo_redemptions` tidak harus dibuat bersamaan dengan `promos`. Tabel redemption tetap BLOCKED/GATED sebagai proposed CR-001 pada batch 0005, meskipun `promos` sudah tersedia; tabel itu bukan DEFERRED pada manifest.
2. Gate redemption tetap harus dipenuhi sebelum tabel dibuat. CR001-TBD-07 mengatur rules Promo; TD-16 dan TD-17 mengatur schema serta teknologi/migration; CR001-TBD-08 berlaku bila redemption berinteraksi dengan pembayaran. CR001-TBD-10 mengatur fase aktivasi dan terdaftar sebagai gate batch saat ini, tetapi bukan pengganti keputusan struktur maupun rules.
3. Menjadi scope produk tidak berarti boleh diaktifkan secara operasional. `promos` menunggu rules dan keputusan schema; `promo_redemptions` tetap BLOCKED/GATED sampai gate pembuatan tabel dan aktivasi yang berlaku dipenuhi.

Urutan `promos` sebelum FK `orders.promo_id` juga bergantung pada keputusan Bagian 10.4. Jika `orders` dibuat lebih dulu dengan `promo_id` nullable tanpa FK, FK ke `promos` baru dapat ditambahkan setelah `promos` tersedia dan data lama divalidasi. `promo_redemptions` tidak boleh dibuat sebelum ketiga parent (`promos`, `orders`, `users`) dan rules redemption siap.

---

## 11. Rekomendasi Urutan Berikutnya

1. Pemilik meninjau dokumen ini dan menyatakan keputusan tertulis untuk TD-17 dan tipe uang.
2. Pemilik menetapkan status TD-16 per kelompok: mana yang disetujui, mana yang tetap kondisional, mana yang tetap diblokir.
3. Pemilik menutup atau menetapkan lingkup TD-19, TD-21, TD-27, dan TD-36 untuk pekerjaan 7C.
4. Tim menyusun data dictionary final per tabel yang sudah disetujui, tanpa DDL dan tanpa migration.
5. Tim meninjau usulan pemisahan batch konseptual pada Bagian 10.3 serta dependency FK `orders` dan `promo_redemptions` pada Bagian 10.4 dan Bagian 10.5, lalu memverifikasi urutan, nullability, dan gate per kelompok.
6. Tim mengaudit `requiredGates` per batch dan status per tabel, termasuk `service_pricing_versions` dan `payment_attempts` yang tetap deferred.
7. Setelah persetujuan tercatat, dependency `mysql2` dan migration tool ditambahkan pada fase implementasi yang sah.
8. Batch pertama yang disetujui dibuat dan diuji apply from zero di MySQL terisolasi dengan data sintetis.
9. Kelompok atau batch berikutnya dikerjakan hanya setelah gate masing-masing ditutup.
10. Backup, restore drill, dan prosedur rollback disiapkan sebelum staging.
11. Review keamanan, privasi, dan performa dilakukan sebelum batch production pertama.

Urutan ini bukan izin eksekusi. Langkah 7 sampai 11 berada di luar Phase 7C-Review.

---

## 12. Matriks Keputusan Pemilik

Bagian ini mencatat keputusan pemilik yang sudah disampaikan dan keputusan yang masih menunggu. Persetujuan hanya berlaku untuk ID serta batas yang dinyatakan secara eksplisit; keputusan lain tetap menunggu persetujuan.

### Owner Decision Record

Keputusan berikut dicatat dari persetujuan pemilik yang disampaikan dalam percakapan pada 13 Desember 2026. Catatan ini tidak mengubah register gate, manifest, atau status TBD di dokumen lain.

| ID | Keputusan yang dicatat | Status | Batas persetujuan |
|---|---|---|---|
| TD17-02 | Driver database `mysql2` Promise API | **APPROVED** | Pilihan teknologi saja; dependency belum dipasang dan koneksi database tidak diaktifkan. |
| TD17-03 | Repository tipis dengan raw SQL terparameterisasi | **APPROVED** | Tidak memberi izin membuat schema atau mengimplementasikan query domain. |
| TD17-04 | Tidak menggunakan ORM pada tahap ini | **APPROVED** | Tidak menutup keputusan teknis lain. |
| TD17-05 | Umzug sebagai migration tool utama; dbmate tetap alternatif | **APPROVED** | Tool belum dipasang dan migration belum boleh dijalankan. |
| TD17-06 | Migration bernomor empat digit, immutable, checksum SHA-256 | **APPROVED** | Standar migration saja; tidak mengizinkan DDL atau migration. |
| TD17-07 | Rollback untuk development; production forward-only | **APPROVED** | Prosedur backup/restore tetap menunggu TD-19. |
| TD17-08 | MySQL terisolasi dan data sintetis untuk menguji migration | **APPROVED — APPROACH ONLY** | Hanya pendekatan pengujian. Kebijakan formal data sintetis, pelabelan, penggunaan, dan pengisian dataset tetap TBD. |
| TD17-01 | MySQL 8.4 sebagai kandidat versi utama | **PENDING — ENVIRONMENT CONFIRMATION REQUIRED** | Versi server dan lingkungan target belum dikonfirmasi. |
| MONEY-01 | `DECIMAL(12,2)`, string desimal pada API, tanpa FLOAT/DOUBLE | **APPROVED** | Rekomendasi tipe/serialisasi tidak mengizinkan DDL sebelum TD-16. |
| MONEY-02 | Pembulatan `HALF_UP` pada batas transaksi | **APPROVED** | Tidak menetapkan formula tarif, komisi, diskon, atau nilai bisnis. |
| MONEY-03 | Formula tarif, komisi, dan diskon | **TBD** | Menunggu keputusan bisnis yang berwenang, termasuk TD-11 dan TD-15. |

Persetujuan TD17-02 sampai TD17-08 tidak berarti dependency boleh dipasang, database boleh diaktifkan, atau migration boleh dijalankan. TD-16 dan gate terkait tetap wajib disetujui sebelum DDL. Persetujuan MONEY-01/02 juga tidak membuka TD-16, TD-11, TD-15, TD-19, TD-34, CR001-TBD, atau gate lain.

### 12.1 Paket keputusan teknis TD-17

| ID keputusan | Keputusan | Jenis keputusan | Status persetujuan | Batas / hal yang masih menunggu |
|---|---|---|---|---|
| TD17-01 | MySQL 8.4 kandidat utama | Teknis dan lingkungan | **PENDING — ENVIRONMENT CONFIRMATION REQUIRED** | Konfirmasi server/lingkungan target belum ada; DDL tetap tertutup. |
| TD17-02 | Driver `mysql2` Promise API | Teknis | **APPROVED** | Dependency belum dipasang. |
| TD17-03 | Repository tipis dengan raw SQL terparameterisasi | Teknis | **APPROVED** | Tidak mengesahkan implementasi query atau schema. |
| TD17-04 | Tidak menggunakan ORM pada tahap ini | Teknis | **APPROVED** | Dapat ditinjau ulang melalui keputusan berikutnya. |
| TD17-05 | Umzug sebagai tool utama; dbmate sebagai alternatif | Teknis | **APPROVED** | Tool belum dipasang; migration belum boleh dijalankan. |
| TD17-06 | Versioning empat digit, immutable, checksum SHA-256 | Teknis | **APPROVED** | Tidak mengizinkan pembuatan atau penerapan migration. |
| TD17-07 | Rollback development; production forward-only | Teknis dan operasional | **APPROVED** | Backup/restore tetap bergantung TD-19. |
| TD17-08 | Pengujian migration dengan MySQL terisolasi dan data sintetis | Teknis | **APPROVED — APPROACH ONLY** | Kebijakan formal data sintetis tetap TBD. |

### 12.2 Tipe uang

| ID keputusan | Keputusan | Jenis keputusan | Status persetujuan | Batas / hal yang masih menunggu |
|---|---|---|---|---|
| MONEY-01 | `DECIMAL(12,2)`, string desimal di API, tanpa FLOAT/DOUBLE | Teknis | **APPROVED** | DDL tetap menunggu TD-16; nilai/formula bisnis tidak ditetapkan. |
| MONEY-02 | Pembulatan `HALF_UP` pada batas transaksi | Teknis | **APPROVED** | Tidak menetapkan formula tarif, komisi, diskon, atau nilai bisnis. |
| MONEY-03 | Formula tarif, komisi, dan diskon | Bisnis | **TBD** | Menunggu keputusan berwenang, termasuk TD-11 dan TD-15; jangan mengisi angka default. |

### 12.3 Status kelompok TD-16

| ID keputusan | Rekomendasi | Jenis keputusan | Persetujuan yang diperlukan | Konsekuensi jika belum disetujui |
|---|---|---|---|---|
| CUS-01 | Rekomendasi konseptual: Customer menggunakan entitas `users`, bukan tabel customer baru; RECOMMENDED FOR APPROVAL hanya untuk keputusan ini | Struktur data konseptual | Pemilik teknis | Tidak memberi izin membuat seluruh tabel fisik `users`; struktur identitas dan akses tetap CONDITIONAL pada IDN-01 dan gate terkait. Persetujuan Customer tidak memutus metode login, OTP, kredensial, sesi/token, nullability, permission, retensi, atau penghapusan akun. |
| NOTIF-01 | Struktur notifikasi in-app, status RECOMMENDED FOR APPROVAL; kanal eksternal tetap TD-18 | Struktur data dan produk | TD-16, TD-17, TD-18; TD-19 untuk retensi isi sebelum penggunaan produksi; pemilik teknis dan produk | Rekomendasi hanya untuk struktur penyimpanan in-app. Push/SMS belum aktif; retensi sesuai kategori isi tetap TD-19. |
| IDN-01 | Identitas dan akses, status CONDITIONAL; policy konseptual TD-08/09 dicatat disetujui pada Revision 9 | Bisnis dan teknis | TD-08/09 tetap gate implementasi; TD-16, TD-17, TD-19/28 untuk schema/retensi/penghapusan, TD-29 untuk akses; pemilik teknis | Akun, OTP, sesi, dan akses belum dapat dibangun hanya dari persetujuan konseptual |
| DRV-01 | Driver dan kendaraan, status CONDITIONAL | Produk dan teknis | TD-16/17/36; TD-19 untuk dokumen, lokasi, dan earnings; TD-27 hanya `driver_documents`; TD-28 hanya privasi `driver_locations`; TD-37 lifecycle lokasi | Verifikasi dokumen, kendaraan, dan lifecycle lokasi belum dapat dibangun |
| SVC-01 | Layanan dan tarif, status CONDITIONAL | Bisnis dan teknis | TD-11 | Katalog dapat dibuat, tarif tidak |
| ORD-01 | Order dan matching, status CONDITIONAL | Produk dan teknis | TD-11, TD-12, TD-13, TD-16, TD-17; TD-19 untuk retensi/backup/pemulihan order dan histori | Aturan order belum dapat digunakan secara operasional |
| PAY-01 | Payment, status CONDITIONAL; status kelompok berlaku pada `payments`, sedangkan `payment_attempts` tetap DEFERRED | Keuangan dan teknis | `payments`: TD-14, TD-16, TD-17, TD-34; TD-19 untuk retensi finansial; `payment_attempts`: TD-16 (struktur), TD-17 (teknologi/migration), TD-34 (integrasi digital), CR001-TBD-08 (detail teknis), TD-19 untuk retensi. Semua fungsi berbeda. | Belum ada implementasi payment final; gate tiap tabel tetap terpisah |
| COM-01 | Komisi, status CONDITIONAL | Keuangan | TD-15, TD-16, TD-17, TD-19 | Nilai pendapatan tidak boleh diisi; retensi finansial masih TBD |
| PRM-01 | Promo, status CONDITIONAL; `promo_redemptions` BLOCKED/GATED, bukan DEFERRED | Produk dan bisnis | `promos`: TD-16/17 dan CR001-TBD-07; CR001-TBD-10 untuk aktivasi. `promo_redemptions`: TD-16/17/19, CR001-TBD-07; CR001-TBD-08 bila interaksi pembayaran; CR001-TBD-10 sesuai gate batch | Promo belum boleh digunakan atau diaktifkan sebelum gate yang relevan ditutup |
| AUD-01 | Audit log, status CONDITIONAL | Keamanan dan teknis | TD-16/17; TD-19 untuk retensi/legal hold; TD-29 untuk pembaca; TD-27 hanya bila event akses file termasuk dalam log | Append-only belum dapat dijamin penuh |
| MRC-01 | Merchant dan menu, status BLOCKED | Produk | CR001-TBD-01, CR001-TBD-02 | Layanan FOOD belum dapat dioperasikan |
| DLV-01 | Delivery, status BLOCKED | Produk, keamanan, hukum | CR001-TBD-03/04/11, TD-16/17; TD-19 untuk retensi kategori kiriman/bukti; TD-27/28 untuk media privat dan privasi/akses sesuai cakupan; pemetaan gate retensi bukti tetap BLOCKED | Bukti kirim dan data barang belum terlindungi |
| RAT-01 | Owner Review dicatat pada Revision 8: `ratings` DEFERRED/`INACTIVE_MVP`, tidak masuk batch migration; `complaints` CONDITIONAL, tetap di batch 0003 | Produk dan dukungan | `ratings`: tetap DEFERRED; bila diajukan kembali TD-16/19/21. `complaints`: TD-21 (lifecycle), TD-19 (retensi), TD-29 (akses), TD-16 (struktur), dan TD-17 (teknologi/migration) | `complaints` belum boleh digunakan sampai seluruh lima gate tersebut terpenuhi. Status rating tidak mengubah status atau batch tabel pengaduan. |

Baris di atas adalah status kelompok. Persetujuan kelompok tidak menaikkan `service_pricing_versions`, `payment_attempts`, `ratings`, atau `promo_redemptions` dari status tabelnya. Matriks per tabel ada di Bagian 5.2. `promo_redemptions` tetap berada di batch 0005 dan tertahan gate CR-001; dependency konseptualnya dijelaskan di Bagian 10.5 tanpa menetapkan urutan final.

### 12.4 Keputusan lingkungan MySQL

| ID keputusan | Rekomendasi | Jenis keputusan | Persetujuan yang diperlukan | Konsekuensi jika belum disetujui |
|---|---|---|---|---|
| ENV-01 | Konfirmasi versi server, dukungan resmi, kompatibilitas driver, hosting, dan lingkungan kampus | Lingkungan dan operasional | Pemilik infrastruktur | Versi final tidak dapat ditetapkan dan rencana deployment belum dapat disusun |
| ENV-02 | Konfirmasi lingkungan test terisolasi untuk migrasi | Lingkungan dan operasional | Pemilik infrastruktur | Migration testing belum boleh dijalankan |
| ENV-03 | Konfirmasi lokasi penyimpanan backup dan prosedur restore | Operasional dan keamanan | Pemilik infrastruktur dan keamanan | Tidak ada jalur pemulihan yang disetujui |

### 12.5 Keputusan bisnis dan keamanan yang masih TBD

| ID keputusan | Rekomendasi | Jenis keputusan | Persetujuan yang diperlukan | Konsekuensi jika belum disetujui |
|---|---|---|---|---|
| TD-08 | Policy konseptual identitas/OTP disetujui pada Bagian 12.6; provider, legal/privacy, schema dan implementasi tetap TBD | Bisnis dan teknis | Produk, backend, keamanan, hukum sesuai isu | Keputusan konseptual tidak menyetujui nullability/schema, provider/kontrak, atau integrasi OTP; channel produksi tetap nonaktif |
| TD-09 | Policy konseptual password/sesi/perangkat disetujui pada Bagian 12.6; detail keamanan, schema, permission dan implementasi tetap TBD | Keamanan dan teknis | Backend, keamanan, produk | Persetujuan policy tidak membuka gate TD-09, endpoint refresh/session, penyimpanan riwayat password, atau konfigurasi produksi |
| TD-11 | Tetap TBD: tarif | Bisnis | Manajemen dan keuangan | Tidak ada tarif yang boleh diisi |
| TD-12 | Tetap TBD: matching | Produk dan operasional | Produk dan operasi | Aturan penawaran belum final |
| TD-13 | Tetap TBD: state machine | Produk dan teknis | Produk dan backend | Transisi dan pembatalan belum final |
| TD-14 | Tetap TBD: konfirmasi Tunai | Operasional dan keuangan | Operasi dan keuangan | `PAID` tidak boleh diaktifkan otomatis |
| TD-15 | Tetap TBD: komisi | Keuangan | Manajemen dan keuangan | Pendapatan berstatus `PENDING_RULE` |
| TD-18 | Tetap TBD: provider dan pemetaan kanal notifikasi | Produk dan teknis | Produk dan keamanan | Push dan SMS belum boleh diaktifkan; pemetaan kanal belum final |
| TD-19 | Tetap TBD: retensi per kategori data, backup, restore, RPO, RTO | Hukum, keamanan, operasional | Pemilik proyek, keamanan, infrastruktur | Tabel/data yang tercantum pada pemetaan Bagian 8.1 belum boleh masuk penggunaan produksi tanpa kebijakan sesuai kategorinya; bukan semua tabel memakai retensi yang sama |
| TD-21 | Tetap TBD: rating dan pengaduan | Produk dan dukungan | Produk dan dukungan | Rating dan intake pengaduan tertutup |
| TD-23 | Tetap TBD: KPI Manager | Manajemen | Manajemen dan produk | Laporan Manager belum dapat didefinisikan |
| TD-27 | Tetap TBD: private storage | Keamanan dan infrastruktur | Backend, keamanan, infrastruktur | `driver_documents` dan media bukti belum boleh disimpan/diakses sebelum private storage disetujui; `audit_logs` hanya bila event akses file dicakup. Bukan gate universal seluruh audit log atau tabel Driver. |
| TD-28 | Tetap TBD: retensi dan privasi data | Privasi, keamanan, operasional | Pemilik proyek, keamanan, operasional | Berlaku pada privasi/lifecycle `driver_locations` dan retensi/penghapusan/anonimisasi `users` bersama TD-19; media bukti hanya sejauh sumber mendukung privasi/pembatasan akses. Tidak diperluas ke seluruh tabel Driver. |
| TD-29 | Tetap TBD: permission granular | Keamanan | Operasional dan keamanan | Matriks izin belum dapat diterapkan |
| TD-34 | Tetap TBD: payment digital | Produk, keuangan, teknis | Pemilik teknis dan keuangan | QRIS dan E-Wallet eksternal tetap tanpa integrasi |
| TD-36 | Tetap TBD: kendaraan aktif | Produk dan operasional | Produk, operasi, backend | Invariant kendaraan aktif belum ada |
| TD-37 | Tetap TBD: lifecycle lokasi | Produk dan keamanan | Produk dan keamanan | Tracking belum dapat dioperasikan |
| CR001-TBD-01..11 | Tetap TBD: lifecycle merchant, payment, integrasi, aktivasi, dan status order khusus | Produk dan teknis | Produk dan pemilik teknis | Batch CR-001 belum boleh dieksekusi |
| Refund, void, dispute | Tetap TBD: kebijakan pasca pembayaran | Keuangan dan hukum | Pemilik proyek | Tidak ada default kebijakan |
| Data sintetis | Kebijakan formal pelabelan, penggunaan, dan pengisian dataset tetap TBD; TD17-08 hanya menyetujui pendekatan database terisolasi dan data sintetis untuk pengujian migration | Kebijakan data | Pemilik proyek | Dataset uji formal belum disetujui; persetujuan pendekatan TD17-08 tidak mengesahkan kebijakan umum |

### 12.6 Owner Decision Record — TD-08 dan TD-09

Pemilik menyetujui ketentuan di bawah sebagai **OWNER-APPROVED CONCEPTUAL DECISIONS**. Persetujuan ini merekam policy produk dan keamanan yang disampaikan pemilik; bukan persetujuan schema, implementasi autentikasi, API, provider, konfigurasi produksi, dependency, atau gate. Ketentuan numerik yang dicantumkan adalah keputusan pemilik untuk policy ini, bukan nilai default untuk area lain.

#### OWNER-APPROVED CONCEPTUAL DECISIONS

**TD-08 — Identitas, registrasi, dan OTP**

- Kanal OTP yang disetujui secara konseptual: SMS, WhatsApp, dan email. Simulasi lokal tetap tersedia untuk pengembangan. Provider eksternal, biaya, kontrak, kredensial, konfigurasi, dan integrasi produksi belum disetujui.
- Nomor HP dan email wajib dicantumkan saat registrasi. Registrasi selesai setelah salah satu identitas berhasil diverifikasi; identitas lainnya tetap belum terverifikasi sampai proses verifikasi tersendiri berhasil.
- Nomor HP atau email boleh menjadi identitas login, tetapi hanya identitas yang telah diverifikasi dan tersedia pada akun yang dapat dipakai untuk login atau menjadi tujuan OTP. Tidak mengirim OTP ke identitas yang belum diverifikasi.
- Perubahan nomor HP diverifikasi dengan OTP ke nomor baru; perubahan email dengan OTP ke email baru. Identitas lama tetap aktif sampai identitas baru berhasil diverifikasi. Perubahan harus dicatat di `audit_logs` setelah akses dan retensi audit disetujui.
- OTP berlaku 5 menit, maksimum 5 percobaan verifikasi per OTP, sekali pakai. OTP baru membatalkan OTP sebelumnya untuk proses yang sama. Cooldown resend 60 detik; maksimum 5 permintaan per identitas per jam dan 10 per identitas per 24 jam, dengan pembatasan tambahan berdasarkan akun dan sumber permintaan.
- OTP tidak disimpan plaintext dan tidak ditulis ke log aplikasi. Penyimpanan hash harus memakai mekanisme aman dan akses dibatasi. Purge data kedaluwarsa tetap mengikuti TD-19.
- Pendekatan multi-provider disetujui secara konseptual: kanal dapat memiliki provider utama dan cadangan; kredensial memakai environment variable atau secret manager; failover hanya ke provider cadangan pada kanal yang sama; perpindahan kanal tidak otomatis tanpa pilihan pengguna; status kirim mengikuti konfirmasi provider. Nama dan konfigurasi provider tetap TBD.

**TD-09 — Metode autentikasi, password, sesi, dan keamanan akun**

- Pelanggan, Driver, Admin, dan Manajer menggunakan password + OTP. Nomor HP atau email terverifikasi dapat dipakai untuk login. OTP diminta pada setiap login baru, login dari perangkat/sesi baru, dan tindakan sensitif; sesi yang masih berlaku dan belum dicabut tidak meminta OTP berulang.
- Password minimum 8 karakter. Huruf besar, huruf kecil, angka, dan simbol didukung tanpa kewajiban menggabungkan semua jenis. Password umum atau mudah ditebak ditolak. Lima password terakhir tidak dapat dipakai ulang.
- Algoritma hash password yang dipilih pemilik adalah Argon2id. Riwayat password hanya untuk validasi keamanan dan tidak dapat dilihat pengguna atau Admin. Tidak ada kewajiban mengganti password berkala. Reset/perubahan password memerlukan OTP, mencabut semua sesi aktif, dan mengirim notifikasi keamanan.
- Sesi berakhir setelah 30 menit tidak aktif atau maksimal 7 hari; aktivitas memperbarui batas tidak aktif. Logout mencabut sesi terkait. Pengguna dapat mencabut sesi perangkat lain. Jika batas perangkat tercapai, login baru ditolak sementara dan pengguna memilih sesi lama yang dicabut; sistem tidak mengeluarkan perangkat lama otomatis.
- Batas perangkat: Pelanggan 3; Driver 1; Admin 1; Manajer 1. Pergantian perangkat Driver memerlukan autentikasi ulang password + OTP.
- Sistem memberi notifikasi login dari perangkat baru dan menyediakan riwayat login bagi pemilik akun serta pihak berwenang. Riwayat mencakup waktu, jenis perangkat, aplikasi/browser, perkiraan lokasi hanya bila tersedia dan diizinkan, serta status login. Deteksi kegagalan login berulang/pola tidak biasa dapat membatasi login sementara. Lima kegagalan password berturut-turut membatasi login 15 menit. OTP tetap maksimum 5 percobaan per OTP. Pengguna diberi informasi pemulihan akses.
- OTP ulang diperlukan untuk perubahan password, perubahan nomor HP/email, penghapusan akun, pencabutan seluruh sesi, dan pemulihan akun; berlaku 5 menit, maksimum 5 percobaan, sekali pakai.
- Penghapusan akun dapat diajukan dengan password + OTP. Akun dinonaktifkan selama peninjauan 30 hari dan pengajuan dapat dibatalkan selama periode itu dengan password + OTP. Setelah itu data dihapus atau dianonimkan sesuai kewajiban retensi/hukum; data transaksi yang wajib disimpan tidak langsung dihapus. Setelah penghapusan selesai, pembatalan biasa tidak tersedia.
- Pemulihan akun memerlukan pemeriksaan identitas tambahan; nama atau nomor identitas saja tidak cukup. Admin hanya membantu lewat prosedur resmi dengan akses terbatas, tidak dapat melihat password/OTP, dan pemulihan harus diperiksa serta disetujui sebelum akun dibuka. Setelah disetujui, seluruh sesi lama dicabut, pengguna membuat password baru dan melakukan verifikasi ulang, serta seluruh proses dicatat di audit log.
- Admin dapat menonaktifkan akun sementara jika ada indikasi penyalahgunaan. Admin tidak boleh melihat password/OTP atau mengubah nomor HP/email secara langsung. Tindakan perlu alasan dan audit log. Pengaktifan kembali hanya untuk Admin dengan izin khusus, alasan tercatat, dan dapat mensyaratkan verifikasi ulang pengguna. RBAC disetujui secara konseptual; Admin wajib password + OTP dan OTP ulang untuk tindakan keamanan berisiko tinggi, perubahan hak akses, serta pengaturan keamanan penting.
- Manajer tetap Read-Only: hanya melihat informasi akun dan status operasional yang diperlukan untuk laporan. Manajer tidak boleh mengubah, menonaktifkan/mengaktifkan akun, mereset password, atau mengakses OTP. Login memakai password + OTP; OTP ulang tidak diperlukan untuk membaca laporan.

#### TECHNICAL RECOMMENDATIONS

- `TECHNICAL_PLAN.md` mengusulkan pola adapter `OtpProvider`; pola adapter konsisten dengan multi-provider konseptual, tetapi tidak memilih provider atau mengaktifkan integrasi. Simulasi lokal hanya untuk pengembangan.
- Rancangan endpoint auth, tabel `users`/`otp_challenges`/`user_sessions`, token, hash challenge, penyimpanan sesi, dan mekanisme password history yang tertulis pada `API_SPECIFICATION.md`, `DATABASE.md`, atau `TECHNICAL_PLAN.md` tetap usulan. Gunakan Owner Decision Record ini sebagai policy konseptual saat dokumen teknis kelak direkonsiliasi; jangan perlakukan sketsa lama sebagai persetujuan schema atau izin implementasi.
- Tidak ada rekomendasi baru tentang provider, protokol, format token, detail algoritme hash OTP, penyimpanan perangkat, atau struktur tabel yang ditetapkan dalam revisi ini.

#### OPEN ISSUES / TBD

1. Nama provider SMS, WhatsApp, dan email; provider utama/cadangan per kanal; biaya dan mekanisme pembayaran; kontrak, kredensial, konfigurasi, dan integrasi produksi.
2. Legal, privasi, persetujuan pengguna, dan kepatuhan pengiriman pesan untuk setiap kanal.
3. Retensi/purge OTP dan riwayat login serta retensi audit menurut kategori — TD-19. Batas 30 hari adalah masa peninjauan penghapusan akun, bukan durasi retensi universal.
4. Kebijakan privasi dan izin untuk lokasi perkiraan pada riwayat login — TD-28. Lokasi hanya boleh dicatat bila tersedia dan penggunaan diizinkan; keputusan ini tidak mengaktifkan pelacakan lokasi.
5. Permission terperinci, pemilik izin khusus pengaktifan akun, pembatasan pembaca riwayat login, dan kebutuhan MFA — TD-29 serta model peran/provisioning TD-10/TD-26.
6. Desain fisik, nullability, indeks, constraint, dan lifecycle tabel `users`, `otp_challenges`, serta `user_sessions` — TD-16. Syarat konseptual kedua identitas wajib tidak berarti kolom sudah disetujui secara fisik.
7. Database dan migration — TD-17; TD17-01 tetap PENDING — ENVIRONMENT CONFIRMATION REQUIRED. Persetujuan TD17-02 sampai TD17-08 tidak membuka TD-16 atau implementasi.
8. Detail keamanan/configuration produksi, proteksi secret, session/device identifiers, penyimpanan lima password terdahulu, implementasi rate limit lintas sumber, serta prosedur pemulihan bila seluruh kanal kontak tidak dapat diakses.
9. Provider/pemetaan kanal notifikasi keamanan dan login — TD-18. Notifikasi password/login tidak mengaktifkan kanal push/SMS/email atau provider.
10. API_SPECIFICATION.md dan TECHNICAL_PLAN.md masih memuat bahasa lama bahwa kanal, jenis identitas, expiry, strategi sesi atau provider belum ditetapkan; beberapa bagian membolehkan Argon2id atau bcrypt dan menandai refresh sebagai Proposed. Itu adalah konflik dokumentasi yang harus disinkronkan melalui revisi dokumen berwenang. Keputusan Owner Revision 9 memilih Argon2id secara konseptual dan menetapkan policy yang tercantum di atas, tetapi tidak mengubah dokumen-dokumen tersebut atau kontrak API.
11. Pendaftaran publik Admin/Manajer tidak disetujui. Kebijakan login untuk empat role tidak memberi izin membuat akun publik atau mengubah model satu/multi-role TD-26.
12. TD-34 hanya untuk integrasi pembayaran digital dan tidak diubah/dipenuhi oleh keputusan autentikasi. Tidak ada provider pembayaran atau transaksi uang nyata yang diaktifkan.

#### IMPLEMENTATION GATES STILL BLOCKED

- TD-08 dan TD-09 tetap gate domain untuk batch 0001 serta autentikasi/API pada fase berikutnya. Keputusan policy konseptual tidak berarti gate ini ditutup; provider/konfigurasi, keamanan produksi, dan implementasi tetap TBD.
- TD-16 tetap menghalangi seluruh DDL, termasuk schema identitas, OTP, sesi, audit, password history, dan constraint/nullability.
- TD-17 tetap menghalangi seluruh DDL/migration; TD17-01 masih menunggu konfirmasi lingkungan.
- TD-19 tetap diperlukan untuk retensi/purge OTP, sesi, riwayat login, audit, dan penghapusan akun sesuai kategori. TD-28 tetap diperlukan untuk privasi data lokasi perkiraan bila digunakan.
- TD-29 serta TD-10/TD-26 tetap menahan penerapan permission, role/provisioning, dan hak istimewa Admin. Manager tetap Read-Only.
- TD-18 tetap menghalangi aktivasi provider/kanal notifikasi eksternal. Provider OTP produksi juga belum dipilih atau diaktifkan.
- Tidak ada schema/DDL, migration, dependency, endpoint auth, OTP sungguhan, database, atau koneksi yang dibuat/diaktifkan melalui keputusan ini. Seluruh gate yang belum disetujui tetap tertutup.

---

## 13. Daftar File yang Dibuat atau Diubah

| File | Jenis | Status |
|---|---|---|
| `documentation/PHASE_7C_REVIEW_DECISION_RESOLUTION_REPORT.md` | Dokumen review dan keputusan | Sudah ada sebagai file untracked pada baseline; direvisi pada Phase 7C-Review Revision 1 sampai Revision 9 |

Catatan historis Revision 6: revisi itu hanya mengubah isi dokumen target. Untuk perubahan Revision 9, lihat riwayat validasi Revision 9 di bawah.

---

## 14. Konfirmasi Batas Pekerjaan

| Batas | Status |
|---|---|
| SQL DDL dibuat atau diubah | Tidak |
| Migration atau seed dibuat | Tidak |
| Dependency dipasang | Tidak |
| `package.json` atau lockfile diubah | Tidak |
| `schemaManifest.js`, `migrationPlan.js`, `databaseClient.js`, `constants.js` diubah | Tidak |
| `DB_ENABLED` diaktifkan | Tidak |
| `.env` dibuat | Tidak |
| Koneksi MySQL dibuat | Tidak |
| Query, migration, backup, atau restore dijalankan | Tidak |
| Auth, API domain, atau integrasi frontend diimplementasikan | Tidak |
| Gate register atau status approval pada source diubah | Tidak; Owner Decision Record TD-17, MONEY, TD-08 dan TD-09 hanya dicatat pada dokumen ini |
| Perubahan worktree pengguna dihapus atau direset | Tidak |
| Worktree diasumsikan bersih | Tidak. Kondisi awal dicatat dan dipertahankan |

Validasi akhir:

- Baseline aktual sebelum Revision 6: `git status --short --untracked-files=all` berjumlah **405 entri**. Daftar lengkap disimpan di luar repository pada `C:\Users\babah\AppData\Local\Temp\oje-online-phase7c-rev6-status-before.txt`; target sudah `??` (untracked), 92.604 byte, SHA-256 `C70B5FBADBBA5EDDD7D43FFE988906937D778AD3567D3944243FF13696DDF8EA`.
- Salinan isi baseline target disimpan di luar repository pada `C:\Users\babah\AppData\Local\Temp\oje-online-phase7c-rev6-target-baseline.md` untuk pembandingan langsung. Baseline ini mengoreksi angka 154 yang tercatat dalam riwayat lama karena perintah saat ini memasukkan seluruh path untracked.
- Sesudah Revision 6, `git status --short --untracked-files=all` berjumlah **405 entri** dan daftar status/path identik dengan baseline (perbandingan menghasilkan nol perbedaan). Target tetap untracked. Ukuran target sesudah revisi **102.181 byte**; SHA-256 sesudah revisi dilaporkan bersama hasil audit akhir setelah penulisan final. Salinan baseline dibandingkan langsung dengan isi revisi; `git diff` biasa tidak dipakai sebagai satu-satunya bukti karena target untracked.
- Snapshot pembanding worktree dan laporan ini tidak menggantikan atau menghapus perubahan yang sudah ada. Tidak ada reset, clean, stash, revert, atau penghapusan.

### Revision 7 - Internal Consistency Repair

1. TD-28 ditambahkan ke tabel keputusan Bagian 8 sesuai status TBD pada register kanonis dan Bagian 12.5. Hitungan tetap **17 TD TBD** karena keputusan itu sudah termasuk dalam daftar hitung Revision 6; TD-17 tetap dicatat terpisah sebagai persetujuan parsial dan TD17-01 tetap PENDING - ENVIRONMENT CONFIRMATION REQUIRED.
2. TD-27 pada baris `audit_logs` Bagian 5.2 kini bersyarat hanya jika event audit mencakup akses file atau objek privat. Ini selaras dengan pemetaan kategori dan bagian lain.
3. Status akhir paling bawah kini identik dengan status pada header, termasuk tanda baca.

Keputusan yang masih TBD/BLOCKED tetap mengikuti daftar Bagian 8, 9, 10, dan 12. Konflik CR001-TBD-06 untuk bukti pengiriman tetap BLOCKED. TD17-02 sampai TD17-08 serta MONEY-01/02 tetap APPROVED sesuai batas Owner Decision Record; MONEY-03 tetap TBD. Phase 7C implementation tetap BLOCKED.

Validasi Revision 7: sebelum dan sesudah tugas, `git status --short --untracked-files=all` berjumlah 405 entri dengan daftar path/status identik. Target tetap untracked pada kedua kondisi dan hanya isi target yang diedit dalam tugas ini; tidak ada path lain ditambahkan, dihapus, atau berubah status. Source code, schema, migration, dependency, database, frontend, konfigurasi, dan gate tidak diubah.

### Revision 8 - Owner Review TD-16 Decision Record

1. Dicatat bahwa `ratings` berstatus **DEFERRED / `INACTIVE_MVP`** dan tidak termasuk batch migration. Rating tidak diaktifkan oleh keputusan Owner Review ini.
2. Dicatat bahwa `complaints` berstatus **CONDITIONAL**, bukan DEFERRED, dan tetap berada pada batch 0003. `complaints` belum boleh digunakan sebelum TD-21, TD-19, TD-29, TD-16, dan TD-17 terpenuhi; fungsi gate tersebut tetap berbeda.
3. Klasifikasi TD-16 13 kelompok dan seluruh keputusan lain yang belum disetujui tetap sesuai Revision 7. Pencatatan RAT-01 bukan persetujuan umum schema, DDL, atau implementasi.

Validasi Revision 8: baseline sebelum revisi berjumlah 406 entri worktree; target laporan sudah berstatus untracked. Setelah revisi, status/path baseline selain target harus tetap identik dan hanya isi target yang berubah. Tidak ada source code, manifest, migration plan, dependency, konfigurasi, database, atau gate yang diubah.

### Revision 9 - Owner Decision Record TD-08 dan TD-09

1. Mencatat seluruh policy konseptual yang diberikan pemilik untuk TD-08 (identitas, registrasi, kanal/aturan OTP, provider secara konseptual) dan TD-09 (password, autentikasi empat role, sesi/perangkat, keamanan akun, tindakan sensitif, pemulihan, penghapusan akun, Admin, dan Manajer) pada Bagian 12.6.
2. Memisahkan OWNER-APPROVED CONCEPTUAL DECISIONS, TECHNICAL RECOMMENDATIONS, OPEN ISSUES / TBD, dan IMPLEMENTATION GATES STILL BLOCKED. Nama/biaya/provider, legal/privacy, retensi, skema fisik, permission terperinci, keamanan produksi, serta detail recovery yang belum diputuskan tidak diisi dengan asumsi.
3. Menyelaraskan catatan kelompok identitas, customer, gate batch 0001, gate TD-08/09, daftar keputusan terbuka, dan status akhir. TD-16, TD-17 (termasuk TD17-01), TD-19, TD-28, TD-29, TD-10/26, TD-18, dan TD-34 tetap berlaku sesuai fungsinya; keputusan konseptual tidak membuka gate implementasi.
4. Konflik dokumentasi lama pada `API_SPECIFICATION.md`/`TECHNICAL_PLAN.md` dicatat sebagai OPEN ISSUE untuk sinkronisasi terpisah. Source dan dokumen lain tidak diubah.

Validasi Revision 9: `git status --short --untracked-files=all` berjumlah **406 entri** sebelum dan sesudah revisi. Target tetap berstatus untracked; daftar status/path selain target identik dengan baseline. Hanya isi laporan target yang diubah pada tugas ini; tidak ada source code, schema, migration, dependency, konfigurasi, database, frontend, atau gate yang berubah.

---

## Status Akhir — Revision 9

**OWNER DECISIONS TD-08 AND TD-09 RECORDED — PHASE 7C IMPLEMENTATION STILL BLOCKED**

Revision 9 adalah revisi terbaru. Audit mengonfirmasi `payment_attempts` tetap DEFERRED pada manifest dengan gate terpisah TD-16, TD-17, TD-34, dan CR001-TBD-08. `promo_redemptions` tetap BLOCKED/GATED sebagai proposed CR-001 di batch 0005, bukan DEFERRED. Dependency konseptual `users`, `promos`, dan `orders` sebelum FK `promo_redemptions` dijelaskan pada Bagian 10.5.

Definisi CR001-TBD-06 sampai CR001-TBD-11 tetap sesuai register kanonis: 06 pembatalan/biaya/refund/sengketa per layanan; 07 rules Promo; 08 detail teknis payment dan interaksi Promo; 09 integrasi pihak ketiga; 10 fase operasi dan aktivasi; 11 status order khusus serta peran merchant. Konflik 12, termasuk konflik pemetaan retensi bukti kirim, dicatat pada Bagian 8.3 dan Bagian 9; bagian yang tidak terverifikasi tetap BLOCKED.

Revision 5 mencatat TD17-02 sampai TD17-08 APPROVED sesuai batas yang tercatat; TD17-08 berstatus APPROVED - APPROACH ONLY. TD17-01 tetap PENDING - ENVIRONMENT CONFIRMATION REQUIRED. MONEY-01 dan MONEY-02 APPROVED; MONEY-03 tetap TBD. Persetujuan ini tidak mengesahkan kebijakan umum data sintetis, formula bisnis, DDL, dependency, database, atau migration.

TD-19 tetap TBD dan dipetakan per kategori data, bukan sebagai gate DDL universal; konflik sumber bukti pengiriman tetap tercatat dan bagian itu BLOCKED. TD-27 hanya mencakup private storage `driver_documents`/media bukti dan event akses file audit secara kondisional. TD-28 dipetakan pada privasi lokasi, penghapusan/anonimisasi `users` bersama TD-19, dan media bukti sejauh didukung sumber.

Klasifikasi TD-16 tetap 13 kelompok: 2 RECOMMENDED FOR APPROVAL, 8 CONDITIONAL, 2 BLOCKED, 1 DEFERRED, dan 0 TBD. Terdapat 17 ID TD yang masih memiliki bagian/gate terbuka; TD-08/09 memiliki keputusan konseptual parsial pada Revision 9, sedangkan implementasi dan dependensi tersisa tetap gated. TD-17 terpisah sebagai persetujuan parsial dengan TD17-01 pending konfirmasi lingkungan. MONEY-01/02 approved dan MONEY-03 TBD. Rekomendasi Customer hanya menyangkut entitas konseptual `users`; bukan izin membuat seluruh tabel fisik atau menyetujui autentikasi. Gate TD-16, TD-19, TD-34, CR001-TBD, serta gate lain yang belum disetujui tetap tertutup. Tidak ada implementasi database.

Owner Review RAT-01 dari Revision 8 tetap berlaku: `ratings` DEFERRED/`INACTIVE_MVP` dan tidak masuk batch migration; `complaints` CONDITIONAL di batch 0003 dan belum boleh digunakan sampai TD-21, TD-19, TD-29, TD-16, serta TD-17 terpenuhi.

Owner Decision Record TD-08/09 pada Revision 9 menyetujui policy konseptual yang dicantumkan di Bagian 12.6. Provider produksi, legal/privacy, retensi TD-19, privasi lokasi TD-28, permission TD-29 dan role/provisioning TD-10/26, schema TD-16, teknologi/migration TD-17, serta keamanan/configuration implementasi tetap terbuka. Referensi lama yang bertentangan pada dokumen lain dicatat untuk sinkronisasi, bukan diubah dalam revisi ini.

**Phase 7C implementation tetap BLOCKED** sampai persyaratan dan gate relevan yang belum disetujui ditutup. Keputusan konseptual TD-08/09 bukan persetujuan implementasi, izin membuat schema/migration, atau aktivasi provider OTP.
