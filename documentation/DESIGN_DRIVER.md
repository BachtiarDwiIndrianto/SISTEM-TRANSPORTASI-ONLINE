# DESIGN_DRIVER.md : Panduan Desain UI/UX Aplikasi Driver (Sistem Transportasi Online)

> **Addendum Design Freeze Final (9 Desember 2026):** baseline resmi adalah 18 screen Driver dari proyek Stitch yang ada, Design System Urban Prestige — Burnished Amber. Ikuti [Design Freeze Final](DESIGN_FREEZE_FINAL.md), [Master Feature List Final](MASTER_FEATURE_LIST_FINAL.md), dan [Feature-to-Screen Matrix Final](FEATURE_TO_SCREEN_MATRIX_FINAL.md). Addendum ini menggantikan hitungan layar/tema lama dan keputusan MVP yang bertentangan. Screen Driver untuk Makanan/Kirim dan pembayaran tidak dengan sendirinya membuktikan integrasi. Keputusan fitur tidak mengubah Technical Decision atau kontrak teknis.

**Pembacaan Desain (Design Read):** Aplikasi utilitas operasional mobile (Flutter Android) untuk mitra Driver aktif di jalan raya, mewarisi bahasa visual Material 3 berkejelasan tinggi dari `DESIGN_PELANGGAN.md`, dengan setelan dial **ENERGY 2 / RHYTHM 2 / MOTION 1**.

---

## A. Informasi Dokumen

| Atribut | Keterangan |
|---|---|
| **Nama Proyek** | Sistem Transportasi Online |
| **Nama Dokumen** | `DESIGN_DRIVER.md` |
| **Versi** | 0.3 (CR-001) |
| **Tanggal Revisi** | 6 Desember 2026 |
| **Status Dokumen** | **Draft untuk Ditinjau** *(belum final, belum diuji prototipe/kode, dan belum siap implementasi produksi sebelum keputusan `TBD` dan Release Gate disetujui)* |
| **Platform Target** | Flutter (Android Fase 1, portrait terkunci) |

### Dokumen Referensi dan Prioritas Sumber

1. **`documentation/TECHNICAL_PLAN.md` (v0.9, 6 Desember 2026)**: acuan utama arsitektur sistem, pembagian modul backend, state machine, siklus lokasi Driver, pemilihan kendaraan aktif, dan daftar keputusan teknis.
2. **`documentation/PRD_SistemTransportasiOnline.md` (v1.2.0; baseline pra-CR-001 v1.1.4, namespace `PRD_S:`)**: acceptance aktif draft, ruang lingkup Aplikasi Driver (Â§6.2), AC lama dan baru, serta register keputusan. CR-001 menetapkan empat layanan dan Promo dalam scope; fase dan operasi layanan baru tetap TBD.
3. **`documentation/DATABASE.md` (v0.2, 6 Desember 2026)**: acuan rancangan entitas, kolom, batasan dan status Proposed/TBD.
4. **`documentation/API_SPECIFICATION.md` (v0.2, 6 Desember 2026)**: acuan kontrak API lama dan rancangan CR-001, envelope respons/error, validasi dan gate endpoint.
5. **`documentation/DESIGN_PELANGGAN.md` (v3.4.0, `DP:`)**: acuan identitas visual bersama, token desain, aturan kontras WCAG AA dan Flutter.
6. **`documentation/Laporan Project.docx` (12 November 2026, `LP:`)** : sumber utama kebutuhan sistem awal (`LP:FR-01`..`FR-24`, `LP:NFR-01`..`NFR-13`) dan skenario alternatif.
7. `PRD.md` v1.0 (`PRD1:`), bila artefaknya tersedia, merupakan referensi sekunder crosswalk.

### Riwayat Revisi

| Versi | Tanggal | Ringkasan Perubahan |
|---|---|---|
| `0.1` | 4 Desember 2026 | Draft awal struktur 18 screen, design system warisan, user flow, dan traceability matrix. |
| `0.2` | 4 Desember 2026 | Audit menyeluruh terhadap seluruh dokumen sumber: pemetaan eksplisit 24 kandidat screen, perincian komponen Card/Dialog/AppBar/Offline, penambahan wireframe onboarding & tab utama, pemisahan 10 status UI sesuai prompt, identifikasi 9 konflik antardokumen (termasuk celah `EP-HST-002` info Pelanggan, ketiadaan endpoint edit profil Driver, pemilihan `vehicleId` lewat `EP-DRV-003`, dan aturan STNK multi-kendaraan), serta pembersihan penuh kepatuhan `antislop` mode `DURING`. |

---

## B. Gambaran Aplikasi Driver

### B.1 Tujuan Aplikasi
Aplikasi Driver merupakan aplikasi Flutter Android tersendiri yang membantu mitra pengemudi mengelola kesiapan kerja, mengunggah dokumen verifikasi, mengatur status ketersediaan Online/Offline beserta kendaraan aktif, merespons tawaran pesanan masuk, menavigasi penjemputan hingga penyelesaian perjalanan, mengirim posisi GPS berkala, serta meninjau riwayat pekerjaan, informasi pembayaran Tunai, dan ringkasan pendapatan.

### B.2 Pengguna Utama
Mitra Pengemudi (Driver) yang menerima penugasan empat layanan resmi Ojek, Mobil, Makanan, dan Kirim sesuai kemampuan/assignment yang dikonfigurasi. Pemetaan kendaraan untuk Kirim dan operasi layanan Makanan tetap TBD. Aplikasi ini terpisah penuh dari Aplikasi Pelanggan (Flutter Android), Website Admin (React Web), dan Website Manajer (React Web).

### B.3 Ruang Lingkup Produk CR-001
- **Autentikasi dan Pengelolaan Sesi:** Registrasi akun ber-role `driver` (`EP-AUTH-001`), verifikasi OTP (`EP-AUTH-002`, `EP-AUTH-003`), masuk akun (`EP-AUTH-004`), pembaruan access token (`EP-AUTH-005`), pemulihan kata sandi (`EP-AUTH-006`, `EP-AUTH-007`), dan keluar akun (`EP-AUTH-008`).
- **Onboarding dan Verifikasi Mitra:** Inisialisasi profil operasional Driver (`EP-DRV-001`), pendaftaran serta daftar kendaraan Ojek/Mobil (`EP-VEH-001`, `EP-VEH-002`, `EP-PRC-001`), unggah dan unggah ulang dokumen `KTP`, `SIM`, `STNK` (`EP-DRV-004`), serta pemantauan status verifikasi dan alasan penolakan Admin (`EP-DRV-005`).
- **Beranda Operasional dan Ketersediaan:** Perubahan status `ONLINE`/`OFFLINE` bersama pemilihan kendaraan aktif (`EP-DRV-003`, khusus Driver `APPROVED`), pengiriman lokasi GPS berkala (`EP-LOC-001`), pemulihan order aktif (`EP-HST-001`), dan kotak masuk notifikasi in-app (`EP-NTF-001`, `EP-NTF-002`).
- **Penerimaan dan Pelaksanaan Perjalanan:** Pemantauan tawaran pesanan masuk (`EP-MTC-001`), klaim atomik atau penolakan (`EP-MTC-002`, `EP-MTC-003`), transisi status perjalanan (`EP-TRP-001`: `START_PICKUP`, opsional `DRIVER_ARRIVED` [TBD `PRD_S:D-23`], `START_TRIP`, `COMPLETE_TRIP`), pembatalan kondisional (`EP-CNC-001` gated `TD-13`), dan akses Bantuan (`EP-SUP-001`).
- **Penyelesaian, Pembayaran Tunai, Riwayat, dan Pendapatan:** Ringkasan selesai & status pembayaran Tunai terpisah (`EP-HST-002`, `EP-PAY-001`; konfirmasi lunas `EP-PAY-002` diblokir hingga `TD-14`), daftar & detail riwayat (`EP-HST-001`, `EP-HST-002`), dan tampilan pendapatan (`EP-ERN-001`; komisi & pendapatan bersih final diblokir hingga `TD-15`).

### B.4 Fitur dan keputusan yang belum ditetapkan
- Layanan pengantaran makanan, pengiriman barang, belanja, pulsa, dan tiket (`PRD_S:Â§4.2`).
- Pembayaran non-tunai, dompet digital/saldo Driver, top-up, kartu, dan Payment Gateway / Midtrans (`TD-34`).
- Promo, voucher, insentif/bonus, area permintaan tinggi (*heatmap*), serta rating dan ulasan (`PRD_S:FR-19`, `DP:D-15`).
- Chat internal Pelanggan dan Driver (`DP:D-04`), tombol SOS lanjutan, dan bagikan perjalanan (`PRD_S:Â§4.2`).
- Pengajuan keluhan in-app oleh Driver (`EP-SUP-002` ditandai `TBD PRD_S:D-24` / `TD-21`).
- Penggantian Driver di tengah perjalanan (`LP` Alt #7) dan perubahan tujuan aktif (`LP` Alt #10, `TD-30`).
- Dukungan platform iOS (`TD-20`) dan tema gelap sebelum diverifikasi kontrasnya (`DP:D-10`).

### B.5 Hubungan dengan Backend dan Aplikasi Lain
- Aplikasi Driver berkomunikasi eksklusif via **HTTPS REST/JSON** ke satu backend Node.js + Express.js (`/api/v1`), tanpa akses langsung ke MySQL.
- Status verifikasi Driver ditetapkan Admin melalui Website Admin (`EP-ADM-010`) sebelum Driver dapat mengaktifkan mode `ONLINE`.
- Perubahan status order (`EP-MTC-002`, `EP-TRP-001`) dan pembaruan lokasi GPS (`EP-LOC-001`) oleh Driver langsung dibaca Aplikasi Pelanggan (`EP-HST-002`, `EP-LOC-002`) dan Website Admin (`EP-ADM-001`, `EP-ADM-002`), serta menjadi sumber data agregasi baca-saja Website Manajer (`EP-MGR-001`, `EP-MGR-002`).

---

## C. Karakteristik Pengguna dan Konteks Lapangan

Driver mengoperasikan smartphone Android dalam kondisi kerja bergerak: di bawah sinar matahari terik, di atas kendaraan yang bergetar, dengan waktu respons terbatas saat tawaran masuk, serta kerap menggunakan satu tangan atau mengenakan sarung tangan saat berhenti di tepi jalan.

| Kebutuhan Lapangan | Prinsip Desain UI/UX yang Diterapkan |
|---|---|
| **Keterbacaan di luar ruangan** | Permukaan dominan putih `#FFFFFF` dengan teks gelap `#1F1F1F` (rasio kontras 16,48:1) dan teks sekunder `#5F6672` (5,78:1), tanpa teks abu-abu pudar; angka jarak, waktu, dan nominal memakai `FontFeature.tabularFigures` atau rata kanan kolom tetap. |
| **Jangkauan ibu jari dan target sentuh besar** | Aksi utama diletakkan di 40% bagian bawah layar (persistent bottom sheet / sticky CTA). Target sentuh standar minimum **48 x 48 dp**, sedangkan tombol aksi operasional jalan raya (Online/Offline, Terima/Tolak tawaran, Menuju Jemput, Mulai/Selesaikan Perjalanan) memakai tinggi minimum **56 dp** (`[Proposed Driver]`). |
| **Alur kerja singkat dan fokus satu keputusan** | Maksimal satu tombol `primary` per layar. Modal tawaran masuk menyatukan layanan, jarak ke jemput, alamat jemput, alamat tujuan, perkiraan biaya, dan timer dalam satu kartu agar Driver tidak perlu membuka layar detail terpisah sebelum waktu habis. |
| **Status pesanan dan langkah berikutnya selalu jelas** | Setiap status memakai kombinasi Warna + Ikon + Teks Bahasa Indonesia baku, dilengkapi judul status besar (`headlineSmall`) dan instruksi aksi berikutnya. |
| **Konfirmasi untuk tindakan berisiko** | Tindakan yang sulit dibatalkan (`COMPLETE_TRIP`, `START_TRIP` opsional, pembatalan order `EP-CNC-001`, dan keluar akun `EP-AUTH-008`) dilindungi dialog konfirmasi agar tidak terpicu karena sentuhan tidak sengaja. |

---

## D. Design System

Aplikasi Driver **mewarisi seluruh token identitas visual** dari `DESIGN_PELANGGAN.md` (Lampiran A) agar paket Flutter `design_system` (`DP:D-11`) dapat dipakai bersama tanpa mengubah nilai token yang sudah ada. Kebutuhan khusus Driver yang belum ada pada dokumen Pelanggan ditandai **`[Proposed Driver]`**.

### D.1 Deklarasi Dials dan Alasan Desain (`R-31` dan Part 3)
- **ENERGY 2 (Balanced):** Warna identitas `brand` `#00AA13` dipakai terbatas pada app bar Beranda dan garis rute tujuan, sementara `primary` `#008A10` dipakai untuk CTA agar memenuhi kontras AA di bawah cahaya terang.
- **RHYTHM 2 (Consistent with deliberate variation):** Layar kerja jalan raya (Beranda, Penjemputan, Perjalanan) memakai komposisi peta penuh + bottom sheet persisten untuk orientasi ruang, sedangkan layar registrasi dokumen, riwayat, pendapatan, dan akun memakai komposisi daftar vertikal/formulir agar mudah dipindai saat berhenti.
- **MOTION 1 (Restrained and functional):** Hanya memakai transisi fungsional (`motion-fast` 100 ms untuk ripple/warna, `motion-base` 200 ms untuk chip/switch, `motion-slow` 300 ms untuk sheet/transisi rute, `motion-map` 500 ms untuk kamera peta). Seluruh animasi menghormati `MediaQuery.disableAnimations`, dan **tidak ada animasi berulang atau *pulsing* dekoratif** (`R-19`).

### D.2 Palet Warna (Utama, Sekunder, Netral, dan Status)

Sesuai `R-29` dan `DP Â§4.6`, setiap layar non-grid membatasi penggunaan aktif pada 2 warna inti (`brand`/`primary` + netral) dan maksimal 1 warna aksen fungsional. Tema gelap belum diaktifkan di Fase 1 (ditandai `TBD` pada Bagian O).

| Kategori | Token | HEX | Peran pada Aplikasi Driver | Kontras WCAG AA | Alasan Penggunaan (`R-31`) |
|---|---|---|---|---|---|
| Utama (Identitas) | `brand` | `#00AA13` | App bar Beranda Driver (judul besar `>= 24 sp` atau grafis), rute peta ke tujuan, indikator tab aktif 3 dp, ikon layanan `>= 24 dp` | 3,11:1 vs putih (grafis/teks besar saja) | Menjaga kesatuan merek dengan Aplikasi Pelanggan tanpa menurunkan keterbacaan teks kecil. |
| Utama (Interaktif) | `primary` | `#008A10` | Latar tombol CTA utama (teks putih), link teks hijau, switch `ONLINE` aktif, ring fokus 2 dp | **4,52:1** vs putih (Lulus AA) | Memenuhi batas kontras teks normal 4,5:1 di atas tombol saat dipakai di luar ruangan. |
| Utama (Interaktif) | `primary-pressed` | `#007D0E` | State tekan tombol CTA utama | **5,33:1** vs putih | Memberi konfirmasi visual jelas saat tombol ditekan dengan jari/sarung tangan. |
| Utama (Container) | `primary-container` | `#E3F7E5` | Latar kartu/chip status `ONLINE`, `APPROVED`, `COMPLETED`, item kendaraan terpilih, `ActiveOrderBanner` | **14,68:1** (`text-primary` di atasnya) | Menandai status aktif secara tenang; teks di atasnya wajib memakai `text-primary` (bukan `primary`). |
| Utama (On-Color) | `on-primary` | `#FFFFFF` | Teks dan ikon di atas `primary`, `accent-blue-strong`, `error`, `inverse-surface` | Sesuai pasangan latar | Menjamin kontras maksimal di atas permukaan aksi solid. |
| Netral | `background` / `surface` | `#FFFFFF` | Latar layar, kartu, bottom sheet, dialog, `AppBottomNav` | Dasar | Meminimalkan pantulan dan menjaga kontras teks tertinggi di layar ponsel. |
| Netral | `surface-variant` | `#F3F4F6` | Latar status `OFFLINE`, chip netral, latar field disabled | **5,26:1** (`text-secondary` di atasnya) | Membedakan elemen pasif/netral dari area putih tanpa menambah bayangan. |
| Netral (Teks) | `text-primary` | `#1F1F1F` | Judul layar, alamat jemput/tujuan, nominal biaya, status utama | **16,48:1** vs putih | Memudahkan pemindaian cepat dalam sekali lirik. |
| Netral (Teks) | `text-secondary` | `#5F6672` | Sub-judul, label input, caption waktu/jarak, label tab nonaktif | **5,78:1** vs putih | Menjaga hierarki sekunder tetap lulus AA (>= 4,5:1). |
| Netral (Disabled) | `text-disabled` | `#9CA3AF` | Teks dan ikon elemen nonaktif (*disabled*) | 2,54:1 (dikecualikan WCAG untuk disabled) | Membedakan kontrol yang sedang terkunci (mis. tombol Online sebelum disetujui). |
| Netral (Garis) | `outline` / `outline-subtle` | `#8A9099` / `#E5E7EB` | Border input aktif (`outline` 3,22:1) / border kartu statis & latar tombol disabled (`outline-subtle`) | `outline` >= 3:1 (Lulus non-teks) | Memisahkan batas komponen di atas latar putih secara tegas. |
| Netral (Pemisah) | `divider` | `#ECECEC` | Garis pemisah inset antar baris pada daftar | Dekoratif | Mengelompokkan baris Akun/Riwayat tanpa garis berat. |
| Sekunder (Peta) | `accent-orange` | `#F26B1D` | Pin titik penjemputan dan rute menuju jemput (diberi outline putih 2 dp pada marker) | 3,05:1 (grafis) | Membedakan fase penjemputan dari fase pengantaran (`brand`). |
| Status (Info) | `accent-blue-strong` / `info-container` | `#0A7EA4` / `#DDF2F8` | `InfoStrip` informasi perjalanan / chip status `ACCEPTED`, `DRIVER_EN_ROUTE`, `IN_TRIP` | **4,63:1** (putih di atas `#0A7EA4`); `text-primary` di atas `#DDF2F8` | Membedakan informasi status proses aktif dari tombol CTA hijau. |
| Status (Peringatan) | `warning` / `warning-container` | `#8A5A00` / `#FFF4D6` | Strip offline, peringatan izin lokasi/GPS mati, status `PENDING`/`UNDER_REVIEW`, notice gate `TD-14`/`TD-15` | **5,41:1** (`warning` di atas container) | Menarik perhatian pada syarat yang belum terpenuhi tanpa kesan error fatal. |
| Status (Error/Bahaya) | `error` / `error-container` / `on-error-container` | `#D32F2F` / `#FDE3E6` / `#B3261E` | Tombol Tolak/Batalkan pesanan, error validasi input, status `REJECTED`, badge notifikasi | **4,98:1** (putih di atas `#D32F2F`); **5,39:1** (`#B3261E` di atas container) | Memisahkan aksi destruktif dan penolakan verifikasi secara tegas. |
| Feedback | `inverse-surface` / `inverse-on-surface` | `#1F1F1F` / `#FFFFFF` | Snackbar konfirmasi aksi dan pesan error singkat | **16,48:1** | Memastikan notifikasi sementara tetap terbaca di atas peta maupun daftar. |

### D.3 Typography dan Ukuran Teks (`DESIGN_PELANGGAN.md` Â§5)
- **Font Utama:** **Rubik** (Regular 400, Medium 500, SemiBold 600, Bold 700), dibundel langsung di `assets/fonts/` tanpa unduhan jaringan. Alternatif fallback sesuai `DP:D-08`: Inter / Roboto. Alasan (`R-06`): huruf humanis-geometris terbuka menjaga kejelasan angka nominal, plat nomor, dan nama jalan pada ukuran ponsel sempit.
- **Skala Teks (`TextTheme` Material 3):**

| Token M3 | Ukuran (sp) | Weight | Line Height (sp) | Rasio `height` | Letter Spacing (dp) | Penggunaan pada Aplikasi Driver |
|---|---|---|---|---|---|---|
| `displayMedium` | 36 | 700 | 40 | 1,11 | -0,5 | Hitung mundur tawaran masuk (`XX dtk`), angka ringkasan utama pendapatan |
| `headlineSmall` | 24 | 700 | 32 | 1,33 | 0 | Judul status utama di sheet ("Kamu sedang Online", "Menuju titik jemput", "Dalam perjalanan") |
| `titleLarge` | 18 | 600 | 24 | 1,33 | 0 | Judul App Bar layar detail, judul modal sheet, judul dialog konfirmasi |
| `titleMedium` | 16 | 600 | 22 | 1,38 | 0 | Nama Pelanggan pada trip aktif, jarak & perkiraan biaya utama, judul seksi |
| `titleSmall` | 14 | 600 | 20 | 1,43 | 0,1 | Alamat ringkas jemput/tujuan, chip plat nomor, judul tile daftar |
| `bodyLarge` | 16 | 400 | 24 | 1,50 | 0 | Catatan alasan penolakan verifikasi Admin (`verificationNote`) |
| `bodyMedium` | 14 | 400 | 20 | 1,43 | 0,1 | Isi dialog, deskripsi status, teks input formulir |
| `bodySmall` | 12 | 400 | 16 | 1,33 | 0,2 | Sub-info jarak/waktu, timestamp lokasi GPS terakhir, pesan helper/error |
| `labelLarge` | 14 | 600 | 20 | 1,43 | 0,1 | Teks seluruh tombol CTA (`minimumSize`, boleh membungkus 2 baris) |
| `labelMedium` | 12 | 500 | 16 | 1,33 | 0,2 | Label status chip, chip kendaraan aktif, isi `InfoStrip` |
| `labelSmall` | 11 | 500 | 16 | 1,45 | 0,3 | Label Bottom Navigation, badge angka notifikasi (minimum absolut 11 sp) |

- **Aturan Keterbacaan:** Seluruh teks mendukung scaling sistem hingga **200%** (`MediaQuery.textScalerOf`). Angka tarif, jarak, ETA, dan detik hitung mundur memakai `FontFeature.tabularFigures` (dengan fallback rata kanan kolom tetap jika file font tidak mendukung `tnum`, sesuai `DP:D-08`).

### D.4 Spacing, Border Radius, Elevation, dan Shadow (`DESIGN_PELANGGAN.md` Â§6, Â§8, Â§9)
- **Spacing (Basis 4 dp):** `space-xs` (4 dp: jarak ikon ke label kecil), `space-sm` (8 dp: jarak antar target/elemen dalam kartu), `space-md` (12 dp: gap antar item daftar/kartu), `space-lg` (16 dp: margin horizontal layar & padding standar kartu), `space-xl` (24 dp: jarak antar seksi), `space-xxl` (32 dp: jarak antar blok besar), `space-xxxl` (48 dp: ruang kosong/hero). Alasan (`R-31`): skala 4 dp mencegah kepadatan berlebih pada kartu info perjalanan dan formulir dokumen.
- **Border Radius:** `radius-xs` (4 dp: tag ringkas), `radius-sm` (8 dp: chip plat nomor), `radius-md` (12 dp: tile ikon 48 dp, input form, kotak OTP, snackbar), `radius-lg` (16 dp: tile 56 dp, kartu kendaraan/dokumen/riwayat, banner), `radius-xl` (24 dp: sudut atas bottom sheet dan dialog), `radius-pill` (999 dp: seluruh tombol utama/sekunder, chip status, toggle Online/Offline, `InfoStrip`), `radius-full` (50%: avatar inisial, tombol ikon bulat). Alasan (`R-11`): pembedaan radius memisahkan wadah input (`12 dp`), kartu data (`16 dp`), dan kontrol aksi (`pill`).
- **Elevation dan Shadow (`BoxShadow` warna `#000000`):**
  - `elevation-0`: Latar layar, list item datar, serta dialog dan modal bottom sheet (pemisah memakai `scrim` `#000000` @ 40%, *surface tint* dimatikan).
  - `elevation-1`: Alpha 6%, blur 8, offset `(0, 2)` + border wajib 1 dp `outline-subtle` untuk kartu putih di atas latar putih.
  - `elevation-2`: Alpha 8%, blur 16, offset `(0, 4)` untuk tombol kontrol peta mengambang (`Lokasiku`, `Bantuan`, tombol kembali di peta).
  - `elevation-3`: Alpha 10%, blur 24, offset `(0, -4)` untuk persistent bottom sheet di atas peta dan `AppBottomNav`.
  - Alasan (`R-12`): bayangan dibatasi sebagai penanda lapisan mengambang di atas peta/navigasi, bukan dekorasi setiap komponen.

### D.5 Iconography (`DESIGN_PELANGGAN.md` Â§10)
- **Set Ikon:** Material Symbols **Rounded** (weight 400), monokrom, stroke konsisten. Alasan (`R-04`): mempertahankan satu keluarga ikon lintas Pelanggan dan Driver serta tidak memakai emoji dekoratif pada judul, tombol, atau badge.
- **Ukuran:** 16 dp (inline error, chevron, ikon chip), 20 dp (dalam input, chip Bantuan), 24 dp (ikon app bar, tab navigasi, list tile), 32 dp (ikon layanan Ojek/Mobil di dalam tile 56 dp, ikon empty state ringkas).
- **Tab Aktif:** Ikon filled warna `primary`.
- **Aksesibilitas:** Setiap ikon bermakna wajib memiliki `semanticLabel`; ikon murni pendamping teks di-exclude dari semantics.

### D.6 Button dan Input
- **Button (`DESIGN_PELANGGAN.md` Â§11 + Ekstensi Driver):**
  - **`AppPrimaryButton`:** `radius-pill`, latar `primary` `#008A10`, teks `on-primary` `#FFFFFF`, tinggi minimum **48 dp** untuk form/konfirmasi standar.
  - **`AppPrimaryButton` Jalan Raya `[Proposed Driver]`:** Varian tinggi minimum **56 dp** (`minimumSize`, bukan `fixedSize`) khusus untuk tombol keputusan cepat saat berkendara/berhenti (`Aktifkan Online`, `Terima Pesanan`, `Menuju Titik Jemput`, `Sudah Tiba di Titik Jemput`, `Mulai Perjalanan`, `Selesaikan Perjalanan`).
  - **`AppSecondaryButton` (Outlined):** `radius-pill`, latar putih, border 1,5 dp `primary` (atau `error` `#D32F2F` untuk tombol `Tolak` dan `Batalkan pesanan`), tinggi minimum 48 dp (atau **56 dp** `[Proposed Driver]` untuk tombol `Tolak` pada modal tawaran masuk dan `Matikan Online`).
  - **`AppTextButton` & `AppIconButton`:** Area sentuh minimum **48 x 48 dp** dengan jarak antar target `>= 8 dp`.
  - **State Tombol:** Pressed (`primary-pressed` + ripple), Focused (ring 2 dp `primary` offset 2 dp), Disabled (latar `outline-subtle`, teks `text-disabled`), Loading (spinner putih 20 dp di dalam tombol, lebar tetap, terkunci dari klik ganda).
- **Input (`DESIGN_PELANGGAN.md` Â§12 + Ekstensi Driver):**
  - **`AppTextField`:** Outlined `radius-md`, tinggi minimum **56 dp**, border 1 dp `outline` `#8A9099` (fokus 2 dp `primary`, error 2 dp `error` + ikon 16 dp + teks `error`), label selalu tampil (tidak hanya mengandalkan placeholder, `R-39`).
  - **OtpField:** Deretan kotak terpisah minimum 48 x 56 dp, radius-md, gap space-sm (8 dp). Jumlah kotak/digit OTP masih OPEN/TBD; Owner Decision Record Revision 9 tidak menetapkan digit count.
  - **`DocumentUploadTile` `[Proposed Driver]`:** Komponen kartu unggah dokumen (`KTP`, `SIM`, `STNK`) berukuran penuh lebar konten, `radius-lg`, padding `space-lg`, berisi label jenis dokumen, `AppTextField` nomor dokumen, tombol/area pilih berkas (kamera/galeri/PDF) dengan target sentuh `>= 48 dp`, pratinjau nama berkas/thumbnail lokal, badge status verifikasi (`PENDING` `warning-container`, `APPROVED` `primary-container`, `REJECTED` `error-container`), dan pesan `adminNote` bila ditolak.

### D.7 Card dan Dialog
- **Card (`DESIGN_PELANGGAN.md` Â§13 + Ekstensi Driver):**
  - Aturan dasar: latar `surface` `#FFFFFF`, `radius-lg` (16 dp), padding `space-lg` (16 dp), border 1 dp `outline-subtle` + `elevation-1`.
  - Komponen bersama yang dipakai ulang: `ActiveOrderBanner`, `PriceSummary`, `PaymentMethodTile`, `PaymentStatusChip`, `OrderStatusChip`, `InfoListTile`, `InfoStrip`, `SectionHeader`, `AppAvatar` (inisial netral tanpa foto fiktif, `R-23`).
  - Komponen kartu khusus Driver `[Proposed Driver]`:
    - `AvailabilityStatusCard`: kartu/panel di bottom sheet Beranda berisi chip status `OFFLINE`/`ONLINE`, pemilih kendaraan aktif (`serviceCode` + `plateNumber`), dan CTA 56 dp Online/Offline.
    - `IncomingOfferSheet`: modal sheet tawaran pesanan dengan timer deterministik `expiresAt`, detail jarak ke jemput, alamat jemput/tujuan, perkiraan biaya Tunai, serta tombol `Tolak` & `Terima Pesanan` berdampingan (otomatis menumpuk vertikal pada lebar sempit/font scale 200%).
    - `VehicleSelectTile`: baris kartu kendaraan mirip `VehicleOptionTile` (ikon layanan `Ojek`/`Mobil` 48 dp, merek/model, chip plat nomor `radius-sm`, badge `verificationStatus`, border 1,5 dp `primary` + centang 20 dp saat dipilih aktif).
    - `TripCustomerCard`: varian minimal dari `DriverCard` yang menampilkan inisial avatar 48 dp, nama tampilan Pelanggan (`titleMedium`), dan slot kondisional tombol telepon (tersembunyi/nonaktif sampai `TD-22` & skema API `EP-HST-002` disetujui).
- **Dialog (`DESIGN_PELANGGAN.md` Â§21.3):**
  - Latar `surface` `#FFFFFF`, `radius-xl` (24 dp), padding `space-xl` (24 dp), `elevation: 0` di atas `scrim` 40% (`#000000`).
  - Judul `titleLarge` (maks. 2 baris), isi `bodyMedium`, dua tombol aksi rata kanan bawah (atau menumpuk penuh pada scale 200%): tombol netral **"Kembali"** di kiri (fokus awal, `R-32`) dan tombol konfirmasi di kanan (warna `error` untuk `Ya, batalkan` dan `Ya, keluar`; warna `primary` untuk `Ya, mulai` dan `Ya, selesaikan`). Dapat ditutup dengan tombol *back* / `Escape` tanpa mengeksekusi aksi destruktif.

### D.8 Bottom Navigation dan App Bar
- **Bottom Navigation (`AppBottomNav`, `DESIGN_PELANGGAN.md` Â§16):**
  - Tinggi minimum **64 dp** + inset gestur bawah (`MediaQuery.viewPaddingOf(context).bottom`), tumbuh otomatis saat text scaling 200%.
  - Latar `surface` `#FFFFFF`, `elevation-3`.
  - Tiap tab memiliki ikon 24 dp (outline saat nonaktif, filled saat aktif) + label `labelSmall` selalu tampil; warna aktif `primary` `#008A10` + indikator garis atas **3 dp x 40 dp** `brand` `#00AA13` `radius-pill`; warna nonaktif `text-secondary` `#5F6672`. Area sentuh per tab `>= 48 dp` tinggi x (lebar layar / 4).
- **App Bar (`DESIGN_PELANGGAN.md` Â§15):**
  - **App Bar Beranda Driver (`SCR-DRV-008`):** Tinggi minimum **64 dp** + inset status bar; latar `brand` `#00AA13`; berisi sapaan/identitas ringkas Driver (`titleLarge` putih >= 18,7 sp Bold / atau 24 sp agar memenuhi kontras teks besar di atas `#00AA13`, atau pill status putih `surface` dengan teks `text-primary`) dan ikon notifikasi kanan (`AppIconButton` putih/terang dengan `NotificationBadge`).
  - **App Bar Peta (`SCR-DRV-010`, `011`):** Tanpa bar penuh agar peta maksimal; tombol bulat kembali mengambang kiri atas (`elevation-2`, 48 dp sentuh) dan chip pill **"Bantuan"** mengambang kanan atas (`surface`, `text-primary`, ikon 20 dp + `labelMedium`, `elevation-2`, 48 dp sentuh).
  - **App Bar Standar (`SCR-DRV-003`..`007`, `013`..`018`):** Tinggi minimum 64 dp + status bar, latar `surface` `#FFFFFF`, judul `titleLarge` `text-primary` rata kiri, ikon kembali 24 dp (`48 dp` sentuh), `elevation-0` (beralih ke `elevation-1` saat konten digulir).

### D.9 Loading, Empty, Error, dan Offline State (`R-27`, `DP Â§21.4`)
- **Loading State:**
  - Daftar (`Riwayat`, `Pendapatan`, `Notifikasi`, `Kendaraan`, `Dokumen`) dan kartu profil memakai **Skeleton Shimmer** (`skeleton-base` `#EEF0F2` -> `skeleton-highlight` `#F8F9FA`, siklus 1,2 detik; statis bila `MediaQuery.disableAnimations` aktif) yang meniru bentuk kartu data, disertai semantics *"Memuat [nama data]..."*.
  - Aksi tombol tunggal memakai spinner 20 dp di dalam tombol agar tata letak tidak melompat.
- **Empty State:**
  - Wajib menyebut **alasan kosong dan langkah berikutnya** (bukan sekadar "Tidak ada data", `antislop-ui` Â§Placeholder). Memakai ikon/ilustrasi terhubung produk 32â€“120 dp (bukan ilustrasi stok acak, `R-22`), judul `titleMedium`, deskripsi `bodyMedium` `text-secondary`, dan satu CTA aksi yang relevan (mis. *"Belum ada riwayat pesanan. Aktifkan status Online di Beranda untuk mulai menerima pesanan."* + tombol *"Ke Beranda"*).
- **Error State:**
  - Menampilkan ikon kesalahan `error`, penjelasan penyebab dalam Bahasa Indonesia yang jelas tanpa menyalahkan pengguna (mis. *"Gagal memuat riwayat pesanan. Periksa koneksi internet Anda."*), dan tombol *"Coba lagi"* (`48 dp`).
- **Offline State:**
  - Menampilkan `InfoStrip` berlatar `warning-container` `#FFF4D6` dengan ikon + teks `warning` `#8A5A00` (*"Koneksi terputus. Menampilkan data terakhir."*) tepat di bawah App Bar tanpa menghapus data cache terakhir yang valid. Tombol mutasi status perjalanan/order tidak mengklaim sukses secara lokal saat offline.

### D.10 Pemetaan Paket `design_system` vs Usulan Khusus Driver
Seluruh token warna, tipografi, spacing, radius, elevasi, ikonografi, serta widget inti (`AppPrimaryButton`, `AppSecondaryButton`, `AppTextButton`, `AppIconButton`, `AppChip`, `AppTextField`, `OtpField`, `InfoListTile`, `InfoStrip`, `ActiveOrderBanner`, `PriceSummary`, `PaymentMethodTile`, `PaymentStatusChip`, `OrderStatusChip`, `AppBottomNav`, `AppBottomSheet`, `AppDialog`, `AppSnackbar`, `NotificationBadge`, `EmptyState`, `ErrorState`, `SkeletonBox`, `HelpSheet`, `AppMapView`, `MapMarker`) dipakai bersama dalam paket `design_system` (`DP:D-11`). Komponen baru khusus Driver (`DocumentUploadTile`, `AvailabilityStatusCard`, `IncomingOfferSheet`, `VehicleSelectTile`, `TripCustomerCard`, serta varian tinggi minimum 56 dp pada tombol aksi jalan raya) ditandai **`[Proposed Driver]`** untuk ditinjau bersama tim Flutter Pelanggan.

---

## E. Struktur Navigasi

### E.1 Keputusan Pola Navigasi: Pemisahan Shell Utama dan Layar Tugas

Aplikasi Driver menerapkan pola **navigasi hibrid dua lapis**:

1. **Shell Utama dengan Bottom Navigation (4 Tab) untuk Driver `APPROVED` Saat Tidak Dalam Tugas Aktif:**
   - **Tab 1: Beranda** (`SCR-DRV-008`) : Pusat kendali ketersediaan (`ONLINE`/`OFFLINE`), pemilihan kendaraan aktif, peta lokasi terkini, `ActiveOrderBanner` (jika ada trip berjalan), dan ringkasan bruto hari ini.
   - **Tab 2: Riwayat** (`SCR-DRV-013`) : Daftar pesanan yang pernah ditangani (`COMPLETED`, `CANCELLED`) dengan filter status dan akses ke detail (`SCR-DRV-014`).
   - **Tab 3: Pendapatan** (`SCR-DRV-015`) : Ringkasan bruto dan rincian per pesanan per periode (`EP-ERN-001`, gated `TD-15`).
   - **Tab 4: Akun** (`SCR-DRV-016`) : Identitas profil, status verifikasi dokumen (`SCR-DRV-007`), daftar kendaraan (`SCR-DRV-006`), status izin perangkat (lokasi & notifikasi), Bantuan (`SCR-DRV-017`), dan keluar akun.
   - **Alasan Pemilihan 4 Tab dan Penamaan "Riwayat":**
     - Keempat bagian tersebut memetakan langsung empat kelompok fitur utama Driver di `PRD_S Â§6.2.C` dan `Â§6.2.F` serta saran `DESIGN_PELANGGAN.md` Lampiran E.
     - Menggunakan label **"Riwayat"** (bukan "Aktivitas" seperti di Pelanggan) karena Driver memantau riwayat pekerjaan pesanan secara langsung, sedangkan data transaksi keuangannya sudah dipisah ke tab **"Pendapatan"**.
     - Jumlah 4 tab berada dalam batas ergonomis 3 sampai 5 tab (`DP Â§14.2`) sehingga label `labelSmall` tetap muat pada layar lebar `320 dp`.
     - Promo adalah fitur produk resmi yang dikelola Pelanggan/Admin sesuai permission, bukan fitur Driver. Chat dan Dompet tetap mengikuti keputusan dan gate lama; jangan menyimpulkan keduanya aktif.

2. **Layar Tanpa Bottom Navigation untuk Onboarding dan Tugas Perjalanan Aktif:**
   - **Alur Autentikasi dan Onboarding (`SCR-DRV-001`..`007`):** Driver yang belum login atau yang memiliki `status_verifikasi != 'APPROVED'` (`PENDING`, `UNDER_REVIEW`, `REJECTED`) diarahkan khusus ke layar autentikasi dan verifikasi mitra (`SCR-DRV-005`..`007`), **tanpa menampilkan shell 4 tab operasional**, agar Driver fokus melengkapi dokumen/kendaraan dan tidak melihat tab Beranda/Pendapatan yang diblokir (`403`).
   - **Alur Tawaran dan Perjalanan Aktif (`SCR-DRV-009`..`012`):** Bottom Navigation **disembunyikan** selama modal tawaran masuk, penjemputan, perjalanan berlangsung, dan ringkasan selesai. Alasannya: (a) mencegah Driver berpindah tab tidak sengaja saat berkendara atau berhenti di lampu merah, dan (b) memberi ruang penuh 100% di area bawah untuk bottom sheet status dan tombol aksi `56 dp`.
   - **Perilaku Tombol Back Android (`DP Â§14.2`, Predictive Back):** Menekan tombol *back* pada `SCR-DRV-010` atau `SCR-DRV-011` kembali ke `SCR-DRV-008` (di mana `ActiveOrderBanner` tetap tampil menonjol di atas panel Beranda), dan **tidak pernah** membatalkan pesanan atau mengubah status trip.

---

## F. Daftar Screen

### F.1 Pemetaan 24 Kandidat Screen ke Desain Terstruktur (18 Screen)

Evaluasi berikut memetakan kandidat screen terhadap `PRD_S` Â§6.2 dan kontrak aktif `API_SPECIFICATION.md` v0.2 / `DATABASE.md` v0.2. Kontrak CR-001 yang masih Proposed tidak dianggap endpoint tersedia. Untuk baris autentikasi, label Aktif MVP berarti cakupan/screen scope desain, bukan status autentikasi runtime. Policy konseptual Owner TD-08/TD-09 tercatat pada Revision 9; implementation gates tetap BLOCKED. Jumlah digit OTP belum diputuskan Owner dan tetap OPEN/TBD.

| No | Kandidat Screen | Pemetaan ke Screen Desain | Status di MVP | Alasan Desain / Konsolidasi |
|---|---|---|---|---|
| 1 | Splash Screen | `SCR-DRV-001` | Aktif MVP | Inisialisasi sesi & routing otomatis berdasar `verificationStatus`. |
| 2 | Login | `SCR-DRV-002` | Aktif MVP — screen scope, runtime gated | Desain login mengikuti policy konseptual Revision 9; autentikasi/session runtime belum aktif. |
| 3 | Registrasi Driver | `SCR-DRV-003` | Aktif MVP — screen scope, runtime gated | Desain registrasi mengikuti policy konseptual Revision 9; akun/OTP runtime belum aktif. |
| 4 | Verifikasi akun | `SCR-DRV-004` + `SCR-DRV-007` | Aktif MVP — screen scope, runtime gated | OTP merupakan policy konseptual; provider dan OTP runtime belum aktif. `SCR-DRV-007` menampilkan status verifikasi dokumen Admin (`EP-DRV-005`). |
| 5 | Lengkapi profil | `SCR-DRV-005` | Aktif MVP | Menginisialisasi profil `drivers` (`EP-DRV-001`) sekaligus unggah/perbaikan dokumen `KTP`, `SIM`, `STNK` (`EP-DRV-004`). |
| 6 | Data kendaraan | `SCR-DRV-006` | Aktif MVP | Pendaftaran kendaraan Ojek/Mobil (`EP-VEH-001`) dan pemilihan kendaraan aktif (`EP-VEH-002`, `TD-36`). |
| 7 | Beranda Driver | `SCR-DRV-008` | Aktif MVP | Peta posisi Driver, status hari ini, `ActiveOrderBanner`, dan badge notifikasi. |
| 8 | Status online/offline | Digabung ke `SCR-DRV-008` | Aktif MVP | Digabung ke Beranda agar Driver mengatur `ONLINE`/`OFFLINE` & kendaraan aktif langsung di ruang kerja utama (`EP-DRV-003`). |
| 9 | Permintaan pesanan masuk | `SCR-DRV-009` | Aktif MVP | Modal bottom sheet prioritas di atas Beranda (`EP-MTC-001`). |
| 10 | Detail pesanan | Digabung ke `SCR-DRV-009` | Aktif MVP | Disatukan ke `SCR-DRV-009` agar Driver melihat titik jemput, tujuan, dan estimasi tarif sekaligus sebelum timeout `expiresAt` habis. |
| 11 | Konfirmasi menerima pesanan | Digabung ke `SCR-DRV-009` | Aktif MVP | Tombol `Terima Pesanan` (`EP-MTC-002`) dan `Tolak` (`EP-MTC-003`) langsung pada `SCR-DRV-009` untuk mengurangi ketukan. |
| 12 | Navigasi menuju lokasi penjemputan | `SCR-DRV-010` | Aktif MVP | Peta rute jemput (`AppMapView` + intent navigasi peta perangkat) + aksi `START_PICKUP`. |
| 13 | Konfirmasi tiba di lokasi | Digabung ke `SCR-DRV-010` | Kondisional `TBD` (`PRD_S:D-23`) | Ditampilkan sebagai langkah/tombol `DRIVER_ARRIVED` di `SCR-DRV-010` hanya jika `PRD_S:D-23` mewajibkannya. |
| 14 | Memulai perjalanan | Digabung ke `SCR-DRV-010` | Aktif MVP | Tombol `Mulai Perjalanan` (`START_TRIP`) + dialog konfirmasi langsung di sheet `SCR-DRV-010` sebelum berpindah ke `SCR-DRV-011`. |
| 15 | Tampilan perjalanan berlangsung | `SCR-DRV-011` | Aktif MVP | Peta rute ke tujuan, info tujuan & perkiraan biaya Tunai (`IN_TRIP`). |
| 16 | Menyelesaikan perjalanan | Digabung ke `SCR-DRV-011` | Aktif MVP | Tombol `Selesaikan Perjalanan` + dialog konfirmasi (`COMPLETE_TRIP`) di sheet `SCR-DRV-011`. |
| 17 | Informasi pembayaran tunai | Digabung ke `SCR-DRV-012` | Aktif (`EP-PAY-001`); `cash-confirm` **`TBD TD-14`** | Ditampilkan bersama Ringkasan Perjalanan agar status selesai terpisah tegas dari status bayar; tombol `EP-PAY-002` dinonaktifkan hingga `TD-14`. |
| 18 | Ringkasan perjalanan | `SCR-DRV-012` | Aktif MVP | Menampilkan ringkasan selesai, biaya server (`TD-11`), dan pembayaran Tunai (`EP-PAY-001`). |
| 19 | Riwayat pesanan | `SCR-DRV-013` | Aktif MVP | Daftar riwayat order milik Driver (`EP-HST-001`) dengan filter status. |
| 20 | Detail riwayat | `SCR-DRV-014` | Aktif MVP | Detail rute, kendaraan, biaya, linimasa status, dan pembayaran (`EP-HST-002`, `EP-PAY-001`). |
| 21 | Pendapatan | `SCR-DRV-015` | Gated **`TD-15`** | Menampilkan ringkasan bruto & item pendapatan (`EP-ERN-001`); komisi & bersih `null` hingga `TD-15` sah. |
| 22 | Profil | `SCR-DRV-016` | Aktif MVP | Menampilkan ringkasan profil baca-saja (`EP-DRV-002`) dan akses verifikasi/kendaraan. *(Tidak ada endpoint edit profil Driver di API).* |
| 23 | Pengaturan | Digabung ke `SCR-DRV-016` | Aktif sebagian | Menampilkan status izin OS (Lokasi & Notifikasi) tanpa endpoint preferensi khusus karena tidak ada di API. |
| 24 | Bantuan dan pengaduan | `SCR-DRV-017` | Bantuan aktif; Keluhan **`TBD TD-21`** | Bantuan (`EP-SUP-001`) aktif; form ajukan keluhan Driver (`EP-SUP-002`) diblokir sampai `TD-21` (`PRD_S:D-24`) disetujui. |
| *(Tambahan API)* | Daftar Notifikasi Driver | `SCR-DRV-018` | Aktif MVP (`TD-18`) | Dibutuhkan untuk menampilkan `EP-NTF-001` & menandai dibaca `EP-NTF-002` dari ikon lonceng di Beranda (`PRD_S:FR-24`). |

### F.2 Daftar Resmi Screen Desain (`SCR-DRV-001`..`018`)

| ID Screen | Nama Screen | Kelompok Navigasi | Status & Gate |
|---|---|---|---|
| `SCR-DRV-001` | Splash Screen | Auth / Startup | Aktif MVP |
| `SCR-DRV-002` | Masuk dan Pemulihan Kata Sandi | Auth | Aktif MVP — screen scope; runtime gated TD-08/09 |
| `SCR-DRV-003` | Registrasi Akun Driver | Auth | Aktif MVP — screen scope; runtime gated TD-08/09 |
| `SCR-DRV-004` | Verifikasi Kode OTP | Auth | Aktif MVP — screen scope; runtime gated TD-08/09; digit count OPEN/TBD |
| `SCR-DRV-005` | Lengkapi Profil dan Unggah Dokumen | Onboarding | Aktif MVP *(`TD-27`)* |
| `SCR-DRV-006` | Data dan Pilih Kendaraan Driver | Onboarding / Akun | Aktif MVP *(`TD-36`)* |
| `SCR-DRV-007` | Status Verifikasi Mitra | Onboarding / Akun | Aktif MVP |
| `SCR-DRV-008` | Beranda Driver dan Status Online/Offline | Shell Tab 1 | Aktif MVP *(`TD-36`, `TD-37`)* |
| `SCR-DRV-009` | Permintaan Pesanan Masuk (Modal Sheet) | Tugas Dispatch | Aktif MVP *(`TD-12`)* |
| `SCR-DRV-010` | Menuju Penjemputan dan Konfirmasi Tiba | Tugas Perjalanan | Aktif MVP *(`DRIVER_ARRIVED` & batal `TBD TD-13`)* |
| `SCR-DRV-011` | Perjalanan Berlangsung dan Selesaikan | Tugas Perjalanan | Aktif MVP *(`TD-11`)* |
| `SCR-DRV-012` | Ringkasan Perjalanan dan Pembayaran Tunai | Penyelesaian | Aktif MVP *(`cash-confirm` gated `TD-14`)* |
| `SCR-DRV-013` | Riwayat Pesanan | Shell Tab 2 | Aktif MVP |
| `SCR-DRV-014` | Detail Riwayat Pesanan | Detail | Aktif MVP |
| `SCR-DRV-015` | Pendapatan Driver | Shell Tab 3 | Gated *(`TD-15` komisi/bersih)* |
| `SCR-DRV-016` | Akun, Profil, dan Pengaturan Perangkat | Shell Tab 4 | Aktif MVP |
| `SCR-DRV-017` | Sheet Bantuan dan Keluhan Kondisional | Modal Bantuan | Bantuan aktif *(`TD-22`)*; Keluhan gated `TD-21` |
| `SCR-DRV-018` | Daftar Notifikasi Driver | Pendukung | Aktif in-app *(`TD-18`)* |

---

## G. Detail Desain Setiap Screen

---

### `SCR-DRV-001` : Splash Screen

| Aspek | Spesifikasi |
|---|---|
| **Nama Screen** | Splash Screen (`SCR-DRV-001`) |
| **Tujuan** | Menampilkan identitas aplikasi Driver dan memvalidasi sesi tersimpan serta status verifikasi mitra untuk menentukan rute awal yang tepat. |
| **Aktor** | Driver (pra-autentikasi / sesi tersimpan). |
| **Komponen UI** | Android 12+ SplashScreen API, wadah `[LOGO]`, label teks `[AppName] Driver` (`titleMedium`, `text-primary`), spinner 20 dp `primary` + teks status `bodySmall`, dan kartu error jaringan ringkas bila verifikasi sesi gagal karena offline. |
| **Susunan Layout** | Latar `background` `#FFFFFF` penuh; `[LOGO]` + wordmark terpusat di tengah layar; indikator pemuatan berada di bagian bawah (`space-xxl` di atas tepi bawah aman). |
| **Informasi yang Ditampilkan** | Placeholder logo `[LOGO]` dan nama `[AppName] Driver` (`TD-35` / `DP:D-07`). |
| **Tombol dan Aksi** | Tidak ada tombol interaktif pada kondisi normal. Saat error jaringan memeriksa profil, tampil tombol `AppPrimaryButton` *"Coba lagi"* (`48 dp`). |
| **Validasi dan Routing** | (1) Jika tidak ada refresh token atau `EP-AUTH-005` gagal (`401`): arahkan ke `SCR-DRV-002`. (2) Jika `EP-DRV-002` mengembalikan `404 DRIVER_PROFILE_NOT_FOUND`: arahkan ke `SCR-DRV-005`. (3) Jika `verificationStatus != 'APPROVED'`: arahkan ke `SCR-DRV-007`. (4) Jika `APPROVED`: arahkan ke `SCR-DRV-008` (yang sekaligus memeriksa apakah ada pesanan aktif). |
| **Loading State** | Spinner `primary` 20 dp disertai teks `"Memeriksa sesi akun..."`. |
| **Empty State** | Tidak berlaku (layar transisi). |
| **Error & Offline State** | Jika jaringan gagal/timeout saat `EP-DRV-002` atau `EP-AUTH-005`: tampilkan pesan `"Koneksi terputus. Periksa jaringan lalu coba lagi."` + tombol *"Coba lagi"* tanpa menghapus token lokal. |
| **Navigasi Menuju Screen Lain** | Ke `SCR-DRV-002`, `SCR-DRV-005`, `SCR-DRV-007`, atau `SCR-DRV-008`. |
| **Interaksi dan Motion** | Transisi fade cepat (`motion-base` 200 ms, dinonaktifkan jika `disableAnimations = true`). |
| **Endpoint API Terkait** | `EP-AUTH-005` (`POST /api/v1/auth/sessions/refresh`), `EP-DRV-002` (`GET /api/v1/drivers/me`). |
| **Data Database Terkait** | `user_sessions` (`refresh_token_hash`, `expires_at`, `revoked_at`), `users` (`status_akun`, `role`), `drivers` (`status_verifikasi`). |

---

### `SCR-DRV-002` : Masuk dan Pemulihan Kata Sandi

| Aspek | Spesifikasi |
|---|---|
| **Nama Screen** | Masuk dan Pemulihan Kata Sandi (`SCR-DRV-002`) |
| **Tujuan** | Mengautentikasi Driver ke Aplikasi Driver (`clientType: "DRIVER_APP"`), menyediakan jalur lupa kata sandi, dan mengarahkan calon mitra baru ke registrasi. |
| **Aktor** | Driver. |
| **Komponen UI** | Login Driver: nomor HP/email terverifikasi sesuai policy Owner Revision 9; password mengikuti policy konseptual Owner; runtime tetap gated. |
| **Susunan Layout** | `SingleChildScrollView` ber-padding `space-lg`: logo + judul -> sub-teks `"Masuk menggunakan akun mitra terdaftar"` -> field identitas -> field kata sandi -> tautan `"Lupa kata sandi?"` rata kanan -> sticky CTA `"Masuk"` di atas keyboard (`MediaQuery.viewInsetsOf`) + tautan daftar di bawahnya. |
| **Informasi yang Ditampilkan** | Label field permanen di atas/floating input (`R-39`), pesan kesalahan validasi inline, dan informasi singkat persetujuan kebijakan privasi. |
| **Tombol dan Aksi** | *"Masuk"* (`EP-AUTH-004`), *"Lupa kata sandi?"* (buka sheet input identitas -> `EP-AUTH-006` -> `SCR-DRV-004` -> form sandi baru `EP-AUTH-007`), *"Daftar sebagai Driver"* (`SCR-DRV-003`). |
| **Validasi** | Nomor HP/email mengikuti policy konseptual Owner Revision 9; login hanya memakai identitas terverifikasi. Detail request dan validasi runtime tetap gated. |
| **Loading State** | Tombol *"Masuk"* menampilkan spinner 20 dp putih dan terkunci; input menjadi read-only selama request berlangsung. |
| **Empty State** | Tidak berlaku (layar formulir input). |
| **Error & Offline State** | Kesalahan field tampil inline (`error` + ikon 16 dp + teks); `403 ROLE_CLIENT_MISMATCH` menampilkan arahan memakai Aplikasi Pelanggan; `403 ACCOUNT_PENDING_OTP` mengarahkan ke `SCR-DRV-004`; `429 LOGIN_LOCKED_TEMPORARILY` menampilkan pesan tunggu; offline menampilkan snackbar `"Koneksi terputus. Coba lagi."`. |
| **Navigasi Menuju Screen Lain** | Ke `SCR-DRV-003`, `SCR-DRV-004`, `SCR-DRV-005`, `SCR-DRV-007`, atau `SCR-DRV-008`. |
| **Interaksi dan Motion** | Fokus field otomatis menggeser form di atas keyboard; toggle sandi memiliki `semanticLabel` *"Tampilkan kata sandi"* / *"Sembunyikan kata sandi"*. |
| **Endpoint API Terkait** | `EP-AUTH-004` (`POST /api/v1/auth/sessions`), `EP-AUTH-006` (`POST /api/v1/auth/password-reset/requests`), `EP-AUTH-007` (`POST /api/v1/auth/password-reset/confirmations`). |
| **Data Database Terkait** | `users` (`no_hp`, `email`, `password_hash`, `role`, `status_akun`), `user_sessions`, `otp_challenges`. |

---

### `SCR-DRV-003` : Registrasi Akun Driver

| Aspek | Spesifikasi |
|---|---|
| **Nama Screen** | Registrasi Akun Driver (`SCR-DRV-003`) |
| **Tujuan** | Mendaftarkan akun pengguna baru dengan `role = "driver"` dan memicu pembuatan challenge OTP (`EP-AUTH-001`). |
| **Aktor** | Calon Driver. |
| **Komponen UI** | Registrasi Driver: nama lengkap, nomor HP dan email wajib sesuai policy Owner Revision 9, kata sandi, konfirmasi kata sandi, persetujuan; screen scope desain, runtime gated. |
| **Susunan Layout** | App Bar standar -> daftar form vertikal dalam `SingleChildScrollView` berjarak `space-md` antar field -> sticky CTA di bawah di atas keyboard. |
| **Informasi yang Ditampilkan** | Penjelasan tahapan kemitraan (Buat akun dasar -> Unggah dokumen & kendaraan -> Tunggu pemeriksaan Admin). |
| **Tombol dan Aksi** | *"Daftar dan Kirim Kode"* mengirim `EP-AUTH-001` dengan `role: "driver"` tetap (tidak dapat dipilih `admin` atau `manager`). |
| **Validasi** | Field identitas dan verifikasi mengikuti policy konseptual Owner Revision 9; detail implementasi tetap gated. |
| **Loading State** | Spinner 20 dp pada tombol sticky *"Daftar dan Kirim Kode"* dan input dikunci sementara. |
| **Empty State** | Tidak berlaku. |
| **Error & Offline State** | Validasi `422` dipetakan ke masing-masing field; `409 IDENTITY_ALREADY_REGISTERED` atau `503 OTP_PROVIDER_UNAVAILABLE` tampil pada banner `error-container` dengan aksi *"Coba lagi"* atau *"Masuk"*; offline menampilkan pesan koneksi terputus tanpa mengosongkan input. |
| **Navigasi Menuju Screen Lain** | Ke `SCR-DRV-004` (membawa `challengeId`, `purpose: "REGISTRATION"`, `maskedTarget`, `expiresAt`, `resendAvailableAt`) atau kembali ke `SCR-DRV-002`. |
| **Interaksi dan Motion** | Tombol kembali menanyakan konfirmasi hanya jika formulir sudah terisi sebagian untuk mencegah hilang ketikan (`DP Â§14.2`). |
| **Endpoint API Terkait** | `EP-AUTH-001` (`POST /api/v1/auth/registrations`). |
| **Data Database Terkait** | `users` (`nama`, `no_hp`, `email`, `password_hash`, `jenis_kelamin`, `role`, `status_akun`), `otp_challenges`. |

---

### `SCR-DRV-004` : Verifikasi Kode OTP

| Aspek | Spesifikasi |
|---|---|
| **Nama Screen** | Verifikasi Kode OTP (`SCR-DRV-004`) |
| **Tujuan** | Layar desain verifikasi OTP untuk registrasi, login baru/perangkat baru, tindakan sensitif atau reset sesuai policy konseptual Owner Decision Record Revision 9; OTP runtime/provider belum aktif. |
| **Aktor** | Driver. |
| **Komponen UI** | Verifikasi Kode OTP: target maskedTarget; jumlah digit pada OtpField OPEN/TBD karena Revision 9 tidak menetapkan digit count; ukuran kotak minimum 48 x 56 dp; timer resend dan tombol verifikasi sesuai desain. |
| **Susunan Layout** | Judul + sub-teks target -> deretan kotak `OtpField` terpusat dengan gap `space-sm` -> baris timer / tombol kirim ulang -> sticky CTA *"Verifikasi"* di atas keyboard. |
| **Informasi yang Ditampilkan** | Target tersamar (`maskedTarget`), sisa waktu hingga tombol kirim ulang aktif, pesan kesalahan kode. Kode OTP tidak pernah dicetak di log atau pratinjau tidak aman. |
| **Tombol dan Aksi** | *"Verifikasi"* (`EP-AUTH-002`), *"Kirim ulang kode"* (`EP-AUTH-003` aktif hanya saat hitung mundur selesai), *"Ubah nomor/email"* (kembali ke layar sebelumnya). |
| **Validasi** | CTA *"Verifikasi"* hanya aktif setelah seluruh kotak terisi digit; tangani `429 OTP_MAX_ATTEMPTS_EXCEEDED` dan `429 OTP_RESEND_COOLDOWN` (`retryAfterSeconds`). |
| **Loading State** | Spinner 20 dp pada tombol *"Verifikasi"*; status teks *"Mengirim ulang kode..."* saat resend berlangsung. |
| **Empty State** | Tidak berlaku. |
| **Error & Offline State** | Border seluruh kotak `OtpField` berubah `error` `#D32F2F` disertai ikon 16 dp dan pesan backend (`OTP_INVALID_OR_EXPIRED`); offline menampilkan *"Koneksi terputus. Coba lagi."* tanpa menghapus `challengeId`. |
| **Navigasi Menuju Screen Lain** | `REGISTRATION` sukses -> simpan token ke `FlutterSecureStorage` -> `SCR-DRV-005`. `PASSWORD_RESET` sukses -> form sandi baru pada `SCR-DRV-002`. `LOGIN` sukses -> `SCR-DRV-007` atau `SCR-DRV-008`. |
| **Interaksi dan Motion** | Fokus otomatis berpindah antar kotak saat mengetik dan mundur saat menekan Backspace; mendukung paste seluruh digit OTP sekaligus. |
| **Endpoint API Terkait** | `EP-AUTH-002` (`POST /api/v1/auth/otp/verify`), `EP-AUTH-003` (`POST /api/v1/auth/otp/resend`). |
| **Data Database Terkait** | `otp_challenges`, `users` (`status_akun`), `user_sessions`. |

---

### `SCR-DRV-005` : Lengkapi Profil dan Unggah Dokumen

| Aspek | Spesifikasi |
|---|---|
| **Nama Screen** | Lengkapi Profil dan Unggah Dokumen (`SCR-DRV-005`) |
| **Tujuan** | Memastikan profil operasional `drivers` terbentuk (`EP-DRV-001`), menampilkan ringkasan data pribadi dari `users`, serta mengunggah atau mengunggah ulang dokumen wajib (`KTP`, `SIM`, `STNK`) melalui `EP-DRV-004`. |
| **Aktor** | Driver. |
| **Komponen UI** | Standard Top App Bar (*"Dokumen Mitra"*), indikator progres 3 tahap onboarding (`1. Dokumen -> 2. Kendaraan -> 3. Verifikasi`), kartu ringkasan identitas baca-saja (`name`, `phone` dari `EP-DRV-002`), banner catatan penolakan Admin (`error-container` bila sedang memperbaiki dokumen ditolak), 3 kartu `DocumentUploadTile` `[Proposed Driver]` (`KTP`, `SIM`, `STNK`), serta sticky `AppPrimaryButton` *"Lanjut ke Data Kendaraan"* / *"Tinjau Status Verifikasi"*. |
| **Susunan Layout & Wireframe Tekstual** | |

```text
+------------------------------------------+
| [<-] Dokumen Mitra                       |
|------------------------------------------|
| Tahap 1 dari 3: Profil & Dokumen         |
| [Ringkasan Profil: Nama & Nomor HP]      |
|------------------------------------------|
| [Banner Catatan Admin bila REJECTED]     |
|------------------------------------------|
| [DocumentUploadTile: KTP]                |
|   Status: [PENDING / APPROVED / REJECTED]|
|   Nomor KTP: [AppTextField]              |
|   Berkas: [Pilih Foto / PDF] [Unggah]    |
|------------------------------------------|
| [DocumentUploadTile: SIM]                |
| [DocumentUploadTile: STNK]               |
|------------------------------------------|
| [  Lanjut ke Data Kendaraan (48dp)    ]  |
+------------------------------------------+
```

| Aspek | Spesifikasi |
|---|---|
| **Informasi yang Ditampilkan** | Nama & nomor HP dari akun, jenis dokumen wajib (`KTP`, `SIM`, `STNK`), format diizinkan (`JPG`, `PNG`, `PDF`), status per dokumen (`PENDING`, `APPROVED`, `REJECTED`), `documentVersion`, dan `adminNote` bila ditolak. Nomor dokumen terenkripsi yang sudah tersimpan di server tidak ditampilkan kembali dalam bentuk teks utuh. |
| **Tombol dan Aksi** | Jika baris `drivers` belum ada (`404` pada `EP-DRV-002`), klien memanggil `EP-DRV-001` (`POST /api/v1/drivers/registrations`) secara otomatis saat inisialisasi atau sebelum unggahan pertama. Pada tiap `DocumentUploadTile`: pilih file (kamera/galeri/dokumen perangkat) -> isi nomor dokumen -> tekan *"Unggah [Jenis]"* (`EP-DRV-004`). |
| **Validasi** | Nomor dokumen wajib diisi; tipe berkas `image/jpeg`, `image/png`, `application/pdf` divalidasi sebelum unggah (batas ukuran maksimal mengikuti konfigurasi backend/`413`, tidak mengarang angka MB tetap sebelum disahkan). |
| **Loading State** | Skeleton 3 kartu saat memuat `EP-DRV-005`; progress indicator di dalam `DocumentUploadTile` saat upload `multipart/form-data` berlangsung. |
| **Empty State** | Kartu dokumen belum terunggah menampilkan teks `"Belum diunggah. Siapkan foto atau PDF yang jelas terbaca."` dengan tombol *"Pilih Berkas"*. |
| **Error & Offline State** | `413 FILE_TOO_LARGE` / `422 INVALID_MIME_TYPE` tampil inline pada kartu dokumen terkait; bila gagal jaringan, pertahankan pilihan file & input nomor di form lokal dengan tombol *"Coba Unggah Lagi"*. |
| **Navigasi Menuju Screen Lain** | Ke `SCR-DRV-006` (bila belum punya kendaraan) atau langsung ke `SCR-DRV-007` (bila sedang memperbaiki dokumen ditolak). |
| **Interaksi dan Motion** | Izin kamera/penyimpanan hanya diminta saat Driver mengetuk *"Pilih Berkas"* dengan penjelasan kontekstual singkat. |
| **Endpoint API Terkait** | `EP-DRV-001` (`POST /api/v1/drivers/registrations`), `EP-DRV-002` (`GET /api/v1/drivers/me`), `EP-DRV-004` (`POST /api/v1/drivers/me/documents`), `EP-DRV-005` (`GET /api/v1/drivers/me/verification`). |
| **Data Database Terkait** | `drivers`, `driver_documents` (`jenis_dokumen`, `nomor_dokumen_encrypted`, `file_storage_key`, `mime_type`, `file_size_bytes`, `status_verifikasi`, `catatan_admin`, `document_version`). |

---

### `SCR-DRV-006` : Data dan Pilih Kendaraan Driver

| Aspek | Spesifikasi |
|---|---|
| **Nama Screen** | Data dan Pilih Kendaraan Driver (`SCR-DRV-006`) |
| **Tujuan** | Menampilkan daftar kendaraan terdaftar milik Driver (`EP-VEH-002`), memilih kendaraan aktif untuk dipakai bekerja (`TD-36`), dan mendaftarkan kendaraan `Ojek` atau `Mobil` (`EP-VEH-001`). |
| **Aktor** | Driver. |
| **Komponen UI** | Standard Top App Bar (*"Kendaraan Saya"*), daftar `VehicleSelectTile` `[Proposed Driver]` (ikon layanan `Ojek`/`Mobil` 48 dp di tile tint, merek/model `titleSmall`, chip plat nomor `radius-sm`, badge `verificationStatus`, tanda terpilih `primary-container` + border 1,5 dp `primary` + centang), `AppSecondaryButton` *"Tambah Kendaraan"*, modal/halaman form tambah kendaraan (pilihan layanan `Ojek`/`Mobil` dari `EP-PRC-001`, `AppTextField` `brandModel`, `plateNumber`, `stnkNumber`), dan sticky `AppPrimaryButton` (onboarding: *"Selesai dan Tinjau Verifikasi"*; dari Akun/Beranda: *"Gunakan Kendaraan Ini"*). |
| **Susunan Layout** | Daftar kendaraan terdaftar di bagian atas -> tombol tambah kendaraan -> jika dalam mode tambah kendaraan, form vertikal ber-padding `space-lg` -> sticky CTA di bawah. |
| **Informasi yang Ditampilkan** | Layanan (`Ojek` / `Mobil`), jenis kendaraan (`MOTOR` / `MOBIL`), merek & model, plat nomor, status verifikasi (`PENDING`, `APPROVED`, `REJECTED`), dan status terpilih saat ini (`isActive`). Nomor STNK tidak ditampilkan ulang setelah tersimpan terenkripsi. |
| **Tombol dan Aksi** | *"Tambah Kendaraan"* (`EP-VEH-001`), tap kartu kendaraan `APPROVED` untuk memilih kendaraan aktif (`vehicleId` disimpan lokal untuk dikirim saat `EP-DRV-003` mengubah status ke `ONLINE`, karena belum ada endpoint terpisah `PATCH /drivers/me/active-vehicle`), *"Selesai dan Tinjau Verifikasi"* (`SCR-DRV-007`). |
| **Validasi** | Mapping yang telah ditentukan: OJEK ke MOTOR dan MOBIL ke MOBIL; assignment Makanan/Kirim mengikuti kapabilitas yang disahkan dan kendaraan Kirim TBD; plateNumber tetap dinormalisasi.
| **Loading State** | Skeleton 2 baris `VehicleSelectTile` saat memuat `EP-VEH-002` & `EP-PRC-001`. |
| **Empty State** | Ikon kendaraan 32 dp, judul `"Belum ada kendaraan terdaftar"`, deskripsi `"Daftarkan motor (Ojek) atau mobil yang akan digunakan untuk menerima pesanan."`, dan CTA *"Tambah Kendaraan"*. |
| **Error & Offline State** | `409 PLATE_NUMBER_ALREADY_REGISTERED` tampil inline pada field `plateNumber`; `422 SERVICE_VEHICLE_MISMATCH` tampil di banner error; offline menampilkan cache daftar kendaraan terakhir dengan strip offline (penambahan kendaraan baru dinonaktifkan saat offline). |
| **Navigasi Menuju Screen Lain** | Ke `SCR-DRV-007` (saat onboarding) atau kembali ke `SCR-DRV-008` / `SCR-DRV-016`. |
| **Interaksi dan Motion** | Pemilihan radio/kartu memiliki feedback `motion-base` 200 ms; saat `ONLINE`, penggantian kendaraan aktif dikunci sampai Driver beralih `OFFLINE`. |
| **Endpoint API Terkait** | `EP-PRC-001` (`GET /api/v1/services`), `EP-VEH-001` (`POST /api/v1/drivers/me/vehicles`), `EP-VEH-002` (`GET /api/v1/drivers/me/vehicles`). |
| **Data Database Terkait** | `vehicles` (`driver_id`, `service_id`, `jenis_kendaraan`, `merek_model`, `plat_nomor`, `no_stnk_encrypted`, `verification_status`), `services`, `drivers` (`active_vehicle_id`). |

---

### `SCR-DRV-007` : Status Verifikasi Mitra

| Aspek | Spesifikasi |
|---|---|
| **Nama Screen** | Status Verifikasi Mitra (`SCR-DRV-007`) |
| **Tujuan** | Menampilkan status pemeriksaan profil & dokumen Driver (`PENDING`, `UNDER_REVIEW`, `APPROVED`, `REJECTED`) beserta catatan Admin agar Driver memahami kelayakan akunnya (`AC-D03`). |
| **Aktor** | Driver. |
| **Komponen UI** | Standard Top App Bar (*"Status Verifikasi"* + tombol keluar di kanan atas saat onboarding), kartu status utama (`warning-container` untuk `PENDING`/`UNDER_REVIEW`, `error-container` untuk `REJECTED`, `primary-container` untuk `APPROVED`), daftar `InfoListTile` status per dokumen (`KTP`, `SIM`, `STNK`) beserta `documentVersion` dan `adminNote`, `AppSecondaryButton` *"Muat Ulang Status"* & *"Kelola Kendaraan"*, serta `AppPrimaryButton` kontekstual (*"Perbaiki Dokumen"* atau *"Masuk ke Beranda Driver"*). |
| **Susunan Layout** | Kartu status utama -> catatan keseluruhan (`verificationNote`) jika ada -> seksi rincian dokumen -> tombol sekunder & CTA utama di bagian bawah. |
| **Informasi yang Ditampilkan** | `overallStatus`, `verificationNote`, `verifiedAt`, daftar dokumen terbaru (`documentType`, `documentVersion`, `verificationStatus`, `adminNote`). |
| **Tombol dan Aksi** | *"Muat Ulang Status"* (`EP-DRV-005`), *"Perbaiki Dokumen"* (bila `REJECTED`/`PENDING` -> `SCR-DRV-005`), *"Kelola Kendaraan"* (`SCR-DRV-006`), *"Masuk ke Beranda Driver"* (hanya jika `overallStatus == 'APPROVED'` -> `SCR-DRV-008`), *"Keluar"* (dialog konfirmasi -> `EP-AUTH-008`). |
| **Validasi** | Driver dengan `overallStatus != 'APPROVED'` tidak diizinkan membuka mode kerja `ONLINE` (`SCR-DRV-008`). |
| **Loading State** | Skeleton kartu status utama + 3 baris dokumen saat memuat `EP-DRV-005`. |
| **Empty State** | Jika daftar `documents` masih kosong: tampil `"Dokumen persyaratan belum diunggah. Unggah KTP, SIM, dan STNK agar Admin dapat memverifikasi akun Anda."` + CTA *"Unggah Dokumen"* (`SCR-DRV-005`). |
| **Error & Offline State** | Gagal memuat `EP-DRV-005` menampilkan `ErrorState` dengan tombol *"Coba lagi"*. |
| **Navigasi Menuju Screen Lain** | Ke `SCR-DRV-005`, `SCR-DRV-006`, `SCR-DRV-008`, atau `SCR-DRV-002` (saat keluar akun). |
| **Interaksi dan Motion** | Mendukung *pull-to-refresh* untuk memeriksa keputusan Admin terbaru. |
| **Endpoint API Terkait** | `EP-DRV-005` (`GET /api/v1/drivers/me/verification`), `EP-AUTH-008` (`DELETE /api/v1/auth/sessions/current`). |
| **Data Database Terkait** | `drivers` (`status_verifikasi`, `verified_at`, `verification_note`), `driver_documents` (`jenis_dokumen`, `document_version`, `status_verifikasi`, `catatan_admin`). |

---

### `SCR-DRV-008` : Beranda Driver dan Status Online/Offline

| Aspek | Spesifikasi |
|---|---|
| **Nama Screen** | Beranda Driver dan Status Online/Offline (`SCR-DRV-008`) |
| **Tujuan** | Ruang kerja utama Driver untuk melihat lokasi GPS di peta, mengatur status `ONLINE`/`OFFLINE` bersama kendaraan aktif (`AC-D04`), memulihkan order aktif (`ActiveOrderBanner`), dan memantau ringkasan bruto hari ini. |
| **Aktor** | Driver (`APPROVED`). |
| **Komponen UI** | App Bar `brand` `#00AA13` (identitas mitra + ikon notifikasi kanan ber-`NotificationBadge`), `InfoStrip` kondisional (offline atau izin lokasi/GPS bermasalah), `AppMapView` (posisi Driver + marker kendaraan + atribusi penyedia peta wajib terlihat di atas sheet), tombol *"Lokasiku"* mengambang (`elevation-2`, `48 dp`), persistent bottom sheet (`elevation-3`, `radius-xl`) berisi `ActiveOrderBanner` (hanya jika ada order aktif), `AvailabilityStatusCard` `[Proposed Driver]` (chip status `OFFLINE`/`ONLINE`, tombol aksi 56 dp Online/Offline, chip pilih kendaraan aktif), kartu ringkas pendapatan (gated `TD-15`), dan `AppBottomNav` (Tab 1 aktif). |
| **Susunan Layout & Wireframe Tekstual** | |

```text
+------------------------------------------+
| [AppBar brand] [Nama Driver]    [Notif]  |
|------------------------------------------|
| [InfoStrip: offline / izin GPS bila ada] |
|                                          |
|              AppMapView                  |
|         (posisi Driver terkini)          |
| [Atribusi Peta]              [Lokasiku]  |
+------------------------------------------+
|         --- drag handle ---              |
| [ActiveOrderBanner: Pesanan Aktif ->]    |  <- hanya jika ada order aktif
|                                          |
| Status: [OFFLINE / ONLINE]               |
| [Tombol 56dp: Aktifkan Online]           |
| Kendaraan aktif: [Ojek - Nomor Plat]     |  <- ketuk ubah saat OFFLINE
|------------------------------------------|
| Nilai Bruto Periode: [Rp[Nominal] / TBD] |  <- komisi menunggu TD-15
+------------------------------------------+
| [Beranda] [Riwayat] [Pendapatan] [Akun]  |
+------------------------------------------+
```

| Aspek | Spesifikasi |
|---|---|
| **Informasi yang Ditampilkan** | Nama mitra, jumlah notifikasi belum dibaca, status ketersediaan (`OFFLINE` / `ONLINE` / `ON_TRIP`), kendaraan aktif (`serviceCode` + `plateNumber`), peringatan izin GPS/latar belakang jika bermasalah, dan `totalGrossFare` dari `EP-ERN-001` (dengan keterangan apabila komisi menunggu `TD-15`). |
| **Tombol dan Aksi** | (1) *"Aktifkan Online"* / *"Matikan Online"* (`EP-DRV-003` dengan `vehicleId`). (2) Tap chip kendaraan aktif (ketika `OFFLINE`) -> buka `SCR-DRV-006` atau modal pilih kendaraan `APPROVED`. (3) Tap `ActiveOrderBanner` -> buka `SCR-DRV-010` (`ACCEPTED`/`DRIVER_EN_ROUTE`/`DRIVER_ARRIVED`) atau `SCR-DRV-011` (`IN_TRIP`). (4) Tap ikon notifikasi -> `SCR-DRV-018`. (5) Tap *"Atur izin"* pada `InfoStrip` -> dialog penjelasan izin lokasi kontekstual sebelum dialog OS. |
| **Validasi** | Syarat mutlak sebelum mengirim `ONLINE`: `verificationStatus = 'APPROVED'`, memiliki kendaraan `APPROVED` (`TD-36`), izin lokasi foreground (dan background jika diwajibkan `TD-37`) diberikan, GPS aktif, serta tidak ada order aktif. Saat `ONLINE`, mulai kirim `EP-LOC-001` dan pantau `EP-MTC-001`. |
| **Loading State** | Skeleton pada kartu kendaraan & ringkasan saat awal memuat `EP-DRV-002`, `EP-VEH-002`, dan `EP-ERN-001`; spinner 20 dp di tombol Online/Offline saat `EP-DRV-003` diproses. |
| **Empty State** | Jika belum ada kendaraan `APPROVED`: tampilkan `InfoStrip` `warning-container` `"Belum ada kendaraan terverifikasi. Periksa data kendaraan."` + aksi `"Kelola"` ke `SCR-DRV-006`, dan tombol `"Aktifkan Online"` dinonaktifkan. |
| **Error & Offline State** | `403 DRIVER_NOT_APPROVED` / `VEHICLE_NOT_APPROVED` -> arahkan ke `SCR-DRV-007` atau `006`; `409 DRIVER_HAS_ACTIVE_ORDER` -> sinkronkan `EP-HST-001` untuk memulihkan `ActiveOrderBanner`. Saat offline: tampilkan strip `"Koneksi terputus. Menampilkan data terakhir."` dan cegah perubahan status `ONLINE`/`OFFLINE` lokal sepihak. |
| **Navigasi Menuju Screen Lain** | Ke `SCR-DRV-009` (tawaran masuk), `SCR-DRV-010`/`011` (via `ActiveOrderBanner`), `SCR-DRV-006`, `SCR-DRV-018`, atau pindah tab `AppBottomNav`. |
| **Interaksi dan Motion** | Kamera peta berpindah ke posisi Driver (`motion-map` 500 ms); perubahan status mengumumkan via `SemanticsService.announce`. |
| **Endpoint API Terkait** | `EP-DRV-002`, `EP-DRV-003`, `EP-VEH-002`, `EP-LOC-001`, `EP-MTC-001`, `EP-HST-001`, `EP-ERN-001`, `EP-NTF-001`. |
| **Data Database Terkait** | `drivers`, `vehicles`, `orders`, `driver_locations`, `order_offers`, `driver_earnings`, `notifications`. |

---

### `SCR-DRV-009` : Permintaan Pesanan Masuk (Modal Sheet Prioritas)

| Aspek | Spesifikasi |
|---|---|
| **Nama Screen** | Permintaan Pesanan Masuk (`SCR-DRV-009`) |
| **Tujuan** | Menampilkan seluruh informasi penting tawaran pesanan kepada Driver yang `ONLINE` dalam satu panel cepat untuk memutuskan **Terima** atau **Tolak** sebelum `expiresAt` habis (`AC-D05`, `AC-D06`). |
| **Aktor** | Driver (`APPROVED` dan `ONLINE`). |
| **Komponen UI** | Modal bottom sheet (`IncomingOfferSheet` `[Proposed Driver]`, `radius-xl`, `elevation: 0` di atas `scrim` 40%, *dismiss* nonaktif agar tidak tertutup tak sengaja), badge layanan (`Ojek` / `Mobil`), hitung mundur sisa detik (`displayMedium` dari `expiresAt`) + progress bar deterministik linear (bukan animasi loop), blok rute (`LocationField` read-only: jarak ke jemput + `pickup.address` + `dropoff.address` + `tripDistanceKm`), baris perkiraan biaya Tunai (`estimatedFare`), tombol `AppSecondaryButton` 56 dp border `error` *"Tolak"*, dan tombol `AppPrimaryButton` 56 dp *"Terima Pesanan"*. |
| **Susunan Layout & Wireframe Tekstual** | |

```text
+------------------------------------------+
| [Latar peta redup scrim 40%]             |
+------------------------------------------+
|          PERMINTAAN PESANAN              |
| [Chip: Ojek]               [XX dtk]      |
| [====== Progress timer deterministik ===]|
|------------------------------------------|
| Jemput ([X,X km] dari posisimu)          |
|   [Alamat Jemput]                        |
| Tujuan (Perjalanan [X,X km])             |
|   [Alamat Tujuan]                        |
|------------------------------------------|
| Perkiraan biaya (Tunai):   [Rp[Nominal]] |
|------------------------------------------|
| [  Tolak (56dp)  ]  [ Terima Pesanan 56dp]|
+------------------------------------------+
```

| Aspek | Spesifikasi |
|---|---|
| **Informasi yang Ditampilkan** | `serviceCode` (`Ojek`/`Mobil`), `distanceToPickupKm`, `pickup.address`, `dropoff.address`, `tripDistanceKm`, `estimatedFare` (atau keterangan menunggu aturan tarif `TD-11` bila `null`), metode pembayaran `Tunai`, dan sisa waktu `expiresAt`. **Minimisasi privasi:** tidak menampilkan nama atau nomor Pelanggan sebelum pesanan diterima (`EP-MTC-001`). |
| **Tombol dan Aksi** | *"Terima Pesanan"* (`EP-MTC-002` dengan `offerId`), *"Tolak"* (`EP-MTC-003` dengan `offerId` + dialog alasan opsional/wajib sesuai `TD-12`). |
| **Validasi** | Hitung mundur wajib disinkronkan dengan `expiresAt` server. Jika waktu habis sebelum aksi ditekan, nonaktifkan tombol *"Terima Pesanan"*, tampilkan `"Waktu penawaran habis"`, dan tutup modal kembali ke `SCR-DRV-008`. |
| **Loading State** | Tombol yang ditekan menampilkan spinner 20 dp; kedua tombol terkunci untuk mencegah klik ganda accept/reject. |
| **Empty State** | Tidak berlaku (hanya muncul bila `EP-MTC-001` mengembalikan offer `PENDING`). |
| **Error & Offline State** | `409 ORDER_ALREADY_CLAIMED` / `OFFER_EXPIRED` menampilkan pesan *"Pesanan sudah diambil driver lain atau waktu habis."* selama 2 detik lalu kembali ke `SCR-DRV-008`; jika offline saat menekan Terima, tampilkan *"Koneksi terputus. Tidak dapat menerima pesanan."*. |
| **Navigasi Menuju Screen Lain** | Jika `EP-MTC-002` sukses (`200`): langsung ke `SCR-DRV-010`. Jika ditolak/expired/gagal: kembali ke `SCR-DRV-008`. |
| **Interaksi dan Motion** | Pengumuman TalkBack segera saat modal muncul; bunyi/getaran hanya bila diaktifkan preferensi & disetujui `TD-18`. |
| **Endpoint API Terkait** | `EP-MTC-001` (`GET /api/v1/drivers/me/offers`), `EP-MTC-002` (`POST /api/v1/orders/{id}/accept`), `EP-MTC-003` (`POST /api/v1/orders/{id}/reject`). |
| **Data Database Terkait** | `order_offers`, `orders`, `services`, `drivers`. |

---

### `SCR-DRV-010` : Menuju Penjemputan dan Konfirmasi Tiba

| Aspek | Spesifikasi |
|---|---|
| **Nama Screen** | Menuju Penjemputan dan Konfirmasi Tiba (`SCR-DRV-010`) |
| **Tujuan** | Memandu Driver dari posisi saat ini ke titik penjemputan, menjalankan transisi `START_PICKUP` -> (`DRIVER_ARRIVED` opsional `TBD PRD_S:D-23`) -> `START_TRIP`, dan mengirim GPS berkala (`EP-LOC-001`). |
| **Aktor** | Driver (yang ditugaskan pada order). |
| **Komponen UI** | `AppMapView` penuh (rute penjemputan `accent-orange` + marker jemput + atribusi peta di atas sheet), tombol kembali bulat kiri atas (`elevation-2`, `48 dp`), chip *"Bantuan"* kanan atas (`elevation-2`, `48 dp`), tombol *"Navigasi"* (intent aplikasi peta perangkat jika `TD-07` memakai navigasi eksternal) & *"Lokasiku"* kanan bawah di atas sheet, persistent bottom sheet (`elevation-3`) berisi `OrderStatusChip`, judul `headlineSmall`, `TripCustomerCard` `[Proposed Driver]` (nama tampilan Pelanggan; tombol telepon **nonaktif/tersembunyi** sebelum `TD-22` & skema `EP-HST-002` disetujui), blok `pickup.address` & `dropoff.address`, `AppTextButton` `error` *"Batalkan pesanan"* (gated `TD-13`), dan sticky `AppPrimaryButton` **56 dp**. |
| **Susunan Layout & Wireframe Tekstual** | |

```text
+------------------------------------------+
| [<-]                          [Bantuan]  |
|                                          |
|          AppMapView (Rute Jemput)        |
|                                          |
| [Atribusi Peta]     [Navigasi] [Lokasiku]|
+------------------------------------------+
|         --- drag handle ---              |
| [Chip Status: Menuju penjemputan]        |
| Menuju titik jemput                      |
| Pelanggan: [Nama Pelanggan]              |  <- [Telp] nonaktif s.d. TD-22
| Jemput: [Alamat Jemput]                  |
| Tujuan: [Alamat Tujuan]                  |
|------------------------------------------|
| [Batalkan pesanan (Gated TD-13)]         |
| [  CTA 56dp: Aksi Status Berikutnya   ]  |
+------------------------------------------+
```

| Aspek | Spesifikasi |
|---|---|
| **Informasi yang Ditampilkan** | Status order (`ACCEPTED`, `DRIVER_EN_ROUTE`, `DRIVER_ARRIVED` [TBD]), nama tampilan Pelanggan, alamat & koordinat `pickup`, alamat `dropoff`, perkiraan biaya Tunai. |
| **Tombol dan Aksi** | (1) Saat `ACCEPTED`: CTA 56 dp *"Menuju Titik Jemput"* (`EP-TRP-001` `event: "START_PICKUP"`).<br>(2) Saat `DRIVER_EN_ROUTE`: jika `PRD_S:D-23` mewajibkan konfirmasi tiba, tampil *"Sudah Tiba di Titik Jemput"* (`event: "DRIVER_ARRIVED"`) baru kemudian *"Mulai Perjalanan"*; jika `DRIVER_ARRIVED` tidak diwajibkan (`TBD`), tampil langsung *"Mulai Perjalanan"* (`event: "START_TRIP"`) dengan dialog konfirmasi singkat.<br>(3) *"Batalkan pesanan"* (`EP-CNC-001`, hanya tampil aktif bila aturan pembatalan oleh Driver `TD-13` disetujui: `action: "preview"` lalu dialog konfirmasi -> `action: "confirm"`).<br>(4) Chip *"Bantuan"* -> `SCR-DRV-017`. |
| **Validasi** | Wajib mengirim `orders.version`; bila `409 VERSION_CONFLICT`, tarik ulang `EP-HST-002` sebelum mencoba lagi. |
| **Loading State** | Skeleton pada isi sheet saat inisialisasi `EP-HST-002`; spinner 20 dp pada CTA 56 dp saat `EP-TRP-001` dikirim. |
| **Empty State** | Tidak berlaku (layar hanya dibuka saat memiliki order aktif). |
| **Error & Offline State** | Jika offline: tampilkan strip `warning-container` (*"Koneksi terputus. Posisi terakhir tertahan, status tidak diubah otomatis."*), pertahankan UI terakhir, dan tunda mutasi status sampai sinyal pulih (`TD-37`). |
| **Navigasi Menuju Screen Lain** | Setelah `START_TRIP` sukses: ke `SCR-DRV-011`. Jika `CANCELLED`: tampil ringkasan pembatalan -> `SCR-DRV-008`. Chip *"Bantuan"* -> `SCR-DRV-017`. Tombol back -> `SCR-DRV-008` (dengan `ActiveOrderBanner`, **tidak** membatalkan order). |
| **Interaksi dan Motion** | Kamera peta mengikuti rute jemput (`motion-map`); perubahan status dibacakan TalkBack. |
| **Endpoint API Terkait** | `EP-HST-002` (`GET /api/v1/orders/{id}`), `EP-LOC-001` (`PUT /api/v1/drivers/me/location`), `EP-TRP-001` (`POST /api/v1/orders/{id}/events`), `EP-CNC-001` (`POST /api/v1/orders/{id}/cancellations`). |
| **Data Database Terkait** | `orders`, `order_status_history`, `driver_locations`, `drivers`. |

---

### `SCR-DRV-011` : Perjalanan Berlangsung dan Selesaikan Perjalanan

| Aspek | Spesifikasi |
|---|---|
| **Nama Screen** | Perjalanan Berlangsung dan Selesaikan Perjalanan (`SCR-DRV-011`) |
| **Tujuan** | Menampilkan rute menuju titik tujuan saat status `IN_TRIP`, terus mengirim lokasi GPS berkala (`EP-LOC-001`), dan menyelesaikan perjalanan secara aman (`COMPLETE_TRIP`). |
| **Aktor** | Driver (yang ditugaskan pada order `IN_TRIP`). |
| **Komponen UI** | `AppMapView` penuh (rute tujuan `brand` `#00AA13` + marker tujuan + atribusi peta di atas sheet), tombol kembali kiri atas (`48 dp`), chip *"Bantuan"* kanan atas (`48 dp`), tombol *"Navigasi"* & *"Lokasiku"*, persistent bottom sheet (`elevation-3`) berisi `OrderStatusChip` (*"Dalam perjalanan"*), judul tujuan `titleMedium` (`dropoff.address`), perkiraan biaya & label metode **Tunai**, dan sticky `AppPrimaryButton` **56 dp** *"Selesaikan Perjalanan"*. |
| **Susunan Layout** | Peta 60% atas + bottom sheet 40% bawah: chip status -> alamat tujuan menonjol -> baris perkiraan biaya Tunai -> CTA 56 dp *"Selesaikan Perjalanan"*. |
| **Informasi yang Ditampilkan** | Status `"Dalam perjalanan"`, `dropoff.address`, `distanceKm`, `estimatedFare` (atau label aturan tarif `TD-11`), metode `"Tunai"`. |
| **Tombol dan Aksi** | *"Selesaikan Perjalanan"* -> dialog konfirmasi (*"Selesaikan perjalanan sekarang?"*, *"Pastikan penumpang telah tiba di titik tujuan."*) -> *"Ya, Selesaikan"* memanggil `EP-TRP-001` (`event: "COMPLETE_TRIP"`, `version`). Chip *"Bantuan"* -> `SCR-DRV-017`. |
| **Validasi** | Wajib mengirim `orders.version`. Pembatalan rutin saat `IN_TRIP` **tidak tersedia** sampai kebijakan darurat `PRD_S:D-09` (`TD-13`) disetujui; kendala darurat diarahkan ke *"Bantuan"* (`SCR-DRV-017`). |
| **Loading State** | Spinner 20 dp pada tombol konfirmasi *"Ya, Selesaikan"*. |
| **Empty State** | Tidak berlaku. |
| **Error & Offline State** | Jika offline saat menekan Selesai: tampilkan pesan `"Koneksi terputus. Coba lagi saat sinyal kembali."`; jangan menandai perjalanan selesai secara lokal (`TD-37`). |
| **Navigasi Menuju Screen Lain** | Setelah `COMPLETE_TRIP` sukses (`200`): ke `SCR-DRV-012`. Chip *"Bantuan"* -> `SCR-DRV-017`. Tombol back -> `SCR-DRV-008` (`ActiveOrderBanner`). |
| **Interaksi dan Motion** | Dialog konfirmasi melindungi tombol *"Selesaikan Perjalanan"* agar tidak tertekan di saku atau saat kendaraan bergerak. |
| **Endpoint API Terkait** | `EP-HST-002`, `EP-LOC-001`, `EP-TRP-001`. |
| **Data Database Terkait** | `orders` (`status_pesanan`, `version`, `tarif`, `waktu_selesai`), `order_status_history`, `driver_locations`, `drivers`. |

---

### `SCR-DRV-012` : Ringkasan Perjalanan dan Informasi Pembayaran Tunai

| Aspek | Spesifikasi |
|---|---|
| **Nama Screen** | Ringkasan Perjalanan dan Informasi Pembayaran Tunai (`SCR-DRV-012`) |
| **Tujuan** | Menampilkan ringkasan perjalanan berstatus `COMPLETED` dan informasi status pembayaran Tunai secara terpisah (`EP-PAY-001`, `AC-I03`). |
| **Aktor** | Driver. |
| **Komponen UI** | Kartu banner `primary-container` + ikon centang `success` + judul `headlineSmall` *"Perjalanan selesai"*, `PriceSummary` (menampilkan `finalFare` jika `TD-11` sudah disahkan, atau `"Perkiraan biaya"` / keterangan menunggu `TD-11` bila `finalFare == null`), `PaymentMethodTile` (*"Tunai"*), `PaymentStatusChip` (*"Bayar tunai / PENDING"*), `InfoStrip` `warning-container` penjelasan gate `TD-14`, slot placeholder nonaktif `EP-PAY-002` (*"Konfirmasi Tunai menunggu aturan resmi TD-14"*), `AppPrimaryButton` 56 dp *"Kembali ke Beranda"*, dan `AppTextButton` *"Lihat Detail Riwayat"*. |
| **Susunan Layout & Wireframe Tekstual** | |

```text
+------------------------------------------+
| [Status: Perjalanan selesai]             |
|------------------------------------------|
| Ringkasan Biaya                          |
|   Layanan: Ojek ([X,X km])               |
|   Total biaya: [Rp[Nominal] / TBD TD-11] |
|------------------------------------------|
| Informasi Pembayaran                     |
|   Metode: Tunai                          |
|   Status: [Chip: Bayar tunai / PENDING]  |
|   Catatan: Perjalanan selesai tidak      |
|   otomatis menandai lunas (Gate TD-14)   |
|------------------------------------------|
| [Slot Nonaktif TBD TD-14:                |
|  Konfirmasi Tunai belum diaktifkan]      |
|------------------------------------------|
| [  Kembali ke Beranda (56dp)          ]  |
| [       Lihat Detail Riwayat          ]  |
+------------------------------------------+
```

| Aspek | Spesifikasi |
|---|---|
| **Informasi yang Ditampilkan** | `orderId`, `serviceCode`, `distanceKm`, `finalFare` (dari server; `null` sebelum `TD-11`), `paymentMethod = CASH`, `paymentStatus` dari `EP-PAY-001`. |
| **Tombol dan Aksi** | *"Kembali ke Beranda"* (`SCR-DRV-008`), *"Lihat Detail Riwayat"* (`SCR-DRV-014`). Tombol `EP-PAY-002` (`cash-confirm`) **tidak diaktifkan** dan status pembayaran tidak pernah diubah otomatis menjadi `PAID` sebelum `TD-14` (`PRD_S:D-18`) disetujui. |
| **Validasi** | Seluruh nominal dan status dibaca dari respons `EP-HST-002` dan `EP-PAY-001`; tidak ada perhitungan tarif lokal di Flutter. |
| **Loading State** | Skeleton pada baris biaya dan `PaymentStatusChip` saat `EP-PAY-001` dimuat. |
| **Empty State** | Tidak berlaku. |
| **Error & Offline State** | Gagal memuat `EP-PAY-001` menampilkan kartu error ringkas + tombol *"Muat Ulang Status Pembayaran"*. |
| **Navigasi Menuju Screen Lain** | Ke `SCR-DRV-008` atau `SCR-DRV-014`. |
| **Interaksi dan Motion** | Tombol kembali Android menuju `SCR-DRV-008` (tidak kembali ke `SCR-DRV-011` yang sudah selesai). |
| **Endpoint API Terkait** | `EP-HST-002` (`GET /api/v1/orders/{id}`), `EP-PAY-001` (`GET /api/v1/orders/{id}/payment`), *(Placeholder terblokir `TD-14`: `EP-PAY-002`)*. |
| **Data Database Terkait** | `orders` (`status_pesanan`, `tarif`, `tarif_estimasi`, `waktu_selesai`), `payments` (`metode_pembayaran`, `jumlah`, `status_pembayaran`, `waktu_bayar`). |

---

### `SCR-DRV-013` : Riwayat Pesanan

| Aspek | Spesifikasi |
|---|---|
| **Nama Screen** | Riwayat Pesanan (`SCR-DRV-013`) |
| **Tujuan** | Menampilkan daftar riwayat pesanan milik Driver dengan filter status dan periode (`AC-D08`). |
| **Aktor** | Driver. |
| **Komponen UI** | Standard Top App Bar (*"Riwayat Pesanan"*), baris `AppChip` filter horizontal (`Semua`, `Selesai`, `Dibatalkan`), daftar kartu riwayat (`ServiceIcon` 48 dp di tile tint, waktu `orderedAt`, `pickupAddress` -> `dropoffAddress`, `OrderStatusChip`, `PaymentStatusChip`, nominal `finalFare`/`estimatedFare`), pagination bawah, dan `AppBottomNav` (Tab 2 aktif). |
| **Susunan Layout & Wireframe Tekstual** | |

```text
+------------------------------------------+
| Riwayat Pesanan                          |
| [Chip: Semua] [Selesai] [Dibatalkan]     |
|------------------------------------------|
| +--------------------------------------+ |
| | [Ikon Ojek]  04 Des 2026, 12.18      | |
| | Jemput: [Alamat Jemput]              | |
| | Tujuan: [Alamat Tujuan]              | |
| | [Selesai] [Bayar tunai]  [RpNominal] | |
| +--------------------------------------+ |
|------------------------------------------|
| [Beranda] [Riwayat] [Pendapatan] [Akun]  |
+------------------------------------------+
```

| Aspek | Spesifikasi |
|---|---|
| **Informasi yang Ditampilkan** | `serviceName`, `orderedAt`, `pickupAddress`, `dropoffAddress`, `status`, `finalFare`/`estimatedFare`, `payment.status`. |
| **Tombol dan Aksi** | Tap chip filter -> panggil ulang `EP-HST-001` dengan parameter `status`; tap kartu -> buka `SCR-DRV-014`; *pull-to-refresh*; gulir ke bawah -> muat halaman berikutnya (`page + 1`). |
| **Validasi** | Daftar hanya menampilkan pesanan di mana `orders.driver_id` terikat pada token Driver. |
| **Loading State** | 4 kartu skeleton shimmer saat initial load; indikator muat ringkas di bagian bawah daftar saat pagination. |
| **Empty State** | Tanpa pesanan sama sekali: `"Belum ada riwayat pesanan. Pesanan yang Anda terima atau selesaikan akan tampil di sini."` + CTA *"Kembali ke Beranda"*. Filter kosong: `"Tidak ada pesanan untuk filter ini."` + CTA *"Tampilkan Semua"*. |
| **Error & Offline State** | `ErrorState` dengan tombol *"Coba lagi"*; bila tersedia cache lokal sebelumnya, tampilkan strip offline dan pertahankan daftar terakhir. |
| **Navigasi Menuju Screen Lain** | Ke `SCR-DRV-014`, atau pindah tab `AppBottomNav`. |
| **Interaksi dan Motion** | Daftar memakai `ListView.builder` agar tetap 60 fps pada riwayat panjang. |
| **Endpoint API Terkait** | `EP-HST-001` (`GET /api/v1/orders`). |
| **Data Database Terkait** | `orders`, `services`, `payments`. |

---

### `SCR-DRV-014` : Detail Riwayat Pesanan

| Aspek | Spesifikasi |
|---|---|
| **Nama Screen** | Detail Riwayat Pesanan (`SCR-DRV-014`) |
| **Tujuan** | Menampilkan rincian lengkap satu pesanan pada riwayat Driver: status, rute jemput-tujuan, kendaraan yang dipakai saat order tersebut, biaya, status pembayaran Tunai terpisah, dan linimasa `statusHistory`. |
| **Aktor** | Driver. |
| **Komponen UI** | Standard Top App Bar (*"Detail Pesanan"*), header ID pesanan + tombol salin `48 dp`, `OrderStatusChip`, kartu rute & kendaraan (`brandModel`, `plateNumber`, `distanceKm`, `durationMinutes`), `PriceSummary` + `PaymentStatusChip`, dan daftar vertikal linimasa `statusHistory`. *(Tombol ajukan keluhan tidak dirender sebelum `TD-21` / `PRD_S:D-24` disetujui).* |
| **Susunan Layout** | `SingleChildScrollView` ber-padding `space-lg` dengan seksi berjarak `space-xl`: Status & ID Pesanan -> Rute & Kendaraan -> Rincian Biaya & Pembayaran -> Linimasa Status. |
| **Informasi yang Ditampilkan** | `orderId`, `serviceName`, `vehicle` (`brandModel`, `plateNumber`), `pickup.address`, `dropoff.address`, `distanceKm`, `durationMinutes`, `estimatedFare`/`finalFare`, `cancellationFee`, `cancelledByRole`, `payment.method` & `payment.status`, `statusHistory`. |
| **Tombol dan Aksi** | Salin `orderId` (snackbar *"ID pesanan disalin"*), tombol kembali ke `SCR-DRV-013`. |
| **Validasi** | Seluruh nilai bersumber dari `EP-HST-002` dan `EP-PAY-001`. |
| **Loading State** | Skeleton 4 blok kartu sesuai struktur seksi. |
| **Empty State** | Tidak berlaku (layar detail ID spesifik). |
| **Error & Offline State** | `404` / gagal jaringan menampilkan `ErrorState` + *"Coba lagi"* atau *"Kembali ke Riwayat"*. |
| **Navigasi Menuju Screen Lain** | Kembali ke `SCR-DRV-013` atau `SCR-DRV-012`. |
| **Interaksi dan Motion** | Scroll vertikal mulus; tidak ada animasi berat. |
| **Endpoint API Terkait** | `EP-HST-002` (`GET /api/v1/orders/{id}`), `EP-PAY-001` (`GET /api/v1/orders/{id}/payment`). |
| **Data Database Terkait** | `orders`, `services`, `vehicles`, `payments`, `order_status_history`. |

---

### `SCR-DRV-015` : Pendapatan Driver

| Aspek | Spesifikasi |
|---|---|
| **Nama Screen** | Pendapatan Driver (`SCR-DRV-015`) |
| **Tujuan** | Menampilkan ringkasan dan daftar catatan pendapatan Driver berdasarkan data backend (`AC-D09`) dengan mematuhi Release Gate **`TD-15` (`PRD_S:D-17`)**. |
| **Aktor** | Driver. |
| **Komponen UI** | Standard Top App Bar (*"Pendapatan"*), baris `AppChip` filter periode (`Hari Ini`, `Minggu Ini`, `Pilih Tanggal`), `InfoStrip` `warning-container` bila `calculationRuleStatus == "PENDING_APPROVAL_TD_15"`, kartu ringkasan pendapatan (`totalGrossFare`, slot `totalCommission` & `totalNetEarnings`), daftar `InfoListTile` rincian per order (`items`), dan `AppBottomNav` (Tab 3 aktif). |
| **Susunan Layout & Wireframe Tekstual** | |

```text
+------------------------------------------+
| Pendapatan                               |
| [Hari Ini] [Minggu Ini] [Pilih Tanggal]  |
|------------------------------------------|
| [InfoStrip jika TD-15 belum disahkan:    |
|  Perhitungan komisi & pendapatan bersih  |
|  menunggu penetapan aturan resmi (TD-15)]|
|------------------------------------------|
| Ringkasan Periode                        |
|   Nilai perjalanan bruto:   [RpNominal]  |
|   Potongan komisi:   [Menunggu TD-15]    |
|   Pendapatan bersih: [Menunggu TD-15]    |
|------------------------------------------|
| Rincian per Pesanan                      |
|   Order #[ID]  | Bruto [RpNominal]       |
|   Status: PENDING_RULE                   |
+------------------------------------------+
| [Beranda] [Riwayat] [Pendapatan] [Akun]  |
+------------------------------------------+
```

| Aspek | Spesifikasi |
|---|---|
| **Informasi yang Ditampilkan** | `summary.totalGrossFare`, `summary.totalCommission`, `summary.totalNetEarnings`, `summary.calculationRuleStatus`, daftar `items` (`orderId`, `grossFare`, `commissionAmount`, `netEarnings`, `earningStatus`, `createdAt`). |
| **Tombol dan Aksi** | Filter rentang waktu (`from`, `to`), tap baris item untuk membuka `SCR-DRV-014` (`Detail Riwayat`), *pull-to-refresh*. |
| **Validasi** | **Aturan Gate `TD-15`:** Selama backend mengembalikan `commissionAmount: null` dan `netEarnings: null` (`PENDING_RULE`), Flutter **dilarang keras** menghitung persentase komisi di perangkat atau menampilkan angka perkiraan sebagai pendapatan bersih final (`R-17`, `R-38`). |
| **Loading State** | Skeleton kartu ringkasan + 3 baris daftar rincian. |
| **Empty State** | `"Belum ada catatan pendapatan pada periode ini. Selesaikan perjalanan untuk melihat ringkasan pendapatan."` + CTA *"Reset Filter"*. |
| **Error & Offline State** | `ErrorState` + *"Coba lagi"*; jika offline, pertahankan data cache terakhir dengan strip offline. |
| **Navigasi Menuju Screen Lain** | Ke `SCR-DRV-014` (tap item order), atau tab `AppBottomNav`. |
| **Interaksi dan Motion** | Angka nominal rata kanan dengan `tabularFigures`. |
| **Endpoint API Terkait** | `EP-ERN-001` (`GET /api/v1/drivers/me/earnings`). |
| **Data Database Terkait** | `driver_earnings` (`order_id`, `tarif_bruto`, `komisi_perusahaan`, `pendapatan_driver`, `status_pendapatan`, `calculated_at`, `created_at`), `orders`. |

---

### `SCR-DRV-016` : Akun, Profil, dan Pengaturan Perangkat

| Aspek | Spesifikasi |
|---|---|
| **Nama Screen** | Akun, Profil, dan Pengaturan Perangkat (`SCR-DRV-016`) |
| **Tujuan** | Menampilkan identitas baca-saja akun Driver, akses ke status verifikasi & kendaraan, kontrol status izin perangkat (Lokasi & Notifikasi Android 13+), akses Bantuan, dan keluar akun. |
| **Aktor** | Driver. |
| **Komponen UI** | Standard Top App Bar (*"Akun"*), kartu profil ringkas (`AppAvatar` inisial netral tanpa foto palsu `R-23`, `name`, `phone`, badge `verificationStatus`), grup `InfoListTile` *"Kemitraan"* & *"Perangkat dan Bantuan"*, `AppSecondaryButton` (border & teks `error`) *"Keluar dari Akun"*, dialog konfirmasi keluar (*"Keluar dari akun?"*), dan `AppBottomNav` (Tab 4 aktif). |
| **Susunan Layout & Wireframe Tekstual** | |

```text
+------------------------------------------+
| Akun                                     |
|------------------------------------------|
| [Avatar] [Nama Driver]                   |
|          [Nomor HP]  [Chip: APPROVED]    |
|------------------------------------------|
| Kemitraan                                |
|   Status Verifikasi & Dokumen        [>] |
|   Kendaraan Saya                     [>] |
| Perangkat dan Bantuan                    |
|   Izin Lokasi & Latar Belakang   [Aktif] |
|   Izin Notifikasi                [Aktif] |
|   Bantuan                            [>] |
|------------------------------------------|
| [      Keluar dari Akun (error)       ]  |
+------------------------------------------+
| [Beranda] [Riwayat] [Pendapatan] [Akun]  |
+------------------------------------------+
```

| Aspek | Spesifikasi |
|---|---|
| **Informasi yang Ditampilkan** | `name`, `phone`, `verificationStatus` (dari `EP-DRV-002`), status aktual izin OS Android (Lokasi foreground/background, Notifikasi). Tidak ada form ubah profil karena tidak tersedia endpoint `PATCH /drivers/me` pada `API_SPECIFICATION.md` (dicatat di Bagian O). |
| **Tombol dan Aksi** | *"Status Verifikasi & Dokumen"* (`SCR-DRV-007`), *"Kendaraan Saya"* (`SCR-DRV-006`), *"Izin Lokasi"* / *"Izin Notifikasi"* (buka dialog penjelasan atau Pengaturan Aplikasi Android), *"Bantuan"* (`SCR-DRV-017`), *"Keluar dari Akun"* -> dialog konfirmasi -> `EP-AUTH-008`. |
| **Validasi** | Jika Driver sedang menangani order aktif (`ON_TRIP`), dialog konfirmasi keluar mengingatkan bahwa keluar akun tidak membatalkan pesanan aktif di server (`DP Â§24.6`). |
| **Loading State** | Skeleton kartu profil saat memuat `EP-DRV-002`; spinner pada tombol *"Ya, Keluar"* saat `EP-AUTH-008` berjalan. |
| **Empty State** | Tidak berlaku. |
| **Error & Offline State** | Error memuat `EP-DRV-002` menampilkan `ErrorState` + *"Coba lagi"*. Jika `EP-AUTH-008` gagal karena offline, beri pilihan *"Coba lagi"* atau tetap bersihkan token lokal agar pengguna tidak terjebak (`TD-09`). |
| **Navigasi Menuju Screen Lain** | Ke `SCR-DRV-007`, `SCR-DRV-006`, `SCR-DRV-017`, atau `SCR-DRV-002` setelah logout. |
| **Interaksi dan Motion** | Dialog keluar memakai fokus awal pada *"Kembali"* dan warna `error` pada *"Ya, Keluar"*. |
| **Endpoint API Terkait** | `EP-DRV-002` (`GET /api/v1/drivers/me`), `EP-AUTH-008` (`DELETE /api/v1/auth/sessions/current`). |
| **Data Database Terkait** | `users`, `drivers`, `user_sessions`. |

---

### `SCR-DRV-017` : Sheet Bantuan dan Keluhan Kondisional

| Aspek | Spesifikasi |
|---|---|
| **Nama Screen** | Sheet Bantuan dan Keluhan Kondisional (`SCR-DRV-017`) |
| **Tujuan** | Memberikan akses cepat ke saluran Bantuan resmi dan nomor darurat terkonfigurasi (`EP-SUP-001`) baik dari perjalanan aktif maupun menu Akun. |
| **Aktor** | Driver. |
| **Komponen UI** | Modal bottom sheet (`HelpSheet`, `radius-xl`, `elevation: 0` di atas `scrim` 40%), drag handle 32 x 4 dp, judul `titleLarge` *"Butuh bantuan?"*, `InfoListTile` *"Hubungi dukungan"* dan *"Hubungi nomor darurat"*, serta keterangan kondisi bila kontak belum dikonfigurasi (`TD-22`). |
| **Susunan Layout** | Drag handle -> judul *"Butuh bantuan?"* -> 2 baris `InfoListTile` dengan tinggi sentuh `>= 48 dp` dan divider inset. |
| **Informasi yang Ditampilkan** | `supportChannel.type` & `contactValue`, `emergencyNumber` dari `EP-SUP-001`. |
| **Tombol dan Aksi** | Tap *"Hubungi dukungan"* -> buka saluran terkonfigurasi (`PHONE`/`WHATSAPP`/`EMAIL`/`WEB_URL`); tap *"Hubungi nomor darurat"* -> buka dialer perangkat dengan `tel:<emergencyNumber>` **tanpa memanggil otomatis** (`DP Â§24.5`). |
| **Validasi** | **Tanpa Nomor Fiktif (`TD-22`, `R-38`):** Bila `contactValue` atau `emergencyNumber` bernilai `null` (`isConfigured == false`), item tampil nonaktif dengan teks *"Belum dikonfigurasi pengelola sistem"*. **Keluhan In-App (`EP-SUP-002`):** Formulir pengajuan keluhan Driver **tidak dirender** sebelum **`PRD_S:D-24` (`TD-21`)** menyetujui cakupannya. |
| **Loading State** | Skeleton 2 baris `InfoListTile` saat memuat `EP-SUP-001`. |
| **Empty State** | Jika `isConfigured == false`: tampilkan pesan jelas *"Saluran dukungan dan nomor darurat belum dikonfigurasi."* |
| **Error & Offline State** | Jika offline saat membuka sheet, gunakan cache konfigurasi kontak terakhir yang valid agar panggilan darurat lewat dialer tetap dapat dibuka tanpa internet, atau tampilkan *"Gagal memuat info bantuan. Coba lagi."*. |
| **Navigasi Menuju Screen Lain** | Menutup modal kembali ke layar pemanggil (`SCR-DRV-010`, `011`, atau `016`) tanpa mengganggu order aktif. |
| **Interaksi dan Motion** | Tutup dengan gestur geser bawah, ketuk scrim, atau tombol back/`Escape`. |
| **Endpoint API Terkait** | `EP-SUP-001` (`GET /api/v1/support/config`), *(Gated `TD-21`: `EP-SUP-002`)*. |
| **Data Database Terkait** | `support_configs`, *(Gated: `complaints`)*. |

---

### `SCR-DRV-018` : Daftar Notifikasi Driver

| Aspek | Spesifikasi |
|---|---|
| **Nama Screen** | Daftar Notifikasi Driver (`SCR-DRV-018`) |
| **Tujuan** | Menampilkan daftar notifikasi *in-app* terkait hasil verifikasi dokumen, pesanan, dan informasi sistem (`EP-NTF-001`), serta menandai telah dibaca (`EP-NTF-002`). |
| **Aktor** | Driver. |
| **Komponen UI** | Standard Top App Bar (*"Notifikasi"*), daftar `InfoListTile` (penanda belum dibaca berupa titik 8 dp `primary` + label teks *"Baru"* agar tidak warna saja, judul `titleSmall`, isi `bodyMedium`, waktu `bodySmall`), pagination bawah, dan *pull-to-refresh*. |
| **Susunan Layout** | App Bar -> daftar vertikal dengan divider inset -> pagination bawah. |
| **Informasi yang Ditampilkan** | `title`, `body`, `eventType`, `isRead`, `createdAt`, `orderId` (bila ada). |
| **Tombol dan Aksi** | Tap item -> panggil `EP-NTF-002` (`{ "isRead": true }`) -> navigasikan ke `SCR-DRV-007` (untuk event verifikasi) atau `SCR-DRV-014` (bila memiliki `orderId`). |
| **Validasi** | Hanya menampilkan notifikasi milik `user_id` pada token aktif. |
| **Loading State** | 4 baris skeleton shimmer saat memuat `EP-NTF-001`. |
| **Empty State** | `"Belum ada notifikasi. Kabar verifikasi akun dan aktivitas pesanan akan muncul di sini."` |
| **Error & Offline State** | `ErrorState` + tombol *"Coba lagi"* (atau strip offline bila ada cache). |
| **Navigasi Menuju Screen Lain** | Ke `SCR-DRV-007`, `SCR-DRV-014`, atau kembali ke `SCR-DRV-008`. |
| **Interaksi dan Motion** | Status belum dibaca diumumkan pada TalkBack sebagai *"Belum dibaca, [judul], [isi]"*. |
| **Endpoint API Terkait** | `EP-NTF-001` (`GET /api/v1/notifications`), `EP-NTF-002` (`PATCH /api/v1/notifications/{id}`). |
| **Data Database Terkait** | `notifications` (`id`, `user_id`, `order_id`, `event_type`, `title`, `body`, `payload_json`, `is_read`, `read_at`, `created_at`). |

---

## H. User Flow

### H.1 Alur Penggunaan Utama Driver (11 Tahap)

1. **Registrasi dan Login (`SCR-DRV-001` -> `002` / `003` -> `004`):** Driver baru mendaftar di `SCR-DRV-003` (`EP-AUTH-001`) dan memverifikasi OTP di `SCR-DRV-004` (`EP-AUTH-002`), atau Driver lama masuk melalui `SCR-DRV-002` (`EP-AUTH-004`).
2. **Melengkapi Profil, Dokumen, dan Kendaraan (`SCR-DRV-005` -> `006` -> `007`):** Driver menginisialisasi profil (`EP-DRV-001`), mengunggah `KTP`, `SIM`, dan `STNK` (`EP-DRV-004`), mendaftarkan kendaraan Ojek/Mobil (`EP-VEH-001`), lalu memantau pemeriksaan Admin (`EP-DRV-005`) di `SCR-DRV-007`. Jika ditolak, Driver mengunggah ulang lewat `SCR-DRV-005`.
3. **Mengaktifkan Status Online (`SCR-DRV-008`):** Setelah `status_verifikasi == 'APPROVED'`, Driver memilih kendaraan aktif (`TD-36`), memastikan izin lokasi & notifikasi tersedia (`TD-37`), lalu menekan **Aktifkan Online** (`EP-DRV-003`). Aplikasi mulai mengirim GPS (`EP-LOC-001`) dan memantau tawaran (`EP-MTC-001`).
4. **Menerima Permintaan Pesanan (`SCR-DRV-009`):** Modal `SCR-DRV-009` muncul dengan badge layanan, jarak ke jemput, alamat jemput & tujuan, perkiraan biaya Tunai, dan timer hitung mundur `expiresAt`.
5. **Menyetujui atau Menolak Pesanan (`SCR-DRV-009`):** Driver menekan **Terima Pesanan** (`EP-MTC-002`) untuk klaim atomik (`ACCEPTED`) menuju `SCR-DRV-010`, atau menekan **Tolak** (`EP-MTC-003`) dan kembali siaga di `SCR-DRV-008`.
6. **Menuju Lokasi Penjemputan (`SCR-DRV-010`):** Driver menekan **Menuju Titik Jemput** (`START_PICKUP` -> `DRIVER_EN_ROUTE`) sambil melihat rute dan mengirim koordinat GPS berkala (`EP-LOC-001`).
7. **Mengonfirmasi Tiba di Penjemputan (`SCR-DRV-010`):** Jika `PRD_S:D-23` menetapkan status/event wajib kedatangan, Driver menekan **Sudah Tiba di Titik Jemput** (`DRIVER_ARRIVED`); jika tidak diwajibkan (`TBD`), tahap ini langsung ke mulai perjalanan.
8. **Memulai Perjalanan (`SCR-DRV-010` -> `011`):** Setelah Pelanggan naik, Driver mengonfirmasi **Mulai Perjalanan** (`START_TRIP` -> `IN_TRIP`) dan berpindah ke `SCR-DRV-011`.
9. **Menyelesaikan Perjalanan (`SCR-DRV-011` -> `012`):** Di tujuan, Driver menekan **Selesaikan Perjalanan** dan mengonfirmasi dialog (`COMPLETE_TRIP` -> `COMPLETED`).
10. **Melihat Informasi Pembayaran (`SCR-DRV-012`):** Layar memuat biaya server (`EP-HST-002`) dan status pembayaran Tunai (`EP-PAY-001`). Status selesai tetap terpisah dari pelunasan (`TD-14` menentukan konfirmasi lunas `EP-PAY-002`).
11. **Melihat Riwayat dan Pendapatan (`SCR-DRV-013`, `014`, `015`):** Driver meninjau daftar pesanan di tab Riwayat (`EP-HST-001` -> `EP-HST-002`) dan catatan pendapatan di tab Pendapatan (`EP-ERN-001`, komisi & pendapatan bersih final menunggu `TD-15`).

### H.2 Diagram Alur Utama Driver

```mermaid
flowchart TD
  S["SCR-DRV-001 Splash Screen"] -->|"Belum punya sesi"| L["SCR-DRV-002 Masuk"]
  L -->|"Daftar mitra baru"| R["SCR-DRV-003 Registrasi Driver"]
  R --> O["SCR-DRV-004 Verifikasi OTP"]
  L -->|OTP login sesuai policy Owner Revision 9| O
  O -->|"Registrasi sukses"| P["SCR-DRV-005 Profil & Unggah Dokumen"]
  P --> V["SCR-DRV-006 Data Kendaraan"]
  V --> ST["SCR-DRV-007 Status Verifikasi Mitra"]
  S -->|"Sesi valid: belum APPROVED"| ST
  ST -->|"REJECTED: unggah ulang"| P
  S -->|"Sesi valid: APPROVED"| H["SCR-DRV-008 Beranda Driver (OFFLINE)"]
  ST -->|"APPROVED"| H
  H -->|"Pilih kendaraan + Aktifkan Online"| ON["SCR-DRV-008 Mode ONLINE (Menunggu Pesanan)"]
  ON -->|"Tawaran masuk EP-MTC-001"| OF["SCR-DRV-009 Modal Permintaan Pesanan"]
  OF -->|"Tolak / Timeout"| ON
  OF -->|"Terima EP-MTC-002 (ACCEPTED)"| PK["SCR-DRV-010 Menuju Penjemputan"]
  PK -->|"Batal sebelum trip (Gated TD-13)"| ON
  PK -->|"START_PICKUP / DRIVER_ARRIVED (TBD) -> START_TRIP"| TR["SCR-DRV-011 Perjalanan Berlangsung (IN_TRIP)"]
  TR -->|"COMPLETE_TRIP (COMPLETED)"| FN["SCR-DRV-012 Ringkasan & Pembayaran Tunai (TD-14)"]
  FN -->|"Kembali ke Beranda"| H
  H --> HS["SCR-DRV-013 & 014 Riwayat Pesanan"]
  H --> ER["SCR-DRV-015 Pendapatan (Gated TD-15)"]
```

---

## I. Status dan Kondisi UI

Sepuluh kondisi UI berikut terikat ketat pada nilai status `DATABASE.md` dan `API_SPECIFICATION.md` tanpa menciptakan status baru:

| Kondisi / Status UI | Nilai Status Backend | Screen | Tampilan Visual (Warna + Ikon + Teks) | Aksi Utama Tersedia |
|---|---|---|---|---|
| **1. Driver offline** | `drivers.status_ketersediaan = 'OFFLINE'` | `SCR-DRV-008` | Chip `surface-variant` + ikon nonaktif + teks `"Kamu sedang Offline"`; peta menampilkan posisi terakhir. | Tombol 56 dp `primary` **"Aktifkan Online"** + pilih kendaraan aktif. |
| **2. Driver online** | `drivers.status_ketersediaan = 'ONLINE'` *(transisi baru aktif)* | `SCR-DRV-008` | App bar `brand`, chip `primary-container` + ikon sinyal + teks `"Online"`, info kendaraan aktif terpilih. | Tombol 56 dp outlined **"Matikan Online"**; klien mulai mengirim `EP-LOC-001`. |
| **3. Menunggu pesanan** | `drivers.status_ketersediaan = 'ONLINE'` dengan `EP-MTC-001` kosong (`[]`) | `SCR-DRV-008` | Chip `primary-container` + ikon radar/sinyal statis + teks `"Menunggu pesanan di sekitar Anda"`; tanpa animasi pulsing berulang (`R-19`). | Tetap siaga memantau `EP-MTC-001` atau ketuk **"Matikan Online"**. |
| **4. Mendapatkan permintaan** | `order_offers.status_penawaran = 'PENDING'` | `SCR-DRV-009` | Modal bottom sheet di atas `scrim` 40%, badge layanan, hitung mundur `expiresAt` (`displayMedium`), rute jemput-tujuan, perkiraan biaya Tunai. | **"Terima Pesanan"** (`56 dp primary`) dan **"Tolak"** (`56 dp outlined error`). |
| **5. Pesanan diterima** | `orders.status_pesanan = 'ACCEPTED'` | `SCR-DRV-010` | Chip `info-container` + ikon info + teks `"Pesanan diterima"`, nama tampilan Pelanggan & alamat jemput. | Tombol 56 dp `primary` **"Menuju Titik Jemput"** (`START_PICKUP`), opsi batal (gated `TD-13`), chip **"Bantuan"**. |
| **6. Menuju penjemputan** | `orders.status_pesanan = 'DRIVER_EN_ROUTE'` | `SCR-DRV-010` | Peta rute jemput `accent-orange`, chip `info-container` `"Menuju penjemputan"`, judul `headlineSmall` `"Menuju titik jemput"`. | **"Sudah Tiba di Titik Jemput"** *(bila `DRIVER_ARRIVED` disetujui `PRD_S:D-23`)* atau **"Mulai Perjalanan"** (`START_TRIP`). |
| **7. Tiba di penjemputan *(TBD)*** | `orders.status_pesanan = 'DRIVER_ARRIVED'` *(Opsional/TBD `PRD_S:D-23`)* | `SCR-DRV-010` | Chip `primary-container` + ikon pin tiba + teks `"Tiba di titik jemput"` *(hanya aktif bila `PRD_S:D-23` mengesahkan status tersendiri)*. | Tombol 56 dp `primary` **"Mulai Perjalanan"** (`START_TRIP`). |
| **8. Perjalanan berlangsung** | `orders.status_pesanan = 'IN_TRIP'` | `SCR-DRV-011` | Peta rute tujuan `brand`, chip `info-container` `"Dalam perjalanan"`, alamat tujuan menonjol, perkiraan biaya Tunai. | Tombol 56 dp `primary` **"Selesaikan Perjalanan"** (dengan dialog konfirmasi) + chip **"Bantuan"**. |
| **9. Perjalanan selesai** | `orders.status_pesanan = 'COMPLETED'`; `payments.status_pembayaran = 'PENDING'/'UNPAID'` | `SCR-DRV-012` | Kartu status `primary-container` + ikon centang `success` + `"Perjalanan selesai"`; `PaymentStatusChip` terpisah `"Bayar tunai"` tanpa otomatis `PAID`. | **"Kembali ke Beranda"**; slot `EP-PAY-002` tetap nonaktif sampai `TD-14` disahkan. |
| **10. Pesanan dibatalkan** | `orders.status_pesanan = 'CANCELLED'` (`cancelled_by_role`, `cancellation_fee`) | `SCR-DRV-010` / `014` | Chip `surface-variant` `"Dibatalkan"` (atau `warning-container` bila ada `cancellation_fee` dari server), keterangan aktor pembatal tanpa menyalahkan. | **"Kembali ke Beranda"**; tercatat pada `SCR-DRV-013` Riwayat. |

---

## J. Interaksi dengan API

### J.1 Matriks Komunikasi API per Screen

Seluruh interaksi mengacu ke kontrak `API_SPECIFICATION.md` v0.2. Endpoint/field baru tetap berstatus Proposed sampai disahkan.

| Screen | Endpoint API | Data Diminta (`GET` / Params) | Data Dikirim (`Body` / `Header`) | Respons Ditampilkan | Kondisi Gagal & Penanganan Koneksi Terputus | Pembaruan Status |
|---|---|---|---|---|---|---|
| `SCR-DRV-001` | `EP-AUTH-005`, `EP-DRV-002` | Header `Authorization: Bearer` | `refreshToken` (saat access token expired) | Routing ke `002`, `005`, `007`, atau `008` berdasar `verificationStatus` | `401` -> ke `SCR-DRV-002`; timeout/offline -> tombol *"Coba lagi"* tanpa hapus token lokal | Validasi sesi & profil |
| `SCR-DRV-002` | `EP-AUTH-004`, `EP-AUTH-006`, `EP-AUTH-007` | Tidak ada | `identity`, `password`, `clientType: "DRIVER_APP"`, `deviceInfo` (atau `challengeId`, `newPassword`) | Token disimpan ke `FlutterSecureStorage`; masuk aplikasi | `401` kredensial salah; `403` suspend/mismatch/pending OTP; `429` lockout; offline -> pesan coba lagi | Buat sesi di `user_sessions` |
| `SCR-DRV-003` | `EP-AUTH-001` | Tidak ada | `name`, `phone`, `email`, `password`, `gender`, `role: "driver"` | `challengeId`, `maskedTarget`, `expiresAt`, `resendAvailableAt` | `409` identitas sudah ada; `422` validasi field; `503` layanan OTP gangguan; offline -> pertahankan form | Buat `users` (`PENDING_OTP`) |
| `SCR-DRV-004` | `EP-AUTH-002`, `EP-AUTH-003` | Tidak ada | `challengeId`, `code` (verify) / `challengeId` (resend) | Token sesi (registrasi/login) atau `resetVerified` | `422` OTP salah/expired; `429` batas percobaan / cooldown; offline -> pertahankan `challengeId` | `users.status_akun = 'ACTIVE'` |
| `SCR-DRV-005` | `EP-DRV-001`, `EP-DRV-002`, `EP-DRV-004`, `EP-DRV-005` | Profil & status tiap dokumen | `{}` (`EP-DRV-001`); `documentType`, `documentNumber`, `file` multipart (`EP-DRV-004`) | Status dokumen `PENDING` & `documentVersion` | `413`/`422` format/ukuran file invalid; gagal upload/offline -> simpan input lokal untuk ulang | `drivers.status_verifikasi -> UNDER_REVIEW` |
| `SCR-DRV-006` | `EP-PRC-001`, `EP-VEH-001`, `EP-VEH-002` | Daftar layanan `OJEK`/`MOBIL` & daftar kendaraan | `serviceCode`, `vehicleType`, `brandModel`, `plateNumber`, `stnkNumber` | Daftar kendaraan + `verificationStatus` + `isActive` | `409` plat duplikat; `422` layanan invalid; offline -> tampil cache kendaraan terakhir | Tambah `vehicles` / pilih `vehicleId` lokal untuk `EP-DRV-003` |
| `SCR-DRV-007` | `EP-DRV-005`, `EP-AUTH-008` | Profil verifikasi & dokumen Driver | Tidak ada (`DELETE /sessions/current` bila keluar) | `overallStatus`, `verificationNote`, `documents[]` | Error jaringan/offline -> tombol *"Muat Ulang Status"* | Pantau hasil Admin (`APPROVED`/`REJECTED`) |
| `SCR-DRV-008` | `EP-DRV-002`, `EP-DRV-003`, `EP-VEH-002`, `EP-LOC-001`, `EP-MTC-001`, `EP-HST-001`, `EP-ERN-001`, `EP-NTF-001` | Profil, kendaraan, offers, order terbaru (`?page=1&limit=10`), ringkas bruto, `unreadCount` | `availabilityStatus` (`ONLINE`/`OFFLINE`), `vehicleId`, koordinat GPS | Status ketersediaan, `ActiveOrderBanner`, peta, badge notifikasi | `403` belum `APPROVED`/kendaraan invalid; `409` masih ada order aktif; offline -> strip offline & cegah toggle sepihak | `drivers.status_ketersediaan` & posisi terbaru |
| `SCR-DRV-009` | `EP-MTC-001`, `EP-MTC-002`, `EP-MTC-003` | Tawaran `PENDING` aktif | `offerId` (accept/reject) + `reason` opsional (`reject`) | Detail tawaran + countdown `expiresAt` | `409` `ORDER_ALREADY_CLAIMED` / `OFFER_EXPIRED` -> info jelas & tutup modal; offline -> cegah klaim palsu | `ACCEPTED` & `drivers.status_ketersediaan = 'ON_TRIP'` |
| `SCR-DRV-010` | `EP-HST-002`, `EP-LOC-001`, `EP-TRP-001`, `EP-CNC-001` | Detail order `id` | `event` (`START_PICKUP`, `DRIVER_ARRIVED` [TBD], `START_TRIP`), `version`, GPS, batal (`action`, `version`) | Peta rute jemput, nama Pelanggan, tombol status | `409 VERSION_CONFLICT` -> fetch ulang `EP-HST-002`; offline -> strip offline, tunda mutasi sampai pulih | `DRIVER_EN_ROUTE` -> (`DRIVER_ARRIVED` TBD) -> `IN_TRIP` / `CANCELLED` |
| `SCR-DRV-011` | `EP-HST-002`, `EP-LOC-001`, `EP-TRP-001` | Detail order `id` | `event: "COMPLETE_TRIP"`, `version`, koordinat GPS | Peta rute tujuan, CTA Selesaikan Perjalanan | `409 VERSION_CONFLICT` -> sinkron ulang; offline saat tekan Selesai -> tolak selesai lokal | `COMPLETED` (pembayaran tetap terpisah) |
| `SCR-DRV-012` | `EP-HST-002`, `EP-PAY-001`, *(Placeholder `EP-PAY-002`)* | Detail order & data `payments` | Tidak ada (`EP-PAY-002` tidak dipanggil sebelum `TD-14`) | `finalFare` (`TD-11`), metode Tunai, `PaymentStatusChip` | Gagal muat -> tombol *"Muat Ulang Status Pembayaran"* | Tetap `COMPLETED`; pembayaran tetap `PENDING`/`UNPAID` |
| `SCR-DRV-013` | `EP-HST-001` | `status`, `from`, `to`, `page`, `limit` | Tidak ada | Daftar riwayat order + `PaymentStatusChip` | Gagal jaringan -> `ErrorState`; offline -> cache + strip offline | Baca-saja |
| `SCR-DRV-014` | `EP-HST-002`, `EP-PAY-001` | `id` order | Tidak ada | Rute, kendaraan, biaya, `statusHistory`, pembayaran | `404` / error jaringan -> `ErrorState` | Baca-saja |
| `SCR-DRV-015` | `EP-ERN-001` | `from`, `to`, `page`, `limit` | Tidak ada | `summary` & `items` (komisi/bersih `null` sebelum `TD-15`) | Offline -> cache + strip offline; error -> *"Coba lagi"* | Baca-saja (`PENDING_RULE` sebelum `TD-15`) |
| `SCR-DRV-016` | `EP-DRV-002`, `EP-AUTH-008` | Profil Driver | Tidak ada (`DELETE /sessions/current`) | Profil baca-saja, menu verifikasi/kendaraan, izin OS, keluar | Gagal logout jaringan -> opsi coba lagi atau bersihkan token lokal (`TD-09`) | Cabut sesi di `user_sessions` |
| `SCR-DRV-017` | `EP-SUP-001`, *(Gated `EP-SUP-002`)* | Konfigurasi saluran dukungan & darurat | Tidak ada (`EP-SUP-002` diblokir sebelum `TD-21`) | Saluran dukungan & nomor darurat (atau `null`) | Offline -> pakai cache kontak terverifikasi terakhir; dialer telepon tetap bekerja tanpa internet | Baca-saja (`support_configs`) |
| `SCR-DRV-018` | `EP-NTF-001`, `EP-NTF-002` | `isRead`, `page`, `limit` | `{ "isRead": true }` | Daftar notifikasi & `unreadCount` | Error jaringan -> `ErrorState` + *"Coba lagi"* | `notifications.is_read = TRUE` |

### J.2 Usulan Perubahan API yang Teridentifikasi (`Proposed / TBD`, Jangan Digunakan Sebelum Disahkan)

Sesuai ketentuan bahwa dokumen desain tidak boleh mengarang endpoint baru, celah berikut dicatat sebagai usulan tinjauan terhadap `API_SPECIFICATION.md`:

1. **Data Pelanggan Minimal pada `EP-HST-002` (`GET /api/v1/orders/{id}`):** Deskripsi `EP-HST-002` menyebut Driver menerima nama panggilan/tampilan Pelanggan, tetapi contoh payload JSON-nya saat ini belum menyertakan objek `"customer": { "displayName": "..." }` maupun field kontak telepon bila `DP:D-04` / `TD-22` menyetujui tombol telepon ke Pelanggan. Usulan: lengkapi skema response `EP-HST-002` dengan `customer.displayName` (dan saluran telepon/relay hanya jika disetujui `TD-22`).
2. **Pemilihan Kendaraan Aktif tanpa Harus Online (`TD-36`):** Saat ini `vehicleId` hanya dapat dikirim lewat `EP-DRV-003` (`PATCH /api/v1/drivers/me/availability`), sehingga mengubah kendaraan aktif saat tetap `OFFLINE` hanya tersimpan lokal di perangkat. Usulan: jika sinkronisasi pilihan kendaraan di server saat `OFFLINE` dibutuhkan lintas perangkat, pertimbangkan mengizinkan `PATCH /api/v1/drivers/me/availability` menerima `availabilityStatus: "OFFLINE"` bersama `vehicleId`, atau menambah field khusus sesuai keputusan `TD-36`.
3. **Kaitan `STNK` per Kendaraan pada `EP-DRV-004` (`TD-36`):** Jika satu Driver mendaftarkan lebih dari satu kendaraan di `SCR-DRV-006`, unggah dokumen `STNK` di `EP-DRV-004` belum memiliki field opsional `vehicleId` untuk mengaitkan berkas STNK ke kendaraan tertentu.
4. **Konfigurasi Bantuan Khusus Driver (`EP-SUP-001`):** Contoh response `EP-SUP-001` memakai `configKey: "CUSTOMER_ACTIVE_ORDER_HELP"`. Perlu konfirmasi pada `TD-22` apakah Driver memakai konfigurasi yang sama atau parameter query/key khusus `DRIVER_ACTIVE_ORDER_HELP`.

---

## K. Responsivitas dan Aksesibilitas

### K.1 Responsivitas Layar Android (`R-03`, `DP Â§17`)
- **Kelas Lebar (menggunakan `LayoutBuilder` / `MediaQuery.sizeOf`, bukan deteksi model ponsel):**
  - **Compact (`< 360 dp`, uji wajib `320 dp`):** Margin horizontal `16 dp`. Pada `SCR-DRV-009`, tombol `"Tolak"` dan `"Terima Pesanan"` otomatis membungkus vertikal (*wrap*) atau memperbolehkan teks 2 baris pada text scale `200%` tanpa overflow horizontal.
  - **Baseline (`360â€“411 dp`):** Acuan desain `360 x 800 dp`, orientasi portrait terkunci di Fase 1 (`TD-20`).
  - **Medium (`412â€“599 dp`):** Lebar kartu dan bottom sheet melebar proporsional dengan padding `16 dp`.
  - **Expanded (`>= 600 dp`):** Formulir dan daftar dibatasi lebar maksimum `560 dp` terpusat; bottom sheet di atas peta dapat tampil sebagai panel samping `400 dp` agar peta tetap terbaca.
- **Safe Area dan Keyboard:** Memakai `MediaQuery.paddingOf` / `viewPaddingOf` untuk status bar dan gestur navigasi Android edge-to-edge, serta `MediaQuery.viewInsetsOf` pada layar form (`SCR-DRV-002`..`006`) agar input aktif dan sticky CTA tidak tertutup keyboard virtual.
- **Text Scaling 200%:** Seluruh tombol, kartu, list tile, dan `AppBottomNav` memakai tinggi minimum (`ConstrainedBox(minHeight:)` / `minimumSize`), bukan tinggi tetap, dan tanpa `overflow: hidden` yang memotong teks.

### K.2 Aksesibilitas, Kontras, dan Dukungan Keyboard (`R-25`, `R-32`, `R-39`)
- **Area Sentuh:** Minimum **48 x 48 dp** untuk seluruh kontrol interaktif dan minimum **56 dp tinggi** (`[Proposed Driver]`) untuk tombol aksi operasional jalan raya, dengan jarak antar target `>= 8 dp`.
- **Kontras Warna dan Feedback Non-Warna:** Seluruh pasangan warna teks dan komponen interaktif memenuhi WCAG AA (`>= 4,5:1` teks normal, `>= 3:1` teks besar & batas non-teks). Status tidak pernah hanya mengandalkan warna (selalu warna + ikon + label teks).
- **Dukungan Keyboard dan Pembaca Layar (TalkBack):** Urutan fokus mengikuti tata letak visual (`FocusTraversalOrder`); seluruh kontrol aktif memakai ring fokus 2 dp `primary`; tombol/ikon kustom dilengkapi `Semantics` lengkap; perpindahan status order diumumkan melalui *live region* (`SemanticsService.announce`); modal dan dialog dapat ditutup dengan tombol *back* / `Escape` tanpa mengeksekusi aksi destruktif.
- **Preferensi Gerak:** Menghormati `MediaQuery.disableAnimations` dengan mengganti animasi sheet dan kamera peta menjadi transisi instan.

### K.3 Izin Lokasi, Notifikasi, dan Aplikasi di Background (`TD-37`, `TD-18`)
- **Izin Lokasi (Foreground dan Background):**
  - Sebelum memunculkan dialog izin sistem Android, tampilkan layar/dialog penjelasan kontekstual mengenai tujuan penggunaan lokasi (pencocokan pesanan terdekat dan pemantauan perjalanan Pelanggan).
  - Bila izin lokasi ditolak atau GPS mati saat di Beranda (`SCR-DRV-008`), Driver **dilarang** beralih ke `ONLINE`; tampilkan `InfoStrip` `warning-container` dengan tombol *"Atur izin"* / *"Nyalakan lokasi"*.
  - Bila izin lokasi dicabut atau GPS mati saat sedang menjalankan order aktif (`SCR-DRV-010`/`011`), tampilkan peringatan menonjol + akses cepat *"Bantuan"* (`SCR-DRV-017`) dan **jangan** membatalkan perjalanan secara otomatis di klien (`TECHNICAL_PLAN.md` Â§12, `TD-37`).
- **Aplikasi di Background dan Foreground Service:** Saat Driver `ONLINE` atau `ON_TRIP` dan membuka aplikasi navigasi eksternal atau meminimalkan aplikasi, pembaruan lokasi berkala (`EP-LOC-001`) memerlukan *Android Foreground Service* dengan notifikasi persisten yang jelas sesuai aturan Android. Aplikasi tidak boleh menjanjikan pembaruan *real-time* bila OS menghentikan proses karena penghemat baterai; backend menandai lokasi sebagai *stale* sesuai ambang `TD-37`.
- **Izin Notifikasi (Android 13+):** Diminta secara kontekstual sebelum Driver pertama kali mengaktifkan `ONLINE` agar tawaran pesanan masuk (`EP-MTC-001`, `TD-18`) tidak terlewat.

---

## L. Keamanan dan Privasi

1. **Minimisasi Data Pelanggan ke Driver (`PRD_S:AC-I05`, `LP:NFR-06`):**
   - Pada `SCR-DRV-009` (sebelum pesanan diterima), Driver **tidak melihat** nama maupun kontak Pelanggan, hanya rute jemput-tujuan, jarak, layanan, dan perkiraan biaya.
   - Pada `SCR-DRV-010` dan `SCR-DRV-011` (setelah pesanan diterima), Driver hanya melihat nama tampilan Pelanggan yang dibutuhkan untuk penjemputan, alamat jemput, dan tujuan. Email, riwayat pesanan Pelanggan lain, atau data pribadi di luar trip tidak pernah dikirim atau ditampilkan.
2. **Keamanan Dokumen Persyaratan (`TD-27`):**
   - Nomor KTP, SIM, dan STNK disimpan terenkripsi (`AES-256-GCM`) di server dan tidak ditampilkan kembali dalam bentuk teks utuh di layar status maupun akun (`SCR-DRV-005`..`007`, `016`). Berkas foto/PDF disimpan di *private storage* tanpa URL publik.
3. **Pengelolaan Sesi dan Penyimpanan Token (`TD-09`):**
   - Access token dan refresh token wajib disimpan di `FlutterSecureStorage` (Android Keystore), bukan `SharedPreferences` polos.
   - Kode OTP tidak boleh dicetak ke log atau ditampilkan pada notifikasi layar kunci yang tidak aman.
   - Jika sesi berakhir saat order masih aktif, pesanan tetap berjalan di backend; setelah Driver masuk ulang, `SCR-DRV-008` memulihkan akses ke trip lewat `ActiveOrderBanner`.
4. **Logout (`EP-AUTH-008`):**
   - Logout dari `SCR-DRV-016` atau `SCR-DRV-007` wajib melalui dialog konfirmasi, mencabut sesi aktif di `user_sessions`, dan menghapus token dari `FlutterSecureStorage`.
5. **Pembatasan Akses Berdasarkan Role dan Status Verifikasi:**
   - Endpoint autentikasi memastikan hanya akun `role = "driver"` yang dapat masuk ke `clientType: "DRIVER_APP"`.
   - Driver dengan `status_verifikasi != 'APPROVED'` dibatasi hanya pada alur verifikasi/dokumen/kendaraan (`SCR-DRV-005`..`007`) dan keluar akun; mode `ONLINE` dan penerimaan order diblokir di UI dan backend (`403 Forbidden`).

---

## M. Batasan MVP

Desain Aplikasi Driver wajib mematuhi seluruh pembatasan Fase 1:
- **Empat layanan resmi:** Driver mempertahankan alur Ojek (`MOTOR`) dan Mobil (`MOBIL`); alur menerima/menyelesaikan pesanan Makanan dan Kirim ditambahkan secara konseptual. Penugasan, kendaraan Kirim, operasi merchant, tarif, dan fase rilis tetap TBD; jangan menampilkan penugasan yang belum didukung backend.
- **Pembayaran Tunai dan Release Gate `TD-14` (`PRD_S:D-18`):**
  - Hanya metode **Tunai (`CASH`)** yang tampil. Pembayaran non-tunai, dompet/saldo Driver, dan payment gateway (Midtrans) **tidak aktif**.
  - Pada `SCR-DRV-012`, status `COMPLETED` tidak pernah mengubah `PaymentStatusChip` menjadi `Lunas` (`PAID`). Tombol konfirmasi terima uang tunai (`EP-PAY-002`) tetap berbentuk **placeholder nonaktif `TBD`** sebelum `TD-14` disetujui.
- **Komisi dan Pendapatan Bersih Release Gate `TD-15` (`PRD_S:D-17`):**
  - `SCR-DRV-008` dan `SCR-DRV-015` dilarang menghitung atau menampilkan angka potongan komisi maupun pendapatan bersih final sebelum formula, pembulatan, dan aturan pembatalan disahkan pada `TD-15`. Selama `calculationRuleStatus == "PENDING_APPROVAL_TD_15"`, UI hanya menampilkan nilai bruto yang tersedia dan keterangan jujur menunggu penetapan aturan.
- **Fitur gated/TBD:** chat internal (`DP:D-04`), rating/ulasan (`PRD_S:FR-19`), insentif Driver, pengajuan keluhan in-app sebelum keputusan `TD-21`, penggantian Driver/tujuan (`TD-30`), dan tema gelap tetap mengikuti gate masing-masing. Promo resmi Pelanggan/Admin menurut CR-001; insentif Driver tidak disamakan dengan Promo.

---

## N. Traceability Matrix

| Screen | Fitur | FR PRD (`PRD_S:` / Sumber) | Acceptance Criteria (`PRD_S`) | Endpoint API (`API_SPECIFICATION.md`) | Data Database (`DATABASE.md`) |
|---|---|---|---|---|---|
| `SCR-DRV-001` | Splash & cek sesi | `PRD_S:Â§6.2.A` (`LP:FR-05`) | `AC-D11` *(turunan)* | `EP-AUTH-005`, `EP-DRV-002` | `user_sessions`, `users`, `drivers` |
| `SCR-DRV-002` | Login & reset kata sandi | `PRD_S:Â§6.2.A` (`LP:FR-05`) | `AC-D11` *(turunan)* | `EP-AUTH-004`, `EP-AUTH-006`, `EP-AUTH-007` | `users`, `user_sessions`, `otp_challenges` |
| `SCR-DRV-003` | Registrasi akun Driver | `PRD_S:FR-02`, `FR-03` (`LP:FR-01`) | `AC-D01` | `EP-AUTH-001` | `users`, `otp_challenges` |
| `SCR-DRV-004` | Verifikasi kode OTP | `PRD_S:FR-03` (`LP:FR-02`) | `AC-P02` *(mencakup Driver)* | `EP-AUTH-002`, `EP-AUTH-003` | `otp_challenges`, `users`, `user_sessions` |
| `SCR-DRV-005` | Profil & unggah dokumen | `PRD_S:FR-02`, `FR-04` (`LP:FR-03`) | `AC-D01`, `AC-D02` | `EP-DRV-001`, `EP-DRV-002`, `EP-DRV-004`, `EP-DRV-005` | `drivers`, `driver_documents` |
| `SCR-DRV-006` | Data & pilih kendaraan | `PRD_S:FR-02`, `FR-06`, `Â§6.2.B` (`LP:FR-03`) | `AC-D01`, `AC-D04`, `AC-P09` | `EP-PRC-001`, `EP-VEH-001`, `EP-VEH-002` | `vehicles`, `services`, `drivers` |
| `SCR-DRV-007` | Status verifikasi mitra | `PRD_S:FR-05`, `Â§6.2.B` (`LP:FR-04`) | `AC-D03` | `EP-DRV-005`, `EP-AUTH-008` | `drivers`, `driver_documents` |
| `SCR-DRV-008` | Beranda & Online/Offline | `PRD_S:FR-10`, `FR-13`, `FR-18`, `FR-24`, `Â§6.2.C` | `AC-D04`, `AC-I02`, `AC-I07` | `EP-DRV-002`, `EP-DRV-003`, `EP-VEH-002`, `EP-LOC-001`, `EP-MTC-001`, `EP-HST-001`, `EP-ERN-001`, `EP-NTF-001` | `drivers`, `vehicles`, `orders`, `driver_locations`, `order_offers`, `driver_earnings`, `notifications` |
| `SCR-DRV-009` | Permintaan pesanan masuk | `PRD_S:FR-11`, `FR-12` (`LP:FR-11`, `FR-12`) | `AC-D05`, `AC-D06`, `AC-I07` | `EP-MTC-001`, `EP-MTC-002`, `EP-MTC-003` | `order_offers`, `orders`, `services`, `drivers` |
| `SCR-DRV-010` | Menuju jemput & mulai trip | `PRD_S:FR-09`, `FR-13`, `FR-14` (`LP:FR-13`, `FR-14`) | `AC-D07`, `AC-P09`, `AC-P10`, `AC-I02` | `EP-HST-002`, `EP-LOC-001`, `EP-TRP-001`, `EP-CNC-001` | `orders`, `order_status_history`, `driver_locations`, `drivers` |
| `SCR-DRV-011` | Perjalanan berlangsung & selesai | `PRD_S:FR-13`, `FR-14` (`LP:FR-13`, `FR-14`) | `AC-D07`, `AC-P10`, `AC-I02` | `EP-HST-002`, `EP-LOC-001`, `EP-TRP-001` | `orders`, `order_status_history`, `driver_locations`, `drivers` |
| `SCR-DRV-012` | Ringkasan & bayar Tunai | `PRD_S:FR-16` (`LP:FR-16`, `FR-17`) | `AC-D10` *(gated `TD-14`)*, `AC-I03` | `EP-HST-002`, `EP-PAY-001`, *(Placeholder `EP-PAY-002`)* | `orders`, `payments` |
| `SCR-DRV-013` | Riwayat pesanan | `PRD_S:FR-15` (`LP:FR-15`) | `AC-D08` | `EP-HST-001` | `orders`, `services`, `payments` |
| `SCR-DRV-014` | Detail riwayat | `PRD_S:FR-15`, `FR-16` (`LP:FR-15`) | `AC-D08`, `AC-I03` | `EP-HST-002`, `EP-PAY-001` | `orders`, `services`, `vehicles`, `payments`, `order_status_history` |
| `SCR-DRV-015` | Pendapatan Driver | `PRD_S:FR-18` (`LP:FR-18`) | `AC-D09` *(gated `TD-15`)* | `EP-ERN-001` | `driver_earnings`, `orders` |
| `SCR-DRV-016` | Akun, profil & izin OS | `PRD_S:Â§6.2.A`, `Â§6.2.B` (`LP:FR-05`) | `AC-D03`, `AC-D11` | `EP-DRV-002`, `EP-AUTH-008` | `users`, `drivers`, `user_sessions` |
| `SCR-DRV-017` | Bantuan & keluhan kondisional | `PRD1:FR-010`, `PRD_S:FR-20` *(konflik `AC-P11`)* | `AC-P11` *(Bantuan)*; Keluhan Driver `TBD D-24` | `EP-SUP-001`, *(Gated `EP-SUP-002`)* | `support_configs`, *(Gated `complaints`)* |
| `SCR-DRV-018` | Daftar notifikasi in-app | `PRD_S:FR-24` (`LP:FR-24`) | `AC-I07`, `AC-I02` | `EP-NTF-001`, `EP-NTF-002` | `notifications` |

---

## O. Konflik Antardokumen dan Daftar Keputusan TBD

### O.1 Konflik dan Inkonsistensi Antardokumen yang Diidentifikasi

Sesuai ketentuan proyek, konflik berikut **tidak diputuskan sepihak** dan dicatat beserta dampaknya pada desain Driver:

| No | Konflik / Inkonsistensi Sumber | Dampak pada Desain Aplikasi Driver | Status |
|---|---|---|---|
| 1 | **Informasi Pelanggan pada `EP-HST-002` vs `DP:D-04`:** `DESIGN_PELANGGAN.md` (`DP:D-04`) mengizinkan opsi tombol telepon selama trip aktif, sedangkan skema JSON `EP-HST-002` di `API_SPECIFICATION.md` belum mencantumkan objek `customer` (nama tampilan/kontak) maupun nomor telepon terproteksi. | Tombol telepon Pelanggan pada `SCR-DRV-010` belum dapat diaktifkan dan harus ditandai `TBD` (`TD-22`) sambil menunggu penambahan `customer.displayName` / mekanisme kontak pada `EP-HST-002`. | **TBD (`TD-22`)** |
| 2 | **Keluhan (`PRD_S:FR-20`) vs Bantuan (`AC-P11`, `PRD1:FR-010`):** `PRD_S:FR-20` memetakan keluhan ke `AC-P11` (yang sebenarnya menguji akses Bantuan), sedangkan `PRD_S:D-24` belum memutuskan apakah Driver dapat mengajukan keluhan in-app di MVP. | `SCR-DRV-017` memisahkan Bantuan (`EP-SUP-001`) yang aktif dari form pengajuan keluhan Driver (`EP-SUP-002`) yang tetap nonaktif. | **TBD (`TD-21`)** |
| 3 | **Konfigurasi Bantuan `EP-SUP-001`:** Contoh payload `API_SPECIFICATION.md` menggunakan `configKey: "CUSTOMER_ACTIVE_ORDER_HELP"`. Belum ditegaskan apakah Driver berbagi saluran yang sama atau memakai key terpisah. | `SCR-DRV-017` mengonsumsi `EP-SUP-001` apa adanya dan menampilkan empty state jujur bila konfigurasi kosong (`isConfigured: false`). | **TBD (`TD-22`)** |
| 4 | **Ketiadaan Endpoint Ubah Profil Driver & Pemilihan Kendaraan saat `OFFLINE`:** `API_SPECIFICATION.md` memiliki `PATCH /customers/me` (`EP-CUST-002`), tetapi tidak menyediakan `PATCH /drivers/me`; selain itu `vehicleId` hanya dikirim saat `EP-DRV-003` (`PATCH /drivers/me/availability`). | `SCR-DRV-016` bersifat baca-saja untuk data profil (`EP-DRV-002`), dan `SCR-DRV-006` menyimpan pilihan `vehicleId` secara lokal sampai dikirim ke `EP-DRV-003` saat mengaktifkan `ONLINE`. | **TBD (`TD-36`)** |
| 5 | **STNK pada `EP-DRV-004` vs `EP-VEH-001` untuk Multi-Kendaraan:** `EP-DRV-004` mengunggah dokumen `STNK` tanpa field `vehicleId`, sedangkan `EP-VEH-001` juga meminta `stnkNumber` per kendaraan. | Pada `SCR-DRV-005` dan `SCR-DRV-006`, perlu kejelasan apakah 1 unggahan STNK mencukupi verifikasi awal atau setiap kendaraan tambahan memerlukan berkas STNK tersendiri. | **TBD (`TD-36`)** |
| 6 | **Dark Mode Lebih Awal untuk Driver (`DP` Lampiran E vs `DP Â§0.4` / `PRD_S Â§4.2`):** Lampiran E `DESIGN_PELANGGAN.md` menyarankan dark mode lebih awal untuk kenyamanan Driver di malam hari, sedangkan Fase 1 terkunci pada tema terang. | `DESIGN_DRIVER.md` tetap mengunci tema terang di Fase 1 dan menandai dark mode sebagai `TBD` agar tidak ada mode gelap yang gagal kontras (`R-34`). | **TBD (`TD-20` / `DP:D-10`)** |
| 7 | **Target `NFR-02` dan Frekuensi Lokasi (`LP` vs `PRD_S` vs `DP`):** `LP:NFR-02` = update GPS 3â€“5 detik, `PRD_S:NFR-02` = 1.000 pengguna, dan `DP Â§19.9` = batas UI rebuild 1 Hz. | Aplikasi Driver memisahkan frekuensi kirim API (`EP-LOC-001`) dari batas render UI peta (1 Hz), sementara ambang stale dan background service mengikuti `TD-37`. | **TBD (`TD-33`, `TD-37`)** |
| 8 | **Ketiadaan Nomor FR Login/RBAC (`LP:FR-05`) di `PRD_S`:** `PRD_S` tidak memberi nomor FR khusus untuk login & manajemen sesi (hanya `AC-D11` sebagai catatan turunan). | `SCR-DRV-001`, `002`, dan `016` tetap mengacu pada `LP:FR-05` dan `PRD_S:AC-D11` sebagai kebutuhan wajib MVP. | **Terkonfirmasi via `TD-31` & `LP:FR-05`** |
| 9 | Skenario Laporan lama | Superseded where it excludes Makanan/Kirim: CR-001 menetapkan empat layanan resmi; tarif, status, kendaraan dan fase layanan baru tetap TBD. Skenario lain mengikuti keputusan lama. |

### O.2 Daftar Keputusan `TBD` yang Memengaruhi Desain Driver

| ID Keputusan | Bagian Desain Terdampak | Permasalahan yang Belum Final | Dampak Jika Belum Disetujui | Rekomendasi |
|---|---|---|---|---|
| **`TD-35` (`PRD_S:D-05`, `DP:D-07`, `D-11`)** | `SCR-DRV-001`, `002`, paket `design_system` | Nama aplikasi, logo final, dan ekstraksi paket `design_system` bersama Pelanggan dan Driver. | Desain memakai placeholder `[AppName]` dan `[LOGO]`; token harus disinkronkan manual antar proyek Flutter. | Tetapkan nama/logo resmi dan buat paket `design_system` bersama di `FrontEnd/`. |
| **`TD-07` (`PRD_S:D-03`, `DP:D-05`)** | `SCR-DRV-008`, `010`, `011` (`AppMapView`) | Penyedia peta, rute, navigasi, serta syarat logo/atribusi peta. | Peta & rute hanya diuji via adapter/stub; posisi atribusi harus diverifikasi pada SDK terpilih. | Gunakan satu penyedia peta lintas Pelanggan, Driver, dan Admin di balik `AppMapView`. |
| TD-08 dan TD-09 (PRD_S D-07/D-08) | SCR-DRV-002/003/004 | Policy konseptual identitas, OTP, password, dan sesi Owner-approved pada Revision 9. Residual terbuka: provider/konfigurasi dan keamanan produksi, storage sesi/password history, rate limit teknis, serta digit count OTP yang belum diputuskan Owner. | Screen scope tidak berarti runtime siap; digit count dan detail implementasi tetap belum final. | Pertahankan tampilan sebagai desain/gated; digit count OPEN/TBD sampai Owner memutuskan dan seluruh gate implementasi tetap berlaku. |
| **`TD-36`** | `SCR-DRV-005`, `006`, `007`, `008` | Pemilihan kendaraan aktif untuk Driver multi-kendaraan, verifikasi per kendaraan, dan keterkaitan STNK per kendaraan. | Pemilihan `vehicleId` saat `OFFLINE` dan alur verifikasi kendaraan kedua belum terkunci. | Wajibkan 1 kendaraan aktif `APPROVED` cocok layanan sebelum `ONLINE`, dan evaluasi field `vehicleId` pada `EP-DRV-004`. |
| **`TD-37` dan `TD-28` (`PRD_S:D-20`)** | `SCR-DRV-008`, `010`, `011`, `016` | Izin lokasi latar belakang, konfigurasi *foreground service*, ambang *stale*, dan penanganan saat GPS dimatikan ketika trip aktif. | Risiko OS mematikan update lokasi di background saat Driver membuka aplikasi peta eksternal. | Jalankan *foreground service* dengan notifikasi persisten saat `ONLINE`/`ON_TRIP` dan tampilkan `InfoStrip` jujur saat sinyal/izin bermasalah. |
| **`TD-12` dan `TD-13` (`PRD_S:D-09`, `D-13`, `D-23`)** | `SCR-DRV-009`, `010`, `011` | Durasi `expiresAt`, alasan wajib tolak, status/tombol wajib `DRIVER_ARRIVED`, hak & biaya pembatalan Driver, serta batas ukuran file dokumen (`EP-DRV-004`). | Tombol `DRIVER_ARRIVED` dan `Batalkan pesanan` di `SCR-DRV-010` belum dapat dikunci sebagai perilaku final. | Baca countdown `expiresAt` langsung dari backend; aktifkan `DRIVER_ARRIVED` & pembatalan Driver hanya via flag setelah aturan sah. |
| **`TD-11` (`PRD_S:D-25`)** | `SCR-DRV-009`..`014` | Formula tarif Ojek & Mobil serta penetapan `"Total biaya"` final saat `COMPLETED`. | `SCR-DRV-009` dan `012` tidak boleh menampilkan harga produksi final sebelum rumus disahkan. | Render `estimatedFare` / `finalFare` 100% dari backend dan tampilkan keterangan jujur bila `null`. |
| **`TD-14` (`PRD_S:D-18`) [Release Gate]** | `SCR-DRV-012` | Aktor pengonfirmasi, waktu pencatatan, bukti, dan penanganan sengketa pelunasan Tunai. | `SCR-DRV-012` tidak boleh mengaktifkan tombol konfirmasi lunas; status pembayaran tetap `PENDING`/`UNPAID`. | Pertahankan slot placeholder nonaktif untuk `EP-PAY-002` sampai `TD-14` disahkan. |
| **`TD-15` (`PRD_S:D-17`) [Release Gate]** | `SCR-DRV-008`, `015` | Formula komisi perusahaan, pendapatan bersih Driver, pembulatan, dan dampak pembatalan. | `SCR-DRV-015` hanya menampilkan nilai bruto dan keterangan `PENDING_RULE`. | Larang perhitungan komisi di klien Flutter; tampilkan nilai `commissionAmount`/`netEarnings` hanya dari server. |
| **`TD-21` (`PRD_S:D-24`) dan `TD-22` (`PRD_S:D-06`, `D-10`)** | `SCR-DRV-010`, `014`, `016`, `017` | Cakupan keluhan in-app Driver (`EP-SUP-002`), saluran Bantuan (`EP-SUP-001`), dan kontak telepon Pelanggan (`DP:D-04`). | Form keluhan Driver dan tombol telepon Pelanggan tetap nonaktif/tersembunyi sampai diputuskan. | Pisahkan Bantuan (`EP-SUP-001`) dari Keluhan (`EP-SUP-002`); lengkapi skema `EP-HST-002` bila tombol telepon disetujui. |
| **`TD-18` (`PRD_S:D-19`)** | `SCR-DRV-009`, `016`, `018` | Penyedia push notification (mis. FCM), *full-screen intent* / suara tawaran masuk, dan pemetaan kanal per peristiwa. | Penawaran pesanan saat app diminimalkan bergantung pada mekanisme push/polling yang disepakati (`TD-06`). | Gunakan `SCR-DRV-018` in-app sebagai dasar dan tambahkan channel notifikasi prioritas Android 13+ setelah `TD-18` disetujui. |
| **`TD-20` dan `DP:D-10`** | Seluruh aplikasi Driver | Dukungan tema gelap lebih awal bagi Driver dan versi minimum SDK Android (`minSdk`/`targetSdk`). | Fase 1 tetap terkunci pada tema terang hingga tema gelap diverifikasi kontrasnya (Â§26 `DP`). | Evaluasi akselerasi tema gelap pada tinjauan desain Driver dan kunci `minSdk` API 24. |

---

## P. Checklist Validasi dan Delivery Gate

### P.1 Checklist Validasi Konsistensi Dokumen Sumber

| No | Kriteria Validasi | Status | Hasil Pemeriksaan |
|---|---|---|---|
| 1 | Semua screen memiliki dasar kebutuhan di `PRD_S`, `LP`, dan `TECHNICAL_PLAN.md` | **Lulus** | 18 screen (`SCR-DRV-001`..`018`) memetakan seluruh kebutuhan Driver dan seluruh 24 kandidat screen tercatat alasannya pada Bagian F & N. |
| 2 | User flow tidak bertentangan dengan `PRD_S` dan *state machine* `TECHNICAL_PLAN.md` | **Lulus** | Alur mengikuti urutan `ACCEPTED` -> `DRIVER_EN_ROUTE` -> (`DRIVER_ARRIVED` TBD) -> `IN_TRIP` -> `COMPLETED`; tombol *back* kembali ke Beranda dan tidak membatalkan pesanan. |
| 3 | Interaksi sesuai `API_SPECIFICATION.md` v0.2 tanpa endpoint karangan | **Lulus** | Endpoint lama dipertahankan; endpoint CR-001 hanya digunakan sebagai rancangan Proposed/gated sampai disahkan. |
| 4 | Data/kolom terlacak ke `DATABASE.md` v0.2 | **Lulus** | Entitas/field Proposed tidak dianggap sebagai skema aktif atau migrasi. |
| 5 | Design System konsisten dengan `DESIGN_PELANGGAN.md` v3.4.0 | **Lulus** | Mewarisi token warna, tipografi Rubik, spacing 4 dp, radius, elevasi, dan rasio kontras AA; ekstensi komponen ditandai `[Proposed Driver]`. |
| 6 | Status perjalanan dan pembayaran konsisten serta terpisah (`COMPLETED` != `PAID`) | **Lulus** | `SCR-DRV-012` memisahkan status `COMPLETED` dari `PaymentStatusChip`; `EP-PAY-002` tetap placeholder nonaktif sampai `TD-14`. |
| 7 | Fitur gated tidak diaktifkan tanpa keputusan | **Lulus** | Promo dikelola Pelanggan/Admin, bukan Driver. FOOD/DELIVERY resmi dalam scope produk tetapi fase dan operasi Driver TBD. Non-tunai, payment gateway, rating, chat, ganti tujuan/Driver tetap mengikuti keputusan/gate masing-masing (`TD-14`, `TD-15`, `TD-21`). |
| 8 | Hak akses Driver sesuai aturan sistem | **Lulus** | Driver non-`APPROVED` dibatasi pada onboarding/verifikasi (`SCR-DRV-005`..`007`); data Pelanggan dan nomor dokumen terenkripsi diminimalkan. |

### P.2 Antislop Delivery Gate (Mode `DURING`)

- **Hard Gate (`R-02`, `R-03`, `R-17`, `R-18`, `R-23`..`R-28`, `R-32`..`R-40`):**
  - `R-02`: 0 karakter em dash di seluruh isi `DESIGN_DRIVER.md`; seluruh copy berbahasa Indonesia alami dan *sentence case*.
  - `R-03`: Cakupan responsif 320 / 360 / 412 / >= 600 dp, safe area, `viewInsetsOf`, tanpa overflow horizontal, target sentuh >= 48 dp (56 dp untuk aksi jalan raya).
  - `R-17`, `R-18`, `R-23`, `R-36`, `R-38`: Tidak ada statistik palsu, testimoni, nama fiktif, atau klaim tak berbukti; seluruh wireframe memakai placeholder eksplisit (`[AppName]`, `[LOGO]`, `[Nama Driver]`, `[Nominal]`).
  - `R-24`, `R-26`: Seluruh tab & tombol mengarah ke screen/endpoint nyata atau ditandai nonaktif/gated `TBD`.
  - `R-25`: Seluruh pasangan warna mengacu rasio WCAG AA terhitung pada `DESIGN_PELANGGAN.md` Â§18.1 (`primary` 4,52:1, `text-primary` 16,48:1, `text-secondary` 5,78:1, `error` 4,98:1).
  - `R-27`: Setiap screen berdata mendefinisikan Loading, Empty (bila berlaku), Error, dan Offline state beserta penyebab dan aksi pemulihan.
  - `R-32`, `R-39`: Urutan fokus, *live region* status, label semantik ikon/tombol, dan `MediaQuery.disableAnimations` terdokumentasi.
  - `R-35`: Karena keluaran tahap ini berupa dokumen spesifikasi desain (tanpa kode Flutter sesuai Ketentuan Â§5.9), verifikasi build dan *click-through* aktual belum dapat dijalankan pada tahap ini dan wajib dijalankan saat fase implementasi Flutter.
- **Purpose-Gate, Liveliness, & Quality Locks:**
  - Dial `ENERGY 2 / RHYTHM 2 / MOTION 1` dan alasan satu baris (`R-31`) tercatat pada Bagian D.
  - Bebas dari gradien dekoratif acak, emoji dekoratif (`R-04`), glow berlebih (`R-13`), animasi loop berulang (`R-19`), dan buzzword generik (`R-16`).

## CR-001 ? Tambahan Operasional Makanan, Kirim, dan Promo (6 Desember 2026)

**Versi dokumen: 0.3.** ID screen SCR-DRV-001..018 tetap dipertahankan. Kode layanan kanonis: OJEK, MOBIL, FOOD, DELIVERY. Fase rilis belum ditetapkan.

### Cakupan Driver

- Aplikasi Driver tetap satu aplikasi Flutter. Driver menerima pekerjaan sesuai assignment server; aplikasi Merchant tidak diasumsikan.
- Ojek/Mobil mempertahankan proses kendaraan dan perjalanan yang telah ditentukan.
- Makanan menambahkan informasi merchant, item, jumlah, alamat antar dan instruksi operasional hanya dari data pesanan server. Cara merchant menerima/menolak, menyiapkan dan menyerahkan pesanan serta berkomunikasi dengan Driver TBD.
- Kirim menambahkan pickup/dropoff dan ringkasan barang dari data pesanan. Jenis kendaraan, kategori/ukuran/berat barang, verifikasi pengirim/penerima, bukti serah terima, dan larangan barang TBD.
- Promo tidak dikelola Driver. Nilai pesanan dan diskon hanya dibaca dari server; Driver tidak mengubahnya.

### Incoming offer dan pekerjaan aktif

SCR-DRV-009 menampilkan badge empat layanan. Untuk FOOD, tampilkan merchant/alamat pickup, ringkasan item dan tujuan bila backend mengirimnya. Untuk DELIVERY, tampilkan pickup/dropoff dan deskripsi kiriman yang diizinkan. Timer, biaya, status dan tindakan hanya mengikuti response backend. Jangan membuka identitas/kontak Pelanggan sebelum aturan privasi mengizinkan.

SCR-DRV-010..012 mempertahankan alur Ojek/Mobil. Transisi khusus FOOD/DELIVERY tidak boleh disamakan dengan perjalanan penumpang sebelum PRD menetapkan state machine. UI memakai status backend dan hanya menampilkan tindakan bila server mengizinkan transisi.

### Kendaraan dan matching

Eligibility selalu diverifikasi backend. Ojek ke MOTOR dan Mobil ke MOBIL dipertahankan. Kendaraan/kemampuan DELIVERY TBD. Penugasan FOOD mengikuti backend; jenis kendaraan dan jarak kelayakan tidak diasumsikan. Klien tidak memaksakan kendaraan.

### Riwayat, notifikasi, dan laporan

Riwayat menerima empat kode layanan. Total, komisi dan pendapatan hanya data server; formula komisi tetap TBD. Notifikasi menyebut jenis layanan dan tindakan berikutnya tanpa mengarang waktu/status. Empty/error/offline state tidak mengubah status order.

### Acceptance dan gate

- AC-D12: offer Makanan menampilkan ringkasan order dari backend; terima/tolak lewat aksi berizin.
- AC-D13: offer Kirim menampilkan detail yang diizinkan; matching memvalidasi kapabilitas sebelum assignment.
- State machine dan tindakan baru tetap gated oleh keputusan CR-001 yang relevan.

## Riwayat Revisi

| Versi | Tanggal | Perubahan |
|---|---|---|
| 0.3 | 6 Desember 2026 | Menambahkan layanan resmi Makanan/Kirim, informasi tugas Driver dan gate operasional; keputusan kendaraan/merchant TBD. |


