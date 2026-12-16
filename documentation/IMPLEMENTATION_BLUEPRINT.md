# IMPLEMENTATION_BLUEPRINT.md : OJEK ONLINE (Phase 0 Foundation Blueprint)

> **Addendum Design Freeze Final (9 Desember 2026):** referensi jumlah dan identitas screen lama di dokumen ini berstatus superseded. Baseline resmi desain adalah 72 screen produksi dari proyek Stitch yang sudah ada: Customer 27, Driver 18, Admin 17, Manager 10. Ikuti [Design Freeze Final](DESIGN_FREEZE_FINAL.md) dan [Feature-to-Screen Matrix Final](FEATURE_TO_SCREEN_MATRIX_FINAL.md). Design System resmi Urban Prestige — Burnished Amber. Addendum ini hanya mengoreksi baseline desain/fitur; tidak mengubah Technical Decision, kontrak API, database, atau implementasi. Pembayaran QRIS/E-Wallet pada Stitch adalah mockup, bukan bukti integrasi.

> **Addendum Phase 6F-A (13 Desember 2026):** pernyataan lama di blueprint ini tentang larangan umum atau status ekspor CSV Manager adalah historis dan superseded oleh `MANAGER_CSV_EXPORT_POLICY.md`. CSV diperbolehkan secara bersyarat; mutasi operasional tetap dilarang. Endpoint, permission, dan sumber data belum dianggap aktif.

**Versi:** 0.1.0 (Phase 0 Audit & Foundation Blueprint)  
**Tanggal:** 8 Desember 2026  
**Status:** Draft Kerja Phase 0 (Bukan Persetujuan Produksi / Tidak Mengubah Status TBD atau Proposed)  
**Mode Antislop:** `DURING` (Dipilih pengguna; R-31, R-02, R-23..R-27, R-32..R-40 berlaku)  

**Sumber Kebenaran yang Diaudit:**
- `documentation/PRD_SistemTransportasiOnline.md` (v1.2.1)
- `documentation/TECHNICAL_PLAN.md` (v0.9)
- `documentation/IMPLEMENTATION_PLAN.md` (v0.2)
- `documentation/DATABASE.md` (v0.2)
- `documentation/API_SPECIFICATION.md` (v0.2)
- `documentation/DESIGN_PELANGGAN.md` (v3.5.1)
- `documentation/DESIGN_DRIVER.md` (v0.3)
- `documentation/DESIGN_ADMIN.md` (v0.2)
- `documentation/DESIGN_MANAGER.md` (v0.2)
- Google Stitch Design Freeze (`projects/14270190164669929008`, 65 screen aplikasi + 1 papan palet Urban Prestige)
- Master Design Reference: `@Beranda Pelanggan â€” OJEK ONLINE` (`node_7446019736350627634`)

> **Aturan Mutlak:** Dokumen ini disusun berdasarkan kondisi faktual repository per 8 Desember 2026. Dokumen ini **tidak** mengesahkan keputusan `TBD` atau `Proposed` menjadi `Approved`, **tidak** mengarang endpoint/tabel/kolom/tarif/komisi/aturan bisnis, **tidak** menganggap data contoh sebagai data produksi, dan **tidak** mengizinkan koneksi langsung frontend ke MySQL.

---

## Ringkasan Hasil Audit Repository & Kesiapan (Phase 0)

### 1. Toolchain & Lingkungan Terverifikasi
| Komponen | Hasil Pemeriksaan Aktual |
|---|---|
| **Node.js & npm** | Node.js `v26.13.1`, npm `12.2.3` |
| **Flutter & Dart** | Flutter `3.47.9` (channel `stable`), Dart `3.13.7` |
| **MySQL** | Binary `mysql.exe` / `mysqld.exe` (MySQL 8.0.30, Laragon) terpasang, **tidak aktif berjalan** (`127.0.0.1:3306` tertutup) |
| **Git** | Branch `main` (`origin/main`), 1 commit (`25fa6b6 first commit`); 9 file di `documentation/` berstatus modified (unstaged); `artifacts/`, `IMPLEMENTATION_PLAN.md`, `USE_CASE_DIAGRAM.md`, laporan CR-001, dan `documentation/backups/` berstatus untracked |

### 2. Status Kesiapan Komponen Sistem
| Komponen | Status | Temuan Faktual |
|---|---|---|
| **Customer App** (`FrontEnd/pelanggan/`) | **WARNING** | Proyek Flutter tersedia dan `flutter analyze` lulus (`No issues found!`), masih berupa template counter default (`com.example.pelanggan`). Belum ada router, paket HTTP/peta/storage, font lokal, atau screen fitur. |
| **Driver App** (`FrontEnd/driver/`) | **WARNING** | Proyek Flutter **sudah tersedia** (tidak perlu dibuat proyek baru) dan `flutter analyze` lulus (`No issues found!`), masih template counter default (`com.example.driver`). |
| **Admin Dashboard** (`FrontEnd/Admin/`) | **WARNING** | Proyek Vite + React `19.3.1` (`vite ^8.3.6`) tersedia (`"name": "admin"`) dan `npx eslint .` lulus (exit code 0), masih template default tanpa router, HTTP client, atau design tokens. |
| **Manager Dashboard** (`FrontEnd/Manager/`) | **WARNING** | Proyek Vite + React `19.3.1` (`vite ^8.3.6`) **sudah tersedia** (`"name": "transportasi-manager"`) dan `npx eslint .` lulus (exit code 0), masih template default tanpa router, chart, atau integrasi API. |
| **Backend** (`BackEnd/`) | **BLOCKED** | Hanya berisi `package.json` (`express: ^5.3.0`), `package-lock.json`, dan `node_modules/`. Belum ada `src/`, entrypoint server, `scripts`, driver MySQL, atau middleware. |
| **Database Development** | **NOT FOUND** | Service MySQL tidak berjalan di `127.0.0.1:3306`; belum ada database, DDL, migrasi SQL, maupun seed dev. |
| **Konfigurasi Environment** | **NOT FOUND** | Belum ditemukan `.env` maupun `.env.example` di root, `BackEnd/`, atau seluruh folder `FrontEnd/`. |
| **API Contract** | **WARNING** | `API_SPECIFICATION.md` v0.2 mendefinisikan 19 modul baseline (54 endpoint) + 12 kontrak CR-001 Bagian P, seluruhnya berstatus **Draft** dengan sejumlah celah kontrak dan gate `TD-*`. |
| **Design Freeze Google Stitch** | **PASS (dengan Konflik Tema)** | Project Stitch `projects/14270190164669929008` memuat **65 screen aplikasi** (24 Customer, 18 Driver, 14 Admin, 9 Manager) + 1 papan referensi `Urban Prestige`. |

### 3. Konflik & Ketidaksesuaian Lintas Dokumen (Catatan Audit Terbuka)
Seluruh konflik berikut dicatat untuk ditindaklanjuti pemilik proyek dan **tidak** diselesaikan sepihak:

1. **KONFLIK KRITIS : Tema Urban Prestige (Design Freeze Stitch) vs Playful Urban Mobility (`DESIGN_*.md`):**
   - Design Freeze Google Stitch (`projects/14270190164669929008`, termasuk master `@Beranda Pelanggan â€” OJEK ONLINE`) memakai tema **Urban Prestige (Variasi 01: Burnished Amber)** dengan palet `#162B4D` (Deep Navy), `#B45309` / `#D97706` (Burnished Amber), `#FAF8F5` (Warm Off-White), `#1E242B` (Charcoal), font `Outfit`, `Plus Jakarta Sans`, `JetBrains Mono`, dan viewport mobile `390 x 884` (`Beranda Pelanggan` `390 x 1105`) / desktop `1280 x 1024`.
   - Sebaliknya, `DESIGN_PELANGGAN.md` v3.5.1 (yang dirujuk `PRD_SistemTransportasiOnline.md` v1.2.1, `DESIGN_DRIVER.md` v0.3, `DESIGN_ADMIN.md` v0.2, `DESIGN_MANAGER.md` v0.2, dan `IMPLEMENTATION_PLAN.md` Â§9.1) masih mendokumentasikan tema hijau **PLAYFUL URBAN MOBILITY** (`#00AA13`, `#008A10`, `#C7F36B`, `#FFD166`, `#FF786B`, `#69C9F0`, font `Rubik`, viewport `360 x 800 dp`).
   - Sesuai aturan proyek *"Jangan mengubah desain Urban Prestige"* dan *"Desain visual mengikuti Design Freeze 65 screen Google Stitch"*, blueprint ini mengunci **token visual Urban Prestige** untuk implementasi kode dan menandai ketidaksesuaian pada `DESIGN_*.md` sebagai item penyelarasan dokumentasi desain.
2. **Inventaris Layar Customer (`24 Screen` Stitch vs `DESIGN_PELANGGAN.md`):**
   - `DESIGN_PELANGGAN.md` tidak memakai kode screen `SCR-*`, memisahkan `Masuk` dan `Verifikasi kode`, mencantumkan `Profil`, `Halaman Legal`, `Pilih Lokasi di Peta`, `Tidak Ada Driver`, `Pesanan Dibatalkan`, serta daftar Makanan (7), Kirim (7), Promo (4).
   - Design Freeze Stitch membekukan tepat **24 screen Customer** dengan menggabungkan `Masuk & Verifikasi OTP`, `Detail Pesanan & Transaksi`, `Bantuan & Keluhan`, menambahkan `Notifikasi`, dan meringkas Makanan (4 screen), Kirim (3 screen), serta Promo (1 screen).
3. **Label "Keluhan" pada Screen Freeze vs Gate `TD-21`:**
   - Layar Customer (`Pelanggan: Bantuan & Keluhan`) dan Driver (`SCR-DRV-017 Â· Bantuan & Keluhan Driver`) mencantumkan kata *Keluhan*, padahal `TD-21` (`PRD_S:D-24`) belum memutuskan pengajuan keluhan in-app di MVP (`AC-P11` hanya menguji Bantuan). Fitur pengajuan keluhan wajib tetap gated sampai `TD-21` disahkan.
4. **Admin 14 Screen vs Penambahan Navigasi CR-001:**
   - `DESIGN_ADMIN.md` Â§CR-001 menyebut halaman tambahan Promo, Katalog Makanan, dan Operasi Kirim. Karena jumlah screen Admin dikunci **14 screen (`ADM-001`..`ADM-014`)**, representasi CR-001 pada fase terkait ditempatkan sebagai sub-view/tab gated di `ADM-007` dan `ADM-011` kecuali ada keputusan perluasan resmi.
5. **Sinkronisasi Versi & Artefak Dokumen:**
   - `PRD_SistemTransportasiOnline.md` berada pada **v1.2.1**, sedangkan `TECHNICAL_PLAN.md` v0.9, `IMPLEMENTATION_PLAN.md` v0.2, `DATABASE.md` v0.2, dan `API_SPECIFICATION.md` v0.2 masih merujuk PRD v1.2.0 / `DESIGN_PELANGGAN` v3.4.0.
   - `PRD_SistemTransportasiOnline.md` memiliki dua heading `## 15.` (`Risiko dan Mitigasi` dan `Revisi CR-001`), serta `## 14. Fase 2` masih menyebut Makanan/Kirim/Promo yang secara cakupan produk disupersesi CR-001 (fase rilis `TBD`).
   - `TECHNICAL_PLAN.md` (baris 163, 768) dan `IMPLEMENTATION_PLAN.md` (baris 150, 180) memuat baris tabel CR-001 yang tersisip dengan karakter `?` pada tabel sebelumnya, serta `IMPLEMENTATION_PLAN.md` Â§8 (baris 291-300) menduplikasi referensi versi lama.
6. **Inkonsistensi Internal `DATABASE.md` & Celah `API_SPECIFICATION.md`:**
   - `DATABASE.md` Â§G masih memuat keterangan pra-CR-001 pada `services.kode_layanan` (baris 587 menyebut 2 kode, sedangkan Â§CR-001 baris 1241 menyebut 4 kode), `promos.status_aktif` (baris 602/613 menyebut wajib nonaktif di MVP, sedangkan CR-001 menetapkan Promo resmi dengan fase `TBD`), dan `orders.service_id` (baris 629 menyebut 2 layanan).
   - Celah API yang belum ada di `API_SPECIFICATION.md` v0.2: `GET /admin/services`, `POST /admin/services` (terkait `AC-A10`), `GET /admin/users/{id}`, `GET /admin/vehicles`, `GET /admin/audit-logs`, `GET /admin/me`, `GET/PATCH /admin/support-configs`, `PATCH /drivers/me`, objek `customer` di `EP-HST-002`, serta `totalCustomers`/`activeOrdersCount`/`type=customers` dan skema kolom `driver-performance` untuk Manajer.

---

## 1. Struktur Folder Aktual dan Target

### 1.1 Struktur Aktual (Dipertahankan)
Penamaan dan lokasi root 5 proyek aktif (`BackEnd`, `FrontEnd/pelanggan`, `FrontEnd/driver`, `FrontEnd/Admin`, `FrontEnd/Manager`) **tidak diubah** dan tidak dibuat proyek duplikat.

### 1.2 Struktur Target `BackEnd/`
```text
BackEnd/
â”œâ”€â”€ .env.example                    # Template variabel non-secret (tanpa kredensial)
â”œâ”€â”€ package.json                    # Scripts start/dev/test/lint/migrate + deps Express & MySQL
â””â”€â”€ src/
    â”œâ”€â”€ app.js                      # Inisialisasi Express app & pipeline middleware
    â”œâ”€â”€ server.js                   # Entrypoint HTTP server & graceful shutdown
    â”œâ”€â”€ config/
    â”‚   â”œâ”€â”€ env.js                  # Validasi env wajib saat boot
    â”‚   â””â”€â”€ constants.js            # Kode layanan resmi (OJEK, MOBIL, FOOD, DELIVERY), role, status
    â”œâ”€â”€ db/
    â”‚   â”œâ”€â”€ pool.js                 # Koneksi pool mysql2/promise + UTC timezone
    â”‚   â”œâ”€â”€ transaction.js          # Helper withTransaction() untuk operasi atomik
    â”‚   â”œâ”€â”€ migrations/             # File migrasi SQL berurutan (0001_*.sql, dst.)
    â”‚   â””â”€â”€ seeds/                  # Seed master & akun uji khusus dev/testing
    â”œâ”€â”€ middlewares/
    â”‚   â”œâ”€â”€ requestId.js            # Correlation ID per request
    â”‚   â”œâ”€â”€ security.js             # Helmet, CORS allowlist, payload limit
    â”‚   â”œâ”€â”€ rateLimiter.js          # Rate limit auth/OTP/estimasi
    â”‚   â”œâ”€â”€ authenticate.js         # Verifikasi JWT/sesi & status akun
    â”‚   â”œâ”€â”€ authorize.js            # RBAC default-deny + ownership/assignment guard
    â”‚   â”œâ”€â”€ validate.js             # Validasi body/query/params (Zod)
    â”‚   â””â”€â”€ errorHandler.js         # Mapper error ke amplop standar Bahasa Indonesia
    â”œâ”€â”€ integrations/
    â”‚   â”œâ”€â”€ maps/                   # Interface MapProvider + dev stub (TD-07)
    â”‚   â”œâ”€â”€ otp/                    # Interface OtpProvider + dev console stub (TD-08)
    â”‚   â”œâ”€â”€ notifications/          # Interface PushProvider + in-app dispatcher (TD-18)
    â”‚   â””â”€â”€ storage/                # Interface PrivateDocumentStorage + local private dir (TD-27)
    â”œâ”€â”€ modules/
    â”‚   â”œâ”€â”€ auth/                   # AUTH (EP-AUTH-001..008)
    â”‚   â”œâ”€â”€ customers/              # CUST (EP-CUST-001..002)
    â”‚   â”œâ”€â”€ drivers/                # DRV (EP-DRV-001..005)
    â”‚   â”œâ”€â”€ vehicles/               # VEH (EP-VEH-001..002)
    â”‚   â”œâ”€â”€ locations/              # LOC (EP-LOC-001..002)
    â”‚   â”œâ”€â”€ pricing/                # PRC (EP-PRC-001..002; tarif final gated TD-11)
    â”‚   â”œâ”€â”€ orders/                 # ORD (EP-ORD-001 idempoten)
    â”‚   â”œâ”€â”€ matching/               # MTC (EP-MTC-001..003) + worker timeout
    â”‚   â”œâ”€â”€ trips/                  # TRP (EP-TRP-001)
    â”‚   â”œâ”€â”€ cancellations/          # CNC (EP-CNC-001; gated TD-13)
    â”‚   â”œâ”€â”€ payments/               # PAY (EP-PAY-001; EP-PAY-002 501 gated TD-14)
    â”‚   â”œâ”€â”€ earnings/               # ERN (EP-ERN-001; komisi null gated TD-15)
    â”‚   â”œâ”€â”€ history/                # HST (EP-HST-001..002)
    â”‚   â”œâ”€â”€ notifications/          # NTF (EP-NTF-001..002)
    â”‚   â”œâ”€â”€ support/                # SUP (EP-SUP-001 aktif; EP-SUP-002..004 gated TD-21)
    â”‚   â”œâ”€â”€ admin/                  # ADM-DSH & ADM-MGT (EP-ADM-001..013; 013 gated TD-32)
    â”‚   â”œâ”€â”€ manager/                # MGR-DSH & MGR-RPT (EP-MGR-001..003; 003 gated TD-10/29)
    â”‚   â”œâ”€â”€ food/                   # [GATED CR001-TBD] EP-CAT-001..002, EP-FOD-001..002
    â”‚   â”œâ”€â”€ delivery/               # [GATED CR001-TBD] EP-DEL-001..002
    â”‚   â””â”€â”€ promos/                 # [GATED CR001-TBD] EP-PRO-*, EP-ADM-PRO-*, EP-MGR-PRO-*
    â””â”€â”€ tests/
        â”œâ”€â”€ unit/
        â”œâ”€â”€ integration/
        â””â”€â”€ contract/
```

### 1.3 Struktur Target Flutter (`FrontEnd/pelanggan/` & `FrontEnd/driver/`)
```text
FrontEnd/
â”œâ”€â”€ packages/
â”‚   â””â”€â”€ design_system/              # [Opsional DP:D-11] Paket lokal token & widget bersama
â”œâ”€â”€ pelanggan/
â”‚   â”œâ”€â”€ assets/
â”‚   â”‚   â”œâ”€â”€ fonts/                  # Outfit, Plus Jakarta Sans, JetBrains Mono (lokal)
â”‚   â”‚   â””â”€â”€ illustrations/          # Aset SVG/ilustrasi terhubung produk (R-22)
â”‚   â””â”€â”€ lib/
â”‚       â”œâ”€â”€ main.dart
â”‚       â”œâ”€â”€ app.dart
â”‚       â”œâ”€â”€ core/
â”‚       â”‚   â”œâ”€â”€ config/             # Env config (API_BASE_URL via --dart-define)
â”‚       â”‚   â”œâ”€â”€ theme/              # AppColors, AppTypography, AppSpacing, AppRadius, AppTheme
â”‚       â”‚   â”œâ”€â”€ network/            # Dio client, requestId interceptor, auth refresh, error mapper
â”‚       â”‚   â”œâ”€â”€ storage/            # Secure token storage
â”‚       â”‚   â”œâ”€â”€ services/           # LocationService, ConnectivityService abstraksi uji (Â§28.2 DP)
â”‚       â”‚   â”œâ”€â”€ router/             # GoRouter 24 screen Pelanggan
â”‚       â”‚   â”œâ”€â”€ l10n/               # ARB id-ID default
â”‚       â”‚   â””â”€â”€ widgets/            # Komponen reusable
â”‚       â””â”€â”€ features/
â”‚           â”œâ”€â”€ auth/               # Splash, Login+OTP, Izin Lokasi
â”‚           â”œâ”€â”€ home/               # Beranda (Master Reference)
â”‚           â”œâ”€â”€ ride/               # Tujuan, Konfirmasi, Mencari, Tracking, In-Trip, Batal, Selesai
â”‚           â”œâ”€â”€ activity/           # Aktivitas & Detail Pesanan/Transaksi
â”‚           â”œâ”€â”€ account/            # Akun
â”‚           â”œâ”€â”€ help/               # Bantuan & Keluhan (gated TD-21)
â”‚           â”œâ”€â”€ notifications/      # Notifikasi
â”‚           â”œâ”€â”€ food/               # [GATED CR001-TBD] Merchant, Menu, Konfirmasi, Status
â”‚           â”œâ”€â”€ delivery/           # [GATED CR001-TBD] Detail Barang, Konfirmasi, Status
â”‚           â””â”€â”€ promo/              # [GATED CR001-TBD] Daftar & Ketentuan Promo
â””â”€â”€ driver/
    â”œâ”€â”€ assets/fonts/               # Outfit, Plus Jakarta Sans, JetBrains Mono (lokal)
    â””â”€â”€ lib/
        â”œâ”€â”€ main.dart
        â”œâ”€â”€ app.dart
        â”œâ”€â”€ core/                   # Sama dengan pelanggan + foreground location service guard (TD-37)
        â””â”€â”€ features/
            â”œâ”€â”€ auth/               # SCR-DRV-001..004
            â”œâ”€â”€ onboarding/         # SCR-DRV-005..007
            â”œâ”€â”€ home/               # SCR-DRV-008 (Beranda Driver)
            â”œâ”€â”€ dispatch/           # SCR-DRV-009..012 (Offer, Pickup, In-Trip, Summary)
            â”œâ”€â”€ history/            # SCR-DRV-013..014
            â”œâ”€â”€ earnings/           # SCR-DRV-015 (gated TD-15)
            â”œâ”€â”€ account/            # SCR-DRV-016
            â”œâ”€â”€ help/               # SCR-DRV-017 (Keluhan gated TD-21)
            â””â”€â”€ notifications/      # SCR-DRV-018
```

### 1.4 Struktur Target React Web (`FrontEnd/Admin/` & `FrontEnd/Manager/`)
```text
FrontEnd/Admin/ (dan pola identik di FrontEnd/Manager/)
â”œâ”€â”€ .env.example                    # VITE_API_BASE_URL (tanpa secret)
â”œâ”€â”€ index.html                      # lang="id", title aplikasi
â””â”€â”€ src/
    â”œâ”€â”€ main.jsx
    â”œâ”€â”€ App.jsx
    â”œâ”€â”€ styles/
    â”‚   â”œâ”€â”€ tokens.css              # CSS Custom Properties Urban Prestige bersama
    â”‚   â””â”€â”€ base.css                # Reset, tabular-nums, focus-visible, cursor pointer/not-allowed
    â”œâ”€â”€ config/env.js
    â”œâ”€â”€ api/                        # HTTP client, interceptor token/cookie, error mapper requestId
    â”œâ”€â”€ auth/                       # AuthContext, role guard (ADMIN_WEB / MANAGER_WEB)
    â”œâ”€â”€ components/                 # WebShell, DataTable, StatCard, StatusBadge, FilterBar, Modal, StateViews
    â”œâ”€â”€ routes/                     # AppRouter (14 rute Admin / 9 rute Manager)
    â””â”€â”€ pages/                      # Halaman per ID ADM-001..014 atau MGR-001..009
```

---

## 2. Arsitektur Empat Aplikasi dan Backend

```mermaid
flowchart LR
  C["Customer App (Flutter Android) - 24 Screens"] -->|HTTPS REST/JSON /api/v1| API["Shared Backend (Node.js + Express 5 - Modular Monolith)"]
  D["Driver App (Flutter Android) - 18 Screens"] -->|HTTPS REST/JSON /api/v1| API
  A["Admin Dashboard (React Web) - 14 Screens"] -->|HTTPS REST/JSON /api/v1| API
  M["Manager Dashboard (React Web - Read-Only) - 9 Screens"] -->|HTTPS REST/JSON /api/v1| API
  API --> DB[("MySQL 8.0+ InnoDB - Single Source of Truth")]
  API --> MAP["Adapter Peta / Rute / ETA (TD-07)"]
  API --> OTP["Adapter OTP / SMS (TD-08)"]
  API --> NTF["Adapter Push / Notifikasi (TD-18)"]
  API --> STG["Private Document Storage (TD-27)"]
```

**Prinsip Arsitektur Mengikat:**
1. **Satu Sumber Kebenaran:** Seluruh validasi input, kalkulasi estimasi/tarif, klaim order atomik, state machine pesanan, status pembayaran (`COMPLETED` terpisah dari `PAID`), komisi, dan hak akses dikontrol penuh di `BackEnd/`.
2. **Isolasi Akses & Aplikasi:** Klien tidak boleh terhubung ke MySQL secara langsung. Admin Web (`/admin/*`) dan Manager Web (`/manager/*`) memiliki aplikasi, bundle, sesi `clientType`, dan namespace API terpisah. Manajer bersifat **Read-Only** secara default.
3. **Pipeline Request Backend:** `requestId` -> `securityHeaders/CORS` -> `bodyParser` -> `rateLimiter` -> `authenticate` -> `authorize (RBAC + ownership/assignment)` -> `schemaValidation` -> `controller` -> `service (withTransaction)` -> `repository (SQL parameterized)` -> `errorHandler & structuredLogger`.
4. **Real-Time Tracking & Offer (`TD-06`):** Fase awal memakai REST polling terkontrol (`PUT /drivers/me/location`, `GET /orders/{id}/tracking`, `GET /drivers/me/offers`) dengan timestamp freshness, lalu dievaluasi ke WebSocket/SSE setelah uji beban.

---

## 3. Pemetaan Modul per Aplikasi

| Aplikasi | Modul Fungsional | Cakupan MVP vs Gated / Non-MVP |
|---|---|---|
| **Backend (`BackEnd`)** | `auth`, `customers`, `drivers`, `vehicles`, `locations`, `pricing`, `orders`, `matching`, `trips`, `cancellations`, `payments`, `earnings`, `history`, `notifications`, `support`, `admin`, `manager` | **MVP Aktif (dengan gate TBD):** Ojek & Mobil + Tunai (konfirmasi lunas menunggu `TD-14`). **Gated CR-001:** `food`, `delivery`, `promos` (`422 RULES_NOT_CONFIGURED`). **Nonaktif:** rating, gateway non-tunai, `activity-flags`, SPK SAW. |
| **Customer App (`pelanggan`)** | Auth & Izin Lokasi, Beranda 4 Layanan, Pemesanan Ride, Pelacakan & Selesai, Aktivitas, Akun, Bantuan, Notifikasi, plus UI Makanan/Kirim/Promo | **MVP Aktif:** Ojek & Mobil + Tunai. **Gated UI:** Makanan (`4 screen`), Kirim (`3 screen`), Promo (`1 screen`), pengajuan Keluhan (`TD-21`). **Dilarang di MVP:** Wallet, Non-tunai, Rating, Chat, Share Trip, SOS, Dark Mode. |
| **Driver App (`driver`)** | Auth & Onboarding, Verifikasi Mitra, Beranda Online/Offline, Offer & Trip Execution, Riwayat, Pendapatan, Akun & Izin Perangkat, Bantuan, Notifikasi | **MVP Aktif:** Order Ojek/Mobil. **Gated:** tombol `cash-confirm` (`TD-14`), komisi & pendapatan bersih (`TD-15`), `DRIVER_ARRIVED` & pembatalan (`TD-13`), keluhan (`TD-21`), multi-kendaraan (`TD-36`), background GPS (`TD-37`). |
| **Admin Web (`Admin`)** | Login, Dashboard & Laporan, Manajemen Pelanggan, Verifikasi & Daftar Driver, Monitoring Order & Tracking, Pembayaran Tunai, Layanan & Tarif, Keluhan, Notifikasi, Profil | **MVP Aktif (sesuai permission `TD-29`):** Verifikasi Driver (audit log), monitoring order, daftar pembayaran Tunai **read-only**. **Gated:** mutasi akun/tarif (`TD-11`/`TD-29`), keluhan (`TD-21`), `activity-flags` (`TD-32` tetap nonaktif). |
| **Manager Web (`Manager`)** | Login, Dashboard KPI, Analisis Operasional, Analisis Driver, Analisis Pelanggan, Laporan Pendapatan, Laporan Perusahaan, Notifikasi, Profil | Tidak memutasi data operasional. **Gated:** komisi/bersih hingga `TD-15`, Analisis Pelanggan hingga definisi/data tersedia (`TD-23`), dan CSV hanya sesuai `MANAGER_CSV_EXPORT_POLICY.md` setelah data dan permission sah. |

---

## 4. Pemetaan 65 Screen Design Freeze ke Route

Seluruh 65 screen berasal langsung dari Google Stitch Design Freeze (`projects/14270190164669929008`). Tidak ada penambahan, penghapusan, atau duplikasi screen.

### 4.1 Customer App (24 Screen - `FrontEnd/pelanggan`, GoRouter)
| # | Nama Screen Design Freeze (Stitch) | ID Node / Ref | Target Route | Status Gate |
|---|---|---|---|---|
| 1 | `Beranda Pelanggan â€” OJEK ONLINE` | `node_7446019736350627634` *(Master)* | `/home` | Aktif MVP (4 kartu layanan; availability dari backend) |
| 2 | `Pelanggan: Splash Screen â€” OJEK ONLINE` | `node_13157774482060949371` | `/splash` | Aktif MVP |
| 3 | `Pelanggan: Masuk & Verifikasi OTP â€” OJEK ONLINE` | `node_1008366056605979630` | `/auth/login` | Aktif MVP (detail identitas/OTP `TD-08`) |
| 4 | `Pelanggan: Izin Lokasi â€” OJEK ONLINE` | `node_15533144984818885777` | `/onboarding/location-permission` | Aktif MVP |
| 5 | `Pelanggan: Tentukan Tujuan â€” OJEK ONLINE` | `node_12692392554666081993` | `/ride/destination` | Aktif MVP (`TD-07` adapter peta) |
| 6 | `Pelanggan: Pilih Layanan & Konfirmasi â€” OJEK ONLINE` | `node_15389598177785451072` | `/ride/confirm` | Aktif MVP (harga riil gated `TD-11`) |
| 7 | `Pelanggan: Mencari Driver â€” OJEK ONLINE` | `node_523850432160861542` | `/ride/searching/:orderId` | Aktif MVP (`TD-12`) |
| 8 | `Pelanggan: Pelacakan Perjalanan â€” OJEK ONLINE` | `node_5051996019737945249` | `/ride/pickup/:orderId` | Aktif MVP (`TD-06`, `TD-07`) |
| 9 | `Pelanggan: Perjalanan Berlangsung â€” OJEK ONLINE` | `node_2435738082499398056` | `/ride/in-trip/:orderId` | Aktif MVP |
| 10 | `Pelanggan: Konfirmasi Pembatalan â€” OJEK ONLINE` | `node_15047142978727370663` | `/ride/cancel/:orderId` | Aktif MVP (biaya batal gated `TD-13`) |
| 11 | `Pelanggan: Perjalanan Selesai â€” OJEK ONLINE` | `node_17927066051889345678` | `/ride/completed/:orderId` | Aktif MVP (`COMPLETED` != `PAID`) |
| 12 | `Pelanggan: Aktivitas â€” OJEK ONLINE` | `node_400818403848062252` | `/activity` | Aktif MVP |
| 13 | `Pelanggan: Detail Pesanan & Transaksi â€” OJEK ONLINE` | `node_3780551749316005809` | `/activity/:orderId` | Aktif MVP |
| 14 | `Pelanggan: Akun â€” OJEK ONLINE` | `node_14677875940848767137` | `/account` | Aktif MVP (`PATCH` kondisional `TD-22`) |
| 15 | `Pelanggan: Bantuan & Keluhan â€” OJEK ONLINE` | `node_10742241605669135900` | `/help` | Bantuan aktif (`TD-22`); form Keluhan **Gated `TD-21`** |
| 16 | `Pelanggan: Notifikasi â€” OJEK ONLINE` | `node_15255851391428952888` | `/notifications` | Aktif in-app (`TD-18`) |
| 17 | `Pelanggan: Makanan Daftar Merchant â€” OJEK ONLINE` | `node_10608378334824463676` | `/food/merchants` | **Gated CR001-TBD-01, 10** (state belum tersedia) |
| 18 | `Pelanggan: Makanan Menu & Keranjang â€” OJEK ONLINE` | `node_8214600420807987491` | `/food/merchants/:merchantId` | **Gated CR001-TBD-01, 02, 10** |
| 19 | `Pelanggan: Makanan Konfirmasi â€” OJEK ONLINE` | `node_1438689612673739377` | `/food/checkout` | **Gated CR001-TBD-02, 08, 10** |
| 20 | `Pelanggan: Makanan Status Pesanan â€” OJEK ONLINE` | `node_4717720716454413013` | `/food/orders/:orderId` | **Gated CR001-TBD-10, 11** |
| 21 | `Pelanggan: Kirim Detail Barang â€” OJEK ONLINE` | `node_416637247309850854` | `/delivery/create` | **Gated CR001-TBD-03, 04, 10** |
| 22 | `Pelanggan: Kirim Konfirmasi â€” OJEK ONLINE` | `node_6094179990492118695` | `/delivery/confirm` | **Gated CR001-TBD-02, 08, 10** |
| 23 | `Pelanggan: Kirim Status Antar â€” OJEK ONLINE` | `node_14668609855652593620` | `/delivery/orders/:orderId` | **Gated CR001-TBD-03, 10, 11** |
| 24 | `Pelanggan: Daftar & Ketentuan Promo â€” OJEK ONLINE` | `node_9346370717143853786` | `/promos` | **Gated CR001-TBD-07, 10** |

### 4.2 Driver App (18 Screen - `FrontEnd/driver`, GoRouter)
| # | ID Desain | Nama Screen Design Freeze (Stitch) | Target Route | Status Gate |
|---|---|---|---|---|
| 1 | `SCR-DRV-001` | `SCR-DRV-001 Â· Splash Screen Driver` | `/splash` | Aktif MVP |
| 2 | `SCR-DRV-002` | `SCR-DRV-002 Â· Masuk & Pemulihan Sandi` | `/auth/login` | Aktif MVP (`TD-08`) |
| 3 | `SCR-DRV-003` | `SCR-DRV-003 Â· Registrasi Akun Driver` | `/auth/register` | Aktif MVP |
| 4 | `SCR-DRV-004` | `SCR-DRV-004 Â· Verifikasi Kode OTP` | `/auth/otp` | Aktif MVP (`TD-08`) |
| 5 | `SCR-DRV-005` | `SCR-DRV-005 Â· Lengkapi Profil & Dokumen` | `/onboarding/profile-documents` | Aktif MVP (`TD-27`) |
| 6 | `SCR-DRV-006` | `SCR-DRV-006 Â· Data & Pilih Kendaraan` | `/vehicles` | Aktif MVP (multi-kendaraan gated `TD-36`) |
| 7 | `SCR-DRV-007` | `SCR-DRV-007 Â· Status Verifikasi Mitra` | `/onboarding/verification-status` | Aktif MVP |
| 8 | `SCR-DRV-008` | `Beranda Driver â€” OJEK ONLINE` | `/home` | Aktif MVP (Online/matching gated `TD-36`, `TD-37`) |
| 9 | `SCR-DRV-009` | `SCR-DRV-009 Â· Permintaan Pesanan Masuk` | `/offers/:offerId` | Aktif MVP (`TD-12`) |
| 10 | `SCR-DRV-010` | `SCR-DRV-010 Â· Menuju Penjemputan` | `/trips/:orderId/pickup` | Aktif MVP (`DRIVER_ARRIVED` & batal `TD-13`) |
| 11 | `SCR-DRV-011` | `SCR-DRV-011 Â· Perjalanan Berlangsung` | `/trips/:orderId/in-trip` | Aktif MVP (`TD-11`) |
| 12 | `SCR-DRV-012` | `SCR-DRV-012 Â· Ringkasan & Tunai` | `/trips/:orderId/summary` | Aktif MVP (`cash-confirm` **Gated `TD-14`**) |
| 13 | `SCR-DRV-013` | `SCR-DRV-013 Â· Riwayat Pesanan Driver` | `/history` | Aktif MVP |
| 14 | `SCR-DRV-014` | `SCR-DRV-014 Â· Detail Riwayat Pesanan` | `/history/:orderId` | Aktif MVP |
| 15 | `SCR-DRV-015` | `SCR-DRV-015 Â· Pendapatan Driver` | `/earnings` | **Gated `TD-15`** (komisi & net `null`) |
| 16 | `SCR-DRV-016` | `SCR-DRV-016 Â· Akun & Pengaturan Driver` | `/account` | Aktif MVP (read-only profil) |
| 17 | `SCR-DRV-017` | `SCR-DRV-017 Â· Bantuan & Keluhan Driver` | `/help` | Bantuan aktif (`TD-22`); Keluhan **Gated `TD-21`** |
| 18 | `SCR-DRV-018` | `SCR-DRV-018 Â· Notifikasi Driver` | `/notifications` | Aktif in-app (`TD-18`) |

### 4.3 Admin Web (14 Screen - `FrontEnd/Admin`, React Router)
| # | ID Desain | Nama Screen Design Freeze (Stitch) | Target Route | Status Gate |
|---|---|---|---|---|
| 1 | `ADM-001` | `ADM-001 Â· Login Admin` | `/login` | Aktif MVP (`ADMIN_WEB`) |
| 2 | `ADM-002` | `Dashboard Operasional Admin â€” OJEK ONLINE` | `/dashboard` | Aktif sesuai `TD-29` |
| 3 | `ADM-003` | `ADM-003 Â· Daftar Pelanggan` | `/customers` | Aktif sesuai `TD-29` |
| 4 | `ADM-004` | `ADM-004 Â· Detail & Status Pelanggan` | `/customers/:userId` | Mutasi status gated `TD-29` |
| 5 | `ADM-005` | `ADM-005 Â· Antrean Verifikasi & Driver` | `/drivers` | Aktif sesuai `TD-29` |
| 6 | `ADM-006` | `ADM-006 Â· Verifikasi Dokumen & Kendaraan` | `/drivers/:driverId` | Aktif sesuai `TD-27`, `TD-29`, `TD-36` |
| 7 | `ADM-007` | `ADM-007 Â· Daftar Pemesanan & Perjalanan` | `/orders` | Aktif baca-saja sesuai `TD-29` |
| 8 | `ADM-008` | `ADM-008 Â· Detail Pemesanan & Pelacakan` | `/orders/:orderId` | Aktif (tracking gated `TD-29`) |
| 9 | `ADM-009` | `ADM-009 Â· Laporan Operasional Admin` | `/reports` | Gated `TD-29` |
| 10 | `ADM-010` | `ADM-010 Â· Daftar Pembayaran Tunai` | `/payments` | Read-only (mark-paid dilarang sebelum `TD-14`) |
| 11 | `ADM-011` | `ADM-011 Â· Layanan & Tarif (Gated)` | `/services-pricing` | **Gated `TD-11`, `TD-29`** (celah `GET`/`POST` API) |
| 12 | `ADM-012` | `ADM-012 Â· Antrean Keluhan (TD-21)` | `/complaints` | **Gated `TD-21`, `TD-29`** |
| 13 | `ADM-013` | `ADM-013 Â· Notifikasi Admin` | `/notifications` | Aktif in-app |
| 14 | `ADM-014` | `ADM-014 Â· Profil & Sesi Admin` | `/profile` | Aktif MVP |

### 4.4 Manager Web (9 Screen - `FrontEnd/Manager`, React Router)
| # | ID Desain | Nama Screen Design Freeze (Stitch) | Target Route | Status Gate |
|---|---|---|---|---|
| 1 | `MGR-001` | `MGR-001 Â· Login Manajer` | `/login` | Aktif MVP (`MANAGER_WEB`) |
| 2 | `MGR-002` | `Dashboard Manajer (Read-Only) â€” OJEK ONLINE` | `/dashboard` | Read-only; komisi `null` s.d. `TD-15` |
| 3 | `MGR-003` | `MGR-003 Â· Analisis Operasional & Perjalanan` | `/analytics/operations` | Read-only (`TD-23`) |
| 4 | `MGR-004` | `MGR-004 Â· Analisis Driver` | `/analytics/drivers` | Read-only (kolom detail `TD-23`) |
| 5 | `MGR-005` | `MGR-005 Â· Analisis Pelanggan (TBD TD-23)` | `/analytics/customers` | **Gated `TD-23`** (belum ada endpoint) |
| 6 | `MGR-006` | `MGR-006 Â· Laporan Pendapatan (TD-14/TD-15)` | `/reports/revenue` | **Gated `TD-14`, `TD-15`** |
| 7 | `MGR-007` | `MGR-007 Â· Laporan Perusahaan & Ekspor (TD-10)` | `/reports/company` | Read-only terhadap operasi; CSV bersyarat sesuai policy dan permission |
| 8 | `MGR-008` | `MGR-008 Â· Notifikasi Manajer` | `/notifications` | Aktif in-app |
| 9 | `MGR-009` | `MGR-009 Â· Profil & Sesi Manajer` | `/profile` | Aktif MVP |

---

## 5. Daftar Komponen Reusable

### 5.1 Flutter Shared (`design_system` / `core/widgets`)
- **Primitif Aksi & Input:** `AppPrimaryButton` (min 48 dp, CTA utama 56 dp, stadium pill), `AppSecondaryButton`, `AppTextButton`, `AppIconButton` (min target sentuh 48 x 48 dp), `AppChip`, `AppTextField`, `OtpField`, `AppSearchBar`.
- **Navigasi & Wadah:** `AppBottomNav` (3 tab Pelanggan / 4 tab Driver, indikator atas pill), `AppBottomSheet` (drag handle, safe area), `AppDialog` (radius 24 dp, fokus awal tombol batal/kembali), `AppSnackbar`, `AppTabs`, `SectionHeader`, `AppAvatar` (inisial netral, tanpa foto fiktif R-23), `NotificationBadge`.
- **Feedback & State Wajib (R-27):** `SkeletonBox` (shimmer statis saat `disableAnimations`), `EmptyState` (menyebut penyebab dan 1 aksi pemulihan), `ErrorState` (pesan Bahasa Indonesia + aksi coba lagi), `InfoStrip` (peringatan offline/izin/gate), `InfoListTile`.
- **Domain Transportasi & Peta:** `AppMapView` (abstraksi provider `TD-07` + slot atribusi wajib terlihat), `MapMarker`, `PriceSummary` (hanya merender angka dari backend), `PaymentMethodTile` (Tunai aktif), `PaymentStatusChip`, `OrderStatusChip`, `StatusStepper`, `ActiveOrderBanner`, `TransactionTile`, `HelpSheet`.

### 5.2 Flutter Spesifik Peran
- **Customer (`pelanggan`):** `ServiceCard`, `VehicleOptionTile`, `LocationField`, `DriverCard`, serta komponen UI gated CR-001 (`MerchantTile`, `MenuItemRow`, `QuantityControl`, `CartSummary`, `PackageDetailsForm`, `PromoBannerCard`, `PromoSelector`).
- **Driver (`driver`):** `DocumentUploadTile`, `AvailabilityStatusCard`, `IncomingOfferSheet` (countdown deterministik `expiresAt`), `VehicleSelectTile`, `TripCustomerCard`.

### 5.3 React Web Shared (`Admin` & `Manager`)
- `WebShell`: Sidebar responsif (`240 px` / collapse `72 px` + drawer `< 1024 px` dengan `aria-expanded`, `Escape`, focus return) + Topbar (`64 px`, notifikasi, menu akun, badge `Mode Baca` khusus Manajer).
- `StatCard`: Nilai aktual dari API (`tabular-nums`) atau penanda jujur `"Menunggu aturan TD-*"` tanpa delta fiktif (R-17).
- `DataTable`: `<table>` semantik dalam kontainer `overflow-x: auto`, kolom keputusan di awal, angka rata kanan, pagination backend.
- `FilterToolbar`, `StatusBadge` (ikon + teks, bukan warna saja), `ModalDialog` (focus trap, `Escape`), `ToastNotification`, `StateViews` (`LoadingSkeleton`, `EmptyState`, `ErrorBanner` dengan `requestId`, `OfflineStrip`, `GatedNotice`).
- **Khusus Manager:** `ChartCard` (judul berupa pertanyaan metrik sesuai `antislop-ui`, label `dataSource` + `period`, dan toggle tabel data aksesibel).

---

## 6. Rencana Design Tokens (Urban Prestige : Variasi 01 Burnished Amber)

### 6.1 Deklarasi Dials Antislop (R-31 & Part 3)
- **Customer & Driver (Flutter):** `ENERGY 2 (Balanced) / RHYTHM 2 (Consistent with variation) / MOTION 1 (Functional)`. Alasan (R-31): Deep Navy `#162B4D` memberi kontras tinggi di luar ruangan, aksen Burnished Amber `#B45309`/`#D97706` memusatkan perhatian hanya pada titik interaksi penting (status aktif, ETA, penanda rute), dan permukaan hangat `#FAF8F5` mengurangi silau layar.
- **Admin & Manager (React Web):** `ENERGY 1 (Calm Precision) / RHYTHM 2 (Structured Operational/Analytical) / MOTION 1 (Functional)`. Alasan (R-31): Kanvas hangat `#FAF8F5` dan kartu putih `#FFFFFF` menjaga kenyamanan pemindaian tabel padat dan grafik analitik jangka panjang tanpa kelelahan visual.

### 6.2 Token Warna Kanonis (Diverifikasi dari Stitch `projects/14270190164669929008`)
| Kategori | Nama Token | Nilai HEX | Peran Visual |
|---|---|---|---|
| **Primary Brand** | `navyPrimary` / `--color-primary` | `#162B4D` | Header identitas, tombol CTA utama (teks putih), border fokus, navigasi aktif |
| **On Primary** | `onPrimary` / `--color-on-primary` | `#FFFFFF` | Teks dan ikon di atas `navyPrimary` / `accent` / `error` |
| **Primary Container** | `navySoft` / `--color-primary-container` | `#E8EDF5` | Latar menu sidebar aktif, chip terpilih, tile ikon utama |
| **Accent** | `accent` / `--color-accent` | `#B45309` | Aksi aksen bernilai kontras teks putih, indikator tab aktif, titik notifikasi |
| **Accent Bright** | `accentBright` / `--color-accent-bright` | `#D97706` | Aksen grafis/ikon/marker peta non-teks kecil |
| **Accent Container** | `accentTint` / `--color-accent-tint` | `#FEF3C7` | Latar badge/highlight dengan teks `accentOnTint` `#78350F` |
| **Canvas & Surface** | `warmBg` / `--color-background` | `#FAF8F5` | Latar kanvas utama aplikasi |
| **Card & Sheet** | `warmSurface` / `--color-surface` | `#FFFFFF` | Kartu, bottom sheet, sidebar, topbar, dialog, modal |
| **Surface Well** | `warmWell` / `--color-surface-well` | `#F3F0EA` | Search bar, header `thead` tabel, kontainer netral, latar `OFFLINE` |
| **Borders** | `warmBorder` / `--color-border` | `#E5E1D8` | Border `1 px` kartu, tabel, pemisah |
| **Input Outline** | `outline` / `--color-outline` | `#7A828E` | Border kontrol input aktif (`>= 3:1`) |
| **Text Primary** | `charcoal` / `--color-text-primary` | `#1E242B` | Judul, nama, alamat, angka KPI, isi tabel |
| **Text Muted** | `charcoalMuted` / `--color-text-secondary` | `#4E5661` | Sub-judul, placeholder, metadata waktu, label nav nonaktif |
| **Success** | `success` / `successBg` | `#166534` / `#DCFCE7` | Status `APPROVED`, `COMPLETED`, `ONLINE`, `PAID` |
| **Info** | `info` / `infoBg` | `#075985` / `#E0F2FE` | Status `SEARCHING`, `DRIVER_EN_ROUTE`, `IN_TRIP`, seri grafik sekunder |
| **Warning** | `warning` / `warningBg` | `#8A5A00` / `#FFF4D6` | Strip offline, `PENDING`, `UNDER_REVIEW`, notice gate `TD-*` |
| **Error** | `error` / `errorBg` / `onErrorBg` | `#B91C1C` / `#FEE2E2` / `#991B1B` | Aksi tolak/batalkan, error validasi, status `REJECTED`/`BLOCKED` |

### 6.3 Token Tipografi, Spacing, Radius, & Motion
- **Font Keluarga (Dibundel Lokal di `assets/fonts/` & `src/assets/fonts/`):**
  - Display & Headline: `Outfit` (600, 700)
  - Title, Body, & Label: `Plus Jakarta Sans` (400, 500, 600, 700)
  - Angka Tabular, ID Order, Plat, ETA, Nominal: `JetBrains Mono` (500) + `tabular-nums`
- **Skala Teks:** `displayMd` `30/36`, `headlineLg` `24/32`, `headlineMd` `20/28`, `headlineSm` `17/24`, `titleLg` `16/22`, `titleMd` `14/20`, `titleSm` `13/18`, `bodyLg` `15/22`, `bodyMd` `14/20`, `bodySmall` `12/16`, `labelLg` `14/20`, `labelMd` `12/16`. (Mendukung text scaling hingga `200%` di Flutter).
- **Spacing:** `4 px` (`xs`), `8 px` (`sm`), `12 px` (`md`), `16 px` (`lg`), `20 px` (`page-margin`), `24 px` (`section`), `32 px` (`xl`).
- **Radius:** `8 px` (`sm`: chip/button web), `12 px` (`default`: input, dialog web), `14 px` (`md`), `16 px` (`lg`: kartu), `20 px` (`xl`), `24 px` (`2xl`: bottom sheet/dialog mobile), `9999 px` (`full`: pill CTA & badge).
- **Elevation & Motion:** Flat border `1 px warmBorder` sebagai dasar; shadow halus hanya untuk sheet, floating map controls, dan dropdown. Transisi fungsional `100-300 ms`, menghormati `disableAnimations` / `prefers-reduced-motion: reduce`, bebas loop/pulse dekoratif (R-19).

---

## 7. Rencana Integrasi API

| Domain | Endpoint Baseline (`API_SPECIFICATION.md` v0.2) | Kebijakan Integrasi & Gate |
|---|---|---|
| **Auth & Session** | `EP-AUTH-001..008` (`/api/v1/auth/*`) | Isolasi `clientType`; public signup hanya `customer`/`driver`; OTP pakai dev stub s.d. `TD-08`; refresh rotation sesuai `TD-09`. |
| **Profil & Kendaraan** | `EP-CUST-001..002`, `EP-DRV-001..005`, `EP-VEH-001..002` | Ownership `me`; Driver non-`APPROVED` diblokir `403` saat `ONLINE`; multi-kendaraan & `PATCH /drivers/me` mengikuti `TD-36`. |
| **Katalog & Estimasi** | `EP-PRC-001` (`GET /services`), `EP-PRC-002` (`POST /pricing/estimates`) | `GET /services` mengembalikan 4 kode resmi + availability backend. `EP-PRC-002` hanya stub dev sebelum `TD-11` disahkan. |
| **Order, Matching, Trip** | `EP-ORD-001`, `EP-MTC-001..003`, `EP-TRP-001`, `EP-CNC-001` | Wajib `Idempotency-Key` pada `POST /orders`; klaim atomik transaksi MySQL; optimistic lock `version`; `DRIVER_ARRIVED` & biaya batal gated `TD-13`. |
| **Tracking** | `EP-LOC-001..002` | Validasi freshness & `isStale`; background/replay policy menunggu `TD-37`. |
| **Pembayaran & Komisi** | `EP-PAY-001`, `EP-PAY-002` (`501`), `EP-ERN-001` | `COMPLETED` terpisah mutlak dari `PAID`; `cash-confirm` mengembalikan `501` s.d. `TD-14`; `commissionAmount`/`netEarnings` `null` s.d. `TD-15`. |
| **History, Notif, Support** | `EP-HST-001..002`, `EP-NTF-001..002`, `EP-SUP-001..004` | `GET /support/config` return `null` jika belum diisi (`TD-22`); endpoint keluhan (`EP-SUP-002..004`) gated `TD-21`. |
| **Admin & Manager** | `EP-ADM-001..013`, `EP-MGR-001..003` | Default-deny `TD-29`; akses dokumen privat teraudit (`TD-27`); `EP-ADM-013` (`501` `TD-32`); `EP-MGR-003` (`403` `TD-10`/`TD-29`). |
| **CR-001 Endpoints** | `EP-CAT-001..002`, `EP-FOD-001..002`, `EP-DEL-001..002`, `EP-PRO-001..002`, `EP-ADM-PRO-001..003`, `EP-MGR-PRO-001` | **Blocked / `422 RULES_NOT_CONFIGURED`** sampai `CR001-TBD-01..11` dan DDL CR-001 disetujui. |

---

## 8. Rencana Database dan Migrasi

### 8.1 Konvensi Teknis Skema
- **Engine & Charset:** MySQL 8.0+, `InnoDB`, `utf8mb4_unicode_ci`, seluruh timestamp `DATETIME(3)` UTC.
- **Tipe Data Ketat:** PK/FK `BIGINT UNSIGNED`, uang `DECIMAL(12,2)` (dilarang `FLOAT`/`DOUBLE`), koordinat `DECIMAL(10,7)`, kolom status `VARCHAR(32)` + `CHECK` constraint agar aman terhadap perubahan enum `TD-13`/`TD-14`.
- **Keamanan Data:** `nomor_dokumen_encrypted` & `no_stnk_encrypted` terenkripsi AES-256-GCM; `file_storage_key` privat; `audit_logs` bersifat *append-only*.

### 8.2 Urutan Migrasi SQL (`BackEnd/src/db/migrations/`)
1. **Batch 0/1A (Fondasi & Pelanggan):** `users`, `otp_challenges` *(Proposed)*, `user_sessions` *(Proposed)*, `services` (4 kode resmi: `OJEK`, `MOBIL`, `FOOD`, `DELIVERY` dengan `FOOD`/`DELIVERY` nonaktif default), `promos` (nonaktif default sampai `CR001-TBD-07`), `orders`, `payments`, `order_status_history` *(Proposed)*, `notifications` *(Proposed)*, `support_configs` *(Proposed)*, `audit_logs` *(Proposed)*.
2. **Batch 1B (Driver & Tracking):** `drivers`, `vehicles`, `driver_documents`, `order_offers` *(Proposed)*, `driver_locations`, `driver_earnings` (`status_pendapatan = 'PENDING_RULE'`).
3. **Batch 1C (Admin & Keluhan):** `complaints` + penyelarasan indeks antrean verifikasi/keluhan.
4. **Batch 1D (Pelaporan Manajer):** Query agregasi/view read-only terotorisasi (tanpa materialisasi sebelum terbukti butuh di uji beban `TD-23`).
5. **Batch CR-001 / Fase 2 (Ditahan Sampai Keputusan Sah):** `merchants`, `menu_items`, `food_orders`, `food_order_items`, `shipment_details`, `promo_redemptions`, serta `ratings` (tetap nonaktif MVP), `payment_attempts` (`TD-34`), `activity_flags` (`TD-32`).

> **Catatan Seed Dev:** Seed master & akun uji sintetis (`example.invalid`) hanya dijalankan pada database `development`/`testing` dan dilarang masuk ke `production`.

---

## 9. Daftar Dependensi

| Proyek | Dependensi Terpasang | Dependensi Tambahan yang Direncanakan |
|---|---|---|
| `BackEnd` | `express ^5.3.0` | `mysql2`, `dotenv`, `zod`, `jsonwebtoken`, `bcryptjs` (atau `argon2`), `helmet`, `cors`, `express-rate-limit`, `multer`, `pino`, `pino-http`; dev: `vitest` (atau `jest`), `supertest`, `eslint` |
| `FrontEnd/pelanggan` | `flutter`, `cupertino_icons ^1.0.8`, `flutter_lints ^6.0.0` | `go_router`, `dio`, `flutter_riverpod`, `flutter_secure_storage`, `geolocator`, `connectivity_plus`, `flutter_svg`, `intl`, `flutter_localizations`, `url_launcher`, adapter peta (`TD-07`) |
| `FrontEnd/driver` | `flutter`, `cupertino_icons ^1.0.8`, `flutter_lints ^6.0.0` | Sama dengan `pelanggan` + modul foreground location service/izin Android (`TD-37`), `image_picker`/`file_picker` untuk dokumen |
| `FrontEnd/Admin` | `react ^19.3.1`, `react-dom ^19.3.1`, `vite ^8.3.6`, `eslint ^10.14.0` | `react-router-dom`, `axios` (atau wrapper `fetch`), `@tanstack/react-query`, adapter peta untuk `ADM-008` (`TD-07`) |
| `FrontEnd/Manager` | `react ^19.3.1`, `react-dom ^19.3.1`, `vite ^8.3.6`, `eslint ^10.14.0` | `react-router-dom`, `axios` (atau wrapper `fetch`), `@tanstack/react-query`, library chart ringan (mis. `recharts`) |

---

## 10. Urutan Pengerjaan Tahap 0 sampai Tahap 1E

1. **Tahap 0: Persiapan & Fondasi:**
   - Menyiapkan `.env.example`, boot `BackEnd/src/` (`GET /health`, error envelope, `requestId`, CORS, logger).
   - Menjalankan MySQL dev lokal, membuat migrasi Batch 0-1C (menunggu konfirmasi `TD-16`/`TD-17`), dan seed `services` + akun uji dev.
   - Mengimplementasikan **Design Tokens Urban Prestige** & komponen reusable di `pelanggan`, `driver`, `Admin`, dan `Manager` + routing kerangka 65 screen dengan 4 state standar.
   - Memperbarui konfigurasi dasar Android (`minSdk >= 24`, predictive back) tanpa mengubah ID aplikasi sebelum konfirmasi.
2. **Tahap 1A: Backend Inti & Customer App:**
   - Implementasi `AUTH`, `CUST`, `PRC` (`GET /services`), `ORD` (idempoten), `CNC`, `HST`, `SUP` (`GET /support/config`), `NTF`.
   - Integrasi Customer App untuk alur Ojek & Mobil (dengan stub berlabel untuk peta `TD-07`, OTP `TD-08`, dan estimasi `TD-11` selama belum final). Layar Makanan/Kirim/Promo tetap tampil sebagai representasi gated/unavailable.
3. **Tahap 1B: Backend Driver & Driver App:**
   - Implementasi `DRV`, `VEH`, `LOC`, `MTC` (klaim atomik MySQL), `TRP`, `PAY` (read-only), `ERN` (bruto only, komisi `null`).
   - Integrasi Driver App (`SCR-DRV-001`..`018`) dengan pemblokiran `403` untuk Driver non-`APPROVED` dan penonaktifan `cash-confirm` sebelum `TD-14`.
4. **Tahap 1C: Admin Dashboard:**
   - Implementasi `ADM-DSH`, `ADM-MGT`, `EP-ADM-009` (stream/signed dokumen privat + audit log), dan UI React `ADM-001`..`014` dengan default-deny `TD-29`.
5. **Tahap 1D: Manager Dashboard:**
- Implementasi `MGR-DSH`, `MGR-RPT` read-only terhadap operasi dan UI React `MGR-001`..`009`, memastikan `COMPLETED != PAID`, komisi/pendapatan finansial sesuai `TD-15`, dan CSV hanya tersedia dengan sumber, permission, serta gate yang sah sesuai kebijakan Phase 6F-A.
6. **Tahap 1E: Integrasi, Pengujian & Penerimaan MVP:**
   - Menjalankan contract test, concurrency test (`POST /orders/{id}/accept`), idempotency test (`POST /orders`), negative RBAC test lintas 4 aplikasi, offline/stale GPS test, backup/restore drill, serta UAT AC MVP setelah seluruh release gate ditutup.

---

## 11. Daftar Blocker dan Keputusan TBD

| Kelompok Gate | ID Keputusan | Dampak Teknis & Bisnis |
|---|---|---|
| **Release Gate Finansial (Wajib Sebelum Produksi)** | `TD-11` (`PRD_S:D-25`), `TD-14` (`PRD_S:D-18`), `TD-15` (`PRD_S:D-17`) | Memblokir tarif nyata (`orders.tarif`), konfirmasi pelunasan Tunai (`PAID`), dan angka final komisi/pendapatan bersih Driver/Manajer. |
| **Gate Fondasi & Auth** | `TD-05`, `TD-08`, `TD-09`, `TD-16`, `TD-17`, `TD-26` | Memblokir penguncian kontrak JSON final, metode identitas/OTP, strategi sesi/refresh/cookie web, pengesahan 7 tabel Proposed, dan pemilihan library migrasi/validator. |
| **Gate Lokasi, Peta & Matching** | `TD-06`, `TD-07`, `TD-12`, `TD-13`, `TD-28`, `TD-36`, `TD-37` | Memblokir integrasi peta produksi, mekanisme real-time, parameter radius/timeout matching, pembatalan berbiaya/`DRIVER_ARRIVED`, pemilihan kendaraan aktif, dan lifecycle GPS background/stale. |
| **Gate Admin, Manajer, Keluhan & Privasi** | `TD-10`, `TD-21`, `TD-22`, `TD-23`, `TD-27`, `TD-29`, `TD-32` | Membatasi permission granular dan data Manager, CSV bersyarat, definisi KPI/timezone, cakupan keluhan in-app, nomor Bantuan/darurat, storage privat dokumen, dan `FR-22`. |
| **Gate CR-001 & Penyelarasan Desain** | `CR001-TBD-01..11`, Konflik `Urban Prestige` vs `DESIGN_*.md` | Memblokir aktivasi transaksi Makanan, Kirim, dan Promo; serta membutuhkan penyelarasan dokumentasi `DESIGN_*.md` terhadap Design Freeze Stitch. |

---

## 12. Acceptance Criteria per Tahap

| Tahap | Kriteria Penerimaan (Ringkas & Terukur) |
|---|---|
| **Tahap 0** | Backend `GET /health` berjalan; MySQL dev terkoneksi dan migrasi awal berhasil; `.env.example` tersedia tanpa secret; 4 proyek frontend lulus build/analyze/lint dengan token Urban Prestige dan kerangka rute 65 screen tanpa dead link tanpa label. |
| **Tahap 1A** | `AC-P01`..`AC-P16` (alur ride & katalog 4 kode) terverifikasi; retry `POST /orders` dengan `Idempotency-Key` sama tidak membuat order ganda (`AC-P07`); harga berasal dari server (`AC-P05`); layanan belum rilis tampil dengan empty/unavailable state jujur (`AC-P16`..`P19`). |
| **Tahap 1B** | `AC-D01`..`AC-D11` (kecuali gate `TD-14`/`TD-15`) terverifikasi; Driver belum `APPROVED` ditolak `403` saat `ONLINE`; uji concurrency `accept` memastikan hanya 1 Driver menang (`409` untuk lainnya); `COMPLETED` tidak mengubah payment menjadi `PAID` (`AC-I03`). |
| **Tahap 1C** | `AC-A01`..`AC-A11` sesuai izin `TD-29`; penolakan verifikasi Driver wajib alasan & mencatat `audit_logs` (`AC-A04`, `AC-A09`); akses file dokumen privat tidak memakai URL publik; tidak ada tombol mark-paid Tunai. |
| **Tahap 1D** | `AC-M01`..`AC-M07` terpenuhi tanpa mutasi operasional; sumber data & periode tampil (`AC-M06`); akses `/admin/*` ditolak dan ekspor ditolak tanpa permission/data/gate; komisi/bersih belum tersedia sebelum `TD-15`. |
| **Tahap 1E** | `AC-I01`..`AC-I07` lulus uji integrasi, E2E lintas 4 aplikasi, negative RBAC/PII test, uji offline/stale GPS, uji performa awal, dan restore drill MySQL; status **Siap Rilis** hanya diberikan setelah seluruh release gate `TD-11`, `TD-14`, `TD-15` disahkan. |

---

## 13. Rekomendasi Eksekusi Awal (Aman Tanpa Menunggu TBD)

1. **Kerjakan Segera:** Setup struktur `BackEnd/src/` (`express`, error envelope, `requestId`, `helmet`, `cors`, logger, `.env.example`), jalankan MySQL dev + migrasi skema inti fleksibel (`VARCHAR` status), pasang token **Urban Prestige** & komponen reusable primitif di `pelanggan`, `driver`, `Admin`, `Manager`, dan susun kerangka routing 65 screen dengan state `loading`/`empty`/`error`/`offline`.
2. **Siapkan dengan Stub Terisolasi:** Adapter Peta (`TD-07`), Adapter OTP (`TD-08`), Adapter Notifikasi (`TD-18`), Local Private Storage (`TD-27`), dan kalkulator estimasi dev berlabel `[STUB/DEV ONLY - MENUNGGU TD-11]`.
3. **Tahan / Jangan Aktifkan:** Tarif riil (`TD-11`), pelunasan Tunai (`TD-14`), komisi/net (`TD-15`), matching/pembatalan final (`TD-12`/`TD-13`), multi-kendaraan (`TD-36`), GPS background (`TD-37`), izin granular/ekspor (`TD-10`/`TD-29`), keluhan in-app (`TD-21`), dan transaksi Makanan/Kirim/Promo (`CR001-TBD-01..11`).
4. **Dilarang Masuk MVP:** Non-tunai/Midtrans (`TD-34`), Rating/ulasan (`FR-19`), Chat, Pesan Terjadwal, Share Trip, SOS, Dark Mode, deteksi fraud otomatis (`TD-32`), Belanja/Pulsa/Tiket, dan mutasi data oleh Manajer.

