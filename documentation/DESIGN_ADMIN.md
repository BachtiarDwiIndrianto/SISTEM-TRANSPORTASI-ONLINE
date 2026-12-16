# Pedoman Desain Admin OJEK ONLINE

**Status:** Selaras dengan Design Freeze Final dan source Admin saat ini  
**Design Freeze:** Urban Prestige — Burnished Amber, 9 Desember 2026  
**Cakupan:** `FrontEnd/Admin`, 17 screen produksi  
**Mode:** DEMO only

Dokumen ini menjelaskan arah visual dan pola implementasi yang dapat dibuktikan dari Design Freeze dan source saat ini. Matriks screen resmi adalah [`FEATURE_TO_SCREEN_MATRIX_FINAL.md`](FEATURE_TO_SCREEN_MATRIX_FINAL.md), dan token aktual berada di `FrontEnd/Admin/src/styles/tokens.css`. Dokumen ini tidak mengesahkan API, permission, autentikasi, workflow operasional, atau keputusan bisnis.

## 1. Sumber dan urutan acuan

1. [`DESIGN_FREEZE_FINAL.md`](DESIGN_FREEZE_FINAL.md), 9 Desember 2026, menetapkan Urban Prestige — Burnished Amber dan jumlah 17 screen Admin.
2. [`FEATURE_TO_SCREEN_MATRIX_FINAL.md`](FEATURE_TO_SCREEN_MATRIX_FINAL.md) menetapkan nama dan urutan screen. Route implementasi yang telah ada tercatat di `FrontEnd/Admin/src/routes/adminRoutes.js`; path-nya tidak didefinisikan sebagai pengganti Matrix.
3. Implementasi visual aktual: `FrontEnd/Admin/src/styles/tokens.css`, `FrontEnd/Admin/src/styles/base.css`, `FrontEnd/Admin/src/components/WebShell.jsx`, halaman dan komponen di `FrontEnd/Admin/src/`.
4. Laporan Phase 5A–5G merekam keputusan implementasi dan batas DEMO. Jika spesifikasi lama berbeda dengan Design Freeze atau source terkini, spesifikasi lama berstatus historis/obsolete, bukan perilaku aktif.

Design Freeze mencatat proyek Stitch `projects/14270190164669929008`. ID Stitch per-screen yang tidak tercantum secara eksplisit di Matrix/source tidak disimpulkan di sini. Dashboard tidak memiliki ID Stitch literal pada baris Matrix; alias `ADM-01` adalah alias urutan Matrix.

## 2. Arah visual

- **Identitas:** Urban Prestige — Burnished Amber.
- **Deep Navy:** anchor shell dan hierarki utama. Token source `--color-primary: #162b4d`.
- **Warm Amber:** aksen, penekanan terpilih, dan state demo/peringatan. Token source: `--color-accent: #b45309`, `--color-accent-bright: #d97706`, `--color-accent-tint: #fef3c7`, `--color-accent-on-tint: #78350f`.
- **Warm Off-White:** latar kanvas `--color-background: #faf8f5`; surface putih `#ffffff`; well hangat `#f3f0ea`.
- **Charcoal:** teks utama `--color-text-primary: #1e242b`; teks sekunder `#4e5661`.
- Border dan outline mengikuti token source `#e5e1d8` dan `#7a828e`. Status memakai token semantic success/info/warning/error pada source.
- **Tipografi:** `--font-display` memakai Outfit dengan fallback system; `--font-sans` memakai Plus Jakarta Sans dengan fallback system; `--font-mono` memakai JetBrains Mono dengan fallback monospace. Angka tabular memakai font mono melalui `.tabular-nums`. Token tidak memuat file font eksternal; pemakaian font bergantung pada ketersediaan lokal dan fallback.
- **Dials Design Read:** ENERGY 1 / RHYTHM 2 / MOTION 1, sesuai baseline Phase 5B–5F: tenang untuk pekerjaan operasional, variasi struktur mengikuti tugas, transisi pendek/fungsional. Reduced motion tersedia di CSS.

Warna tersebut diambil dari token aplikasi, bukan pembacaan baru dari kanvas Stitch. Rasio kontras per pasangan belum diverifikasi ulang pada Phase 5G-1.

## 3. Shell, navigasi, dan halaman

- Semua screen selain Login memakai shell Admin: sidebar berkelompok, topbar, navigasi sekunder Notifikasi/Profil, breadcrumb, dan area `main`.
- Login berada di luar shell dan memiliki layout tersendiri.
- Shell aktual mempunyai sidebar ciut pada desktop dan drawer pada lebar sampai 1023 px. Drawer memiliki tombol Menu/Tutup, Escape, pemulihan fokus, dan pengelolaan Tab di source. `RouteFocusManager` memfokuskan heading setelah perubahan route.
- Breadcrumb menampilkan link Admin ke dashboard dan nama singkat screen aktif. Link sidebar detail memakai `samplePath` DEMO agar target parameter dapat dibuka.
- Halaman memakai heading utama, label DEMO yang sesuai, serta state gate/read-only. Fixture bukan metrik operasional aktual.
- CSS mempunyai media query 1023 px, 760 px, 640 px, dan 359 px. Ini mendeskripsikan aturan yang ada, bukan klaim kelulusan visual pada semua ukuran. Verifikasi browser tiap viewport tetap diperlukan.

## 4. Pola komponen aktual

| Area | Pola yang digunakan/source |
|---|---|
| Dashboard | Ringkasan hitungan fixture lokal dan tautan screen terkait; angka bukan KPI bisnis. Tidak ada chart. |
| Daftar/tabel | `DataTable`, toolbar pencarian/filter, reset, no-results, dan scroll tabel internal. Filter bersifat lokal. |
| Form | Label terhubung ke kontrol native. Login hanya demonstrasi; filter/select bukan form mutasi. |
| Modal | `ModalDialog` berlabel, fokus awal ke tombol tutup, Escape, trap Tab, dan pemulihan fokus ke pemicu di source. |
| Status | `StatusBadge` dan state view memakai semantic tone dan label DEMO/gate. |
| Responsive | Drawer shell pada breakpoint source; tabel dapat menggulir di wrapper; detail/filter memiliki aturan stack. Render aktual belum dinyatakan lulus. |
| Aksesibilitas | HTML native, landmark, heading, label/aria label, role status/dialog, focus-visible, Escape, dan reduced motion tersedia di source. Audit assistive technology belum dilakukan. |

Warna, spacing, radius, lebar sidebar, dan tinggi topbar memakai token yang ada. Jangan menambahkan nilai desain baru tanpa sumber yang disetujui.

## 5. Inventaris screen resmi dan route implementasi

Nama mengikuti Matrix; route adalah path implementasi yang tercatat di registry saat dokumen diselaraskan. Dokumen ini tidak mengubah route.

| # | Alias Matrix | Nama screen Matrix | ID Stitch tercatat | Route implementasi |
|---:|---|---|---|---|
| 1 | ADM-01 | Dashboard Operasional Admin — OJEK ONLINE | Belum terverifikasi | `/dashboard` |
| 2 | ADM-02 | Login Admin | ADM-001 | `/login` |
| 3 | ADM-03 | Daftar Pelanggan | ADM-003 | `/customers` |
| 4 | ADM-04 | Detail & Status Pelanggan | ADM-004 | `/customers/:userId` |
| 5 | ADM-05 | Antrean Verifikasi & Driver | ADM-005 | `/drivers` |
| 6 | ADM-06 | Verifikasi Dokumen & Kendaraan | ADM-006 | `/drivers/:driverId` |
| 7 | ADM-07 | Daftar Pemesanan & Perjalanan | ADM-007 | `/orders` |
| 8 | ADM-08 | Detail Pemesanan & Pelacakan | ADM-008 | `/orders/:orderId` |
| 9 | ADM-09 | Laporan Operasional Admin | ADM-009 | `/reports` |
| 10 | ADM-10 | Daftar Pembayaran Tunai | ADM-010 | `/payments` |
| 11 | ADM-11 | Layanan & Tarif (Gated) | ADM-011 | `/services-pricing` |
| 12 | ADM-12 | Antrean Keluhan (TD-21) | ADM-012 | `/complaints` |
| 13 | ADM-13 | Notifikasi Admin | ADM-013 | `/notifications` |
| 14 | ADM-14 | Profil & Sesi Admin | ADM-014 | `/profile` |
| 15 | ADM-15 | Manajemen Merchant | ADM-015 | `/merchants` |
| 16 | ADM-16 | Manajemen Menu Makanan | ADM-016 | `/menus` |
| 17 | ADM-17 | Pengelolaan Promo | ADM-017 | `/promotions` |

Alias `ADM-01`…`ADM-17` menandai baris Matrix. ID Stitch literal mengikuti nama yang tercetak di Matrix; keduanya bukan format ID yang sama. ID literal Dashboard tidak tersedia di Matrix/source.

## 6. Batas DEMO dan gate

- Aplikasi memakai fixture sintetis lokal. Login, autentikasi, sesi, RBAC, dan enforcement permission belum tersedia.
- Monitoring dan screen gated bersifat read-only. Filter, preferensi, status baca notifikasi, modal, dan simulasi offline adalah interaksi lokal.
- Tarif, formula, dan komisi tetap `BELUM DITETAPKAN`. Aturan Promo, workflow keluhan, lifecycle/harga/aktivasi Merchant/Menu, permission granular, dan kebijakan finansial tetap tunduk pada gate proyek.
- Dokumen ini tidak mengaktifkan API/backend/database, dokumen privat, GPS, pembayaran, atau layanan eksternal. Keberadaan screen/route tidak memberi hak operasi.

## 7. Referensi desain lama yang obsolete

> **Historis/obsolete — bukan spesifikasi visual Admin saat ini:** materi sebelum Design Freeze yang menyebut hijau `#00AA13`/`#008A10`, canvas dingin `#F8F9FA`, keluarga `--color-brand`/`--color-primary-pressed`/`--color-surface-variant`, serta Rubik sebagai tipografi utama. Rincian tersebut berasal dari draft 6 Desember 2026 dan tidak cocok dengan token Admin. Jangan gunakan atau memulihkan palet/typography itu.

Bagian lama yang mengasumsikan endpoint `/api/v1/admin/*`, data real-time, file privat, login/session/RBAC aktif, approval, mutasi, KPI, audit persistence, serta perilaku API/database juga **historis/obsolete sebagai deskripsi implementasi saat ini**. Keputusan bisnis dan teknis tetap mengikuti dokumen requirement/gate terbaru; catatan ini tidak membuka gate.

## 8. Riwayat sinkronisasi

- 6 Desember 2026: draft 0.2 CR-001 memuat proposal dan asumsi teknis yang belum final.
- 9 Desember 2026: Design Freeze Final menetapkan 17 screen dan Urban Prestige — Burnished Amber.
- 12 Desember 2026: pedoman diselaraskan dengan Design Freeze, Matrix, token, dan shell source. Referensi lama ditandai historis/obsolete; nama, route, keputusan teknis, dan gate tidak diubah.
