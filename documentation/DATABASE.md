# DATABASE.md — Sistem Transportasi Online

## A. Informasi Dokumen

| Atribut | Keterangan |
|---|---|
| **Nama Proyek** | Sistem Transportasi Online |
| **Versi Dokumen** | 0.2 (CR-001) |
| **Tanggal Revisi** | 6 Desember 2026 |
| **Status Dokumen** | **Draft untuk ditinjau** *(belum final dan belum siap implementasi produksi; menunggu pengesahan keputusan `Proposed` dan `TBD` / Release Gate)* |
| **Tujuan** | Menyusun rancangan basis data MySQL yang konsisten, ternormalisasi, aman, dan terlacak terhadap kebutuhan produk (`PRD_SistemTransportasiOnline.md`) serta arsitektur backend (`TECHNICAL_PLAN.md`), sebagai dasar penyusunan migrasi dan implementasi backend sebelum pengkodean dimulai. |

### Dokumen Referensi & Prioritas Sumber

Dokumen ini disusun dengan hierarki prioritas sebagai berikut:

1. **`documentation/TECHNICAL_PLAN.md` (v0.9, 6 Desember 2026)** — sumber rancangan arsitektur, keputusan teknis (`TD-01`…`TD-37`), state machine dan kontrol keamanan; Proposed/TBD tetap perlu persetujuan.
2. **`documentation/PRD_SistemTransportasiOnline.md` (v1.2.0, 6 Desember 2026, namespace `PRD_S:`)** — PRD kanonis draft dengan FR-01…31 dan AC CR-001. Versi 1.1.4 adalah baseline pra-CR-001 (`TD-31`).
3. **`documentation/Laporan Project.docx` (12 November 2026, namespace `LP:`)** — sumber utama kebutuhan sistem awal (`LP:FR-01`…`FR-24`, `LP:NFR-01`…`NFR-13`), skenario proses bisnis, dan **12 tabel konseptual** (Tabel 5.3).
4. **Referensi sekunder/kontekstual (hanya sesuai rujukan `TECHNICAL_PLAN.md`):**
   - `PRD.md` (v1.0, namespace `PRD1:`) — referensi crosswalk sekunder (mencatat `PRD1:FR-010` Bantuan, `audit_logs`, `manager_reports`).
   - `documentation/DESIGN_PELANGGAN.md` (v3.4.0, namespace `DP:`) — referensi data UI Aplikasi Pelanggan (mis. `heading` marker, pemisahan daftar Pesanan vs Transaksi, `HelpSheet`, `ActiveOrderBanner`).

> **Catatan Konvensi ID Sumber:** Karena `Laporan Project.docx` (`LP:`), `PRD_SistemTransportasiOnline.md` (`PRD_S:`), `PRD.md` (`PRD1:`), dan `DESIGN_PELANGGAN.md` (`DP:`) menggunakan rentang nomor yang bertabrakan untuk makna berbeda, seluruh dokumen ini wajib menyertakan prefiks namespace secara eksplisit.

---

## B. Ruang Lingkup Database

### B.1 Fitur yang Masuk Cakupan MVP (Fase 1)

Basis data dirancang untuk mendukung satu backend bersama (Node.js + Express.js) yang melayani empat aplikasi dan empat layanan resmi: **Ojek, Mobil, Makanan, dan Kirim**. Katalog mencatat seluruh kode; kesiapan skema dan operasi per layanan tidak otomatis disahkan oleh status katalog:

> **Owner Decision Record TD-08/TD-09 Revision 9:** policy konseptual identitas, password+OTP, channel/limit OTP, Argon2id, sesi/perangkat, pemulihan, dan penghapusan akun telah disetujui. Registrasi mewajibkan nomor HP serta email, dan registrasi selesai setelah salah satu diverifikasi. Keputusan konseptual tidak menyetujui struktur fisik, nullability, index, constraint, penyimpanan sesi/OTP/password history, ataupun DDL. `users`, `otp_challenges`, dan `user_sessions` tetap Proposed/Gated oleh TD-16/17; TD-08/09 tetap implementation gates BLOCKED. Provider dan integrasi tidak aktif.

- **Autentikasi & Akun:** Policy konseptual Revision 9 menetapkan registrasi Customer/Driver dengan nomor HP dan email wajib, verifikasi salah satu identitas, serta login password+OTP untuk empat role. Desain schema, nullability, penyimpanan OTP/session, dan detail implementasi tetap TD-08/09/16/17 GATED.
- **Profil, Kendaraan & Verifikasi Driver:** Data profil Driver, kendaraan (`Ojek`/`Mobil`), unggah dan unggah ulang dokumen (`KTP`, `SIM`, `STNK`), pemeriksaan serta persetujuan/penolakan oleh Admin disertai alasan (`PRD_S:FR-02`, `FR-04`, `FR-05`).
- **Layanan & Tarif:** Master katalog mencakup empat kode resmi OJEK, MOBIL, FOOD, DELIVERY; availability/fase rilis Makanan dan Kirim TBD. Keputusan Ojek/Mobil dan snapshot estimasi tetap berlaku; formula layanan baru menunggu keputusan bisnis.
- **Pemesanan & Matching:** Pembuatan pesanan idempoten (`Idempotency-Key`), pencarian kandidat Driver (`order_offers`), klaim atomik, penerimaan/penolakan/timeout (`PRD_S:FR-09`…`FR-12`), kondisi `NO_DRIVER`, dan pembatalan (aturan aktor/biaya menunggu `PRD_S:D-09` / `TD-13`).
- **Pelacakan Lokasi & Perjalanan:** Pembaruan koordinat GPS Driver berkala (`drivers` posisi terakhir + `driver_locations` histori) dan transisi status perjalanan (`PRD_S:FR-13`, `FR-14`), serta pencatatan riwayat (`PRD_S:FR-15`).
- **Pembayaran Tunai:** Pencatatan pembayaran metode **Tunai (`CASH`)** yang terpisah dari status perjalanan (`PRD_S:FR-16`, `AC-I03`). Mekanisme konfirmasi pelunasan (`PAID`) belum diaktifkan sebelum **`TD-14` (`PRD_S:D-18`)** disetujui.
- **Pendapatan Driver & Komisi:** Struktur penyimpanan `driver_earnings` disiapkan, namun pengisian angka komisi dan pendapatan bersih final dibekukan sampai **`TD-15` (`PRD_S:D-17`)** disetujui.
- **Bantuan & Keluhan:** Konfigurasi saluran Bantuan dan nomor darurat (`support_configs` untuk `AC-P11`), serta pencatatan dan tindak lanjut keluhan (`complaints` untuk `AC-A07`; aktor pengadu Customer/Driver disetujui; acceptance, field dan permission teknis mengikuti TD-16/21/22/29).
- **Notifikasi, Audit & Pelaporan:** Penyimpanan notifikasi in-app (`notifications`), pencatatan perubahan status pesanan (`order_status_history`), audit aktivitas sensitif (`audit_logs`), operasional Admin, dan data agregasi/laporan Manajer berhak akses *read-only* default (`PRD_S:FR-23`, `FR-24`).

### B.2 Fitur di luar CR-001 atau berstatus release TBD

Status berikut mengikuti keputusan sebelumnya atau tetap TBD; Makanan, Kirim, dan Promo bukan fitur terlarang.

- Belanja, pulsa, dan tiket tidak ditetapkan dalam CR-001. Makanan dan Kirim adalah layanan resmi; fase rilis serta kesiapan operasional TBD.
- Pembayaran non-tunai, dompet digital/saldo pengguna, pembayaran kartu, dan integrasi Payment Gateway / Midtrans (`PRD_S:FR-17`, `PRD_S:D-01`, `TD-34`).
- Promo resmi: Admin mengelola, Pelanggan melihat periode/ketentuan, dan redemption dicatat. Detail aturan dan fase rilis TBD.
- **Rating dan Ulasan tidak aktif:** Q-ODR-009 menetapkan deferred / INACTIVE_MVP. Tabel `ratings`, jika dirujuk dalam diagram/daftar historis, tetap hanya kandidat konseptual; tidak ada schema atau aktivasi yang disetujui.
- Chat internal Pelanggan–Driver, pesanan terjadwal, bagikan perjalanan (*share trip*), tombol SOS lanjutan, serta dark mode Pelanggan (`PRD_S:§4.2`).
- Deteksi kecurangan (*fraud*) otomatis (`LP:FR-22` / `PRD_S:D-21` / `TD-32`) — masih `TBD` antara pemantauan manual Admin vs deteksi otomatis Fase 2.
- Penggantian Driver di tengah perjalanan dan pengubahan titik tujuan setelah perjalanan dimulai (`LP` Skenario #7 & #10, `TD-30`).

### B.3 Aktor Pengguna Sistem

| Aktor | Aplikasi Klien | Role Database | Akses Data Utama |
|---|---|---|---|
| **Pelanggan** | Aplikasi Pelanggan (Flutter Android) | `customer` | Akun sendiri, layanan aktif, estimasi tarif, pesanan & pelacakan sendiri, status pembayaran sendiri, riwayat, konfigurasi Bantuan, notifikasi sendiri. |
| **Driver** | Aplikasi Driver (Flutter Android) | `driver` | Profil, kendaraan, & dokumen sendiri; status verifikasi & Online/Offline; tawaran order (`order_offers`); order yang ditugaskan (`assigned`); pengiriman lokasi GPS; pendapatan & riwayat sendiri; notifikasi sendiri. |
| **Admin** | Website Admin (React Web) | `admin` | Operasional terotorisasi (lihat data Pelanggan/Driver sesuai izin, verifikasi dokumen Driver, pantau pesanan & pembayaran, kelola layanan/tarif sesuai `TD-10`/`TD-29`, tindak lanjut keluhan, baca audit log). |
| **Manajer** | Website Manajer (React Web) | `manager` | *Read-only* default atas agregasi laporan transaksi, pendapatan, komisi (setelah `TD-15`), kinerja layanan, dan tren operasional. Tidak memiliki akses mutasi operasional Admin atau data KTP/SIM mentah. |
| **Sistem / Backend** | Node.js + Express.js | *(Internal)* | Satu-satunya lapisan yang terhubung langsung ke MySQL; menjalankan matching, timeout, validasi tarif, state machine, dan pencatatan audit. |

### B.4 Batasan Penyimpanan Data

1. **Isolasi Akses:** Tidak ada satu pun dari keempat aplikasi klien yang terhubung langsung ke MySQL (`TECHNICAL_PLAN.md` §3). Seluruh akses melalui REST API backend dengan validasi RBAC dan kepemilikan data.
2. **Biner Dokumen Driver (`TD-27`):** File gambar/PDF dokumen (`KTP`, `SIM`, `STNK`) **tidak disimpan** sebagai `LONGBLOB` di MySQL dan **tidak** disimpan sebagai URL publik. File disimpan di *private object/file storage*, dan tabel `driver_documents` hanya menyimpan referensi internal (`file_storage_key`) serta metadata.
3. **Larangan Data Kartu Pembayaran (`LP:NFR-06`):** Sistem tidak menyimpan nomor kartu kredit/debit atau data sensitif instrumen pembayaran digital; QRIS/E-Wallet eksternal diproses oleh provider yang belum dipilih.
4. **Retensi & Pertumbuhan Histori Lokasi (`TD-28` / `PRD_S:D-20`):** Tabel `driver_locations` bertumbuh sangat cepat (estimasi interval 3–5 detik per Driver aktif berdasarkan `LP:NFR-02`). Kebijakan retensi, partisi, dan pengarsipan berkala masih `TBD` dan wajib ditetapkan sebelum produksi.
5. **Pemisahan Data Uji & Produksi (`TECHNICAL_PLAN.md` §18 & §20.1):** Data simulasi, stub, atau fixture uji **tidak boleh** dimasukkan ke database produksi atau ledger laporan Manajer sebagai data transaksi nyata.

---

## C. Teknologi Database

| Aspek Teknis | Pilihan / Standar Rancangan | Status Keputusan | Referensi Sumber & Alasan |
|---|---|---|---|
| **RDBMS** | **MySQL** | **Confirmed** | Ditetapkan dalam `Laporan Project.docx` Bab IV–V, `PRD_S`, dan `TECHNICAL_PLAN.md` (`TD-01`). |
| **Versi MySQL** | Direkomendasikan **MySQL 8.0 LTS / 8.4 LTS** *(agar mendukung `CHECK` constraint, CTE laporan, dan JSON/window function)* | **TBD (`TD-17`)** | `TECHNICAL_PLAN.md` §4 & `TD-17` belum mengunci versi MySQL spesifik. |
| **Storage Engine** | **InnoDB** | **Proposed (`TD-17`)** | Wajib untuk mendukung transaksi ACID (`orders` + `payments`, klaim atomik `order_offers`), *row-level locking*, dan integritas `FOREIGN KEY`. |
| **Character Set & Collation** | **`utf8mb4` / `utf8mb4_unicode_ci`** *(atau `utf8mb4_0900_ai_ci` pada MySQL 8.0+)* | **Proposed (`TD-17`)** | Mendukung karakter Unicode penuh (termasuk nama lengkap, catatan alamat, dan ulasan) serta konsistensi pengurutan teks Bahasa Indonesia. |
| **Format Timestamp** | **`DATETIME(3)` (UTC)** | **Proposed (`TECHNICAL_PLAN.md` §7)** | Presisi milidetik penting untuk mengurutkan event lokasi GPS dan persaingan klaim tawaran (`order_offers`), serta bebas ambiguitas DST/zona waktu. Konversi ke WIB/zona waktu tampilan dilakukan di lapisan aplikasi/laporan (`PRD_S:D-14`). |
| **Tipe Primary Key** | **`BIGINT UNSIGNED AUTO_INCREMENT`** | **Proposed (`TD-17`)** | Menjaga ukuran indeks klaster InnoDB dan *foreign key* tetap ramping serta berkinerja tinggi untuk join berfrekuensi tinggi (`orders`, `driver_locations`). *(Jika dibutuhkan ID publik non-sekuensial di API, disarankan menambah kolom `public_id CHAR(36)` atau encoding di lapisan API, atau beralih ke UUID sesuai keputusan `TD-17`).* |
| **Tipe Nilai Moneter** | **`DECIMAL(12,2)`** | **Proposed (`TECHNICAL_PLAN.md` §7)** | Mendukung nilai Rupiah hingga ratusan miliar dengan presisi tetap (*fixed-point*). **Dilarang keras** menggunakan `FLOAT` atau `DOUBLE` untuk menghindari galat pembulatan finansial (`LP:NFR-11`). |
| **Tipe Koordinat Geografis** | **`DECIMAL(10,7)`** | **Proposed (`TECHNICAL_PLAN.md` §7)** | Memberikan presisi koordinat hingga ~1,1 cm untuk `latitude` (`-90.0000000` s.d. `90.0000000`) dan `longitude` (`-180.0000000` s.d. `180.0000000`). |
| **Pendekatan Kolom Status & Kode Tipe** | **`VARCHAR(32)` + `CHECK (kolom IN (...))`** *(opsi alternatif: `ENUM`)* | **Proposed (`TD-13`, `TD-17`)** | `Laporan Project.docx` §5.3.2 mengusulkan `ENUM`, namun beberapa nilai status/peristiwa masih `TBD` (mis. `DRIVER_ARRIVED` pada `TD-13`, konfirmasi lunas `TD-14`, metode CASH/QRIS/E-Wallet eksternal mengikuti Final Lock; status teknis `TD-34` masih konflik). Penggunaan `VARCHAR(32)` dengan `CHECK` constraint pada MySQL 8.0+ menjaga validasi ketat di tingkat DB tanpa risiko *table rebuild* `ALTER TABLE ... MODIFY ENUM` saat nilai baru disahkan. |
| **Driver / ORM / Migration Tool** | Belum dikunci (`mysql2`, Knex, Prisma, atau Sequelize) | **TBD (`TD-17`)** | Wajib mendukung *parameterized queries* (anti SQL injection) dan transaksi eksplisit. |

---

## D. Prinsip Perancangan Database

1. **Konsistensi Data (Single Source of Truth):**
   - Seluruh perhitungan tarif, validasi estimasi (`estimate_ref`), penetapan status pesanan, pencatatan pembayaran, dan perhitungan komisi dikontrol penuh oleh backend dan disimpan terpusat di MySQL (`PRD_S:AC-I01`, `TECHNICAL_PLAN.md` §1).
   - Perubahan master tarif di `services` tidak memengaruhi pesanan yang sudah terjadi karena `orders` menyimpan snapshot nilai tarif (`tarif_estimasi`, `tarif`, `pricing_snapshot_json`).
2. **Integritas Referensial:**
   - Seluruh relasi antar-entitas dijaga dengan `FOREIGN KEY` InnoDB.
   - Data transaksional (`orders`, `payments`, `driver_earnings`, `complaints`, `audit_logs`, `order_status_history`) menggunakan `ON DELETE RESTRICT` agar riwayat transaksi dan jejak audit tidak pernah terhapus secara berantai (*cascade delete*).
3. **Normalisasi & Denormalisasi Terukur:**
   - Struktur mengikuti normalisasi hingga **3NF** sesuai `Laporan Project.docx` §5.3.2 untuk mencegah anomali pembaruan dan duplikasi data master.
   - Denormalisasi hanya diterapkan secara sadar untuk dua kebutuhan performa/konsistensi spesifik:
     1. Menyimpan `lat_terakhir`, `lng_terakhir`, dan `last_location_updated_at` pada tabel `drivers` di samping histori lengkap di `driver_locations`, agar query pencarian Driver terdekat tidak perlu memindai jutaan baris histori GPS (`Laporan Project.docx` §5.3.2).
     2. Menyimpan snapshot komponen biaya (`pricing_snapshot_json`) dan `tarif` pada `orders` agar histori biaya tetap utuh saat konfigurasi tarif di `services` diperbarui Admin.
4. **Keamanan Data:**
   - Policy Owner memilih Argon2id secara konseptual untuk password; password dan kode OTP tidak pernah disimpan sebagai plaintext. OTP disimpan sebagai hash aman dan tidak dicatat di application log. Parameter hash, struktur penyimpanan, dan keamanan produksi tetap OPEN/TBD; policy bukan persetujuan schema.
   - Nomor dokumen identitas (`KTP`, `SIM`, `STNK` pada `driver_documents.nomor_dokumen_encrypted`) wajib dienkripsi menggunakan **AES-256-GCM** (`LP:NFR-04`, `TECHNICAL_PLAN.md` §15).
   - Dokumen fisik disimpan di storage privat melalui *object key*, bukan URL publik (`TD-27`).
5. **Audit dan Pencatatan Aktivitas:**
   - Setiap perpindahan status pesanan dicatat di `order_status_history` (`actor_id`, `actor_role`, `from_status`, `to_status`, `created_at`).
   - Setiap perubahan data sensitif (keputusan verifikasi Driver, akses file dokumen privat, perubahan status akun, perubahan layanan/tarif, tindak lanjut keluhan) wajib dicatat di `audit_logs` yang bersifat *append-only* (`PRD_S:AC-A09`, `LP:NFR-12`).
6. **Pengelolaan Status Transaksi:**
   - Status perjalanan (`orders.status_pesanan`) **dipisahkan secara mutlak** dari status pembayaran (`payments.status_pembayaran`) sesuai `PRD_S:§7.6` dan `PRD_S:AC-I03`.
   - Pesanan yang mencapai status `COMPLETED` tidak otomatis menandai pembayaran Tunai sebagai `PAID` (menunggu pengesahan alur konfirmasi pada `TD-14` / `PRD_S:D-18`).
   - Mutasi status `orders` dan klaim `order_offers` menggunakan transaksi DB serta *optimistic locking* (`orders.version`) untuk mencegah *race condition* (`LP:NFR-07`, `NFR-09`).

---

## E. Entity Relationship Diagram (ERD)

Diagram berikut menggambarkan seluruh entitas yang direncanakan pada basis data sistem, membedakan **12 entitas konseptual historis** dari `Laporan Project.docx`; Rating mengikuti keputusan Q-ODR-009 (deferred / INACTIVE_MVP), Promo mengikuti keputusan produk terkait, dan keduanya tidak menentukan status migrasi serta **7 tabel pendukung `Proposed`** dari `TECHNICAL_PLAN.md` §7.2.

> **Catatan Relasi `active_vehicle_id` (`TD-36`):** Pada `drivers`, atribut `active_vehicle_id` berstatus `Proposed / TBD (TD-36)`. Aturan kepemilikan bahwa kendaraan aktif harus dimiliki Driver yang sama dijaga melalui relasi `drivers ||--o{ vehicles` dan validasi backend (atau opsi penanda aktif di `vehicles`).

```mermaid
erDiagram
    users {
        bigint id PK
        varchar nama
        varchar no_hp UK
        varchar email UK
        varchar password_hash
        varchar jenis_kelamin
        varchar role
        varchar status_akun
        datetime created_at
        datetime updated_at
    }

    drivers {
        bigint id PK
        bigint user_id FK "UK"
        bigint active_vehicle_id FK "Nullable, TBD TD-36"
        varchar status_verifikasi
        varchar status_ketersediaan
        decimal lat_terakhir
        decimal lng_terakhir
        datetime last_location_updated_at
        decimal rating_rata_rata "Nonaktif MVP"
        bigint verified_by FK "Nullable"
        datetime verified_at
        text verification_note
        datetime created_at
        datetime updated_at
    }

    vehicles {
        bigint id PK
        bigint driver_id FK
        bigint service_id FK "TBD TD-36"
        varchar jenis_kendaraan
        varchar merek_model
        varchar plat_nomor UK
        varchar no_stnk_encrypted
        varchar verification_status "TBD TD-36"
        datetime created_at
        datetime updated_at
    }

    driver_documents {
        bigint id PK
        bigint driver_id FK
        varchar jenis_dokumen
        varbinary nomor_dokumen_encrypted
        varchar file_storage_key
        varchar mime_type
        int file_size_bytes
        varchar status_verifikasi
        text catatan_admin
        bigint diverifikasi_oleh FK "Nullable"
        int document_version
        datetime verified_at
        datetime created_at
        datetime updated_at
    }

    services {
        bigint id PK
        varchar kode_layanan UK
        varchar nama_layanan
        decimal tarif_dasar "TBD TD-11"
        decimal tarif_per_km "TBD TD-11"
        decimal tarif_per_menit "TBD TD-11"
        decimal tarif_minimum "TBD TD-11"
        boolean status_aktif
        datetime created_at
        datetime updated_at
    }

    promos {
        bigint id PK "Nonaktif MVP"
        varchar kode_promo UK
        varchar jenis_potongan
        decimal nilai_potongan
        datetime periode_mulai
        datetime periode_selesai
        int kuota
        boolean status_aktif
        datetime created_at
    }

    orders {
        bigint id PK
        bigint customer_id FK
        bigint driver_id FK "Nullable"
        bigint vehicle_id FK "Nullable"
        bigint service_id FK
        bigint promo_id FK "Nullable; Promo resmi CR-001, redemption/eligibility TBD"
        varchar idempotency_key
        varchar estimate_ref
        varchar pickup_address
        decimal pickup_lat
        decimal pickup_lng
        varchar dropoff_address
        decimal dropoff_lat
        decimal dropoff_lng
        decimal jarak_km
        int estimasi_menit
        decimal tarif_estimasi
        decimal tarif
        json pricing_snapshot_json
        varchar status_pesanan
        varchar cancelled_by_role "Nullable"
        bigint cancelled_by_user_id FK "Nullable"
        varchar cancellation_reason "Nullable"
        decimal cancellation_fee "Nullable, TBD TD-13"
        int version
        datetime waktu_pesan
        datetime waktu_selesai
        datetime updated_at
    }

    order_offers {
        bigint id PK "Proposed TD-16"
        bigint order_id FK
        bigint driver_id FK
        varchar status_penawaran
        int sequence_no
        decimal distance_km
        datetime offered_at
        datetime expires_at
        datetime responded_at
        varchar reject_reason
    }

    order_status_history {
        bigint id PK "Proposed TD-16"
        bigint order_id FK
        varchar from_status
        varchar to_status
        bigint changed_by FK "Nullable"
        varchar actor_role
        varchar trigger_source
        text note
        datetime created_at
    }

    driver_locations {
        bigint id PK
        bigint driver_id FK
        bigint order_id FK "Nullable"
        decimal latitude
        decimal longitude
        decimal accuracy_m
        decimal heading_deg
        datetime waktu_catat
        datetime created_at
    }

    payments {
        bigint id PK
        bigint order_id FK "UK"
        varchar metode_pembayaran
        decimal jumlah
        varchar status_pembayaran
        varchar id_transaksi_gateway "Nullable, Fase 2"
        bigint confirmed_by FK "Nullable, TBD TD-14"
        datetime waktu_bayar
        datetime created_at
        datetime updated_at
    }

    driver_earnings {
        bigint id PK
        bigint order_id FK "UK"
        bigint driver_id FK
        decimal tarif_bruto "TBD TD-15"
        decimal komisi_perusahaan "TBD TD-15"
        decimal pendapatan_driver "TBD TD-15"
        varchar status_pendapatan
        datetime calculated_at
        datetime created_at
    }

    ratings {
        bigint id PK "Nonaktif MVP"
        bigint order_id FK "UK"
        tinyint skor
        text ulasan
        datetime created_at
    }

    complaints {
        bigint id PK
        bigint order_id FK
        bigint pelapor_id FK
        varchar kategori
        text deskripsi
        varchar status_keluhan
        bigint ditangani_oleh FK "Nullable"
        text tindak_lanjut
        datetime created_at
        datetime updated_at
        datetime closed_at
    }

    otp_challenges {
        bigint id PK "Proposed TD-16"
        bigint user_id FK "Nullable"
        varchar purpose
        varchar identity_type
        varchar identity_value
        varchar otp_hash
        int attempt_count
        int max_attempts
        datetime resend_available_at
        datetime expires_at
        datetime verified_at
        datetime created_at
    }

    user_sessions {
        bigint id PK "Proposed TD-16"
        bigint user_id FK
        varchar refresh_token_hash UK
        varchar device_info
        varchar ip_address
        datetime expires_at
        datetime revoked_at
        datetime created_at
    }

    notifications {
        bigint id PK "Proposed TD-16"
        bigint user_id FK
        bigint order_id FK "Nullable"
        varchar event_type
        varchar channel
        varchar title
        text body
        json payload_json
        boolean is_read
        datetime read_at
        datetime created_at
    }

    audit_logs {
        bigint id PK "Proposed TD-16"
        bigint actor_id FK "Nullable"
        varchar actor_role
        varchar action
        varchar target_type
        bigint target_id
        json old_values_json
        json new_values_json
        varchar request_id
        varchar ip_address
        datetime created_at
    }

    support_configs {
        bigint id PK "Proposed TD-16"
        varchar config_key UK
        varchar support_channel_type
        varchar support_contact_value
        varchar emergency_number
        boolean is_active
        bigint updated_by FK "Nullable"
        datetime updated_at
    }

    users ||--o| drivers : "memiliki_profil"
    users ||--o{ driver_documents : "memverifikasi"
    users ||--o{ drivers : "menetapkan_verifikasi"
    users ||--o{ orders : "memesan"
    users ||--o{ orders : "membatalkan"
    users ||--o{ complaints : "melapor"
    users ||--o{ complaints : "menangani"
    users ||--o{ payments : "mengonfirmasi_tbd"
    users ||--o{ order_status_history : "mengubah_status"
    users ||--o{ otp_challenges : "meminta_otp"
    users ||--o{ user_sessions : "memiliki_sesi"
    users ||--o{ notifications : "menerima"
    users ||--o{ audit_logs : "melakukan_aksi"
    users ||--o{ support_configs : "memperbarui"

    drivers ||--o{ vehicles : "memiliki"
    drivers |o--o{ orders : "melayani"
    drivers ||--o{ order_offers : "ditawari"
    drivers ||--o{ driver_documents : "mengunggah"
    drivers ||--o{ driver_locations : "mengirim_posisi"
    drivers ||--o{ driver_earnings : "memperoleh"

    services ||--o{ vehicles : "kategori_kendaraan"
    services ||--o{ orders : "jenis_layanan"
    vehicles |o--o{ orders : "digunakan_pada"
    promos |o--o{ orders : "opsional_fase2"

    orders ||--o{ order_offers : "memiliki_tawaran"
    orders ||--o{ order_status_history : "memiliki_riwayat"
    orders ||--o{ driver_locations : "jejak_perjalanan"
    orders ||--|| payments : "memiliki_pembayaran"
    orders ||--o| driver_earnings : "menghasilkan_pendapatan"
    orders ||--o| ratings : "dinilai_fase2"
    orders ||--o{ complaints : "terkait_keluhan"
    orders |o--o{ notifications : "memicu_notifikasi"
```

### Ringkasan Kardinalitas Relasi
- **One-to-One (`1 : 1` atau `1 : 0..1`):**
  - `users` ↔ `drivers` (`1 : 0..1`): Hanya pengguna dengan peran `driver` yang memiliki tepat satu baris profil operasional pada `drivers`.
  - `orders` ↔ `payments` (`1 : 1`): Setiap pesanan MVP memiliki tepat satu catatan pembayaran terpisah (dibuat atomik bersama `orders`).
  - `orders` ↔ `driver_earnings` (`1 : 0..1`): Hanya pesanan yang relevan (selesai atau batal berbiaya setelah `TD-15` ditetapkan) yang menghasilkan satu baris perhitungan pendapatan & komisi.
  - `orders` ↔ `ratings` (`1 : 0..1`, nonaktif MVP): Maksimum satu rating per pesanan (`Laporan Project.docx` §5.3.1).
- **One-to-Many (`1 : N` atau `0..1 : N`):**
  - `drivers` → `vehicles`, `driver_documents`, `driver_locations`, `order_offers`, `driver_earnings`, `orders` (`0..1 : N`).
  - `users` → `orders` (sebagai Pelanggan), `complaints` (sebagai pelapor & Admin penangan), `driver_documents` (Admin pemeriksa), `user_sessions`, `notifications`, `audit_logs`.
  - `services` → `orders`, `vehicles`.
  - `orders` → `order_offers`, `order_status_history`, `driver_locations` (`0..1 : N`), `complaints`.
- **Many-to-Many (Dimodelkan via Entitas Asosiatif):**
  - `orders` ↔ `drivers` dalam konteks **penawaran pesanan** dimodelkan melalui entitas asosiatif `order_offers`, karena satu order dapat ditawarkan ke beberapa kandidat Driver secara berurutan (akibat reject/timeout), dan satu Driver dapat menerima banyak tawaran dari berbagai order.

---

## F. Daftar Tabel

### F.1 Tabel Inti dari `Laporan Project.docx` (12 Entitas — Dievaluasi & Disesuaikan)

| No | Nama Tabel | Asal & Status | Fungsi Utama | Aktor / Modul Pengguna | Keterangan Singkat |
|---|---|---|---|---|---|
| 1 | `users` | Inti Laporan (Evaluasi `D-07`, `TD-26`) | Menyimpan akun dan identitas dasar seluruh pengguna | Semua aktor / `auth`, `customers`, `admin-ops` | Policy konseptual Revision 9 mewajibkan nomor HP, email, dan password serta OTP untuk login. Nullability, constraint, dan struktur fisik tetap TD-16/17 gated; model role tetap TD-26. |
| 2 | `drivers` | Inti Laporan (Evaluasi `TD-36`, `TD-37`) | Menyimpan profil operasional, verifikasi, ketersediaan, dan posisi terakhir Driver | Driver, Admin, Backend / `drivers`, `orders-matching`, `tracking` | `rating_rata_rata` dipertahankan namun bernilai `NULL` di MVP. Tambah `last_location_updated_at` & kandidat `active_vehicle_id`. |
| 3 | `vehicles` | Inti Laporan (Evaluasi `TD-36`) | Menyimpan data kendaraan milik Driver | Driver, Admin, Backend / `drivers`, `orders-matching` | 1 Driver dapat memiliki banyak kendaraan. Tambahan `service_id` & `verification_status` berstatus `Proposed / TBD (TD-36)`. |
| 4 | `driver_documents` | Inti Laporan (Evaluasi `TD-27`) | Menyimpan metadata dokumen persyaratan (`KTP`, `SIM`, `STNK`) dan status pemeriksaannya | Driver, Admin / `drivers`, `admin-ops` | `file_url` Laporan diganti menjadi `file_storage_key` privat; `nomor_dokumen` dienkripsi AES-256-GCM; tambah versi dokumen untuk unggah ulang. |
| 5 | `services` | Inti Laporan (Evaluasi `TD-11`) | Menyimpan jenis layanan dan parameter tarif dasar | Pelanggan, Driver, Admin, Backend / `services-pricing` | Empat kode resmi OJEK, MOBIL, FOOD, DELIVERY; status aktif mengikuti fase yang disetujui. Parameter tarif menunggu `PRD_S:D-25` (`TD-11`). |
| 6 | promos | Entitas konseptual resmi CR-001 | Kode, aturan, periode dan ketentuan Promo | Admin/Pelanggan/Backend | Redemption rules TBD; tidak dinonaktifkan sebagai scope. |
| 7 | `orders` | Inti Laporan (Evaluasi `DP`, `TD-11`, `TD-13`) | Tabel transaksi utama pemesanan transportasi | Pelanggan, Driver, Admin, Manajer, Backend / `orders-matching` | Ditambah `idempotency_key`, `vehicle_id`, `tarif_estimasi`, `pricing_snapshot_json`, `version`, dan atribut pembatalan. |
| 8 | `driver_locations` | Inti Laporan (Evaluasi `TD-28`, `TD-37`) | Menyimpan histori koordinat GPS Driver | Driver, Pelanggan, Admin, Backend / `tracking` | Ditambah `accuracy_m` dan `heading_deg` (`DP §24.1`). Kebijakan retensi/arsip menunggu `PRD_S:D-20` (`TD-28`). |
| 9 | `payments` | Entitas konseptual (TD-14/16/34) | Catatan metode/status pembayaran per order | Customer/Driver terkait, Admin berizin, Backend; Manager agregat saja | Requirement CASH/QRIS/E-Wallet eksternal pascalayanan final; schema dan konfirmasi teknis masih GATED. `COMPLETED` tidak sama dengan `PAID`. |
| 10 | `driver_earnings` | Inti Laporan (Evaluasi `TD-15`) | Menyimpan rincian komisi perusahaan dan pendapatan Driver | Driver, Admin, Manajer, Backend / `earnings`, `manager-reports` | Nilai final komisi dan pendapatan bersih **dilarang** diisi/ditampilkan sebelum formula `TD-15` (`PRD_S:D-17`) disetujui. |
| 11 | `ratings` | Entitas konseptual historis (TD-16/21) | Deferred / INACTIVE_MVP (Q-ODR-009) | Tidak aktif untuk Customer/Driver pada MVP | Tidak ada requirement aktif; entity/field/retensi Proposed/Gated. DDL historis satu rating/order bukan kontrak final. |
| 12 | `complaints` | Entitas konseptual (TD-16/21) | Pengaduan terkait order dan tindak lanjut Admin | Customer/Driver pelapor; Admin reviewer berizin | Aktor dan scope final; API/schema, acceptance intake, SLA dan permission masih Gated/Proposed. |

### F.2 Tabel Pendukung (`Proposed` — Dari `TECHNICAL_PLAN.md` §7.2)

> Tabel-tabel di bawah ini berstatus **`Proposed`** dan memerlukan pengesahan dalam tinjauan `DATABASE.md` (`TD-16`).

| No | Nama Tabel | Asal & Status | Fungsi Utama | Aktor / Modul Pengguna | Keterangan Singkat |
|---|---|---|---|---|---|
| 13 | `order_offers` | `Proposed` (`TD-12`, `TD-16`) | Mencatat pengiriman tawaran pesanan ke kandidat Driver dan responsnya | Driver, Backend / `orders-matching` | Mendukung penerusan ke Driver berikutnya saat reject/timeout (`LP:FR-11, 12`) dan mencegah penugasan ganda. |
| 14 | `order_status_history` | `Proposed` (`TD-13`, `TD-16`) | Mencatat jejak kronologis perubahan `status_pesanan` pada `orders` | Backend, Admin / `orders-matching`, `admin-ops` | Mendukung kebutuhan `PRD_S:§10` ("Riwayat perubahan status") dan audit investigasi keluhan. |
| 15 | `audit_logs` | `Proposed` (`TD-16`, `LP:NFR-12`) | Mencatat aksi sensitif Admin/sistem secara *append-only* | Admin, Backend / `admin-ops` | Wajib untuk `PRD_S:AC-A09` (verifikasi Driver, perubahan akun/layanan/tarif, keluhan, akses dokumen privat). |
| 16 | `otp_challenges` | `Proposed` (`TD-08`, `TD-16`) | Menyimpan challenge verifikasi OTP, expiry, batas salah, dan cooldown resend | Pelanggan, Driver, Backend / `auth` | Mendukung `PRD_S:FR-03` & `LP` Alt #1, #3. Dapat diimplementasikan di MySQL atau Redis sesuai keputusan `TD-08`. |
| 17 | `user_sessions` | `Proposed` (`TD-09`, `TD-16`) | Menyimpan hash refresh token dan status pencabutan sesi (*revocation*) | Semua pengguna / `auth` | Mendukung logout (`DELETE /sessions/current`), reset password, dan lockout akun (`PRD_S:D-08`). |
| 18 | `notifications` | `Proposed` (`TD-18`, `TD-16`) | Menyimpan riwayat notifikasi *in-app* untuk setiap pengguna | Semua pengguna / `notifications` | Memisahkan daftar notifikasi in-app (`GET /notifications`) dari kanal push/SMS (`PRD_S:D-19`). |
| 19 | `support_configs` | `Proposed` (`TD-22`, `TD-16`) | Menyimpan saluran dukungan dan nomor darurat terkonfigurasi | Pelanggan, Admin, Backend / `support-config` | Mendukung `GET /support/config` (`PRD_S:AC-P11`, `DP:§24.5`) tanpa hardcode nomor fiktif. |

### F.3 Kandidat Tabel Opsional / Belum Aktif (`TBD` — Tidak Dimasukkan ke Skema Inti MVP)

- **`activity_flags` (`TBD` — `LP:FR-22`, `PRD_S:D-21`, `TD-32`):** Tidak dibuat sebelum katalog sinyal kecurangan dan cakupan MVP vs Fase 2 diputuskan.
- **`service_pricing_versions` & `manager_reports` (`Proposed Opsional` — `TECHNICAL_PLAN.md` §7.2):** Laporan Manajer tahap awal menggunakan query agregasi langsung/view terotorisasi dari `orders`, `payments`, dan `driver_earnings`; tabel materialisasi baru dibuat jika pengujian beban membuktikan kebutuhan (`TD-23`).
- **`payment_attempts` (kandidat entity, belum schema):** timeout 5 menit, retry dan fallback Tunai adalah requirement produk final. Provider/protokol, max retry, callback, idempotensi, relasi dan retensi masih TBD/Gated (TD-16/17/34; CR001-TBD-08/09). Bukan otomatis Fase 2 dan tidak boleh dimigrasikan sebelum approval teknis.

---

## G. Struktur Tabel

> **Catatan Konvensi Status & Tipe Data:**
> - Seluruh kolom waktu memakai `DATETIME(3)` dalam zona waktu **UTC**.
> - Seluruh kolom status/tipe memakai `VARCHAR(32)` dengan `CHECK` constraint (untuk MySQL 8.0.16+) sebagai pengganti `ENUM` agar aman terhadap perubahan nilai status yang masih `TBD` (`TD-13`, `TD-14`, `TD-26`, `TD-34`). Apabila tim memilih `ENUM` pada keputusan `TD-17`, daftar nilai yang diizinkan tetap identik dengan constraint di bawah ini.

### 1. `users`
Menyimpan seluruh akun pengguna sistem (`customer`, `driver`, `admin`, `manager`).

| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | `PRIMARY KEY AUTO_INCREMENT` | Identifier unik pengguna |
| `nama` | `VARCHAR(120)` | `NOT NULL` | Nama lengkap pengguna |
| `no_hp` | `VARCHAR(20)` | Sketsa `NULL`, `UNIQUE` — belum disahkan | Nomor telepon; policy konseptual mensyaratkan terisi saat registrasi. Nullability/constraint fisik wajib direkonsiliasi setelah TD-16/17; tabel ini bukan DDL yang disetujui. |
| `email` | `VARCHAR(191)` | Sketsa `NULL`, `UNIQUE` — belum disahkan | Policy konseptual mensyaratkan terisi saat registrasi. Nullability/constraint fisik wajib direkonsiliasi setelah TD-16/17; tabel ini bukan DDL yang disetujui. |
| `password_hash` | `VARCHAR(255)` | Sketsa `NULL` — belum disahkan | Policy konseptual menetapkan password+OTP untuk empat role dan Argon2id. Nullability serta detail fisik masih TD-16/17 gated; tidak ada opsi OTP-only yang disetujui. |
| `jenis_kelamin` | `VARCHAR(16)` | `NULL`, `CHECK (jenis_kelamin IN ('L', 'P'))` | Opsional pada registrasi cepat; dapat dilengkapi sesuai `PRD_S:D-11` |
| `role` | `VARCHAR(20)` | `NOT NULL`, `CHECK (role IN ('customer', 'driver', 'admin', 'manager'))` | Peran utama pengguna; model 1 role vs multi-role masih `TBD` (`TD-26`) |
| `status_akun` | `VARCHAR(20)` | `NOT NULL DEFAULT 'PENDING_OTP'`, `CHECK (status_akun IN ('PENDING_OTP', 'ACTIVE', 'SUSPENDED', 'BLOCKED', 'DELETED'))` | Status siklus hidup akun; `ACTIVE` setelah OTP/provisioning sah |
| `created_at` | `DATETIME(3)` | `NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Waktu pembuatan akun (UTC) |
| `updated_at` | `DATETIME(3)` | `NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3)` | Waktu pembaruan terakhir (UTC) |

**Index:** `PRIMARY KEY (id)`, `UNIQUE idx_users_no_hp (no_hp)`, `UNIQUE idx_users_email (email)`, `INDEX idx_users_role_status (role, status_akun)`.

---

### 2. `drivers`
Menyimpan data operasional Driver yang berelasi `1 : 1` dengan baris `users` ber-role `driver`.

| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | `PRIMARY KEY AUTO_INCREMENT` | Identifier unik profil Driver |
| `user_id` | `BIGINT UNSIGNED` | `NOT NULL`, `UNIQUE`, `FK -> users(id) ON DELETE RESTRICT` | Referensi ke akun pengguna (`users.role = 'driver'`) |
| `active_vehicle_id` | `BIGINT UNSIGNED` | `NULL`, `FK -> vehicles(id) ON DELETE SET NULL` | **Proposed / TBD (`TD-36`)**: kendaraan yang dipilih saat Driver `ONLINE`; validasi `vehicles.driver_id = drivers.id` dijaga backend |
| `status_verifikasi` | `VARCHAR(24)` | `NOT NULL DEFAULT 'PENDING'`, `CHECK (status_verifikasi IN ('PENDING', 'UNDER_REVIEW', 'APPROVED', 'REJECTED'))` | Status kelayakan dokumen Driver; hanya `APPROVED` yang boleh `ONLINE` |
| `status_ketersediaan` | `VARCHAR(20)` | `NOT NULL DEFAULT 'OFFLINE'`, `CHECK (status_ketersediaan IN ('OFFLINE', 'ONLINE', 'ON_TRIP'))` | Ketersediaan operasional Driver (`ON_TRIP` atau `ONLINE`+order aktif dicegah menerima order ganda) |
| `lat_terakhir` | `DECIMAL(10,7)` | `NULL` | Latitude posisi GPS terakhir untuk query matching cepat |
| `lng_terakhir` | `DECIMAL(10,7)` | `NULL` | Longitude posisi GPS terakhir |
| `last_location_updated_at` | `DATETIME(3)` | `NULL` | **Proposed (`TECHNICAL_PLAN` §7.1)**: waktu pembaruan posisi terakhir untuk cek *freshness* (`TD-37`) |
| `rating_rata_rata` | `DECIMAL(3,2)` | `NULL` | Dipertahankan dari `Laporan Project.docx`; **selalu `NULL` / nonaktif di MVP** (Q-ODR-009: deferred / INACTIVE_MVP) |
| `verified_by` | `BIGINT UNSIGNED` | `NULL`, `FK -> users(id) ON DELETE SET NULL` | **Proposed**: ID Admin yang menetapkan keputusan verifikasi terakhir |
| `verified_at` | `DATETIME(3)` | `NULL` | **Proposed**: waktu keputusan verifikasi |
| `verification_note` | `TEXT` | `NULL` | **Proposed**: ringkasan alasan penolakan/catatan verifikasi untuk `AC-D03` |
| `created_at` | `DATETIME(3)` | `NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Waktu registrasi profil Driver (UTC) |
| `updated_at` | `DATETIME(3)` | `NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3)` | Waktu pembaruan terakhir (UTC) |

**Index:** `PRIMARY KEY (id)`, `UNIQUE idx_drivers_user_id (user_id)`, `INDEX idx_drivers_matching (status_verifikasi, status_ketersediaan, last_location_updated_at)`.

---

### 3. `vehicles`
Menyimpan data kendaraan yang didaftarkan oleh Driver.

| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | `PRIMARY KEY AUTO_INCREMENT` | Identifier unik kendaraan |
| `driver_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK -> drivers(id) ON DELETE RESTRICT` | Pemilik kendaraan |
| `service_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK -> services(id) ON DELETE RESTRICT` | **Proposed / TBD (`TD-36`)**: memetakan kendaraan ke layanan (`OJEK` atau `MOBIL`) untuk validasi matching |
| `jenis_kendaraan` | `VARCHAR(32)` | `NOT NULL`, `CHECK (jenis_kendaraan IN ('MOTOR', 'MOBIL'))` | Nilai yang terdokumentasi untuk kontrak Ojek/Mobil lama. Vehicle type/capability FOOD/DELIVERY belum dimodelkan dan tetap TBD; jangan simpulkan dukungannya dari kolom ini. |
| `merek_model` | `VARCHAR(100)` | `NOT NULL` | Merek dan tipe kendaraan (mis. `Honda Beat`, `Toyota Avanza`) untuk ditampilkan di `DriverCard` (`AC-P09`) |
| `plat_nomor` | `VARCHAR(20)` | `NOT NULL`, `UNIQUE` | Nomor polisi kendaraan yang telah dinormalisasi (huruf kapital tanpa spasi berlebih) |
| `no_stnk_encrypted` | `VARBINARY(512)` | `NOT NULL` | Nomor STNK terenkripsi AES-256-GCM (penyesuaian keamanan atas `no_stnk` pada Laporan) |
| `verification_status` | `VARCHAR(24)` | `NOT NULL DEFAULT 'PENDING'`, `CHECK (verification_status IN ('PENDING', 'APPROVED', 'REJECTED'))` | **Proposed / TBD (`TD-36`)**: status verifikasi per kendaraan sebelum boleh dipakai `ONLINE` |
| `created_at` | `DATETIME(3)` | `NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Waktu pendaftaran kendaraan |
| `updated_at` | `DATETIME(3)` | `NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3)` | Waktu pembaruan terakhir |

**Index:** `PRIMARY KEY (id)`, `UNIQUE idx_vehicles_plat_nomor (plat_nomor)`, `INDEX idx_vehicles_driver_service (driver_id, service_id, verification_status)`.

---

### 4. `driver_documents`
Menyimpan dokumen persyaratan Driver (`KTP`, `SIM`, `STNK`) dan riwayat verifikasinya oleh Admin.

| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | `PRIMARY KEY AUTO_INCREMENT` | Identifier unik dokumen |
| `driver_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK -> drivers(id) ON DELETE RESTRICT` | Pemilik dokumen |
| `jenis_dokumen` | `VARCHAR(16)` | `NOT NULL`, `CHECK (jenis_dokumen IN ('KTP', 'SIM', 'STNK'))` | Jenis dokumen persyaratan MVP (`LP:FR-03`) |
| `nomor_dokumen_encrypted` | `VARBINARY(512)` | `NOT NULL` | Nomor KTP/SIM/STNK terenkripsi AES-256-GCM (`LP:NFR-04`) |
| `file_storage_key` | `VARCHAR(255)` | `NOT NULL` | Key internal pada *private storage* (**bukan URL publik**, koreksi terhadap `file_url` Laporan sesuai `TD-27`) |
| `mime_type` | `VARCHAR(64)` | `NOT NULL` | **Proposed**: tipe MIME tervalidasi (mis. `image/jpeg`, `image/png`, `application/pdf`) |
| `file_size_bytes` | `INT UNSIGNED` | `NOT NULL` | **Proposed**: ukuran berkas untuk validasi batas unggahan |
| `status_verifikasi` | `VARCHAR(24)` | `NOT NULL DEFAULT 'PENDING'`, `CHECK (status_verifikasi IN ('PENDING', 'APPROVED', 'REJECTED', 'SUPERSEDED'))` | Status per dokumen; `SUPERSEDED` bila Driver mengunggah ulang versi baru |
| `catatan_admin` | `TEXT` | `NULL` | Alasan penolakan atau catatan pemeriksaan Admin (wajib diisi bila `REJECTED`, `LP:FR-04`) |
| `diverifikasi_oleh` | `BIGINT UNSIGNED` | `NULL`, `FK -> users(id) ON DELETE SET NULL` | Admin yang memeriksa dokumen |
| `document_version` | `INT UNSIGNED` | `NOT NULL DEFAULT 1` | **Proposed (`TECHNICAL_PLAN` §7.1)**: nomor versi unggahan untuk riwayat unggah ulang |
| `verified_at` | `DATETIME(3)` | `NULL` | **Proposed**: waktu pemeriksaan selesai |
| `created_at` | `DATETIME(3)` | `NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Waktu unggah dokumen |
| `updated_at` | `DATETIME(3)` | `NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3)` | Waktu pembaruan terakhir |

**Index:** `PRIMARY KEY (id)`, `INDEX idx_driver_docs_driver_type (driver_id, jenis_dokumen, status_verifikasi)`, `INDEX idx_driver_docs_status (status_verifikasi, created_at)`.

---

### 5. `services`
Menyimpan jenis layanan transportasi dan parameter tarif dasar.

| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | `PRIMARY KEY AUTO_INCREMENT` | Identifier unik layanan |
| `kode_layanan` | `VARCHAR(24)` | `NOT NULL`, `UNIQUE` | **Proposed**: kode internal stabil (`OJEK`, `MOBIL`) |
| `nama_layanan` | `VARCHAR(64)` | `NOT NULL` | Nama layanan (`Ojek`, `Mobil`) |
| `tarif_dasar` | `DECIMAL(12,2)` | `NOT NULL DEFAULT 0.00` | Biaya awal / flagfall; aturan final menunggu `TD-11` (`PRD_S:D-25`) |
| `tarif_per_km` | `DECIMAL(12,2)` | `NOT NULL DEFAULT 0.00` | Komponen tarif per kilometer; menunggu `TD-11` |
| `tarif_per_menit` | `DECIMAL(12,2)` | `NOT NULL DEFAULT 0.00` | Komponen tarif per menit; penggunaan komponen waktu menunggu `TD-11` |
| `tarif_minimum` | `DECIMAL(12,2)` | `NOT NULL DEFAULT 0.00` | **Proposed / TBD (`TD-11`)**: tarif minimum perjalanan jika disetujui dalam formula |
| status_aktif | BOOLEAN | NOT NULL DEFAULT TRUE | Availability tiap empat code mengikuti fase yang disetujui |
| `created_at` | `DATETIME(3)` | `NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Waktu pembuatan |
| `updated_at` | `DATETIME(3)` | `NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3)` | Waktu pembaruan terakhir |

**Index:** `PRIMARY KEY (id)`, `UNIQUE idx_services_kode (kode_layanan)`, `INDEX idx_services_aktif (status_aktif)`.

---

### 6. promos (Entitas resmi; aturan penggunaan TBD)
Disimpan untuk keselarasan 12 entitas konseptual `Laporan Project.docx`, namun **tidak aktif** pada Fase 1 (`PRD_S:§4.2`, `DP:D-03`, `TD-21`).

| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | `PRIMARY KEY AUTO_INCREMENT` | Identifier unik promo |
| `kode_promo` | `VARCHAR(32)` | `NOT NULL`, `UNIQUE` | Kode voucher/promo |
| `jenis_potongan` | `VARCHAR(20)` | `NOT NULL`, `CHECK (jenis_potongan IN ('FIXED', 'PERCENTAGE'))` | Tipe potongan |
| `nilai_potongan` | `DECIMAL(12,2)` | `NOT NULL` | Nominal atau persentase potongan |
| `periode_mulai` | `DATETIME(3)` | `NOT NULL` | Awal masa berlaku |
| `periode_selesai` | `DATETIME(3)` | `NOT NULL` | Akhir masa berlaku |
| `kuota` | `INT UNSIGNED` | `NOT NULL DEFAULT 0` | Kuota penggunaan |
| `status_aktif` | `BOOLEAN` | `NOT NULL DEFAULT FALSE` | **Wajib `FALSE` di MVP** |
| `created_at` | `DATETIME(3)` | `NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Waktu pembuatan |

**Index:** `PRIMARY KEY (id)`, `UNIQUE idx_promos_kode (kode_promo)`.

---

### 7. `orders`
Tabel transaksi utama untuk pemesanan transportasi.

| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | `PRIMARY KEY AUTO_INCREMENT` | Identifier unik pesanan |
| `customer_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK -> users(id) ON DELETE RESTRICT` | Pelanggan pemesan (`users.role = 'customer'`) |
| `driver_id` | `BIGINT UNSIGNED` | `NULL`, `FK -> drivers(id) ON DELETE RESTRICT` | Driver yang menerima pesanan; `NULL` saat `CREATED`/`SEARCHING`/`NO_DRIVER` |
| `vehicle_id` | `BIGINT UNSIGNED` | `NULL`, `FK -> vehicles(id) ON DELETE RESTRICT` | **Proposed (`TECHNICAL_PLAN` §7.1)**: kendaraan yang dipakai Driver pada order ini (`AC-P09`) |
| `service_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK -> services(id) ON DELETE RESTRICT` | Layanan terpilih (`OJEK` atau `MOBIL`) |
| `promo_id` | `BIGINT UNSIGNED` | `NULL`, `FK -> promos(id) ON DELETE RESTRICT` | Opsional pada kontrak lama Ojek/Mobil; order layanan lain dapat menggunakannya hanya setelah rule dan skema Promo disahkan (`CR001-TBD-07/08`). |
| `idempotency_key` | `VARCHAR(100)` | `NOT NULL` | **Proposed (`AC-P07`)**: mencegah order ganda saat retry jaringan (`UNIQUE` bersama `customer_id`) |
| `estimate_ref` | `VARCHAR(64)` | `NULL` | **Proposed (`TECHNICAL_PLAN` §8.2)**: referensi token/hash estimasi dari `POST /pricing/estimates` |
| `pickup_address` | `VARCHAR(255)` | `NOT NULL` | Alamat atau deskripsi titik jemput |
| `pickup_lat` | `DECIMAL(10,7)` | `NOT NULL` | Latitude titik jemput |
| `pickup_lng` | `DECIMAL(10,7)` | `NOT NULL` | Longitude titik jemput |
| `dropoff_address` | `VARCHAR(255)` | `NOT NULL` | Alamat atau deskripsi titik tujuan |
| `dropoff_lat` | `DECIMAL(10,7)` | `NOT NULL` | Latitude titik tujuan |
| `dropoff_lng` | `DECIMAL(10,7)` | `NOT NULL` | Longitude titik tujuan |
| `jarak_km` | `DECIMAL(8,2)` | `NOT NULL` | Jarak rute hasil perhitungan backend/peta |
| `estimasi_menit` | `INT UNSIGNED` | `NOT NULL` | Estimasi waktu tempuh dalam menit |
| `tarif_estimasi` | `DECIMAL(12,2)` | `NOT NULL` | **Proposed**: "Perkiraan biaya" sebelum trip selesai (`AC-P05`, `TD-11`) |
| `tarif` | `DECIMAL(12,2)` | `NULL` | "Total biaya" final yang ditetapkan server saat `COMPLETED` setelah formula `TD-11` disahkan |
| `pricing_snapshot_json` | `JSON` | `NULL` | **Proposed**: snapshot parameter tarif (`services`) dan rincian komponen biaya saat order dibuat |
| `status_pesanan` | `VARCHAR(24)` | `NOT NULL DEFAULT 'CREATED'`, `CHECK (status_pesanan IN ('CREATED', 'SEARCHING', 'ACCEPTED', 'DRIVER_EN_ROUTE', 'DRIVER_ARRIVED', 'IN_TRIP', 'COMPLETED', 'CANCELLED', 'NO_DRIVER'))` | Status pesanan (`Proposed TD-13`; `DRIVER_ARRIVED` opsional menunggu `PRD_S:D-23`) |
| `cancelled_by_role` | `VARCHAR(16)` | `NULL`, `CHECK (cancelled_by_role IS NULL OR cancelled_by_role IN ('customer', 'driver', 'admin', 'system'))` | **Proposed (`TD-13`)**: aktor pembatalan untuk UI label (`DP §24.3`) |
| `cancelled_by_user_id` | `BIGINT UNSIGNED` | `NULL`, `FK -> users(id) ON DELETE SET NULL` | **Proposed**: user pemicu pembatalan |
| `cancellation_reason` | `VARCHAR(255)` | `NULL` | **Proposed (`PRD_S:D-09`)**: alasan pembatalan |
| `cancellation_fee` | `DECIMAL(12,2)` | `NULL` | **Proposed / TBD (`PRD_S:D-09`, `DP:D-17`)**: biaya pembatalan dari server; `NULL`/`0` jika gratis |
| `version` | `INT UNSIGNED` | `NOT NULL DEFAULT 1` | **Proposed**: *optimistic locking* untuk mencegah race condition mutasi status |
| `waktu_pesan` | `DATETIME(3)` | `NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Waktu pesanan dibuat |
| `waktu_selesai` | `DATETIME(3)` | `NULL` | Waktu pesanan masuk status terminal (`COMPLETED`, `CANCELLED`, `NO_DRIVER`) |
| `updated_at` | `DATETIME(3)` | `NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3)` | Waktu pembaruan terakhir |

**Index:**
- `PRIMARY KEY (id)`
- `UNIQUE idx_orders_customer_idempotency (customer_id, idempotency_key)`
- `INDEX idx_orders_status_waktu (status_pesanan, waktu_pesan)` *(Indeks wajib Laporan Project §5.3.2)*
- `INDEX idx_orders_customer_waktu (customer_id, waktu_pesan)`
- `INDEX idx_orders_driver_waktu (driver_id, waktu_pesan)`
- `INDEX idx_orders_waktu_pesan (waktu_pesan)`

---

### 8. `order_offers` *(Proposed — `TECHNICAL_PLAN.md` §7.2 & `TD-16`)*
Mencatat setiap penawaran pesanan kepada kandidat Driver untuk mendukung *timeout*, penolakan, dan anti-klaim ganda.

| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | `PRIMARY KEY AUTO_INCREMENT` | Identifier unik tawaran |
| `order_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK -> orders(id) ON DELETE RESTRICT` | Pesanan yang ditawarkan |
| `driver_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK -> drivers(id) ON DELETE RESTRICT` | Kandidat Driver penerima tawaran |
| `status_penawaran` | `VARCHAR(20)` | `NOT NULL DEFAULT 'PENDING'`, `CHECK (status_penawaran IN ('PENDING', 'ACCEPTED', 'REJECTED', 'EXPIRED', 'CANCELLED'))` | Status siklus tawaran (`TD-12`) |
| `sequence_no` | `INT UNSIGNED` | `NOT NULL DEFAULT 1` | Urutan kandidat dalam proses matching |
| `distance_km` | `DECIMAL(6,2)` | `NULL` | Jarak Driver ke titik jemput saat ditawarkan (mis. hasil Haversine) |
| `offered_at` | `DATETIME(3)` | `NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Waktu tawaran dikirim |
| `expires_at` | `DATETIME(3)` | `NOT NULL` | Batas waktu respons Driver (`TD-12` / `PRD_S:D-13, D-23`) |
| `responded_at` | `DATETIME(3)` | `NULL` | Waktu Driver menerima atau menolak |
| `reject_reason` | `VARCHAR(255)` | `NULL` | Alasan penolakan opsional |

**Index:**
- `PRIMARY KEY (id)`
- `UNIQUE idx_order_offers_order_driver (order_id, driver_id)` *(mencegah Driver yang sama ditawari dua kali untuk siklus order yang sama; bila re-offer disetujui `TD-12`, gunakan `sequence_no` atau status)*
- `INDEX idx_order_offers_driver_status (driver_id, status_penawaran, expires_at)`
- `INDEX idx_order_offers_status_expires (status_penawaran, expires_at)`

---

### 9. `order_status_history` *(Proposed — `TECHNICAL_PLAN.md` §7.2 & `TD-16`)*
Menyimpan riwayat setiap perpindahan status pesanan sebagai jejak kronologis transaksi.

| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | `PRIMARY KEY AUTO_INCREMENT` | Identifier unik riwayat status |
| `order_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK -> orders(id) ON DELETE RESTRICT` | Pesanan terkait |
| `from_status` | `VARCHAR(24)` | `NULL` | Status sebelum transisi (`NULL` saat pembuatan awal) |
| `to_status` | `VARCHAR(24)` | `NOT NULL` | Status sesudah transisi |
| `changed_by` | `BIGINT UNSIGNED` | `NULL`, `FK -> users(id) ON DELETE SET NULL` | User pemicu (`NULL` bila sistem/worker otomatis) |
| `actor_role` | `VARCHAR(20)` | `NOT NULL`, `CHECK (actor_role IN ('customer', 'driver', 'admin', 'system'))` | Peran pemicu transisi |
| `trigger_source` | `VARCHAR(48)` | `NOT NULL` | Sumber pemicu (mis. `POST /orders`, `POST /orders/{id}/accept`, `COMPLETE_TRIP`, `MATCHING_TIMEOUT`) |
| `note` | `TEXT` | `NULL` | Catatan opsional |
| `created_at` | `DATETIME(3)` | `NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Waktu terjadinya transisi |

**Index:** `PRIMARY KEY (id)`, `INDEX idx_order_status_history_order (order_id, created_at)`.

---

### 10. `driver_locations`
Menyimpan jejak posisi GPS berkala yang dikirim Driver selama `ONLINE` atau menjalankan pesanan aktif.

| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | `PRIMARY KEY AUTO_INCREMENT` | Identifier unik titik lokasi |
| `driver_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK -> drivers(id) ON DELETE RESTRICT` | Driver pengirim koordinat |
| `order_id` | `BIGINT UNSIGNED` | `NULL`, `FK -> orders(id) ON DELETE RESTRICT` | Pesanan aktif terkait (`NULL` jika Driver `ONLINE` tanpa order) |
| `latitude` | `DECIMAL(10,7)` | `NOT NULL` | Koordinat lintang (`-90` s.d. `90`) |
| `longitude` | `DECIMAL(10,7)` | `NOT NULL` | Koordinat bujur (`-180` s.d. `180`) |
| `accuracy_m` | `DECIMAL(6,2)` | `NULL` | **Proposed (`TECHNICAL_PLAN` §8.2)**: akurasi GPS dalam meter |
| `heading_deg` | `DECIMAL(5,2)` | `NULL` | **Proposed (`DP §24.1`, `TECHNICAL_PLAN` §7.1)**: arah hadap kendaraan (`0`–`360` derajat) untuk rotasi marker peta |
| `waktu_catat` | `DATETIME(3)` | `NOT NULL` | Timestamp perangkat/pencatatan posisi GPS (`UTC`) |
| `created_at` | `DATETIME(3)` | `NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Waktu penyimpanan oleh backend |

**Index:**
- `PRIMARY KEY (id)`
- `INDEX idx_driver_locations_driver_waktu (driver_id, waktu_catat)` *(Indeks wajib Laporan Project §5.3.2)*
- `INDEX idx_driver_locations_order_waktu (order_id, waktu_catat)` *(Indeks wajib Laporan Project & `TECHNICAL_PLAN` §7.1)*

---

### 11. `payments`
Menyimpan catatan pembayaran yang terpisah mutlak dari status perjalanan `orders`.

| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | `PRIMARY KEY AUTO_INCREMENT` | Identifier unik pembayaran |
| `order_id` | `BIGINT UNSIGNED` | `NOT NULL`, `UNIQUE`, `FK -> orders(id) ON DELETE RESTRICT` | Relasi `1 : 1` dengan pesanan |
| `metode_pembayaran` | Konsep; tipe/constraint TBD | CASH / QRIS / E-WALLET eksternal | Metode final: Tunai, QRIS, E-Wallet eksternal sesudah layanan. Cardinality/representasi schema belum disahkan; catatan CASH-only/Fase 2 superseded. |
| `jumlah` | `DECIMAL(12,2)` | `NOT NULL DEFAULT 0.00` | Nominal tagihan dari server (mengikuti `orders.tarif` / `cancellation_fee` setelah disahkan) |
| `status_pembayaran` | `VARCHAR(24)` | `NOT NULL DEFAULT 'PENDING'`, `CHECK (status_pembayaran IN ('PENDING', 'UNPAID', 'PAID', 'FAILED', 'CANCELLED', 'VOID'))` | Status pembayaran; konfirmasi `PAID` pada Tunai **diblokir** sebelum `TD-14` (`PRD_S:D-18`) disahkan |
| provider transaction reference | Tipe/field TBD | Nullable | Candidate reference untuk provider yang kelak dipilih; belum ada provider atau integrasi yang disahkan. |
| `confirmed_by` | `BIGINT UNSIGNED` | `NULL`, `FK -> users(id) ON DELETE SET NULL` | **Proposed / TBD (`TD-14`)**: pengonfirmasi pembayaran Tunai (aktor final menunggu `PRD_S:D-18`) |
| `waktu_bayar` | `DATETIME(3)` | `NULL` | Waktu pembayaran dikonfirmasi lunas (menunggu aturan `TD-14`) |
| `created_at` | `DATETIME(3)` | `NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Waktu pembuatan record pembayaran |
| `updated_at` | `DATETIME(3)` | `NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3)` | Waktu pembaruan terakhir |

**Index:** `PRIMARY KEY (id)`, `UNIQUE idx_payments_order_id (order_id)`, `INDEX idx_payments_status_waktu (status_pembayaran, waktu_bayar)`.

---

### 12. `driver_earnings`
Menyimpan perhitungan komisi perusahaan dan pendapatan Driver per pesanan.

> **Release Gate `TD-15` (`PRD_S:D-17`):** Nilai `komisi_perusahaan` dan `pendapatan_driver` tidak boleh dihitung atau ditampilkan sebagai data final sebelum formula perhitungan, pembulatan, waktu pengakuan, dan aturan pembatalan disahkan.

| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | `PRIMARY KEY AUTO_INCREMENT` | Identifier unik pendapatan |
| `order_id` | `BIGINT UNSIGNED` | `NOT NULL`, `UNIQUE`, `FK -> orders(id) ON DELETE RESTRICT` | Maksimum 1 baris pendapatan per pesanan |
| `driver_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK -> drivers(id) ON DELETE RESTRICT` | Driver penerima pendapatan |
| `tarif_bruto` | `DECIMAL(12,2)` | `NULL` | **Proposed (`PRD_S:§6.4`)**: nilai perjalanan sebelum potongan |
| `komisi_perusahaan` | `DECIMAL(12,2)` | `NULL` | Nilai komisi perusahaan berdasarkan formula `TD-15` (`NULL` sebelum formula disetujui) |
| `pendapatan_driver` | `DECIMAL(12,2)` | `NULL` | Pendapatan bersih Driver berdasarkan formula `TD-15` (`NULL` sebelum formula disetujui) |
| `status_pendapatan` | `VARCHAR(24)` | `NOT NULL DEFAULT 'PENDING_RULE'`, `CHECK (status_pendapatan IN ('PENDING_RULE', 'RECORDED', 'VOID'))` | **Proposed**: menandai apakah perhitungan sudah final sesuai `TD-15` atau masih menunggu gate |
| `calculated_at` | `DATETIME(3)` | `NULL` | Waktu perhitungan final |
| `created_at` | `DATETIME(3)` | `NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Waktu pembuatan record |

**Index:** `PRIMARY KEY (id)`, `UNIQUE idx_driver_earnings_order_id (order_id)`, `INDEX idx_driver_earnings_driver_created (driver_id, created_at)`.

---

### 13. `ratings` — proposal historis, deferred / INACTIVE_MVP
Q-ODR-009 menetapkan Rating deferred / INACTIVE_MVP. Tidak ada fitur, schema, perhitungan rating, maupun data rating sintetis yang disetujui. Bagian kolom di bawah tetap proposal historis, bukan model final: satu `order_id` unik dan hanya satu kolom skor/ulasan Customer belum memodelkan dua arah. Aktivasi dan schema memerlukan keputusan Owner baru serta gate (`TD-16/21`).

| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | `PRIMARY KEY AUTO_INCREMENT` | Identifier unik rating |
| `order_id` | `BIGINT UNSIGNED` | `NOT NULL`, `UNIQUE`, `FK -> orders(id) ON DELETE RESTRICT` | Maksimum 1 rating per pesanan |
| `skor` | `TINYINT UNSIGNED` | `NOT NULL`, `CHECK (skor BETWEEN 1 AND 5)` | Nilai bintang 1 sampai 5 |
| `ulasan` | `TEXT` | `NULL` | Komentar tertulis Pelanggan |
| `created_at` | `DATETIME(3)` | `NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Waktu pemberian rating |

**Index:** `PRIMARY KEY (id)`, `UNIQUE idx_ratings_order_id (order_id)`.

---

### 14. `complaints`
Menyimpan pengajuan keluhan terkait pesanan dan tindak lanjutnya oleh Admin.

| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | `PRIMARY KEY AUTO_INCREMENT` | Identifier unik keluhan |
| `order_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK -> orders(id) ON DELETE RESTRICT` | Pesanan yang dikeluhkan |
| `pelapor_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK -> users(id) ON DELETE RESTRICT` | Pelapor (`customer` atau `driver`; role scope final) |
| `kategori` | `VARCHAR(64)` | `NOT NULL` | Kategori keluhan (mis. tarif, layanan, perilaku, teknis) |
| `deskripsi` | `TEXT` | `NOT NULL` | Uraian keluhan |
| `status_keluhan` | `VARCHAR(24)` | `NOT NULL DEFAULT 'OPEN'`, `CHECK (status_keluhan IN ('OPEN', 'IN_PROGRESS', 'RESOLVED', 'CLOSED', 'REJECTED'))` | Status penanganan keluhan |
| `ditangani_oleh` | `BIGINT UNSIGNED` | `NULL`, `FK -> users(id) ON DELETE SET NULL` | Admin yang menangani keluhan |
| `tindak_lanjut` | `TEXT` | `NULL` | Catatan resolusi atau sanksi dari Admin |
| `created_at` | `DATETIME(3)` | `NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Waktu keluhan dicatat |
| `updated_at` | `DATETIME(3)` | `NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3)` | Waktu pembaruan terakhir |
| `closed_at` | `DATETIME(3)` | `NULL` | **Proposed (`PRD_S:§3.2`)**: waktu penyelesaian keluhan untuk mengukur metrik waktu penyelesaian |

**Index:** `PRIMARY KEY (id)`, `INDEX idx_complaints_status_created (status_keluhan, created_at)`, `INDEX idx_complaints_order_id (order_id)`, `INDEX idx_complaints_pelapor_id (pelapor_id)`.

---

### 15. `otp_challenges` *(Proposed — `TECHNICAL_PLAN.md` §7.2, `TD-08`, `TD-16`)*
Menyimpan challenge verifikasi kode OTP tanpa menyimpan kode OTP dalam bentuk plaintext.

| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | `PRIMARY KEY AUTO_INCREMENT` | Identifier unik challenge |
| `user_id` | `BIGINT UNSIGNED` | `NULL`, `FK -> users(id) ON DELETE SET NULL` | `NULL` bila OTP dipicu saat pra-registrasi; terisi saat login/reset |
| `purpose` | `VARCHAR(24)` | `NOT NULL`, `CHECK (purpose IN ('REGISTRATION', 'LOGIN', 'PASSWORD_RESET'))` | Tujuan verifikasi OTP |
| `identity_type` | `VARCHAR(16)` | Sketsa constraint, belum disahkan | Identitas tujuan dapat berupa nomor HP atau email yang telah diverifikasi; struktur fisik tetap TD-16/17 gated. |
| `identity_value` | `VARCHAR(191)` | `NOT NULL` | Nomor HP atau email target pengiriman OTP |
| `otp_hash` | `VARCHAR(255)` | `NOT NULL` | Hash kriptografis kode OTP (**bukan plaintext**) |
| `attempt_count` | `TINYINT UNSIGNED` | `NOT NULL DEFAULT 0` | Jumlah percobaan salah |
| `max_attempts` | `TINYINT UNSIGNED` | Sketsa `NOT NULL DEFAULT 5`, belum DDL disetujui | Policy konseptual: maksimal 5 percobaan per OTP; bentuk fisik/penyimpanan tetap gated. |
| `resend_available_at` | `DATETIME(3)` | `NOT NULL` | Waktu minimal sebelum kirim ulang diizinkan |
| `expires_at` | `DATETIME(3)` | `NOT NULL` | Waktu kedaluwarsa kode OTP |
| `verified_at` | `DATETIME(3)` | `NULL` | Waktu verifikasi berhasil (`NULL` jika belum) |
| `created_at` | `DATETIME(3)` | `NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Waktu challenge dibuat |

**Index:** `PRIMARY KEY (id)`, `INDEX idx_otp_identity_purpose (identity_value, purpose, created_at)`, `INDEX idx_otp_expires (expires_at)`.

---

### 16. `user_sessions` *(Proposed — `TECHNICAL_PLAN.md` §7.2, `TD-09`, `TD-16`)*
Menyimpan refresh token hash untuk rotasi sesi, pencabutan akses saat logout/reset password, dan kontrol multi-sesi.

| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | `PRIMARY KEY AUTO_INCREMENT` | Identifier unik sesi |
| `user_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK -> users(id) ON DELETE CASCADE` | Pemilik sesi |
| `refresh_token_hash` | `VARCHAR(255)` | `NOT NULL`, `UNIQUE` | Hash SHA-256 / kriptografis dari refresh token |
| `device_info` | `VARCHAR(191)` | `NULL` | Info perangkat/aplikasi klien (tanpa PII berlebih) |
| `ip_address` | `VARCHAR(45)` | `NULL` | Alamat IP IPv4/IPv6 saat sesi dibuat |
| `expires_at` | `DATETIME(3)` | Sketsa `NOT NULL`, belum disahkan | Batas sesi konseptual maksimum 7 hari dengan idle timeout 30 menit; jangan disamakan dengan lifetime access token. Kolom dan implementasi tetap TD-16/17 gated. |
| `revoked_at` | `DATETIME(3)` | `NULL` | Terisi saat logout, rotasi, reset password, atau suspend akun |
| `created_at` | `DATETIME(3)` | `NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Waktu sesi dimulai |

**Index:** `PRIMARY KEY (id)`, `UNIQUE idx_sessions_token_hash (refresh_token_hash)`, `INDEX idx_sessions_user_active (user_id, revoked_at, expires_at)`.

---

### 17. `notifications` *(Proposed — `TECHNICAL_PLAN.md` §7.2, `TD-18`, `TD-16`)*
Menyimpan daftar notifikasi *in-app* pengguna (dipisahkan dari mekanisme pengiriman push/SMS).

| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | `PRIMARY KEY AUTO_INCREMENT` | Identifier unik notifikasi |
| `user_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK -> users(id) ON DELETE CASCADE` | Penerima notifikasi |
| `order_id` | `BIGINT UNSIGNED` | `NULL`, `FK -> orders(id) ON DELETE SET NULL` | Referensi pesanan jika notifikasi terkait order |
| `event_type` | `VARCHAR(48)` | `NOT NULL` | Kode peristiwa (mis. `ORDER_OFFER`, `DRIVER_ASSIGNED`, `VERIFICATION_RESULT`) |
| `channel` | `VARCHAR(24)` | `NOT NULL DEFAULT 'IN_APP'`, `CHECK (channel IN ('IN_APP', 'PUSH', 'SMS'))` | Kanal pengiriman (pemetaan per event menunggu `PRD_S:D-19`) |
| `title` | `VARCHAR(120)` | `NOT NULL` | Judul notifikasi (Bahasa Indonesia) |
| `body` | `TEXT` | `NOT NULL` | Isi pesan aman (tanpa data sensitif/OTP/PII berlebih) |
| `payload_json` | `JSON` | `NULL` | Data navigasi deep-link klien (mis. `orderId`) |
| `is_read` | `BOOLEAN` | `NOT NULL DEFAULT FALSE` | Status sudah dibaca pada daftar in-app |
| `read_at` | `DATETIME(3)` | `NULL` | Waktu pengguna membaca notifikasi |
| `created_at` | `DATETIME(3)` | `NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Waktu notifikasi dibuat |

**Index:** `PRIMARY KEY (id)`, `INDEX idx_notifications_user_read_created (user_id, is_read, created_at)`.

---

### 18. `audit_logs` *(Proposed — `TECHNICAL_PLAN.md` §7.2, `TD-16`, `LP:NFR-12`)*
Menyimpan catatan audit *append-only* atas perubahan data sensitif dan aktivitas administratif.

| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | `PRIMARY KEY AUTO_INCREMENT` | Identifier unik log audit |
| `actor_id` | `BIGINT UNSIGNED` | `NULL`, `FK -> users(id) ON DELETE SET NULL` | Aktor pemicu (`NULL` jika proses sistem) |
| `actor_role` | `VARCHAR(20)` | `NOT NULL` | Peran aktor saat aksi terjadi (`admin`, `manager`, `driver`, `customer`, `system`) |
| `action` | `VARCHAR(64)` | `NOT NULL` | Kode aksi (mis. `DRIVER_VERIFICATION_DECIDED`, `DOCUMENT_FILE_ACCESSED`, `SERVICE_UPDATED`, `USER_STATUS_CHANGED`) |
| `target_type` | `VARCHAR(48)` | `NOT NULL` | Nama entitas target (mis. `drivers`, `driver_documents`, `services`, `users`, `complaints`) |
| `target_id` | `BIGINT UNSIGNED` | `NOT NULL` | ID record target |
| `old_values_json` | `JSON` | `NULL` | Ringkasan nilai sebelum perubahan (disanitasi; **tanpa** password, token, OTP, atau nomor KTP/SIM mentah) |
| `new_values_json` | `JSON` | `NULL` | Ringkasan nilai sesudah perubahan (disanitasi) |
| `request_id` | `VARCHAR(64)` | `NULL` | Correlation ID dari pipeline API |
| `ip_address` | `VARCHAR(45)` | `NULL` | Alamat IP sumber permintaan |
| `created_at` | `DATETIME(3)` | `NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Waktu pencatatan audit |

**Index:** `PRIMARY KEY (id)`, `INDEX idx_audit_logs_target (target_type, target_id, created_at)`, `INDEX idx_audit_logs_actor_created (actor_id, created_at)`, `INDEX idx_audit_logs_action_created (action, created_at)`.

---

### 19. `support_configs` *(Proposed — `TECHNICAL_PLAN.md` §7.2, `TD-22`, `TD-16`)*
Menyimpan konfigurasi saluran dukungan dan nomor darurat untuk fitur Bantuan (`PRD_S:AC-P11`, `DP:§24.5`) agar tidak di-hardcode di aplikasi klien.

| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | `PRIMARY KEY AUTO_INCREMENT` | Identifier unik konfigurasi |
| `config_key` | `VARCHAR(48)` | `NOT NULL`, `UNIQUE` | Kunci konfigurasi (mis. `CUSTOMER_ACTIVE_ORDER_HELP`) |
| `support_channel_type` | `VARCHAR(24)` | `NULL`, `CHECK (support_channel_type IS NULL OR support_channel_type IN ('PHONE', 'WHATSAPP', 'EMAIL', 'WEB_URL'))` | Jenis saluran dukungan (`TBD` `PRD_S:D-06, D-10`) |
| `support_contact_value` | `VARCHAR(191)` | `NULL` | Nomor/URL kontak dukungan terkonfigurasi (`NULL` bila belum ditetapkan) |
| `emergency_number` | `VARCHAR(32)` | `NULL` | Nomor darurat terkonfigurasi (`NULL` bila belum ditetapkan, tanpa nomor fiktif) |
| `is_active` | `BOOLEAN` | `NOT NULL DEFAULT TRUE` | Status aktif konfigurasi |
| `updated_by` | `BIGINT UNSIGNED` | `NULL`, `FK -> users(id) ON DELETE SET NULL` | Admin yang terakhir mengubah konfigurasi |
| `updated_at` | `DATETIME(3)` | `NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3)` | Waktu pembaruan terakhir |

**Index:** `PRIMARY KEY (id)`, `UNIQUE idx_support_configs_key (config_key)`.

---

## H. Relasi Antar Tabel

| Relasi | Tipe | Penjelasan & Alasan Kebutuhan |
|---|---|---|
| `users` ↔ `drivers` | `1 : 0..1` | Tidak semua pengguna adalah Driver (`customer`, `admin`, `manager` tidak punya baris di `drivers`). Pengguna `driver` memiliki tepat satu profil operasional (`drivers.user_id UNIQUE`). |
| `drivers` → `vehicles` | `1 : N` | Satu Driver dapat mendaftarkan lebih dari satu kendaraan (`Laporan Project.docx` §5.3.1). Mekanisme pemilihan 1 kendaraan aktif & verifikasi per kendaraan (`active_vehicle_id`, `service_id`, `verification_status`) menunggu pengesahan `TD-36`. |
| `services` → `vehicles` | `1 : N` | Mapping yang ditetapkan tetap OJEK/MOBIL. Dukungan kendaraan/capability untuk FOOD/DELIVERY belum ditetapkan dan tidak disimpulkan dari relasi ini (`CR001-TBD-03`). |
| `drivers` → `driver_documents` | `1 : N` | Driver mengunggah KTP, SIM, dan STNK, serta dapat mengunggah ulang versi baru apabila dokumen ditolak Admin (`LP` Alt #2, `PRD_S:§6.2.B`). |
| `users` → `driver_documents` | `1 : N` | Menghubungkan setiap pemeriksaan dokumen ke Admin pemeriksa (`diverifikasi_oleh`) untuk akuntabilitas operasional (`PRD_S:FR-05`). |
| `users` → `orders` | `1 : N` | Satu Pelanggan (`customer_id`) dapat membuat banyak pesanan; setiap pesanan dimiliki oleh tepat satu Pelanggan (`Laporan Project.docx` §5.3.1). |
| `drivers` → `orders` | `0..1 : N` | Saat pesanan dibuat dan dalam pencarian, `driver_id` bernilai `NULL`. Setelah satu Driver mengklaim tawaran secara atomik, `driver_id` terisi; satu Driver dapat menyelesaikan banyak pesanan dari waktu ke waktu. |
| `vehicles` → `orders` | `0..1 : N` | Menyimpan kendaraan spesifik yang digunakan Driver pada pesanan tersebut agar informasi plat nomor dan model kendaraan pada `AC-P09` dan riwayat tetap akurat meskipun Driver mengganti kendaraan aktif di kemudian hari. |
| `services` → `orders` | `1 : N` | Setiap pesanan memilih tepat satu layanan (`Ojek` atau `Mobil`). |
| `promos` → `orders` | `0..1 : N` | Relasi konseptual dipertahankan. Pemakaian promo pada tiap service order mengikuti rule serta release gate CR-001; tidak ditetapkan otomatis oleh kolom nullable. |
| `orders` → `order_offers` ← `drivers` | `1 : N` & `1 : N` | Memecah relasi banyak-ke-banyak antara order dan kandidat Driver saat matching, mencatat urutan penawaran, status (`PENDING`/`ACCEPTED`/`REJECTED`/`EXPIRED`), dan mencegah tawaran ganda atau race condition (`LP:FR-11, 12`). |
| `orders` → `order_status_history` | `1 : N` | Menyimpan jejak setiap perubahan status pesanan untuk pelacakan kronologis dan audit (`PRD_S:§10`). |
| `drivers` → `driver_locations` & `orders` → `driver_locations` | `1 : N` & `0..1 : N` | Driver mengirim GPS baik saat menunggu order (`order_id = NULL`) maupun saat order berlangsung (`order_id` terisi), sehingga posisi dapat ditelusuri untuk pelacakan maupun investigasi keluhan. |
| `orders` ↔ `payments` | `1 : 1` | Order dan payment mempunyai state terpisah. Kebutuhan metode CASH/QRIS/E-Wallet eksternal pascalayanan final; relasi/cardinality pembayaran dan attempt belum disahkan. |
| `orders` ↔ `driver_earnings` ← `drivers` | `1 : 0..1` & `1 : N` | Setiap pesanan yang memenuhi syarat menghasilkan paling banyak satu catatan pendapatan Driver & komisi (`order_id UNIQUE`), hanya diisi final setelah `TD-15` disahkan. |
| `orders` ↔ `ratings` | `1 : 0..1` | Historis dari Laporan Project (`order_id UNIQUE`); nonaktif di MVP sesuai Q-ODR-009. Bukan relasi fisik yang disetujui. |
| `orders` → `complaints` & `users` → `complaints` | `1 : N` & `1 : N` | Satu pesanan dapat memiliki keluhan dari `pelapor_id` dan ditindaklanjuti oleh Admin (`ditangani_oleh`). |
| `users` → `otp_challenges`, `user_sessions`, `notifications`, `audit_logs` | `1 : N` | Mendukung autentikasi OTP, manajemen sesi/token, kotak masuk notifikasi in-app, serta jejak audit keamanan per aktor. |

---

## I. Aturan Bisnis pada Database

Seluruh aturan di bawah ini diturunkan langsung dari `TECHNICAL_PLAN.md`, `PRD_SistemTransportasiOnline.md`, dan `Laporan Project.docx`. Aturan yang masih menunggu persetujuan ditandai eksplisit sebagai `TBD`.

1. **Registrasi dan Akun Pengguna (`PRD_S:FR-01`, `FR-02`, `FR-03`, `D-07`, `TD-08`):**
   - Registrasi publik hanya boleh membuat akun dengan `role = 'customer'` atau `role = 'driver'`. Pembuatan akun `admin` dan `manager` dilarang melalui endpoint publik dan hanya dilakukan melalui provisioning internal (`TECHNICAL_PLAN.md` §9).
   - Policy konseptual mewajibkan nomor HP dan email terisi saat registrasi, serta password + OTP; verifikasi salah satu identitas menyelesaikan registrasi. Sketsa nullability dan constraint pada tabel bukan DDL final dan tetap menunggu TD-16/17.
   - Akun baru berada pada status nonaktif (`PENDING_OTP`) hingga verifikasi `otp_challenges` berhasil (`LP:FR-02`).

2. **Peran dan Hak Akses (`LP:FR-05`, `PRD_S:D-15`, `D-16`, `TD-10`, `TD-26`, `TD-29`):**
   - Akun `manager` terpisah penuh dari `admin` (`PRD_S:§5.4`, `§6.4`) dan berhak akses *read-only* secara default.
   - Driver yang berstatus verifikasi `PENDING`, `UNDER_REVIEW`, atau `REJECTED` tetap dapat login untuk memeriksa status dan mengunggah ulang dokumen, tetapi dilarang oleh backend beralih ke `status_ketersediaan = 'ONLINE'` (`TECHNICAL_PLAN.md` §9).

3. **Data Kendaraan Driver (`LP:FR-03`, `AC-D04`, `TD-36`):**
   - Satu Driver dapat memiliki banyak kendaraan di `vehicles`, namun nomor plat (`plat_nomor`) harus unik di sistem.
   - Driver hanya boleh ditugaskan ke `orders` jika kendaraan yang aktif sesuai dengan `orders.service_id` (`Ojek/MOTOR dan Mobil/MOBIL; mapping Makanan/Kirim mengikuti capability yang disetujui dan kendaraan Kirim TBD; semua mengikuti verifikasi TD-36`.

4. **Pemesanan Perjalanan (`PRD_S:FR-09`, `AC-P06`, `AC-P07`):**
   - Pembuatan pesanan wajib menyertakan `idempotency_key` yang unik per `customer_id` (`UNIQUE(customer_id, idempotency_key)`), sehingga pengulangan permintaan akibat gangguan koneksi tidak pernah menghasilkan dua baris `orders` (`PRD_S:AC-P07`).
   - Koordinat jemput dan tujuan wajib valid dan tidak boleh identik (`pickup != dropoff`, `LP:FR-07`).
   - Pembuatan `orders` dan baris awal `payments` (`metode_pembayaran = 'CASH'`, `status_pembayaran = 'PENDING'`) wajib dilakukan secara atomik dalam satu transaksi database (`TECHNICAL_PLAN.md` §10).

5. **Penentuan Driver / Matching (`PRD_S:FR-10`, `FR-11`, `FR-12`, `D-13`, `D-23`, `TD-12`):**
   - Kandidat Driver harus memenuhi: `users.status_akun = 'ACTIVE'`, `drivers.status_verifikasi = 'APPROVED'`, `drivers.status_ketersediaan = 'ONLINE'`, tidak memiliki pesanan aktif lain, memiliki kendaraan layak untuk `service_id`, serta lokasi terakhir belum kedaluwarsa (`last_location_updated_at` valid per `TD-37`).
   - Klaim tawaran (`POST /orders/{id}/accept`) wajib dijalankan dalam transaksi database dengan penguncian kondisional (`orders.status_pesanan = 'SEARCHING'` dan `order_offers.status_penawaran = 'PENDING'`) sehingga hanya satu Driver yang dapat mengklaim satu pesanan (`PRD_S:§12.2`).
   - Penolakan (`REJECTED`) atau kedaluwarsa (`EXPIRED`) pada `order_offers` membuat sistem mencari kandidat berikutnya atau berakhir ke `NO_DRIVER`.

6. **Status Perjalanan (`PRD_S:FR-14`, `§12`, `D-23`, `TD-13`):**
   - Status pesanan hanya boleh bergerak maju mengikuti state machine resmi di server (`CREATED` → `SEARCHING` → `ACCEPTED` → `DRIVER_EN_ROUTE` → [`DRIVER_ARRIVED` opsional `TBD D-23`] → `IN_TRIP` → `COMPLETED`), dengan pengecekan `orders.version`.
   - Pelanggan **tidak pernah** dapat mengubah status pesanan menjadi `COMPLETED` (`PRD_S:§7.3`, `DP §24.2`).

7. **Pembatalan (`PRD_S:FR-09`, `§7.5`, `§12.3`, `D-09`, `TD-13`):**
   - Siapa yang boleh membatalkan per status, batas waktu pembatalan gratis, apakah pembatalan saat `IN_TRIP` diperbolehkan pada kondisi darurat, dan besaran `cancellation_fee` tetap **`TBD` (`PRD_S:D-09`, `DP:D-17`)**.
   - Nominal `cancellation_fee` hanya boleh dihitung oleh backend dan tidak boleh berasal dari input klien.

8. **Pembayaran Tunai (`PRD_S:FR-16`, `§7.6`, `AC-I03`, `D-18`, `TD-03`, `TD-14`):**
   - Final Lock menetapkan Tunai, QRIS dan E-Wallet eksternal setelah layanan selesai. Kalimat CASH-only di dokumen ini adalah proposal pra-lock; implementasi tetap GATED sesuai detail TD-14/16/17/34.
   - Status `orders.status_pesanan = 'COMPLETED'` **tidak otomatis** mengubah `payments.status_pembayaran` menjadi `'PAID'`.
   - Transisi `payments.status_pembayaran` menjadi `'PAID'` (aktor pengonfirmasi, waktu pelunasan, bukti, dan sengketa) **diblokir sampai `TD-14` (`PRD_S:D-18`) disetujui**.

9. **Tarif Perjalanan (`PRD_S:FR-08`, `D-25`, `TD-11`):**
   - Formula tarif (tarif dasar, per km, per menit, minimum, pembulatan, dan masa berlaku `estimate_ref`) berasal sepenuhnya dari backend dan tetap **`TBD` (`PRD_S:D-25`, `TD-11`)**.
   - Selama `TD-11` belum disahkan, sistem tidak boleh menampilkan angka tarif final operasional sebagai data nyata.

10. **Komisi dan Pendapatan Driver (`PRD_S:FR-18`, `§3.2`, `§6.4`, `D-17`, `TD-15`):**
    - `driver_earnings.komisi_perusahaan` dan `driver_earnings.pendapatan_driver` tidak boleh diisi angka final maupun ditampilkan sebagai laporan resmi sebelum formula, pembulatan, dan aturan pada kasus pembatalan disetujui melalui **`PRD_S:D-17` (`TD-15`)**.

11. **Riwayat Transaksi (`PRD_S:FR-15`, `AC-P14`, `AC-D08`, `DP §24.7`):**
    - Semua pesanan tersimpan di `orders`.
    - Pada tampilan riwayat **Transaksi** Pelanggan (`DP §24.7`, `TECHNICAL_PLAN.md` §8.2), query hanya menampilkan pesanan yang memiliki relevansi pembayaran (mengecualikan `NO_DRIVER` dan `CANCELLED` tanpa biaya pembatalan).

12. **Notifikasi (`PRD_S:FR-24`, `D-19`, `TD-18`):**
    - Notifikasi *in-app* disimpan pada `notifications`, terpisah dari pengiriman eksternal push/SMS (`PRD_S:§8`, `D-19`). Payload notifikasi dilarang menyertakan kredensial, OTP, atau PII yang tidak relevan.

13. **Laporan Manajemen (`PRD_S:FR-23`, `§6.4`, `D-14`, `D-15`, `TD-23`):**
    - Sumber laporan Manajer membaca langsung data operasional yang sah (`orders`, `payments`, `driver_earnings`, `services`), bukan angka simulasi/hardcode.
    - Definisi KPI/zona waktu/periode agregasi tetap TD-23. Manager tidak memutasi data operasional. Ekspor CSV sebagai salinan read-only dapat dipertimbangkan hanya sesuai kebijakan Phase 6F-A dan setelah permission, sumber, data, serta gate relevan terpenuhi.

---

## J. Status dan Lifecycle Data

### J.1 Status Akun (`users.status_akun`)
| Nilai Status | Makna | Hak Operasional |
|---|---|---|
| `PENDING_OTP` | Akun terdaftar, kode OTP belum terverifikasi (`LP:FR-02`) | Tidak dapat mengakses fitur utama sebelum OTP terverifikasi. |
| `ACTIVE` | Akun aktif dan terverifikasi | Dapat login dan mengakses fitur sesuai `role` dan status Driver. |
| `SUSPENDED` | Dibekukan sementara (mis. pelanggaran atau lockout keamanan) | Ditolak akses operasional; sesi aktif di `user_sessions` dicabut (`revoked_at`). |
| `BLOCKED` | Diblokir permanen oleh Admin berizin | Tidak dapat login atau membuat pesanan/menerima order. |
| `DELETED` | Ditandai terhapus/nonaktif sesuai kebijakan privasi (`TD-28`) | Akses dinonaktifkan; data transaksi tetap terjaga secara teranonimasi/terbatas sesuai aturan retensi (`TBD D-20`). |

### J.2 Status Verifikasi & Ketersediaan Driver (`drivers`)
- **`drivers.status_verifikasi`:** `PENDING` (baru daftar/belum unggah lengkap) → `UNDER_REVIEW` (dokumen masuk antrean Admin) → `APPROVED` (disetujui Admin, layak `ONLINE`) atau `REJECTED` (ditolak disertai `verification_note` & `driver_documents.catatan_admin`, Driver dapat unggah ulang → kembali ke `PENDING`/`UNDER_REVIEW`).
- **`drivers.status_ketersediaan`:** `OFFLINE` ↔ `ONLINE` (hanya jika `status_verifikasi = 'APPROVED'` dan kendaraan layak sesuai `TD-36`) → `ON_TRIP` (otomatis oleh backend saat mengklaim `orders`) → kembali ke `ONLINE`/`OFFLINE` setelah order mencapai status terminal.

### J.3 Status Dokumen (`driver_documents.status_verifikasi`) & Kendaraan (`vehicles.verification_status`)
- **`driver_documents.status_verifikasi`:** `PENDING` → `APPROVED` / `REJECTED`. Jika Driver mengunggah ulang jenis dokumen yang sama, dokumen lama ditandai `SUPERSEDED` dan dokumen baru dibuat dengan `document_version + 1`.
- **`vehicles.verification_status` (`Proposed / TBD TD-36`):** `PENDING` → `APPROVED` / `REJECTED`.

### J.4 Status Pemesanan dan Perjalanan (`orders.status_pesanan`) & Tabel Transisi
Pemetaan kode enum `Proposed` (`TECHNICAL_PLAN.md` §13.1) terhadap status konseptual `PRD_S` §12.1:

| Kode Enum (`Proposed TD-13`) | Label Konseptual (`PRD_S §12.1`) | Tipe | Makna |
|---|---|---|---|
| `CREATED` | Dibuat | Transien Awal | Pesanan dibuat dan divalidasi backend |
| `SEARCHING` | Mencari Driver | Aktif | Sistem mencari kandidat Driver dan mengirim `order_offers` |
| `ACCEPTED` | Driver Ditemukan | Aktif | Satu Driver mengklaim pesanan secara atomik |
| `DRIVER_EN_ROUTE` | Menuju Penjemputan | Aktif | Driver bergerak menuju titik jemput |
| `DRIVER_ARRIVED` | *(TBD `PRD_S:D-23`)* | Aktif *(Opsional)* | Driver tiba di titik jemput (belum final: status tersendiri vs event sebelum `START_TRIP`) |
| `IN_TRIP` | Dalam Perjalanan | Aktif | Pelanggan dijemput dan perjalanan menuju tujuan berlangsung |
| `COMPLETED` | Selesai | Terminal | Perjalanan mencapai tujuan (tidak otomatis `PAID`) |
| `CANCELLED` | Dibatalkan | Terminal | Pesanan dibatalkan sesuai aturan (`TD-13`) |
| `NO_DRIVER` | Driver Tidak Ditemukan | Terminal | Pencarian berakhir tanpa Driver yang menerima (`TD-12`) |

**Tabel Transisi Status `orders`:**

| Dari Status | Ke Status | Pemicu / Aktor | Kondisi & Validasi Database / Backend |
|---|---|---|---|
| `(awal)` | `CREATED` | Backend (`POST /orders`) | `Idempotency-Key` unik per `customer_id`; buat `orders` + `payments` atomik. |
| `CREATED` | `SEARCHING` | Backend / Matching | Mulai pencarian kandidat; `version` bertambah. |
| `SEARCHING` | `ACCEPTED` | Driver (`POST /orders/{id}/accept`) | Update atomik `WHERE id = ? AND status_pesanan = 'SEARCHING' AND version = ?`; isi `driver_id`, `vehicle_id`, ubah offer menjadi `ACCEPTED`, batalkan offer `PENDING` lain, dan ubah `drivers.status_ketersediaan = 'ON_TRIP'`. |
| `SEARCHING` | `NO_DRIVER` | Backend / Matching | Seluruh kandidat habis atau batas pencarian tercapai (`TD-12`). Tidak boleh dipicu oleh offline klien. |
| `SEARCHING` | `CANCELLED` | Pelanggan / Backend (`PRD_S:D-09`) | Catat `cancelled_by_role`, `cancelled_by_user_id`, `cancellation_reason`; batalkan offer `PENDING` aktif. |
| `ACCEPTED` | `DRIVER_EN_ROUTE` | Driver assigned (`START_PICKUP`) | Validasi `orders.driver_id = callerDriverId` dan `version`. |
| `ACCEPTED` | `CANCELLED` | Aktor berwenang (`TBD PRD_S:D-09`) | Validasi kelayakan aktor & hitung `cancellation_fee` di server (`TD-13`); kembalikan `drivers.status_ketersediaan` bila relevan. |
| `DRIVER_EN_ROUTE` | `DRIVER_ARRIVED` *(TBD)* / `IN_TRIP` | Driver assigned | Jika `DRIVER_ARRIVED` disetujui sebagai status pada `PRD_S:D-23`, `DRIVER_EN_ROUTE → DRIVER_ARRIVED → IN_TRIP`; jika hanya event, langsung ke `IN_TRIP`. |
| `DRIVER_EN_ROUTE` | `CANCELLED` | Aktor berwenang (`TBD PRD_S:D-09`) | Validasi aturan pembatalan & biaya (`TD-13`). |
| `IN_TRIP` | `COMPLETED` | Driver assigned (`COMPLETE_TRIP`), disahkan Backend | Tetapkan `waktu_selesai` & `tarif` final (hanya jika `TD-11` disahkan); kembalikan `drivers.status_ketersediaan`. **Tidak** mengubah `payments.status_pembayaran` menjadi `PAID`. |
| `IN_TRIP` | `CANCELLED` | *(TBD Darurat `PRD_S:D-09`)* | **Dinonaktifkan secara default** sampai kebijakan kondisi darurat dan tarif parsial disetujui (`TD-13`). |
| `COMPLETED`, `CANCELLED`, `NO_DRIVER` | *(Terminal)* | — | Dilarang melakukan transisi normal lanjutan. |

### J.5 Status Penawaran (`order_offers.status_penawaran`)
`PENDING` → `ACCEPTED` (klaim berhasil) | `REJECTED` (Driver menolak) | `EXPIRED` (melewati `expires_at` tanpa respons) | `CANCELLED` (dibatalkan sistem karena order dibatalkan Pelanggan atau diklaim Driver lain).

### J.6 Status Pembayaran (`payments.status_pembayaran`) & Pembatalan
- **Pembayaran Tunai MVP (`TD-14`):**
  - Saat `orders` dibuat: `payments.status_pembayaran = 'PENDING'` (atau `'UNPAID'` saat perjalanan selesai menunggu pembayaran).
  - Transisi ke `'PAID'` **tidak diaktifkan** sampai `PRD_S:D-18` (`TD-14`) menetapkan aktor pengonfirmasi, waktu pencatatan lunas, bukti, dan penanganan sengketa.
  - Bila order berakhir `NO_DRIVER` atau `CANCELLED` tanpa biaya (`cancellation_fee = 0 / NULL`), `payments.status_pembayaran` diubah menjadi `'CANCELLED'`/`'VOID'` sehingga dikecualikan dari daftar Transaksi aktif Pelanggan (`DP §24.7`).
  - Bila `CANCELLED` memiliki `cancellation_fee > 0` (jika disetujui `PRD_S:D-09`), `payments.jumlah` diisi sebesar `cancellation_fee` dan muncul pada daftar Transaksi dengan status pembayaran tertagih sesuai mekanisme `TD-14`.

### J.7 Status Keluhan (`complaints.status_keluhan`)
`OPEN` (keluhan tercatat) → `IN_PROGRESS` (ditangani Admin `ditangani_oleh`) → `RESOLVED` / `CLOSED` (selesai dengan `tindak_lanjut` dan `closed_at`) atau `REJECTED` (tidak valid).

---

## K. Indexing dan Optimasi

### K.1 Daftar Index Utama

| Tabel | Nama Index | Kolom | Jenis | Alasan Optimasi |
|---|---|---|---|---|
| `users` | `idx_users_no_hp`, `idx_users_email` | `(no_hp)`, `(email)` | `UNIQUE` | Lookup cepat saat login, registrasi, dan pencegahan duplikasi identitas. |
| `users` | `idx_users_role_status` | `(role, status_akun)` | `Composite` | Daftar pengguna Admin berdasarkan peran dan status akun. |
| `drivers` | `idx_drivers_user_id` | `(user_id)` | `UNIQUE` | Join 1:1 dari akun pengguna ke profil Driver saat autentikasi/order. |
| `drivers` | `idx_drivers_matching` | `(status_verifikasi, status_ketersediaan, last_location_updated_at)` | `Composite` | Mempercepat penyaringan kandidat Driver `APPROVED`, `ONLINE`, dan lokasi segar sebelum perhitungan Haversine. |
| `vehicles` | `idx_vehicles_plat_nomor` | `(plat_nomor)` | `UNIQUE` | Mencegah duplikasi kendaraan berdasarkan plat nomor. |
| `vehicles` | `idx_vehicles_driver_service` | `(driver_id, service_id, verification_status)` | `Composite` | Memeriksa kendaraan milik Driver yang cocok layanan dan terverifikasi (`TD-36`). |
| `driver_documents` | `idx_driver_docs_driver_type` | `(driver_id, jenis_dokumen, status_verifikasi)` | `Composite` | Mengambil dokumen aktif/terbaru Driver dan menampilkan status verifikasi (`AC-D03`). |
| `driver_documents` | `idx_driver_docs_status` | `(status_verifikasi, created_at)` | `Composite` | Antrean verifikasi dokumen pada Website Admin (`GET /admin/driver-verifications`). |
| `orders` | `idx_orders_customer_idempotency` | `(customer_id, idempotency_key)` | `UNIQUE Composite` | Menjamin idempotensi `POST /orders` (`AC-P07`) pada level database. |
| `orders` | `idx_orders_status_waktu` | `(status_pesanan, waktu_pesan)` | `Composite` | **Indeks wajib Laporan Project §5.3.2** untuk monitoring pesanan aktif/selesai Admin dan filter status berdasarkan waktu. |
| `orders` | `idx_orders_customer_waktu` | `(customer_id, waktu_pesan)` | `Composite` | Query riwayat pesanan & transaksi Pelanggan (`GET /orders`) dengan pengurutan terbaru. |
| `orders` | `idx_orders_driver_waktu` | `(driver_id, waktu_pesan)` | `Composite` | Query riwayat pekerjaan Driver (`AC-D08`) dan pengecekan order aktif Driver. |
| `orders` | `idx_orders_waktu_pesan` | `(waktu_pesan)` | `Single` | Filter periode tanggal pada laporan Manajer (`AC-M04`). |
| `order_offers` | `idx_order_offers_order_driver` | `(order_id, driver_id)` | `UNIQUE Composite` | Mencegah pengiriman tawaran ganda ke Driver yang sama pada satu order. |
| `order_offers` | `idx_order_offers_driver_status` | `(driver_id, status_penawaran, expires_at)` | `Composite` | Pengambilan daftar offer aktif di Aplikasi Driver (`GET /drivers/me/offers`). |
| `order_offers` | `idx_order_offers_status_expires` | `(status_penawaran, expires_at)` | `Composite` | Query background worker untuk menandai offer yang sudah melewati timeout (`EXPIRED`). |
| `order_status_history` | `idx_order_status_history_order` | `(order_id, created_at)` | `Composite` | Menampilkan linimasa perubahan status per pesanan. |
| `driver_locations` | `idx_driver_locations_driver_waktu` | `(driver_id, waktu_catat)` | `Composite` | **Indeks wajib Laporan Project §5.3.2** untuk riwayat pergerakan Driver. |
| `driver_locations` | `idx_driver_locations_order_waktu` | `(order_id, waktu_catat)` | `Composite` | **Indeks wajib `TECHNICAL_PLAN` §7.1** untuk pelacakan rute order aktif dan audit sengketa keluhan. |
| `payments` | `idx_payments_order_id` | `(order_id)` | `UNIQUE` | Relasi 1:1 dan lookup cepat detail pembayaran per pesanan. |
| `payments` | `idx_payments_status_waktu` | `(status_pembayaran, waktu_bayar)` | `Composite` | Filter status pembayaran oleh Admin dan agregasi pembayaran lunas (setelah `TD-14`). |
| `driver_earnings` | `idx_driver_earnings_driver_created` | `(driver_id, created_at)` | `Composite` | Ringkasan dan riwayat pendapatan per Driver pada periode tertentu (`AC-D09`). |
| `complaints` | `idx_complaints_status_created` | `(status_keluhan, created_at)` | `Composite` | Antrean penanganan keluhan Admin (`GET /admin/complaints`). |
| `notifications` | `idx_notifications_user_read_created` | `(user_id, is_read, created_at)` | `Composite` | Daftar notifikasi in-app dan hitungan badge belum dibaca. |
| `audit_logs` | `idx_audit_logs_target`, `idx_audit_logs_actor_created` | `(target_type, target_id, created_at)`, `(actor_id, created_at)` | `Composite` | Penelusuran jejak audit per objek/aktor oleh Admin/Auditor. |

### K.2 Pertimbangan Query Utama

1. **Query Pencarian Driver (`LP:NFR-01` target awal ≤ 10 detik):**
   - Backend terlebih dahulu memfilter kandidat pada tabel `drivers` menggunakan `idx_drivers_matching` (`status_verifikasi = 'APPROVED'`, `status_ketersediaan = 'ONLINE'`, `last_location_updated_at >= NOW(3) - INTERVAL ? SECOND`) serta *bounding box* koordinat `lat_terakhir` & `lng_terakhir`, baru menghitung jarak **Haversine** atas himpunan kecil kandidat tersebut agar tidak melakukan *full table scan* dan tidak menyentuh tabel `driver_locations`.
2. **Query Riwayat Perjalanan (`AC-P14`, `AC-D08`):**
   - Menggunakan pagination (`LIMIT`/`OFFSET` atau *keyset/cursor pagination* berbasis `waktu_pesan`) yang memanfaatkan `idx_orders_customer_waktu` dan `idx_orders_driver_waktu`, disertai `LEFT JOIN payments` dan `JOIN services` agar hanya satu query efisien.
3. **Query Laporan Manajemen (`AC-M01`–`AC-M06`):**
   - Agregasi periode menggunakan rentang tertutup-terbuka (`waktu_pesan >= ? AND waktu_pesan < ?`) dalam UTC (berdasarkan zona waktu operasional `PRD_S:D-14`) agar memanfaatkan `idx_orders_waktu_pesan` tanpa membungkus kolom dengan fungsi seperti `DATE(waktu_pesan)` yang mematikan index.
   - Index tidak ditambahkan pada kolom kardinalitas rendah secara terpisah (mis. `jenis_kelamin`, `metode_pembayaran` tunggal) atau kolom teks panjang (`deskripsi`, `tindak_lanjut`) untuk menghindari overhead tulis pada tabel transaksi.

---

## L. Keamanan dan Integritas

1. **Penyimpanan Kredensial & OTP (`LP:NFR-04`, `PRD_S:NFR-04`):**
   - Policy Owner memilih Argon2id secara konseptual; password tidak pernah disimpan atau dicatat dalam bentuk plaintext. Parameter Argon2id dan implementasi produksi masih OPEN/TBD dan tidak ada persetujuan DDL.
   - Kode OTP pada `otp_challenges.otp_hash` dan refresh token pada `user_sessions.refresh_token_hash` disimpan dalam bentuk hash; kode OTP asli tidak pernah disimpan di tabel maupun log teks (`TECHNICAL_PLAN.md` §14, §19).
2. **Perlindungan Data Pribadi (`LP:NFR-04`, `NFR-06`, UU No. 27 Tahun 2022 PDP):**
   - `driver_documents.nomor_dokumen_encrypted` dan `vehicles.no_stnk_encrypted` dienkripsi di lapisan aplikasi sebelum disimpan menggunakan **AES-256-GCM** dengan manajemen kunci terpisah dari database (`TECHNICAL_PLAN.md` §15).
   - Berkas fisik dokumen Driver disimpan di private storage (`file_storage_key`) dan hanya dapat diakses oleh pemilik atau Admin berizin verifikasi melalui endpoint proxy/signed URL berumur singkat dengan pencatatan ke `audit_logs` (`TD-27`).
   - Query untuk Driver maupun Manajer menerapkan prinsip minimisasi data (Driver tidak membaca data akun Pelanggan yang tidak relevan dengan penjemputan; Manajer hanya menerima data agregat tanpa akses KTP/SIM atau koordinat mentah individu).
3. **Foreign Key, Constraint, & Pencegahan Duplikasi Transaksi (`LP:NFR-07`, `PRD_S:NFR-07`, `NFR-09`):**
   - Semua operasi penulisan penting memakai *prepared statements* (query terparameterisasi) untuk mencegah SQL injection.
   - Duplikasi pesanan saat retry dicegah oleh `UNIQUE(customer_id, idempotency_key)` pada `orders`.
   - Klaim order oleh dua Driver bersamaan dicegah oleh transaksi MySQL + pengecekan `orders.version` + `order_offers.status_penawaran = 'PENDING'`.
   - Duplikasi pembayaran atau perhitungan pendapatan per order dicegah oleh `UNIQUE(order_id)` pada `payments` dan `driver_earnings`.
4. **Audit Log *Append-Only* (`LP:NFR-12`, `PRD_S:AC-A09`):**
   - Akun koneksi database yang digunakan aplikasi backend hanya diberi hak `SELECT` dan `INSERT` pada `audit_logs` serta `order_status_history` (tanpa hak `UPDATE` atau `DELETE`), sehingga pengguna aplikasi maupun Admin operasional tidak dapat memodifikasi atau menghapus jejak audit.
5. **Pengaturan Akses Berdasarkan Role (`PRD_S:AC-I04`, `AC-I05`):**
   - Enforsemen RBAC dan kepemilikan (`customer_id = me`, `driver_id = me`) dilakukan di backend sebelum query atau sesudah pengambilan baris.
   - Role `manager` dibatasi hanya membaca endpoint/query laporan teragregasi dan dilarang mengakses tabel operasional mentah untuk mutasi (`TD-10`, `TD-29`).

---

## M. Seed Data

Seed data hanya digunakan pada lingkungan **`development` dan `staging/testing`**, dipisahkan penuh dari database `production` (`TECHNICAL_PLAN.md` §18 & §20.1), dan **dilarang** menggunakan data pribadi nyata (nama asli masyarakat, nomor HP/email nyata, nomor KTP/SIM/STNK asli).

### M.1 Data Master Wajib Awal
1. **Tabel `services` (Hanya Layanan MVP):**
   - Baris 1: `kode_layanan = 'OJEK'`, `nama_layanan = 'Ojek'`, `status_aktif = TRUE`.
   - Baris 2: `kode_layanan = 'MOBIL'`, `nama_layanan = 'Mobil'`, `status_aktif = TRUE`.
   - **Catatan Gate `TD-11` (`PRD_S:D-25`):** Kolom tarif (`tarif_dasar`, `tarif_per_km`, `tarif_per_menit`, `tarif_minimum`) pada seed pengembangan diisi `0.00` atau angka *placeholder sandbox* yang ditandai jelas hanya untuk pengujian struktur, **bukan** tarif produksi resmi sebelum `TD-11` disetujui.
   - Seed mengenali empat kode resmi OJEK, MOBIL, FOOD, DELIVERY; status aktif mengikuti keputusan fase rilis/operasional TBD dan tidak boleh diasumsikan.

### M.2 Data Konfigurasi & Akun Uji (Khusus Dev/Testing — Non-Produksi)
2. **Tabel `support_configs`:**
   - Baris `CUSTOMER_ACTIVE_ORDER_HELP`: pada kondisi awal sebelum `TD-22` (`PRD_S:D-06, D-10`) diputuskan, nilai `support_contact_value` dan `emergency_number` dibiarkan `NULL` (untuk menguji *empty state* jujur tanpa nomor fiktif sesuai `TECHNICAL_PLAN.md` §17.4), sedangkan di fixture test dapat memakai nomor dummy terisolasi yang ditandai sebagai data uji.
3. **Akun Uji Sintetis pada `users`, `drivers`, `vehicles`, `driver_documents`:**
   - 1 akun Pelanggan uji (`role = 'customer'`, `status_akun = 'ACTIVE'`, identitas sintetis mis. `pelanggan.test@example.invalid`).
   - 2 akun Driver uji (`role = 'driver'`):
     - Driver A: `status_verifikasi = 'APPROVED'`, 1 kendaraan `MOTOR` (layanan `OJEK`, plat fiktif `XX0001TEST`) untuk uji alur pemesanan.
     - Driver B: `status_verifikasi = 'PENDING'` untuk uji penolakan `403` saat mencoba `ONLINE`.
   - 1 akun Admin uji (`role = 'admin'`, provisioning internal/seed dev saja).
   - 1 akun Manajer uji (`role = 'manager'`, provisioning internal/seed dev saja) untuk menguji pemisahan RBAC Admin vs Manajer.
   - **Larangan:** Seed data transaksi (`orders`, `payments`, `driver_earnings`) **tidak** boleh dimasukkan ke database produksi agar dashboard Manajer tidak menampilkan data simulasi sebagai transaksi nyata (`PRD_S:§6.4`, `§8`).

---

## N. Migration Strategy

Strategi migrasi database disusun bertahap mengikuti roadmap `Fase 0, 1A–1E, 2` pada `PRD_S §14` dan `TECHNICAL_PLAN.md` §20:

1. **Konvensi & Pengelolaan Versi (`TD-17`):**
   - Seluruh perubahan skema disimpan sebagai berkas migrasi SQL/tool migrasi bernomor urut di `BackEnd/src/db/migrations/` (mis. `0001_init_users_auth.sql`, `0002_drivers_vehicles_docs.sql`, dst.).
   - File migrasi yang sudah diterapkan pada `staging` atau `production` bersifat *immutable* (tidak boleh diedit ulang; perubahan lanjutan wajib dibuat sebagai file migrasi baru).
   - Setiap migrasi di lingkungan pengembangan menyediakan skrip *down*/rollback atau kompensasi yang teruji.
2. **Urutan Migrasi Bertahap per Fase:**
   - **Tahap Migrasi 1 (Fondasi & Fase 1A — Pelanggan):** `users`, `otp_challenges`, `user_sessions`, `services`, promos (resmi; aturan TBD), `orders`, `payments`, `order_status_history`, `notifications`, `support_configs`, `audit_logs`. *(Catatan: kolom FK ke `drivers`/`vehicles` pada `orders` dapat disiapkan bersama Tahap 2 bila migrasi Fase 1A & 1B dijalankan berurutan di Fase 0).*
   - **Tahap Migrasi 2 (Fase 1B — Driver & Tracking):** `drivers`, `vehicles`, `driver_documents`, `order_offers`, `driver_locations`, `driver_earnings` (dalam status `PENDING_RULE` sampai `TD-15` disahkan).
   - **Tahap Migrasi 3 (Fase 1C — Admin & Keluhan):** `complaints` dan penyesuaian indeks antrean verifikasi/keluhan serta hak akses DB *append-only* untuk `audit_logs`.
   - **Tahap Migrasi 4 (Fase 1D — Pelaporan Manajer):** View/query terotorisasi atau tabel materialisasi opsional `manager_reports` jika uji beban membuktikan kebutuhan (`TD-23`).
   - **Tahap Migrasi 5 (catatan rencana historis; belum disetujui):** Setiap kemungkinan skema lanjutan memerlukan scope decision dan gate tersendiri. Rating tetap deferred / INACTIVE_MVP menurut Q-ODR-009; tidak ada aktivasi atau penambahan schema ratings yang disetujui. Payment Gateway/provider dan `activity_flags`/location archiving juga tetap gated.
3. **Prosedur Rilis Aman & Gate Pra-Migrasi:**
   - **Backup Wajib (`LP:NFR-10`, `PRD_S:NFR-10`):** Wajib mengambil backup terverifikasi sebelum menjalankan migrasi berisiko (`ALTER TABLE`) di `staging`/`production`.
   - **Larangan Mengubah Kolom `TBD` Tanpa Pengesahan:** Migrasi untuk mengaktifkan constraint konfirmasi `payments.status_pembayaran = 'PAID'`, pengisian `driver_earnings`, atau pembaruan tarif final hanya boleh dirilis setelah keputusan `TD-14`, `TD-15`, dan `TD-11` disahkan.

---

## O. Traceability

Matriks berikut menghubungkan tabel database terhadap kebutuhan baseline **`PRD_SistemTransportasiOnline.md` (`PRD_S:`)**, Acceptance Criteria **`PRD_S`**, padanan literal **`Laporan Project.docx` (`LP:`)**, dan bagian terkait di **`TECHNICAL_PLAN.md`**.

> **Catatan Audit Penomoran:** Nomor `FR` pada `Laporan Project.docx` (`LP:`) dan `PRD_SistemTransportasiOnline.md` (`PRD_S:`) **tidak identik** untuk beberapa ID (mis. `LP:FR-02` = OTP, sedangkan `PRD_S:FR-02` = Registrasi Driver; `LP:FR-05` = Login/RBAC/Reset tidak memiliki nomor FR tersendiri di `PRD_S`; `LP:FR-17` = cek status/retry/bukti bayar, sedangkan `PRD_S:FR-17` versi historis = Pembayaran non-tunai Fase 2 (superseded oleh Final Lock)). Keduanya dicantumkan terpisah agar tidak terjadi salah rujuk.

| Tabel Database | Kebutuhan `PRD_S` | Acceptance Criteria (`PRD_S`) | Padanan Literal `LP:` | Referensi `TECHNICAL_PLAN.md` |
|---|---|---|---|---|
| `users` | `PRD_S:FR-01`, `FR-02`, `§6.3.B`, `§6.4.D` | `AC-P01`, `AC-D01`, `AC-D11`, `AC-A01`, `AC-A02`, `AC-A11`, `AC-M01`, `AC-I04`, `AC-I05` | `LP:FR-01`, `LP:FR-05`, `LP:NFR-04`, `LP:NFR-05` | §7.1, §8.2 (`auth`, `customers`, `admin`), §9 |
| `otp_challenges` *(Proposed)* | `PRD_S:FR-03`, `D-07` | `AC-P02` | `LP:FR-02`, `LP:FR-05` (Alt #1, #3) | §7.2, §8.2 (`auth`), §9, `TD-08`, `TD-16` |
| `user_sessions` *(Proposed)* | `PRD_S:§6.1.A`, `§6.2.A`, `D-08` | `AC-P01`, `AC-D11`, `AC-A01`, `AC-M01` | `LP:FR-05`, `LP:NFR-04`, `LP:NFR-05` | §7.2, §8.2 (`auth`), §9, `TD-09`, `TD-16` |
| `drivers` | `PRD_S:FR-02`, `FR-05`, `FR-10`, `FR-13`, `§6.2.C` | `AC-D01`, `AC-D03`, `AC-D04`, `AC-P09`, `AC-A02`, `AC-A04` | `LP:FR-01`, `LP:FR-03`, `LP:FR-04`, `LP:FR-10`, `LP:FR-13` | §7.1, §8.2 (`drivers`), §11, §12, `TD-36`, `TD-37` |
| `vehicles` | `PRD_S:FR-02`, `FR-04`, `FR-10`, `§6.2.B` | `AC-D01`, `AC-D04`, `AC-P09` | `LP:FR-03`, `LP:FR-10` | §7.1, §8.2 (`drivers`), §11, `TD-36` |
| `driver_documents` | `PRD_S:FR-04`, `FR-05` | `AC-D02`, `AC-D03`, `AC-A03`, `AC-A04` | `LP:FR-03`, `LP:FR-04`, `LP:NFR-04`, `LP:NFR-06` | §7.1, §8.2 (`drivers`, `admin`), §15, `TD-27` |
| `services` | `PRD_S:FR-06`, `FR-08`, `FR-21` | `AC-P04`, `AC-P05`, `AC-A08`, `AC-A10` | `LP:FR-06`, `LP:FR-08`, `LP:FR-21` | §7.1, §8.2 (`services-pricing`, `admin`), `TD-11` |
| promos (resmi CR-001) | PRD_S:FR-21, CR-001 FR-28 | Pengelolaan dan periode/ketentuan resmi; aturan TBD |
| `orders` | `PRD_S:FR-07`, `FR-08`, `FR-09`, `FR-10`, `FR-14`, `FR-15`, `FR-23` | `AC-P03`…`AC-P10`, `AC-P12`, `AC-P14`, `AC-D05`…`AC-D08`, `AC-A05`, `AC-I01`, `AC-I02` | `LP:FR-07`, `LP:FR-08`, `LP:FR-09`, `LP:FR-10`, `LP:FR-14`, `LP:FR-15`, `LP:FR-23` | §7.1, §8.2 (`orders`), §10, §13.1, `TD-11`, `TD-12`, `TD-13` |
| `order_offers` *(Proposed)* | `PRD_S:FR-10`, `FR-11`, `FR-12`, `D-13`, `D-23` | `AC-D05`, `AC-D06`, `AC-P08`, `AC-P09`, `AC-I07` | `LP:FR-10`, `LP:FR-11`, `LP:FR-12` | §7.2, §8.2 (`matching`), §11, `TD-12`, `TD-16` |
| `order_status_history` *(Proposed)* | `PRD_S:FR-14`, `FR-15`, `§10`, `§12` | `AC-P10`, `AC-D07`, `AC-A05`, `AC-I02` | `LP:FR-14`, `LP:FR-15`, `LP:NFR-12` | §7.2, §13.1, `TD-13`, `TD-16` |
| `driver_locations` | `PRD_S:FR-13`, `D-20` | `AC-P15`, `AC-I02` | `LP:FR-13`, `LP:NFR-02`, `LP:NFR-06` | §7.1, §8.2 (`tracking`), §12, `TD-28`, `TD-37` |
| `payments` | `PRD_S:FR-16`, `FR-17` *(Fase 2)*, `FR-23`, `§7.6` | `AC-P13`, `AC-D10` *(TBD D-18)*, `AC-A06`, `AC-I03` | `LP:FR-16`, `LP:FR-17`, `LP:FR-23`, `LP:NFR-06`, `LP:NFR-11` | §7.1, §8.2 (`payments`), §13.2, `TD-03`, `TD-14`, `TD-34` |
| `driver_earnings` | `PRD_S:FR-18`, `FR-21` *(komisi TBD)*, `FR-23` | `AC-D09`, `AC-M03`, `AC-M05`, `AC-M06` | `LP:FR-18`, `LP:FR-21`, `LP:FR-23`, `LP:NFR-11` | §7.1, §8.2 (`earnings`, `manager`), §13.2, `TD-15`, `TD-23` |
| `ratings` (deferred / INACTIVE_MVP; schema belum disahkan) | Q-ODR-009; TD-16/21 | Tidak aktif; bukan acceptance requirement MVP | PRD historical requirement only | No activation/schema without new Owner decision and gate review |
| `complaints` | `PRD_S:FR-20`, `D-24` | `AC-A07` *(Catatan: `AC-P11` menguji Bantuan, bukan keluhan)* | `LP:FR-20` | §7.1, §8.2 (`complaints`), §17.1, `TD-21` |
| `support_configs` *(Proposed)* | `PRD_S:§6.1.E`, `D-06`, `D-10`, `§10` | `AC-P11` | *(Tambahan di `PRD1:FR-010` & `DP §24.5`)* | §7.2, §8.2 (`support-config`), §17.1, `TD-22`, `TD-16` |
| `notifications` *(Proposed)* | `PRD_S:FR-11`, `FR-24`, `D-19` | `AC-I07`, `AC-I02` | `LP:FR-11`, `LP:FR-24` | §7.2, §8.2 (`notifications`), §14, `TD-18`, `TD-16` |
| `audit_logs` *(Proposed)* | `PRD_S:§6.3.F`, `§9`, `§10` | `AC-A08`, `AC-A09`, `AC-A11` | `LP:FR-04`, `LP:FR-21`, `LP:NFR-12` | §7.2, §15, `TD-16`, `TD-29` |

---

## P. Keputusan yang Belum Final (TBD)

Seluruh keputusan di bawah ini **belum final**, tidak boleh dikarang sebagai keputusan sepihak, dan menjadi prasyarat sebelum DDL migrasi final dan fitur terkait dirilis.

| ID Keputusan | Permasalahan | Dampak terhadap Database | Rekomendasi | Pihak yang Perlu Menyetujui |
|---|---|---|---|---|
| **`TD-16`** *(Tabel `Proposed`)* | Pengesahan 7 tabel pendukung di luar 12 entitas `Laporan Project.docx` (`order_offers`, `order_status_history`, `audit_logs`, `otp_challenges`, `user_sessions`, `notifications`, `support_configs`). | Menentukan jumlah dan struktur final tabel yang akan dibuat pada migrasi Fase 0/1. | Setujui ketujuh tabel tersebut karena masing-masing memiliki dasar kebutuhan langsung dari `PRD_S` dan `TECHNICAL_PLAN.md` (matching atomik, OTP, sesi, audit, in-app notif, Bantuan). | Pemilik Proyek, Tim Teknis/Backend |
| **`TD-17`** | Pemilihan versi MySQL (8.0 vs 8.4), jenis PK (`BIGINT` vs `UUID`), pendekatan status (`VARCHAR + CHECK` vs `ENUM`), ORM/query builder, dan tool migrasi. | Mengunci sintaks DDL final, kompatibilitas `CHECK` constraint, dan struktur skrip migrasi. | Kunci **MySQL 8.0/8.4 LTS**, `InnoDB`, `utf8mb4`, `BIGINT UNSIGNED` PK internal, dan `VARCHAR(32) + CHECK` untuk kolom status. | Tim Teknis/Backend, Infrastruktur |
| **`TD-08` & `TD-09`** (`PRD_S:D-07`, `D-08`) | Policy konseptual identitas, password+OTP, limit OTP, sesi/perangkat, pemulihan dan penghapusan akun disetujui Revision 9. | Menentukan desain fisik dan implementasi `users`, `otp_challenges`, dan sesi setelah gate, bukan persetujuan policy. | Detail nullability/constraint, OTP/session storage, provider, token, rate limit, password history dan security production tetap terbuka; jangan membuat DDL berdasarkan policy konseptual. | Produk, Backend, Keamanan |
| **`TD-36`** *(Pemilihan & Verifikasi Kendaraan)* | Bagaimana Driver multi-kendaraan memilih kendaraan aktif, apakah verifikasi dilakukan per kendaraan, dan bagaimana kecocokan layanan dijaga. | Menentukan apakah memakai `drivers.active_vehicle_id` (FK ke `vehicles`) atau kolom `is_active` di `vehicles`, serta wajib tidaknya `vehicles.service_id` & `verification_status`. | Gunakan `vehicles.service_id`, `vehicles.verification_status`, dan `drivers.active_vehicle_id` dengan validasi transaksi backend bahwa kendaraan aktif milik Driver dan berstatus `APPROVED`. | Produk, Operasional Driver, Backend |
| **`TD-11`** (`PRD_S:D-25`) | Formula tarif Ojek dan Mobil, komponen rincian biaya, pembulatan, tarif minimum, dan masa berlaku `estimate_ref`. | Menentukan kolom parameter tarif yang dibutuhkan pada `services` dan struktur `pricing_snapshot_json` serta pengisian `orders.tarif`. | Pisahkan parameter tarif di `services`, simpan snapshot pada `orders`, dan blokir penetapan `orders.tarif` final operasional sebelum formula disahkan. | Manajemen, Bisnis, Keuangan, Backend |
| **`TD-12` & `TD-13`** (`PRD_S:D-09`, `D-13`, `D-23`) | Parameter matching (radius, timeout offer), enum status final (`DRIVER_ARRIVED` status tersendiri vs event), aturan aktor/biaya pembatalan, dan pembatalan darurat `IN_TRIP`. | Mengubah daftar nilai `CHECK` pada `orders.status_pesanan`, aturan TTL `order_offers.expires_at`, dan penggunaan `orders.cancellation_fee`. | Pertahankan `VARCHAR(32)` pada `status_pesanan` sampai daftar status dan matriks pembatalan disahkan; biarkan `cancellation_fee` `NULL`/nonaktif sementara. | Produk, Operasional, Bisnis, Backend |
| **`TD-14` — Release Gate** (`PRD_S:D-18`) | Mekanisme pembayaran Tunai: aktor pengonfirmasi, waktu pencatatan `PAID`, bukti konfirmasi, dan penanganan sengketa. | Menentukan perubahan `payments.status_pembayaran` ke `'PAID'`, pengisian `payments.confirmed_by` & `waktu_bayar`, serta kebutuhan kolom/tabel sengketa bila ada. | Pertahankan pemisahan mutlak `orders.status_pesanan` (`COMPLETED`) dan `payments.status_pembayaran`; jangan aktifkan mutasi `PAID` sebelum keputusan `TD-14` sah. | Operasional, Keuangan, Backend |
| **`TD-15` — Release Gate** (`PRD_S:D-17`) | Formula komisi perusahaan, pendapatan bersih Driver, pembulatan, waktu pengakuan, dan dampak pembatalan. | Menentukan kapan baris `driver_earnings` dibuat serta aturan pengisian `tarif_bruto`, `komisi_perusahaan`, dan `pendapatan_driver`. | Pertahankan `status_pendapatan = 'PENDING_RULE'` dan jangan mengisi angka final sebelum formula `TD-15` disetujui. | Manajemen, Keuangan, Backend |
| **`TD-26`, `TD-10`, `TD-29`** (`PRD_S:D-15`, `D-16`) | Model `1 role` vs `multi-role`, matriks permission granular Admin/Manager, serta permission ekspor dan edit kebijakan Manajer. | Menentukan apakah `users.role` cukup 1 kolom atau butuh tabel relasi `user_roles` & `permissions`, serta grant baca dan ekspor yang sesuai kebijakan. | Pertahankan `users.role` 1 role jika setiap aplikasi memang memisahkan akun (`customer`/`driver`/`admin`/`manager`); query ekspor tetap read-only, default-deny, dan hanya mencakup data berizin. | Operasional, Manajemen, Keamanan |
| **`TD-21`** (`PRD_S:D-24`) | Cakupan keluhan in-app Pelanggan/Driver di MVP (mengatasi konflik `PRD_S:FR-20` vs `AC-P11` Bantuan vs `DP`). | Menentukan apakah `complaints.pelapor_id` menerima `driver` di MVP dan alur pengisian dari aplikasi vs input Admin. | Pertahankan tabel `complaints` dengan FK ke `users`, namun tunda aktivasi form pengajuan in-app sampai cakupan disepakati. | Produk, Operasional, Dukungan |
| **`TD-22`** (`PRD_S:D-06`, `D-10`, `D-11`) | Isi saluran Bantuan, nomor darurat, dan kelengkapan field profil menu Akun Pelanggan. | Menentukan pengisian baris awal `support_configs` serta apakah `users` membutuhkan kolom profil tambahan. | Gunakan `support_configs` terpisah dan kembalikan `NULL` jika nomor belum ditetapkan tanpa mengisi nomor fiktif. | Produk, Dukungan, Hukum |
| **`TD-27`, `TD-28`, `TD-19`** (`PRD_S:D-20`) | Penyedia private storage dokumen, kebijakan retensi & penghapusan data pribadi/lokasi (`driver_locations`), serta jadwal backup & RPO/RTO. | Menentukan strategi partisi/arsip/purge tabel `driver_locations`, masa simpan `audit_logs`/`driver_documents`, dan anonimisasi `users` status `DELETED`. | Terapkan indeks `(driver_id, waktu_catat)` & `(order_id, waktu_catat)`, siapkan partisi bulanan/arsip pada `driver_locations` setelah retensi disahkan, dan lakukan backup harian + restore drill. | Hukum/Privasi, Keamanan, Infrastruktur, Backend |
| **`TD-18`** (`PRD_S:D-19`) | Pemetaan kanal notifikasi (in-app vs push vs SMS) per peristiwa dan penyedia layanan. | Menentukan nilai `notifications.channel` dan apakah diperlukan kolom/tabel token perangkat push (`device_tokens`). | Pisahkan penyimpanan `notifications` in-app terlebih dahulu; tambah penyimpanan token perangkat jika FCM/push provider disahkan. | Produk, Backend |
| **`TD-23`** (`PRD_S:D-14`) | Definisi KPI Manajer, zona waktu agregasi, periode default, dan kebutuhan materialisasi laporan. | Menentukan apakah cukup menggunakan query/view teragregasi atau membutuhkan tabel `manager_reports`. | Gunakan query/view langsung dari `orders`, `payments`, `driver_earnings` di awal; tambah tabel agregasi hanya jika uji performa membuktikan kebutuhan. | Manajemen, Produk, Backend |
| **`TD-32`** (`PRD_S:D-21`) | Ruang lingkup `LP:FR-22` (pemantauan aktivitas mencurigakan manual Admin vs otomatis Fase 2). | Menentukan apakah tabel `activity_flags` perlu dibuat pada migrasi MVP atau ditunda ke Fase 2. | Tunda pembuatan tabel `activity_flags` sampai katalog sinyal dan aktor peninjau `FR-22` disetujui. | Produk, Operasional, Keamanan |
| **`TD-34` & `TD-30`** (`PRD_S:D-01`, `D-12`) | Aktivasi Payment Gateway Fase 2 (`LP:FR-17` retry), serta pengubahan tujuan / ganti Driver di tengah perjalanan. | Menentukan kebutuhan tabel `payment_attempts` dan mutasi lanjutan `orders` di Fase 2. | Pertahankan nonaktif penuh di MVP sesuai konfirmasi pemilik proyek. | Produk, Keuangan, Backend |

---

## Q. Validasi dan Checklist

| No | Kriteria Validasi | Hasil Pemeriksaan | Keterangan |
|---|---|---|---|
| 1 | Struktur data memetakan kontrak lama dan kebutuhan CR-001 empat layanan/Promo | **Perlu validasi skema** | Entitas existing dipertahankan; entitas Makanan/Kirim/Promo-redemption berstatus Proposed. Pemetaan tidak menyatakan semua fungsi tersedia atau seluruh tabel telah disetujui. |
| 2 | Tidak ada foreign key yang tidak valid atau merujuk ke tabel/kolom yang tidak ada | **Lulus** | Seluruh FK merujuk pada `PK` bertipe `BIGINT UNSIGNED` yang terdefinisi pada Bagian G; validasi kepemilikan `active_vehicle_id` (`TD-36`) dicatat eksplisit. |
| 3 | Tidak ada tabel duplikat tanpa alasan yang jelas | **Lulus** | Tidak ada tabel redundan; promos digunakan sebagai entitas resmi CR-001; ratings tetap deferred / INACTIVE_MVP sesuai Q-ODR-009 dan tidak diaktifkan tanpa keputusan baru. |
| 4 | Relasi pada ERD (Bagian E) konsisten 100% dengan struktur tabel (Bagian G) dan penjelasan relasi (Bagian H) | **Lulus** | Seluruh 19 entitas pada Mermaid `erDiagram` identik dengan daftar tabel pada Bagian F, kolom pada Bagian G, dan relasi pada Bagian H. |
| 5 | Status transaksi konsisten (`orders.status_pesanan` terpisah mutlak dari `payments.status_pembayaran`) | **Lulus** | `COMPLETED` pada `orders` tidak mengubah `payments.status_pembayaran` menjadi `PAID` sebelum aturan `TD-14` disetujui (`AC-I03`). |
| 6 | Database dipetakan terhadap `TECHNICAL_PLAN.md` v0.9, PRD v1.2.0 dan 12 entitas konseptual `Laporan Project.docx` | **Perlu validasi** | Tabel/kolom usulan tetap Proposed/TBD; CR-001 menempatkan empat layanan dan Promo dalam scope produk. Tidak ada DDL/migrasi atau persetujuan implementasi yang disimpulkan. |
| 7 | Seluruh keputusan `TBD` dan Release Gate (`TD-11`, `TD-14`, `TD-15`, `TD-16`, `TD-17`, `TD-36`, dll.) tetap terjaga dan tidak diubah menjadi keputusan final | **Lulus** | Seluruh item `TBD` dan `Proposed` ditandai eksplisit pada Bagian C, G, I, J, dan Bagian P; dokumen berstatus **Draft untuk ditinjau**. |

## CR-001 ? Model Data Makanan, Kirim, dan Promo

Versi 0.2 ? 6 Desember 2026. Bagian ini melengkapi rancangan yang ada; bukan DDL dan bukan izin menjalankan migrasi. Tabel inti users, services, orders, payments, promos, audit_logs tetap digunakan. Tidak dibuat tabel order umum duplikat. Nama tabel berikut adalah usulan untuk validasi sebelum migrasi.

### Katalog layanan

Pertahankan satu tabel services. Pastikan kolom code unik dengan nilai kanonis OJEK, MOBIL, FOOD, DELIVERY. Kolom status ketersediaan tidak menetapkan fase rilis. Relasi services 1:N orders; orders.service_id tetap menjadi sumber jenis layanan. Constraint membatasi code pada empat layanan resmi sambil mempertahankan konfigurasi aktif/nonaktif.

### Merchant dan menu (Proposed, TBD)

**merchants:** id PK BIGINT UNSIGNED; name NOT NULL; status operasional dengan lifecycle TBD; address/location dengan aturan privasi TBD; created_at dan updated_at UTC.

**menu_items:** id PK; merchant_id FK ke merchants.id dan berindeks; name; description; price DECIMAL dari sumber backend; availability dengan lifecycle/stok TBD; created_at dan updated_at UTC.

Kardinalitas merchants 1:N menu_items. Penghapusan merchant/menu tidak boleh cascade menghapus order historis; gunakan nonaktif/soft delete setelah kebijakan ditetapkan. Kepemilikan menu dan operasi merchant TBD.

### Pesanan Makanan (Proposed, reuse orders)

**food_orders** menjadi detail khusus dengan FK unik ke orders.id. Atribut rancangan: id, order_id UNIQUE/FK, merchant_id FK (nullable sampai model merchant/split order disahkan), merchant_status (nilai TBD), created_at, updated_at. Kardinalitas order 0..1 food_orders; relasi merchant 1:N hanya jika satu merchant per order disahkan. Jika multi-merchant/split order dipilih, revisi cardinality sebelum DDL.

**food_order_items:** food_order_id FK; line_no; menu_item_id FK; item_name_snapshot; quantity; unit_price_snapshot; line_total_snapshot. PK komposit (food_order_id, line_no). CHECK quantity > 0 dan harga snapshot tidak negatif; total divalidasi server dengan DECIMAL. Snapshot menjaga histori saat menu berubah. Tax, modifier, substitusi, stok dan split merchant TBD.

### Detail Kirim (Proposed, reuse orders)

**shipment_details:** id PK; order_id UNIQUE/FK ke orders.id; package_description; package_attributes_json nullable; pickup/dropoff reference/contact hanya sesuai data minimum yang disahkan; created_at, updated_at. Kardinalitas orders 0..1 shipment_details. Tipe barang, dimensi, berat, nilai barang, foto, tanda tangan, bukti serah terima, kontak wajib, retensi dan enkripsi TBD. Jangan menetapkan enum/batas angka sebelum CR001-TBD-04 disetujui.

### Promo dan redemption

Tabel promos yang sudah ada digunakan, bukan digandakan. Pertahankan id, kode, jenis/nilai potongan, periode mulai/akhir dan kuota konseptual. Tambahkan ketentuan_penggunaan wajib untuk publikasi. Status publikasi dan enum state ditentukan setelah review. Eligibility, stacking, limit per pengguna, nilai minimum/maksimum, target layanan, timezone dan expiry tetap TBD.

**promo_redemptions** (Proposed): id PK; promo_id FK; customer_id FK users; order_id FK orders; status redemption (nilai TBD); discount_amount_snapshot nullable sampai formula disetujui; reserved_at, redeemed_at, reversed_at, created_at. Tujuannya ledger idempoten dan agregasi penggunaan, bukan menggandakan transaksi. Index promo_id/status/created_at dan customer_id/promo_id. UNIQUE(promo_id, order_id) mencegah promo yang sama tercatat dua kali pada order yang sama; jangan pasang UNIQUE(order_id) karena stacking TBD. Perlindungan kuota memakai transaksi/locking backend; reservasi dan reversal TBD.

orders.promo_id yang telah ada dipertahankan. promo_redemptions menjadi ledger; validasi order/promo harus atomik. Tambahkan composite constraint hanya setelah dukungan engine dan skema final diverifikasi; jangan menghapus kolom lama diam-diam.

### ERD tambahan dan kardinalitas

    erDiagram
      SERVICES ||--o{ ORDERS : classifies
      ORDERS ||--o| FOOD_ORDERS : has_food_detail
      MERCHANTS ||--o{ MENU_ITEMS : publishes
      MERCHANTS ||--o{ FOOD_ORDERS : associated_if_approved
      FOOD_ORDERS ||--|{ FOOD_ORDER_ITEMS : contains
      MENU_ITEMS ||--o{ FOOD_ORDER_ITEMS : snapshot_source
      ORDERS ||--o| SHIPMENT_DETAILS : has_shipment_detail
      PROMOS ||--o{ PROMO_REDEMPTIONS : records
      USERS ||--o{ PROMO_REDEMPTIONS : customer
      ORDERS ||--o{ PROMO_REDEMPTIONS : redemption_ledger

Relasi merchant/order dan jumlah promo per transaksi kondisional karena split order dan stacking belum diputuskan. ERD ini melengkapi ERD entitas lama.

### Constraint, indeks, dan integritas

- FK service, merchant, menu, order, customer dan promo memakai ON DELETE RESTRICT; histori tidak dihapus cascade.
- UNIQUE services.code; UNIQUE food_orders.order_id dan shipment_details.order_id.
- Index orders(service_id, status_pesanan, waktu_pesan), food_orders(merchant_id, merchant_status), menu_items(merchant_id, availability), shipment_details(order_id), promo_redemptions(promo_id, status, created_at), dan promo_redemptions(customer_id, promo_id).
- CHECK harga snapshot >= 0, quantity > 0, periode mulai < periode akhir. Kuota/limit ditegakkan atomik di backend sampai constraint final disahkan.
- Kontak/lokasi kiriman diminimalkan, dibatasi, dan memiliki retensi sesuai kebijakan privasi yang disetujui.

### Migrasi dan status implementasi

Tidak ada migrasi dijalankan. DDL baru menunggu CR001-TBD-01..11, review cardinality merchant/split order dan stacking, validasi MySQL/engine/check constraint, retensi, permission dan persetujuan pemilik. Tabel Proposed belum aktif di database.

## Riwayat Revisi

| Versi | Tanggal | Perubahan |
|---|---|---|
| 0.2 | 6 Desember 2026 | Menambahkan rancangan merchant/menu, food_orders/items, shipment_details dan promo_redemptions; reuse services/orders/promos serta gate TBD. |



## CR-001 - Batas modul SPK SAW

SPK SAW untuk pemilihan Driver dan Pelanggan terbaik tetap modul tersendiri dan tidak digabungkan dengan Promo atau transaksi layanan. Audit dokumen tidak menemukan skema SAW yang cukup untuk menetapkan tabel/kolom baru tanpa mengarang. Pertahankan entitas yang telah ditentukan di sumber historis; bila tidak ada, skema input, bobot, periode, hasil, retensi, dan role akses berstatus TBD sampai spesifikasi SAW disahkan. Tidak ada migrasi aktif dalam revisi dokumentasi ini.

### Traceability data CR-001

| Requirement | Entitas/keputusan data | Status |
|---|---|---|
| FR-25 / AC-P16 | `services` yang sudah ada; empat kode resmi dan status kesiapan tidak disamakan | Existing; perubahan enum/kolom tidak disahkan |
| FR-26 / AC-P17, AC-D12 | `merchants`, `menu_items`, `food_orders`, `food_order_items` dengan `orders` bersama | Proposed; lifecycle/ownership/split TBD |
| FR-27 / AC-P18, AC-D13 | `shipment_details` dan `orders` bersama | Proposed; field barang/kendaraan/status TBD |
| FR-28 / AC-P19, AC-A12, AC-I08 | `promos` existing; `promo_redemptions` ledger | Promo resmi; skema redemption Proposed, aturan kuota/stacking TBD |
| FR-29 / AC-M09 | `orders`, `services`, `payments` sebagai sumber agregasi | Reuse data yang tersedia; definisi KPI/permission Manajer tetap mengikuti keputusan lama |
| FR-30 / AC-M10 | `promo_redemptions`, `orders`, `payments` bila ada | Proposed dan hanya dapat dilaporkan bila sumber/definisi tersedia |
| FR-31 / AC-A14 | Tidak ada skema SAW yang ditambahkan | Skema historis disahkan tetap didahulukan; selain itu TBD |

## Addendum Pemetaan Konseptual Final Requirement Lock (9 Desember 2026)

**Pemisahan status:** CONFIRMED pada kolom status berarti kebutuhan produk telah disetujui; itu tidak mengesahkan schema. `PROPOSED` berarti model/entitas kandidat. `TBD` berarti detail belum diputuskan. `GATED` berarti jangan mengaktifkan persistence/akses sebelum dependency ditutup. Semua field di bawah adalah kategori konseptual, bukan daftar DDL. Tidak ada perubahan ERD inti, manifest atau batch migrasi melalui addendum ini.

| Kandidat entitas/model | Tujuan dan relasi konseptual | Field/kategori penting (bukan schema) | Kepemilikan dan akses | Retensi/penghapusan | Status keputusan |
|---|---|---|---|---|---|
| `payments` | Catatan status dan metode pembayaran per `orders`; jangan menyatukan status payment dengan order | order reference, metode (CASH/QRIS/external E-Wallet), status, amount snapshot, waktu selesai/settled, provider reference yang aman | Milik transaksi/order; Customer/Driver terkait baca terbatas, Admin sesuai permission; Manager hanya agregat | Aturan ledger finansial dan masa simpan belum ditetapkan | Requirement CONFIRMED; entitas konseptual, schema PROPOSED/GATED TD-14/16/34 |
| `payment_attempts` | Tiap upaya pembayaran digital untuk `payments`/`orders`; mendukung timeout/retry/dedupe | method/provider key, attempt reference, status, created/expires/settled time, safe response metadata, idempotency reference | Customer hanya order sendiri; backend/provider callback terotorisasi; Admin terbatas; Manager tidak membaca data mentah | Masa simpan attempt dan callback log TBD | Flow 5 menit/retry/fallback CONFIRMED; entity TBD/GATED, provider/protocol/retry max TBD (TD-16/17/34; CR001-TBD-08/09) |
| `promos` | Definisi Promo; terkait service scope yang diizinkan dan Admin editor | kode, periode, terms, service applicability, jenis/nilai diskon dan status publikasi sebagai konsep | Admin berizin kelola; Customer baca yang eligible; Manager hanya agregat | Periode/expiry rule dan retensi history TBD | Scope Promo CONFIRMED; rule TBD-07/10, schema GATED TD-16/29 |
| `promo_redemptions` | Ledger penggunaan Promo terkait `promos`, `orders`, Customer dan payment bila relevan | promo/order/customer refs, redemption state, discount snapshot, reserve/redeem/reverse timestamps | Backend menulis atomik; Customer melihat redemption miliknya; Admin sesuai izin; Manager agregat | Retensi ledger/reversal TBD; tidak cascade-delete transaksi | Requirement CONFIRMED; model PROPOSED/GATED TBD-07/08 dan TD-16 |
| `ratings` | Deferred / INACTIVE_MVP (Q-ODR-009); no active rating scope | No active fields/actions defined | No active role access approved | Retensi/penghapusan/anonimisasi TBD | Historical concept only; entity/schema PROPOSED/GATED TD-16/21. No activation or schema without new Owner decision. |
| `shipment_details` | Detail Kirim terkait satu `orders` | pickup/dropoff reference, deskripsi/atribut barang, status dan data penerima hanya sesuai kebutuhan; foto berupa private storage key, nama penerima, waktu bukti | Customer pemilik order dan Driver yang ditugaskan; Admin sesuai izin; link file tidak publik | Foto dan data penerima memerlukan retention/delete policy TD-27/28; belum diketahui | Kebutuhan foto+nama CONFIRMED; entity PROPOSED/GATED TD-16/27/28 dan CR001-TBD-04/06/11 |
| Private shipment media object/reference | Menyimpan binary bukti secara privat, referensi dari `shipment_details` | object key, content type/size/checksum, created time sebagai kategori; hindari PII di key | Backend authorized upload/read; Customer/Driver sesuai order; Admin hanya jika diizinkan; akses diaudit | Lifecycle dan deletion TBD; storage provider/access model TD-27 | PROPOSED; private storage dan retensi TBD/GATED, bukan URL publik atau blob DB yang disahkan |
| `order_messages` | Pesan teks antara Customer dan Driver pada order | order, sender/recipient role+id, text, sent/delivery/read timestamps jika kelak diputus | Hanya pihak order; Admin hanya berdasarkan kebijakan; Manager tidak dapat baca pesan mentah | Retensi/moderasi TBD (TD-28) | Chat teks CONFIRMED; entity PROPOSED/GATED TD-06/16/18/28/37 |
| `message_location_shares` | Lokasi yang dibagikan pada chat/order; dibedakan dari GPS tracking Driver | order/message reference, sharer, coordinates or protected location reference, shared/expiry time, consent indicator | Pihak order yang berwenang; dibatasi waktu dan akses; Manager agregat tanpa koordinat | Expiry dan purge TBD (TD-28/37) | Sharing CONFIRMED; entity PROPOSED/GATED TD-06/16/28/37 |
| `complaints` | Pengaduan terkait order dari Customer/Driver; tindak lanjut oleh Admin | order, submitter, category/description/evidence ref, status, assigned reviewer, resolution note, timestamps | Customer/Driver hanya miliknya; Admin dengan permission; Manager tidak mengakses body/PII | Masa simpan evidence dan kasus TBD (TD-19/28) | Scope aktor dan fungsi CONFIRMED; entity konseptual, schema PROPOSED/GATED TD-16/21/22/29 |
| `support_configs` | Kontak/kanal dan konfigurasi bantuan yang disajikan kepada Customer/Driver | channel type/contact, emergency routing, locale/hours as categories | Admin/support owner mengelola via permission; Customer/Driver membaca; Manager tidak mengubah | Revisi konfigurasi perlu audit; masa simpan history TBD | Kebutuhan Bantuan CONFIRMED; entity PROPOSED/GATED TD-16/18/22/29. Jangan isi kontak fiktif. |
| `sos_events` | Event SOS dasar terkait order dan aktor pemicu | order, initiator, time/location reference, routing state, acknowledgement/handled timestamps, audit reference | Customer/Driver pemilik event; penerima yang ditetapkan; Admin terbatas; Manager tidak menangani | Retensi lokasi/event TBD TD-19/22/28 | SOS dasar CONFIRMED; entity PROPOSED/GATED TD-16/18/22/29/37 |
| `saved_addresses` | Alamat tersimpan Customer untuk pemilihan titik jemput/tujuan | owner, label, address text, coordinates, optional place reference, favorite marker/order | Hanya Customer pemilik; API backend enforce ownership; Admin/Manager tidak mengakses kecuali keputusan khusus | Delete/retention dan batas jumlah TBD; penghapusan akun mengikuti TD-26/28 | Feature CONFIRMED; entity PROPOSED/GATED TD-08/16/26/29 |
| Favorites (candidate relation/flag) | Menandai satu atau lebih alamat favorit; dapat menjadi atribut/alamat relation, pilihan schema TBD | address reference/owner, favorite state, ordering if approved | Customer pemilik | Mengikuti `saved_addresses`; retention TBD | Feature CONFIRMED; bentuk data TBD TD-16/26 |
| `audit_logs` | Append-only record untuk aksi/event audit, termasuk mutasi Admin, status penting dan akses data/file sesuai rule | actor, role, action, target type/id, timestamp, request/correlation ID, outcome, reason metadata, redacted before/after where approved | Backend menulis; pembaca hanya role/permission eksplisit; Manager tidak diberi akses mentah | Retensi, redaksi dan delete/legal hold TBD TD-19/27/29 | Requirement Audit Log CONFIRMED; entity PROPOSED/GATED TD-16/19/27/29 |

**Relasi dan batas:** kandidat tidak menetapkan cardinality, key, FK, enum, constraint, crypto, index, transaction boundary atau DDL final. `orders` tetap parent konseptual untuk payment, complaint, shipment, messages, rating dan SOS. Promo redemption terhubung ke order/promo/customer. Lokasi sharing tidak memakai tabel `driver_locations` secara otomatis. Ownership/authorization server-side; tidak ada klien yang mendapat koneksi DB langsung.

**Keputusan yang tetap terbuka:** provider gateway/webhook, max retry dan idempotensi; Promo rules; merchant/service lifecycle; private storage dan retensi foto; kanal/penerima/SLA bantuan/SOS; retention chat/location/complaint/audit; permission granular; schema final, tooling, backup dan deployment. Refund/void/sengketa payment digital terverifikasi tetap **NEEDS OWNER APPROVAL**.

**Klarifikasi terhadap materi lama:** Q-ODR-009 adalah otoritas terkini untuk Rating dan menetapkannya deferred / INACTIVE_MVP, terlepas dari pernyataan lama atau addendum PRD yang menyebut Rating opsional/aktif. Ini tidak mengubah `migrationPlan.js`, `schemaManifest.js`, status TD, maupun status konfigurasi. `ratings` yang muncul pada batch 0005 tanpa gate TD-21 tetap merupakan temuan readiness yang harus diperbaiki sebelum migrasi pada tahap yang diotorisasi.

**Catatan Phase 7B:** temuan `ratings` di atas sudah diperbaiki pada manifest runtime. `ratings` tidak lagi berada di `CORE_TABLES`, tetap deferred / INACTIVE_MVP berdasarkan Q-ODR-009 dan gated oleh TD-21, serta tidak berada di batch eksekusi mana pun. Perbaikan ini hanya metadata kontrol; schema rating tetap belum disetujui. Rincian ada di `documentation/PHASE_7B_DECISION_ALIGNMENT_NOTES.md`.
