# DESIGN_ADMIN.md : Pedoman Desain UI/UX Website Admin (Sistem Transportasi Online)

**Pembacaan Desain (Design Read):** Aplikasi web operasional desktop (React Web) untuk pengelola sistem harian (Admin), berstruktur tabel padat dan panel inspeksi dua kolom yang mewarisi identitas visual `DESIGN_PELANGGAN.md` dalam nada tenang dan presisi tinggi, dengan setelan dial **ENERGY 1 / RHYTHM 2 / MOTION 1**.

---

## A. Informasi Dokumen

| Atribut | Keterangan |
|---|---|
| **Nama Proyek** | Sistem Transportasi Online |
| **Nama Dokumen** | `DESIGN_ADMIN.md` |
| **Versi** | 0.2 (CR-001) |
| **Tanggal Revisi** | 6 Desember 2026 |
| **Status Dokumen** | **Draft untuk Ditinjau** *(belum final, belum diuji prototipe/kode React, dan belum siap implementasi produksi sebelum matriks kewenangan `TD-29` dan keputusan `TBD` disetujui)* |
| **Tujuan** | Menetapkan pedoman UI/UX, arsitektur informasi, tata letak responsif desktop/tablet, komponen React, pemetaan API, serta batas hak akses Website Admin secara konsisten terhadap seluruh dokumen proyek tanpa mengarang fitur atau kewenangan di luar sumber. |
| **Platform Target** | React Web (`FrontEnd/Admin`, React `^19.3.1`, Vite `^8.3.6`) |

### Dokumen Referensi dan Hierarki Prioritas

1. **`documentation/TECHNICAL_PLAN.md` (v0.8, 4 Desember 2026)** : acuan utama arsitektur sistem, pemisahan modul `/api/v1/admin/*` vs `/api/v1/manager/*`, matriks permission awal (§9.1), aturan *default-deny* (`TD-29`), dan register keputusan (`TD-01`..`TD-37`).
2. **`documentation/PRD_SistemTransportasiOnline.md` (v1.1.4, 3 Desember 2026, namespace `PRD_S:`)** : baseline acceptance produk (`TD-31`), ruang lingkup Website Admin (§6.3), Acceptance Criteria (`AC-A01`..`AC-A11`, `AC-I01`..`AC-I07`), dan register keputusan (`PRD_S:D-01`..`D-25`).
3. **`documentation/API_SPECIFICATION.md` (v0.1, 4 Desember 2026)** : acuan kontrak endpoint REST/JSON (`/api/v1/admin/*`, `/api/v1/auth/*`, `/api/v1/orders/*`, `/api/v1/notifications`), validasi, kode error, dan gate aktivasi endpoint.
4. **`documentation/DATABASE.md` (v0.1, 4 Desember 2026)** : acuan struktur 19 tabel MySQL, relasi, penyimpanan dokumen privat (`driver_documents.file_storage_key`), dan tabel jejak audit (`audit_logs`).
5. **`documentation/DESIGN_PELANGGAN.md` (v3.3.0, `DP:`)** dan **`documentation/DESIGN_DRIVER.md` (v0.2)** : acuan konsistensi identitas visual bersama (palet warna, tipografi Rubik, spacing, radius, kontras WCAG AA §18) serta arahan Lampiran E untuk `DESIGN_ADMIN.md`.
6. **`documentation/Laporan Project.docx` (12 November 2026, `LP:`)** dan **`PRD.md` (v1.0, `PRD1:`)** : referensi sumber kebutuhan (`LP:FR-04`, `LP:FR-05`, `LP:FR-20`..`FR-23`, `LP:NFR-12`) dan crosswalk sekunder.

---

## B. Gambaran Website Admin

### B.1 Tujuan Website Admin
Website Admin merupakan antarmuka web operasional terpisah bagi pengelola harian sistem untuk memeriksa dan memutus verifikasi pendaftaran Driver beserta dokumen privatnya, memantau daftar pengguna, pesanan, dan status pembayaran Tunai secara real-time, mengelola katalog empat layanan resmi, kebutuhan operasi Makanan/Kirim yang disahkan, Promo, dan tarif setelah disahkan, menindaklanjuti keluhan sesuai cakupan yang disetujui, dan memantau laporan operasional harian.

### B.2 Pengguna Utama
Pengelola Operasional (**Admin**) yang memiliki akun ber-role `admin` hasil *provisioning* internal (`clientType: "ADMIN_WEB"`). Website Admin tidak menyediakan pendaftaran publik dan tidak dapat diakses oleh role `customer`, `driver`, maupun `manager`.

### B.3 Ruang Lingkup Operasional MVP
- **Autentikasi & Sesi Admin:** Masuk ke `ADMIN_WEB` (`EP-AUTH-004`), rotasi sesi/refresh (`EP-AUTH-005`), daftar notifikasi in-app (`EP-NTF-001`, `002`), dan keluar akun (`EP-AUTH-008`).
- **Dashboard & Laporan Operasional:** Ringkasan metrik operasional langsung (`EP-ADM-001`) serta rekap operasional periodik untuk `orders`, `verifications`, `complaints`, dan `services` (`EP-ADM-004` gated `TD-29`).
- **Verifikasi Mitra Driver:** Antrean pendaftaran Driver (`EP-ADM-008`), peninjauan berkas privat `KTP`/`SIM`/`STNK` dengan pencatatan audit (`EP-ADM-009`), serta keputusan `APPROVED`/`REJECTED` per Driver, dokumen, dan kendaraan (`EP-ADM-010`).
- **Manajemen Pengguna & Driver:** Daftar & filter akun Pelanggan/Driver (`EP-ADM-005`, `EP-ADM-007`) serta perubahan status akun (`ACTIVE`/`SUSPENDED`/`BLOCKED`) secara terbatas dengan alasan wajib (`EP-ADM-006` gated `TD-29` & `PRD_S:D-16`).
- **Pemantauan Pesanan, Perjalanan & Pembayaran:** Daftar pesanan & filter status/layanan (`EP-ADM-002`), detail pesanan & linimasa (`EP-HST-002`), pelacakan posisi order aktif (`EP-LOC-002` gated `TD-29`), serta daftar catatan pembayaran Tunai baca-saja (`EP-ADM-003`, `EP-PAY-001`).
- **Layanan, Tarif & Keluhan (Gated):** Pengelolaan status layanan Ojek/Mobil (`EP-ADM-011` gated `TD-29`), parameter tarif (`EP-ADM-012` gated `TD-11` & `TD-29`), serta antrean & tindak lanjut keluhan (`EP-SUP-003`, `EP-SUP-004` gated `TD-21` & `TD-29`).

### B.4 Batasan dan Tanggung Jawab Admin
- **Prinsip Default-Deny (`TD-29`):** Keberadaan menu di Website Admin tidak berarti seluruh Admin otomatis memiliki hak mutasi. Akses baca maupun ubah pada setiap modul dikontrol oleh permission granular (`admin.<modul>.<aksi>`) sesuai keputusan `PRD_S:D-16`.
- **Tidak Mengubah Transaksi Finansial Secara Sepihak:** Admin tidak memiliki tombol untuk menandai pembayaran Tunai menjadi `PAID` (`TD-14`), tidak dapat mengubah nominal order atau tarif pada transaksi yang sudah terjadi (`orders`), dan tidak dapat menghapus data transaksi historis.
- **Keterlacakan Mutasi:** Setiap akses berkas dokumen sensitif (`EP-ADM-009`) dan setiap mutasi operasional (`EP-ADM-006`, `010`, `011`, `012`, `EP-SUP-004`) wajib menghasilkan catatan *append-only* di `audit_logs`.

---

## C. Perbedaan Admin dan Manajer

Sesuai `TECHNICAL_PLAN.md` §2, `PRD_S` §5.3–5.4 & §6.3–6.4, dan `DESIGN_PELANGGAN.md` §0.5 & Lampiran E, **Admin dan Manajer merupakan dua aplikasi React terpisah (`FrontEnd/Admin` dan `FrontEnd/Manager`) dengan batas kewenangan yang tegas**.

| Aspek Pembanding | Website Admin (`FrontEnd/Admin`) | Website Manajer (`FrontEnd/Manager`) |
|---|---|---|
| **Fokus Utama** | Pengelolaan operasional harian, verifikasi mitra, pemantauan transaksi berjalan, dan tindak lanjut kendala. | Pemantauan kinerja bisnis, analisis tren transaksi/layanan, dan pengambilan keputusan manajerial. |
| **Namespace Endpoint** | `/api/v1/admin/*`, `/api/v1/orders/*` (baca berizin), `/api/v1/notifications/*`. **Ditolak (`403`)** pada `/api/v1/manager/*`. | `/api/v1/manager/*` (`EP-MGR-001`..`003`). **Ditolak (`403`)** pada seluruh endpoint `/api/v1/admin/*`. |
| **Hak Akses Default** | Berbasis permission granular (`TD-29` / `PRD_S:D-16`); dapat melakukan mutasi operasional **hanya** pada modul yang diizinkan dan diaudit. | **Read-only secara default** (`PRD_S:§6.4.D`, `TD-10`); hak ubah kebijakan dan ekspor tetap `TBD`. |
| **Verifikasi Dokumen & Akun** | Memeriksa antrean pendaftaran Driver, melihat dokumen privat (`EP-ADM-009`), memutus `APPROVED`/`REJECTED` (`EP-ADM-010`), dan mengubah status akun (`EP-ADM-006`). | **Dilarang keras** memverifikasi Driver, melihat berkas KTP/SIM mentah, atau mengubah status akun. |
| **Pemantauan Pesanan & Keluhan** | Melihat daftar order/pembayaran individual (`EP-ADM-002`, `003`), detail order (`EP-HST-002`), tracking order aktif (`EP-LOC-002`), dan memproses keluhan (`EP-SUP-003`, `004`). | **Tidak mengakses** detail PII order mentah, koordinat individu, maupun antrean keluhan mentah; hanya melihat data agregat. |
| **Laporan & Data Keuangan** | Hanya melihat laporan operasional (`orders`, `verifications`, `complaints`, `services` pada `EP-ADM-004`). Tidak menampilkan dashboard KPI strategis/komisi perusahaan. | Menampilkan KPI agregat (`grossTransactionValue`, perbandingan layanan Ojek/Mobil, tren `day/week/month`, serta komisi/pendapatan bersih setelah `TD-15` disahkan) dan opsi ekspor (`TD-10`/`TD-23`). |

---

## D. Design System

Website Admin mengonsumsi token identitas yang sama dari `DESIGN_PELANGGAN.md` (Lampiran A) yang diekspor ke CSS Custom Properties (`--color-*`, `--space-*`, `--radius-*`, `--shadow-*`) pada paket tema React, lalu menyesuaikan ukuran kontrol dan tata letak untuk layar desktop dan tablet (`DP` Lampiran E).

### D.1 Deklarasi Dials dan Alasan Desain (`R-31` dan Part 3)
- **ENERGY 1 (Calm and Operational Precision):** Permukaan kerja didominasi putih `#FFFFFF` dan latar kanvas abu sangat muda `#F8F9FA` agar mata operator tetap nyaman membaca tabel data panjang dan memeriksa foto KTP/SIM berjam-jam. Warna `brand` `#00AA13` dipakai hanya sebagai penanda identitas di logo/sidebar aktif, sedangkan `primary` `#008A10` hanya dipakai pada tombol aksi utama dan ring fokus.
- **RHYTHM 2 (Structured Operational Variety):** Setiap halaman disusun berdasarkan keputusan kerja operator, bukan satu pola kartu seragam: Dashboard memadukan baris metrik operasional + antrean verifikasi/keluhan yang butuh tindakan segera; daftar data memakai toolbar filter + tabel penuh; inspeksi verifikasi Driver memakai tata letak dua panel (pratinjau dokumen di kiri, panel keputusan & alasan di kanan).
- **MOTION 1 (Functional Only):** Hanya memakai transisi hover/focus (`100 ms`) dan bukaan modal/drawer (`200 ms`), menghormati `@media (prefers-reduced-motion: reduce)`, tanpa animasi berulang atau efek melayang dekoratif (`R-19`).

### D.2 Warna (Mewarisi `DESIGN_PELANGGAN.md` §4 & §18.1)

Seluruh pasangan teks dan komponen interaktif wajib memenuhi kontras WCAG AA (`>= 4,5:1` teks normal, `>= 3:1` teks besar >= 18px Bold / 24px Regular serta batas komponen non-teks).

| Token CSS (`Proposed Web`) | HEX | Peran pada Website Admin | Kontras Terhitung | Alasan Penggunaan (`R-31`) |
|---|---|---|---|---|
| `--color-brand` | `#00AA13` | Indikator kiri tab sidebar aktif (`3 px`), ikon identitas merek (`>= 24 px`) | 3,11:1 vs putih (grafis saja) | Menjaga identitas visual lintas 4 aplikasi tanpa dipakai untuk teks kecil. |
| `--color-primary` | `#008A10` | Tombol CTA utama (*Simpan*, *Setujui*, *Terapkan*), tautan aksi tabel, ring fokus `2 px` | **4,52:1** vs putih (Lulus AA) | Memenuhi standar kontras teks putih di atas tombol pada berbagai monitor desktop. |
| `--color-primary-pressed` | `#007D0E` | State hover/active tombol CTA utama | **5,33:1** vs putih | Memberi umpan balik klik/hover yang tegas bagi pengguna mouse dan keyboard. |
| `--color-primary-container` | `#E3F7E5` | Latar menu sidebar aktif, badge `APPROVED`/`ACTIVE`/`COMPLETED`/`ONLINE` | **14,68:1** (`text-primary` di atasnya) | Menandai item aktif/sukses secara lembut; teks di atasnya wajib `--color-text-primary`. |
| `--color-background` | `#F8F9FA` *(Web Canvas)* | Latar kanvas utama di belakang kartu/tabel putih *(ekstensi ringan dari `skeleton-highlight` `#F8F9FA` agar kartu `#FFFFFF` terbaca tegas)* | Dasar | Mengurangi silau layar desktop lebar sekaligus mempertegas batas panel kerja putih. |
| `--color-surface` | `#FFFFFF` | Sidebar, Topbar, kartu metrik, kontainer tabel, modal, dropdown | Dasar | Menjamin kontras maksimal bagi data numerik, alamat, dan pratinjau dokumen. |
| `--color-surface-variant` | `#F3F4F6` | Header tabel (`thead`), hover baris tabel, badge `OFFLINE`/`CANCELLED`, input disabled | **5,26:1** (`text-secondary` di atasnya) | Memisahkan kepala tabel dan baris netral tanpa garis tebal. |
| `--color-text-primary` | `#1F1F1F` | Judul halaman (`h1`), isi sel tabel, nominal, label navigasi aktif | **16,48:1** vs putih | Keterbacaan optimal untuk pemindaian tabel padat. |
| `--color-text-secondary` | `#5F6672` | Sub-judul, label kolom/filter, label sidebar nonaktif, metadata waktu | **5,78:1** vs putih | Menjaga hierarki informasi sekunder tetap lulus WCAG AA. |
| `--color-text-disabled` | `#9CA3AF` | Teks dan ikon kontrol nonaktif / fitur gated | 2,54:1 (dikecualikan disabled) | Menandai kontrol yang terkunci karena permission atau status `TBD`. |
| `--color-outline` / `--color-outline-subtle` | `#8A9099` / `#E5E7EB` | Border input/select (`3,22:1` non-teks) / border kartu, tabel, sidebar, dan modal (`1 px`) | `outline >= 3:1` | Memisahkan kolom tabel dan batas input secara jelas. |
| `--color-divider` | `#ECECEC` | Garis pemisah horizontal antar baris tabel | Dekoratif | Menjaga keterbacaan baris data lebar tanpa kebisingan visual. |
| `--color-info` / `--color-info-container` | `#0A7EA4` / `#DDF2F8` | Badge `DRIVER_EN_ROUTE`/`IN_TRIP`/`IN_PROGRESS`, banner informasi sistem | **4,63:1** (putih di atas `#0A7EA4`) | Memisahkan status proses berjalan dari warna sukses hijau dan peringatan kuning. |
| `--color-warning` / `--color-warning-container` | `#8A5A00` / `#FFF4D6` | Badge `PENDING`/`UNDER_REVIEW`/`OPEN`, banner peringatan fitur gated `TBD` | **5,41:1** (`#8A5A00` di atas `#FFF4D6`) | Menarik perhatian pada antrean menunggu tindakan Admin tanpa kesan error fatal. |
| `--color-error` / `--color-error-container` / `--color-on-error-container` | `#D32F2F` / `#FDE3E6` / `#B3261E` | Tombol *Tolak Verifikasi* / *Blokir Akun*, validasi error form, badge `REJECTED`/`SUSPENDED`/`BLOCKED` | **4,98:1** (putih di atas `#D32F2F`); **5,39:1** (`#B3261E` di atas `#FDE3E6`) | Membedakan tindakan berisiko tinggi dan kesalahan input secara konsisten. |
| `--color-inverse-surface` / `--color-inverse-on-surface` | `#1F1F1F` / `#FFFFFF` | Toast notification netral & tooltip keyboard | **16,48:1** | Memastikan umpan balik singkat terbaca jelas di atas permukaan mana pun. |

### D.3 Typography (`DESIGN_PELANGGAN.md` §5, Adaptasi Web)
- **Font Keluarga:** `'Rubik', 'Inter', system-ui, -apple-system, sans-serif` (dibundel lokal di aset aplikasi web agar tidak bergantung jaringan saat runtime). Angka tabel, ID pesanan, nominal Rupiah, dan timestamp memakai `font-variant-numeric: tabular-nums` agar kolom angka sejajar vertikal.
- **Skala Tipografi Web (`rem` / `px`):**

| Peran Web | Ukuran (`px`) | Weight | Line Height | Penggunaan |
|---|---|---|---|---|
| `h1` (Judul Halaman) | `24 px` | 700 | `32 px` | Satu `<h1>` per halaman pada header konten utama (*Dashboard Operasional*, *Antrean Verifikasi Driver*). |
| `h2` (Judul Seksi / Modal) | `18 px` | 600 | `24 px` | Judul panel detail, judul dialog konfirmasi, judul grup dashboard. |
| `h3` (Judul Kartu / Sub-seksi) | `16 px` | 600 | `22 px` | Header kartu info Pelanggan/Driver, nama seksi form. |
| `body` (Isi & Sel Tabel) | `14 px` | 400 / 500 | `20 px` | Seluruh isi sel tabel, teks input, label sidebar, teks dialog. |
| `caption` / `helper` | `12 px` | 400 / 500 | `16 px` | Label grup sidebar, helper input, metadata pagination, label badge status *(ukuran minimum teks fungsional web: 12 px)*. |

### D.4 Spacing dan Layout Desktop & Tablet (`DP` Lampiran E, `R-03`)
- **Spacing (Basis 4 px):** `4 px` (`xs`), `8 px` (`sm`), `12 px` (`md`), `16 px` (`lg`), `24 px` (`xl`), `32 px` (`xxl`).
- **Grid 12 Kolom dan Breakpoint Konten:**
  - **Desktop Lebar (`>= 1280 px`):** Sidebar kiri tetap (`240 px`, dapat diciutkan menjadi `72 px` ikon-saja), Topbar `64 px`, area konten memakai grid 12 kolom dengan gutter `24 px`, padding `24 px`, dan `max-width: 1440 px`.
  - **Desktop Kecil / Tablet Lanskap (`1024–1279 px`):** Sidebar default `220 px` atau diciutkan `72 px`, grid 12 kolom dengan gutter `16 px`, padding `20 px`. Kartu KPI 4 kolom tetap rapi tanpa memotong label.
  - **Tablet Potret (`768–1023 px`):** Sidebar otomatis berubah menjadi *overlay drawer* tersembunyi dengan tombol trigger hamburger berlabel (`aria-expanded`) di Topbar; grid 12 kolom mereflow menjadi 2 kolom untuk kartu metrik dan 1 kolom bertumpuk untuk panel detail; tabel berada di dalam kontainer gulir horizontal terkontrol (`overflow-x: auto`) agar halaman utama tidak pernah meluap horizontal.
  - **Layar Sempit (`< 768 px`, fallback darurat):** Konten menumpuk 1 kolom penuh dengan target sentuh minimum `44 x 44 px` dan drawer navigasi penuh.

### D.5 Sidebar dan Topbar
- **Sidebar (`<nav aria-label="Navigasi Admin">`):**
  - Lebar `240 px` (atau `72 px` saat mode ikon-saja dengan tooltip & `aria-label` pada setiap tautan).
  - Mengelompokkan menu dengan label grup tenang (`12 px`, `text-secondary`): **Operasional**, **Mitra & Pengguna**, **Transaksi & Layanan**, serta **Sistem**.
  - Item aktif ditandai kombinasi warna latar `--color-primary-container`, teks `--color-text-primary` (SemiBold 600), dan bilah indikator kiri `3 px` `--color-brand` (bertahan saat sidebar diciutkan ke mode ikon).
  - Tombol collapse di bagian bawah/atas sidebar memakai `<button aria-expanded="..." aria-label="Ciutkan navigasi">`.
  - Pada breakpoint `< 1024 px`, sidebar tampil sebagai modal drawer di atas scrim 40%, dapat ditutup dengan tombol `Escape`, dan mengembalikan fokus ke tombol pemicu saat ditutup (`R-32`, `antislop-ui`).
- **Topbar (`<header>`):**
  - Tinggi tetap `64 px`, latar `--color-surface`, border bawah `1 px solid --color-outline-subtle`.
  - Kiri: tombol trigger drawer (pada `< 1024 px`) + breadcrumb rute aktif.
  - Kanan: tombol lonceng **Notifikasi** (badge angka `error`, `aria-label="Notifikasi, X belum dibaca"`, membuka popover/halaman notifikasi `EP-NTF-001`), serta menu akun Admin (`AppAvatar` inisial + nama & role `Admin` -> tautan ke **Profil & Sesi** dan tombol **Keluar**).

### D.6 Komponen Antarmuka Web
- **Button:**
  - *Primary:* latar `--color-primary`, teks `#FFFFFF`, radius `8 px` (`radius-sm` web), tinggi min. `40 px` (`44 px` pada tablet/layar sentuh), padding horizontal `16 px`, `cursor: pointer`.
  - *Secondary (Outlined):* latar `#FFFFFF`, border `1 px solid --color-outline` (atau `--color-primary` untuk aksi fokus), teks `--color-text-primary`, tinggi min. `40 px`.
  - *Destructive / Danger:* latar `--color-error` (atau outlined border `--color-error` + teks `--color-error`), wajib memicu Modal Konfirmasi sebelum eksekusi.
  - *Disabled:* latar `--color-surface-variant`, teks `--color-text-disabled`, `cursor: not-allowed`, tetap menjelaskan alasan bila terkunci gate `TD-*`.
- **Input, Select & Dropdown:** Tinggi min. `40 px` (area klik min. `44 px` untuk checkbox/radio), radius `8 px`, border `1 px solid --color-outline`, label `<label for>` selalu terlihat di atas input (`R-39`), fokus ring `2 px solid --color-primary` dengan offset `2 px`, error border `2 px solid --color-error` + ikon + pesan teks di bawah field. Dropdown dapat dioperasikan penuh dengan keyboard (`ArrowUp/Down`, `Enter`, `Escape`).
- **Card:** Latar `--color-surface`, radius `12 px`, border `1 px solid --color-outline-subtle`, padding `20 px` (`16 px` pada tablet), tanpa bayangan melayang berlebih (`elevation-0` atau `elevation-1` halus pada popover). Kartu metrik dashboard hanya menampilkan angka aktual dari API (`R-17`).
- **Table (`<table>` Semantik):**
  - Header `<thead>` berlatar `--color-surface-variant`, teks `12 px` SemiBold `--color-text-secondary`, border bawah `1 px solid --color-outline-subtle`.
  - Baris `<tr>` tinggi min. `48 px` dengan hover `--color-background` dan border bawah `1 px solid --color-divider`.
  - Kolom penentu keputusan (ID, Nama/Target, Status) diletakkan di awal; kolom angka/nominal rata kanan (`tabular-nums`); kolom **Aksi** di kanan hanya berisi aksi nyata yang dimiliki Admin sesuai permission (`R-26`).
  - Dibungkus kontainer `overflow-x: auto` dengan indikator gulir agar tabel tidak merusak tata letak pada layar tablet.
- **Modal & Drawer Detail:** Latar `--color-surface`, radius `12 px`, padding `24 px`, di atas `scrim` 40%. Wajib *focus trap* saat terbuka, tombol tutup (`X`) ber-`aria-label`, dapat ditutup dengan `Escape`, dan fokus kembali ke elemen pemicu saat ditutup (`R-32`). Aksi destruktif selalu menempatkan fokus awal pada tombol *"Batal"* / *"Kembali"*.
- **Badge Status:** Pill `radius-pill`, tinggi `24 px`, padding `0 10 px`, teks `12 px` Medium. Wajib disertai ikon atau label teks eksplisit (tidak pernah mengandalkan warna saja, `C-4`):
  - `APPROVED` / `ACTIVE` / `COMPLETED` / `ONLINE`: `--color-primary-container` + teks `--color-text-primary` + ikon centang/titik aktif.
  - `PENDING` / `UNDER_REVIEW` / `OPEN`: `--color-warning-container` + teks `--color-warning`.
  - `DRIVER_EN_ROUTE` / `IN_TRIP` / `IN_PROGRESS`: `--color-info-container` + teks `--color-text-primary`.
  - `REJECTED` / `SUSPENDED` / `BLOCKED`: `--color-error-container` + teks `--color-on-error-container`.
  - `OFFLINE` / `CANCELLED` / `NO_DRIVER` / `CLOSED`: `--color-surface-variant` + teks `--color-text-secondary`.
- **Pagination, Search, & Filter:**
  - *Search:* Input berlabel/ber-aria-label jelas dengan ikon search `16 px` dan tombol hapus pencarian (`X`), menerapkan *debounce* `300-400 ms` atau submit `Enter` agar tidak membebani API.
  - *Filter:* Baris dropdown/select ringkas di atas tabel (status, role, layanan `Ojek`/`Mobil`, rentang tanggal `from`/`to`) + tombol *"Reset Filter"* saat filter aktif.
  - *Pagination:* Footer tabel berisi keterangan rentang (`"Menampilkan 1–20 dari X data"`), pemilih `limit` (`20`, `50`, `100`), dan tombol navigasi halaman (`Sebelumnya`, nomor halaman, `Berikutnya`) ber-`aria-label`.
- **Toast Notification:** Muncul di sudut kanan atas/bawah di luar area tombol aksi, durasi `4-5 detik` dengan tombol tutup manual, berperan `role="status"` / `aria-live="polite"`, memakai warna `--color-inverse-surface` (atau `--color-error` untuk kegagalan aksi).

### D.7 Loading, Empty, Error, dan Offline State (`R-27`, `C-4`)
- **Loading State:** Baris tabel memakai skeleton shimmer 5–8 baris meniru struktur kolom; tombol submit mutasi menampilkan spinner `16 px` dan terkunci (`disabled`) selama request berjalan.
- **Empty State:** Menampilkan ikon kontekstual `32 px`, judul singkat yang menjelaskan penyebab (*"Belum ada antrean verifikasi Driver"* atau *"Tidak ada pesanan yang cocok dengan filter"*), dan satu aksi pemulihan yang nyata (*"Reset Filter"* atau *"Muat Ulang"*).
- **Error State:** Menampilkan banner/kartu `error-container` dengan pesan Bahasa Indonesia terklasifikasi dari API (`error.message` + `requestId` untuk pelacakan dukungan teknis) dan tombol *"Coba lagi"*. Jika kesalahan adalah `403 Forbidden`, tampilkan pesan hak akses (*"Anda tidak memiliki izin untuk mengakses modul ini."*).
- **Offline State:** Jika koneksi terputus (`navigator.onLine === false` atau network error), tampilkan strip `warning-container` di bawah Topbar (*"Koneksi ke server terputus. Tindakan perubahan data dinonaktifkan sementara."*) dan nonaktifkan tombol mutasi agar Admin tidak mengira perubahan berhasil tersimpan.

---

## E. Struktur Navigasi

### E.1 Evaluasi 14 Modul Kandidat terhadap PRD dan `API_SPECIFICATION.md`

Sesuai `R-24`, menu memerlukan halaman dan kontrak endpoint yang ditinjau. Empat layanan dan Promo termasuk ruang lingkup CR-001; implementasi mutasi tetap memerlukan permission, kontrak API, serta aturan bisnis yang disetujui:

| No | Modul Kandidat | Status di Website Admin MVP | Keputusan Menu Sidebar & Penjelasan |
|---|---|---|---|
| 1 | **Dashboard Admin** | **Aktif** (`EP-ADM-001`, `EP-ADM-004`) | Masuk menu **Dashboard** (+ sub-halaman/tab **Laporan Operasional** untuk `EP-ADM-004`). |
| 2 | **Manajemen Pelanggan** | **Aktif** (`EP-ADM-005`, `EP-ADM-006`) | Masuk menu **Pelanggan** (daftar, filter, ubah status `ACTIVE`/`SUSPENDED`/`BLOCKED` dengan `reason`). |
| 3 | **Manajemen Driver** | **Aktif** (`EP-ADM-007`..`010`, `EP-ADM-006`) | Masuk menu **Driver** (Daftar Driver `EP-ADM-007`) dan menu prioritas **Verifikasi Driver** (`EP-ADM-008`..`010`). |
| 4 | **Manajemen Kendaraan** | **Terintegrasi di Verifikasi Driver** | **Tidak dibuat menu sidebar terpisah** karena `API_SPECIFICATION.md` belum menyediakan `GET /admin/vehicles`; data kendaraan dikelola di dalam Detail & Verifikasi Driver (`EP-ADM-008`, `010`). |
| 5 | **Manajemen Pemesanan** | **Aktif (Baca-Saja)** (`EP-ADM-002`, `EP-HST-002`) | Masuk menu **Pesanan** (daftar seluruh order, filter status/layanan/tanggal, dan detail order). |
| 6 | **Manajemen Perjalanan** | **Terintegrasi di Pesanan + Tracking** (`EP-ADM-002`, `EP-LOC-002`) | Tidak dibuat menu terpisah penuh karena entitas perjalanan adalah status aktif (`DRIVER_EN_ROUTE`, `IN_TRIP`) pada `orders`; disediakan tab/filter **"Perjalanan Berlangsung"** di menu Pesanan beserta panel pelacakan `EP-LOC-002` (gated `TD-29`). |
| 7 | **Pemantauan Driver** | **Parsial / Terbatas Per Order** | Status `ONLINE`/`OFFLINE` terlihat di daftar Driver (`EP-ADM-007`) dan posisi order aktif di `EP-LOC-002`; peta armada seluruh Driver serentak **tidak tersedia** di API (dicatat sebagai usulan). |
| 8 | **Manajemen Tarif & Layanan** | **Gated (`TD-11`, `TD-29`)** (`EP-ADM-011`, `012`) | Masuk menu **Layanan & Tarif** dengan kontrol tarif dikunci hingga `TD-11` disahkan; mencatat celah ketiadaan `GET /admin/services` (lihat §I.2). |
| 9 | **Manajemen Pembatalan** | **Terintegrasi di Pesanan** | **Tidak dibuat menu terpisah** karena aturan pembatalan `PRD_S:D-09` (`TD-13`) masih `TBD` dan tidak ada endpoint khusus manajemen aturan/mutasi pembatalan Admin; order batal dipantau lewat filter `CANCELLED` di menu Pesanan. |
| 10 | **Pengelolaan Pembayaran** | **Aktif Baca-Saja** (`EP-ADM-003`, `EP-PAY-001`) | Masuk menu **Pembayaran** (hanya pemantauan status Tunai; tombol *mark-paid* dilarang sebelum `TD-14`). |
| 11 | **Pengaduan dan Bantuan** | **Gated (`TD-21`, `TD-29`)** (`EP-SUP-003`, `004`) | Masuk menu **Keluhan** (aktif bila `TD-21` & `TD-29` menyetujui); konfigurasi nomor Bantuan/darurat belum memiliki endpoint `PATCH` Admin (`TD-22`, dicatat di §I.2). |
| 12 | **Notifikasi** | **Aktif** (`EP-NTF-001`, `002`) | Diakses dari ikon lonceng Topbar (popover/halaman `ADM-013`). |
| 13 | **Pengaturan Akun** | **Aktif Minimal** (`EP-AUTH-004`, `008`) | Diakses dari menu akun Topbar menuju halaman **Profil & Sesi Admin** (`ADM-014`). |
| 14 | **Audit Log** | **Belum Tersedia Endpoint** | `audit_logs` tercatat di backend, tetapi **tidak ada endpoint `GET /admin/audit-logs`** di `API_SPECIFICATION.md`; menu tidak ditambahkan agar tidak menjadi link mati (`R-24`), dicatat sebagai usulan API §I.2. *(Catatan: `EP-ADM-013` aktivitas mencurigakan tetap nonaktif `TD-32`).* |

### E.2 Susunan Sidebar Resmi Website Admin

- **Grup 1: Operasional**
  - **Dashboard** (`ADM-002`)
  - **Laporan Operasional** (`ADM-009`, gated `TD-29`)
- **Grup 2: Mitra dan Pengguna**
  - **Verifikasi Driver** (`ADM-005` -> `ADM-006`, dengan badge jumlah antrean `pendingVerification`)
  - **Data Driver** (`ADM-005B` -> `ADM-006`)
  - **Data Pelanggan** (`ADM-003` -> `ADM-004`)
- **Grup 3: Transaksi dan Layanan**
  - **Pesanan & Perjalanan** (`ADM-007` -> `ADM-008`)
  - **Pembayaran Tunai** (`ADM-010`, baca-saja)
  - **Layanan & Tarif** (`ADM-011`, gated `TD-11` / `TD-29`)
  - **Keluhan** (`ADM-012`, tampil/aktif sesuai gate `TD-21` / `TD-29`)

---

## F. Daftar Screen (Halaman Website Admin)

| ID Halaman | Nama Halaman | Tujuan | Pengguna | Komponen UI Utama | Informasi Ditampilkan | Aksi Tersedia | Hak Akses | Endpoint API | Data Database | Loading / Empty / Error State |
|---|---|---|---|---|---|---|---|---|---|---|
| `ADM-001` | Login Admin | Mengautentikasi akun `admin` ke `ADMIN_WEB` | Admin | Form terpusat, input identitas & sandi, toggle lihat sandi, CTA *"Masuk"* | Pesan login aman, error validasi/lockout | Submit login (`ADMIN_WEB`) | Publik (hanya role `admin` sah) | `EP-AUTH-004`, `EP-AUTH-005` | `users`, `user_sessions`, `audit_logs` | Loading pada tombol; N/A; error `401`/`403`/`429` inline |
| `ADM-002` | Dashboard Operasional | Ringkasan metrik operasional & pintasan antrean kerja | Admin | Kartu metrik KPI operasional, filter rentang tanggal, kartu pintasan verifikasi & keluhan | `totalCustomers`, `drivers.*`, `orders.*`, `payments.*`, `openComplaints` | Filter tanggal, klik pintasan ke antrean | `admin.dashboard.read` (`TD-29`) | `EP-ADM-001` | `users`, `drivers`, `orders`, `payments`, `complaints` | Skeleton 5 kartu; nilai `0` bila belum ada data; error banner + *"Coba lagi"* |
| `ADM-003` | Daftar Pelanggan | Mencari & memantau akun Pelanggan | Admin | Toolbar search + filter status, tabel semantik, pagination, badge status | `userId`, `name`, `phone`, `email`, `accountStatus`, `createdAt` | Search, filter status, buka detail/aksi status | `admin.users.read` (`TD-29`) | `EP-ADM-005` (`?role=customer`) | `users` | Skeleton tabel; empty *"Belum ada pelanggan sesuai filter"*; error + retry |
| `ADM-004` | Detail & Status Pelanggan | Meninjau profil akun Pelanggan & mengubah status akun | Admin | Breadcrumb, kartu detail akun, modal konfirmasi ubah status + input `reason` | Data akun `EP-ADM-005` *(detail lanjutan menunggu usulan API)* | Ubah status `ACTIVE` / `SUSPENDED` / `BLOCKED` + alasan | `admin.users.manage_status` (`TD-29`, `D-16`) | `EP-ADM-006` | `users`, `user_sessions`, `audit_logs` | Spinner modal; error `403`/`422`; strip offline kunci tombol |
| `ADM-005` | Antrean Verifikasi & Daftar Driver | Mengelola antrean verifikasi pendaftaran & seluruh profil Driver | Admin | Tabs (*Antrean Verifikasi* \| *Semua Driver*), filter status, tabel + badge | `driverId`, `name`, `verificationStatus`, `availabilityStatus`, ringkasan dokumen & kendaraan | Filter status, buka panel inspeksi `ADM-006` | `admin.driver_verification.read`, `admin.drivers.read` | `EP-ADM-008`, `EP-ADM-007` | `drivers`, `users`, `driver_documents`, `vehicles`, `services` | Skeleton tabel; empty *"Tidak ada antrean verifikasi"*; error + retry |
| `ADM-006` | Detail, Dokumen & Kendaraan Driver | Memeriksa dokumen privat, kendaraan terdaftar, dan memutus verifikasi Driver | Admin | Tata letak 2 kolom: penampil dokumen privat (`KTP`/`SIM`/`STNK`) & daftar kendaraan di kiri; form keputusan + alasan di kanan | Profil Driver, status tiap dokumen (`documentVersion`), daftar kendaraan (`Ojek`/`Mobil`, plat nomor), catatan verifikasi | Muat preview file privat (`audit`), setujui/tolak per dokumen & kendaraan, simpan keputusan, ubah status akun | `admin.driver_verification.read/decide`, `admin.users.manage_status` | `EP-ADM-008`, `EP-ADM-009`, `EP-ADM-010`, `EP-ADM-006` | `drivers`, `driver_documents`, `vehicles`, `services`, `audit_logs`, `notifications` | Skeleton preview; placeholder *"Berkas tidak tersedia"*; error `409`/`422` |
| `ADM-007` | Daftar Pemesanan & Perjalanan | Memantau seluruh order dan filter khusus perjalanan aktif | Admin | Tabs (*Semua Pesanan* \| *Perjalanan Berlangsung*), filter status/layanan/tanggal, tabel, pagination | `orderId`, `customerId`, `driverId`, `serviceCode`, `status`, `estimatedFare`/`finalFare`, `paymentStatus`, `orderedAt` | Filter, sort waktu, buka detail `ADM-008` | `admin.orders.read` (`TD-29`) | `EP-ADM-002` | `orders`, `services`, `payments` | Skeleton tabel; empty *"Belum ada pesanan"*; error + retry |
| `ADM-008` | Detail Pemesanan & Pelacakan Perjalanan | Melihat rincian rute, kendaraan, biaya, status pembayaran, linimasa, & peta posisi order aktif | Admin | Panel info order, daftar linimasa `statusHistory`, panel peta `AppMapView` (untuk order aktif) | Alamat jemput/tujuan, `distanceKm`, `driver.vehicle`, `estimatedFare`/`finalFare`, `payment`, `statusHistory`, koordinat & `isStale` | Segarkan tracking manual / interval terkontrol (`EP-LOC-002`), salin ID order | `admin.orders.read`, izin monitoring tracking (`TD-29`) | `EP-HST-002`, `EP-LOC-002`, `EP-PAY-001` | `orders`, `services`, `drivers`, `vehicles`, `driver_locations`, `payments`, `order_status_history` | Skeleton blok; notice *"Pelacakan tidak tersedia untuk order terminal"*; error `404`/`403` |
| `ADM-009` | Laporan Operasional Admin | Melihat rekap operasional periodik per tipe laporan | Admin | Selector `reportType` (`orders`, `verifications`, `complaints`, `services`), pemilih rentang tanggal wajib, kartu angka metrik | Metrik agregat per periode (`totalOrders`, `completedOrders`, `cancelledOrders`, `noDriverOrders`, dll.) | Pilih tipe laporan & rentang tanggal `from`–`to` | `admin.reports.read` (`TD-29`) | `EP-ADM-004` | `orders`, `drivers`, `complaints`, `services` | Skeleton metrik; empty *"Tidak ada transaksi pada periode ini"*; error `422` |
| `ADM-010` | Daftar Pembayaran Tunai (Baca-Saja) | Memantau catatan pembayaran Tunai terpisah dari status perjalanan | Admin | Toolbar filter status (`PENDING`/`UNPAID`/`PAID`/`CANCELLED`/`VOID`) & tanggal, info gate `TD-14`, tabel | `paymentId`, `orderId`, `orderStatus`, `paymentMethod` (`CASH`), `amount`, `paymentStatus`, `paidAt` | Filter & buka detail order terkait (`ADM-008`); **tanpa aksi mark-paid** | `admin.payments.read` (`TD-29`) | `EP-ADM-003` | `payments`, `orders` | Skeleton tabel; empty *"Belum ada data pembayaran"*; error + retry |
| `ADM-011` | Manajemen Layanan & Tarif *(Gated)* | Mengaktifkan/menonaktifkan layanan MVP & mengubah parameter tarif setelah `TD-11` | Admin | 2 kartu layanan (`Ojek`, `Mobil`), toggle status aktif, form parameter tarif (terkunci sampai `TD-11`), modal konfirmasi | `code` (`OJEK`/`MOBIL`), `name`, `isActive`, parameter tarif (bila `TD-11` aktif) | Ubah status/nama layanan (`EP-ADM-011`), ubah tarif (`EP-ADM-012` gated `TD-11`) | `admin.services.manage`, `admin.pricing.manage` (`TD-11`, `TD-29`) | `EP-ADM-011`, `EP-ADM-012` *(celah `GET` lihat §I.2)* | `services`, `audit_logs` | Banner gate `TD-11`/`TD-29`; error `403`/`422` |
| `ADM-012` | Antrean & Detail Keluhan *(Gated `TD-21`)* | Memeriksa keluhan masuk dan mencatat resolusi Admin | Admin | Filter status keluhan & tanggal, tabel antrean, drawer/modal detail + form `status` & `resolutionNote` | `complaintId`, `orderId`, `reporterId`, `category`, `description`, `status`, `handledBy`, `resolutionNote` | Filter, buka detail order terkait, simpan status & `resolutionNote` | `admin.complaints.read`, `admin.complaints.manage` (`TD-21`, `TD-29`) | `EP-SUP-003`, `EP-SUP-004` | `complaints`, `orders`, `users`, `audit_logs` | Skeleton tabel; empty *"Belum ada keluhan masuk"*; error `403` jika gate belum dibuka |
| `ADM-013` | Notifikasi Admin | Melihat notifikasi operasional in-app dan menandai dibaca | Admin | Popover Topbar / halaman daftar, filter belum dibaca, item dengan penanda `"Baru"` | `title`, `body`, `eventType`, `isRead`, `createdAt`, `orderId` | Tandai dibaca (`EP-NTF-002`), navigasi ke halaman relevan | Semua `admin` terautentikasi | `EP-NTF-001`, `EP-NTF-002` | `notifications` | Skeleton 4 baris; empty *"Belum ada notifikasi"*; error + retry |
| `ADM-014` | Profil dan Sesi Admin | Menampilkan info akun Admin yang sedang masuk & keluar akun | Admin | Kartu identitas Admin baca-saja, info peran/izin aktif, tombol *"Keluar dari Akun"* + dialog konfirmasi | `user.id`, `user.name`, `user.role = "admin"`, `accountStatus` (dari sesi login) | Keluar akun (`EP-AUTH-008`) | Semua `admin` terautentikasi | `EP-AUTH-008` | `users`, `user_sessions` | Spinner saat logout; error jaringan -> paksa bersihkan sesi klien (`TD-09`) |

---

## G. Detail Screen (Halaman Inti MVP dan Spesifikasi Tabel)

### G.1 `ADM-001` : Login Admin
- **Layout:** Kartu tunggal terpusat (`max-width: 420 px`) di atas latar `--color-background` `#F8F9FA`, tanpa sidebar/topbar. Menampilkan `[LOGO]` + judul `<h1>` *"Masuk Website Admin"*, sub-teks *"Khusus pengelola operasional resmi"*, input identitas (`email`/`no_hp` sesuai `TD-08`), input kata sandi + toggle tampilkan sandi (`aria-pressed`), dan tombol penuh *"Masuk"* (`--color-primary`).
- **Perilaku & Keamanan:** Mengirim `clientType: "ADMIN_WEB"` ke `EP-AUTH-004`. Tidak ada tautan "Daftar" atau "Lupa kata sandi" publik (akun Admin diprovisioning internal sesuai `TECHNICAL_PLAN.md` §9). Penanganan error `401`, `403 ROLE_CLIENT_MISMATCH`, `429 LOGIN_LOCKED_TEMPORARILY` tampil dalam banner `error-container` di atas tombol tanpa membocorkan detail sensitif.

### G.2 `ADM-002` : Dashboard Operasional
- **Layout Wireframe Desktop (Grid 12 Kolom):**

```text
+-------------------------------------------------------------------------+
| [Sidebar 240px]  | [Topbar 64px: Dashboard Operasional   [Notif] [Admin]]|
|                  |------------------------------------------------------|
| > Dashboard      | Filter Periode: [Dari Tanggal] [Sampai] [Terapkan]   |
|   Laporan Ops    |------------------------------------------------------|
| ---------------- | [Pelanggan: X] [Driver Total/Online: X] [Order Aktif] |
|   Verifikasi (X) | [Order Selesai/Batal/NoDriver] [Tunai Pending/Paid]  |
|   Data Driver    |------------------------------------------------------|
|   Data Pelanggan | Antrean Perlu Tindakan      | Ringkasan Status Order |
| ---------------- | - Menunggu Verifikasi: [X]  | - Aktif: [X]           |
|   Pesanan        |   [Buka Antrean ->]         | - Selesai: [X]         |
|   Pembayaran     | - Keluhan Terbuka (TD-21):  | - Dibatalkan: [X]      |
|   Layanan & Tarif|   [X] [Buka Keluhan ->]     | - Tanpa Driver: [X]    |
|   Keluhan (Gate) |                             |                        |
+------------------+------------------------------------------------------+
```

- **Aturan:** Angka bersumber 100% dari `EP-ADM-001`; tidak ada grafik hiasan tanpa pertanyaan operasional yang jelas (`antislop-ui`) dan tidak ada metrik komisi/pendapatan bersih Manajer.

### G.3 `ADM-003` & `ADM-004` : Daftar dan Detail Pelanggan
- **Spesifikasi Tabel Daftar Pelanggan (`EP-ADM-005`):**
  - **Kolom:** `ID` | `Nama Lengkap` | `Nomor HP` | `Email` | `Status Akun` (`Badge`) | `Tanggal Daftar` | `Aksi`.
  - **Search:** Pencarian `search` (nama, nomor HP, atau email).
  - **Filter:** Dropdown `status` (`Semua`, `PENDING_OTP`, `ACTIVE`, `SUSPENDED`, `BLOCKED`), terkunci `role = "customer"`.
  - **Sorting:** Default `createdAt` menurun (`desc`) sesuai respons backend (kolom lain tidak disortir di UI jika tidak ada parameter `sortBy` resmi pada `EP-ADM-005`).
  - **Pagination:** Halaman (`page`) & ukuran (`limit`: 20 / 50 / 100).
  - **Detail & Aksi:** Klik baris membuka panel/halaman detail profil (`ADM-004`, menampilkan atribut akun dari baris `EP-ADM-005` dan catatan bahwa riwayat order terfilter per pelanggan menunggu usulan API). Tombol **"Ubah Status Akun"** (aktif hanya jika memiliki `admin.users.manage_status` per `TD-29`) membuka modal konfirmasi berisi dropdown status (`ACTIVE`, `SUSPENDED`, `BLOCKED`) dan field **`reason` wajib**.

### G.4 `ADM-005` & `ADM-006` : Daftar Driver, Verifikasi Dokumen, dan Data Kendaraan
- **Spesifikasi Tabel (`ADM-005`):** Menyediakan dua tab:
  1. **Tab "Antrean Verifikasi" (`EP-ADM-008`):**
     - **Kolom:** `ID Driver` | `Nama Driver` | `Status Verifikasi` | `Dokumen (KTP/SIM/STNK)` | `Kendaraan (Layanan & Plat)` | `Aksi`.
     - **Filter:** `status` (`UNDER_REVIEW` default, `PENDING`, `APPROVED`, `REJECTED`).
     - **Pagination:** `page`, `limit`.
     - **Aksi:** Tombol **"Periksa & Putuskan"** membuka `ADM-006`.
  2. **Tab "Semua Driver" (`EP-ADM-007`):**
     - **Kolom:** `ID Driver` | `Nama` | `Nomor HP` | `Status Verifikasi` | `Ketersediaan` (`OFFLINE`/`ONLINE`/`ON_TRIP`) | `ID Kendaraan Aktif` | `Terdaftar` | `Aksi`.
     - **Filter:** `verificationStatus` dan `availabilityStatus`.
     - **Aksi:** Lihat detail (`ADM-006`) atau ubah status akun user (`EP-ADM-006` jika berizin).
- **Halaman Detail & Verifikasi Driver (`ADM-006`, Tata Letak 2 Panel):**
  - **Panel Kiri (Bukti & Kendaraan):** Tab dokumen (`KTP`, `SIM`, `STNK`) menampilkan `documentVersion`, `mimeType`, status dokumen, dan pratinjau gambar/PDF privat yang dimuat melalui `EP-ADM-009` *(memunculkan pemberitahuan bahwa akses berkas tercatat di `audit_logs`, tanpa tombol unduh massal dan dengan header `Cache-Control: no-store`)*. Di bawahnya tampil kartu **Data Kendaraan Terdaftar** (`vehicles[]`: `serviceCode` Ojek/Mobil, `brandModel`, `plateNumber`, `verificationStatus`).
  - **Panel Kanan (Keputusan Verifikasi `EP-ADM-010`):** Radio keputusan per dokumen (`APPROVED` / `REJECTED` + catatan dokumen), radio keputusan per kendaraan (`vehicleDecisions` per `TD-36`), keputusan keseluruhan (`APPROVED` / `REJECTED`), field **`reason` wajib jika `REJECTED`**, serta tombol CTA *"Simpan Keputusan"* yang memicu **Modal Konfirmasi** (*"Pastikan seluruh dokumen dan kendaraan sudah diperiksa. Keputusan ini akan mengirim notifikasi ke Driver dan dicatat di audit log."*).

### G.5 `ADM-007` & `ADM-008` : Daftar Pemesanan, Perjalanan Berlangsung, dan Detail
- **Spesifikasi Tabel (`ADM-007`, `EP-ADM-002`):**
  - **Tab Cepat:** *"Semua Pesanan"* | *"Perjalanan Berlangsung"* (memfilter status aktif `SEARCHING`, `ACCEPTED`, `DRIVER_EN_ROUTE`, `DRIVER_ARRIVED`, `IN_TRIP`).
  - **Kolom:** `ID Pesanan` | `Layanan` (`Ojek`/`Mobil`) | `ID Pelanggan` | `ID Driver` | `Status Pesanan` | `Biaya (Estimasi / Final)` | `Status Bayar` | `Waktu Pesan` | `Aksi`.
  - **Search & Filter:** Filter `serviceCode` (`OJEK`/`MOBIL`), `status` (seluruh enum sah), rentang tanggal `from`–`to`.
  - **Sorting:** `sortOrder` (`desc` terbaru di atas, atau `asc` terlama di atas sesuai kontrak `EP-ADM-002`).
  - **Pagination:** `page`, `limit`.
  - **Aksi:** Tombol **"Lihat Detail"** membuka `ADM-008` (baca-saja; tidak ada tombol batal/selesai paksa Admin pada MVP).
- **Detail Pemesanan & Pelacakan Perjalanan (`ADM-008`):**
  - Memanggil `EP-HST-002` dan `EP-PAY-001`. Menampilkan kartu status pesanan, kartu info Pelanggan & Driver (`name`, `vehicle.brandModel`, `plateNumber`), blok rute jemput-tujuan (`distanceKm`, `durationMinutes`), rincian biaya & pembatalan (`cancellationFee`, `cancelledByRole`), status pembayaran Tunai terpisah, dan linimasa `statusHistory`.
  - **Panel Pemantauan Posisi (`EP-LOC-002`, gated `TD-29`):** Untuk pesanan berstatus `ACCEPTED`, `DRIVER_EN_ROUTE`, `DRIVER_ARRIVED`, atau `IN_TRIP`, tampilkan komponen `AppMapView` dengan marker posisi Driver terakhir, `updatedAt`, dan indikator jelas bila `isStale == true` (*"Lokasi terakhir usang, tunggu sinkronisasi Driver"*).

### G.6 `ADM-009`..`ADM-014` : Laporan Operasional, Pembayaran, Layanan/Tarif, Keluhan, Notifikasi, Profil
- **Laporan Operasional Admin (`ADM-009`, `EP-ADM-004`):** Pemilih `reportType` (`orders`, `verifications`, `complaints`, `services`) dan rentang tanggal `from`–`to` wajib. Menampilkan kartu ringkasan operasional tanpa grafik fiktif dan tanpa nilai komisi perusahaan (`TD-15`).
- **Daftar Pembayaran Tunai (`ADM-010`, `EP-ADM-003`):**
  - **Kolom:** `ID Bayar` | `ID Pesanan` | `Status Pesanan` | `Metode` (`CASH`) | `Nominal` | `Status Pembayaran` | `Waktu Lunas` | `Aksi`.
  - **Filter:** `status` (`PENDING`, `UNPAID`, `PAID`, `CANCELLED`, `VOID`), `method = CASH`, `from`–`to`.
  - **Aksi & Batasan:** Hanya tombol **"Lihat Pesanan"** (`ADM-008`). Menyertakan banner info bahwa pelunasan Tunai (`TD-14`) terpisah dari `COMPLETED` dan tidak diubah manual oleh Admin.
- **Layanan dan Tarif:** katalog berisi empat layanan resmi. Ojek/Mobil mempertahankan konfigurasi lama; harga/availability FOOD dan DELIVERY menunggu aturan dan fase rilis. Admin mengubah field hanya bila permission/policy disetujui.
- **Keluhan (`ADM-012`, `EP-SUP-003` & `EP-SUP-004`):**
  - **Gate:** Jika `TD-21` atau `TD-29` belum diaktifkan, modul menampilkan status terkunci dengan pesan jelas (bukan tabel kosong palsu).
  - **Kolom Tabel:** `ID Keluhan` | `ID Pesanan` | `ID Pelapor` | `Kategori` | `Status Keluhan` | `Ditangani Oleh` | `Waktu Dibuat` | `Aksi`.
  - **Filter & Pagination:** `status` (`OPEN`, `IN_PROGRESS`, `RESOLVED`, `CLOSED`, `REJECTED`), `from`–`to`, `page`, `limit`.
  - **Aksi & Konfirmasi:** Klik **"Tindak Lanjuti"** membuka modal detail keluhan + tautan ke `ADM-008` (detail order terkait) + form ubah status dan **`resolutionNote` wajib** saat memilih `RESOLVED`, `CLOSED`, atau `REJECTED`, disertai pengingat bahwa tindak lanjut keluhan tidak mengubah nominal order/pembayaran.
- **Notifikasi (`ADM-013`) & Profil Admin (`ADM-014`):** Daftar notifikasi (`EP-NTF-001`, `002`) menandai pesan baru dengan label teks *"Baru"* dan mengarahkan ke halaman relevan. Halaman Profil & Sesi (`ADM-014`) menampilkan identitas Admin dari sesi login (karena belum ada `GET /admin/me`) dan tombol **"Keluar dari Akun"** yang membuka dialog konfirmasi sebelum memanggil `EP-AUTH-008`.

---

## H. User Flow (Mermaid Flowchart)

### H.1 Alur 1, 2, dan 8: Login Admin, Melihat Dashboard, dan Logout

```mermaid
flowchart TD
  L["ADM-001 Login Admin"] -->|"Submit identity + password + clientType=ADMIN_WEB"| API1["EP-AUTH-004 POST /auth/sessions"]
  API1 -->|"401 / 403 / 429"| ERR1["Tampil pesan error aman pada ADM-001"]
  API1 -->|"200 OK (role=admin)"| DASH["ADM-002 Dashboard Operasional"]
  DASH -->|"Cek izin admin.dashboard.read"| API2["EP-ADM-001 GET /admin/dashboard"]
  API2 -->|"403 Forbidden"| DENY["Tampil banner akses ditolak TD-29"]
  API2 -->|"200 OK"| VIEW["Tampil metrik & pintasan antrean aktual"]
  VIEW -->|"Klik Keluar pada Topbar / ADM-014"| CONF{"Dialog Konfirmasi Keluar?"}
  CONF -->|"Batal / Escape"| VIEW
  CONF -->|"Ya, Keluar"| API3["EP-AUTH-008 DELETE /auth/sessions/current"]
  API3 --> L
```

### H.2 Alur 3 dan 4: Mengelola Data Pelanggan dan Verifikasi Driver

```mermaid
flowchart TD
  C1["ADM-003 Daftar Pelanggan (EP-ADM-005)"] -->|"Klik baris / Ubah Status"| C2["ADM-004 Detail & Modal Status Pelanggan"]
  C2 -->|"Isi status + reason wajib + konfirmasi"| C3["EP-ADM-006 PATCH /admin/users/{id}"]
  C3 -->|"200 OK + catat audit_logs"| C1

  D1["ADM-005 Antrean Verifikasi Driver (EP-ADM-008)"] -->|"Klik Periksa"| D2["ADM-006 Detail, Dokumen & Kendaraan"]
  D2 -->|"Muat berkas privat (catat audit)"| D3["EP-ADM-009 GET .../documents/{docId}/file"]
  D2 -->|"Pilih APPROVED / REJECTED (+ alasan wajib) & konfirmasi"| D4["EP-ADM-010 POST .../decision"]
  D4 -->|"200 OK: update driver/dokumen/kendaraan + audit + notif"| D1
```

### H.3 Alur 5, 6, dan 7: Memeriksa Pemesanan, Memantau Perjalanan, dan Menangani Keluhan

```mermaid
flowchart TD
  O1["ADM-007 Daftar Pesanan (EP-ADM-002)"] -->|"Filter Perjalanan Berlangsung / Semua"| O2["Pilih 1 Pesanan"]
  O2 --> O3["ADM-008 Detail Pesanan (EP-HST-002 & EP-PAY-001)"]
  O3 -->|"Order status aktif & punya izin TD-29"| TR["Panel Peta Live Tracking (EP-LOC-002)"]
  O3 -->|"Order terminal (COMPLETED/CANCELLED/NO_DRIVER)"| RO["Tampil rincian biaya, status Tunai & linimasa baca-saja"]

  K1["ADM-012 Antrean Keluhan (Gated TD-21 & TD-29)"] -->|"EP-SUP-003 GET /admin/complaints"| K2["Daftar Keluhan"]
  K2 -->|"Klik Tindak Lanjuti"| K3["Modal Detail & Form Resolusi (status + resolutionNote wajib)"]
  K3 -->|"Konfirmasi Simpan"| K4["EP-SUP-004 PATCH /admin/complaints/{id}"]
  K4 -->|"200 OK + audit_logs"| K2
```

---

## I. Integrasi API

### I.1 Pemetaan Endpoint per Halaman

| Halaman | Endpoint API | Request (Params / Body) | Response Ditampilkan | Validasi & Error Handling | Hak Akses | Dampak Perubahan Data |
|---|---|---|---|---|---|---|
| `ADM-001` | `EP-AUTH-004`, `EP-AUTH-005` | `identity`, `password`, `clientType: "ADMIN_WEB"` (atau `refreshToken`) | Token sesi & profil `user` | Lockout `429`, role mismatch `403`, kredensial salah `401` | Publik (`role = admin`) | INSERT `user_sessions`, `audit_logs` opsional |
| `ADM-002` | `EP-ADM-001` | Query opsional `from`, `to` | `totalCustomers`, `drivers`, `orders`, `payments`, `openComplaints` | `401`/`403` -> pesan izin | `admin.dashboard.read` | Baca-saja |
| `ADM-003` | `EP-ADM-005` | Query `role=customer`, `status`, `search`, `page`, `limit` | Daftar akun Pelanggan & metadata pagination | Abaikan `password_hash`; error jaringan -> retry | `admin.users.read` | Baca-saja |
| `ADM-004` | `EP-ADM-006` | Body: `accountStatus`, `reason` wajib | `userId`, `accountStatus`, `updatedAt` | Tolak mutasi `admin`/`manager` (`422`); wajib `reason` | `admin.users.manage_status` | UPDATE `users.status_akun`, cabut `user_sessions`, INSERT `audit_logs` |
| `ADM-005` | `EP-ADM-008`, `EP-ADM-007` | Query `status` / `verificationStatus`, `availabilityStatus`, `page`, `limit` | Antrean verifikasi (`documents`, `vehicles`) & daftar Driver | Filter allowlist; abaikan `SUPERSEDED` | `admin.driver_verification.read`, `admin.drivers.read` | Baca-saja |
| `ADM-006` | `EP-ADM-009`, `EP-ADM-010`, `EP-ADM-006` | Path `id`, `docId`; Body `decision`, `reason`, `documentDecisions[]`, `vehicleDecisions[]` | Stream/URL dokumen sementara; status verifikasi baru | `409 VERIFICATION_CONFLICT`; wajib `reason` saat `REJECTED` | `admin.driver_verification.read/decide` | INSERT `audit_logs` (`DOCUMENT_FILE_ACCESSED`), UPDATE `drivers`/`driver_documents`/`vehicles`, INSERT `notifications` |
| `ADM-007` | `EP-ADM-002` | Query `status`, `serviceCode`, `from`, `to`, `page`, `limit`, `sortOrder` | Daftar order + status bayar + pagination | Allowlist `status` & `serviceCode` (`OJEK`/`MOBIL`) | `admin.orders.read` | Baca-saja |
| `ADM-008` | `EP-HST-002`, `EP-LOC-002`, `EP-PAY-001` | Path `id` order | Detail rute, kendaraan, biaya, linimasa, tracking `isStale`, pembayaran | `409 TRACKING_NOT_AVAILABLE` saat terminal; `403`/`404` | `admin.orders.read`, izin monitoring tracking `TD-29` | Baca-saja |
| `ADM-009` | `EP-ADM-004` | Path `type`; Query wajib `from`, `to` | `reportType`, `period`, `metrics` | `422 INVALID_DATE_RANGE` / `UNSUPPORTED_REPORT_TYPE` | `admin.reports.read` | Baca-saja |
| `ADM-010` | `EP-ADM-003` | Query `status`, `method=CASH`, `from`, `to`, `page`, `limit` | Daftar `payments` & `orderStatus` terkait | Tidak ada aksi mutasi *mark-paid* (`TD-14`) | `admin.payments.read` | Baca-saja |
| `ADM-011` | `EP-ADM-011`, `EP-ADM-012` | Path `id` service; Body `name`/`isActive` atau komponen tarif | Data layanan/tarif terbarui | Blokir selain `OJEK`/`MOBIL`; blokir tarif sebelum `TD-11` (`403`) | `admin.services.manage`, `admin.pricing.manage` | UPDATE `services`, INSERT `audit_logs` |
| `ADM-012` | `EP-SUP-003`, `EP-SUP-004` | Query `status`, `from`, `to`; Body `status`, `resolutionNote` | Daftar keluhan & detail resolusi terbaru | `409 INVALID_COMPLAINT_TRANSITION`; wajib `resolutionNote` | `admin.complaints.read`, `admin.complaints.manage` (`TD-21`) | UPDATE `complaints`, INSERT `audit_logs` |
| `ADM-013` | `EP-NTF-001`, `EP-NTF-002` | Query `isRead`, `page`, `limit`; Body `{ "isRead": true }` | Daftar notifikasi & `unreadCount` | Hanya notifikasi `user_id` Admin | Semua `admin` terautentikasi | UPDATE `notifications.is_read` |
| `ADM-014` | `EP-AUTH-008` | Header Bearer token | `{ "loggedOut": true }` | `401` / offline -> tetap bersihkan sesi klien | Semua `admin` terautentikasi | UPDATE `user_sessions.revoked_at` |

### I.2 Usulan Perubahan / Celah API yang Teridentifikasi (`Proposed / TBD`)

Website Admin tidak boleh mengarang endpoint baru. Celah kontrak berikut dicatat sebagai bahan tinjauan `API_SPECIFICATION.md`:

1. **Endpoint Daftar Layanan & Tarif untuk Admin (`GET /api/v1/admin/services`):** Saat ini `EP-PRC-001` (`GET /api/v1/services`) hanya mengizinkan `customer` dan `driver` serta tidak mengembalikan nilai `tarif_dasar`, `tarif_per_km`, `tarif_per_menit`, dan `tarif_minimum`. Akibatnya halaman `ADM-011` belum memiliki sumber `GET` resmi untuk menampilkan nilai saat ini sebelum Admin mengubahnya lewat `EP-ADM-011`/`012`.
2. **Endpoint Detail Pelanggan (`GET /api/v1/admin/users/{id}`) dan Filter Order per Pelanggan/Driver pada `EP-ADM-002`:** `EP-ADM-005` hanya mengembalikan daftar pengguna ringkas dan `EP-ADM-002` belum mendokumentasikan parameter filter `customerId`/`driverId`.
3. **Endpoint Daftar Kendaraan Lintas Driver (`GET /api/v1/admin/vehicles`):** Jika tim operasional membutuhkan halaman manajemen kendaraan terpisah di luar panel Driver (`ADM-006`), diperlukan endpoint baca kendaraan Admin.
4. **Endpoint Manajemen Konfigurasi Bantuan (`GET/PATCH /api/v1/admin/support-configs`):** `DESIGN_PELANGGAN.md` Lampiran E menyebut Admin mengelola nomor dukungan dan darurat (`TD-22`), namun `API_SPECIFICATION.md` baru menyediakan `GET /support/config` untuk Pelanggan/Driver.
5. **Endpoint Pembacaan Audit Log (`GET /api/v1/admin/audit-logs`):** Tabel `audit_logs` telah ada di `DATABASE.md`, tetapi belum ada endpoint baca di `API_SPECIFICATION.md` untuk menampilkannya di UI Admin.
6. **Endpoint Profil Akun Admin (`GET /api/v1/admin/me`) & Peta Armada Live:** Saat ini tidak ada endpoint profil Admin terpisah (identitas diambil dari response login `EP-AUTH-004`), dan `EP-LOC-002` hanya melacak posisi per `orderId` aktif, bukan peta seluruh Driver `ONLINE`.

---

## J. Role dan Permission

Matriks berikut merujuk ketat pada `TECHNICAL_PLAN.md` §9.1 dan `API_SPECIFICATION.md` dengan prinsip **default-deny (`TD-29`)**. Tanda **`TBD (Gated)`** berarti fitur/aksi ditolak oleh backend dan dinonaktifkan di UI sampai `PRD_S:D-16` dan `TD-29` (serta gate terkait) disahkan.

| Modul | Lihat (`Read`) | Tambah (`Create`) | Ubah (`Update / Decide`) | Hapus (`Delete`) | Catatan Kewenangan (`TD-29` & `PRD_S:D-16`) |
|---|---|---|---|---|---|
| **Dashboard Operasional** | **Ya** (`admin.dashboard.read`, gated `TD-29`) | Tidak | Tidak | Tidak | Hanya data operasional aktual (`EP-ADM-001`), bukan KPI Manajer. |
| **Laporan Operasional Admin** | **Ya** (`admin.reports.read`, gated `TD-29`) | Tidak | Tidak | Tidak | Tipe `orders`, `verifications`, `complaints`, `services`, merchant/menu, dan pengiriman bila kontrak/data tersedia; tanpa ekspor Manajer. |
| **Manajemen Pelanggan** | **Ya** (`admin.users.read`, gated `TD-29`) | Tidak *(registrasi publik di Pelanggan)* | **Terbatas** (`admin.users.manage_status`, gated `TD-29` / `D-16`) | Tidak *(penghapusan `DELETED` mengikuti `TD-28`)* | Hanya boleh mengubah `status_akun` (`ACTIVE`/`SUSPENDED`/`BLOCKED`) dengan alasan wajib; dilarang ubah `role`. |
| **Verifikasi & Data Driver** | **Ya** (`admin.drivers.read`, `admin.driver_verification.read`) + file privat (`EP-ADM-009`) | Tidak *(registrasi di Aplikasi Driver)* | **Ya** (`admin.driver_verification.decide`: `APPROVED`/`REJECTED` + status akun `EP-ADM-006`) | Tidak | Setiap akses file privat (`EP-ADM-009`) dan keputusan (`EP-ADM-010`) wajib tercatat di `audit_logs`. |
| **Data Kendaraan** | **Ya** *(di dalam detail verifikasi `EP-ADM-008`)* | Tidak | **Terbatas** (`vehicleDecisions` dalam `EP-ADM-010`, `TD-36`) | Tidak | Belum ada endpoint daftar/mutasi kendaraan terpisah. |
| **Pemesanan & Perjalanan** | **Ya** (`admin.orders.read`, `EP-ADM-002`, `EP-HST-002`) + tracking aktif (`EP-LOC-002` gated `TD-29`) | Tidak | **Tidak** *(mutasi status manual default-deny)* | Tidak | Admin bersifat pemantau baca-saja untuk transaksi order pada MVP (`TECHNICAL_PLAN.md` §9.1). |
| **Pembayaran Tunai** | **Ya** (`admin.payments.read`, `EP-ADM-003`, `EP-PAY-001`) | Tidak | **Tidak** *(mark-paid diblokir hingga `TD-14`)* | Tidak | `EP-PAY-002` tidak tersedia untuk Admin sebelum `TD-14` diputuskan. |
| **Layanan, Tarif, Promo** | GET/management sesuai API CR-001 | Ya, empat service code; write per permission | Gate pricing/Promo rule dan RBAC | Audit perubahan | Promo resmi; komisi gated. |
| **Keluhan** | **Gated** (`admin.complaints.read`, `TD-21` & `TD-29`) | Tidak *(dilaporkan Pelanggan/Driver `TBD`)* | **Gated** (`admin.complaints.manage`, `TD-21` & `TD-29`) | Tidak | Tindak lanjut tidak boleh mengubah nominal `orders`/`payments`. |
| **Aktivitas Mencurigakan (`FR-22`)** | **Nonaktif (`TBD TD-32`)** | Tidak | Tidak | Tidak | `EP-ADM-013` mengembalikan `501` sampai `PRD_S:D-21` disetujui. |
| **Notifikasi & Sesi Sendiri** | **Ya** (`EP-NTF-001`) | Tidak | **Ya** (`EP-NTF-002` tandai dibaca) | **Cabut sesi sendiri** (`EP-AUTH-008`) | Terbatas pada `user_id` Admin pemanggil. |
| **Dashboard/Laporan Manajer** | **Ditolak (`403`)** | **Ditolak (`403`)** | **Ditolak (`403`)** | **Ditolak (`403`)** | Terpisah mutlak ke Website Manajer (`TD-10`). |

---

## K. Dashboard Admin

Dashboard Website Admin (`ADM-002`, memanggil `EP-ADM-001`) dirancang khusus untuk tindakan pengawasan operasional harian dan **bukan** analisis keuangan Manajer:

1. **Metrik yang Ditampilkan (100% Sesuai Respons `EP-ADM-001`):**
   - **Pelanggan Terdaftar (`totalCustomers`):** Jumlah akun pelanggan aktual.
   - **Ringkasan Driver (`drivers`):** Total Driver (`total`), **Menunggu Verifikasi (`pendingVerification`)** *(ditonjolkan dengan warna `warning-container` dan tautan langsung ke `ADM-005`)*, Driver Disetujui (`approved`), dan **Driver Online (`online`)**.
   - **Status Pesanan (`orders`):** Pesanan/Perjalanan Aktif (`active`), Selesai (`completed`), Dibatalkan (`cancelled`), dan Tanpa Driver (`noDriver`).
   - **Status Pembayaran Tunai (`payments`):** Jumlah pembayaran Tunai belum terkonfirmasi (`cashPendingCount`) dan jumlah lunas (`cashPaidCount`, bernilai `0` selama `TD-14` belum aktif).
   - **Keluhan Terbuka (`openComplaints`):** Jumlah keluhan berstatus `OPEN` *(ditampilkan hanya jika modul keluhan `TD-21` aktif)*.
2. **Pemisahan dari Website Manajer (`EP-MGR-001`):** Dashboard Admin tidak menampilkan *gross transaction value*, grafik tren pendapatan bulanan, rasio komisi perusahaan, pendapatan bersih Driver (`TD-15`), maupun tombol ekspor laporan manajemen.

---

## L. Keamanan

1. **Autentikasi Web (`ADMIN_WEB`):** Login wajib melalui `EP-AUTH-004` dengan `clientType: "ADMIN_WEB"`. Backend menolak akun `customer`, `driver`, dan `manager` dengan `403 ROLE_CLIENT_MISMATCH`. Akun Admin hanya dibuat melalui provisioning internal (tanpa halaman registrasi publik).
2. **Otorisasi RBAC & Default-Deny (`TD-29`):** Seluruh route UI memeriksa daftar izin Admin (bukan hanya memeriksa `role == 'admin'`), dan backend tetap menegakkan validasi izin pada setiap endpoint (`AC-I04`).
3. **Pengelolaan Sesi Web (`TD-09`):** Website React dilarang menyimpan refresh token di `localStorage` tanpa mitigasi. Strategi sesi menggunakan cookie `HttpOnly; Secure; SameSite` dengan proteksi CSRF (atau penyimpanan token memori + mekanisme refresh aman sesuai keputusan akhir `TD-09`). Diusulkan dukungan MFA (`TD-29`) untuk akun Admin sebelum rilis produksi.
4. **Perlindungan Data Pribadi (`LP:NFR-06`, UU No. 27/2022 PDP):**
   - `password_hash`, `otp_hash`, `nomor_dokumen_encrypted`, dan `no_stnk_encrypted` tidak pernah dikirim ke frontend Admin.
   - Berkas KTP/SIM/STNK diakses hanya melalui `EP-ADM-009` (stream/signed URL berumur sangat singkat dengan header `Cache-Control: no-store`), tidak disimpan ke cache permanen browser, dan tidak dibuka lewat URL publik (`TD-27`).
5. **Konfirmasi Tindakan Penting:** Keputusan verifikasi (`APPROVED`/`REJECTED` pada `EP-ADM-010`), penangguhan/pemblokiran akun (`EP-ADM-006` dengan `reason` wajib), perubahan status layanan (`EP-ADM-011`), dan perubahan tarif (`EP-ADM-012`) wajib melalui modal konfirmasi eksplisit.
6. **Audit Log (`LP:NFR-12`, `AC-A09`):** Antarmuka memberi indikasi jelas kepada Admin bahwa akses berkas dokumen privat dan setiap perubahan status akun, verifikasi, layanan, tarif, serta keluhan dicatat permanen ke `audit_logs` bersama identitas Admin dan `requestId`.
7. **Pembatasan Akses Silang:** Tautan ke Website Manajer atau endpoint `/api/v1/manager/*` tidak pernah ada di Website Admin.

---

## M. Batasan MVP

Website Admin Fase 1 wajib mematuhi batasan ruang lingkup berikut:
- **Empat layanan resmi:** filter/katalog mengenali OJEK, MOBIL, FOOD, DELIVERY. Operasi merchant/menu, ketersediaan operasional, tarif Makanan/Kirim, assignment kendaraan, dan fase rilis tetap TBD; UI Admin menandai hal tersebut dan tidak mengarang data.
- **Pembayaran Tunai Saja (`TD-03`, `TD-14`, `TD-34`):** `ADM-010` hanya menampilkan metode `CASH`. Tidak ada modul payment gateway (Midtrans), dompet digital, top-up saldo, atau tombol *mark-paid* Admin sebelum `TD-14` disetujui.
- **Tarif, Komisi, dan Pendapatan Belum Final (`TD-11`, `TD-15`):** Halaman ubah tarif (`ADM-011` / `EP-ADM-012`) tetap dikunci hingga formula `TD-11` disahkan; nilai komisi dan pendapatan bersih Driver tidak ditampilkan sebagai angka final sebelum `TD-15` disahkan.
- **Fitur Non-MVP & Gate Lain yang Dinonaktifkan:**
  - Manajemen Promo resmi CR-001 tersedia sebagai modul sesuai API/RBAC; periode/ketentuan wajib terlihat, aturan kuota/eligibility/redemption tetap TBD. Rating/Ulasan mengikuti keputusan PRD.
  - Antrean Aktivitas Mencurigakan (`EP-ADM-013`, nonaktif hingga `TD-32` / `PRD_S:D-21`).
  - Modul Keluhan (`ADM-012`) tidak diaktifkan sebelum `TD-21` & `TD-29` diputuskan.
  - Fitur Ekspor Laporan Manajer (`EP-MGR-003`) dan hak analitik Manajer tidak berada di Website Admin.

---

## N. Traceability Matrix

| Halaman | Fitur | FR PRD (`PRD_S:` / Sumber) | Acceptance Criteria (`PRD_S`) | Endpoint API (`API_SPECIFICATION.md`) | Tabel Database (`DATABASE.md`) |
|---|---|---|---|---|---|
| `ADM-001` | Autentikasi & sesi Admin | `PRD_S:§6.3.F` (`LP:FR-05`) | `AC-A01`, `AC-I04` | `EP-AUTH-004`, `EP-AUTH-005` | `users`, `user_sessions`, `audit_logs` |
| `ADM-002` | Dashboard operasional | `PRD_S:FR-23`, `§6.3.A` (`LP:FR-23`) | `AC-A05`, `AC-A06` | `EP-ADM-001` | `users`, `drivers`, `orders`, `payments`, `complaints` |
| `ADM-003` | Daftar & filter Pelanggan | `PRD_S:§6.3.B` (`LP:FR-21`) | `AC-A02` | `EP-ADM-005` | `users` |
| `ADM-004` | Detail & ubah status akun | `PRD_S:§6.3.B`, `D-16` (`LP:FR-21`) | `AC-A08`, `AC-A09`, `AC-A11` | `EP-ADM-006` | `users`, `user_sessions`, `audit_logs` |
| `ADM-005` | Daftar Driver & antrean verifikasi | `PRD_S:FR-05`, `§6.3.B–C` (`LP:FR-04`) | `AC-A02`, `AC-A03` | `EP-ADM-007`, `EP-ADM-008` | `drivers`, `users`, `driver_documents`, `vehicles`, `services` |
| `ADM-006` | Periksa berkas privat, kendaraan & putus verifikasi | `PRD_S:FR-05`, `§6.3.C` (`LP:FR-04`) | `AC-A03`, `AC-A04`, `AC-A09`, `AC-D03`, `AC-I05` | `EP-ADM-008`, `EP-ADM-009`, `EP-ADM-010`, `EP-ADM-006` | `drivers`, `driver_documents`, `vehicles`, `audit_logs`, `notifications` |
| `ADM-007` | Daftar pesanan & perjalanan aktif | `PRD_S:FR-23`, `§6.3.D` (`LP:FR-23`) | `AC-A05` | `EP-ADM-002` | `orders`, `services`, `payments` |
| `ADM-008` | Detail order & pelacakan posisi aktif | `PRD_S:FR-13`, `FR-15`, `§6.3.D` | `AC-A05`, `AC-I02`, `AC-I03`, `AC-I05` | `EP-HST-002`, `EP-LOC-002`, `EP-PAY-001` | `orders`, `services`, `drivers`, `vehicles`, `driver_locations`, `payments`, `order_status_history` |
| `ADM-009` | Laporan operasional Admin | `PRD_S:FR-23`, `§6.3.E` (`LP:FR-23`) | `AC-A05`, `AC-A06` | `EP-ADM-004` | `orders`, `drivers`, `complaints`, `services` |
| `ADM-010` | Pemantauan pembayaran Tunai | `PRD_S:FR-16`, `FR-23`, `§6.3.D` | `AC-A06`, `AC-I03` | `EP-ADM-003` | `payments`, `orders` |
| `ADM-011` | Kelola layanan & tarif *(gated)* | `PRD_S:FR-21`, `D-25` (`LP:FR-21`) | `AC-A08`, `AC-A09`, `AC-A10` | `EP-ADM-011`, `EP-ADM-012` | `services`, `audit_logs` |
| `ADM-012` | Antrean & tindak lanjut keluhan *(gated)* | `PRD_S:FR-20` (`LP:FR-20`) | `AC-A07`, `AC-A09` | `EP-SUP-003`, `EP-SUP-004` | `complaints`, `orders`, `users`, `audit_logs` |
| `ADM-013` | Daftar notifikasi Admin | `PRD_S:FR-24` (`LP:FR-24`) | `AC-I07` | `EP-NTF-001`, `EP-NTF-002` | `notifications` |
| `ADM-014` | Profil sesi & logout Admin | `PRD_S:§6.3.F` (`LP:FR-05`) | `AC-A01` | `EP-AUTH-008` | `users`, `user_sessions` |

---

## O. TBD dan Konflik

### O.1 Konflik dan Inkonsistensi Antardokumen

| No | Konflik / Inkonsistensi Sumber | Dampak pada Desain Website Admin | Status |
|---|---|---|---|
| 1 | **`PRD_S:AC-A10` vs `API_SPECIFICATION.md` (`EP-ADM-011`):** `AC-A10` menyebut Admin dapat *"menambah, mengubah, dan menonaktifkan layanan atau tarif"*, sedangkan `API_SPECIFICATION.md` hanya menyediakan `PATCH /admin/services/{id}` dan `PATCH /admin/pricing/{id}` karena layanan MVP dikunci ke Ojek dan Mobil (`TD-01`). | `ADM-011` hanya menampilkan edit status/nama dan tarif untuk Ojek & Mobil tanpa tombol *Tambah Layanan*. | **Dibatasi MVP (`TD-01`)** |
| 2 | **Celah Read Endpoint Layanan/Tarif (`EP-PRC-001` vs `EP-ADM-011/012`):** `EP-PRC-001` (`GET /services`) hanya mengizinkan `customer` & `driver` serta tidak mengembalikan kolom tarif, sehingga belum ada endpoint `GET` untuk mengisi nilai awal form `ADM-011`. | `ADM-011` tidak dapat memuat nilai tarif saat ini dari API hingga endpoint `GET /api/v1/admin/services` ditambahkan di `API_SPECIFICATION.md`. | **Celah API (`TBD TD-11`)** |
| 3 | **Celah Detail Pelanggan, Kendaraan Terpisah, Audit Log, & Support Config:** `API_SPECIFICATION.md` belum menyediakan `GET /admin/users/{id}`, filter `customerId`/`driverId` pada `EP-ADM-002`, `GET /admin/vehicles`, `GET /admin/audit-logs`, `GET /admin/me`, dan `PATCH /admin/support-configs` (meski `DESIGN_PELANGGAN.md` Lampiran E menyarankan Admin mengelola nomor dukungan/darurat `TD-22`). | Menu Audit Log, Manajemen Kendaraan terpisah, Manajemen Pengaturan Bantuan, dan riwayat order spesifik per user pada `ADM-004` ditahan agar tidak membuat kontrol mati (`R-24`, `R-26`). | **Celah API (`TBD TD-22`, `TD-36`)** |
| 4 | **`PRD_S:FR-20` (Keluhan) vs `AC-P11` (Bantuan) vs `TD-21`:** Penanganan keluhan Admin (`AC-A07`) jelas masuk cakupan Admin, tetapi sumber input keluhan (form in-app Pelanggan/Driver vs manual dari saluran Bantuan) masih `TBD` (`TD-21`, `PRD_S:D-24`). | Halaman Keluhan `ADM-012` dan metrik `openComplaints` ditandai *gated* sampai `TD-21` diputuskan. | **TBD (`TD-21`)** |
| 5 | **Laporan Bab IV vs Pemisahan Admin & Manajer (`TD-10`):** `Laporan Project.docx` Bab IV mencampur kewenangan manajemen perusahaan dengan penentuan tarif/promo/komisi, sementara arahan pemilik memisahkan Website Admin (operasional) dan Website Manajer (analisis *read-only* default). | `DESIGN_ADMIN.md` memblokir akses ke endpoint `/manager/*`, laporan analitik Manajer, serta promo/komisi. | **Confirmed Terpisah (`TD-10`)** |
| 6 | **`LP:FR-22` (Aktivitas Mencurigakan) pada `PRD_S:D-21` vs `EP-ADM-013`:** Status rilis MVP manual vs otomatis Fase 2 belum disepakati (`TD-32`) dan tabel `activity_flags` belum ada di `DATABASE.md`. | Halaman/menu aktivitas mencurigakan tidak dimasukkan ke navigasi aktif MVP (`EP-ADM-013` tetap `501`). | **TBD (`TD-32`)** |

### O.2 Daftar Keputusan `TBD` yang Memengaruhi Website Admin

| ID Keputusan | Halaman Terdampak | Keputusan yang Diperlukan | Dampak Jika Belum Disetujui | Rekomendasi Penyelesaian |
|---|---|---|---|---|
| **`TD-29` dan `PRD_S:D-16`** | Seluruh `ADM-002`..`012` | Matriks izin granular Admin (`admin.*.read/manage/decide`), pembagian sub-role Admin bila ada, dan kebijakan MFA Admin Web. | Seluruh mutasi dan sebagian endpoint baca Admin tetap tertahan di prinsip *default-deny*. | Tetapkan matriks permission final per modul pada `PRD_S:D-16` dan aktifkan MFA untuk akun Admin. |
| **`TD-09` (`PRD_S:D-08`)** | `ADM-001`, `ADM-014` | Mekanisme sesi web final (`HttpOnly; Secure; SameSite` cookie + CSRF vs token memori), masa berlaku sesi, dan lockout login. | Penyimpanan sesi & alur perpanjangan token React belum dapat dikunci ke produksi. | Terapkan cookie `HttpOnly; Secure; SameSite` dengan proteksi CSRF dan durasi sesi lebih ketat untuk Admin Web. |
| **`TD-27` (`PRD_S:D-20`)** | `ADM-006` (`EP-ADM-009`) | Penyedia private storage dokumen Driver dan mekanisme pengiriman (`binary stream` langsung vs *short-lived signed URL*) serta retensi dokumen. | Penampil pratinjau KTP/SIM/STNK di `ADM-006` masih menunggu kontrak format respons final. | Gunakan *binary stream* terotorisasi dengan `Cache-Control: no-store` atau *signed URL* berumur sangat singkat + audit wajib. |
| **`TD-36`** | `ADM-005`, `ADM-006` | Aturan verifikasi per kendaraan (`vehicleDecisions` di `EP-ADM-010`) dan kebutuhan endpoint daftar kendaraan terpisah. | Alur persetujuan kendaraan kedua bagi Driver multi-kendaraan belum dapat difinalkan. | Finalkan skema `vehicles` dan pertimbangkan `GET /admin/vehicles` jika volume verifikasi kendaraan tinggi. |
| **`TD-11` (`PRD_S:D-25`)** | `ADM-007`, `ADM-008`, `ADM-011` | Formula tarif Ojek & Mobil, aturan perubahan tarif oleh Admin, dan penyediaan endpoint `GET /admin/services`. | Panel ubah tarif pada `ADM-011` (`EP-ADM-012`) tetap terkunci dan tidak boleh diaktifkan. | Sahkan formula tarif dan tambahkan `GET /api/v1/admin/services` sebelum membuka halaman tarif. |
| **`TD-14` (`PRD_S:D-18`) [Release Gate]** | `ADM-002`, `ADM-010` | Mekanisme konfirmasi pelunasan Tunai dan apakah Admin memiliki peran penanganan sengketa pembayaran Tunai. | `ADM-010` hanya bersifat baca-saja dan seluruh status lunas Tunai tetap menunggu. | Pertahankan `ADM-010` baca-saja dan tetapkan SOP sengketa Tunai pada `TD-14`. |
| **`TD-21` (`PRD_S:D-24`)** | `ADM-002`, `ADM-012` | Sumber input keluhan (`EP-SUP-002` in-app vs input manual Admin dari saluran Bantuan) dan SLA penanganan. | Modul keluhan `ADM-012` belum dapat diputuskan apakah menerima tiket in-app atau input operator. | Pisahkan jelas Bantuan (`EP-SUP-001`) dari Keluhan (`EP-SUP-003/004`) dan kunci alur input sebelum Fase 1C. |
| **`TD-22` (`PRD_S:D-06`, `D-10`)** | Usulan Pengaturan Bantuan | Apakah Admin mengelola saluran Bantuan dan nomor darurat lewat Website Admin (`support_configs`). | Pengelolaan kontak Bantuan belum memiliki halaman dan endpoint Admin (`PATCH /admin/support-configs`). | Tambahkan endpoint `GET/PATCH /admin/support-configs` jika pengelola operasional bertugas mengubah nomor darurat tanpa deploy ulang. |
| **`TD-32` (`PRD_S:D-21`)** | Antrean `EP-ADM-013` | Cakupan `LP:FR-22` (pemantauan manual di MVP vs deteksi otomatis Fase 2) dan katalog sinyal mencurigakan. | Fitur pemantauan aktivitas mencurigakan tetap nonaktif (`501`). | Tunda UI `activity-flags` hingga katalog sinyal dan prosedur banding ditetapkan. |
| **`TD-07`, `TD-20`, `TD-35`** | `ADM-008`, tema web | Penyedia peta untuk panel tracking `ADM-008`, dukungan browser minimum, dan aset logo/nama resmi `[AppName]`. | Panel peta `ADM-008` memakai pembungkus `AppMapView` dengan placeholder logo `[LOGO]`. | Kunci penyedia peta bersama (`TD-07`) dan ekspor token desain Lampiran A ke paket web bersama. |

---

## P. Checklist Validasi dan Delivery Gate

### P.1 Checklist Validasi Spesifikasi Website Admin

| No | Kriteria Validasi | Status | Hasil Pemeriksaan |
|---|---|---|---|
| 1 | Semua halaman memiliki dasar kebutuhan pada `PRD_S`, `LP`, dan `TECHNICAL_PLAN.md` | **Lulus** | 14 halaman (`ADM-001`..`014`) terlacak lengkap pada Bagian N; modul tanpa endpoint (`Kendaraan terpisah`, `Audit Log`, `Pembatalan terpisah`) tidak dipaksakan menjadi menu kosong. |
| 2 | Tidak ada fungsi atau hak akses Manajer yang tercampur | **Lulus** | Bagian C, J, dan K memisahkan tegas operasional Admin (`/admin/*`) dari analitik/KPI/komisi/ekspor Manajer (`/manager/*`). |
| 3 | Hak akses sesuai `API_SPECIFICATION.md` dan `TECHNICAL_PLAN.md` §9.1 | **Lulus** | Mematuhi prinsip *default-deny* (`TD-29`); seluruh izin yang belum disetujui ditandai gated `TBD`. |
| 4 | Data sesuai `DATABASE.md` v0.1 tanpa mengarang kolom/tabel | **Lulus** | Seluruh tabel dan kolom (`users`, `drivers`, `vehicles`, `driver_documents`, `services`, `orders`, `payments`, `complaints`, `notifications`, `user_sessions`, `audit_logs`) sesuai `DATABASE.md`. |
| 5 | Seluruh endpoint sesuai `API_SPECIFICATION.md` v0.1 tanpa endpoint karangan | **Lulus** | Hanya memakai endpoint resmi `EP-AUTH-*`, `EP-ADM-001`..`012`, `EP-SUP-003/004`, `EP-HST-002`, `EP-LOC-002`, `EP-PAY-001`, `EP-NTF-001/002`; seluruh kekurangan endpoint dicatat jujur pada §I.2. |
| 6 | Desain visual konsisten dengan `DESIGN_PELANGGAN.md` dan `DESIGN_DRIVER.md` | **Lulus** | Mewarisi seluruh palet warna, kontras WCAG AA, tipografi Rubik, spacing basis 4, dan semantik status, serta menyesuaikan ergonomi desktop 12-kolom & tablet drawer sesuai `DP` Lampiran E. |
| 7 | Fitur sesuai CR-001 dan permission | Perlu validasi | Empat layanan resmi dan Promo termasuk scope; fase rilis, aturan baru, rating, chat dan pembayaran mengikuti keputusan masing-masing. |

### P.2 Antislop Delivery Gate (Mode `DURING`)

- **Hard Gate (`R-02`, `R-03`, `R-17`, `R-18`, `R-23`..`R-28`, `R-32`..`R-40`):**
  - `R-02`: 0 karakter em dash di seluruh dokumen `DESIGN_ADMIN.md`; kalimat Bahasa Indonesia alami dan *sentence case*.
  - `R-03`: Responsif desktop (`>= 1280 px`, `1024–1279 px`), tablet (`768–1023 px` drawer + scroll tabel terkendali), dan layar sempit (`< 768 px`), tanpa overflow horizontal.
  - `R-17`, `R-18`, `R-23`, `R-36`, `R-38`: Tidak ada angka statistik fiktif pada dashboard maupun tabel (wireframe memakai placeholder `[X]`, `[LOGO]`), tidak ada nama/testimoni buatan.
  - `R-24`, `R-26`: Tidak ada tautan sidebar mati atau tombol tanpa perilaku nyata; kontrol yang menunggu gate `TD-*` ditandai terkunci beserta alasannya.
  - `R-25`: Seluruh pasangan warna mengacu rasio kontras WCAG AA terhitung pada `DESIGN_PELANGGAN.md` §18.1.
  - `R-27`: Setiap halaman mendefinisikan Loading, Empty, Error, dan Offline state beserta aksi pemulihan.
  - `R-32`, `R-39`: Navigasi keyboard (`Tab`, `Enter`/`Space`, `Escape`), *focus trap* modal, fokus kembali ke pemicu drawer, `aria-expanded`, `cursor: pointer`/`not-allowed`, dan *skip link* terdokumentasi.
  - `R-35`: Karena keluaran tahap ini berupa spesifikasi desain (tanpa pembuatan kode React per Ketentuan §5.1), verifikasi build Vite (`npm run build`) dan *click-through* browser wajib dijalankan saat tahap implementasi `FrontEnd/Admin`.
- **Purpose-Gate, Liveliness, & Quality Locks:**
  - Dial `ENERGY 1 / RHYTHM 2 / MOTION 1` dan alasan satu baris (`R-31`) tercatat di Bagian D.
  - Bebas dari gradien dekoratif, emoji (`R-04`), glow berlebih (`R-13`), animasi loop berulang (`R-19`), dan template dashboard stat-card fiktif (`antislop-ui` §Default Dashboard Shell).

## CR-001 ? Operasi Empat Layanan dan Pengelolaan Promo (6 Desember 2026)

**Versi dokumen: 0.2.** Website Admin tetap React. Admin mengelola Promo, memantau transaksi empat layanan, dan menjalankan operasi merchant/menu hanya setelah prosesnya disahkan. Perubahan ini tidak memberi hak operasional kepada Manajer.

### Navigasi dan halaman tambahan

- **Promo:** daftar, detail, buat, ubah, aktifkan/nonaktifkan atau publikasikan sesuai status yang kelak disepakati; riwayat perubahan.
- **Katalog Makanan:** daftar merchant dan menu untuk pemantauan. Onboarding, pemilik data, status operasional, publikasi item, stok, dan perubahan harga TBD; tindakan tulis dinonaktifkan sampai disahkan.
- **Operasi Kirim:** antrean/detail order dengan filter DELIVERY, lokasi/status backend, dan detail kiriman yang diizinkan. Aturan barang, assignment, kendaraan, pembatalan/refund TBD.
- **Pesanan dan laporan:** filter OJEK, MOBIL, FOOD, DELIVERY; harga, Promo, pembayaran, status, dan sumber data berasal dari API.

### Promo Admin

Form Promo mewajibkan identitas/nama yang ditetapkan pemilik, periode mulai/akhir, ketentuan penggunaan, dan status publikasi. Eligibility, kode, jenis/nilai potongan, stacking, kuota, limit per Pelanggan, layanan sasaran, minimum transaksi, pembatalan/refund, dan fase rilis tetap TBD. Jangan mengarang nilai default.

Perubahan Promo mencatat aktor, waktu, nilai sebelum/sesudah, dan correlation ID ke audit log; alasan perubahan mengikuti kebijakan yang disahkan. Permission granular promo.read/promo.write/promo.publish belum ditetapkan; default-deny sampai matriks RBAC disetujui. Penghapusan permanen bukan aksi standar; redemption dan riwayat dipertahankan.

### Merchant, menu, makanan, dan kiriman

Admin perlu melihat merchant, menu, order Makanan, order Kirim, dan data terkait untuk pengawasan. Kemampuan buat/ubah/nonaktifkan, status merchant, penerimaan order, stok, dispatch, tipe kendaraan, dan bukti serah terima TBD. Sebelum keputusan ada, halaman hanya menampilkan data yang tersedia atau state kosong.

### Hak akses, audit, dan acceptance

- Admin melakukan tindakan dengan permission eksplisit; perubahan master dan Promo dicatat di audit_logs.
- Manajer tetap read-only dan tidak memakai route tulis Admin.
- AC-A12: Admin berizin mengelola Promo dengan validasi periode/ketentuan dan audit log.
- AC-A13: filter operasi memilah empat service code tanpa mengubah data.
- Operasi merchant/menu/Kirim dan fase aktivasi gated oleh keputusan CR-001.

## Riwayat Revisi

| Versi | Tanggal | Perubahan |
|---|---|---|
| 0.2 | 6 Desember 2026 | Menambahkan pengelolaan Promo, pemantauan empat layanan, kebutuhan operasi merchant/menu/Kirim dan audit; aturan operasional TBD. |

