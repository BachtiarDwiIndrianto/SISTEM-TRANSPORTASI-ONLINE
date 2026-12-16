# DESIGN_MANAGER.md : Pedoman Desain UI/UX Website Manajer (Sistem Transportasi Online)

**Pembacaan Desain (Design Read):** Aplikasi analitik dan pelaporan web desktop (React Web) untuk Manajer perusahaan, berstruktur kartu KPI terukur, grafik berpertanyaan jelas, dan tabel rincian baca-saja yang mewarisi identitas visual `DESIGN_PELANGGAN.md` dengan setelan dial **ENERGY 1 / RHYTHM 2 / MOTION 1**.

---

## A. Informasi Dokumen

| Atribut | Keterangan |
|---|---|
| **Nama Proyek** | Sistem Transportasi Online |
| **Nama Dokumen** | `DESIGN_MANAGER.md` |
| **Versi** | 0.2 (CR-001) |
| **Tanggal Revisi** | 6 Desember 2026 |
| **Status Dokumen** | **Draft untuk Ditinjau** *(belum final, belum diuji prototipe/kode React, dan belum siap implementasi produksi sebelum definisi KPI `TD-23`, komisi `TD-15`, pelunasan Tunai `TD-14`, dan hak ekspor/ubah `TD-10`/`TD-29` disetujui)* |
| **Tujuan** | Menetapkan pedoman UI/UX Website Manajer (*read-only* secara default) yang konsisten dengan seluruh dokumen proyek tanpa mengarang metrik, rumus bisnis, hak akses operasional, atau endpoint baru. |
| **Platform Target** | React Web (`FrontEnd/Manager`, paket `transportasi-manager`, React `^19.3.1`, Vite `^8.3.6`) |

### Dokumen Referensi dan Prioritas Sumber

1. **`documentation/TECHNICAL_PLAN.md` (v0.8, 4 Desember 2026)** : acuan utama arsitektur, pemisahan mutlak Website Manajer dan Admin (`TD-10`, `TD-29`), namespace `/api/v1/manager/*`, dan daftar keputusan teknis (`TD-01`..`TD-37`).
2. **`documentation/PRD_SistemTransportasiOnline.md` (v1.1.4, 3 Desember 2026, namespace `PRD_S:`)** : baseline acceptance produk (`TD-31`), ruang lingkup Website Manajer (§6.4), Acceptance Criteria (`AC-M01`..`AC-M08`, `AC-I01`..`AC-I07`), pembatasan komisi (§3.2 & §6.4), dan register keputusan (`PRD_S:D-01`..`D-25`).
3. **`documentation/API_SPECIFICATION.md` (v0.1, 4 Desember 2026)** : acuan kontrak endpoint `EP-AUTH-004`/`005`/`008`, `EP-NTF-001`/`002`, serta `EP-MGR-001`..`003`.
4. **`documentation/DATABASE.md` (v0.1, 4 Desember 2026)** : acuan struktur tabel operasional (`orders`, `payments`, `driver_earnings`, `services`, `drivers`, `users`, `audit_logs`) sebagai sumber agregasi laporan.
5. **`documentation/DESIGN_PELANGGAN.md` (v3.3.0, `DP:`)**, **`documentation/DESIGN_DRIVER.md` (v0.2)**, dan **`documentation/DESIGN_ADMIN.md` (v0.1)** : referensi konsistensi visual bersama, token Lampiran A, serta arahan Lampiran E untuk `DESIGN_MANAGER.md`.
6. **`documentation/Laporan Project.docx` (12 November 2026, `LP:`)** dan **`PRD.md` (v1.0, `PRD1:`)** : referensi sumber kebutuhan (`LP:FR-18`, `LP:FR-23`, `PRD1:FR-025`..`FR-029`, `PRD1:BR-017`, `BR-018`).

---

## B. Gambaran Website Manajer

### B.1 Tujuan Website Manajer
Website Manajer adalah aplikasi web tersendiri yang membantu pihak manajemen perusahaan memantau ringkasan operasional, mengevaluasi kinerja layanan Ojek dan Mobil, menganalisis tren pemesanan dan aktivitas Driver, serta membaca laporan transaksi dan pendapatan (hanya bila data dan rumusnya sudah disetujui) sebagai dasar evaluasi dan pengambilan keputusan bisnis.

### B.2 Pengguna Utama
Pihak Manajemen Perusahaan (**Manajer**) dengan akun ber-role `manager` hasil *provisioning* internal (`clientType: "MANAGER_WEB"`).

### B.3 Ruang Lingkup dan Tanggung Jawab Manajer (MVP)
- **Hak Akses Read-Only Secara Default (`TD-10`):** Manajer hanya dapat membaca ringkasan, grafik tren, dan tabel laporan agregat yang sumber data, definisi rumus, serta periode pengukurannya jelas (`AC-M06`, `AC-M07`).
- **Pemantauan Berbasis Agregat & Tanpa PII Sensitif:** Manajer tidak melihat foto/nomor dokumen KTP/SIM/STNK Driver, password/token, keluhan mentah, maupun koordinat GPS individu Pelanggan/Driver (`API_SPECIFICATION.md` §E.2 & `EP-MGR-002`).
- **Tindakan yang Dilarang Tanpa Keputusan Terpisah:** Manajer **tidak dapat** menghapus data, mengubah data Pelanggan/Driver, mengubah status perjalanan, mengubah transaksi, mengubah tarif, mengubah komisi, atau mengubah konfigurasi operasional (`PRD_S:§5.4`, `PRD1:FR-028`, `TD-10`, `TD-29`). Fitur ekspor laporan (`EP-MGR-003`) juga **nonaktif secara default** hingga `PRD_S:D-15` disetujui (`AC-M08`).

---

## C. Perbedaan Manajer dan Admin

Website Manajer (`FrontEnd/Manager`) dan Website Admin (`FrontEnd/Admin`) adalah dua proyek dan aplikasi terpisah dengan otorisasi yang saling terisolasi (`TD-10`, `PRD1:BR-018`).

| Aspek | Website Manajer (`FrontEnd/Manager`) | Website Admin (`FrontEnd/Admin`) |
|---|---|---|
| **Fokus & Peran** | Monitoring kinerja layanan, analisis tren periode, statistik agregat, dan pembacaan laporan untuk keputusan bisnis. | Pengelolaan operasional harian: verifikasi dokumen Driver, pemantauan order/pembayaran satuan, keluhan, dan kontrol layanan. |
| **Namespace Endpoint** | `/api/v1/manager/*` (`EP-MGR-001`..`003`), `/api/v1/auth/*`, `/api/v1/notifications/*`. **Ditolak (`403`)** pada `/api/v1/admin/*`. | `/api/v1/admin/*`, `/api/v1/orders/*` (baca berizin), `/api/v1/notifications/*`. **Ditolak (`403`)** pada `/api/v1/manager/*`. |
| **Kewenangan Mutasi** | **Read-only secara default**; mutasi kebijakan/tarif/promo/komisi dan ekspor ditolak sampai disahkan (`TD-10`, `TD-29`). | Mutasi operasional terbatas sesuai izin `TD-29` (verifikasi Driver, status akun dengan `reason`, status layanan, keluhan). |
| **Akses Data Pengguna & Dokumen** | Hanya metrik agregat (`approvedDriversCount`, `activeDriversInPeriod`); **tidak mengakses** KTP/SIM/STNK atau profil individual. | Mengakses daftar Pelanggan/Driver (`EP-ADM-005`, `007`) dan berkas privat dokumen (`EP-ADM-009` teraudit). |
| **Akses Data Transaksi & Keuangan** | Membaca agregat transaksi bruto per periode & layanan (`Ojek`/`Mobil`), serta komisi/pendapatan bersih hanya setelah `TD-15` sah. | Membaca order individual (`EP-ADM-002`) dan catatan pembayaran satuan (`EP-ADM-003`) tanpa KPI strategis Manajer. |

---

## D. Design System

Website Manajer memakai ulang token CSS dari `DESIGN_PELANGGAN.md` (Lampiran A) dan `DESIGN_ADMIN.md` agar seluruh ekosistem aplikasi berbagi bahasa visual yang konsisten, dengan penyesuaian khusus untuk kepadatan informasi analitik, grafik, dan pembanding periode.

### D.1 Deklarasi Dials dan Alasan Desain (`R-31` dan Part 3)
- **ENERGY 1 (Calm Analytical Precision):** Latar kanvas `#F8F9FA` dengan kartu putih `#FFFFFF` menjaga angka besar, sumbu grafik, dan tabel laporan tetap mudah dibandingkan tanpa kelelahan warna. `brand` `#00AA13` dipakai sangat hemat pada aksen identitas merek dan indikator menu aktif, sementara `primary` `#008A10` hanya untuk tombol aksi terapkan filter dan seri utama.
- **RHYTHM 2 (Structured Analytical Composition):** Halaman Dashboard disusun dari baris ringkasan KPI -> seksi grafik tren & distribusi 2 kolom -> ringkasan performa agregat; halaman laporan menempatkan bar kontrol filter periode & granularity di atas -> visualisasi grafik -> tabel rincian berpagination di bawah.
- **MOTION 1 (Static / Functional Only):** Transisi terbatas pada hover/focus kontrol dan pemunculan tooltip grafik (`100 ms`), menghormati `prefers-reduced-motion: reduce`, dan bebas dari animasi loop.

### D.2 Warna (Mewarisi `DESIGN_PELANGGAN.md` §4 & `DESIGN_ADMIN.md` §D.2)

| Peran Token | Token | HEX | Penggunaan pada Website Manajer | Kontras WCAG AA | Alasan Penggunaan (`R-31`) |
|---|---|---|---|---|---|
| Identitas | `--color-brand` | `#00AA13` | Indikator kiri tab sidebar aktif (`3 px`), ikon merek `>= 24 px` | 3,11:1 vs putih (grafis saja) | Menjaga kesinambungan identitas sistem tanpa dipakai pada teks kecil. |
| Aksi & Seri 1 | `--color-primary` | `#008A10` | Tombol *"Terapkan Filter"*, ring fokus `2 px`, seri grafik **Ojek / Selesai** | **4,52:1** vs putih | Memenuhi kontras AA pada tombol dan membedakan kategori layanan utama pada grafik. |
| Aksi Tekan | `--color-primary-pressed` | `#007D0E` | State hover/active tombol `primary` | **5,33:1** vs putih | Umpan balik visual jelas saat interaksi pointer. |
| Container Aktif | `--color-primary-container` | `#E3F7E5` | Latar item sidebar aktif, badge status tersedia/selesai | **14,68:1** (`text-primary`) | Penanda aktif halus tanpa blok warna pekat. |
| Seri 2 & Info | `--color-info` (`accent-blue-strong`) / `--color-info-container` | `#0A7EA4` / `#DDF2F8` | Seri grafik **Mobil / Aktif**, banner info sumber data & periode (`AC-M06`) | **4,63:1** (putih di atas `#0A7EA4`) | Kontras kuat terhadap seri hijau `primary` pada bar/line/donut chart (>= 3:1). |
| Seri 3 & Gate | `--color-warning` / `--color-warning-container` | `#8A5A00` / `#FFF4D6` | Seri grafik **Dibatalkan**, banner peringatan fitur/rumus `TBD` (`TD-14`, `TD-15`, `TD-23`) | **5,41:1** (`#8A5A00` di atas `#FFF4D6`) | Menandai data pembatalan dan angka berstatus menunggu aturan tanpa kesan error sistem. |
| Seri 4 & Error | `--color-error` / `--color-error-container` / `--color-on-error-container` | `#D32F2F` / `#FDE3E6` / `#B3261E` | Seri grafik **Tanpa Driver**, pesan gagal muat laporan | **4,98:1** (putih di atas `#D32F2F`); **5,39:1** (`#B3261E` di atas container) | Memisahkan kondisi kegagalan pencarian Driver dan error pemuatan data. |
| Kanvas & Permukaan | `--color-background` / `--color-surface` | `#F8F9FA` / `#FFFFFF` | Latar halaman / kartu KPI, grafik, tabel, sidebar, topbar | Dasar | Memisahkan kontainer laporan putih dari latar secara bersih. |
| Teks & Garis | `--color-text-primary` / `--color-text-secondary` / `--color-outline` / `--color-outline-subtle` | `#1F1F1F` / `#5F6672` / `#8A9099` / `#E5E7EB` | Nilai angka KPI (`16,48:1`), label sumbu & keterangan sumber (`5,78:1`), border filter (`3,22:1`), border kartu/tabel | Lulus WCAG AA | Menjamin keterbacaan tabel dan legenda grafik pada layar desktop. |

### D.3 Typography, Spacing, dan Layout Desktop/Tablet
- **Font:** `'Rubik', 'Inter', system-ui, -apple-system, sans-serif` (dibundel lokal di aset web). Seluruh angka KPI, persentase, nominal `IDR`, dan kolom tabel numerik memakai `font-variant-numeric: tabular-nums`.
- **Skala Tipografi:**
  - `30 px` Bold (`line-height: 36 px`): Nilai angka utama pada **Card Statistik** Dashboard/Laporan (`tabular-nums`).
  - `24 px` Bold (`line-height: 32 px`): Satu `<h1>` judul halaman per layar.
  - `18 px` SemiBold (`line-height: 24 px`): Judul seksi grafik & modal (`<h2>`).
  - `16 px` SemiBold (`line-height: 22 px`): Judul kartu ringkasan (`<h3>`).
  - `14 px` Regular/Medium (`line-height: 20 px`): Label navigasi, sel tabel, kontrol filter/input.
  - `12 px` Regular/Medium (`line-height: 16 px`): Sumbu grafik, legenda, keterangan `dataSource` & periode (`AC-M06`), badge status (minimum `12 px`).
- **Spacing & Grid 12 Kolom:** Basis `4 px` (`4, 8, 12, 16, 24, 32 px`).
  - **Desktop (`>= 1280 px`):** Sidebar kiri `240 px` (collapse `72 px`), Topbar `64 px`, konten grid 12 kolom (`max-width: 1440 px`, gutter `24 px`, padding `24 px`).
  - **Desktop Kecil (`1024–1279 px`):** Sidebar `220 px` / `72 px`, gutter `16 px`, padding `20 px`.
  - **Tablet (`768–1023 px`):** Sidebar menjadi *overlay drawer* dengan tombol trigger ber-`aria-expanded`; grid 12 kolom mereflow menjadi 2 kolom kartu metrik dan 1 kolom grafik penuh; tabel memakai kontainer `overflow-x: auto`.
  - **Layar Sempit (`< 768 px`):** Seluruh kartu & grafik menumpuk 1 kolom dengan target sentuh kontrol `>= 44 x 44 px`.

### D.4 Spesifikasi Komponen Web Manajer
- **Sidebar (`<nav aria-label="Navigasi Manajer">`):** Menampilkan hanya tujuan analitik & pelaporan yang sah (`MGR-002`..`007`), label grup tenang (`Ringkasan`, `Analisis`, `Laporan`), item aktif berlatar `--color-primary-container` + garis kiri `3 px` `--color-brand`, tombol collapse `aria-expanded`, dan dukungan `Escape` + pengembalian fokus pada mode drawer tablet.
- **Topbar (`<header>` `64 px`):** Kiri: trigger drawer (bila `< 1024 px`) + breadcrumb rute + **badge status akses `"Mode Baca (Read-Only)"`** agar batas kewenangan terlihat jelas. Kanan: ikon Notifikasi (`EP-NTF-001` dengan `NotificationBadge`) + menu akun Manajer (`Profil & Sesi`, `Keluar`).
- **Card Statistik:** Wadah putih `1 px solid --color-outline-subtle`, radius `12 px`, padding `20 px`. Wajib memuat: (1) judul metrik spesifik, (2) nilai aktual dari API (`tabular-nums`) atau teks `"Menunggu aturan TD-*"` bila `null`, dan (3) catatan sub-teks sumber/periode (`AC-M06`). **Dilarang** memasang angka delta `+X%` apabila API belum mengembalikan data pembanding periode sebelumnya (`R-17`).
- **Grafik (Chart):**
  - Judul grafik wajib berupa pertanyaan atau pernyataan metrik yang terjawab (`antislop-ui` §Charts Without a Question), disertai label periode (`from`–`to`) dan `dataSource`.
  - Rasio kontras warna antar-seri & terhadap latar minimal `3:1`, ditambah pola/titik pembeda pada line chart dan celah putih `2 px` pada donut chart agar tidak mengandalkan warna saja (`C-4`).
  - Setiap grafik dilengkapi toggle atau tabel ringkas setara di bawahnya agar dapat dibaca oleh keyboard/pembaca layar (`R-32`).
- **Tabel (`<table>` Semantik):** Header `<thead>` berlatar `--color-surface-variant`, tinggi baris min. `48 px`, kolom teks rata kiri, kolom angka/nominal rata kanan (`tabular-nums`), tanpa kolom aksi mutasi operasional (`Edit`/`Hapus`). Mendukung pagination backend (`page`, `limit`).
- **Filter & Date Range Picker:** Bar filter persisten di atas halaman laporan/analisis berisi pemilih rentang tanggal wajib (`from`, `to` beserta preset cepat: `7 Hari Terakhir`, `30 Hari Terakhir`, `Bulan Ini`), pemilih `groupBy` (`Harian`/`Mingguan`/`Bulanan`), dan pemilih `serviceCode` (`Semua`, `Ojek`, `Mobil`). Menampilkan zona waktu eksplisit (`UTC` dari API atau konversi tampilan lokal sesuai keputusan `TD-23`).
- **Button, Modal, Badge, dan Tooltip:**
  - *Button:* Tinggi min. `40 px` (`44 px` pada layar sentuh), `cursor: pointer` aktif / `cursor: not-allowed` saat gated (`TD-10` tombol Ekspor CSV nonaktif dengan keterangan *"Ekspor menunggu persetujuan D-15"*).
  - *Modal:* Fokus trap, tombol tutup `X`, tutup dengan `Escape`, fokus kembali ke pemicu (`R-32`). Dipakai untuk dialog konfirmasi Logout dan detail informasi sumber/definisi KPI.
  - *Badge:* Pill `12 px` Medium untuk menandai status aturan data (`Tersedia`, `Read-Only`, `Menunggu TD-15`, `TBD TD-23`).
  - *Tooltip:* Dapat dipicu lewat hover **dan** fokus keyboard (`focus-visible`) pada titik grafik atau ikon info definisi rumus KPI, dengan latar `--color-inverse-surface` (`16,48:1`).
- **Loading, Empty, Error, dan Offline State (`R-27`):**
  - *Loading:* Skeleton kartu KPI, kotak grafik berlabel `"Memuat grafik..."`, dan skeleton baris tabel.
  - *Empty:* Menjelaskan tidak adanya transaksi pada periode terpilih beserta aksi `"Ubah Rentang Tanggal"` atau `"Reset Filter"` (tanpa mengisi angka `0` palsu untuk metrik yang memang `null` karena gate `TD-*`).
  - *Error:* Banner `error-container` dengan pesan Bahasa Indonesia + `requestId` + tombol `"Coba lagi"`; `403` menampilkan pesan hak akses peran Manajer.
  - *Offline:* Strip `warning-container` di bawah Topbar (*"Koneksi terputus. Menampilkan data laporan terakhir yang tersimpan di sesi ini."*) dan menonaktifkan muat ulang/ubah filter sampai tersambung kembali.

---

## E. Struktur Navigasi

### E.1 Evaluasi 8 Menu Kandidat terhadap Kebutuhan dan `API_SPECIFICATION.md`

| No | Menu Kandidat | Dukungan PRD & API (`API_SPECIFICATION.md`) | Keputusan Navigasi |
|---|---|---|---|
| 1 | **Dashboard** | Didukung penuh `PRD_S:§6.4.A` & `EP-MGR-001` (`GET /manager/dashboard`). | **Aktif di Sidebar** (`MGR-002`). |
| 2 | **Analisis Operasional** | Didukung `PRD_S:§6.4.B`, `EP-MGR-002` (`type=transactions`, `services`). | **Aktif di Sidebar** (`MGR-003`). |
| 3 | **Statistik Perjalanan** | Menggunakan dataset yang sama dengan `EP-MGR-002` (`transactions` & `services`). | **Digabung ke Analisis Operasional (`MGR-003`)** agar tidak mengulang halaman dengan grafik sama (`C-3`). |
| 4 | **Analisis Driver** | Didukung `PRD_S:§6.4.B`, `EP-MGR-001` (`driverActivity`), & `EP-MGR-002` (`type=driver-performance`, detail kolom `TBD TD-23`). | **Aktif di Sidebar** (`MGR-004`, menampilkan metrik sah + slot `TBD TD-23`). |
| 5 | **Analisis Pelanggan** | **Celah API & PRD_S:** `PRD_S:§6.4` tidak merinci analisis pelanggan, dan `EP-MGR-001`/`002` belum menyediakan metrik total pelanggan maupun `type=customers`. | **Tidak dipasang sebagai link aktif di Sidebar MVP (`R-24`)**; didokumentasikan sebagai halaman `MGR-005` berstatus **Gated / Usulan API (`TBD TD-23`)**. |
| 6 | **Laporan Pendapatan** | Didukung `PRD_S:§6.4.C`, `FR-18`, `EP-MGR-002` (`type=revenue`, `commission`), tunduk pada `TD-11`, `TD-14`, `TD-15`. | **Aktif di Sidebar** (`MGR-006`) dengan nilai komisi & pendapatan bersih tetap terkunci (`null`) hingga `TD-15`. |
| 7 | **Laporan Perusahaan** | Didukung `PRD_S:§6.4.C`, `EP-MGR-002` (seluruh `type` baca-saja) & `EP-MGR-003` (`export` nonaktif `TD-10`/`TD-29`). | **Aktif di Sidebar** (`MGR-007`) sebagai pusat rekap & tabel laporan; tombol Ekspor tetap nonaktif `TBD`. |
| 8 | **Pengaturan Profil** | `EP-AUTH-004`, `008` (belum ada `GET /manager/me` terpisah). | **Diakses via Menu Akun Topbar** (`MGR-009`) bersama **Notifikasi** (`MGR-008` via ikon lonceng Topbar). |

### E.2 Susunan Sidebar Website Manajer
- **Ringkasan:** Dashboard (`MGR-002`)
- **Analisis:** Analisis Operasional & Perjalanan (`MGR-003`), Analisis Driver (`MGR-004`) *(Catatan: Analisis Pelanggan `MGR-005` baru muncul di sidebar bila `TD-23` & endpoint disahkan)*
- **Laporan:** Laporan Pendapatan (`MGR-006`, gated `TD-14`/`TD-15`), Laporan Perusahaan (`MGR-007`, ekspor gated `TD-10`/`TD-29`)

---

## F. Dashboard Manajer

Dashboard Manajer (`MGR-002`, memanggil `EP-MGR-001`) wajib mencantumkan keterangan sumber data (`dataSource`) dan periode (`from`, `to`) pada tampilan (`AC-M06`). Evaluasi metrik kandidat berikut memisahkan metrik yang sudah tersedia pada `EP-MGR-001` dari metrik yang belum tersedia (`TBD`):

| Metrik Kandidat | Status di `EP-MGR-001` | Definisi Operasional | Sumber Data & Tabel DB | Periode Perhitungan | Rumus Perhitungan |
|---|---|---|---|---|---|
| **Perjalanan Selesai (`completedOrdersCount`)** | **Tersedia** | Jumlah pesanan yang mencapai status akhir `COMPLETED` pada periode terpilih. | `orders` (`status_pesanan = 'COMPLETED'`) | Rentang `from`–`to` (`waktu_pesan`/`waktu_selesai`, finalisasi `TD-23`) | `COUNT(orders.id)` berstatus `COMPLETED` |
| **Pembatalan (`cancelledOrdersCount`)** | **Tersedia** | Jumlah pesanan yang berakhir dengan status `CANCELLED` pada periode terpilih. | `orders` (`status_pesanan = 'CANCELLED'`) | Rentang `from`–`to` | `COUNT(orders.id)` berstatus `CANCELLED` |
| **Pesanan Tanpa Driver (`noDriverOrdersCount`)** | **Tersedia** | Jumlah pesanan yang gagal menemukan Driver dan berakhir `NO_DRIVER`. | `orders` (`status_pesanan = 'NO_DRIVER'`) | Rentang `from`–`to` | `COUNT(orders.id)` berstatus `NO_DRIVER` |
| **Jumlah Pemesanan (Agregat Terminal)** | **Sebagian (`TBD`)** | `EP-MGR-001` mengembalikan komponen terminal (`completed + cancelled + noDriver`); total keseluruhan termasuk order berjalan belum menjadi field tersendiri. | `orders` | Rentang `from`–`to` | Penjumlahan status terminal yang tersedia *(definisi inklusi order aktif `TBD TD-23`)* |
| **Distribusi Layanan Ojek & Mobil (`serviceBreakdown`)** | **Tersedia** | Rincian jumlah pesanan selesai masing-masing untuk `OJEK` dan `MOBIL`. | `orders` JOIN `services` (`kode_layanan IN ('OJEK', 'MOBIL')`) | Rentang `from`–`to` | `COUNT(orders.id)` dikelompokkan per `serviceCode` |
| **Performa / Aktivitas Driver (`driverActivity`)** | **Tersedia Ringkas** | `approvedDriversCount` (jumlah Driver terverifikasi `APPROVED`) dan `activeDriversInPeriod` (Driver yang aktif menangani transaksi pada periode). | `drivers` (`status_verifikasi`), `orders` (`driver_id`) | `approvedDriversCount`: saat ini; `activeDriversInPeriod`: `from`–`to` | `COUNT` Driver `APPROVED`; `COUNT(DISTINCT orders.driver_id)` pada periode *(detail definisi "aktif" `TD-23`)* |
| **Nilai Transaksi Bruto (`grossTransactionValue`)** | **Tersedia (Gated `TD-11`/`TD-23`)** | Total nilai perjalanan bruto sebelum komisi dalam mata uang `IDR`. | `orders` (`tarif` / `tarif_estimasi`), `payments` | Rentang `from`–`to` | `SUM` nilai transaksi sah *(definisi inklusi `cancellation_fee` & status `TD-11`/`TD-23`)* |
| **Ringkasan Pendapatan: Komisi & Bersih (`financials`)** | **Gated (`null` s.d. `TD-15`)** | `totalCompanyCommission` & `totalDriverNetEarnings`; selama `commissionRuleStatus = "PENDING_APPROVAL_TD_15"` bernilai `null`. | `driver_earnings` (`komisi_perusahaan`, `pendapatan_driver`) | Rentang `from`–`to` | **TBD (`TD-15` / `PRD_S:D-17`)**, dilarang mengarang persentase komisi di frontend. |
| **Tren Pemesanan** | **Tersedia via `EP-MGR-002`** | Rangkaian jumlah pesanan selesai & batal menurut bucket `day`/`week`/`month`. | `orders`, `services` | Rentang `from`–`to` (`groupBy`) | Agregasi `EP-MGR-002` `type=transactions` per `bucketDate` |
| **Total Pelanggan & Perjalanan Aktif Saat Ini** | **Belum Tersedia di API Manajer** | `EP-MGR-001` belum mengembalikan `totalCustomers` maupun `activeOrdersCount` (hanya ada di `EP-ADM-001` Admin). | `users` / `orders` | `TBD TD-23` | **Belum tersedia (`TBD TD-23`)**, tidak dirender dengan angka tebakan pada Dashboard Manajer. |

---

## G. Analisis Operasional

Halaman Analisis Operasional & Statistik Perjalanan (`MGR-003`) memvisualisasikan data dari `EP-MGR-002` (`type = "transactions"` dan `type = "services"`) serta `EP-MGR-001`:

| Analisis yang Dibutuhkan | Jenis Visualisasi | Sumber Endpoint & Field | Alasan Pemilihan Visualisasi |
|---|---|---|---|
| **1. Tren Pemesanan & Perjalanan Selesai vs Batal** | **Line Chart (Multi-Seri)** | `EP-MGR-002` (`type=transactions`, `bucketDate`, `completedOrdersCount`, `cancelledOrdersCount`) | Line chart paling jelas menunjukkan kenaikan/penurunan volume perjalanan dari waktu ke waktu (`day`/`week`/`month`) dan pola lonjakan periode. |
| **2. Distribusi Layanan Ojek dan Mobil** | **Donut Chart + Tabel Proporsi** | `EP-MGR-001` (`serviceBreakdown[]`) & `EP-MGR-002` (`type=services`, `serviceCode`) | Empat kode layanan resmi (OJEK, MOBIL, FOOD, DELIVERY) dianalisis jika data tersedia; kategori kosong tidak diberi nilai rekaan (`#008A10` & `#0A7EA4`) + label angka langsung terbaca seketika. |
| **3. Perbandingan Status Perjalanan (Selesai vs Batal vs Tanpa Driver)** | **Grouped / Stacked Bar Chart** | `EP-MGR-001` (`completedOrdersCount`, `cancelledOrdersCount`, `noDriverOrdersCount`) & `EP-MGR-002` | Bar chart memudahkan perbandingan besaran absolut antar status hasil pencarian dan penyelesaian di setiap periode atau layanan. |
| **4. Tingkat Pembatalan (`Cancellation Rate`)** | **Kartu Rasio Kondisional (`TBD`)** | Turunan dari `cancelledOrdersCount` dan total order periode (`EP-MGR-001`/`002`) | Hanya ditampilkan apabila definisi penyebutnya (*apakah `NO_DRIVER` masuk pembagi atau hanya order ber-Driver*) disahkan pada `TD-23`; sebelum itu tampilkan angka absolut pembatalan tanpa persentase asumsi. |
| **5. Aktivitas Driver Ringkas** | **Kartu Perbandingan + Tabel Ringkasan** | `EP-MGR-001` (`approvedDriversCount` vs `activeDriversInPeriod`) & `EP-MGR-002` (`driver-performance`) | Membandingkan kapasitas mitra terdaftar yang disetujui terhadap mitra yang benar-benar aktif dalam periode terpilih. |
| **6. Rincian Numerik Periode** | **Tabel Ringkasan** | `EP-MGR-002` (`rows[]`) | Menjamin akurasi pembacaan nilai eksak dan memenuhi aksesibilitas pembaca layar sebagai pendamping seluruh grafik. |

---

## H. Analisis Driver

Halaman Analisis Driver (`MGR-004`) dirancang strictly agregat dan read-only, mengonsumsi `EP-MGR-001` (`driverActivity`) dan `EP-MGR-002` (`type = "driver-performance"`):

- **Informasi yang Ditampilkan (Hanya Data Sah & Non-PII):**
  - **Driver Disetujui (`approvedDriversCount`):** Jumlah mitra yang berstatus `APPROVED` dan memenuhi syarat bekerja.
  - **Driver Aktif pada Periode (`activeDriversInPeriod`):** Jumlah Driver unik yang aktif menangani perjalanan dalam rentang tanggal filter.
  - **Distribusi Aktivitas & Volume Perjalanan (`driver-performance`):** Grafik batang perbandingan jumlah perjalanan selesai vs dibatalkan per periode atau per layanan (`Ojek`/`Mobil`), disertai rasio keterlibatan (`activeDriversInPeriod / approvedDriversCount`) bila definisinya disepakati pada `TD-23`.
  - **Tingkat Penyelesaian Perjalanan (Kondisional `TD-23`):** Hanya dihitung bila aturan penyebut penyelesaian Driver disetujui di `TD-23`.
- **Pembatasan Tegas Sesuai Ketentuan:**
  - **Tanpa Sistem Pemeringkatan / Leaderboard:** Sesuai ketentuan prompt dan penundaan fitur rating (`PRD_S:FR-19`, `DP:D-15`), halaman ini **tidak menampilkan** peringkat Driver terbaik/terburuk, skor bintang, maupun data pribadi/dokumen KTP/SIM Driver.
  - **Celah Skema `driver-performance`:** Karena `API_SPECIFICATION.md` belum merinci field `rows[]` khusus untuk `type = "driver-performance"`, tabel rincian di `MGR-004` menampilkan struktur kolom generik (`bucketDate`, `serviceCode`, metrik agregat `EP-MGR-002`) dan menandai kolom performa detail per Driver sebagai **`TBD TD-23`**.

---

## I. Analisis Pelanggan

Halaman Analisis Pelanggan (`MGR-005`) dimaksudkan untuk memantau aktivitas agregat pelanggan tanpa data pribadi (`LP:NFR-06`), mencakup kebutuhan konseptual:
- Jumlah pelanggan terdaftar & pelanggan aktif bertransaksi per periode.
- Aktivitas pemesanan & frekuensi penggunaan agregat (mis. rata-rata pesanan per pelanggan aktif).
- Distribusi layanan pilihan (`Ojek` vs `Mobil`) dan tren penggunaan antar periode.

**Status Aktual Berdasarkan Dokumen Sumber (`TBD TD-23` / Celah API):**
- `PRD_S` §6.4 (`Website Manajer`) belum mencantumkan kebutuhan analisis pelanggan sebagai bagian ruang lingkup awal Manajer, dan `API_SPECIFICATION.md` v0.1 (`EP-MGR-001` serta `EP-MGR-002`) **belum menyediakan** metrik jumlah pelanggan, frekuensi penggunaan pelanggan, maupun parameter `reportType = "customers"`.
- **Aturan UI Saat Ini:** Halaman `MGR-005` didokumentasikan sebagai **rancangan kondisional / *Gated TBD***, tidak dipasang di sidebar utama sebelum `TD-23` menyetujui definisi KPI pelanggan & revisi API, dan **dilarang keras** menampilkan nama, nomor HP, email, maupun alamat rumah/tujuan individual Pelanggan (`LP:NFR-06`).

---

## J. Laporan Pendapatan

Halaman Laporan Pendapatan (`MGR-006`) mengonsumsi `EP-MGR-001` (`transactions.grossTransactionValue`, `financials`) dan `EP-MGR-002` (`type = "revenue"` dan `type = "commission"`), serta diawasi ketat oleh **tiga Release Gate**: **`TD-11`**, **`TD-14`**, dan **`TD-15`**.

| Komponen Laporan Pendapatan | Status Saat Ini | Aturan Tampilan UI Wajib |
|---|---|---|
| **Tarif & Nilai Transaksi Bruto (`grossTransactionValue`)** | **Gated sebagian (`TD-11`, `TD-23`)** | Ditampilkan dari `EP-MGR-001`/`002` hanya dengan label *"Nilai Transaksi Bruto (Sebelum Komisi)"*. Apabila `TD-11` belum disahkan dan sistem berjalan dalam mode stub/uji, wajib tampil banner peringatan bahwa nominal belum merupakan tarif produksi final. |
| **Pembayaran Tunai & Status `PAID`** | **Gated (`TD-14` / `PRD_S:D-18`)** | UI wajib memisahkan status perjalanan `COMPLETED` dari pelunasan `PAID`. Selama `TD-14` belum menetapkan mekanisme konfirmasi pembayaran Tunai dan `EP-MGR-001`/`002` belum memisahkan agregat `PAID` vs `PENDING`, UI menampilkan banner tegas: *"Status selesai perjalanan (COMPLETED) tidak berarti pembayaran Tunai telah terkonfirmasi lunas (Menunggu TD-14)."* |
| **Komisi Perusahaan (`companyCommission` / `totalCompanyCommission`)** | **Terkunci `null` (`TD-15` / `PRD_S:D-17`)** | Menampilkan teks **"Belum tersedia (Menunggu formula resmi TD-15)"**. Dilarang mengarang persentase komisi atau menghitung perkiraan di React. |
| **Pendapatan Bersih Driver (`driverNetEarnings` / `totalDriverNetEarnings`)** | **Terkunci `null` (`TD-15` / `PRD_S:D-17`)** | Menampilkan teks **"Belum tersedia (Menunggu formula resmi TD-15)"**. Laporan `type = "commission"` tetap terkunci bila server mengembalikan `422 COMMISSION_REPORT_GATED_TD_15`. |

---

## K. Detail Screen

| ID Halaman | Nama Halaman | Tujuan | Komponen UI | Informasi Ditampilkan | Grafik / Tabel | Filter & Periode | Interaksi | Endpoint API & Tabel DB | Loading / Empty / Error State |
|---|---|---|---|---|---|---|---|---|---|
| `MGR-001` | Login Manajer | Mengautentikasi akun `manager` ke `MANAGER_WEB` | Kartu form terpusat, input identitas & sandi, toggle lihat sandi, CTA *"Masuk"* | Judul *"Masuk Website Manajer"*, pesan error aman | Tidak ada | Tidak ada | Submit (`clientType: "MANAGER_WEB"`), toggle sandi | `EP-AUTH-004`, `EP-AUTH-005` / `users`, `user_sessions` | Spinner tombol; N/A; error `401`/`403`/`429` |
| `MGR-002` | Dashboard Manajer | Menyajikan ringkasan KPI & tren singkat read-only | Sidebar, Topbar (`Mode Baca`), Date Range Picker, 4–5 Card Statistik, 2 Grafik ringkas, banner sumber/gate | `period`, `completedOrdersCount`, `cancelledOrdersCount`, `noDriverOrdersCount`, `grossTransactionValue`, `serviceBreakdown`, `driverActivity`, status gate `TD-15` | Donut `Ojek` vs `Mobil` + Bar perbandingan status order | `from`–`to` (default periode sesuai `TD-23`) | Ganti rentang tanggal, tooltip grafik, buka laporan rinci | `EP-MGR-001` / `orders`, `payments`, `driver_earnings`, `services`, `drivers` | Skeleton 5 kartu + 2 grafik; empty *"Belum ada transaksi"*; error + retry |
| `MGR-003` | Analisis Operasional & Perjalanan | Menganalisis tren pemesanan, layanan, pembatalan, & status perjalanan | Filter bar (`from`, `to`, `groupBy`, `serviceCode`), kartu rasio, 2 grafik utama, tabel bucket | Tren `completedOrdersCount` vs `cancelledOrdersCount`, distribusi `Ojek`/`Mobil`, data per `bucketDate` | Line Chart Tren + Grouped Bar Chart + Tabel Rincian | `from`, `to`, `groupBy` (`day`/`week`/`month`), `serviceCode` (`OJEK`/`MOBIL`) | Ganti filter, klik legend/tooltip grafik, pagination tabel | `EP-MGR-002` (`transactions`, `services`), `EP-MGR-001` / `orders`, `services` | Skeleton grafik & tabel; empty periode kosong; error `422`/jaringan |
| `MGR-004` | Analisis Driver | Memantau kapasitas dan aktivitas agregat Driver | Filter bar periode & layanan, 2 Card driver, Bar chart aktivitas, tabel agregat (`TBD TD-23`) | `approvedDriversCount`, `activeDriversInPeriod`, volume selesai vs batal agregat | Bar Chart Aktivitas + Tabel Agregat *(tanpa ranking/rating/PII)* | `from`, `to`, `groupBy`, `serviceCode` | Filter periode, modal info definisi *"Driver Aktif"* (`TD-23`) | `EP-MGR-001`, `EP-MGR-002` (`driver-performance`) / `drivers`, `orders`, `services` | Skeleton kartu & tabel; empty; error `422`/jaringan |
| `MGR-005` | Analisis Pelanggan *(Gated `TBD TD-23`)* | Rancangan kondisional analisis agregat pelanggan (belum aktif di API) | Banner status `TBD TD-23`, slot kartu/grafik nonaktif tanpa angka palsu | Penjelasan keterbatasan API (`EP-MGR-001`/`002` belum punya metrik pelanggan) | Placeholder Line Chart + Tabel Agregat Non-PII *(nonaktif)* | `from`, `to` *(nonaktif)* | Tidak ada request API aktif sampai `TD-23` & endpoint disahkan | *(Usulan: perluasan `EP-MGR-001`/`002`)* / `users`, `orders` | Status gated eksplisit (tidak merender angka palsu) |
| `MGR-006` | Laporan Pendapatan | Menyajikan nilai transaksi bruto & status gate komisi/Tunai | Banner gate `TD-14`/`TD-15`, 3 Card finansial, Bar chart bruto per layanan, tabel rincian | `grossTransactionValue`, `companyCommission` (`null`), `driverNetEarnings` (`null`), `commissionRuleStatus` | Bar Chart Bruto Ojek vs Mobil + Tabel Pendapatan Periode | `from`, `to`, `groupBy`, `serviceCode` | Filter periode, baca tooltip penjelasan `TD-14` & `TD-15` | `EP-MGR-002` (`revenue`, `commission`), `EP-MGR-001` / `orders`, `payments`, `driver_earnings` | Skeleton; empty; `422 COMMISSION_REPORT_GATED_TD_15` ditangani ramah |
| `MGR-007` | Laporan Perusahaan & Ekspor | Menyediakan tabel laporan lengkap seluruh tipe + kontrol ekspor gated | Tabs/Dropdown tipe laporan (`transactions`, `revenue`, `commission`, `services`, `driver-performance`), filter bar, tabel penuh, tombol *"Ekspor CSV"* terkunci `TD-10`/`TD-29` | Seluruh kolom `rows[]` sesuai `reportType`, `period`, dan `dataSource` (`AC-M06`) | Tabel Data Penuh + Pagination | `type`, `from`, `to`, `groupBy`, `serviceCode`, `page`, `limit` | Ganti tipe laporan, filter, pagination; tombol Ekspor menampilkan notice `TD-10`/`TD-29` | `EP-MGR-002`, *(Nonaktif: `EP-MGR-003`)* / `orders`, `payments`, `driver_earnings`, `services`, `drivers`, `audit_logs` | Skeleton tabel; empty; error `403` pada ekspor |
| `MGR-008` | Notifikasi Manajer | Menampilkan notifikasi in-app untuk akun Manajer | Popover Topbar / daftar `InfoListTile` dengan label `"Baru"` | `title`, `body`, `eventType`, `isRead`, `createdAt` | Daftar vertikal | `isRead`, `page`, `limit` | Tandai dibaca (`EP-NTF-002`) | `EP-NTF-001`, `EP-NTF-002` / `notifications` | Skeleton 4 baris; empty `"Belum ada notifikasi"`; error + retry |
| `MGR-009` | Profil dan Sesi Manajer | Menampilkan identitas akun & keluar dari Website Manajer | Kartu profil baca-saja, info mode akses `Read-Only`, tombol *"Keluar dari Akun"* + modal konfirmasi | `user.id`, `user.name`, `user.role = "manager"`, `accountStatus` (dari sesi login) | Tidak ada | Tidak ada | Logout (`EP-AUTH-008`) | `EP-AUTH-008` / `users`, `user_sessions` | Spinner logout; error jaringan -> bersihkan sesi klien (`TD-09`) |

---

## L. User Flow (Mermaid Flowchart)

Seluruh alur di bawah ini bersifat **100% read-only** dan tidak mengubah data operasional maupun keuangan sistem:

```mermaid
flowchart TD
  L["MGR-001 Login Manajer"] -->|"Submit + clientType=MANAGER_WEB"| A1["EP-AUTH-004 POST /auth/sessions"]
  A1 -->|"401 / 403 / 429"| E1["Tampil error aman pada MGR-001"]
  A1 -->|"200 OK (role=manager)"| D["MGR-002 Dashboard Manajer (EP-MGR-001)"]

  D -->|"Pilih menu Analisis Operasional"| AO["MGR-003 Analisis Operasional & Perjalanan (EP-MGR-002)"]
  D -->|"Pilih menu Analisis Driver"| AD["MGR-004 Analisis Driver (EP-MGR-001 & 002 driver-performance)"]
  D -->|"Cek status Analisis Pelanggan"| AC["MGR-005 Gated TBD TD-23 (Belum aktif di API)"]
  D -->|"Pilih menu Laporan Pendapatan / Perusahaan"| RP["MGR-006 & MGR-007 Laporan (EP-MGR-002)"]
  RP -->|"Klik Ekspor CSV (nonaktif default)"| EX["EP-MGR-003 Ditolak 403 / Terkunci Gate TD-10 & TD-29"]

  D -->|"Klik Keluar di Topbar / MGR-009"| CF{"Dialog Konfirmasi Keluar?"}
  CF -->|"Batal / Escape"| D
  CF -->|"Ya, Keluar"| LO["EP-AUTH-008 DELETE /auth/sessions/current"]
  LO --> L
```

---

## M. Integrasi API

### M.1 Pemetaan Endpoint per Halaman

| Halaman | Endpoint API | Request (Path / Query / Body) | Response Ditampilkan | Filter & Periode | Validasi, Error Handling, & Hak Akses |
|---|---|---|---|---|---|
| `MGR-001` | `EP-AUTH-004`, `EP-AUTH-005` | `identity`, `password`, `clientType: "MANAGER_WEB"` / `refreshToken` | Token sesi & profil `manager` | Tidak ada | Tolak `admin`/`driver`/`customer` (`403 ROLE_CLIENT_MISMATCH`); lockout `429`. |
| `MGR-002` | `EP-MGR-001` | Query opsional `from`, `to` (ISO-8601 UTC) | `period` (`dataSource`), `transactions`, `financials` (`null` s.d. `TD-15`), `serviceBreakdown`, `driverActivity` | Rentang tanggal `from`–`to` | Validasi `from <= to` (`422 INVALID_DATE_RANGE`); hanya role `manager` (`403` untuk `admin`). |
| `MGR-003` | `EP-MGR-002` (`type=transactions`, `services`), `EP-MGR-001` | Path `type`; Query wajib `from`, `to`, `groupBy`, opsional `serviceCode`, `page`, `limit` | `period` + `rows[]` per `bucketDate` dan `serviceCode` + meta pagination | `from`, `to`, `groupBy` (`day`/`week`/`month`), `serviceCode` (`OJEK`/`MOBIL`) | Tolak `type` di luar allowlist (`422`); baca-saja `manager`. |
| `MGR-004` | `EP-MGR-001`, `EP-MGR-002` (`type=driver-performance`) | Path `type="driver-performance"`; Query `from`, `to`, `groupBy`, `serviceCode`, `page`, `limit` | `driverActivity` + agregat `rows[]` `driver-performance` | `from`, `to`, `groupBy`, `serviceCode` | Tanpa PII / KTP / GPS mentah; hanya `manager`. |
| `MGR-005` | *(Belum tersedia, Gated `TD-23`)* | Tidak ada request aktif | Banner keterangan menunggu keputusan `TD-23` | Nonaktif | Dilarang memanggil endpoint `/admin/users` (`403`). |
| `MGR-006` | `EP-MGR-002` (`type=revenue`, `commission`), `EP-MGR-001` | Path `type`; Query `from`, `to`, `groupBy`, `serviceCode`, `page`, `limit` | `grossTransactionValue`; `companyCommission` & `driverNetEarnings` bernilai `null` s.d. `TD-15` | `from`, `to`, `groupBy`, `serviceCode` | Tangani `422 COMMISSION_REPORT_GATED_TD_15` tanpa crash dan tanpa hitung lokal. |
| `MGR-007` | `EP-MGR-002`, *(Nonaktif: `EP-MGR-003`)* | Path `type`; Query `from`, `to`, `groupBy`, `serviceCode`, `page`, `limit` | Tabel penuh `rows[]` + meta pagination; `EP-MGR-003` selalu `403` sebelum `TD-10`/`TD-29` | Semua `type`, `from`, `to`, `groupBy`, `serviceCode` | Tombol Ekspor tetap nonaktif sebelum `PRD_S:D-15` (`TD-10`/`TD-29`) disetujui. |
| `MGR-008` | `EP-NTF-001`, `EP-NTF-002` | Query `isRead`, `page`, `limit`; Body `{ "isRead": true }` | Daftar notifikasi in-app `user_id` Manajer | `isRead`, `page`, `limit` | Hanya notifikasi milik sendiri (`403` jika ID milik akun lain). |
| `MGR-009` | `EP-AUTH-008` | Header `Authorization: Bearer` | `{ "loggedOut": true }` | Tidak ada | Cabut sesi di `user_sessions`; bersihkan sesi klien saat logout. |

### M.2 Usulan Perubahan API yang Teridentifikasi (`Proposed / TBD`)

Website Manajer tidak mengarang endpoint baru. Celah berikut dicatat untuk tinjauan revisi `API_SPECIFICATION.md`:
1. **Metrik Agregat Pelanggan & Order Aktif (`TD-23`):** `EP-MGR-001` saat ini belum menyediakan `totalCustomers`, `activeCustomersInPeriod`, dan `activeOrdersCount`, sementara `EP-MGR-002` belum memiliki `reportType = "customers"` (non-PII) untuk mendukung kebutuhan §F & §I (*Analisis Pelanggan*).
2. **Skema Kolom `driver-performance` (`EP-MGR-002`):** `API_SPECIFICATION.md` baru mencontohkan payload `rows[]` untuk `type = "transactions"`, sehingga field pasti untuk `type = "driver-performance"` (mis. `completedTrips`, `cancelledTrips`, tanpa ranking/PII) perlu dirinci setelah `TD-23` disetujui.
3. **Status Pembayaran `PAID` vs `PENDING` di `EP-MGR-001`/`002` (`TD-14`):** Untuk mendukung Laporan Pendapatan yang jujur terhadap pelunasan Tunai (`TD-14`), diperlukan pemisahan agregat nominal yang sudah `PAID` vs masih `PENDING`/`UNPAID` setelah `TD-14` disahkan.
4. **Endpoint Baca Kebijakan (`PRD1:FR-028`) & Profil Manajer (`GET /api/v1/manager/me`):** Jika Manajer perlu meninjau parameter tarif/komisi aktif secara *read-only* (`PRD1:FR-028`), diperlukan endpoint khusus baca kebijakan yang terpisah dari endpoint mutasi Admin.

---

## N. Keamanan dan Hak Akses

1. **Login Terpisah (`MANAGER_WEB`):** Autentikasi wajib melewati `EP-AUTH-004` dengan `clientType: "MANAGER_WEB"`. Akun Admin, Driver, dan Pelanggan ditolak (`403 ROLE_CLIENT_MISMATCH`). Tidak ada halaman registrasi publik maupun tautan pemulihan mandiri di luar SOP internal (`EP-AUTH-006` dibatasi untuk Pelanggan & Driver).
2. **Autentikasi, Sesi, dan Proteksi Token (`TD-09`):** Sesi web memakai cookie `HttpOnly; Secure; SameSite` dengan proteksi CSRF (atau penyimpanan aman di memori tanpa `localStorage` plaintext) serta mendukung rotasi refresh token (`EP-AUTH-005`) dan pencabutan sesi saat logout (`EP-AUTH-008`). Diusulkan MFA untuk akun Manajer (`TD-29`).
3. **Authorization Read-Only Default (`TD-10`, `TD-29`):** Seluruh UI Website Manajer dibangun tanpa aksi tulis/hapus operasional. Seluruh route `/api/v1/admin/*` ditolak di backend (`403`) sehingga pemisahan tugas Admin dan Manajer (`PRD1:BR-018`) ditegakkan di server, bukan sekadar menyembunyikan menu UI (`AC-I04`).
4. **Pembatasan Data dan Perlindungan Data Pribadi (`LP:NFR-06`):** Manajer hanya menerima data agregat statistik. `API_SPECIFICATION.md` dan Website Manajer melarang pengiriman atau tampilan nama individual Pelanggan/Driver pada laporan, nomor HP, email, KTP/SIM/STNK, `password_hash`, atau titik koordinat GPS mentah.
5. **Audit Aktivitas Ekspor (`AC-M08`, `LP:NFR-12`):** Apabila fitur ekspor `EP-MGR-003` kelak disetujui di `PRD_S:D-15` (`TD-10`/`TD-29`), setiap pengunduhan file laporan wajib dicatat ke `audit_logs` dan tetap bebas dari kolom PII sensitif.

---

## O. Batasan MVP

Website Manajer Fase 1 mematuhi batasan ruang lingkup berikut:
- **Fokus empat layanan resmi:** Grafik dan filter mendukung OJEK, MOBIL, FOOD, DELIVERY berdasarkan data tersedia; analisis penggunaan Promo ditampilkan hanya jika data redemption tersedia. Rilis/availability layanan dan metrik Promo mengikuti gate/TBD CR-001. Manajer tetap hanya-baca.
- **Pembayaran Tunai & Non-Aktifnya Non-Tunai (`TD-03`, `TD-34`):** Laporan transaksi hanya mencerminkan transaksi Tunai (`CASH`); tidak ada metrik payment gateway (Midtrans), dompet digital, atau saldo pengguna.
- **Tanpa Angka Pendapatan Final Sebelum `TD-11`, `TD-14`, dan `TD-15`:** Nilai komisi perusahaan dan pendapatan bersih Driver tetap `null` sampai `TD-15` disahkan; status selesai `COMPLETED` tidak dianggap pembayaran lunas `PAID` sebelum `TD-14` disahkan; nilai tarif bruto tidak boleh diklaim final sebelum `TD-11` disahkan.
- **Tanpa Hak Ubah Operasional & Tanpa Ekspor Default (`TD-10`, `TD-29`):** Tidak ada fitur edit tarif, promo, komisi, insentif, verifikasi Driver, atau mutasi akun/pesanan di Website Manajer, dan tombol ekspor laporan (`EP-MGR-003`) tetap nonaktif hingga disetujui resmi.
- **Promo dan metrik lain:** Promo resmi; penggunaan dapat dianalisis jika data redemption tersedia. Rating/ulasan mengikuti keputusan terpisah yang berlaku.

---

## P. Traceability Matrix

| Halaman | Metrik / Fitur | FR PRD (`PRD_S:` / Sumber) | Acceptance Criteria (`PRD_S`) | Endpoint API (`API_SPECIFICATION.md`) | Tabel Database (`DATABASE.md`) |
|---|---|---|---|---|---|
| `MGR-001` | Login Manajer (`MANAGER_WEB`) | `PRD_S:§6.4.D` (`LP:FR-05`, `PRD1:FR-025`) | `AC-M01`, `AC-I04` | `EP-AUTH-004`, `EP-AUTH-005` | `users`, `user_sessions` |
| `MGR-002` | Dashboard ringkasan KPI & sumber/periode | `PRD_S:FR-23`, `§6.4.A` (`PRD1:FR-025`) | `AC-M02`, `AC-M03`, `AC-M04`, `AC-M06`, `AC-M07` | `EP-MGR-001` | `orders`, `payments`, `driver_earnings`, `services`, `drivers` |
| `MGR-003` | Analisis operasional, tren & layanan Ojek/Mobil | `PRD_S:FR-23`, `§6.4.B` (`PRD1:FR-027`, `FR-029`) | `AC-M04`, `AC-M05`, `AC-M06`, `AC-M07` | `EP-MGR-002` (`transactions`, `services`), `EP-MGR-001` | `orders`, `payments`, `services` |
| `MGR-004` | Analisis aktivitas & performa agregat Driver | `PRD_S:FR-23`, `§6.4.B` (`PRD1:FR-027`) | `AC-M04`, `AC-M05`, `AC-M06`, `AC-I05` | `EP-MGR-001`, `EP-MGR-002` (`driver-performance`) | `drivers`, `orders`, `services` |
| `MGR-005` | Analisis agregat pelanggan *(Gated `TD-23`)* | `TBD` *(Celah `PRD_S:§6.4` vs kebutuhan analisis)* | `TBD TD-23` | *(Belum tersedia di `API_SPECIFICATION.md`)* | `users`, `orders` |
| `MGR-006` | Laporan pendapatan bruto, komisi & bersih *(Gated `TD-14`/`TD-15`)* | `PRD_S:FR-18`, `FR-23`, `§6.4.C` (`LP:FR-18`, `PRD1:FR-026`) | `AC-M03`, `AC-M04`, `AC-M06`, `AC-I03` | `EP-MGR-002` (`revenue`, `commission`), `EP-MGR-001` | `orders`, `payments`, `driver_earnings` |
| `MGR-007` | Laporan perusahaan terperinci & ekspor *(Gated `TD-10`/`TD-29`)* | `PRD_S:FR-23`, `§6.4.C–D`, `D-15` (`PRD1:FR-029`) | `AC-M04`, `AC-M05`, `AC-M06`, `AC-M07`, `AC-M08` | `EP-MGR-002`, *(Nonaktif `EP-MGR-003`)* | `orders`, `payments`, `driver_earnings`, `services`, `drivers`, `audit_logs` |
| `MGR-008` | Notifikasi in-app Manajer | `PRD_S:FR-24` (`LP:FR-24`) | `AC-I07` | `EP-NTF-001`, `EP-NTF-002` | `notifications` |
| `MGR-009` | Profil sesi & logout Manajer | `PRD_S:§6.4.D` (`LP:FR-05`) | `AC-M01` | `EP-AUTH-008` | `users`, `user_sessions` |

---

## Q. TBD dan Konflik

### Q.1 Konflik Antardokumen dan Celah Data/API

| No | Konflik / Celah Sumber | Dampak pada Website Manajer | Status |
|---|---|---|---|
| 1 | **Kewenangan Manajer (`Laporan Project` Bab IV vs `PRD_S:D-15` & Arahan Pemilik):** `Laporan Project` menyebut manajemen menentukan tarif, promo, komisi, dan insentif (`PRD1:FR-028`), sedangkan arahan pemilik & `PRD_S:§6.4` menetapkan Manajer **read-only secara default**. | Seluruh fitur ubah tarif/promo/komisi/insentif dikeluarkan dari UI Website Manajer dan ditandai `TBD` (`TD-10`, `TD-29`). | **Read-Only Default Confirmed; Hak Ubah `TBD`** |
| 2 | **Metrik Dashboard & Analisis Pelanggan (`EP-MGR-001`/`002` vs Kebutuhan §F & §I):** `EP-MGR-001` tidak mengembalikan `totalCustomers`, `totalDrivers` keseluruhan, `activeOrdersCount`, maupun status `cashPending`/`cashPaid`, dan `EP-MGR-002` tidak memiliki `type = "customers"`. | Dashboard tidak dapat menampilkan kartu total pelanggan & perjalanan aktif dari API Manajer, serta halaman `MGR-005` ditahan sebagai slot gated tanpa link aktif palsu (`R-24`). | **Celah API (`TBD TD-23`)** |
| 3 | **Struktur Kolom `driver-performance` (`EP-MGR-002`):** Tipe laporan `driver-performance` tercantum di path `EP-MGR-002`, namun payload `rows[]`-nya belum didefinisikan di `API_SPECIFICATION.md`. | `MGR-004` tidak dapat mengunci daftar kolom final maupun metrik penyelesaian per Driver sebelum definisi KPI disahkan. | **Celah API (`TBD TD-23`)** |
| 4 | **Ketergantungan Ganda pada `TD-11`, `TD-14`, dan `TD-15`:** `EP-MGR-001` mengembalikan `grossTransactionValue` sebelum `TD-11`, `TD-14`, dan `TD-15` selesai disahkan, dan belum memisahkan bruto pesanan berstatus pembayaran `PAID` vs `PENDING`. | `MGR-006` wajib menampilkan peringatan gate bahwa nilai bruto bukan pendapatan bersih final dan `COMPLETED` bukan berarti pembayaran Tunai sudah lunas (`PAID`). | **Release Gate `TD-14`, `TD-15` (`TBD`)** |
| 5 | **Definisi Zona Waktu, Periode Default, & Pembatalan (`TD-23`):** `API_SPECIFICATION.md` memakai UTC, sedangkan `PRD_S:D-14` belum mengunci zona waktu tampilan laporan (mis. WIB/`Asia/Jakarta`), periode default dashboard, dan rumus tingkat pembatalan. | UI menampilkan keterangan zona waktu sumber (`UTC`) dan menghindari rasio persentase pembatalan sampai rumus penyebutnya disahkan. | **TBD (`TD-23`)** |

### Q.2 Daftar Keputusan `TBD` yang Diperlukan Sebelum Finalisasi

| ID Keputusan | Bagian Terdampak | Keputusan yang Diperlukan | Dampak Jika Belum Disetujui | Rekomendasi Penyelesaian |
|---|---|---|---|---|
| **`TD-23` (`PRD_S:D-14`)** | `MGR-002`..`007` | Definisi rumus setiap KPI (termasuk tingkat pembatalan & penyelesaian), periode default dashboard, zona waktu agregasi (UTC vs WIB), perluasan metrik Pelanggan/Order aktif, serta struktur baris `driver-performance`. | Grafik dan kartu agregat tertentu tidak memiliki metrik/kolom final; Analisis Pelanggan tetap tertutup. | Tetapkan kamus KPI resmi pada `PRD_S:D-14`, lengkapi skema `EP-MGR-001`/`002`, dan tampilkan `dataSource` + `period` di setiap kartu/grafik. |
| **`TD-15` (`PRD_S:D-17`) [Release Gate]** | `MGR-002`, `MGR-006`, `MGR-007` | Formula komisi perusahaan, pendapatan bersih Driver, pembulatan, dan aturan pada pembatalan. | Seluruh nilai komisi dan pendapatan bersih tetap `null` (`PENDING_APPROVAL_TD_15`); laporan komisi terblokir. | Pertahankan tampilan `"Belum tersedia"` tanpa perhitungan asumsi di frontend sampai `TD-15` disahkan. |
| **`TD-14` (`PRD_S:D-18`) [Release Gate]** | `MGR-006`, `MGR-007` | Mekanisme konfirmasi pelunasan Tunai (`PAID`) dan pemisahan agregat terbayar vs belum terbayar pada laporan. | Laporan pendapatan tidak dapat membedakan transaksi Tunai yang sudah benar-benar lunas dari yang baru `COMPLETED`. | Pertahankan pemisahan status `COMPLETED` != `PAID` dan tambahkan pemecahan status pembayaran pada laporan setelah `TD-14` sah. |
| **`TD-10` dan `TD-29` (`PRD_S:D-15`)** | `MGR-007`, hak akses | Hak ekspor CSV laporan (`EP-MGR-003`), audit pengunduhan, serta apakah Manajer memiliki hak baca/ubah kebijakan (`PRD1:FR-028`). | Tombol Ekspor CSV terus nonaktif (`403`) dan tidak ada modul kebijakan di Website Manajer. | Pertahankan *read-only* default untuk Manajer dan aktifkan `EP-MGR-003` hanya melalui flag izin eksplisit + audit log. |
| **`TD-11` (`PRD_S:D-25`)** | `MGR-002`, `MGR-006` | Formula tarif Ojek & Mobil final pada `orders` dan `services`. | `grossTransactionValue` tidak merepresentasikan tarif produksi resmi bila sistem masih memakai data uji/stub. | Jangan masukkan data uji/stub ke lingkungan pelaporan produksi dan kunci label data uji secara jelas (`TECHNICAL_PLAN.md` §20.1). |
| **`TD-09` & `TD-35`** | `MGR-001`, `MGR-009`, tema web | Mekanisme sesi web (`HttpOnly`/CSRF), MFA Manajer, browser minimum (`TD-20`), dan logo/nama resmi `[AppName]`. | Sesi web memakai placeholder konfigurasi keamanan dan `[LOGO]` sebelum finalisasi Fase 0. | Terapkan cookie `HttpOnly; Secure; SameSite` + CSRF dan konsolidasikan token CSS bersama `FrontEnd/Admin`. |

---

## R. Checklist Validasi

### R.1 Checklist Validasi Spesifikasi Website Manajer

| No | Kriteria Validasi | Status | Hasil Pemeriksaan |
|---|---|---|---|
| 1 | Hak akses Manajer bersifat *read-only* secara default | **Lulus** | Tidak ada satu pun form atau tombol tambah, ubah, hapus, atau mutasi operasional di seluruh `MGR-001`..`009`. |
| 2 | Tidak ada fungsi atau endpoint Admin yang tercampur | **Lulus** | Bagian C & N memastikan Website Manajer hanya mengakses `/api/v1/manager/*`, `/auth/*`, dan `/notifications/*`. |
| 3 | Semua metrik yang ditampilkan memiliki definisi dan sumber data nyata | **Lulus** | Bagian F memetakan definisi, sumber tabel, periode, dan endpoint tiap metrik; metrik tanpa API ditandai belum tersedia (`TBD TD-23`). |
| 4 | Grafik sesuai dengan struktur data yang tersedia | **Lulus** | Line chart, donut chart, bar chart, dan tabel pada Bagian G & H terikat langsung pada field `EP-MGR-001` dan `EP-MGR-002`. |
| 5 | Seluruh endpoint sesuai `API_SPECIFICATION.md` tanpa endpoint karangan | **Lulus** | Hanya memakai `EP-AUTH-004`/`005`/`008`, `EP-NTF-001`/`002`, dan `EP-MGR-001`..`003`; celah dicatat pada §M.2. |
| 6 | Data sesuai `DATABASE.md` v0.1 | **Lulus** | Mengacu tepat pada `orders`, `payments`, `driver_earnings`, `services`, `drivers`, `users`, `user_sessions`, `notifications`, `audit_logs`. |
| 7 | Tidak ada rumus bisnis (komisi, pembatalan, tarif) yang dikarang | **Lulus** | Komisi & pendapatan bersih tetap `null`/terkunci (`TD-15`), `COMPLETED` != `PAID` (`TD-14`), dan tingkat pembatalan ditandai `TBD TD-23`. |
| 8 | Fitur sesuai CR-001 dan hak akses | Perlu validasi | Empat layanan resmi, Promo bersyarat pada data; Manajer tetap read-only. Fase dan aturan keuangan TBD. |
| 9 | Semua `TBD` tetap terjaga sebagai `TBD` tanpa diputuskan sepihak | **Lulus** | Seluruh keputusan `TD-10`, `TD-11`, `TD-14`, `TD-15`, `TD-23`, `TD-29` tercatat di Bagian Q sebagai belum final. |

### R.2 Antislop Delivery Gate (Mode `DURING`)

- **Hard Gate (`R-02`, `R-03`, `R-17`, `R-18`, `R-23`..`R-28`, `R-32`..`R-40`):**
  - `R-02`: 0 karakter em dash di seluruh isi `DESIGN_MANAGER.md`; copy berbahasa Indonesia lugas dan *sentence case*.
  - `R-03`: Responsif desktop (`>= 1280 px`, `1024–1279 px`), tablet (`768–1023 px` drawer + kontainer tabel gulir horizontal), dan `< 768 px`, tanpa overflow horizontal.
  - `R-17`, `R-18`, `R-23`, `R-36`, `R-38`: Tidak ada angka statistik palsu atau persentase delta `+X%` rekaan pada kartu dashboard; seluruh placeholder berlabel jelas.
  - `R-24`, `R-26`: Menu `Analisis Pelanggan` yang belum didukung API tidak dijadikan tautan mati di sidebar; tombol Ekspor CSV (`EP-MGR-003`) ditandai nonaktif sesuai gate `TD-10`/`TD-29`.
  - `R-25`: Seluruh teks dan seri grafik memenuhi rasio kontras WCAG AA (`>= 4,5:1` teks, `>= 3:1` segmen/komponen grafik).
  - `R-27`: Setiap halaman mendefinisikan Loading, Empty, Error, dan Offline state beserta penyebab dan langkah pemulihan.
  - `R-32`, `R-39`: Fokus keyboard, penutup `Escape`, tooltip aksesibel lewat fokus, dan tabel alternatif untuk setiap grafik terdokumentasi.
  - `R-35`: Karena keluaran tahap ini adalah dokumen spesifikasi desain (tanpa kode React per Ketentuan §6.1), verifikasi `npm run build` pada `FrontEnd/Manager` (`transportasi-manager`) dan *click-through* browser wajib dijalankan saat tahap implementasi React.
- **Purpose-Gate, Liveliness, & Quality Locks:**
  - Dial `ENERGY 1 / RHYTHM 2 / MOTION 1` dan alasan desain (`R-31`) dideklarasikan pada Bagian D.
  - Setiap grafik memiliki pertanyaan spesifik di judulnya, tanpa gradien dekoratif, emoji (`R-04`), glow berlebih (`R-13`), atau animasi loop (`R-19`).

## CR-001 ? Analisis Empat Layanan dan Promo (6 Desember 2026)

**Versi dokumen: 0.2.** Website Manajer tetap read-only. Manajer tidak membuat/mengubah Promo, tarif, merchant/menu, transaksi, atau order.

### Analisis layanan

Dashboard, tabel, filter dan laporan memisahkan OJEK, MOBIL, FOOD, DELIVERY. Ukuran hanya bersumber dari transaksi/status tersimpan dengan definisi KPI, periode dan zona waktu yang disahkan. Jika data belum tersedia, tampilkan ?Data belum tersedia?; nol hanya ditampilkan jika query memang menghasilkan nol.

### Analisis Promo

Laporan read-only dapat menampilkan redemption sah, transaksi terkait, diskon, status redemption, periode, dan layanan sasaran bila field tersedia serta definisinya disahkan. Jangan menghitung efektivitas atau revenue uplift tanpa definisi dan sumber yang disetujui. Atribusi Promo memakai ledger redemption tervalidasi; jangan tampilkan PII mentah.

### Sumber data dan kontrol

API agregat membaca orders, services, payments, promo_redemptions dan data audit yang diperlukan. Response tidak memuat PII, kontak, alamat rinci, koordinat individu, atau kredensial. Filter tanggal/layanan memakai allowlist. Ekspor mengikuti keputusan hak ekspor yang sudah ada.

### Acceptance

- AC-M09: laporan transaksi memfilter empat layanan dan tidak membuat angka jika sumber belum tersedia.
- AC-M10: laporan Promo bersumber dari redemption; jika sumber belum tersedia, halaman menyatakan data belum tersedia.
- Seluruh endpoint/UI Manajer read-only.
- Formula komisi, KPI, kuota dan aturan Promo tetap TBD.

## Riwayat Revisi

| Versi | Tanggal | Perubahan |
|---|---|---|
| 0.2 | 6 Desember 2026 | Menambahkan analisis empat layanan dan penggunaan Promo bersyarat pada data; akses Manajer tetap read-only. |

