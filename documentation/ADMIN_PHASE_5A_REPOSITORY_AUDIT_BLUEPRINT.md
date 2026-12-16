# OJEK ONLINE — Phase 5A Admin Repository Audit & Blueprint

**Tanggal audit:** 12 Desember 2026  
**Cakupan:** `FrontEnd/Admin` dan dokumen proyek yang ditentukan  
**Status:** Audit dan blueprint; bukan persetujuan implementasi atau aktivasi integrasi  
**Mode produk:** DEMO  
**Design Freeze:** Urban Prestige — Burnished Amber

## 1. Ringkasan

Repository Admin sudah memiliki fondasi React 19 + Vite, React Router, kerangka shell navigasi, halaman login/dashboard, komponen tabel/filter/modal/state, token visual, serta konfigurasi lingkungan dan klien HTTP. Namun, implementasi aktual masih merupakan fondasi Phase 0: sebagian besar route diarahkan ke satu halaman kerangka generik, daftar route tidak mencakup tiga screen resmi terakhir, dan inventaris UI masih menampilkan hitungan lama 14. Karena `FEATURE_TO_SCREEN_MATRIX_FINAL.md` adalah acuan screen terbaru, baseline Phase 5A adalah **17 screen produksi Admin**.

Repository belum siap untuk implementasi fitur operasional penuh. Sebelum Phase 5B, rute dan identitas screen harus direkonsiliasi, permission Admin tetap default-deny dan granular, keputusan teknis yang belum selesai dijaga sebagai gate, serta setiap jalur API/backend dinonaktifkan atau dibatasi eksplisit pada mock DEMO. Audit ini tidak mengubah aplikasi atau mengaktifkan layanan apa pun.

## 2. Metode dan sumber acuan

Pemeriksaan mencakup file dan struktur `FrontEnd/Admin` (package, lockfile, konfigurasi Vite/ESLint, HTML entry, React entry, router, halaman, komponen, API/env, CSS, assets, serta keberadaan test). Dokumen terbaru yang diminta dibaca:

- `DESIGN_FREEZE_FINAL.md`
- `DESIGN_ADMIN.md`
- `MASTER_FEATURE_LIST_FINAL.md`
- `FEATURE_TO_SCREEN_MATRIX_FINAL.md`
- `PRD_SistemTransportasiOnline.md`
- `TECHNICAL_PLAN.md`
- `REQUIREMENT_TECHNICAL_RECONCILIATION.md`

Urutan otoritas requirement mengikuti rekonsiliasi: Final Requirement Lock dan Design Freeze → Master Feature List → Feature-to-Screen Matrix → PRD dan dokumen teknis. Persetujuan fitur produk tidak dianggap sebagai persetujuan API, schema, permission granular, provider, atau kesiapan rilis.

## 3. Kondisi aktual repository

### 3.1 Struktur dan stack

| Area | Kondisi aktual |
|---|---|
| Paket | `FrontEnd/Admin/package.json`, nama `admin`, private, versi `0.0.0`, ES modules. |
| Runtime UI | `react` dan `react-dom` `^19.3.1`; routing `react-router-dom` `^7.18.7`. |
| Build | Vite `^8.3.6`, plugin `@vitejs/plugin-react` `^6.1.2`; tersedia script `dev`, `build`, `lint`, `preview`. Tidak ada script test. |
| Library UI/data | Tidak ada komponen UI, chart, form, ikon, atau data-grid pihak ketiga yang ditetapkan. Ini sejalan dengan Technical Plan yang menyebut pustaka UI TBD. |
| Entry HTML | `index.html` memakai `lang="id"`, viewport, title Admin, root `#root`, dan `/src/main.jsx`. |
| Entry React | `src/main.jsx` merender `<App />` dalam `StrictMode`, memuat `styles/tokens.css` dan `styles/base.css`. `src/App.jsx` hanya merender `AppRouter`. |
| Vite | Konfigurasi minimal dengan plugin React; belum ada base path, alias, proxy, test runner, atau konfigurasi khusus deployment. |
| ESLint | Flat config untuk JS/JSX memakai ESLint core, React Hooks, React Refresh; `dist` diabaikan. |
| README | Masih README bawaan React + Vite, belum menjelaskan cara kerja Admin atau batas DEMO. |

`package-lock.json` tersedia. Folder `dist` dan `node_modules` juga ada di workspace saat audit; file build tidak diperlakukan sebagai bukti bahwa source saat ini telah tervalidasi. Pemeriksaan status Git menunjukkan banyak perubahan dan file baru di workspace lintas aplikasi/dokumen sebelum audit ini. Karena itu audit tidak mengasumsikan seluruh perubahan lokal adalah bagian dari Phase 5A dan tidak menimpa file lain.

### 3.2 Routing, halaman, dan navigasi

`src/routes/adminRoutes.js` saat ini mendefinisikan **14 entri**: login, dashboard, dan 12 entri operasional/sistem. `AppRouter.jsx` memakai BrowserRouter; `/` mengalihkan ke `/dashboard`, `/login` berdiri sendiri, dashboard memakai `AdminDashboardPage`, route lain memakai `AdminFoundationPage`, dan route tidak dikenal kembali ke dashboard. `WebShell.jsx` membuat sidebar berdasarkan grup Operasional, Keuangan & Layanan, dan Sistem.

Route parameter detail menggunakan sample path `draft-001`. Tidak ada guard autentikasi, role, atau permission dalam router. Ada `isOffline` lokal di shell, tetapi bukan implementasi sesi atau kontrol akses.

Semua halaman selain login/dashboard menggunakan satu komponen kerangka generik. Dashboard sendiri menampilkan status kesiapan, gated notice, empty state, health-check backend, dan tabel inventaris route. Kode UI menyebut inventaris “14 Layar Admin”, route total 14, `ADM-002` untuk Dashboard, `screen.index/14`, sedangkan matriks resmi saat ini berisi 17 screen. Ini adalah mismatch nyata yang perlu ditangani sebelum halaman per-screen dibangun.

### 3.3 Komponen, API, dan data

Komponen yang ada: `WebShell`, `StatusBadge`, `StateViews` (loading, empty, error, offline, gated), `StatCard`, `ModalDialog`, `FilterToolbar`, dan `DataTable`. Komponen bersifat fondasi generik; tabel belum menunjukkan sorting, pagination, pemilihan baris, atau aksi massal. Toolbar hanya menyediakan pencarian teks dan reset. Belum ada komponen form domain, detail panel, konfirmasi aksi, permission-aware control, atau komponen grafik.

`src/api/client.js` memiliki helper fetch generik dengan `credentials: 'include'`, pembacaan response JSON, serta normalisasi error/request ID. Saat ini hanya ada `checkBackendHealth()` yang memanggil `/health`. Dashboard menyediakan tombol “Uji Koneksi Backend (/health)”; `.env.example` menunjuk `http://localhost:3000/api/v1`. Ini adalah jalur backend aktif secara teknis dan tidak sesuai dengan batas Phase 5A/DEMO jika dijalankan. Tidak ditemukan data repository mock khusus Admin.

Login melakukan validasi lokal sederhana, lalu menavigasi ke dashboard tanpa autentikasi. Ini hanya pratinjau dan tidak boleh dipahami sebagai login yang aman atau sesi yang terverifikasi.

### 3.4 Assets, styles, dan tests

Assets yang terlihat adalah `src/assets/vite.svg`, `react.svg`, `hero.png`, serta `public/icons.svg` dan `favicon.svg`. Asset React/Vite tampak sebagai bawaan template; belum ada asset identitas operasional spesifik yang diperlukan oleh matriks. CSS utama berada di `src/styles/tokens.css` dan `src/styles/base.css`. `src/App.css` dan `src/index.css` tersedia namun tidak diimpor entry saat ini. Styles mencakup shell sidebar/drawer, tabel overflow-x, badge, modal, focus ring, dan reduced motion. Belum ada matriks state atau pola spesifik untuk masing-masing dari 17 screen.

Tidak ditemukan file test/spec di `FrontEnd/Admin`, dan `package.json` tidak menyediakan script test. Ini berarti cakupan QA otomatis repository Admin belum tersedia, bukan bukti bahwa perilaku sudah diuji. Tidak ada test/build yang dijalankan dalam audit read-only ini.

## 4. Screen resmi Admin

`FEATURE_TO_SCREEN_MATRIX_FINAL.md` menyatakan Admin memiliki **17 screen produksi**. Daftar berikut menyalin nama dari matrix terbaru. Angka `ADM-##` pada kolom pertama adalah **alias urutan baris** sesuai addendum traceability matrix; beberapa ID literal yang dicetak di nama Stitch berbeda/berlubang (misalnya Login bernama `ADM-001`, sementara Dashboard adalah baris/alias `ADM-01`). Jangan menggunakan alias baris sebagai bukti bahwa ID Stitch literal sudah konsisten.

| Alias matrix | Nama screen resmi | Kondisi source sekarang |
|---|---|---|
| ADM-01 | Dashboard Operasional Admin — OJEK ONLINE | Ada sebagai dashboard; route sekarang `/dashboard`, code internal `ADM-002`. |
| ADM-02 | ADM-001 · Login Admin | Ada sebagai `/login`; tanpa autentikasi nyata. |
| ADM-03 | ADM-003 · Daftar Pelanggan | Route `/customers`; kerangka generik. |
| ADM-04 | ADM-004 · Detail & Status Pelanggan | Route `/customers/:userId`; kerangka generik. |
| ADM-05 | ADM-005 · Antrean Verifikasi & Driver | Route `/drivers`; kerangka generik. |
| ADM-06 | ADM-006 · Verifikasi Dokumen & Kendaraan | Route `/drivers/:driverId`; kerangka generik. |
| ADM-07 | ADM-007 · Daftar Pemesanan & Perjalanan | Route `/orders`; kerangka generik. |
| ADM-08 | ADM-008 · Detail Pemesanan & Pelacakan | Route `/orders/:orderId`; kerangka generik. |
| ADM-09 | ADM-009 · Laporan Operasional Admin | Route `/reports`; gated, kerangka generik. |
| ADM-10 | ADM-010 · Daftar Pembayaran Tunai | Route `/payments`; read-only/gated, kerangka generik. |
| ADM-11 | ADM-011 · Layanan & Tarif (Gated) | Route `/services-pricing`; gated, kerangka generik. |
| ADM-12 | ADM-012 · Antrean Keluhan (TD-21) | Route `/complaints`; gated, kerangka generik. |
| ADM-13 | ADM-013 · Notifikasi Admin | Route `/notifications`; kerangka generik. |
| ADM-14 | ADM-014 · Profil & Sesi Admin | Route `/profile`; kerangka generik. |
| ADM-15 | ADM-015 · Manajemen Merchant | Belum ada route. |
| ADM-16 | ADM-016 · Manajemen Menu Makanan | Belum ada route. |
| ADM-17 | ADM-017 · Pengelolaan Promo | Belum ada route. |

## 5. Feature-to-Route Matrix Admin

Route di bawah adalah peta implementasi blueprint. Tiga route terakhir adalah usulan namespace frontend yang konsisten dengan pola existing; belum ada di source. Mapping `ADM-##` mengikuti nomor baris matrix, sehingga code literal pada sumber/route saat ini perlu direkonsiliasi sebagai pekerjaan dokumentasi/implementasi tersendiri.

| Alias / screen | Fitur dan batas | Route blueprint | Status route sekarang |
|---|---|---|---|
| ADM-01 Dashboard | Ringkasan operasional dan pintasan ke area Admin; metrik hanya dari mock DEMO/izin yang kelak disetujui. Tidak menampilkan KPI/komisi Manager. | `/dashboard` | Ada |
| ADM-02 Login | Akses sesi `ADMIN_WEB`; tidak ada pendaftaran Admin publik. Implementasi sesi hanya setelah keputusan auth/keamanan yang relevan. | `/login` | Ada, simulasi lokal |
| ADM-03 Daftar Pelanggan | Daftar dan filter data sesuai izin; minimisasi PII. | `/customers` | Ada, placeholder |
| ADM-04 Detail & Status Pelanggan | Detail terbatas; perubahan status hanya dengan permission spesifik, alasan, gate, dan audit. | `/customers/:userId` | Ada, placeholder |
| ADM-05 Antrean Verifikasi & Driver | Antrean/filter status verifikasi; daftar data minimum. | `/drivers` | Ada, placeholder |
| ADM-06 Verifikasi Dokumen & Kendaraan | Detail dua panel untuk berkas privat dan konteks keputusan; keputusan hanya setelah izin, akses dokumen aman, validasi, alasan penolakan dan audit tersedia. | `/drivers/:driverId` | Ada, placeholder |
| ADM-07 Daftar Pemesanan & Perjalanan | Tabel/pencarian/filter layanan, status, waktu; tidak membuat/mengubah order dari layar monitoring. | `/orders` | Ada, placeholder |
| ADM-08 Detail Pemesanan & Pelacakan | Detail order dan timeline; koordinat/tracking sensitif hanya jika izin dan data diizinkan. | `/orders/:orderId` | Ada, placeholder |
| ADM-09 Laporan Operasional | Filter periode/layanan dan laporan sesuai izin; jangan menampilkan angka simulasi sebagai aktual atau memberi hak ekspor. KPI strategis milik aplikasi Manager terpisah. | `/reports` | Ada, gated placeholder |
| ADM-10 Pembayaran Tunai | Daftar status pembayaran baca-saja; jangan tandai lunas, lakukan refund/void, atau menyamakan `COMPLETED` dengan `PAID`. | `/payments` | Ada, gated placeholder |
| ADM-11 Layanan & Tarif | Katalog empat service code; perubahan layanan/tarif tertahan hingga TD dan permission terkait disetujui. | `/services-pricing` | Ada, gated placeholder |
| ADM-12 Antrean Keluhan | Daftar dan tindak lanjut keluhan sesuai scope produk; intake, status/lifecycle, acceptance, permission, dan audit teknis masih perlu rekonsiliasi TD-21/TD-29. Bukan antrean fraud. | `/complaints` | Ada, gated placeholder |
| ADM-13 Notifikasi Admin | Notifikasi in-app dan state dibaca; tanpa push eksternal. | `/notifications` | Ada, placeholder |
| ADM-14 Profil & Sesi | Profil/sesi dan keluar; tanpa kredensial nyata dalam mock. | `/profile` | Ada, placeholder |
| ADM-15 Manajemen Merchant | Daftar/detail/operasi sesuai keputusan; kemampuan membuat, mengubah, menonaktifkan, menerima order tetap gated. Tidak membentuk portal Merchant. | `/merchants` | Belum ada |
| ADM-16 Manajemen Menu Makanan | Daftar/detail/filter menu; perubahan menu, stok, ketersediaan dan lifecycle tetap TBD/gated. | `/menus` | Belum ada |
| ADM-17 Pengelolaan Promo | Daftar/detail/form draft dengan periode/status; eligibility, nilai, stacking, kuota, minimum transaksi, redemption, pembatalan dan fase rilis tetap TBD/gated. | `/promotions` | Belum ada |

## 6. Kebutuhan shell, komponen, dan desain

### 6.1 Shell, sidebar, navigation

- Sidebar menampung seluruh 17 route produksi, dikelompokkan menurut tugas Admin yang disetujui. Login berdiri di luar shell. Dashboard tetap landing operasional Admin.
- Menu ditampilkan berdasarkan izin baca yang eksplisit setelah model izin disetujui; menyembunyikan link hanya untuk UX, bukan kontrol keamanan. Deep link harus default-deny/ditolak oleh kontrol auth yang nyata sebelum implementasi operasional.
- Pertahankan active route, judul/breadcrumb yang jelas, navigasi keyboard, fokus terlihat, drawer mobile yang dapat ditutup Escape, serta state collapsed tanpa menyembunyikan nama aksesibel.
- Hapus kontrol simulasi koneksi/offline dan tombol health backend dari alur demo implementasi berikutnya kecuali dirancang ulang sebagai demonstrasi lokal yang secara jelas berlabel DEMO dan sama sekali tidak mengirim request.

### 6.2 Pola layar

- **Dashboard:** prioritas antrean yang dapat ditindaklanjuti, pemantauan order, dan ringkasan operasional yang memiliki sumber mock jelas. Jangan mengarang KPI, pendapatan, volume, atau angka aktual. Dashboard tidak memakai pola empat kartu + chart + tabel secara otomatis; komposisi harus menjawab kebutuhan tugas Admin.
- **Daftar/tabel:** kolom spesifik per domain, pencarian dan filter relevan (status, layanan, tanggal jika sesuai), reset, sorting/pagination saat volume mengharuskan, empty/no-results/loading/error, serta perilaku overflow yang bisa dipakai keyboard. Tabel mobile dapat memakai scroll horizontal yang jelas atau representasi ringkas per record.
- **Detail:** identitas record, status dan timeline dipisahkan dari aksi; minimisasi PII; state data tidak ditemukan, akses ditolak, data basi/offline, dan error dibedakan.
- **Form:** label terlihat, validasi inline dan ringkasan error, konfirmasi perubahan, dirty-state bila relevan. Form merchant/menu/promo tidak mengaktifkan write sebelum aturan dan izin disahkan.
- **Modal/drawer:** hanya untuk tugas ringkas; fokus masuk/keluar, Escape, label dialog, dan konfirmasi eksplisit untuk aksi yang kelak diizinkan. Verifikasi dokumen lebih cocok memakai panel inspeksi sesuai arahan desain ketimbang dialog sempit.
- **State umum:** loading, empty, no-results, error/retry, unauthorized/forbidden, gated, offline/stale, dan sukses. Mock, nilai contoh, atau simulasi wajib terlihat sebagai DEMO di UI, termasuk pada setiap halaman dan hasil interaksi.

### 6.3 Arah visual

Design Freeze menetapkan **Urban Prestige — Burnished Amber**, dan token aktual `src/styles/tokens.css` sudah selaras: navy `#162B4D`, amber `#B45309` / `#D97706`, latar hangat `#FAF8F5`, permukaan putih, font Outfit/Plus Jakarta Sans, dan neutral/status colors. Struktur dasar CSS (radius bervariasi, fokus terlihat, tabel ber-scroll, reduced motion) juga mendukung fondasi tersebut.

`DESIGN_ADMIN.md` memiliki addendum Design Freeze yang benar, tetapi isi historisnya belum sepenuhnya disinkronkan: bagian design system lama masih menyebut identitas hijau `#00AA13`/`#008A10`, permukaan abu dingin, dan arah yang tidak konsisten dengan Burnished Amber. Dokumen itu sendiri menandai status Draft dan menyatakan belum final. Untuk implementasi, gunakan token repository dan Design Freeze sebagai arah visual; catat konflik DESIGN_ADMIN untuk sinkronisasi sebelum UI final. Jangan memulihkan palet hijau lama.

Design Read yang tersedia untuk Admin: web operasional desktop, pengguna Admin harian, tabel padat dan panel inspeksi dua kolom; dials **ENERGY 1 / RHYTHM 2 / MOTION 1**. Design Freeze menguji dashboard desktop pada lebar 1280 px; CSS repository menyediakan drawer pada breakpoint 1023 px, tetapi hasil visual aktual pada breakpoint lain belum dibuktikan audit ini.

## 7. Role dan permission

1. **Admin** adalah aplikasi operasional terpisah (`FrontEnd/Admin`) dengan client type `ADMIN_WEB`; tidak ada signup publik. Admin bukan role superuser universal.
2. **Default-deny:** permission granular per modul dan aksi (`admin.<modul>.<aksi>`) harus menjadi dasar untuk read dan write. TD-29 / keputusan D-16 masih memerlukan matriks granular; setiap route/action yang belum ditetapkan tetap deny/gated. Menu tidak boleh menjadi satu-satunya pengaman.
3. Aksi sensitif seperti keputusan verifikasi, perubahan status akun, layanan/tarif, keluhan, merchant/menu/promo, tracking/lokasi dan akses dokumen privat membutuhkan permission spesifik, minimisasi data, validasi, serta audit sesuai cakupan. Log audit adalah requirement final; persistence dan event schema-nya belum berarti sudah tersedia.
4. **Manager** tetap aplikasi terpisah `FrontEnd/Manager`, hak 100% read-only: tanpa create/update/delete, approval operasional/keuangan, ekspor, atau mutasi. Manager tidak boleh memakai route tulis Admin, melihat PII/dokumen privat/koordinat mentah, maupun mengakses antrean keluhan mentah. Route dan permission Admin tidak diwariskan ke Manager.
5. Tidak ada implementasi RBAC dalam frontend sekarang. Route rendering dan menu statis tidak memeriksa sesi/role/permission. UI fase berikutnya hanya dapat mencerminkan permission; backend nanti harus menjadi enforcement authority, tetapi tidak diaktifkan pada scope DEMO ini.

## 8. Temuan dan risiko

| Prioritas | Temuan | Risiko / tindak lanjut |
|---|---|---|
| Tinggi | Source memiliki 14 entri; matrix resmi menetapkan 17 screen. Merchant, Menu, Promo tidak memiliki route. Label inventaris dan `index/14` juga stale. | Ketidaksesuaian requirement, navigation dan acceptance; gunakan tabel 17 screen pada blueprint sebagai acuan dan selaraskan ID alias sebelum implementasi. |
| Tinggi | Dashboard memanggil `/health` melalui `fetch`; tombol health-check dan kontrol simulasi offline ada di shell. | Dapat menghubungkan aplikasi ke backend lokal bertentangan dengan batas DEMO. Jangan jalankan/pertahankan request saat implementasi mock; isolasi atau hapus jalur network dari demo. |
| Tinggi | Login hanya validasi lokal lalu membuka dashboard; tidak ada autentikasi/session/route guard. | Mudah disalahartikan sebagai login yang berfungsi. Beri label pratinjau DEMO dan jangan memasukkan kredensial nyata atau mengklaim akses aman. |
| Tinggi | Tidak ada RBAC, permission check, atau proteksi deep link di client. Permission matrix TD-29 belum final. | Aksi operasional yang muncul dapat menyiratkan kewenangan yang belum disetujui. Default-deny/gated, tanpa write; tentukan permission teknis sebelum integrasi. |
| Tinggi | `DESIGN_ADMIN.md` menyimpan panduan warna historis hijau yang bertentangan dengan addendum Design Freeze dan token repository. | Visual drift bila bagian lama diikuti. Sinkronkan pedoman sebelum finalisasi visual; Freeze dan token aktual menang. |
| Tinggi | Dokumen produk final dan catatan teknis lama berkonflik pada fase/aktivasi pembayaran, merchant/menu, Promo, dan operasi empat layanan. | Persetujuan fitur tidak mengaktifkan kontrak atau schema; jangan membuka integrasi atau menebak business rules. Gunakan Requirement Technical Reconciliation dan tandai bagian teknis tetap gated. |
| Tinggi | Detail Merchant/Menu/Kirim serta aturan Promo belum lengkap; refund/void/sengketa butuh `NEEDS OWNER APPROVAL`. | Jangan membangun alur transaksi/edit operasional atau keputusan finansial berdasarkan asumsi. |
| Sedang | `src/api/client.js`, `.env.example`, dan koneksi `credentials: include` sudah memfasilitasi request network. | Boundary mock mudah dilanggar tanpa isolasi. Phase 5B perlu mock repository lokal dan kontrak mock yang tidak pernah melakukan fetch. |
| Sedang | Identitas screen literal tidak seragam: matrix mencetak Login `ADM-001`, sejumlah ID melompat, sedangkan Addendum menggunakan alias urutan baris; source memakai `ADM-002` untuk Dashboard. | Test, label UI, deep links, dan audit traceability bisa mengacu ke nomor berbeda. Pertahankan nama matrix dan dokumentasikan alias row vs ID Stitch literal. |
| Sedang | Semua route selain login/dashboard memakai halaman fondasi generik; belum ada halaman domain. Filter/table/modal hanya demo referensi. | Jangan menganggap komponen yang ada telah memenuhi alur operasional, validasi, atau aksesibilitas semua 17 screen. |
| Sedang | Tidak ada test/spec Admin dan README belum relevan. | QA tidak memiliki baseline otomatis untuk route, gate, state, permission boundary, dan demo-only data. Susun strategi QA dalam fase berikut sebelum fitur dianggap selesai. |
| Rendah | Assets bawaan Vite/React dan `hero.png` masih ada; `App.css`/`index.css` tidak dipakai entry. | Kebersihan aset dan CSS perlu ditinjau saat screen nyata dibangun, tanpa membuat asset visual baru tanpa kebutuhan yang disetujui. |

## 9. Rekomendasi urutan Phase 5B dan seterusnya

Usulan ini menjaga fase berikutnya tetap di batas DEMO dan tidak membuka decision gate:

1. **Phase 5B — Admin Foundation Reconciliation:** sinkronkan route registry ke 17 row matrix; tetapkan alias row vs ID Stitch literal; tambahkan tiga route stub Merchant/Menu/Promo; koreksi label 14→17; rapikan README; buat mock data boundary tanpa fetch. Pertahankan semua aksi write disabled/gated.
2. **Phase 5C — Shell, Navigation & DEMO States:** navigasi 17 screen, header/breadcrumb, role/permission demo yang hanya fixture lokal, state loading/empty/error/offline/forbidden yang konsisten, responsive/keyboard behavior. Tampilkan penanda DEMO secara menetap dan jelas.
3. **Phase 5D — Login/Profile/Notifications (mock only):** alur sesi visual, form validasi lokal dan notifikasi fixture; tidak menyimpan atau memverifikasi kredensial nyata, tidak memakai OTP/push.
4. **Phase 5E — Monitoring Read Views:** dashboard dan tabel pelanggan, driver/verifikasi, orders, detail, laporan, serta pembayaran sebagai data mock berlabel DEMO. Detail PII, lokasi, dan angka finansial dibatasi/diabstraksikan; tidak ada koneksi API atau tindakan mutasi.
5. **Phase 5F — Gated Operational Screens (presentation only):** kerangka UI read-only untuk layanan/tarif, keluhan, merchant, menu dan Promo. Tampilkan alasan gate dan data kosong/mock; jangan simulasikan save, approve, publish, mark-paid, refund, atau perubahan status seolah berhasil.
6. **Phase 5G — QA & Documentation Closure:** verifikasi route coverage terhadap 17 row matrix, semua state, aksesibilitas, responsive behavior, label DEMO dan tidak adanya network side effect; perbarui laporan per fase. Uji hanya sesuai scope QA yang disetujui dan tanpa layanan eksternal.

Urutan ini adalah rekomendasi, bukan persetujuan untuk menerapkan backend/API/DB. Setiap perubahan gate memerlukan keputusan yang sesuai; persetujuan produk yang sudah final tidak otomatis menyelesaikan keputusan teknis.

## 10. Belum boleh diimplementasikan

- Tidak mengaktifkan atau memanggil API/backend, database, migrasi, atau server health-check.
- Tidak membuat, mengubah, menghapus, menyetujui, menerbitkan, menandai lunas, atau memutasi data operasional/produksi. Interaksi mock tidak boleh memberi kesan perubahan nyata.
- Tidak menghubungkan payment gateway, QRIS, E-Wallet, webhook, refund, void, sengketa, OJEK Wallet, atau retry/fallback nyata.
- Tidak menghubungkan GPS, peta/routing live, tracking lokasi nyata, OTP/MFA, email/SMS, push notification, atau kanal eksternal.
- Tidak membuat aturan tarif, komisi, pendapatan bersih, KPI, Promo (eligibility, diskon, kuota, stacking, redemption), status merchant/menu, dispatch/operasi Makanan atau Kirim, atau lifecycle keluhan yang belum disahkan.
- Tidak memberi Admin izin universal, menganggap route/menu sebagai authorization, atau membagikan hak Admin ke Manager. Manager tetap app terpisah, read-only tanpa ekspor dan tanpa mutasi.
- Tidak menganggap audit log, penyimpanan privat dokumen, kontrak API, schema, data transaksi, atau angka operasional telah tersedia karena tercantum pada mockup/dokumen usulan.
- Tidak mengubah Customer, Driver, Manager, backend, database, atau proyek Stitch; semua simulasi fase implementasi berikutnya harus diberi label DEMO.

## 11. Kesimpulan kesiapan

`FrontEnd/Admin` **siap sebagai fondasi repository untuk Phase 5B reconciliation dan UI DEMO**, tetapi **belum siap untuk implementasi operasional fitur Admin atau integrasi**. Kesiapan dibatasi oleh mismatch 14 vs 17 screen, tidak adanya route Merchant/Menu/Promo, login/RBAC yang belum nyata, jalur health-check backend yang sudah tersedia, belum adanya mock data layer, dan konflik/keputusan teknis yang masih gated. Phase 5A selesai sebagai blueprint ketika laporan ini diterima; implementasi screen tetap pekerjaan fase berikutnya.

## 12. Bukti file yang ditinjau

- `FrontEnd/Admin/package.json`, `package-lock.json`, `vite.config.js`, `eslint.config.js`, `index.html`, `README.md`, `.env.example`
- `FrontEnd/Admin/src/main.jsx`, `App.jsx`, `App.css`, `index.css`
- `FrontEnd/Admin/src/routes/AppRouter.jsx`, `adminRoutes.js`
- `FrontEnd/Admin/src/pages/AdminLoginPage.jsx`, `AdminDashboardPage.jsx`, `AdminFoundationPage.jsx`
- `FrontEnd/Admin/src/components/WebShell.jsx`, `DataTable.jsx`, `FilterToolbar.jsx`, `ModalDialog.jsx`, `StateViews.jsx`, `StatCard.jsx`, `StatusBadge.jsx`
- `FrontEnd/Admin/src/api/client.js`, `src/config/env.js`, `src/styles/tokens.css`, `src/styles/base.css`, asset folders
- `documentation/DESIGN_FREEZE_FINAL.md`, `DESIGN_ADMIN.md`, `MASTER_FEATURE_LIST_FINAL.md`, `FEATURE_TO_SCREEN_MATRIX_FINAL.md`, `PRD_SistemTransportasiOnline.md`, `TECHNICAL_PLAN.md`, `REQUIREMENT_TECHNICAL_RECONCILIATION.md`


> **Catatan kebijakan Phase 6F-A (13 Desember 2026):** temuan Manager tanpa ekspor dalam audit ini merekam keadaan pada tanggal laporan. Kebijakan ekspor CSV bersyarat terbaru tercatat di documentation/MANAGER_CSV_EXPORT_POLICY.md; implementasi tetap memerlukan permission dan seluruh prasyarat data/gate.
