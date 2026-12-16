# OJEK ONLINE — Admin Phase 5G-2 Manual Browser QA Report

**Tanggal:** 12 Desember 2026  
**Target:** `FrontEnd/Admin`  
**Mode:** DEMO only  
**Browser:** Chrome 158.0.8127.108, mode UI normal (bukan headless), sesi QA sementara  
**Preview:** `http://127.0.0.1:4173/`  
**Status:** QA route dan viewport lulus; beberapa interaksi khusus dan pemeriksaan assistive technology belum diuji.

## 1. Ringkasan

Preview di `127.0.0.1:4173` merespons HTTP 200. Chrome normal berhasil berjalan walaupun uji headless terdahulu gagal. Pemeriksaan runtime dilakukan pada seluruh 17 route di lima ukuran viewport, 85 kombinasi. Semua route merender heading yang diharapkan, satu `main`, satu `h1`, label DEMO, dan shell/breadcrumb sesuai ketentuan. Tidak ditemukan overflow horizontal tingkat halaman atau kontrol interaktif tanpa nama yang terdeteksi.

Interaksi yang diuji mencakup drawer dan navigasi, keyboard Tab/Shift+Tab/Escape, pemulihan fokus, dialog informasi dan detail fixture, pencarian/reset pada sembilan daftar, filter notifikasi, toggle preferensi, serta submit Login demonstrasi. Pemeriksaan browser mencatat 264 request halaman; semuanya ke origin preview lokal, dengan 0 request eksternal. Tidak ada error Console atau exception runtime yang tertangkap.

Pengujian menggunakan Chrome UI normal yang dikendalikan lewat Chrome DevTools Protocol untuk route, viewport, event keyboard, dan pengumpulan bukti. Screenshot dashboard setiap viewport ditinjau. Pengujian ini bukan audit assistive technology formal; beberapa fungsi per-route yang tidak disebut sebagai diuji tetap berstatus belum diuji.

## 2. Hasil per 17 route

Status **LULUS** pada kolom route berarti direct-load runtime, heading, satu `main`/`h1`, label DEMO, ekspektasi shell, tidak ada kontrol tanpa nama yang terdeteksi, serta metrik scroll halaman lulus pada kelima viewport. Status interaksi hanya mencakup tindakan yang disebut eksplisit pada kolom terakhir.

| # | Route / screen | Hasil route | Interaksi browser yang dijalankan | Status interaksi |
|---:|---|---|---|---|
| 1 | `/dashboard` — Dashboard Operasional Admin | **LULUS** | Render desktop/mobile discreenshot; tautan lokal terinventarisasi. Klik semua tautan ringkasan belum dilakukan. | **BELUM DIUJI** sebagian |
| 2 | `/login` — Login Admin | **LULUS** | Login berada di luar shell; label email/kata sandi terlihat; submit demonstrasi mengosongkan input, tetap di `/login`, dan mengumumkan autentikasi belum tersedia. | **LULUS** |
| 3 | `/customers` — Daftar Pelanggan | **LULUS** | Pencarian `DEMO-CUSTOMER-002` menyaring 3 menjadi 1; Reset mengembalikan 3. | **LULUS** |
| 4 | `/customers/DEMO-CUSTOMER-001` — Detail & Status Pelanggan | **LULUS** | Direct-load menampilkan heading dan ID fixture yang sesuai. | **LULUS** |
| 5 | `/drivers` — Antrean Verifikasi & Driver | **LULUS** | Pencarian `DEMO-DRIVER-003` menyaring 3 menjadi 1; Reset mengembalikan 3. | **LULUS** |
| 6 | `/drivers/DEMO-DRIVER-001` — Verifikasi Dokumen & Kendaraan | **LULUS** | Direct-load menampilkan heading dan ID fixture yang sesuai; tidak ada operasi verifikasi dijalankan. | **LULUS** |
| 7 | `/orders` — Daftar Pemesanan & Perjalanan | **LULUS** | Pencarian `DEMO-ORDER-002` menyaring 3 menjadi 1; Reset mengembalikan 3. | **LULUS** |
| 8 | `/orders/DEMO-ORDER-001` — Detail Pemesanan & Pelacakan | **LULUS** | Direct-load menampilkan heading dan ID fixture yang sesuai; tidak ada GPS aktual. | **LULUS** |
| 9 | `/reports` — Laporan Operasional Admin | **LULUS** | Heading, shell, fixture, dan metrik viewport diperiksa. | **LULUS** untuk pemeriksaan route; aksi lain **BELUM DIUJI** |
| 10 | `/payments` — Daftar Pembayaran Tunai | **LULUS** | Pencarian `DEMO-ORDER-002` menyaring 3 menjadi 1; Reset mengembalikan 3. | **LULUS** |
| 11 | `/services-pricing` — Layanan & Tarif | **LULUS** | Pencarian `Mobil` menyaring 4 menjadi 1; Reset mengembalikan 4. Dialog “Batas DEMO dan gate” terbuka, Escape menutup dan fokus kembali. | **LULUS** |
| 12 | `/complaints` — Antrean Keluhan | **LULUS** | Pencarian `DEMO-COMPLAINT-001` menyaring 3 menjadi 1; Reset mengembalikan 3. | **LULUS** |
| 13 | `/notifications` — Notifikasi Admin | **LULUS** | Filter kategori Sistem dan tandai dibaca mengubah item menjadi “Sudah dibaca” pada state lokal. | **LULUS** |
| 14 | `/profile` — Profil & Sesi Admin | **LULUS** | Toggle kepadatan mengubah preferensi halaman dan pesan state DEMO. | **LULUS** |
| 15 | `/merchants` — Manajemen Merchant | **LULUS** | Pencarian `DEMO-MERCHANT-001` menyaring 2 menjadi 1; Reset memulihkan 2. Dialog detail fixture terbuka; Escape menutup dan fokus kembali ke pemicu. | **LULUS** |
| 16 | `/menus` — Manajemen Menu Makanan | **LULUS** | Pencarian `DEMO-MENU-001` menyaring 3 menjadi 1; Reset memulihkan 3. | **LULUS** |
| 17 | `/promotions` — Pengelolaan Promo | **LULUS** | Pencarian `DEMO-PROMO-001` menyaring 2 menjadi 1; Reset memulihkan 2. | **LULUS** |

Route tambahan `/not-a-real-route` menampilkan heading “Halaman tidak ditemukan” pada satu `main`; **LULUS** untuk fallback 404 lokal.

## 3. Hasil lima viewport

Setiap viewport memuat seluruh 17 route (total 85 pengukuran). Kriteria terukur: route/heading sesuai, satu `main`, satu `h1`, shell dan breadcrumb sesuai (kecuali Login), DEMO hadir, tidak ada kontrol tanpa nama terdeteksi, dan `document.documentElement.scrollWidth` tidak melebihi `clientWidth`.

| Viewport | Route diperiksa | Overflow halaman | Heading gagal | Hasil |
|---|---:|---:|---:|---|
| 1280×800 | 17 | 0 | 0 | **LULUS** |
| 1024×768 | 17 | 0 | 0 | **LULUS** |
| 768×1024 | 17 | 0 | 0 | **LULUS** |
| 390×844 | 17 | 0 | 0 | **LULUS** |
| 320×640 | 17 | 0 | 0 | **LULUS** |

Metrik DOM diperiksa untuk semua route. Screenshot visual disimpan untuk dashboard pada setiap ukuran; tidak ada screenshot tiap 17 screen. Pemeriksaan clipping/komposisi visual selain dashboard belum dilakukan untuk semua route.

## 4. Keyboard dan aksesibilitas dasar

- **Drawer:** pada 390×844, tombol Menu membuka aside dengan role dialog; fokus awal berada pada tombol Tutup. Tab/Shift+Tab mengurung fokus pada batas link drawer; Escape menutup dan mengembalikan fokus ke tombol Menu. Memilih “Daftar Pelanggan” menavigasi ke `/customers`, menutup drawer, dan memfokuskan heading.
- **Focus indicator:** setelah navigasi keyboard, computed outline aktif terukur `2.4px` pada kontrol fokus. Source menetapkan focus-visible; pengukuran dilakukan di Chrome pada sesi ini.
- **Modal informasi:** tombol gate Layanan & Tarif membuka dialog; fokus masuk ke Tutup; Escape menutup dan fokus kembali ke tombol pembuka. Tab dan Shift+Tab tetap pada satu kontrol modal.
- **Modal detail Merchant:** dialog detail terbuka; Escape menutup dan fokus kembali ke “Lihat detail DEMO”.
- **Form/semantik:** seluruh 85 pemeriksaan mendeteksi satu main/heading dan nol kontrol tanpa nama dari button, link, input, select, textarea yang dirender. Label login terhubung dan terbaca.
- **Batas:** tidak ada pengujian screen reader, zoom 200/400%, audit kontras formal, atau sertifikasi WCAG. **BELUM DIUJI**.

## 5. Console dan Network

Pemeriksaan memakai event `Log.entryAdded`, `Runtime.exceptionThrown`, dan `Network.requestWillBeSent` pada target halaman Chrome yang memuat origin preview.

| Pemeriksaan | Hasil |
|---|---|
| Console error yang tertangkap | 0 — **LULUS** |
| Runtime exception yang tertangkap | 0 — **LULUS** |
| Network request halaman | 264 request selama 85 pemuatan route, semuanya ke `http://127.0.0.1:4173` — **LULUS** |
| Request eksternal dari target halaman | 0 — **LULUS** |
| Initiator contoh | Dokumen route: `other`; bundle JavaScript dan stylesheet: `parser`. Initiator seluruh request yang diamati merupakan navigasi halaman atau asset lokal. |

Request yang diamati mencakup dokumen route dan asset lokal JS/CSS (favicon bila diminta browser). Tidak ada API, backend, database, payment gateway, GPS, font CDN, atau layanan eksternal yang diminta oleh halaman pada sesi ini. Console warning non-error tidak dikumpulkan sebagai kategori terpisah; status warning **BELUM DIUJI**.

## 6. DEMO, autentikasi, dan mutasi

- ID yang diuji menggunakan awalan `DEMO-`; detail parameter menunjukkan fixture yang sesuai. Tidak ada data pribadi/nyata yang dimasukkan.
- Login hanya menerima placeholder demonstrasi, mengosongkan isian, tidak berpindah route, dan menyatakan autentikasi belum tersedia. **LULUS** untuk batas DEMO yang diuji; autentikasi nyata tidak ada.
- Pencarian, reset, status notifikasi, preferensi, modal, drawer, dan simulasi UI berlangsung pada state halaman lokal. Tidak ada request mutasi jaringan.
- Tidak ada keputusan verifikasi, perubahan tarif, pembayaran, penyelesaian keluhan, publikasi Merchant/Menu/Promo, atau tindakan data bisnis sungguhan yang dijalankan.
- Pemeriksaan ini tidak membuktikan RBAC/autentikasi tersedia; keduanya tetap belum diimplementasikan.

## 7. Screenshot dan bukti runtime

Screenshot diambil dari Chrome UI normal via `Page.captureScreenshot` pada route dashboard, satu per viewport, lalu ditinjau visual. Contoh: 320×640 menunjukkan topbar yang membungkus kontrol ke baris tambahan dan konten tetap tersusun; 1280×800 menunjukkan shell/sidebar penuh. Berkas asli:

- [Dashboard 1280×800](evidence/admin-phase-5g2/dashboard-1280x800.png)
- [Dashboard 1024×768](evidence/admin-phase-5g2/dashboard-1024x768.png)
- [Dashboard 768×1024](evidence/admin-phase-5g2/dashboard-768x1024.png)
- [Dashboard 390×844](evidence/admin-phase-5g2/dashboard-390x844.png)
- [Dashboard 320×640](evidence/admin-phase-5g2/dashboard-320x640.png)

Bukti tambahan berupa hasil DOM/viewport dan event browser dalam sesi QA: 85/85 pemeriksaan route-viewport tanpa kegagalan; nol heading mismatch, nol overflow, nol kontrol tanpa nama yang terdeteksi; Console error/exception nol; Network external nol. Hasil ini dicatat di laporan ini, bukan disimpan sebagai log mentah.

## 8. Temuan, perbaikan, dan pengujian ulang

- Kegagalan headless dari Phase 5G-1 tidak menghalangi QA browser normal. Chrome UI normal berjalan dan diuji; tidak ada perubahan aplikasi yang diperlukan.
- Tidak ditemukan kegagalan pada pemeriksaan route/heading/shell/DEMO/overflow yang diuji, drawer, fokus, modal, pencarian/reset, filter notifikasi, atau preferensi lokal.
- Tidak ada perbaikan source dilakukan, sehingga tidak ada klaim pengujian ulang setelah perbaikan.
- Screenshot menunjukkan dashboard responsif pada lima ukuran. Tampilan semua halaman selain dashboard belum ditinjau melalui screenshot masing-masing; metrik DOM/overflow tetap telah dicatat untuk seluruh route.

## 9. Daftar item yang masih belum diuji

1. Klik seluruh tautan ringkasan/dashboard dan semua item sidebar desktop satu per satu; drawer link ke pelanggan saja yang diklik.
2. Semua kombinasi opsi filter select pada setiap daftar dan seluruh state no-results/empty/error.
3. Dialog/detail modal pada setiap screen yang memilikinya; diuji pada Layanan & Tarif dan Merchant.
4. Aksi/operasi baca lain pada Laporan dan seluruh konten tabel selain pemeriksaan render serta overflow.
5. Visual screenshot terperinci untuk 16 screen selain dashboard pada tiap viewport; pengukuran route/viewport sudah dijalankan.
6. Console warning non-error, screen reader, zoom 200/400%, audit kontras formal, serta browser selain Chrome normal.
7. Validasi visual penuh ukuran internal tabel/scroll container; hanya overflow tingkat halaman dan screenshot dashboard ditinjau.

Semua item pada daftar ini berstatus **BELUM DIUJI**.

## 10. Rekomendasi status penutupan Phase 5

QA runtime utama untuk 17 route dan lima viewport berstatus **LULUS** berdasarkan kriteria yang dicatat pada §2–§5. Console error/exception dan request eksternal target halaman berjumlah nol. Interaksi yang diuji tetap lokal dan berlabel DEMO.

Phase 5 dapat diajukan untuk penutupan setelah reviewer menerima cakupan dan item yang masih **BELUM DIUJI** pada §9. Jangan menyatakan seluruh QA a11y/visual mendalam selesai; tidak ada kegagalan yang ditemukan pada pemeriksaan yang dijalankan. Phase 6 tidak dimulai.
