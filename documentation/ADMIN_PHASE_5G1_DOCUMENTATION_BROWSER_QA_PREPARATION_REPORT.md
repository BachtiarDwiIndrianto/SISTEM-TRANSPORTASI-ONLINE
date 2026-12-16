# Admin Phase 5G-1 — Documentation Alignment & Browser QA Preparation

**Tanggal:** 12 Desember 2026  
**Target:** `FrontEnd/Admin` dan `documentation/`  
**Mode:** DEMO only  
**Status:** Persiapan selesai; QA browser final belum dijalankan.

## 1. Ringkasan pekerjaan

`DESIGN_ADMIN.md` telah diselaraskan dengan Design Freeze, Matrix, dan token/shell source Admin. Referensi hijau, Rubik, dan asumsi endpoint/operasi lama ditandai historis/obsolete. Inventaris memuat semua 17 nama screen dan route implementasi tanpa mengubah registry.

Chrome dan Edge tersedia, tetapi keduanya gagal headless dengan kegagalan GPU. Versi, lokasi, konfigurasi, dan log dicatat di §5. Prosedur membuka preview lokal pada browser normal serta checklist QA disediakan. Tidak ada browser, dependency, atau integrasi baru yang dipasang.

## 2. File dokumentasi yang diselaraskan

- [`DESIGN_ADMIN.md`](DESIGN_ADMIN.md): ditulis ulang sebagai panduan aktif yang bersumber dari Design Freeze dan token/source. Mencakup palette, tipografi, shell, komponen, responsivitas yang terimplementasi, batas DEMO, dan 17 route.
- `DESIGN_FREEZE_FINAL.md`: diverifikasi sebagai sumber arah desain dan baseline 17 screen Admin (9 Desember 2026).
- `FEATURE_TO_SCREEN_MATRIX_FINAL.md`: diverifikasi sebagai sumber nama/urutan resmi screen.
- Laporan `ADMIN_PHASE_5A` sampai `ADMIN_PHASE_5G`: digunakan sebagai catatan baseline dan batas implementasi. Laporan Phase 5G menyatakan lint/build lulus namun browser dan viewport belum diverifikasi.

## 3. Perubahan referensi desain lama

Pedoman lama berisi spesifikasi aktif yang bertentangan dengan source/freeze: hijau `#00AA13`/`#008A10`, canvas dingin `#F8F9FA`, Rubik, serta istilah token `--color-brand`, `--color-primary-pressed`, dan `--color-surface-variant`. Bagian lama juga menyatakan endpoint/API, login, RBAC, data real-time, KPI, dan aksi operasional seolah implementasi aktif.

Isi tersebut tidak lagi menjadi panduan aktif. `DESIGN_ADMIN.md` menandainya **historis/obsolete**, menjelaskan konflik, dan menegaskan catatan historis tidak membuka gate. Tidak ada perubahan pada keputusan produk, route, source aplikasi, atau fixture.

## 4. Sumber token dan Design Freeze

- [`DESIGN_FREEZE_FINAL.md`](DESIGN_FREEZE_FINAL.md): Urban Prestige — Burnished Amber; Admin 17 screen; proyek Stitch tercatat `projects/14270190164669929008`.
- `FrontEnd/Admin/src/styles/tokens.css`: Deep Navy `#162b4d`; amber `#b45309`, `#d97706`, tint `#fef3c7`; warm off-white `#faf8f5`; surface `#ffffff`; well `#f3f0ea`; charcoal `#1e242b` dan teks sekunder `#4e5661`; border `#e5e1d8`; outline `#7a828e`.
- Tipografi token: Outfit untuk display, Plus Jakarta Sans untuk sans, JetBrains Mono untuk angka/tabular, dengan fallback system. Token tidak memuat file font eksternal. Ketersediaan font aktual belum diukur.
- `FrontEnd/Admin/src/styles/base.css` dan `src/components/WebShell.jsx`: shell, breakpoint, drawer, scroll tabel, focus-visible, reduced motion.
- ID Stitch literal Dashboard tidak tersedia pada baris Matrix/source dan ditandai belum terverifikasi. Tidak ada ID/token baru yang disimpulkan. Rasio kontras belum diukur ulang.

## 5. Hasil investigasi Chrome/Edge

| Browser | Path executable | Versi (12 Des 2026) | Hasil |
|---|---|---|---|
| Chrome | `C:\Program Files\Google\Chrome\Application\chrome.exe` | 158.0.8127.108 | Terpasang; `--version` berhasil. Headless gagal sebelum render; proses utama exit `-2147483645`. |
| Edge | `C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe` | 158.0.4370.61 | Terpasang; `--version` berhasil. Headless gagal sebelum render; proses utama exit `-2147483645`. |

Uji minimal memakai dokumen `data:` lokal tanpa membuka situs eksternal. Konfigurasi mencoba `--headless=new --disable-gpu --disable-features=Vulkan --no-first-run --no-default-browser-check --enable-logging=stderr --log-level=0 --dump-dom`. Uji CDP sebelumnya juga dicoba; endpoint Chrome DevTools tidak siap. Tidak digunakan `--no-sandbox`, tidak dimatikan antivirus/Firewall, dan tidak diubah kebijakan Windows.

Bukti log yang relevan:

- Kedua proses browser utama berakhir dengan `-2147483645` (hex `0x80000003`) pada uji ulang dengan profile sementara terpisah. Log kedua browser berulang kali melaporkan **proses GPU anak** `exit_code=-1073741790`, diikuti fatal `GPU process isn't usable`. Kode GPU bukan exit code proses browser utama.
- `-1073741790` bersesuaian dengan `0xC0000022` (`STATUS_ACCESS_DENIED`). Ini mengarah pada akses proses yang ditolak di environment Windows, bukan membuktikan akar penyebab tunggal.
- Log mencatat akses ditolak pada Windows Update registry key dan geolocation capability (`0x80070005`), serta cache GPU yang sedang digunakan (`The process cannot access the file because it is being used by another process`). Chrome juga mencatat encryption/password store tidak tersedia. Edge menghasilkan log OneAuth saat startup.
- Temuan konsisten dengan pembatasan environment/akses atau resource GPU/cache yang tidak tersedia. Log tidak cukup untuk menyimpulkan antivirus, driver tertentu, atau konfigurasi user sebagai penyebab pasti. Tidak ada perubahan sistem.

**Status:** browser terpasang **berhasil diverifikasi**; rendering headless **gagal**; browser normal dengan UI **belum diuji**; QA aplikasi browser **belum dijalankan**.

## 6. Prosedur menjalankan browser normal

1. Dari PowerShell, buka `C:\SISTEM TRANSPORTASI ONLINE\FrontEnd\Admin`.
2. Jalankan `npm.cmd run preview -- --host 127.0.0.1`. Tunggu alamat Vite lokal, biasanya `http://127.0.0.1:4173/`.
3. Buka Chrome/Edge secara normal dari Start Menu dan masukkan `http://127.0.0.1:4173/`. Root mengarah ke dashboard. Gunakan hanya localhost; jangan sign in ke layanan eksternal atau memasukkan kredensial/data nyata.
4. Buka DevTools. Di **Console**, catat error runtime. Di **Network**, bersihkan log lalu muat route. Request yang diinisiasi halaman Admin seharusnya hanya dokumen dan asset `127.0.0.1:4173`; catat request lain beserta initiator-nya. Jangan menekan tautan eksternal.
5. Ulangi route dan ukuran viewport pada §7. Hentikan preview dengan `Ctrl+C`.

> **Batas bukti:** prosedur belum dijalankan di browser normal. Langkah ini bukan hasil QA atau bukti tidak adanya request eksternal sampai Network aktual diperiksa.

## 7. Checklist QA 17 route

Catat status tiap baris **Lulus / Gagal / Belum diuji** beserta bukti. Gunakan localhost dari §6. Route bershell harus menampilkan breadcrumb dan heading; Login sengaja tanpa shell.

| # | Route | Heading | Shell/breadcrumb | Interaksi utama | Status |
|---:|---|---|---|---|---|
| 1 | `/dashboard` | Dashboard Operasional Admin | Shell + Dashboard | Tautan menuju daftar/laporan; jumlah fixture berlabel DEMO. | Belum diuji |
| 2 | `/login` | Masuk ke Admin | Di luar shell | Label form; submit membersihkan input dan memberi pesan DEMO, tanpa autentikasi. | Belum diuji |
| 3 | `/customers` | Daftar Pelanggan | Shell + daftar pelanggan | Cari/filter/reset lokal; buka detail fixture. | Belum diuji |
| 4 | `/customers/DEMO-CUSTOMER-001` | Detail & Status Pelanggan | Shell + detail pelanggan | Detail fixture; kembali; parameter asing menampilkan empty state. | Belum diuji |
| 5 | `/drivers` | Antrean Verifikasi & Driver | Shell + antrean driver | Pencarian/filter/reset lokal; buka detail. | Belum diuji |
| 6 | `/drivers/DEMO-DRIVER-001` | Verifikasi Dokumen & Kendaraan | Shell + detail driver | Metadata placeholder; tanpa berkas atau keputusan. | Belum diuji |
| 7 | `/orders` | Daftar Pemesanan & Perjalanan | Shell + daftar pesanan | Pencarian/filter status dan layanan; buka detail. | Belum diuji |
| 8 | `/orders/DEMO-ORDER-001` | Detail Pemesanan & Pelacakan | Shell + detail pesanan | Timeline ilustratif; tanpa lokasi/GPS. | Belum diuji |
| 9 | `/reports` | Laporan Operasional Admin | Shell + laporan | Hitungan fixture; tanpa chart, ekspor, atau KPI aktual. | Belum diuji |
| 10 | `/payments` | Daftar Pembayaran Tunai | Shell + pembayaran | Cari/filter lokal; tanpa pelunasan/refund/nominal aktual. | Belum diuji |
| 11 | `/services-pricing` | Layanan & Tarif | Shell + layanan | Cari/filter; tarif, formula, komisi `BELUM DITETAPKAN`; dialog gate. | Belum diuji |
| 12 | `/complaints` | Antrean Keluhan | Shell + keluhan | Cari/filter/detail; tanpa balas/selesaikan/mutasi. | Belum diuji |
| 13 | `/notifications` | Notifikasi Admin | Shell + notifikasi | Filter; tandai dibaca hanya state lokal. | Belum diuji |
| 14 | `/profile` | Profil & Sesi Admin | Shell + profil | Preferensi sementara; tanpa sesi/logout autentikasi. | Belum diuji |
| 15 | `/merchants` | Manajemen Merchant | Shell + merchant | Cari/filter; detail fixture dan gate. | Belum diuji |
| 16 | `/menus` | Manajemen Menu Makanan | Shell + menu | Cari/filter merchant/kategori; harga ilustrasi bukan harga resmi. | Belum diuji |
| 17 | `/promotions` | Pengelolaan Promo | Shell + promo | Cari/filter; aturan `BELUM DITETAPKAN`; tanpa aktivasi. | Belum diuji |

### Pemeriksaan lintas route

- [ ] Muat langsung semua 17 URL; heading sesuai, satu `main`, satu `h1`; tidak blank/error.
- [ ] Semua route selain Login mempunyai shell/breadcrumb; route asing memperlihatkan 404 lokal.
- [ ] Navigasi sidebar desktop, active route, dan link detail sample bekerja.
- [ ] Tablet/mobile: Menu membuka drawer; Tab/Shift+Tab, Escape, fokus kembali ke tombol Menu, pemilihan link.
- [ ] Filter/pencarian/reset/modal: buka-tutup, fokus awal, Escape, pemulihan fokus ke pemicu.
- [ ] Tab/Shift+Tab/Enter/Space mengoperasikan link/tombol/input/select/checkbox; focus ring terlihat. Verifikasi label/nama kontrol dan role dialog/status.
- [ ] Label DEMO konsisten; data sintetis; tidak ada operasi sungguhan.
- [ ] Console: catat error/warning per route; pisahkan pesan browser/extension dari halaman.
- [ ] Network: catat URL dan initiator; request halaman hanya asset localhost. Jangan masukkan data nyata atau membuka tautan eksternal.

### Pemeriksaan lima viewport

Ulangi semua route pada setiap ukuran. Periksa `document.documentElement.scrollWidth` vs `clientWidth`, clipping, keterbacaan, scroll tabel internal, drawer, kontrol akhir, dan target sentuh.

| Viewport | Status | Catatan |
|---|---|---|
| 1280×800 | Belum diuji | |
| 1024×768 | Belum diuji | |
| 768×1024 | Belum diuji | |
| 390×844 | Belum diuji | |
| 320×640 | Belum diuji | |

## 8. Hasil lint dan build

Dijalankan setelah penyelarasan dokumentasi; perubahan hanya pada dokumen.

| Perintah | Hasil |
|---|---|
| `npm.cmd run lint` | **Lulus** — exit code 0, tanpa diagnostic ESLint. |
| `npm.cmd run build` | **Lulus** — Vite 8.3.8, 38 modul; JS 319.74 kB (gzip 96.11 kB), CSS 18.04 kB (gzip 3.81 kB). |

## 9. Batasan dan temuan tersisa

- Headless gagal karena akses proses GPU ditolak; root cause sistem belum ditetapkan dan tidak diubah.
- Browser normal belum dibuka; semua route runtime, Console, Network, keyboard, interaksi, dan viewport §7 belum diuji.
- Belum ada browser test runner permanen. Lint/build tidak menggantikan QA browser.
- ID Stitch Dashboard tidak tersedia dari sumber yang diperiksa dan ditandai belum terverifikasi. Rasio kontras tidak dihitung ulang; font khusus bergantung pada font lokal/fallback.
- Tidak ada perubahan pada source aplikasi, route, fixture, dependency, Manager, atau decision gate.

## 10. Rekomendasi penutupan Phase 5

Dokumentasi Admin sekarang mengikuti Design Freeze dan source aktual. Phase 5 dapat ditinjau dengan **lint/build lulus, browser QA final masih terbuka**. Sebelum menyatakan QA final lulus, jalankan checklist §7 pada browser normal dan catat hasil per route/viewport, Console, serta Network. Phase 6 tidak dimulai oleh pekerjaan ini.
