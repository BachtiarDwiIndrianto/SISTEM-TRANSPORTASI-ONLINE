# DESIGN_PELANGGAN.md — Design System Sistem Transportasi Online (Identitas Visual & Aplikasi Pelanggan)

> **Addendum Design Freeze Final (9 Desember 2026):** baseline resmi adalah 27 screen Customer dari proyek Stitch yang ada, Design System Urban Prestige — Burnished Amber. Ikuti [Design Freeze Final](DESIGN_FREEZE_FINAL.md), [Master Feature List Final](MASTER_FEATURE_LIST_FINAL.md), dan [Feature-to-Screen Matrix Final](FEATURE_TO_SCREEN_MATRIX_FINAL.md). Addendum ini menggantikan hitungan layar/tema lama dan keputusan MVP yang bertentangan. Keputusan fitur tidak mengubah Technical Decision atau kontrak teknis.

**Versi:** 3.5.1 (rekonsiliasi prompt Google Stitch dan token warna) · **Tanggal revisi:** 6 Desember 2026 · **Cakupan:** identitas visual bersama + Aplikasi Pelanggan (Flutter, Android)
**Dokumen terkait:** `DESIGN_DRIVER.md` (aplikasi Driver), `DESIGN_ADMIN.md` (website Admin React), dan `DESIGN_MANAGER.md` (website Manajer React) — dokumen turunan tersedia terpisah sebagai draft, lihat §0.5 dan Lampiran E.
**Referensi karakter visual:** cover "Gojek UI Design". Dokumen ini adalah inspirasi karakter visual, bukan salinan aset merek.

---

## 0. Cara Membaca, Cakupan, dan Status Keputusan

### 0.1 Label keandalan nilai

| Label | Arti |
|---|---|
| ✅ **Observed** | Terlihat jelas pada gambar referensi. |
| ≈ **Estimate** | Perkiraan dari proporsi visual (skala ±0,93 px/dp). Verifikasi dengan color picker atau desain asli. |
| 💡 **Recommendation** | Keputusan desain untuk produk ini; tidak berasal dari referensi. |
| 🧮 **Computed** | Dihitung (mis. rasio kontras WCAG 2.1) dari nilai HEX di dokumen ini. |

### 0.2 Label fase dan status keputusan

| Label | Arti |
|---|---|
| **[F1]** | Label fase pada rancangan UI historis, terutama alur Ojek/Mobil; bukan keputusan fase rilis CR-001 atau batas scope desain. |
| **[F2]** | Label prioritas/fase desain historis. Tidak mengecualikan layanan atau Promo dari scope UI CR-001; transaksi dan tampilan ketersediaan mengikuti keputusan rilis/backend. Komponen F2 boleh ditampilkan sebagai desain konseptual/gated bila relevan. |
| 🔒 **Ditetapkan** | Bersumber dari ketentuan proyek (brief) atau identitas visual yang dipertahankan. |
| 🟡 **Perlu konfirmasi** `D-xx` | Rekomendasi yang belum diputuskan. Lihat register §0.7. Sebelum dikonfirmasi, gunakan **nilai default** yang tertulis. |

### 0.3 Prinsip token dan prioritas aturan
- **Token adalah sumber kebenaran.** Bagian komponen merujuk token (`space-md`, `radius-lg`, …), bukan angka mentah.
- Satuan: **dp** untuk dimensi dan letter spacing, **sp** untuk ukuran teks.
- Urutan prioritas jika aturan bertentangan: **§18 Accessibility > §4–9 token > §11–16 komponen > §24–25 pola halaman**.
- Jangan membuat fitur, layar, atau komponen yang tidak tercantum di dokumen ini. Jika perlu komponen baru, dokumentasikan dulu (§20 aturan 16).

### 0.4 Cakupan produk dan fase

🔒 **Struktur proyek:** Aplikasi Pelanggan (Flutter, Android) · Aplikasi Driver (Flutter, Android) · Website Admin (React) · Website Manajer (React).
🔒 **Dokumen ini mencakup:** identitas visual bersama + Aplikasi Pelanggan.

| Area | Rancangan lama [F1] / scope UI CR-001 | Catatan lama [F2] / hal TBD |
|---|---|---|
| Layanan | Ojek, Mobil, Makanan, Kirim memiliki representasi UI; availability dan transaksi mengikuti konfigurasi/fase rilis TBD | Belanja, Pulsa, Tiket tidak ditetapkan |
| Autentikasi | **Login wajib sebelum masuk aplikasi** (Splash → Masuk → Verifikasi kode); policy konseptual mengikuti Owner Decision Record Revision 9: nomor HP/email dan OTP SMS/WhatsApp/email | Provider dan integrasi aktual belum dipilih/diaktifkan; metode login tambahan |
| Pemesanan | Ojek/Mobil mengikuti alur lama §24; Makanan/Kirim mengikuti rancangan UI §29. Status transaksi/availability mengikuti backend dan gate | Pesan terjadwal, mode hemat |
| Keselamatan | **Tingkat 1:** info driver dan kendaraan, rute, ETA, entri **Bantuan** (dukungan dan nomor darurat) 🟡 D-14 | Tingkat 2: bagikan perjalanan; Tingkat 3: SOS |
| Peta | Peta dengan marker, rute, dan **atribusi penyedia yang selalu terlihat**; penyedia 🟡 D-05 | — |
| Pembayaran | Tunai dipertahankan untuk Ojek/Mobil; ringkasan, status dan riwayat. Metode Makanan/Kirim TBD; jangan menyamakan placeholder dengan metode yang tersedia | Dompet digital/saldo, kartu saldo, metode tambahan |
| Beranda | App bar + empat layanan adaptif, status ketersediaan, `ActiveOrderBanner`, serta Promo resmi sesuai data |
| Navigasi | Bottom Navigation Beranda · Aktivitas · Akun; Promo ditampilkan pada Beranda dan konteks transaksi, pola tab tambahan tetap TBD |
| Tema | Terang | Gelap (§26) |
| Bahasa | Bahasa Indonesia 🔒 | Lokalisasi tambahan 🟡 D-12 |

> **Scope desain berbeda dari availability transaksi.** Seluruh layanan resmi dan Promo boleh memiliki representasi UI/UX, termasuk state belum tersedia. Transaksi hanya ditawarkan sebagai tersedia bila fase/aturan yang disahkan dan konfigurasi backend mengonfirmasinya. Makanan, Kirim, dan Promo adalah scope resmi CR-001.

### 0.5 Keluarga dokumen desain

| Dokumen | Cakupan | Status |
|---|---|---|
| `DESIGN_PELANGGAN.md` (ini) | Identitas visual, token, komponen dasar, Aplikasi Pelanggan | Draft tersedia |
| `DESIGN_DRIVER.md` | Aplikasi Driver (Flutter): status online/offline, pekerjaan, navigasi, pendapatan | Draft v0.3; belum disetujui/final |
| `DESIGN_ADMIN.md` | Website Admin (React): operasi sesuai permission, verifikasi Driver dan pemantauan | Draft v0.2; belum disetujui/final |
| `DESIGN_MANAGER.md` | Website Manajer (React): laporan read-only dan agregat | Draft v0.2; belum disetujui/final |

Aturan pembagian:
1. **Token identitas** (warna, tipografi, spacing, radius, elevasi, ikon) berasal dari dokumen ini. Dokumen turunan boleh **menambah** token khusus, tidak boleh **mengubah** nilai token yang ada tanpa memperbarui dokumen ini.
2. **Jangan mencampur** antarmuka Pelanggan, Driver, Admin, dan Manajer dalam satu desain halaman. Pelanggan dan Driver adalah aplikasi mobile; Admin dan Manajer adalah website dengan kebutuhan dan hak akses berbeda. Pola tabel operasional Admin tidak otomatis menjadi pola dashboard Manajer.
3. Aplikasi Pelanggan dan Driver sebaiknya berbagi satu paket Flutter `design_system` 🟡 D-11. Website Admin dan Manajer (React) mengonsumsi token identitas yang sama lewat CSS variables/theme dari Lampiran A, tetapi boleh memiliki layout dan komponen khusus per peran.

### 0.6 Glosarium istilah baku

| Istilah | Definisi / penggunaan |
|---|---|
| **Pelanggan** | Pengguna yang memesan layanan |
| **Driver** | Pengemudi mitra (ojek/mobil); selalu ditulis "Driver" |
| **Admin** | Pengelola operasional sistem melalui website |
| **Manajer** | Pihak manajemen perusahaan yang menerima dan menganalisis laporan transaksi serta kinerja layanan untuk evaluasi, strategi, dan pengembangan bisnis |
| **Layanan** | Katalog resmi: Ojek, Mobil, Makanan, dan Kirim; ketersediaan mengikuti konfigurasi backend dan fase rilis TBD |
| **Pesanan** | Entitas dari dibuat hingga selesai/dibatalkan |
| **Perjalanan** | Hanya fase saat pelanggan diantar; bukan sinonim "pesanan" |
| **Titik jemput** / **Tujuan** | Lokasi awal / akhir |
| **Biaya perjalanan** | Total yang dibayar pelanggan ("Perkiraan biaya" sebelum selesai, "Total biaya" sesudahnya) |
| **Transaksi** | Catatan pembayaran atas satu pesanan |
| **Aktivitas** | Nama tab untuk daftar pesanan dan transaksi |
| **Bantuan** | Entri untuk menghubungi dukungan atau nomor darurat selama pesanan aktif |
| **Biaya pembatalan** | Biaya yang dikenakan bila pesanan dibatalkan; hanya tampil jika backend menyediakannya |
| **Bottom Navigation** | Bilah navigasi bawah (tulis konsisten, bukan "bottom nav") |
| **Bottom sheet** | Panel bawah geser |
| **Tile** | Kotak ikon rounded berlatar tint |
| **Token** | Nilai desain bernama (warna, spacing, dst.) |

### 0.7 Register keputusan yang perlu konfirmasi 🟡

| ID | Keputusan | Default yang dipakai sampai dikonfirmasi |
|---|---|---|
| D-01 | Metode non-tunai dan payment gateway (ada/tidak, jenis) | **Hanya Tunai.** UI non-tunai dirender dari data bila tersedia (§25.1); tanpa penyedia tertentu |
| D-02 | Tab Bottom Navigation Fase 1 | **Beranda · Aktivitas · Akun** |
| D-03 | Promo resmi; rincian aturan dan fase rilis | Ditampilkan dengan periode/ketentuan backend; mekanisme penggunaan TBD (CR-001) |
| D-04 | Chat dalam aplikasi antara pelanggan–driver | Hanya tombol telepon (konfigurasi tombol kontak di `DriverCard`) |
| D-05 | Penyedia peta (Google Maps / MapLibre-OSM) — memengaruhi peta, geocoding, rute, ETA, biaya, atribusi | Penyedia belum ditetapkan. Desain **tidak bergantung penyedia**: peta dibungkus `AppMapView` dan wajib menyediakan ruang atribusi (§24.8) |
| D-06 | Layanan produk | Ojek, Mobil, Makanan, Kirim resmi CR-001; Belanja/Pulsa/Tiket tidak ditetapkan; fase rilis TBD |
| D-07 | Nama aplikasi, logo, ikon final | Placeholder `[AppName]`; logo referensi tidak dipakai |
| D-08 | Konfirmasi font Rubik (dukungan tabular figures) | Rubik; jika tidak mendukung `tnum`, gunakan rata kanan kolom tetap atau Inter |
| D-09 | Hijau tombol `primary #008A10` (lebih gelap dari `brand`) | `primary #008A10` agar lulus AA |
| D-10 | Waktu rilis dark mode | Fase 2 |
| D-11 | Paket `design_system` bersama Pelanggan–Driver (monorepo) | Struktur folder siap diekstrak (§19.6) |
| D-12 | Lokalisasi selain Indonesia | Hanya `id-ID`; struktur ARB siap |
| D-13 | Komponen baris biaya (tarif dasar, jarak, dll.) | Baris dirender dari data backend (§25.3) |
| D-14 | Fitur keselamatan | **Tingkat 1 [F1]:** info driver/kendaraan/rute/ETA + entri Bantuan (§24.5). Tingkat 2 (bagikan perjalanan) dan 3 (SOS) [F2] |
| D-15 | Rating dan ulasan setelah perjalanan | Tidak ditampilkan (komponen `RatingBar` didokumentasikan) |
| D-16 | Autentikasi: wajib login sebelum memesan? dan metode login | **Login wajib sebelum masuk aplikasi (Opsi A)**; policy konseptual Owner Revision 9: registrasi meminta nomor HP dan email, salah satu verifikasi menyelesaikan registrasi, login memakai identitas terverifikasi, kanal konseptual SMS/WhatsApp/email. Provider/integrasi aktual belum dipilih atau diaktifkan (§24.6) |
| D-17 | Aturan dan biaya pembatalan (bisnis + backend) | Dialog konfirmasi; **biaya ditampilkan sebelum konfirmasi hanya bila backend menyediakannya**; tanpa data = tanpa nominal (§24.7) |
| D-18 | `minSdk` (rekomendasi API 24) dan `targetSdk` | API 24 / target terbaru yang didukung Flutter terkunci |
| D-19 | Saluran Bantuan (telepon/WhatsApp/in-app) dan nomor darurat | Konfigurasi dari backend; entri dukungan membuka saluran terkonfigurasi, nomor darurat membuka dialer |
| D-20 | Isi menu Akun | Profil, Bantuan, Keluar (dengan dialog konfirmasi) |
| D-21 | Perubahan titik jemput/tujuan setelah pesanan dibuat, serta batas area layanan | Tidak ada UI untuk mengubah setelah pesanan dibuat; area layanan hanya divalidasi bila backend menyediakannya (§24.9) |

D-05, D-14, D-17 tetap mengikuti keputusan dan ketergantungan masing-masing. Policy konseptual autentikasi D-16 lokal telah dicatat Owner Decision Record Revision 9; detail provider/integrasi dan implementasi tetap gated. Pemisahan Website Admin dan Website Manajer ditegaskan pada v3.3.0; detail layar Manajer tetap harus dirancang di DESIGN_MANAGER.md berdasarkan kebutuhan laporan, bukan ditebak dari desain Pelanggan.

---

## 1. Project Overview

| Item | Nilai |
|---|---|
| Nama proyek | Sistem Transportasi Online 🔒 (nama merek `[AppName]` 🟡 D-07) |
| Dokumen ini untuk | **Aplikasi Pelanggan** (Flutter, Android) 🔒 |
| Jenis | Aplikasi layanan Ojek, Mobil, Makanan, dan Kirim dengan identitas Playful & Expressive (CR-001) 🔒 |
| Platform | Android (min. API 24 💡 D-18), Flutter stable, Material 3 🔒 |
| Orientasi | Portrait terkunci di Fase 1 💡 |
| Layar acuan desain | **360 × 800 dp** 💡 |
| Tool desain | Google Stitch → implementasi Flutter |

**Layar Fase 1 [F1]:** Splash · Masuk · Verifikasi kode · Izin lokasi · Beranda · Tentukan tujuan · Pilih layanan & konfirmasi · Mencari driver · Driver menuju titik jemput · Perjalanan berlangsung · Bantuan (sheet) · Dialog pembatalan · Selesai (ringkasan biaya & status pembayaran) · Aktivitas (pesanan dan transaksi) · Detail pesanan/transaksi · Akun.

Daftar tersebut adalah layar alur Pelanggan yang telah dirinci sebelum CR-001. Layar Makanan, Kirim, dan Promo di §29.6 melengkapi scope desain dan tidak boleh dihilangkan dari eksplorasi UI; availability transaksi tetap mengikuti keputusan rilis dan backend.

---

## 2. Design Philosophy

1. **Ramah dan mudah didekati** ✅ — sudut membulat, ikon ilustratif, label singkat.
2. **Hijau = identitas dan aksi; warna lain = penanda layanan dan status** ✅.
3. **Mudah dipindai** ✅ — satu aksi utama per layar, judul seksi tegas.
4. **Permukaan bersih, konten berwarna** ✅ — latar putih; warna kuat hanya pada ikon, status, dan CTA.
5. **Ramah satu tangan** 💡 — aksi utama dan pilihan di separuh bawah layar (bottom sheet, sticky CTA).
6. **Cepat dipahami saat terburu-buru** 💡 — minim ketikan, default cerdas, status pesanan selalu jelas.
7. **Aksesibel secara default** 💡 — kontras, target sentuh, dan text scaling 200% adalah syarat (§18).
8. **Berkembang bertahap** 💡 — komponen F2 sudah dirancang, tetapi F1 hanya merender apa yang dibutuhkan.
9. **Keselamatan terlihat** 💡 — informasi driver dan akses Bantuan tidak disembunyikan selama pesanan aktif; fitur lanjutan menyusul bertahap.

---

## 3. Visual Identity

| Elemen | Aturan |
|---|---|
| Logo referensi | Lingkaran hijau dengan celah putih ✅. **Buat logo sendiri** 🟡 D-07. |
| Wordmark | Sans-serif geometris tebal, warna `text-primary` ≈ |
| Ikon layanan resmi | Ojek, Mobil, Makanan, dan Kirim memakai keluarga ilustrasi konsisten; aksen kanonis mengikuti §4.2 dan §29.1 |
| Ilustrasi | Ilustrasi ringan semi-3D untuk empty state dan kartu fitur ✅ |
| Peta | Gaya muted/abu terang agar marker dan rute berwarna menonjol ✅ |
| Mood | Energik, ramah, tepercaya ✅ |

---

## 4. Color Palette

> HEX dari referensi adalah **≈ estimasi**. Kolom "Kontras" dihitung 🧮 (WCAG 2.1) terhadap pasangan yang tercantum.

### 4.1 Brand dan Primary — dua token berbeda peran

Hijau referensi (`#00AA13`) dipertahankan sebagai identitas. Putih di atas `#00AA13` hanya **3,11:1** 🧮 (gagal AA untuk teks normal), sehingga peran dipisah 🟡 D-09:

| Token | HEX | Peran | Kontras | Label |
|---|---|---|---|---|
| `brand` | `#00AA13` | **Identitas**: app bar Beranda, logo, indikator tab aktif, rute dan marker tujuan di peta, ikon/ilustrasi ≥ 24 dp | vs putih 3,11:1 (cukup untuk grafis non-teks ≥ 3:1) | ≈ 🔒 |
| `primary` | `#008A10` | **Interaktif bertulisan**: latar tombol utama (teks putih), teks/link hijau di atas putih, switch/checkbox/radio aktif, focus ring | putih ↔ `primary` **4,52:1** | 💡 |
| `primary-pressed` | `#007D0E` | State pressed `primary` | putih ↔ 5,33:1 | 💡 |
| `primary-container` | `#E3F7E5` | Latar item terpilih, tile ikon Ojek/Mobil, banner pesanan aktif | `text-primary` di atasnya 14,68:1 | ≈ |
| `on-primary` | `#FFFFFF` | Teks/ikon di atas `primary` | — | ✅ |

**Aturan:**
- Tombol berisi teks kecil **wajib** memakai `primary`, bukan `brand`.
- Teks/ikon putih di atas `brand` hanya untuk grafis atau teks ≥ **18,7 sp Bold** atau ≥ 24 sp Regular.
- `primary` **tidak** dipakai sebagai warna teks di atas `primary-container` (4,03:1 ❌); gunakan `text-primary`.

### 4.2 Aksen layanan dan varian "strong"

Token di bawah tetap tersedia sebagai aksen pendukung. Untuk identitas CR-001, gunakan pemetaan kanonis pada §29.1: Makanan memakai coral, Promo memakai yellow, dan Kirim memakai sky blue. Perbedaan F1/F2 historis tidak menentukan availability atau menghapus representasi layanan resmi.

| Token | HEX | Penggunaan | Kontras | Label |
|---|---|---|---|---|
| `accent-red` | `#EE2737` | Aksen ilustrasi lama; bukan warna kanonis layanan Makanan CR-001 | grafis saja; bukan teks kecil | ≈ |
| `accent-red-tint` | `#FDE3E6` | Tile aksen merah pendukung | — | ≈ |
| `accent-blue` | `#0E96BF` | Aksen ilustrasi pendukung; bukan warna kanonis layanan Kirim | grafis saja; bukan teks | ≈ |
| `accent-blue-strong` | `#0A7EA4` | Info strip/teks informasi di atas putih | putih 4,63:1 | 💡 |
| `accent-blue-tint` | `#DDF2F8` | Surface informasi biru muda; teks memakai `text-primary` | — | ≈ |
| `accent-purple` | `#8E1B8E` | Aksen ilustrasi yang sudah ada; tidak mengaktifkan fitur loyalti | grafis saja | ≈ |
| `accent-purple-tint` | `#F5E1F5` | Tile aksen ungu pendukung | — | ≈ |
| `accent-lime` | `#C7F36B` | Highlight pendukung dan aksen kartu layanan; bukan teks kecil | teks gelap sampai pasangan kontras divalidasi | 🔒 CR-001 |
| `accent-yellow` | `#FFD166` | Promo dan highlight; teks `text-on-yellow` `#1F1F1F` | pasangan kontras lihat §18.1 | 🔒 CR-001 |
| `accent-coral` | `#FF786B` | Aksen ilustrasi/layanan Makanan; bukan satu-satunya penanda status | teks gelap sampai pasangan kontras divalidasi | 🔒 CR-001 |
| `accent-sky` | `#69C9F0` | Aksen ilustrasi/peta dan layanan Kirim; bukan teks kecil | teks gelap sampai pasangan kontras divalidasi | 🔒 CR-001 |

### 4.3 Background dan Surface

| Token | HEX | Penggunaan | Label |
|---|---|---|---|
| `background` | `#FFFFFF` | Latar layar | ✅ 🔒 |
| `surface` | `#FFFFFF` | Kartu, sheet, Bottom Navigation | ✅ |
| `surface-warm` | `#FFF8E9` | Surface sekunder hangat dari CR-001; teks memakai `text-primary`/`text-secondary` | 🔒 CR-001 |
| `surface-variant` | `#F3F4F6` | Search bar pada latar putih, toggle, chip netral | ≈ |
| `outline-subtle` | `#E5E7EB` | Border kartu, pemisah **dekoratif**, latar kontrol disabled | ≈ |
| `outline` | `#8A9099` | **Border kontrol input** (≥ 3:1 → 3,22:1 🧮) | 💡 |
| `divider` | `#ECECEC` | Garis pemisah list | ≈ |
| `inverse-surface` | `#1F1F1F` | Snackbar, chip lokasi overlay (alpha 70%) | 💡 |
| `inverse-on-surface` | `#FFFFFF` | Teks di atas `inverse-surface` (16,48:1 🧮) | 💡 |
| `scrim` | `#000000` @ 40% | Latar di belakang modal/sheet | 💡 |
| `skeleton-base` / `skeleton-highlight` | `#EEF0F2` / `#F8F9FA` | Shimmer loading | 💡 |

> Gradien putih → hijau pucat pada cover referensi hanya untuk materi pemasaran/splash, **bukan** latar layar aplikasi.

### 4.4 Teks dan Ikon

| Token | HEX | Penggunaan | Kontras | Label |
|---|---|---|---|---|
| `text-primary` | `#1F1F1F` | Judul, nama, harga | putih 16,48:1 | ≈ |
| `text-secondary` | `#5F6672` | Deskripsi, caption, **placeholder**, label nav nonaktif | putih 5,78 · `surface-variant` 5,26 · `primary-container` 5,15 | 💡 |
| `text-disabled` | `#9CA3AF` | **Hanya** elemen disabled | putih 2,54 (dikecualikan WCAG) | 💡 |
| `on-primary` | `#FFFFFF` | Teks di atas `primary`, `accent-blue-strong`, `error`, `inverse-surface` | lihat §18.1 | ✅ |
| `text-on-yellow` | `#1F1F1F` | Teks di atas `accent-yellow` | 10,51:1 | 💡 |
| `icon-default` | `#1F1F1F` | Ikon UI | — | 💡 |
| `icon-muted` | `#5F6672` | Ikon sekunder | — | 💡 |

### 4.5 Semantik

| Token | HEX | Penggunaan | Kontras | Label |
|---|---|---|---|---|
| `success` | `#008A10` | Sama dengan `primary` (ikon/centang; **bukan** teks di atas tint) | putih 4,52:1 | 💡 |
| `warning` | `#8A5A00` | Teks/ikon peringatan di atas `warning-container` | 5,41:1 | 💡 |
| `warning-container` | `#FFF4D6` | Latar peringatan | — | 💡 |
| `warning-icon` | `#F5A623` | Ikon dekoratif peringatan (bukan teks) | — | 💡 |
| `error` | `#D32F2F` | Teks error di atas putih; latar badge/tag merah (teks putih) | putih 4,98:1 | 💡 |
| `error-container` | `#FDE3E6` | Latar pesan error | — | ≈ |
| `on-error-container` | `#B3261E` | Teks di atas `error-container` | 5,39:1 | 💡 |
| `info` | `#0A7EA4` | Sama dengan `accent-blue-strong`; teks di atas putih | putih 4,63:1 | 💡 |
| `info-container` | `#DDF2F8` | Latar info; teks di atasnya memakai `text-primary` (`info` hanya 4,00:1 ❌) | — | ≈ |

### 4.6 Aturan Penggunaan Warna
1. `brand` ≈ 20–30% area visual per layar maksimum 💡.
2. Teks kecil **tidak boleh** berwarna `brand`, `accent-*` non-strong, atau `text-disabled` (kecuali disabled).
3. Di atas tint (`primary-container`, `info-container`, `accent-*-tint`), teks memakai `text-primary` atau `text-secondary`.
4. Tile ikon selalu berlatar tint pucat ✅.
5. Status **tidak boleh** hanya dibedakan warna; sertakan ikon dan teks (§18).
6. Di satu layar non-grid, maksimal 3 warna aksen sekaligus 💡.

---

## 5. Typography System

### 5.1 Font

| Aspek | Nilai |
|---|---|
| Observasi | Sans-serif humanis/geometris; mirip karakter **Rubik/Inter** ≈. Font asli **tidak dapat diverifikasi**. |
| **Font utama** 🔒 | **Rubik** (Google Fonts, lisensi OFL): Regular 400, Medium 500, SemiBold 600, Bold 700 |
| Alternatif 🟡 D-08 | Inter atau Plus Jakarta Sans |
| Fallback | Roboto |
| Implementasi 💡 | **Bundel font di aset aplikasi**; jangan memuat via jaringan saat runtime (mencegah teks berganti font saat pertama tampil dan kegagalan offline) |
| Angka | Pakai tabular figures (`FontFeature.tabularFigures`) untuk harga, ETA, jarak **jika font mendukung fitur `tnum`**. Verifikasi pada file Rubik yang dibundel 🟡 D-08; jika tidak ada, rata kanan pada kolom lebar tetap. |

### 5.2 Type Scale (dipetakan ke peran `TextTheme` Material 3)

| Token (peran M3) | sp | Weight | Line height (sp) | Rasio `height` Flutter | Letter spacing (dp) | Penggunaan | Label |
|---|---|---|---|---|---|---|---|
| `displayMedium` | 36 | 700 | 40 | 1,11 | −0,5 | Angka besar (ETA, nominal utama, angka promo [F2]) | ≈ |
| `headlineSmall` | 24 | 700 | 32 | 1,33 | 0 | Judul status ("Driver menuju lokasimu") | 💡 |
| `titleLarge` | 18 | 600 | 24 | 1,33 | 0 | Judul bottom sheet dan layar | ≈ |
| `titleMedium` | 16 | 600 | 22 | 1,38 | 0 | Judul seksi; harga di CTA | ≈ |
| `titleSmall` | 14 | 600 | 20 | 1,43 | 0,1 | Nama layanan, harga di list | ≈ |
| `bodyLarge` | 16 | 400 | 24 | 1,50 | 0 | Isi teks panjang | 💡 |
| `bodyMedium` | 14 | 400 | 20 | 1,43 | 0,1 | Deskripsi, teks input | ≈ |
| `bodySmall` | 12 | 400 | 16 | 1,33 | 0,2 | Sub-info ("7–10 mnt"), caption | ≈ |
| `labelLarge` | 14 | 600 | 20 | 1,43 | 0,1 | Teks tombol | ≈ |
| `labelMedium` | 12 | 500 | 16 | 1,33 | 0,2 | Label ikon, chip | ≈ |
| `labelSmall` | 11 | 500 | 16 | 1,45 | 0,3 | Label Bottom Navigation, badge | ≈ |

Slot M3 yang tidak dipakai (`displayLarge`, `displaySmall`, `headlineLarge`, `headlineMedium`) diisi nilai terdekat (36/36/24/24 sp) agar tidak ada ukuran default M3 yang lolos 💡.

### 5.3 Aturan
- Maksimal **2 weight dominan** per layar (400 dan 600) 💡.
- Judul seksi: `titleMedium`, rata kiri ✅. Harga: rata kanan ✅.
- **Text scaling:** dukung hingga **200%** pada semua teks. **Tidak ada clamp** pada teks isi, tombol, atau label Bottom Navigation; hanya angka badge boleh di-clamp (dekoratif, label semantics tetap lengkap). Tinggi komponen memakai **minimum** (§11), bukan tinggi tetap.
- Gunakan `MediaQuery.textScalerOf`/`TextScaler`; jangan memakai `textScaleFactor` (usang).
- Informasi kritis (harga, ETA, nama driver) tidak dipotong `…`; izinkan wrap sampai 2 baris.
- Format angka, mata uang, waktu: §23.

---

## 6. Spacing System

**Basis 4 dp.** Hanya nilai berikut yang boleh dipakai untuk padding, margin, dan gap 💡.

| Token | dp | Penggunaan |
|---|---|---|
| `space-xs` | 4 | Ikon ↔ label kecil; offset badge |
| `space-sm` | 8 | Gap antar kolom grid; jarak dalam kartu |
| `space-md` | 12 | Gap antar baris grid; padding chip/kartu padat |
| `space-lg` | 16 | **Margin horizontal layar**; padding kartu |
| `space-xl` | 24 | Jarak antar seksi |
| `space-xxl` | 32 | Jarak antar blok besar |
| `space-xxxl` | 48 | Ruang kosong/hero |

> Nama `xxl`/`xxxl` menggantikan `2xl`/`3xl` di v2 karena identifier Dart tidak boleh diawali angka (nilai tidak berubah).

**Nilai tetap:**
- Margin horizontal layar = **16 dp** ≈; padding kartu = **16 dp** (padat: 12 dp) ≈.
- Gap kolom grid = **8 dp**; gap baris grid = **12 dp** ≈.
- Tile ikon ↔ label = **8 dp**; judul seksi ↔ konten = **12 dp**; antar seksi = **24 dp**.

---

## 7. Layout System

### 7.1 Grid

| Aspek | Nilai |
|---|---|
| `ServiceCard` | **2 kolom** pada Beranda: lebar tiap kartu = (360 − 2×16 − 8) / 2 = **160 dp**; tampilkan empat layanan resmi dalam susunan adaptif, bukan dua pilihan saja |
| `ServiceGrid` [F2] | **4 kolom** ✅: sel = (360 − 2×16 − 3×8) / 4 = **76 dp**; tile 56 dp di tengah sel. Dipakai bila jumlah item/kebutuhan grid memang memerlukannya |
| Grid kategori [F2] | **3 kolom** ✅: sel ≈ **104 dp** |
| Margin / gutter | 16 dp / 8 dp |
| Lebar konten | Fluid: lebar layar − 32 dp |

### 7.2 Safe area dan Android
- **Edge-to-edge**; gunakan `MediaQuery.paddingOf`/`viewPaddingOf` untuk inset sistem dan `viewInsetsOf` untuk keyboard (detail §19.5).
- Sticky CTA dan Bottom Navigation = tinggi komponen + inset bawah.
- Keyboard: konten dan sticky CTA naik bersama keyboard; field aktif selalu terlihat 💡.
- Zona jempol: aksi primer berada di 40% bagian bawah layar 💡.

### 7.3 Struktur tiap tipe layar

| Tipe | Susunan atas → bawah |
|---|---|
| **Beranda** | App bar `brand` (search "Mau ke mana?") → `ActiveOrderBanner` (hanya jika ada pesanan aktif) → judul seksi "Pilih layanan" → empat `ServiceCard` dengan availability backend → Promo sesuai data → Bottom Navigation |
| **Ekstensi Beranda [F2]** | Kartu saldo/dompet, feed, dan susunan grid hanya bila keputusan/fitur terkait disetujui; bukan pengganti katalog empat layanan ✅ |
| **Pemesanan** ✅ | Peta ±50% atas → bottom sheet (opsi layanan, rincian biaya, metode pembayaran) → sticky CTA |
| **Pelacakan** | Peta penuh (chip Bantuan kanan atas, atribusi peta kiri bawah di atas sheet) → bottom sheet status (judul status, `DriverCard`, rute/ETA) |
| **Aktivitas [F1]** | App bar standar + Tabs (Pesanan · Transaksi) → daftar |
| **Autentikasi [F1]** | Logo/ilustrasi → judul → field → teks legal → sticky CTA (§24.6) |
| **Modul layanan [F2]** ✅ | Banner/hero + overlay kontrol → search → kartu fitur → grid kategori → tab bar modul |

---

## 8. Border Radius

| Token | dp | Penggunaan | Label |
|---|---|---|---|
| `radius-xs` | 4 | Tag teks kecil | ≈ |
| `radius-sm` | 8 | Thumbnail, chip plat nomor | ≈ |
| `radius-md` | 12 | Tile ikon 48 dp, snackbar, input | ≈ |
| `radius-lg` | 16 | **Tile ikon 56 dp**, kartu, banner | ≈ |
| `radius-xl` | 24 | Sudut atas bottom sheet, dialog | ≈ |
| `radius-pill` | 999 | Search bar, tombol, chip, toggle, strip info | ✅ |
| `radius-full` | 50% | Avatar, tombol ikon bulat, badge | ✅ |

Elemen interaktif utama = **pill**; kartu = `radius-lg`; sheet/dialog = `radius-xl`. Tidak ada radius di luar tabel ini.

---

## 9. Shadow and Elevation

Referensi menampilkan bayangan **sangat halus** ✅. Nilai berikut rekomendasi 💡 (warna bayangan `#000000`).

| Level | Alpha | Blur | Offset (x, y) | Penggunaan |
|---|---|---|---|---|
| `elevation-0` | — | — | — | Latar, list item |
| `elevation-1` | 6% | 8 | (0, 2) | Kartu statis (+ border 1 dp `outline-subtle`) |
| `elevation-2` | 8% | 16 | (0, 4) | Tombol ikon mengambang di atas peta, kartu saldo [F2] |
| `elevation-3` | 10% | 24 | (0, −4) | Bottom sheet persisten, Bottom Navigation (bayangan ke atas) |

**Aturan:**
- Kartu putih di latar putih **harus** memakai border `outline-subtle` + `elevation-1`.
- **Dialog dan bottom sheet modal tidak memakai bayangan**; pemisahnya adalah `scrim`. (Widget M3 menggambar bayangan dari `elevation`; set `elevation: 0` dan `shadowColor` transparan lalu gunakan scrim.) Hanya sheet **persisten di atas peta** dan Bottom Navigation yang memakai `elevation-3` lewat `BoxShadow` token.
- Matikan surface tint di level `ColorScheme` (§19.2).
- Hindari memadukan `elevation` bawaan Material dan `BoxShadow` token pada komponen yang sama.
- Banyak bayangan blur besar pada daftar panjang membebani rendering; pakai `elevation-1` saja pada item daftar (§19.9).

---

## 10. Iconography

| Aspek | Aturan |
|---|---|
| **Ikon layanan** ✅ | Dua-tone di atas tile tint. List: tile **48 dp** (`radius-md`), gambar **28 dp**. Kartu/grid: tile **56 dp** (`radius-lg`), gambar **32 dp** |
| **Ikon UI** ✅ | Outline, stroke 1,5–2 dp, monokrom. Ukuran: **16** (inline/chevron), **20** (dalam input/chip), **24** (default), **32** (empty state kecil) |
| Set ikon 💡 | Material Symbols **Rounded** (weight 400). Satu set saja |
| Tab aktif | Ikon boleh **filled** + warna `primary` ✅ |
| Di atas `brand`/biru | Putih |
| Badge notifikasi ✅ | Titik 8 dp atau lingkaran min. 16 dp berangka; `error`, teks putih `labelSmall`; offset `space-xs` dari pojok kanan atas ikon |
| Format aset 💡 | SVG (ikon), ilustrasi besar PNG/WebP 2×–3× |
| Aksesibilitas | Ikon bermakna punya `semanticLabel`; ikon dekoratif di-exclude dari semantics |
| App icon Android 💡 | Adaptive icon 108 dp (zona aman 66 dp); ikon notifikasi monokrom putih |

---

## 11. Button Components

Semua tombol punya **area sentuh ≥ 48 × 48 dp**. Tinggi yang tercantum adalah **tinggi minimum** (`minimumSize`), bukan tinggi tetap, agar tombol tumbuh saat teks diperbesar hingga 200% (§5.3).

### 11.1 Primary (CTA utama) ✅

| Properti | Nilai |
|---|---|
| Bentuk | `radius-pill`, lebar penuh |
| Latar / teks | `primary` / `on-primary` |
| Tinggi minimum | **56 dp** (varian dua baris: judul `labelLarge` + sub `bodySmall`, harga kanan `titleMedium`); **48 dp** (satu baris) |
| Padding horizontal | `space-lg` |
| Ikon | Panah dalam lingkaran putih di kanan (opsional) ✅ |
| Pressed | `primary-pressed` + ripple putih 12% |
| Focused | Ring 2 dp `primary`, offset 2 dp |
| Disabled | Latar `outline-subtle`, teks `text-disabled` |
| Loading | Spinner 20 dp putih; lebar sama; tidak bisa ditekan |

### 11.2 Secondary (outlined)
`radius-pill`, latar putih, border 1,5 dp `primary`, teks `primary`, minimum 48 dp. Pressed: latar `primary-container`. Disabled: border dan teks `text-disabled`.

### 11.3 Text button
Tanpa latar, teks `primary` `labelLarge`, minimum 40 dp visual / 48 dp sentuh. Aksi tersier ("Lihat semua").

### 11.4 Icon button ✅
Lingkaran **40 dp visual / 48 dp sentuh**; latar putih (di atas peta/banner, `elevation-2`) atau transparan; ikon 24 dp.

### 11.5 Chip aksi ✅
`radius-pill`, tinggi visual minimum **32 dp** / sentuh 48 dp, padding horizontal `space-md`, `labelMedium`. Terpilih: latar `primary-container`, border 1 dp `primary`, ikon centang 16 dp, teks `text-primary`.

### 11.6 Aturan
- Hanya **satu tombol primary** per layar ✅.
- Teks tombol: kata kerja singkat, *sentence case* ("Pesan Ojek").
- Aksi destruktif ("Batalkan pesanan"): text/outlined berwarna `error` **dengan dialog konfirmasi** (§24.7) 🟡 D-17.
- Tombol utama pada layar tugas = sticky di bawah dan tidak tertutup keyboard.
- Di Flutter, atur `minimumSize` (bukan `fixedSize`) dan `tapTargetSize: padded` (§19.3).

---

## 12. Input Components

### 12.1 Search bar ✅

| Properti | Nilai |
|---|---|
| Bentuk / tinggi minimum | `radius-pill` / **48 dp** |
| Latar | Putih di atas `brand`; `surface-variant` di atas putih |
| Ikon kiri | Search 24 dp `icon-muted` |
| Placeholder | `bodyMedium`, `text-secondary` — **"Mau ke mana?"** [F1]; teks modul [F2] ("Cari makanan…") |
| Teks input | `bodyMedium`, `text-primary` |
| Padding horizontal | `space-lg` |
| Fokus | Border 2 dp `primary` |

Di Beranda, search bar berfungsi sebagai tombol yang membuka layar Tentukan tujuan.

### 12.2 Text field formulir 💡

| Properti | Nilai |
|---|---|
| Gaya | Outlined, `radius-md` |
| Tinggi minimum | 56 dp |
| Border | 1 dp `outline` · fokus 2 dp `primary` · error 2 dp `error` |
| Label | Floating, `bodySmall` saat naik |
| Helper/error | `bodySmall`; error = ikon 16 dp + teks `error` |
| Disabled | Latar `surface-variant`, teks `text-disabled` |

### 12.3 Field lokasi (jemput/tujuan) 💡
Dua baris bertumpuk dalam satu kartu `radius-lg`: titik `accent-orange` (jemput) dan penanda `brand` (tujuan), garis penghubung 1,5 dp `outline-subtle`; tiap baris min. 48 dp. Titik jemput terisi **lokasi saat ini** secara default dan dapat diubah; kondisi lokasi tidak tersedia dan aturan lengkap ada di §24.9.

### 12.4 Kontrol lain 💡

| Kontrol | Spesifikasi |
|---|---|
| Toggle segmen (grid/list) [F2] ✅ | Pill 2 segmen, latar `surface-variant`, aktif putih + ikon `primary`, 64×32 dp visual / 48 dp sentuh |
| Switch | Track on `primary`, off `outline`; thumb putih |
| Checkbox / Radio | 24 dp, aktif `primary`, sentuh 48 dp |
| OTP input [F1] | Kotak min. 48x56 dp; jumlah digit OPEN/TBD dan tidak ditetapkan oleh Revision 9 |

---

## 13. Card Components

Kartu: latar `surface`, `radius-lg`, padding `space-lg`, border 1 dp `outline-subtle` + `elevation-1` (kecuali dinyatakan lain).

### Komponen Fase 1 [F1]

### 13.1 ServiceCard
Beranda menampilkan empat layanan resmi Ojek, Mobil, Makanan, dan Kirim dalam susunan adaptif dua kolom menurut §7.1. Susunan vertikal: tile **56 dp** (`radius-lg`, latar `primary-container`, ikon/ilustrasi layanan sesuai §4.2/§29.1) → judul `titleSmall` → deskripsi hanya bila ditetapkan. Tinggi minimum 112 dp (tumbuh sesuai teks), lebar 160 dp pada baseline 360 dp. Status ketersediaan berasal dari backend; kartu tidak menyiratkan layanan dapat dipesan. Seluruh kartu memiliki semantics/aksi yang sesuai dan pressed ripple `primary` 8%.

### 13.2 ActiveOrderBanner [F1]
Tampil di Beranda dan atas Aktivitas **hanya jika ada pesanan aktif**. Latar `primary-container`, border 1,5 dp `primary`, `radius-lg`, tinggi minimum 64 dp. Isi: ikon kendaraan 40 dp · judul status `titleSmall` · sub `bodySmall` (layanan · ETA) · chevron 20 dp. Tap → layar pelacakan.

### 13.3 VehicleOptionTile (opsi layanan) [F1] ✅

| Properti | Nilai |
|---|---|
| Struktur | Ikon kendaraan 56 dp · nama `titleSmall` + sub-info `bodySmall` (ETA · kapasitas) · harga `titleSmall` rata kanan |
| Tinggi minimum | 72 dp |
| Default | Latar putih |
| **Terpilih** | Latar `primary-container` **+ border 1,5 dp `primary` + ikon centang 20 dp** |
| Sentuh | Seluruh baris |
Alur perjalanan legacy menampilkan opsi **Ojek** dan **Mobil**; layanan yang dipilih dari Beranda terpilih lebih dulu. Jangan gunakan tile perjalanan ini untuk menyimpulkan detail order Makanan/Kirim; lihat §29.

### 13.4 DriverCard [F1] 💡
Avatar 48 dp · nama `titleSmall` · jenis kendaraan `bodySmall` · plat nomor (chip `radius-sm`, teks `titleSmall` agar mudah dicocokkan dengan kendaraan) · tombol kontak ikon 48 dp di kanan. **Nama, jenis kendaraan, dan plat nomor selalu tampil** selama pesanan aktif (§24.5). Tombol kontak dikonfigurasi: **Telepon** (default), **Chat** hanya jika 🟡 D-04 disetujui. Rating bintang tampil hanya jika data tersedia.

### 13.5 PriceSummary [F1] 💡
Spesifikasi lengkap di §25.3.

### 13.6 PaymentMethodTile [F1] 💡
Spesifikasi lengkap di §25.2.

### 13.7 TransactionTile [F1] 💡
Spesifikasi lengkap di §25.5.

### 13.8 InfoListTile [F1] ✅
Tile 48 dp (`radius-md`) · judul `titleSmall` + deskripsi `bodySmall` `text-secondary`. Divider 1 dp `divider`, **inset** mulai dari awal teks ✅. Header grup: `labelMedium` `text-secondary`, padding atas `space-xl`. Dipakai di Akun dan daftar umum.

### 13.9 InfoStrip [F1] ✅
Pill penuh-lebar, tinggi min. 32 dp, latar `accent-blue-strong`, teks putih `labelMedium`; aksi opsional sebagai segmen putih 20%. Dipakai untuk informasi netral (mis. status pembayaran). Jangan gunakan sebagai pengganti detail/ketentuan Promo.

### Komponen pendukung/gated [F2] (dipertahankan; bukan batas scope UI CR-001)

### 13.10 ServiceGridItem dan ServiceGrid [F2] ✅
Tile 56 dp (`radius-lg`, tint warna layanan) + ikon 32 dp + label `labelMedium` `text-secondary` maksimal 1 baris (boleh wrap saat teks diperbesar). Grid 4 kolom; slot terakhir "Lainnya" dengan ikon grid abu-abu. Tile tanpa border/shadow.

### 13.11 CategoryTile [F2] ✅
Tile putih ±80 dp berisi ikon ilustratif 40 dp; label `labelMedium` `text-secondary` 8 dp di bawah tile. Grid 3 kolom. Radius `radius-lg`, border + `elevation-1`.

### 13.12 PromoBanner [CR-001; konten/availability gated] ✅
Komponen visual Promo dapat dirancang sebagai bagian scope UI. Teks, periode, ketentuan, nilai diskon, eligibility dan CTA hanya memakai data/rule backend yang disahkan; jangan mengarang angka atau menyatakan Promo tersedia. Gunakan `accent-yellow` dengan `text-on-yellow` untuk penekanan Promo; aksen lain mengikuti warna/pasangan teks terverifikasi. Tinggi 140–180 dp ≈ bila banner dipakai. Tanpa border/shadow.

### 13.13 WalletCard [F2] ✅
Hanya jika dompet digital ditetapkan 🟡 D-01. Latar `accent-blue-strong`, `radius-lg`, `elevation-2`. Kiri: panel putih (nominal `titleMedium`, tautan "Lihat riwayat" `labelMedium` `primary`). Kanan: 3 aksi ikon 24 dp putih + label `labelSmall`. Menyambung di bawah app bar `brand`, overlap 24 dp.

### 13.14 FeatureCard [F2] ✅
Judul `titleSmall` + ilustrasi 40–48 dp kanan; latar gradien tint → putih; tinggi 72–80 dp; tag opsional kiri atas (`radius-xs`, latar `error`, teks putih `labelSmall`).

---

## 14. Navigation Components

### 14.1 Pola

| Pola | Penggunaan |
|---|---|
| Bottom Navigation global [F1] | 3 tab utama (§16) |
| Tab bar modul [F2] ✅ | Opsi navigasi di dalam modul layanan penuh-layar bila diperlukan; bukan tab global dan tidak mengganti Bottom Navigation Beranda/Aktivitas/Akun tanpa keputusan. |
| Bottom sheet | Pilihan sekunder, rincian, konfirmasi |
| Top App Bar | §15 |
| Tabs (underline) [F1] | Sub-konten pada Aktivitas (Pesanan · Transaksi) |

### 14.2 Aturan
- Bottom Navigation global: **3–5 tab**, set tetap di semua layar utama.
- Layar tugas (tentukan tujuan, konfirmasi, pelacakan) **menyembunyikan** Bottom Navigation dan memakai sticky CTA/sheet.
- **Tombol/gestur back:**
  - Dari layar pelacakan, back kembali ke Beranda; **pesanan tetap aktif** dan muncul `ActiveOrderBanner`. Back **tidak** membatalkan pesanan.
  - Pembatalan hanya lewat aksi eksplisit "Batalkan pesanan" + dialog konfirmasi.
  - Konfirmasi saat back hanya untuk formulir berisi data yang belum tersimpan.
  - Bottom sheet yang sedang terbuka menutup/mengecil lebih dulu sebelum route di-pop.
- Teknis predictive back: §19.5.
- **Tabs (underline):** tinggi min. 48 dp, indikator 3 dp `primary` `radius-pill`, label `titleSmall`, aktif `text-primary`, nonaktif `text-secondary`.

---

## 15. App Bar

### 15.1 Beranda [F1] ✅ (hijau)

| Properti | Nilai |
|---|---|
| Latar | `brand` |
| Isi | Search bar pill (lebar penuh) — **tanpa avatar** di F1 karena profil tersedia di tab Akun (hindari dua jalan ke tujuan yang sama) 🟡 D-02 |
| Tinggi minimum | 64 dp + status bar |
| Padding | `space-lg` horizontal |
| Status bar | Transparan, ikon terang |
| Scroll | Search tetap sticky; bar menjadi `elevation-1` setelah scroll > 8 dp |

### 15.2 Overlay banner [F2] ✅
Tombol tutup bulat putih (kiri) · chip lokasi pill (`inverse-surface` @ 70%, teks putih `labelMedium`, ikon pin 16 dp) · tombol favorit bulat putih (kanan). Tinggi 48 dp; ikon ber-area sentuh 48 dp.

### 15.3 Peta [F1] 💡
Tanpa bar penuh; tombol kembali bulat putih mengambang (`elevation-2`) di kiri atas. Saat pesanan aktif, chip **"Bantuan"** (pill putih, ikon 20 dp + `labelMedium`, `elevation-2`, area sentuh 48 dp) di kanan atas (§24.5).

### 15.4 Standar (layar detail) [F1] 💡
Tinggi min. 64 dp, latar putih, judul `titleLarge` rata kiri, ikon back 24 dp; `elevation-0` → `elevation-1` saat scroll.

---

## 16. Bottom Navigation

| Properti | Nilai |
|---|---|
| Tab Fase 1 🟡 D-02 | **Beranda · Aktivitas · Akun** |
| Tab tambahan [F2] | Promo 🟡 D-03, Chat 🟡 D-04 (referensi menampilkan Home, Promos, Orders, Chat ✅) |
| Tinggi minimum | **64 dp** + inset gestur bawah; tumbuh bila label membungkus pada text scaling besar |
| Latar | `surface`; `elevation-3` |
| Ikon | 24 dp outline (aktif: filled) |
| Label | `labelSmall`, **selalu tampil** ✅; boleh 2 baris |
| Aktif | Ikon dan label `primary`; **indikator garis atas 3 dp × 40 dp `brand`** `radius-pill` ✅ |
| Nonaktif | Ikon dan label `text-secondary` |
| Badge | §10 |
| Area sentuh | Tiap tab ≥ 48 dp tinggi, lebar = layar / jumlah tab |

**Implementasi:** `NavigationBar` M3 bawaan (tinggi 80 dp, indikator pil) tidak cocok dengan indikator garis atas. Gunakan widget kustom `AppBottomNav` (disarankan) atau `NavigationBar` dengan `indicatorColor` transparan + indikator atas digambar sendiri. Pilih satu pendekatan dan pakai konsisten. Pastikan semantics: tiap tab "Beranda, tab 1 dari 3, dipilih".

---

## 17. Responsive Design dan Platform Android

| Kelas lebar | Rentang | Perilaku |
|---|---|---|
| Compact | < 360 dp | `ServiceCard` tetap 2 kolom (lebar fleksibel); margin 16 dp |
| **Baseline** | 360–411 dp | Acuan desain |
| Medium | 412–599 dp | `ServiceCard` melebar; tile ikon tetap 56 dp |
| Expanded | ≥ 600 dp | Konten maks. 560 dp di tengah, atau dua panel; bottom sheet menjadi side sheet 400 dp 💡 |

Aturan:
- Gunakan `LayoutBuilder`/`MediaQuery.sizeOf` untuk kelas lebar; jangan memeriksa tipe perangkat.
- Uji pada **320, 360, 412 dp**, tinggi 640/800/900 dp, font scale **1,0 / 1,3 / 2,0**, dan layar foldable terbuka 💡.
- Rasio banner [F2] tetap; teks dalam banner wrap, tidak diperkecil otomatis.
- **Orientasi:** portrait terkunci di Fase 1. Tablet/landscape penuh ditunda (Lampiran B).
- **Konvensi Android:** edge-to-edge, predictive back, splash screen API 31+ (latar putih + logo), adaptive icon, notification channel per kategori (pesanan, pembayaran), izin lokasi diminta **kontekstual** dengan penjelasan sebelum dialog sistem (lokasi foreground saja), izin notifikasi runtime pada Android 13+ 💡.
- Performa: §19.9.

---

## 18. Accessibility

### 18.1 Tabel kontras kunci (🧮 WCAG 2.1)

| Pasangan | Rasio | Lulus AA? |
|---|---|---|
| Putih di atas `brand` `#00AA13` | 3,11:1 | ❌ teks; ✅ grafis ≥ 3:1 |
| Putih di atas `primary` `#008A10` | **4,52:1** | ✅ |
| Putih di atas `primary-pressed` `#007D0E` | 5,33:1 | ✅ |
| `primary` di atas putih (teks/link) | 4,52:1 | ✅ |
| `primary` di atas `primary-container` | 4,03:1 | ❌ → pakai `text-primary` |
| `text-primary` di atas putih | 16,48:1 | ✅ |
| `text-secondary` di atas putih / `surface-variant` / `primary-container` | 5,78 / 5,26 / 5,15:1 | ✅ |
| `text-primary` di atas `primary-container` | 14,68:1 | ✅ |
| `text-primary` di atas `accent-yellow` | 10,51:1 | ✅ |
| Putih di atas `accent-blue-strong` | 4,63:1 | ✅ |
| `info` di atas `info-container` | 4,00:1 | ❌ → pakai `text-primary` |
| Putih di atas `error` | 4,98:1 | ✅ |
| `on-error-container` di atas `error-container` | 5,39:1 | ✅ |
| `warning` di atas `warning-container` | 5,41:1 | ✅ |
| Putih di atas `inverse-surface` | 16,48:1 | ✅ |
| `outline` di atas putih (border input) | 3,22:1 | ✅ (≥ 3:1 non-teks) |
| `text-disabled` di atas putih | 2,54:1 | dikecualikan (disabled) |
| Putih di atas `accent-red` `#EE2737` | 4,22:1 | ❌ teks kecil → pakai `error` |
| Putih di atas `accent-blue` `#0E96BF` | 3,42:1 | ❌ teks → pakai `accent-blue-strong` |

### 18.2 Aturan

| Area | Aturan |
|---|---|
| Target sentuh | ≥ **48 × 48 dp**, jarak antar target ≥ 8 dp (ukuran visual boleh lebih kecil) |
| Text scaling | Hingga **200%** tanpa kehilangan konten atau fungsi; tinggi komponen = minimum; uji layar 320 dp pada 200% |
| Warna | Bukan satu-satunya pembeda (terpilih = warna + border + centang; error = warna + ikon + teks; status pembayaran = warna + ikon + teks) |
| Semantics | Tile layanan: "Ojek, tombol". Harga dibaca "dua belas ribu rupiah" (`semanticsLabel`). Peta punya alternatif teks (alamat jemput/tujuan). Bottom sheet mengumumkan judulnya |
| Fokus | Urutan fokus = urutan visual; ring 2 dp `primary` |
| Gerak | Hormati "Hapus animasi" Android (`MediaQuery.disableAnimations`); tanpa kedip > 3 Hz |
| Status pesanan | Perubahan status dibacakan (live region) dan juga muncul sebagai notifikasi |
| Bantuan | Chip Bantuan dapat dijangkau TalkBack dalam ≤ 2 langkah dari layar pelacakan; label "Bantuan, tombol"; item sheet punya label jelas ("Hubungi nomor darurat") |
| Bahasa | Atur `Locale` id-ID |

---

## 19. Flutter Implementation Guidelines

> Tidak ada kode; ini kontrak implementasi. Nama API mengikuti Flutter stabil terbaru; **verifikasi terhadap versi Flutter yang dikunci proyek** (mis. `CardThemeData`, `DialogThemeData`, `TabBarThemeData` menggantikan `CardTheme`, `DialogTheme`, `TabBarTheme` pada versi baru).

### 19.1 Fondasi
- `useMaterial3: true` 🔒; bangun `ColorScheme` **manual** (bukan `fromSeed`).
- Satu `ThemeData` terang di `app_theme`; tema gelap menyusul (§26).
- **Tidak ada** warna, ukuran font, padding, radius, atau shadow literal di widget fitur.
- Gunakan `Color.withValues(alpha:)` (bukan `withOpacity`, usang) saat menerapkan alpha token.

### 19.2 Pemetaan ColorScheme

| `ColorScheme` | Token |
|---|---|
| `primary` / `onPrimary` | `primary` `#008A10` / `on-primary` |
| `primaryContainer` / `onPrimaryContainer` | `primary-container` / `text-primary` |
| `secondary` / `onSecondary` | `accent-blue-strong` / putih |
| `tertiary` | `accent-purple` |
| `error` / `onError` | `error` / putih |
| `errorContainer` / `onErrorContainer` | `error-container` / `on-error-container` |
| `surface` / `onSurface` | `surface` / `text-primary` |
| `surfaceContainerHighest` | `surface-variant` |
| `onSurfaceVariant` | `text-secondary` |
| `outline` / `outlineVariant` | `outline` / `outline-subtle` |
| `inverseSurface` / `onInverseSurface` | `inverse-surface` / `inverse-on-surface` |
| `scrim` | `scrim` |
| `surfaceTint` | **transparan** (mematikan tint M3 di semua widget) |

`brand`, `accent-*`, `*-tint`, `warning*`, `info*`, `skeleton-*`, serta token ukuran, disimpan di **`ThemeExtension<AppColors>`** (wajib mengimplementasikan `copyWith` dan `lerp`) dan diakses lewat satu extension `context.appColors`.

### 19.3 Pemetaan komponen ke tema Flutter

| Komponen | Mekanisme |
|---|---|
| Tipografi | `TextTheme` §5.2 dengan `fontFamily` Rubik dari aset |
| Spacing / radius / shadow / ukuran | Kelas konstanta `AppSpacing`, `AppRadius`, `AppShadows`, `AppSizes` |
| Tombol | `FilledButtonTheme`, `OutlinedButtonTheme`, `TextButtonTheme`: `StadiumBorder`, **`minimumSize`** 48 (CTA 56, bukan `fixedSize`), `tapTargetSize: padded`; default M3 `minimumSize` 40 harus ditimpa |
| Input | `InputDecorationTheme` (outlined, radius 12, border `outline`); `SearchBarThemeData` dengan `constraints` min tinggi 48 (default M3 56) |
| Kartu | `CardThemeData` (elevation 0, border `outline-subtle`, radius 16) + wrapper `BoxShadow` token |
| Navigasi | `AppBarTheme`; `AppBottomNav` (§16); `BottomSheetThemeData` (radius atas 24, `showDragHandle` atau handle kustom 32×4 dp, elevation 0 untuk modal); `DialogThemeData` (radius 24, elevation 0); `TabBarThemeData` |
| Snackbar | `SnackBarThemeData`: floating, latar `inverse-surface`, radius 12, margin 16 dp di atas Bottom Navigation |
| Chip | `ChipThemeData` (pill; tinggi visual min 32; tap target padded) |
| Switch/Checkbox/Radio | Tema mengikuti `primary` |
| Transisi halaman | `PredictiveBackPageTransitionsBuilder` di Android (§19.5) |

Komponen yang **dibangun kustom** (bukan widget M3 langsung): `AppBottomNav`, `ServiceCard`, `ActiveOrderBanner`, `VehicleOptionTile`, `DriverCard`, `PriceSummary`, `PaymentMethodTile`, `TransactionTile`, `StatusStepper`, `PaymentStatusChip`.

### 19.4 Text scaling dan layout fleksibel
- Gunakan `Flexible`/`Expanded`, `Wrap`, dan `IntrinsicHeight` terbatas; hindari `SizedBox(height: …)` tetap pada container berisi teks.
- Komponen memakai `ConstrainedBox(minHeight:)`; label boleh membungkus.
- Tes pada `TextScaler.linear(2.0)` untuk semua layar F1 (§28).

### 19.5 Edge-to-edge, safe area, dan predictive back
- **Edge-to-edge:** aktifkan `SystemUiMode.edgeToEdge`; Android 15+ (target SDK 35) memaksakannya. Atur warna dan brightness ikon status bar **per layar** (ikon terang di atas `brand`, gelap di atas putih) lewat `SystemUiOverlayStyle`; atur `systemNavigationBarContrastEnforced` sesuai kebutuhan.
- **Inset:** `MediaQuery.viewPaddingOf(context).bottom` untuk sticky CTA/Bottom Navigation; `viewInsetsOf` untuk keyboard. `Scaffold(extendBody)` hanya jika konten di bawah bar memang dirancang tembus.
- **Predictive back:** set `android:enableOnBackInvokedCallback="true"` pada manifest; gunakan `PopScope` (bukan `WillPopScope`, usang); animasi pratinjau penuh pada Android 14+ dan hanya ketika route dapat di-pop (`canPop: true`). Jangan menonaktifkan `canPop` kecuali ada kebutuhan eksplisit (§14.2). Sheet persisten memakai `PopScope(canPop: sheetSudahCollapse)`.

### 19.6 Struktur folder dan penamaan
```
lib/
  core/
    theme/            app_colors, app_typography, app_spacing, app_radius,
                      app_shadows, app_sizes, app_motion, app_theme
    widgets/          komponen reusable §19.7
    l10n/             arb id (default)
  features/
    auth/  home/  order/  tracking/  help/  payment/  activity/  account/
assets/
  fonts/ (Rubik)   icons/ (svg)   illustrations/
```
Jika 🟡 D-11 disetujui, `core/theme` dan `core/widgets` diekstrak menjadi paket `design_system` yang dipakai Aplikasi Pelanggan dan Driver.

**Penamaan token:** `kebab-case` di dokumen → `lowerCamelCase` di Dart. Contoh: `space-lg` → `AppSpacing.lg`; `space-xxl` → `AppSpacing.xxl`; `radius-pill` → `AppRadius.pill`; `accent-blue-strong` → `accentBlueStrong`; `elevation-1` → `AppShadows.e1`. **Tidak ada nama token yang diawali angka.**
**Penamaan widget:** awalan `App` untuk generik (`AppPrimaryButton`); nama domain untuk spesifik fitur (`VehicleOptionTile`). Satu komponen = satu file.

### 19.7 Katalog komponen reusable
**[F1]:** `AppPrimaryButton`, `AppSecondaryButton`, `AppTextButton`, `AppIconButton`, `AppChip`, `AppSearchBar`, `AppTextField`, `LocationField`, `ServiceCard`, `ActiveOrderBanner`, `VehicleOptionTile`, `DriverCard`, `PriceSummary`, `PaymentMethodTile`, `PaymentStatusChip`, `TransactionTile`, `OrderStatusChip`, `InfoListTile`, `InfoStrip`, `SectionHeader`, `AppBottomNav`, `AppBottomSheet`, `AppDialog`, `AppSnackbar`, `NotificationBadge`, `StatusStepper`, `EmptyState`, `ErrorState`, `SkeletonBox`, `AppAvatar`, `AppTabs`, `OtpField`, `HelpSheet`, `AppMapView`, `MapMarker`.
**[F2]:** `ServiceGrid`, `ServiceGridItem`, `CategoryTile`, `PromoBannerCard`, `WalletCard`, `FeatureCard`, `ModuleTabBar`, `ShareTripButton` (tingkat 2), `SosButton` (tingkat 3).
**Kondisional:** `RatingBar` 🟡 D-15.

**Urutan pengerjaan komponen [F1].** Dikerjakan per gelombang; tiap gelombang harus lulus *definition of done* sebelum gelombang berikutnya dipakai di layar fitur.

| Gelombang | Komponen | Alasan urutan |
|---|---|---|
| **0. Fondasi** | `app_colors` (+ `ThemeExtension`), `app_typography`, `app_spacing`, `app_radius`, `app_shadows`, `app_sizes`, `app_motion`, `app_theme`; font Rubik terbundel; `l10n` id | Semua komponen bergantung pada token dan tema |
| **1. Primitif** | `AppPrimaryButton`, `AppSecondaryButton`, `AppTextButton`, `AppIconButton`, `AppChip`, `AppTextField`, `AppAvatar`, `NotificationBadge`, `SkeletonBox`, `SectionHeader` | Dipakai di hampir semua layar; menetapkan pola state (§21.1) dan text scaling |
| **2. Umpan balik dan wadah** | `AppBottomSheet`, `AppDialog`, `AppSnackbar`, `EmptyState`, `ErrorState`, `InfoStrip`, `InfoListTile`, `AppTabs` | Setiap daftar dan alur butuh empty/error/loading; dialog dan sheet dipakai oleh pembatalan dan Bantuan |
| **3. Masuk dan kerangka navigasi** | `OtpField`, `AppSearchBar`, `AppBottomNav` | Membuka layar Masuk, Verifikasi, dan Beranda; kerangka aplikasi dapat dijalankan end-to-end lebih awal |
| **4. Inti pemesanan** | `ServiceCard`, `LocationField`, `AppMapView`, `MapMarker`, `VehicleOptionTile`, `PriceSummary`, `PaymentMethodTile`, `StatusStepper`, `DriverCard`, `HelpSheet`, `ActiveOrderBanner` | Alur bernilai utama (memesan dan melacak); `AppMapView` dimulai sebagai spike teknis **sejak gelombang 1** karena bergantung pada 🟡 D-05 |
| **5. Pembayaran dan riwayat** | `PaymentStatusChip`, `OrderStatusChip`, `TransactionTile` | Bergantung pada `PriceSummary` dan data pesanan |
| **6. Kondisional dan F2** | `RatingBar` 🟡 D-15; seluruh komponen [F2] | Dibangun hanya setelah keputusan atau fase berikutnya |

**Definition of done per komponen:** hanya memakai token (tanpa literal); seluruh state di §21.1; tinggi berupa minimum dan teruji pada text scale 2,0; golden test pada lebar 320/360/412 dp; semantics dan area sentuh ≥ 48 dp terverifikasi (§28.1); terdokumentasi dengan label fase.

### 19.8 Paket yang disarankan 💡
`flutter_svg`, `intl` + `flutter_localizations`, `cached_network_image`, paket peta sesuai 🟡 D-05 (dibungkus `AppMapView`), `geolocator`, `url_launcher` (membuka dialer `tel:` untuk nomor darurat/dukungan), `share_plus` [F2]. Skeleton: `shimmer` atau implementasi kustom. **Hindari** `google_fonts` fetch runtime; bundel font.

### 19.9 Performa
- Impeller aktif (default Android); hindari `Opacity`, `ShaderMask`, dan `ClipRRect` bertingkat pada daftar karena memicu `saveLayer`.
- `const` constructors; `ListView.builder`/sliver untuk daftar; `cacheWidth`/`cacheHeight` untuk gambar.
- Bungkus peta dan marker animasi dengan `RepaintBoundary`; pembaruan posisi driver diinterpolasi dan **dibatasi ≈ 1 Hz** untuk pembangunan ulang.
- Target 60 fps di perangkat menengah (frame build + raster ≤ 16 ms); ukur dengan mode profile dan DevTools.
- Bayangan blur besar hanya pada elemen tunggal (sheet, Bottom Navigation), bukan pada setiap item daftar.

---

## 20. Design Consistency Rules

1. `brand` untuk identitas; `primary` untuk aksi bertulisan. Teks kecil tidak pernah di atas `brand`.
2. Satu CTA primary per layar, pill, sticky di bawah.
3. Ikon layanan selalu di tile berlatar tint; tile 56 dp (kartu/grid) atau 48 dp (list).
4. Beranda menampilkan empat layanan resmi memakai `ServiceCard` adaptif 2 kolom; `ServiceGrid` tersedia untuk kebutuhan grid tambahan sesuai aturan §7.1.
5. Judul seksi = `titleMedium`; jarak antar seksi 24 dp; margin layar 16 dp.
6. Hanya token spacing/radius/elevasi/tipografi dari dokumen ini.
7. Interaktif utama = pill; kartu = 16 dp; sheet/dialog = 24 dp.
8. Kartu putih = border `outline-subtle` + `elevation-1`.
9. Harga rata kanan, format `Rp12.000`, label "Perkiraan biaya" sebelum selesai dan "Total biaya" sesudahnya.
10. Bottom Navigation: label selalu tampil, 3–5 tab, tab aktif `primary` + indikator atas `brand`.
11. State terpilih = warna + border + ikon centang.
12. Teks putih hanya di atas `primary`, `accent-blue-strong`, `error`, `inverse-surface`; teks gelap di atas kuning dan semua tint.
13. Satu bahasa UI (id-ID), *sentence case*, istilah sesuai §0.6.
14. Setiap data async memiliki 4 state: loading, kosong, error, berisi (§21.4).
15. Aksi destruktif selalu dikonfirmasi; back tidak pernah membatalkan pesanan.
16. Komponen baru harus didokumentasikan di file ini (label keandalan, fase, status keputusan) sebelum dipakai.
17. Label [F2] tidak menghapus scope UI CR-001. Komponen/layanan gated dapat dirancang dengan state availability, tetapi tidak boleh ditampilkan siap transaksi tanpa konfirmasi backend dan release.
18. Tinggi komponen = minimum, tidak tetap, agar mendukung text scaling 200%.
19. Bantuan terjangkau di setiap status pesanan aktif; tidak memakai warna `error` untuk aksi rutin.
20. Biaya pembatalan (bila ada) selalu ditampilkan **sebelum** konfirmasi pembatalan; tidak ada nominal yang di-hardcode.
21. Atribusi/logo penyedia peta tidak boleh tertutup sheet pada titik berhenti mana pun.

---

## 21. Component States dan System Feedback

### 21.1 Matriks state interaktif

| State | Tombol primary | Input | Item list/kartu tappable |
|---|---|---|---|
| Default | `primary` | border `outline` | putih |
| Pressed | `primary-pressed` + ripple | — | ripple `primary` 8% |
| Focused | ring 2 dp `primary` | border 2 dp `primary` | ring 2 dp |
| Disabled | latar `outline-subtle`, teks `text-disabled` | latar `surface-variant` | konten 40% |
| Loading | spinner 20 dp | — | skeleton |
| Error | — | border `error` + ikon + pesan | — |
| Selected | — | — | `primary-container` + border `primary` + centang |

### 21.2 Bottom Sheet
Drag handle 32 × 4 dp `outline-subtle`, 8 dp dari tepi atas; radius atas 24; titik berhenti 40% / 90% tinggi layar (sheet pemesanan ±50%). Modal: scrim 40%, tanpa bayangan. Persisten di atas peta: tanpa scrim, `elevation-3`.

### 21.3 Dialog, Snackbar
- **Dialog:** radius 24, padding 24, judul `titleLarge`, isi `bodyMedium`, aksi di kanan bawah; aksi destruktif `error`; tanpa bayangan (scrim saja).
- **Snackbar:** floating, tinggi min. 48, durasi 4 dtk, satu aksi opsional (teks putih atau `accent-yellow`), tidak menutup Bottom Navigation.
- Informasi penting tidak memakai toast.

### 21.4 Empty / Loading / Error

| State | Spesifikasi |
|---|---|
| Loading | Skeleton shimmer meniru bentuk konten; spinner hanya untuk aksi tunggal; siklus shimmer 1,2 dtk |
| Kosong | Ilustrasi 120 dp + judul `titleMedium` + deskripsi `bodyMedium` `text-secondary` + CTA opsional; rata tengah |
| Error | Ikon/ilustrasi + pesan jelas + "Coba lagi"; simpan data terakhir bila ada |
| Offline | Strip `warning-container` di bawah app bar: "Kamu sedang offline" (ikon + teks) |

---

## 22. Motion 💡

| Token | Durasi | Kurva | Penggunaan |
|---|---|---|---|
| `motion-fast` | 100 ms | `easeOut` | Ripple, perubahan warna |
| `motion-base` | 200 ms | `easeOutCubic` | Chip, switch, expand kecil |
| `motion-slow` | 300 ms | `easeInOutCubic` | Bottom sheet, transisi layar |
| `motion-map` | 400–600 ms | `easeInOut` | Kamera peta ke rute/driver |

- Pergerakan marker driver diinterpolasi halus antar pembaruan lokasi.
- Hormati `MediaQuery.disableAnimations`: ganti dengan fade/instan.
- Haptik ringan hanya saat pesanan dikonfirmasi dan saat driver ditemukan.

---

## 23. Content dan Copy Rules 💡

| Aspek | Aturan |
|---|---|
| Bahasa | Bahasa Indonesia 🔒, kata ganti "kamu", konsisten |
| Kapitalisasi | *Sentence case* untuk judul, tombol, label |
| Mata uang | `Rp12.000` (tanpa spasi, titik ribuan), `NumberFormat` locale `id_ID` |
| Waktu | 24 jam ("14.30"); ETA "7–10 mnt" |
| Jarak | "2,4 km" |
| Tanggal | "3 Des 2026" |
| Panjang | Judul ≤ 40 karakter; tombol ≤ 20 karakter |
| Nada error | Jelaskan apa yang terjadi + langkah berikut ("Koneksi terputus. Coba lagi.") |
| Istilah | Sesuai §0.6 (Pesanan, Perjalanan, Driver, Biaya perjalanan, Aktivitas) |
| Keselamatan dan pembatalan | Kalimat singkat dan tenang, tanpa menyalahkan, nominal biaya eksplisit; tidak memakai bahasa yang menimbulkan panik |

---

## 24. Pola Halaman dan Alur Pemesanan [F1]

### 24.1 Marker dan rute peta 💡 (warna marker ✅)

| Elemen | Spesifikasi |
|---|---|
| Titik jemput | Pin `accent-orange` + outline putih 2 dp |
| Tujuan | Penanda `brand` (panah) di lingkaran putih |
| Rute | Garis 4 dp `brand`, outline putih 2 dp |
| Driver | Ikon kendaraan 40 dp (motor/mobil sesuai layanan) berputar sesuai arah |
| Peta | Gaya muted; kontrol peta kanan bawah di atas sheet |

### 24.2 Alur pemesanan

| Langkah | Komposisi utama | CTA / aksi |
|---|---|---|
| 0. Masuk | Splash → Masuk → Verifikasi kode → izin lokasi kontekstual (§24.6) | **"Lanjut"** |
| 1. Beranda | App bar `brand`, `ActiveOrderBanner` (jika ada), 2 `ServiceCard` | Tap search atau kartu layanan |
| 2. Tentukan tujuan | `LocationField`: titik jemput **terisi lokasi saat ini secara default dan tetap dapat diubah**; tujuan diisi pelanggan; hasil pencarian (§24.9) | Pilih tempat tujuan |
| 3. Pilih layanan dan konfirmasi | Peta + sheet: `VehicleOptionTile` (Ojek, Mobil), baris metode pembayaran (§25.2), `PriceSummary` ringkas | **"Pesan [Layanan]" + perkiraan biaya** (CTA 56 dp dua baris). Label **dinamis** mengikuti opsi terpilih: **"Pesan Ojek"** atau **"Pesan Mobil"**; berubah seketika saat pelanggan berganti opsi. CTA nonaktif selama titik jemput/tujuan belum valid; saat perkiraan biaya dimuat, area harga menampilkan skeleton dan CTA tetap nonaktif |
| 4. Mencari driver | Sheet dengan `StatusStepper`; chip Bantuan. Bila pencarian berakhir tanpa driver → pemulihan di §24.3 | Text button "Batalkan pesanan" (dialog §24.7) |
| 5. Driver menuju titik jemput | `DriverCard` (nama, kendaraan, plat nomor), ETA `headlineSmall`, rute di peta; chip Bantuan | Tombol kontak (§13.4), Bantuan (§24.5) |
| 6. Perjalanan berlangsung | Sheet ringkas: `DriverCard`, tujuan, ETA; chip Bantuan | Bantuan (§24.5); bagikan perjalanan dan SOS [F2] |
| 7. Selesai | Layar muncul **ketika sistem/backend menandai pesanan selesai** (pelanggan tidak memiliki tombol "selesai"). Isi: `PriceSummary` (Total biaya) + `PaymentStatusChip`; aksi sesuai metode (§25.6) | **"Kembali ke beranda"** (CTA primary); text button **"Lihat aktivitas"** membuka detail pesanan/transaksi; rating 🟡 D-15 bila disetujui |
| 8. Aktivitas | Tabs Pesanan · Transaksi | Tap untuk detail |

### 24.3 Status pesanan
`StatusStepper`: titik 12 dp + garis 2 dp; langkah selesai `primary`, aktif `brand` (berdenyut halus), belum `outline-subtle`; setiap langkah ber-label teks.

| Status | Chip (`OrderStatusChip`) |
|---|---|
| Mencari driver | `info-container`, ikon info, teks `text-primary` |
| Driver menuju titik jemput / Dalam perjalanan | `info-container`, ikon info, teks `text-primary` |
| Selesai | `primary-container`, ikon centang `success`, teks `text-primary` |
| Dibatalkan | `surface-variant`, ikon, teks `text-secondary` |
| Dibatalkan, dikenakan biaya | `warning-container`, ikon, teks `warning` (hanya jika backend menandai ada biaya) |
| Dibatalkan oleh driver | `surface-variant`, ikon, teks `text-secondary`; CTA "Pesan lagi"; biaya untuk pelanggan mengikuti backend 🟡 D-17 |
| Tidak ada driver | `error-container`, ikon, teks `on-error-container`; **tindakan pemulihan wajib tersedia** (di bawah) |

**Pemulihan: Tidak ada driver.** Pemicu: backend menandai pencarian berakhir tanpa driver (batas waktu pencarian mengikuti backend). Pesanan sudah berstatus akhir, sehingga **tidak ada** tombol "Batalkan pesanan".

| Elemen | Spesifikasi |
|---|---|
| Tampilan | Sheet di atas peta (titik jemput dan tujuan tetap terlihat); ilustrasi 120 dp; judul `titleLarge` "Belum ada driver yang tersedia"; deskripsi `bodyMedium` `text-secondary` "Coba cari lagi atau ganti layanan." |
| **"Cari driver lagi"** (primary, 56 dp) | Membuat pencarian baru dengan layanan, titik jemput, tujuan, dan metode pembayaran yang sama; `StatusStepper` mulai dari awal; tombol menampilkan loading dan tidak dapat ditekan ganda |
| **"Ganti layanan"** (secondary) | Kembali ke langkah 3 §24.2 dengan titik jemput dan tujuan tetap; opsi layanan yang sedang tidak tersedia ditandai nonaktif beserta alasannya |
| "Kembali ke beranda" (text button) | Menutup alur; pesanan tampil di tab Pesanan dengan chip "Tidak ada driver" dan **tidak** masuk tab Transaksi |
| Biaya | Tidak ada biaya yang ditampilkan kecuali backend menyediakannya 🟡 D-17 |
| Batas percobaan ulang | Mengikuti backend; bila tercapai, sembunyikan "Cari driver lagi" dan tampilkan "Ganti layanan" dan "Kembali ke beranda" |
| Koneksi terputus saat mencari | Pertahankan status terakhir dengan strip offline (§21.4) dan sinkronkan dari server saat tersambung; **jangan** menampilkan "Tidak ada driver" berdasarkan dugaan lokal |
| Aksesibilitas | Perubahan status dibacakan; fokus berpindah ke judul sheet |

### 24.4 Konsistensi antarhalaman
- Layar pemesanan dan pelacakan: peta di atas, bottom sheet di bawah, CTA sticky di dalam/di bawah sheet.
- Judul status ada di atas isi sheet pada setiap langkah (`headlineSmall` untuk status utama).
- Tombol utama selalu di bawah; aksi sekunder/destruktif di kiri atau sebagai text button.
- Daftar apa pun mengikuti pola `InfoListTile`/`TransactionTile` + divider inset.

### 24.5 Keselamatan dan Bantuan [F1 tingkat 1] 🟡 D-14

Keselamatan dibangun bertahap. **Tingkat 1** tidak memerlukan backend tambahan selain data driver, kendaraan, dan konfigurasi kontak.

| Tingkat | Isi | Fase | Syarat |
|---|---|---|---|
| **1** | Informasi perjalanan yang jelas + entri **Bantuan** | **[F1]** | Data driver/kendaraan/ETA; kontak dukungan dan nomor darurat dikonfigurasi 🟡 D-19 |
| 2 | **Bagikan perjalanan** lewat tautan pelacakan | [F2] | Tautan ber-token dengan masa berlaku, kebijakan privasi |
| 3 | **SOS** dengan berbagi lokasi | [F2] | Kontak darurat, penanganan insiden oleh Admin, dasar hukum/persetujuan |

**Informasi perjalanan (tingkat 1).** Pada sheet pelacakan, `DriverCard` selalu memuat nama driver, jenis kendaraan, dan plat nomor (plat dalam chip `titleSmall`); foto driver tampil bila data tersedia. Rute, titik jemput/tujuan, dan ETA terlihat di peta dan sheet. Data ini tidak boleh disembunyikan di balik aksi tambahan.

**Entri Bantuan.**

| Properti | Nilai |
|---|---|
| Bentuk | Chip pill putih bertulisan "Bantuan" + ikon 20 dp, `elevation-2`, kanan atas peta (§15.3); tinggi visual 32 dp, area sentuh 48 dp |
| Tersedia pada | Semua status pesanan aktif: mencari driver, driver menuju titik jemput, dalam perjalanan |
| Warna | Latar `surface`, teks/ikon `text-primary`. **Bukan `error`**: aksi rutin tidak boleh terlihat seperti alarm |
| Aksi | Membuka `HelpSheet` (bottom sheet modal) |

**`HelpSheet`.** Judul `titleLarge` "Butuh bantuan?". Isi memakai `InfoListTile` (§13.8):
1. **Hubungi dukungan** — membuka saluran terkonfigurasi 🟡 D-19 (telepon, pesan, atau layar dalam aplikasi).
2. **Hubungi nomor darurat** — membuka dialer dengan nomor terisi (`tel:`), **tanpa memanggil otomatis**; nomor dikonfigurasi, bukan hardcode (mis. 112 di Indonesia, verifikasi).
Setiap item memakai ikon 24 dp dan sub-teks singkat. Sheet ditutup dengan gestur biasa dan tidak menghentikan pesanan.

**Aturan keselamatan UI.**
- Aksi lanjutan (SOS tingkat 3) **tidak** berupa tombol mengambang di peta; ia berada di `HelpSheet` dan memerlukan konfirmasi yang sulit tertekan tidak sengaja (mis. tahan 2 dtk atau hitung mundur 5 dtk yang dapat dibatalkan), warna `error`.
- **Bagikan perjalanan (tingkat 2):** ikon bagikan di `HelpSheet`; setelah dibagikan, chip status "Perjalanan dibagikan" dengan aksi "Hentikan".
- Bahasa tenang dan faktual (§23); jangan membuat pelanggan khawatir tanpa alasan.

### 24.6 Autentikasi [F1] D-16 lokal — policy konseptual Owner-approved, runtime belum aktif

**Keputusan default (Opsi A): login wajib sebelum masuk aplikasi.** Alasan: pesanan, pembatalan, pembayaran tunai, dan penanganan sengketa membutuhkan identitas pelanggan yang pasti. Opsi B (jelajah dulu, login saat "Pesan") ditunda hingga dibahas; jika dipilih, pesanan yang sedang disusun harus bertahan selama proses login.

> **Policy konseptual Owner Decision Record Revision 9:** registrasi meminta nomor HP dan email; salah satu identitas yang berhasil diverifikasi menyelesaikan registrasi, sedangkan identitas lainnya tetap belum terverifikasi. Login memakai nomor HP atau email yang sudah terverifikasi. Kanal konseptual OTP adalah SMS, WhatsApp, dan email; OTP hanya dikirim ke identitas terverifikasi yang tersedia. Provider aktual, biaya/kontrak, konfigurasi dan integrasi belum dipilih atau diaktifkan. Rancangan layar ini bukan klaim OTP runtime berjalan.

| Layar | Isi dan aturan |
|---|---|
| **Splash** | Android 12+ SplashScreen API; latar putih + logo `[AppName]` 🟡 D-07; tanpa animasi panjang |
| **Masuk** | Logo/ilustrasi → judul `headlineSmall` "Masuk" → deskripsi `bodyMedium` `text-secondary` → `AppTextField` identitas → teks legal `bodySmall` dengan tautan "Syarat dan Ketentuan" dan "Kebijakan Privasi" (`primary`) → **sticky CTA "Lanjut"** (naik bersama keyboard). Validasi inline; error = ikon + teks |
| **Verifikasi kode** | Judul "Masukkan kode" + sub-teks yang menyebut tujuan terverifikasi · `OtpField` (jumlah kotak mengikuti keputusan terpisah; digit count masih OPEN/TBD; kotak min. 48×56 dp, `radius-md`) · hitung mundur kirim ulang `bodySmall` `text-secondary` ("Kirim ulang kode dalam 00:30"), lalu menjadi text button "Kirim ulang kode" · text button "Ubah" untuk identitas · CTA "Lanjut" aktif saat kode lengkap |
| **Error verifikasi** | "Kode salah. Coba lagi." (ikon + teks `error`); kode kedaluwarsa dan batas percobaan memakai pesan terpisah dari backend; tidak ada pesan yang membocorkan apakah akun ada |
| **Izin lokasi** | Muncul **kontekstual** sebelum dialog sistem: ilustrasi + judul + penjelasan manfaat + CTA "Izinkan lokasi" + text button "Nanti saja". Jika ditolak, pelanggan dapat mengisi titik jemput secara manual 💡. Izin notifikasi (Android 13+) diminta pada momen relevan, bukan di awal |
| **Sesi berakhir** | Kembali ke Masuk dengan pesan "Sesi berakhir. Masuk lagi."; pesanan aktif tetap tersimpan di server dan muncul lagi sebagai `ActiveOrderBanner` setelah login |
| **Keluar** | Dari Akun; dialog konfirmasi "Keluar dari akun?" |

Catatan teknis: dukung pengisian kode otomatis dari SMS bila kanalnya SMS (mekanisme Android yang dipakai diverifikasi saat implementasi) 💡; jangan menyimpan token di penyimpanan biasa (gunakan penyimpanan aman); jangan menampilkan kode di notifikasi layar kunci.

### 24.7 Pembatalan pesanan [F1] 🟡 D-17

Aturan dan nominal biaya pembatalan ditetapkan oleh bisnis dan backend. Desain hanya menyediakan **wadah** yang menampilkan data tersebut secara jujur.

**Alur.**
1. Aksi "Batalkan pesanan" (text button berwarna `error`, ada di sheet status; tidak berada tepat di sebelah CTA utama).
2. **Dialog konfirmasi** (§21.3): judul "Batalkan pesanan?".
   - **Tanpa biaya / tidak ada data biaya:** isi "Pesanan akan dibatalkan." — **tanpa menyebut nominal**.
   - **Ada biaya (data dari backend):** isi menyebut "Kamu akan dikenakan biaya pembatalan Rp[nominal]" disertai alasan singkat dari backend; nominal memakai `titleMedium`.
   - Aksi: **"Kembali"** (default, di kiri) dan **"Ya, batalkan"** (teks `error`, di kanan). Fokus awal pada "Kembali".
3. (Opsional 🟡) daftar alasan pembatalan sebagai radio, hanya jika bisnis memerlukannya.
4. Hasil: layar ringkas "Pesanan dibatalkan" + `PriceSummary` (menampilkan baris "Biaya pembatalan" bila ada) + CTA "Pesan lagi".

**Aturan.**
- Nominal, batas waktu gratis, dan hitung mundur **tidak boleh di-hardcode** atau dikarang; semua dari backend.
- Pesanan dibatalkan **tanpa biaya** hanya tampil di tab **Pesanan**; yang **berbiaya** juga tampil di tab **Transaksi** dengan `PaymentStatusChip` sesuai metode (cara menagih biaya pada pembayaran tunai mengikuti backend).
- Pembatalan oleh driver atau "tidak ada driver": pesan netral tanpa menyalahkan, CTA "Pesan lagi"; biaya untuk pelanggan mengikuti backend.
- Back/gestur **tidak pernah** membatalkan pesanan (§14.2).

### 24.8 Peta: penyedia, atribusi, dan state [F1] 🟡 D-05

**Prinsip.** Penyedia peta belum ditetapkan. Keputusan ini juga mengikat geocoding/autocomplete tempat, rute, estimasi jarak/ETA (yang memengaruhi biaya), gaya peta, biaya, dan syarat atribusi. Karena itu:
- Bungkus peta dalam widget internal **`AppMapView`** dan marker dalam **`MapMarker`**; layar fitur tidak boleh memanggil API penyedia langsung. Pergantian penyedia hanya menyentuh pembungkus.
- Sebaiknya Pelanggan, Driver, dan Admin memakai penyedia yang sama.

**Atribusi dan logo.**

| Aturan | Nilai |
|---|---|
| Posisi | Kiri bawah area peta; **tidak boleh tertutup** bottom sheet pada titik berhenti mana pun |
| Cara | Atur padding/margin peta sehingga logo dan teks atribusi terdorong di atas sheet (gunakan fitur yang disediakan paket peta) |
| Konten | Logo dan/atau teks atribusi sesuai syarat penyedia (mis. kredit data jika OSM); tidak disembunyikan atau dibuat tak terbaca |
| Kontrol peta | Tombol "lokasiku"/pusatkan kanan bawah, 48 dp, `elevation-2`, di atas sheet; atribusi dan kontrol tidak saling menimpa |

**Gaya dan marker.** Gaya muted (§24.1) diterapkan lewat mekanisme styling penyedia; marker 40 dp menggunakan bitmap sesuai kepadatan layar. Warna marker mengikuti §24.1.

**State peta.**

| State | Perilaku |
|---|---|
| Memuat | Skeleton abu-abu `skeleton-base` di area peta |
| Gagal dimuat | `ErrorState` + "Coba lagi"; tetap tampilkan alamat jemput/tujuan sebagai teks |
| Izin lokasi ditolak | Banner `InfoStrip` + aksi "Atur izin"; titik jemput dapat diisi manual |
| GPS mati | Prompt singkat untuk menyalakan lokasi |
| Offline saat pelacakan | Strip offline (§21.4); posisi terakhir tetap tampil dengan keterangan "Diperbarui 20 dtk lalu" |

### 24.9 Titik jemput dan tujuan [F1] 🟡 D-21

**Default titik jemput:** **lokasi saat ini**, jika izin lokasi diberikan dan lokasi berhasil didapat. Pelanggan **selalu dapat mengubahnya** sebelum memesan.

| Aspek | Spesifikasi |
|---|---|
| Tampilan baris jemput | Ikon titik `accent-orange` · label "Lokasi saat ini" `labelMedium` `text-secondary` · alamat hasil reverse geocoding `bodyMedium` (maks. 2 baris). Setelah diubah, label menjadi nama tempat/alamat pilihan dan muncul chip "Gunakan lokasi saat ini" untuk mengembalikan |
| Mengubah titik jemput | Ketuk baris → layar pilih lokasi dengan dua cara: (a) cari alamat/tempat; (b) **geser peta** dengan pin tetap di tengah dan alamat yang diperbarui. CTA "Pilih titik jemput"; tombol "lokasiku" memusatkan peta ke lokasi saat ini |
| Tujuan | Wajib diisi lewat pencarian atau pin di peta. Daftar "tempat terakhir/tersimpan" tidak termasuk F1 sampai dikonfirmasi |
| Validasi | Jemput ≠ tujuan (jarak minimum mengikuti backend); bila backend membatasi area layanan: error inline "Lokasi di luar area layanan." (ikon + teks `error`) |
| Setelah pesanan dibuat | Mengubah titik jemput/tujuan mengikuti backend 🟡 D-21; default: tidak tersedia |
| Semantics | "Titik jemput, lokasi saat ini, [alamat]. Ketuk untuk mengubah" |

**Kondisi lokasi tidak tersedia** (tidak ada tebakan; titik jemput tidak pernah diisi otomatis dengan lokasi yang tidak pasti):

| Kondisi | Perilaku |
|---|---|
| Izin ditolak | Baris jemput kosong dengan placeholder "Pilih titik jemput"; `InfoStrip` dengan aksi "Atur izin"; pelanggan tetap dapat memilih titik secara manual |
| GPS mati | Prompt singkat "Nyalakan lokasi" (aksi ke pengaturan); input manual tetap tersedia |
| Lokasi belum didapat | Skeleton pendek "Mencari lokasimu…"; setelah batas waktu implementasi, beralih ke input manual |
| Akurasi rendah | `InfoStrip` `warning-container`: "Lokasimu kurang akurat. Sesuaikan titik jemput." dengan aksi "Sesuaikan" yang membuka pin di peta |
| Semua kondisi di atas | CTA "Pesan [Layanan]" **nonaktif** sampai titik jemput valid |

---

## 25. Pembayaran [F1]

### 25.1 Prinsip
- 🔒 Fase 1: **Tunai** adalah metode yang pasti. Metode non-tunai hanya muncul bila datanya tersedia dari backend 🟡 D-01.
- **Tidak ada asumsi payment gateway atau dompet digital.** UI dirender dari data metode: `jenis` (tunai/non-tunai), `label`, `subjudul` (opsional), `tersedia` (ya/tidak), `alasanTidakTersedia` (opsional). Logo atau ikon penyedia tertentu **tidak** dibundel sampai dikonfirmasi.
- Komponen yang sama dipakai untuk Tunai dan non-tunai.

### 25.2 PaymentMethodTile [F1]
Baris min. 56 dp: ikon 32 dp · label `titleSmall` + subjudul `bodySmall` `text-secondary` · indikator pilihan di kanan.

| Metode | Tampilan |
|---|---|
| **Tunai** 🔒 | Ikon uang, "Tunai", subjudul "Bayar langsung ke driver" |
| Non-tunai (kondisional) | Ikon/label generik dari data; tanpa logo penyedia |
| Tidak tersedia | Disabled + alasan dalam teks (mis. "Tidak tersedia untuk layanan ini") |
Terpilih = radio aktif + border 1,5 dp `primary`. Jika hanya ada satu metode (Fase 1: Tunai), baris tampil **informatif tanpa chevron** dan tidak membuka sheet pemilihan.

### 25.3 PriceSummary — ringkasan biaya perjalanan

| Properti | Nilai |
|---|---|
| Struktur | Baris label–nilai (`bodyMedium`), dirender dari data backend 🟡 D-13; diskon (bila ada) berwarna `primary`; total di baris terakhir (`titleMedium`) dengan divider di atasnya |
| Label total | "Perkiraan biaya" sebelum perjalanan selesai; "Total biaya" setelahnya |
| Format | `Rp12.000`; nilai rata kanan |
| Baris contoh | "Biaya perjalanan", "Biaya lain" (jika ada), "Diskon" (jika ada), "Biaya pembatalan" (jika ada), "Total biaya" — **jumlah dan nama baris mengikuti backend**, bukan di-hardcode |
| Tidak ada | Rincian biaya yang tidak disediakan sistem; jangan menampilkan baris kosong |

### 25.4 PaymentStatusChip
Pill, tinggi min. 28 dp, ikon 16 dp + teks `labelMedium`. Status = ikon + teks + warna.

| Status | Latar | Teks | Ikon | Berlaku |
|---|---|---|---|---|
| Bayar tunai (belum dibayar) | `surface-variant` | `text-secondary` | uang | Tunai, sebelum lunas |
| Menunggu pembayaran | `warning-container` | `warning` | jam | Non-tunai (kondisional) |
| Lunas | `primary-container` | `text-primary` | centang `success` | Semua |
| Gagal | `error-container` | `on-error-container` | silang | Non-tunai (kondisional) |
| Dikembalikan | `info-container` | `text-primary` | panah balik `info` | Kondisional, bila ada kebijakan refund |

### 25.5 Riwayat transaksi (TransactionTile)
Tab "Transaksi" pada Aktivitas. Baris min. 72 dp: tile 48 dp (ikon layanan) · judul `titleSmall` ("Ojek · 3 Des 2026") · sub `bodySmall` (tujuan ringkas, 1–2 baris) · nominal `titleSmall` rata kanan + `PaymentStatusChip` di bawahnya. Header grup per bulan (`labelMedium`). Filter chip (Semua · Lunas · …) hanya bila data mendukung. Empty state: "Belum ada transaksi".

### 25.6 Alur pembayaran Tunai
1. **Konfirmasi:** baris metode "Tunai", `InfoStrip` informatif "Bayar tunai ke driver".
2. **Selesai:** `PriceSummary` (Total biaya) besar `displayMedium`/`titleMedium` + `PaymentStatusChip` "Bayar tunai".
3. **Lunas:** status berubah menjadi "Lunas" ketika sistem mengonfirmasi (mekanisme konfirmasi — driver/sistem — mengikuti backend).
Detail transaksi: `PriceSummary`, metode, status, ID pesanan (dapat disalin), tanggal/waktu. Tombol bantuan 🟡 (belum ditetapkan).

### 25.7 Kondisi khusus
Pembayaran gagal (non-tunai): pesan jelas + opsi "Ganti metode" + "Coba lagi"; jangan menghapus pesanan secara otomatis.

---

## 26. Dark Mode (rencana, F2) 💡 🟡 D-10

Referensi hanya menampilkan tema terang ✅. Token cadangan; **semua nilai belum diverifikasi**.

| Token | Dark | Catatan |
|---|---|---|
| `background` | `#121212` | |
| `surface` | `#1E1E1E` | |
| `surface-variant` | `#2A2A2A` | |
| `brand` | `#00C417` | vs `#121212` 7,95:1 🧮 |
| `primary` | `#00C417` | teks di atasnya gelap (`#06210A`); verifikasi kontras |
| `text-primary` | `#FFFFFF` | 18,73:1 🧮 |
| `text-secondary` | `#B0B5BD` | 9,09:1 🧮 |
| `outline` | `#6B7280` | verifikasi ≥ 3:1 |

Kartu memakai surface bertingkat, bukan bayangan. Ilustrasi dan peta butuh varian gelap.

---

## 27. Panduan untuk Google Stitch

### 27.1 Blok "Design System" untuk ditempel di prompt
```
Design the documented Customer app for Android, Flutter, Material 3. Reference
viewport 360x800dp; use the responsive and accessibility rules in this document.
Primary visual identity: PLAYFUL URBAN MOBILITY, led by Playful & Expressive
across every documented screen. Use 3D Soft Playful only as a supporting style
for product-connected illustrations, Contemporary Indonesian as a subtle local
touch, and Neo-Brutalism only as a limited accent. Do not copy another brand's
logo or assets. Language: Bahasa Indonesia, sentence case.

PRODUCT SCOPE AND AVAILABILITY:
The official services are Ojek (OJEK), Mobil (MOBIL), Makanan (FOOD), and Kirim
(DELIVERY). Promo is an official feature managed by Admin and shown to Customers.
Design scope includes UI/UX representations for all four services and Promo.
This does not mean transactions are available: service/Promo availability follows
approved release-phase decisions, approved business rules and backend configuration.
Any undecided phase, rule or data remains TBD. Render the documented
unavailable/empty/loading/error/disabled states when data or rules are missing.
Never invent or imply a price, merchant, menu, tariff, payment method, Promo rule,
eligibility, discount, service availability, Driver, vehicle, or order status that
is still TBD. Use an honest unavailable state, not plausible sample business data.

COLOR TOKEN MAPPING (use §4 as source of truth; do not substitute values):
- brand #00AA13: identity, app-bar brand, route/large icon graphics; not small text.
  primary #008A10 and primary-pressed #007D0E: text-bearing actions, links and
  focus. primary-container #E3F7E5: selected surfaces and service icon tiles.
- accent-lime #C7F36B: supporting highlight; accent-yellow #FFD166: Promo
  emphasis with text-on-yellow #1F1F1F; accent-coral #FF786B: Makanan;
  accent-sky #69C9F0: Kirim, map and illustration accents. surface-warm #FFF8E9
  is a secondary warm surface.
- background/surface #FFFFFF, surface-variant #F3F4F6, text-primary #1F1F1F,
  text-secondary #5F6672, outline-subtle #E5E7EB, input outline #8A9099.
- info text on white uses accent-blue-strong #0A7EA4; pickup marker uses
  accent-orange #F26B1D; error text uses #D32F2F. Existing accent-red #EE2737
  and accent-blue #0E96BF remain supporting legacy illustration tokens, not the
  canonical Makanan/Kirim colors. Follow §4.6 and §18 for accent limits and
  contrast. Do not use color alone to convey state.
- Follow §4 and §18 for all text/contrast pairs. Do not put small white text on
  brand, coral, sky, lime, or any unverified accent. Limit a non-grid screen to
  at most three accent colors; brand should not dominate more than §4.6 permits.

TYPE AND COMPONENTS:
Use bundled Rubik (400/500/600/700); fallback Roboto. Use the documented Material
3 type scale, 4dp spacing base, 16dp screen margin, 8dp grid gap, 24dp section gap,
documented radii/elevation, and 48dp minimum touch target (CTA 56dp). Preserve the
full component catalog in §19.7 and service components in §29; do not replace the
3-tab global navigation. Do not add features beyond this document.

REQUIRED CUSTOMER SCREENS (design every page in this inventory and §1, §24 and
§29.6; do not omit, ignore, merge, or delete any documented page):
1. App shell/auth: Splash, Masuk, Verifikasi kode/OTP, contextual Izin lokasi,
   legal links, Sesi berakhir, and confirmation before Keluar.
2. Shared: Beranda with all four official service cards, backend availability,
   optional ActiveOrderBanner, and Promo placement based on published backend
   data; Tentukan tujuan/location search and map; Aktivitas with Pesanan/Transaksi
   tabs; order/transaction details; Akun/profile; HelpSheet; cancellation dialog.
3. Ojek/Mobil legacy ride flow: choose/confirm service, quote summary, matching,
   no-Driver result, Driver en route, trip in progress, completion, payment status,
   order history. Tunai applies to the documented Ojek/Mobil flow only. Do not
   assume it is a payment method for FOOD/DELIVERY.
4. Makanan (conceptual UI; transaction readiness TBD): merchant list, menu,
   quantity/cart, delivery address, confirmation, order status, detail/history.
   Show merchant/menu/price only from backend data; otherwise show honest states.
5. Kirim (conceptual UI; transaction readiness TBD): pickup/dropoff, approved
   package details, confirmation, search/assignment, tracking, completion,
   detail/history. Do not invent package policy, price, vehicle or status.
6. Promo: list/detail and terms, select/validate at checkout, discount summary,
   redemption state. Only display backend-published Promo and backend-calculated
   eligibility/discount. Extra Promo tab remains TBD; use the documented Home and
   transaction context without changing the 3-tab navigation.

VISUAL AND INTERACTION RULES:
Playful & Expressive is the main identity across every screen. Use soft 3D only
for product-connected illustrations (for example, an empty state), not generic
decoration. Use Contemporary Indonesian cues subtly and without fictional shops,
places, people, or claims. Limit Neo-Brutalism to a small accent; retain the
documented hierarchy, radii, controls and accessibility. Preserve loading, empty,
error, offline, disabled, selected, success and backend-unavailable states where
relevant. Keep one primary action per screen, touch targets >=48dp, text >=11sp,
text scaling through 200%, focus/semantics, safe areas and map attribution.

RESPONSIVE RULES:
Follow §7.1 and §17: compact <360dp, baseline 360-411dp, medium 412-599dp,
expanded >=600dp; fluid content, adaptive service cards, safe insets and keyboard
handling. Keep portrait for the documented baseline; do not infer a new tablet or
landscape product flow. Preserve the three global tabs: Beranda, Aktivitas, Akun.

CONDITIONAL DOCUMENTED FEATURES:
Wallet, Chat, rating, Share Trip, SOS, extra tabs and dark mode remain conditional
on their existing decision/fase gates. Keep their documented components and
requirements in scope for traceability; do not show them as active without approval.
This prompt does not authorize removing or ignoring any established Customer page,
component, accessibility requirement, responsive rule, or conditional feature.
```

### 27.2 Template prompt per layar
`[Nama layar]` + tujuan pengguna + layanan/konteks + komponen dari §19.7/§29 yang dipakai + availability yang bersumber dari backend + state relevan (default/loading/kosong/error/offline/disabled/success) + "ikuti Design System dan jangan menambah, menghapus, atau menggabungkan halaman dari inventaris §1, §24, dan §29.6".

### 27.3 Urutan generate yang disarankan
Urutan generate adalah pilihan kerja, bukan batas scope halaman: (1) auth dan izin lokasi; (2) Beranda; (3) Aktivitas/detail dan Akun; (4) alur Ojek/Mobil; (5) alur Makanan; (6) alur Kirim; (7) Promo; (8) Bantuan, pembatalan, sesi berakhir dan state kosong/error yang terdokumentasi. Pastikan seluruh halaman dalam §1, §24, dan §29.6 tercakup; jangan menganggap layanan tersedia hanya karena layarnya dirancang. Tinjau konsistensi tiap layar terhadap §20 sebelum lanjut.

---

## 28. Pengujian dan Checklist Kualitas

### 28.1 Pengujian UI Flutter

| Jenis | Cakupan |
|---|---|
| Golden test | Tiap komponen §19.7 pada lebar 320/360/412 dp dan text scale 1,0/1,3/2,0 |
| Widget test + aksesibilitas | `meetsGuideline` untuk `androidTapTargetGuideline`, `labeledTapTargetGuideline`, `textContrastGuideline` |
| Integration test | Alur utama: Masuk → Beranda → pesan → batal; pesan → selesai → transaksi; sesi berakhir → masuk lagi dengan pesanan aktif tetap ada |
| Widget test fitur v3.1 | Dialog pembatalan (dengan dan tanpa data biaya); `HelpSheet` (intent dialer terpanggil dengan nomor terkonfigurasi, tanpa panggilan otomatis); `OtpField` (error, kirim ulang) |
| Skenario kondisi kritis | Seluruh skenario di §28.2 (lokasi tidak tersedia, koneksi terputus, tidak ditemukan driver, dan lainnya) |
| Manual | TalkBack pada alur pemesanan (termasuk Bantuan ≤ 2 langkah); atribusi peta terlihat pada semua titik berhenti sheet; predictive back (Android 14+); edge-to-edge (3-button dan gestur); font scale 200% layar 320 dp |
| Performa | Profile mode: jank pada daftar Aktivitas dan layar pelacakan; waktu start |

### 28.2 Matriks skenario wajib uji

Layanan lokasi dan konektivitas dibungkus abstraksi (mis. `LocationService`, `ConnectivityService`) agar kondisi dapat disimulasikan di widget test dan integration test. **Setiap skenario diuji pada text scale 1,0 dan 2,0.**

| # | Skenario | Perilaku yang diharapkan | Rujukan |
|---|---|---|---|
| 1 | Lokasi: izin ditolak | Titik jemput kosong, `InfoStrip` "Atur izin", pilih titik manual, CTA nonaktif sampai valid | §24.9 |
| 2 | Lokasi: GPS mati | Prompt "Nyalakan lokasi", input manual tetap tersedia | §24.9 |
| 3 | Lokasi: belum didapat | Skeleton lalu beralih ke input manual; tidak menebak lokasi | §24.9 |
| 4 | Lokasi: akurasi rendah | Strip peringatan dan aksi "Sesuaikan" dengan pin di peta | §24.9 |
| 5 | Koneksi terputus: membuka Beranda/Aktivitas | Data terakhir tampil dengan strip offline; `ErrorState` bila belum ada data | §21.4 |
| 6 | Koneksi terputus: menekan "Pesan [Layanan]" | Pesan "Koneksi terputus. Coba lagi."; CTA aktif kembali; percobaan ulang **tidak membuat pesanan ganda** (idempotensi dipastikan di backend) | §21.3, §23 |
| 7 | Koneksi terputus: mencari driver | Status terakhir dipertahankan, strip offline, sinkron saat tersambung; tidak menampilkan "Tidak ada driver" palsu | §24.3 |
| 8 | Koneksi terputus: pelacakan | Posisi terakhir dengan keterangan waktu; Bantuan tetap dapat dibuka (dialer tidak butuh internet) | §24.8, §24.5 |
| 9 | **Tidak ditemukan driver** | Sheet pemulihan: "Cari driver lagi", "Ganti layanan", "Kembali ke beranda"; tanpa "Batalkan pesanan"; batas percobaan sesuai backend | §24.3 |
| 10 | Driver membatalkan | Status netral, CTA "Pesan lagi" | §24.7 |
| 11 | Pelanggan membatalkan | Dialog; biaya hanya dari data backend | §24.7 |
| 12 | Sesi berakhir saat pesanan aktif | Masuk ulang; pesanan aktif muncul kembali sebagai `ActiveOrderBanner` | §24.6 |
| 13 | Peta gagal dimuat | `ErrorState` + alamat jemput/tujuan sebagai teks | §24.8 |
| 14 | Pesanan selesai | Layar Selesai dipicu backend; CTA "Kembali ke beranda" dan "Lihat aktivitas" | §24.2 |
| 15 | Pembayaran gagal (kondisional) | "Ganti metode" dan "Coba lagi"; pesanan tidak dihapus | §25.7 |

### 28.3 Checklist sebelum handoff ke Flutter
- [ ] Tidak ada nilai literal di luar token; tidak ada nama token diawali angka.
- [ ] Semua pasangan teks/latar lulus §18.1.
- [ ] Target sentuh ≥ 48 dp; tinggi komponen berupa minimum.
- [ ] 4 state data (loading/kosong/error/berisi) ada untuk tiap daftar.
- [ ] Diuji pada 320/360/412 dp dan font scale 1,3 dan 2,0.
- [ ] Teks satu bahasa; format sesuai §23; istilah sesuai §0.6.
- [ ] Tidak ada komponen [F2] di layar [F1].
- [ ] Bantuan terjangkau di semua status pesanan aktif; nomor darurat/dukungan berasal dari konfigurasi.
- [ ] Dialog pembatalan menampilkan biaya hanya dari data backend; tidak ada nominal hardcode.
- [ ] Atribusi/logo peta tidak tertutup sheet; layar fitur tidak memanggil API penyedia peta langsung.
- [ ] Seluruh skenario §28.2 lulus pada text scale 1,0 dan 2,0.
- [ ] Komponen dikerjakan sesuai urutan gelombang §19.7 dan memenuhi definition of done.
- [ ] Setiap 🟡 D-xx punya default atau sudah dikonfirmasi.

---

## Lampiran A — Token Ringkas (sumber untuk salin ke kode)

```yaml
color:
  brand: "#00AA13"
  primary: "#008A10"
  primary-pressed: "#007D0E"
  primary-container: "#E3F7E5"
  on-primary: "#FFFFFF"
  accent-red: "#EE2737"
  accent-red-tint: "#FDE3E6"
  accent-blue: "#0E96BF"
  accent-blue-strong: "#0A7EA4"
  accent-blue-tint: "#DDF2F8"
  accent-purple: "#8E1B8E"
  accent-purple-tint: "#F5E1F5"
  accent-lime: "#C7F36B"
  accent-yellow: "#FFD166"
  accent-coral: "#FF786B"
  accent-sky: "#69C9F0"
  accent-orange: "#F26B1D"
  background: "#FFFFFF"
  surface: "#FFFFFF"
  surface-warm: "#FFF8E9"
  surface-variant: "#F3F4F6"
  outline-subtle: "#E5E7EB"
  outline: "#8A9099"
  divider: "#ECECEC"
  inverse-surface: "#1F1F1F"
  inverse-on-surface: "#FFFFFF"
  text-primary: "#1F1F1F"
  text-secondary: "#5F6672"
  text-disabled: "#9CA3AF"
  text-on-yellow: "#1F1F1F"
  icon-default: "#1F1F1F"
  icon-muted: "#5F6672"
  success: "#008A10"
  warning: "#8A5A00"
  warning-container: "#FFF4D6"
  warning-icon: "#F5A623"
  error: "#D32F2F"
  error-container: "#FDE3E6"
  on-error-container: "#B3261E"
  info: "#0A7EA4"
  info-container: "#DDF2F8"
  skeleton-base: "#EEF0F2"
  skeleton-highlight: "#F8F9FA"
scrim: { color: "#000000", alpha: 0.4 }
spacing: { xs: 4, sm: 8, md: 12, lg: 16, xl: 24, xxl: 32, xxxl: 48 }
radius: { xs: 4, sm: 8, md: 12, lg: 16, xl: 24, pill: 999, full: "50%" }
size:
  touch-min: 48
  icon: { sm: 16, md: 20, lg: 24, xl: 32 }
  tile-icon: { card: 56, list: 48 }
  search-height-min: 48
  button-height-min: { default: 48, cta: 56 }
  chip-height-min: 32
  app-bar-height-min: 64
  bottom-nav-height-min: 64
  nav-indicator: { width: 40, height: 3 }
  sheet-handle: { width: 32, height: 4 }
  avatar: { sm: 40, md: 48 }
elevation:   # BoxShadow warna #000000
  e1: { alpha: 0.06, blur: 8, dx: 0, dy: 2 }
  e2: { alpha: 0.08, blur: 16, dx: 0, dy: 4 }
  e3: { alpha: 0.10, blur: 24, dx: 0, dy: -4 }
type:   # [sp, weight, line-height sp]
  displayMedium: [36, 700, 40]
  headlineSmall: [24, 700, 32]
  titleLarge: [18, 600, 24]
  titleMedium: [16, 600, 22]
  titleSmall: [14, 600, 20]
  bodyLarge: [16, 400, 24]
  bodyMedium: [14, 400, 20]
  bodySmall: [12, 400, 16]
  labelLarge: [14, 600, 20]
  labelMedium: [12, 500, 16]
  labelSmall: [11, 500, 16]
motion: { fast: 100, base: 200, slow: 300, map: 500 }   # ms
```

## Lampiran B — Yang Tidak Dapat Diverifikasi dari Referensi
Font resmi dan weight asli · HEX persis · ukuran dp asli · animasi dan interaksi · dark mode · form input dan state error/disabled · layout tablet/landscape · alur pemesanan lengkap (referensi hanya menampilkan pemilihan kendaraan) · seluruh alur pembayaran, autentikasi, keselamatan, pembatalan, dan atribusi peta. Semuanya diisi rekomendasi 💡 atau 🟡 dan harus divalidasi lewat prototipe dan uji pengguna.

## Lampiran C — Log Keputusan dari v1 ke v2 (dipertahankan)

| # | Masalah di v1 | Keputusan di v2 |
|---|---|---|
| 1 | Putih di atas `#00AA13` hanya 3,11:1 | Pisah `brand` dan `primary #008A10` |
| 2 | `#008A10` diklaim "≈4,3:1" | Dihitung ulang: 4,52:1 |
| 3 | `text-tertiary` 2,54:1 untuk placeholder dan tab | `text-secondary #5F6672`; `text-disabled` hanya untuk disabled |
| 4 | Border input 1,24:1 | `outline #8A9099` (3,22:1) |
| 5 | Putih di atas `accent-red`/`accent-blue` gagal AA | Varian `error` / `accent-blue-strong` |
| 6 | Token duplikat (`accent-teal-dark`, `surface-tint-green`) | Digabung |
| 7 | Spacing 2 dp melanggar basis 4; rentang ambigu | Nilai tetap |
| 8 | Radius tile 12 vs 14–16 | Kartu/grid 56 dp = 16; list 48 dp = 12 |
| 9 | Search/chip lebih kecil dari 48 dp | Pisahkan tinggi visual dan area sentuh |
| 10 | Elevasi bercampur dp dan blur | Tabel `BoxShadow` |
| 11 | Harga "14–16 sp"; skala tidak terpetakan ke M3 | Peran `TextTheme` M3 lengkap |
| 12 | Bottom Navigation 4 vs 5 tab | Aturan 3–5 tab (disempurnakan di v3) |
| 13 | Indikator atas vs `NavigationBar` M3 | Catatan implementasi |
| 14 | UI campur Inggris–Indonesia, nama merek lain | Bahasa Indonesia, nama netral |
| 15 | Tidak ada pemetaan `ColorScheme` | `ColorScheme.primary = #008A10`, `brand` lewat `ThemeExtension` |
| 16–18 | Tidak ada konteks ojek online, state, motion, dark mode, panduan Stitch, prioritas aturan | Ditambahkan |

## Lampiran D — Daftar Perubahan v2.0 → v3.0.0 dan Masalah yang Diperbaiki

| # | Masalah di v2 | Perbaikan di v3 | Bagian |
|---|---|---|---|
| 1 | Batasan historis v3.3.0 | Superseded by CR-001; empat layanan dan Promo resmi, dengan fase rilis TBD | §0.2, §0.4, §29 |
| 2 | Tidak ada pemisahan dokumen per peran | Keluarga dokumen terpisah untuk Pelanggan, Driver, Admin, dan Manajer dengan token identitas bersama | §0.5, Lampiran E |
| 3 | Pembayaran mengasumsikan saldo/dompet ("Isi saldo", kartu saldo) | Bagian Pembayaran: Tunai 🔒, non-tunai kondisional, ringkasan biaya, status pembayaran, riwayat transaksi, tanpa gateway | §25, §13.5–13.7 |
| 4 | Fitur yang tidak ada di brief: Bagikan perjalanan, bantuan, rating, tombol Chat, tab Promo/Chat, avatar duplikat | Dihapus dari default F1 atau ditandai 🟡 | §0.7, §14–16, §24 |
| 5 | Navigasi 3 tab tetap menjadi navigasi utama; Promo kini resmi | Promo ditempatkan di Beranda dan konteks transaksi; Chat tetap mengikuti keputusan D-04 | §16, §29 |
| 6 | Penomoran duplikat/janggal (`19.4.1`) dan token berawalan angka `space-2xl`/`space-3xl` (tidak valid sebagai identifier Dart; YAML ikut) | Penomoran dirapikan; token `space-xxl`, `space-xxxl` | §6, §19.6, Lampiran A |
| 7 | Aturan "clamp 1,3× pada nav/chip" bertentangan dengan dukungan 200% dan tinggi tombol tetap | Tidak ada clamp (kecuali badge); tinggi = minimum; uji 200% pada 320 dp | §5.3, §11, §16, §19.4 |
| 8 | Back pada pelacakan "tidak boleh menutup tanpa konfirmasi" — UX buruk dan menghalangi predictive back | Back kembali ke Beranda, pesanan tetap aktif; pembatalan eksplisit; teknis predictive back (manifest, `PopScope`) | §14.2, §19.5 |
| 9 | Edge-to-edge hanya disebut singkat | Panduan inset, status bar per layar, Android 15 | §19.5 |
| 10 | `primary` dipakai sebagai teks di atas `primary-container` (4,03:1) dan `info` di atas `info-container` (4,00:1) | Dilarang; pakai `text-primary` | §4.1, §4.6, §18.1, §25.4 |
| 11 | Dialog/bottom sheet modal diberi bayangan token — bertentangan dengan cara widget M3 menggambar elevasi | Modal tanpa bayangan (scrim); `elevation-4` dihapus; surface tint dimatikan di `ColorScheme` | §9, §19.2 |
| 12 | Literal warna di komponen (`#E5E7EB`, `#1F1F1F`) melanggar aturan "tanpa literal" | Token `inverse-surface`, `inverse-on-surface`; disabled memakai `outline-subtle` | §4.3, §11.1, §21 |
| 13 | Ketentuan Flutter: nama API usang (`CardTheme`, `withOpacity`, `WillPopScope`, `textScaleFactor`), `SearchBar` default 56 dp, `FilledButton` min 40 dp | Catatan versi dan penggantian; pemetaan tema diperbarui | §19.1, §19.3 |
| 14 | Klaim tabular figures untuk Rubik tanpa verifikasi | Syarat verifikasi dan fallback | §5.1, 🟡 D-08 |
| 15 | Konflik internal: threshold teks besar "18 sp" vs "18,7 sp"; "portrait terkunci" vs "kecuali peta boleh rotate"; "ukuran teks harga" | Disatukan (18,7 sp Bold / 24 sp Regular; portrait terkunci) | §4.1, §17 |
| 16 | `space-3xl` berdeskripsi ganda ("ruang kosong" dan "tinggi area sentuh") | Hanya "ruang kosong/hero"; sentuh ada di token `size.touch-min` | §6 |
| 17 | Istilah berubah-ubah (bottom nav / Bottom Navigation; pesanan / perjalanan; kartu saldo / dompet) | Glosarium baku | §0.6 |
| 18 | Search placeholder memuat "makanan" (layanan F2) | "Mau ke mana?" untuk F1 | §12.1 |
| 19 | Prompt Stitch menyertakan wallet card dan 4 tab | Prompt Fase 1 + daftar "NOT in scope" | §27 |
| 20 | Tidak ada pengujian/QA yang rinci | Bagian Pengujian, a11y test guideline, performa | §19.9, §28 |
| 21 | Tidak ada pembedaan keputusan tetap vs rekomendasi | Label 🔒/🟡 dan register D-01–D-18 (kini D-01–D-21, lihat Lampiran F) | §0.2, §0.7 |
| 22 | Referensi silang dan YAML | Semua referensi `§` diverifikasi; YAML diurai tanpa galat | seluruhnya |

## Lampiran E — Rekomendasi Dokumen Turunan

### DESIGN_DRIVER.md (Aplikasi Driver, Flutter Android)
- **Mewarisi** dari dokumen ini: semua token, tipografi Rubik, radius, ikon, aturan kontras, struktur Flutter.
- **Mengganti/menambah:** status Online/Offline (toggle besar), layar pesanan masuk (kartu modal dengan hitung mundur dan aksi Terima/Tolak), alur menuju titik jemput → perjalanan → selesai, ringkasan pendapatan dan riwayat, dokumen/verifikasi mitra, navigasi/peta mode mengemudi.
- **Kebutuhan khusus:** target sentuh ≥ 56 dp dan tombol besar (dipakai saat berkendara/sarung tangan), kontras tinggi untuk cahaya matahari, izin lokasi latar belakang dan notifikasi layar penuh (foreground service), hemat baterai, mode gelap lebih awal, suara/haptik untuk pesanan masuk.
- **Keputusan awal:** apakah driver perlu Bottom Navigation (mis. Beranda, Pendapatan, Riwayat, Akun) dan bagaimana tombol Online/Offline dipertahankan di semua layar.
- **Terkait v3.1:** pembatalan oleh driver (alasan, dampak), tampilan informasi driver yang dilihat pelanggan, akses Bantuan/keselamatan untuk driver, dan penyedia peta yang sama dengan pelanggan 🟡 D-05.

### DESIGN_ADMIN.md (Website Admin, React)
- **Mewarisi:** token (diekspor sebagai CSS variables / theme library UI yang dipilih), warna `brand`/`primary`, font Rubik, bahasa Indonesia.
- **Berbeda dari mobile:** layout desktop (sidebar + topbar), grid 12 kolom, tabel data padat dengan sort/filter/paginasi, formulir panjang, dasbor ringkas, peta pemantauan, hover/keyboard/focus, breakpoint web, target sentuh 40 dp untuk mouse namun tetap aksesibel.
- **Cakupan fungsional:** manajemen pelanggan, driver (verifikasi), pesanan, transaksi/pembayaran, tarif, laporan, peran dan izin.
- **Keputusan awal:** pustaka komponen (MUI, shadcn/ui, dsb.) dan cara mengonsumsi token; pola aksi destruktif dan audit.
- **Terkait v3.1:** konfigurasi aturan dan biaya pembatalan 🟡 D-17, kelola nomor dukungan/darurat 🟡 D-19, penerimaan dan pemantauan laporan Bantuan/keselamatan, serta pemantauan pelacakan di peta 🟡 D-05.

### DESIGN_MANAGER.md (Website Manajer, React)
- **Mewarisi:** token identitas visual dari Lampiran A (warna, tipografi, spacing, radius, dan status), bahasa Indonesia, serta prinsip aksesibilitas.
- **Tujuan antarmuka:** membantu Manajer membaca ringkasan dan menganalisis laporan transaksi serta kinerja layanan untuk evaluasi dan pengambilan keputusan.
- **Konten yang didukung laporan analisis:** ringkasan jumlah transaksi, pendapatan driver, komisi perusahaan, aktivitas layanan, dan indikator kinerja yang datanya tersedia. Manajer menggunakan informasi tersebut sebagai bahan evaluasi dan pengembangan bisnis.
- **Pemisahan dari Admin:** Website Manajer bukan salinan Website Admin. Admin berfokus pada operasional (misalnya verifikasi driver, pemantauan transaksi, pengelolaan data layanan, dan penanganan keluhan); Manajer berfokus pada membaca/menganalisis laporan dan keputusan manajerial.
- **Batasan penting:** jangan mengasumsikan Manajer boleh mengubah data operasional, memverifikasi driver, menangani keluhan, atau mengelola akun Admin. Hak akses yang tidak dinyatakan dalam laporan harus ditandai **TBD** dan dikonfirmasi sebelum implementasi.
- **Pola visual yang disarankan:** dashboard web dengan ringkasan KPI, grafik tren, filter periode, tabel laporan, dan tampilan detail. Ini adalah rekomendasi UI, bukan daftar fitur final; setiap metrik dan aksi harus disesuaikan dengan ketersediaan data serta keputusan bisnis.
- **Keputusan yang perlu ditentukan:** metrik KPI final, periode/filter, ekspor laporan, tingkat rincian data, hak akses unduh, dan apakah Manajer hanya melihat laporan atau juga mengelola keputusan tertentu. Tandai semuanya TBD sampai dikonfirmasi.

### Urutan pembuatan yang disarankan
1. Selesaikan keputusan 🟡 D-01, D-02, D-05, D-09 pada `DESIGN_PELANGGAN.md`.
2. Ekstrak token Lampiran A menjadi paket (`design_system` Flutter dan token web).
3. Review dan validasi draft `DESIGN_DRIVER.md`, `DESIGN_ADMIN.md`, dan `DESIGN_MANAGER.md` secara terpisah; dokumen tersebut telah tersedia dan belum dianggap disetujui.
4. Pastikan Website Admin dan Website Manajer memiliki navigasi, halaman, dan hak akses berbeda.
5. Perbarui dokumen dasar ini jika dokumen turunan menemukan kebutuhan token baru, dan catat di Lampiran D.

## Lampiran F — Riwayat Perubahan v3.0.0 → v3.3.0 dan Pertanyaan untuk Dokumen Teknis

### F.1 Perubahan v3.0.0 → v3.1.0

| # | Perubahan | Bagian |
|---|---|---|
| 1 | D-14: informasi perjalanan dan entri **Bantuan** (tingkat 1) menjadi [F1]; bagikan perjalanan dan SOS dirancang sebagai [F2] | §0.4, §0.7, §13.4, §15.3, §24.5 |
| 2 | D-16: **login wajib sebelum masuk aplikasi** (Opsi A) sebagai default; layar Splash, Masuk, Verifikasi kode, Izin lokasi, sesi berakhir, Keluar | §24.6 |
| 3 | D-17: alur dan dialog pembatalan; biaya hanya ditampilkan dari data backend; status "Dibatalkan, dikenakan biaya"; baris "Biaya pembatalan" | §24.3, §24.7, §25.3 |
| 4 | D-05: `AppMapView`/`MapMarker` sebagai pembungkus, aturan atribusi/logo, state peta | §24.8 |
| 5 | Register baru: D-19 (saluran Bantuan dan nomor darurat), D-20 (isi menu Akun) | §0.7 |
| 6 | Komponen baru: `HelpSheet`, `AppMapView`, `MapMarker`, `OtpField` (F1), `ShareTripButton`, `SosButton` (F2); paket `url_launcher`, `share_plus` | §19.6–19.8 |
| 7 | Alur pemesanan diperbarui (langkah 0, Bantuan, pembatalan); aturan konsistensi 19–21 | §24.2, §20 |
| 8 | Aksesibilitas Bantuan, aturan copy keselamatan/pembatalan | §18.2, §23 |
| 9 | Prompt Stitch dan urutan generate diperbarui | §27 |
| 10 | Pengujian dan checklist ditambah | §28 |

### F.2 Perubahan v3.1.0 → v3.2.0

| # | Perubahan | Bagian |
|---|---|---|
| 1 | CTA langkah 3 menjadi dinamis ("Pesan Ojek"/"Pesan Mobil") mengikuti opsi terpilih; CTA nonaktif saat titik jemput/tujuan belum valid atau biaya belum dimuat | §24.2 |
| 2 | Layar Selesai dipicu sistem/backend; CTA diganti "Kembali ke beranda" dan "Lihat aktivitas" | §24.2 |
| 3 | Pemulihan status "Tidak ada driver": "Cari driver lagi", "Ganti layanan", "Kembali ke beranda" | §24.3 |
| 4 | Titik jemput default = lokasi saat ini dan dapat diubah; kondisi lokasi tidak tersedia; D-21 baru | §24.9, §12.3, §0.7 |
| 5 | Matriks 15 skenario wajib uji (lokasi tidak tersedia, koneksi terputus, tidak ada driver, dll.); checklist diperbarui; penomoran §28.2/§28.3 | §28 |
| 6 | Urutan pengerjaan komponen dalam 7 gelombang beserta definition of done | §19.7 |
| 7 | Prompt Stitch dan urutan generate diperbarui | §27 |


### F.3 Perubahan v3.2.0 → v3.3.0

| # | Perubahan | Bagian |
|---|---|---|
| 1 | Struktur sistem ditegaskan menjadi empat aplikasi: Pelanggan, Driver, Admin, dan Manajer | §0.4 |
| 2 | Dokumen turunan `DESIGN_MANAGER.md` ditambahkan | §0.5, Lampiran E |
| 3 | Peran Admin (operasional) dan Manajer (analisis laporan dan keputusan manajerial) dibedakan | §0.5, §0.6, Lampiran E |
| 4 | Hak akses Manajer yang belum dijelaskan tidak diasumsikan; harus ditandai TBD | Lampiran E |

### F.4 Perubahan v3.5.0 → v3.5.1

| # | Perubahan | Bagian |
|---|---|---|
| 1 | Prompt Stitch menegaskan identitas PLAYFUL URBAN MOBILITY di semua halaman, melarang penghilangan halaman/requirement, dan mempertahankan empat layanan serta Promo tanpa menyamakan scope desain dengan availability transaksi | §27.1 |
| 2 | Pemetaan `brand`, `primary`, aksen layanan, Promo, dan surface disatukan; koreksi label nilai `brand`/`primary` dan samakan token Promo di Lampiran A | §4.2, §27.1, §29.1, Lampiran A |
| 3 | Aturan prompt melarang konten bisnis rekaan dan menyatakan keputusan yang belum ditetapkan tetap TBD | §27.1 |

### F.5 Pertanyaan untuk dokumen teknis

| ID | Pertanyaan | Pemilik | Dokumen terdampak |
|---|---|---|---|
| D-14 | Saluran dukungan dan nomor darurat apa yang dipakai? Siapa yang menerima dan menindaklanjuti laporan? Kapan tingkat 2 dan 3 dibangun, dan apa dasar hukum/privasinya? | Produk, hukum/privasi, dukungan | `DESIGN_PELANGGAN.md`, `DESIGN_DRIVER.md`, `DESIGN_ADMIN.md`, `DESIGN_MANAGER.md` |
| D-16 | Policy konseptual identitas dan kanal OTP tercatat pada Owner Decision Record Revision 9; provider/integrasi dan detail implementasi apa yang masih terbuka? | Produk, backend, keamanan | DESIGN_PELANGGAN.md, spesifikasi API |
| D-17 | Kapan pembatalan gratis dan kapan berbiaya? Nominal? Penagihan pada pembayaran tunai? Pembatalan oleh driver atau "tidak ada driver"? Penanganan sengketa? | Bisnis, backend | `DESIGN_PELANGGAN.md`, `DESIGN_DRIVER.md`, `DESIGN_ADMIN.md`, `DESIGN_MANAGER.md` |
| D-05 | Penyedia peta dan layanan terkait (geocoding, rute, ETA)? Biaya/kuota? Cakupan data Indonesia? Syarat atribusi? Satu penyedia untuk semua aplikasi? | Teknis/backend, biaya | Semua dokumen, spesifikasi pelacakan |
| D-19 | Apa saluran dukungan dan nomor darurat yang dikonfigurasi? | Produk, dukungan | `DESIGN_PELANGGAN.md`, `DESIGN_ADMIN.md`, `DESIGN_MANAGER.md` |
| D-21 | Bolehkah titik jemput/tujuan diubah setelah pesanan dibuat? Adakah batas area layanan? Berapa batas waktu pencarian driver dan jumlah percobaan ulang? Apakah pembuatan pesanan idempoten? | Produk, backend | `DESIGN_PELANGGAN.md`, spesifikasi API |

## 29. CR-001 ? Layanan Makanan, Kirim, dan Promo

### 29.1 Identitas visual global

Identitas utama **PLAYFUL URBAN MOBILITY** memakai **Playful & Expressive** di seluruh layar: autentikasi, Beranda, pemesanan Ojek/Mobil, katalog dan pesanan Makanan, formulir/pelacakan Kirim, Promo, Aktivitas, Akun, Bantuan, dan Legal. **3D Soft Playful** menjadi elemen ilustrasi pendukung, **Contemporary Indonesian** menjadi sentuhan lokal yang halus, dan **Neo-Brutalism** hanya aksen terbatas. Tidak ada layar yang memakai gaya ekspresif hanya pada Beranda.

| Token | Nilai | Penggunaan kanonis |
|---|---|---|
| `brand` | `#00AA13` | Identitas hijau, app bar, grafis/ikon besar; bukan teks kecil |
| `primary` / `primary-pressed` | `#008A10` / `#007D0E` | Aksi bertulisan, link, fokus; putih memenuhi AA |
| `primary-container` | `#E3F7E5` | Surface pilihan dan tile layanan |
| `accent-lime` | `#C7F36B` | Highlight pendukung; bukan teks kecil tanpa pasangan kontras teruji |
| `accent-yellow` | `#FFD166` | Promo; gunakan `text-on-yellow` `#1F1F1F` |
| `accent-coral` | `#FF786B` | Makanan dan ilustrasi; bukan satu-satunya penanda status |
| `accent-sky` | `#69C9F0` | Kirim, peta dan ilustrasi; bukan teks kecil |
| `surface-warm` | `#FFF8E9` | Surface sekunder hangat |
| `background` / `surface` | `#FFFFFF` | Latar dan surface utama |
| `text-primary` | `#1F1F1F` | Teks utama dan teks pada bidang terang |

Rubik tetap font utama. Ilustrasi Ojek, Mobil, Makanan, dan Kirim memakai keluarga visual konsisten. Warna status selalu disertai label/ikon; teks kecil tidak memakai putih pada latar yang belum memenuhi WCAG AA. Target sentuh minimum, safe area, text scaling, keyboard, dan aturan aksesibilitas §18 serta responsive rules §7.1 dan §17 tetap berlaku.

### 29.2 Beranda dan navigasi

Beranda menampilkan empat layanan resmi Ojek, Mobil, Makanan, dan Kirim. Susunan adaptif; tiap entri memakai ilustrasi konsisten, label, dan status ketersediaan backend. Promo dapat ditemukan di Beranda dan tahap pemesanan yang relevan. Jangan tampilkan Belanja, Pulsa, atau Tiket tanpa keputusan baru. Bottom Navigation Beranda/Aktivitas/Akun dipertahankan sesuai D-02.

### 29.3 Alur Makanan

Pelanggan membuka Makanan, melihat merchant tersedia, membuka menu, memilih item/jumlah, meninjau alamat antar, biaya/Promo backend, lalu mengonfirmasi. Merchant/menu, penerimaan/penolakan merchant, waktu persiapan, biaya, pembayaran, matching Driver, pembatalan/refund dan fase rilis TBD. Gunakan empty/loading/error state dan label ?Belum tersedia?; jangan membuat merchant, item, harga, waktu, atau status palsu.

Komponen: MerchantTile, MenuItemRow, QuantityControl, CartSummary, DeliveryAddressField, PromoSelector, PriceSummary, OrderStatusTimeline. Harga memakai nilai backend. Setelah pesanan dibuat, UI mengikuti snapshot server.

### 29.4 Alur Kirim

Pelanggan mengisi titik jemput/tujuan dan detail barang yang disahkan, meninjau estimasi backend, lalu mengonfirmasi. Driver/kendaraan hanya ditampilkan setelah assignment tersedia. Jenis kendaraan, batas barang, kontak, biaya, penanganan, pembatalan/refund, matching dan fase rilis TBD. Jangan menetapkan kategori/dimensi/berat sebelum aturan disetujui.

Komponen: PickupDropoffFields, PackageDetailsForm, RouteMap, QuoteSummary, PromoSelector, DeliveryStatusTimeline, DriverAssignmentCard. Lokasi stale/offline tidak boleh disebut tracking live.

### 29.5 Promo

Pelanggan melihat Promo yang dipublikasikan beserta periode dan ketentuan backend. Pada ringkasan pesanan, Promo hanya diterapkan bila backend memvalidasi layanan/transaksi. Diskon dan total bayar bersumber dari backend. Eligibility, stacking, kuota, batas, periode spesifik, reservasi, expiry, refund/reversal dan fase rilis TBD.

State: tersedia, tidak memenuhi ketentuan, kedaluwarsa, kuota tidak tersedia (hanya jika backend menyatakan), sedang divalidasi, gagal jaringan, tanpa Promo. Jangan menyimpulkan alasan atau nominal sendiri.

### 29.6 Katalog halaman dan state

- Makanan: daftar merchant, menu, keranjang, alamat antar, konfirmasi, status order, detail/riwayat.
- Kirim: titik jemput/tujuan, detail barang, konfirmasi, pencarian Driver, status antar, selesai, detail/riwayat.
- Promo: daftar dan detail ketentuan, pemilihan/validasi saat checkout, ringkasan diskon, redemption.
- Seluruh halaman memiliki loading, empty, error, offline, disabled dan success state relevan; fase dan ketersediaan mengikuti backend.

### 29.7 Kriteria release

Empat layanan dan Promo masuk ruang lingkup resmi, tetapi fase aktivasi tidak diasumsikan. UI tidak boleh mempresentasikan transaksi siap digunakan jika API, harga, operasi, permission, kebijakan atau integrasi belum disetujui.

