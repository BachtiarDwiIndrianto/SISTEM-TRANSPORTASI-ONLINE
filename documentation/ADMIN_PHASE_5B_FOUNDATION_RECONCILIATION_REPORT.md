# OJEK ONLINE — Phase 5B Admin Foundation Reconciliation Report

**Tanggal:** 12 Desember 2026  
**Cakupan perubahan:** `FrontEnd/Admin` dan laporan ini  
**Mode:** DEMO only  
**Acuan screen:** `FEATURE_TO_SCREEN_MATRIX_FINAL.md`  
**Design:** Urban Prestige — Burnished Amber

## 1. Ringkasan perubahan

- Route registry diselaraskan menjadi tepat 17 screen produksi berdasarkan matrix terbaru. Route `/merchants`, `/menus`, dan `/promotions` ditambahkan sebagai stub DEMO.
- Dashboard, inventaris route, sidebar, dan page foundation memakai alias matrix per nomor baris. Login tetap tersedia di `/login`, tetapi tidak masuk shell/sidebar.
- Perbedaan alias matrix dan ID Stitch literal disimpan sebagai field berbeda. Dashboard tidak diberi ID Stitch buatan.
- Wildcard route kini menampilkan halaman not-found dengan tautan kembali ke dashboard.
- Health-check backend, helper `fetch`, konfigurasi API/environment, dan contoh alamat backend lokal dihapus dari aplikasi Admin. Fixture dipusatkan di `src/demo/adminDemoFixtures.js` dan hanya memuat teks statis tanpa data operasional atau personal.
- Login diubah menjadi halaman informasi DEMO tanpa input kredensial atau simulasi autentikasi. Semua screen menyatakan aksi operasional nonaktif; interaksi yang tersedia hanya navigasi, filter metadata, dialog informasi, dan simulasi state lokal.
- README Admin menjelaskan cara menjalankan, status DEMO, batas mock-only, ketiadaan autentikasi/integrasi, dan cakupan 17 screen.
- Token visual yang digunakan tetap `src/styles/tokens.css` dan `src/styles/base.css`; tidak ada palet hijau historis yang diaktifkan atau asset baru yang dibuat.

## 2. Daftar 17 screen dan route final

Kolom alias adalah alias **nomor baris** `ADM-01` hingga `ADM-17` dari addendum traceability matrix. Kolom ID Stitch literal menyalin ID yang memang tercantum dalam nama screen pada matrix. `—` berarti matrix tidak mencantumkan ID literal.

| Baris | Alias matrix | ID Stitch literal | Nama screen resmi | Route |
|---:|---|---|---|---|
| 1 | ADM-01 | — | Dashboard Operasional Admin — OJEK ONLINE | `/dashboard` |
| 2 | ADM-02 | ADM-001 | Login Admin | `/login` |
| 3 | ADM-03 | ADM-003 | Daftar Pelanggan | `/customers` |
| 4 | ADM-04 | ADM-004 | Detail & Status Pelanggan | `/customers/:userId` |
| 5 | ADM-05 | ADM-005 | Antrean Verifikasi & Driver | `/drivers` |
| 6 | ADM-06 | ADM-006 | Verifikasi Dokumen & Kendaraan | `/drivers/:driverId` |
| 7 | ADM-07 | ADM-007 | Daftar Pemesanan & Perjalanan | `/orders` |
| 8 | ADM-08 | ADM-008 | Detail Pemesanan & Pelacakan | `/orders/:orderId` |
| 9 | ADM-09 | ADM-009 | Laporan Operasional Admin | `/reports` |
| 10 | ADM-10 | ADM-010 | Daftar Pembayaran Tunai | `/payments` |
| 11 | ADM-11 | ADM-011 | Layanan & Tarif (Gated) | `/services-pricing` |
| 12 | ADM-12 | ADM-012 | Antrean Keluhan (TD-21) | `/complaints` |
| 13 | ADM-13 | ADM-013 | Notifikasi Admin | `/notifications` |
| 14 | ADM-14 | ADM-014 | Profil & Sesi Admin | `/profile` |
| 15 | ADM-15 | ADM-015 | Manajemen Merchant | `/merchants` |
| 16 | ADM-16 | ADM-016 | Manajemen Menu Makanan | `/menus` |
| 17 | ADM-17 | ADM-017 | Pengelolaan Promo | `/promotions` |

## 3. Rekonsiliasi identitas screen

Addendum matrix secara eksplisit mendefinisikan `ADM-##` sebagai alias traceability menurut urutan baris, bukan ID Stitch baru. Karena itu registry menggunakan `row`, `matrixAlias`, dan `stitchId` secara terpisah. Matrix mencetak ID literal mulai Login sebagai `ADM-001`, lalu melompat ke `ADM-003`; Dashboard tidak memiliki ID literal pada nama screen. Kode lama aplikasi yang menyebut Dashboard `ADM-002` tidak dipertahankan sebagai ID resmi. Angka di sidebar berasal dari suffix alias baris, bukan identitas screen baru.

Nama pada registry mempertahankan nama resmi dan ID literal sebagaimana tercetak di matrix. Nama sidebar dipendekkan untuk navigasi, tetapi judul resmi tetap terlihat pada halaman dan inventaris.

## 4. Isolasi mock DEMO dan bukti tidak ada request jaringan

- Semua data demo berada di `src/demo/adminDemoFixtures.js`. Isi yang disediakan hanya label/status statis; tidak memuat nama, kontak, dokumen, order, pembayaran, atau catatan operasional.
- `src/api/client.js`, `src/config/env.js`, dan `FrontEnd/Admin/.env.example` yang berisi target API lokal dihapus. Dashboard tidak memiliki health-check.
- Pemindaian file `src/**/*.js` dan `src/**/*.jsx` untuk `fetch`, `XMLHttpRequest`, `WebSocket`, `EventSource`, Axios, `sendBeacon`, `import.meta.env`, alamat backend lokal, serta `/api/v1` tidak menemukan pemanggilan atau konfigurasi request. Build Vite dikonfigurasi tanpa module-preload polyfill; pemindaian bundle hasil build juga mencatat 0 kemunculan primitive request dan target API tersebut.
- Entry HTML memuat hanya entry point lokal Vite; CSS memakai token lokal. Tidak ada koneksi ke backend, database, payment provider, peta/GPS, OTP, atau layanan notifikasi eksternal dalam alur aplikasi.
- Banner DEMO tersedia pada shell, Dashboard, Login, page foundation, not-found, fixture summary, dan simulasi loading/empty/error/offline. Login tidak menerima kredensial.
- Tidak ada server yang dijalankan dan tidak ada request jaringan yang dikirim saat validasi.

## 5. Status aksi operasional

Tidak ada kontrol operasional untuk create, update, delete, approve, publish, mark-paid, refund, atau mutasi lainnya. Dashboard dan setiap stub menampilkan gate DEMO yang menyatakan tindakan tersebut tidak tersedia. Tombol aktif yang tersisa hanya untuk navigasi, membuka/menutup dialog informasi, menyaring metadata route, mengubah state tampilan lokal, dan membuka simulasi offline lokal.

Tidak ada RBAC atau pemeriksaan permission yang diklaim telah disahkan. Route/menu hanya mengatur tampilan. Manager tetap aplikasi terpisah, read-only tanpa ekspor maupun mutasi.

## 6. Hasil validasi

| Pemeriksaan | Hasil | Bukti / batas pemeriksaan |
|---|---|---|
| `npm run lint` | **PASS** | Dijalankan sebagai `npm.cmd run lint` karena PowerShell memblokir wrapper `npm.ps1`; exit code 0. ESLint selesai tanpa temuan. |
| `npm run build` | **PASS** | Dijalankan sebagai `npm.cmd run build`; Vite 8.3.8 membangun bundle produksi, exit code 0. |
| Seluruh 17 route registry | **PASS** | Assertion Node memeriksa 17 record, keunikan path, nomor baris 1–17, alias, 16 link shell, dan keberadaan `/merchants`, `/menus`, `/promotions`. Assertion membandingkan seluruh 17 nama persis dengan matrix. Pemeriksaan matcher React Router memastikan setiap path registry cocok dan path tak dikenal jatuh ke wildcard. |
| Login di luar shell | **PASS** | Assertion memastikan `inShell: false`; grup navigasi berisi 16 screen selain Login. |
| Route tidak dikenal | **PASS** | Assertion matcher dan inspeksi `AppRouter.jsx` memastikan wildcard merender `NotFoundPage`, bukan redirect dashboard. Tidak dilakukan browser click-through/runtime server. |
| Request jaringan di alur DEMO | **PASS** | Pemindaian sumber JS/JSX dan bundle produksi tidak menemukan primitive request atau konfigurasi API; helper/config API lama dan polyfill module-preload dihapus/dinonaktifkan. Tidak ada server/request eksternal yang dijalankan. |
| Aksi operasional | **PASS** | Inspeksi kontrol pada halaman/komponen hanya menemukan navigasi dan state UI lokal; halaman memberi notice aksi nonaktif dan tidak ada handler mutasi. |
| Label DEMO dan jumlah screen | **PASS** | Label DEMO terlihat pada shell dan seluruh state simulasi; pemindaian tidak menemukan label inventaris 14 screen yang lama. Dashboard menampilkan “17 screen”. |
| Automated test runner | **TIDAK TERSEDIA** | `package.json` tidak mendefinisikan script `test`; tidak ada test runner baru dipasang. Assertion route dijalankan sebagai pemeriksaan ad hoc, bukan automated test suite. |

## 7. Temuan yang belum terselesaikan

- Semua screen selain Dashboard dan Login tetap berupa foundation stub; tidak ada fitur domain yang diimplementasikan pada Phase 5B.
- Alias row matrix dan ID literal Stitch memang berbeda menurut addendum; dokumen sumber tetap memiliki lompatan nomor literal. Registry mempertahankan perbedaan tersebut tanpa membuat ID baru.
- `DESIGN_ADMIN.md` masih berstatus draft dan menyimpan isi historis palet hijau yang bertentangan dengan Design Freeze. Dalam batas perubahan fase ini dokumen acuan tersebut tidak diubah; source Admin terus memakai token Burnished Amber.
- Keputusan teknis/permission, aturan operasional Merchant/Menu/Makanan/Kirim dan Promo, serta keputusan refund/void/sengketa yang ditandai `NEEDS OWNER APPROVAL` tetap menjadi gate. Phase 5B tidak mengubah statusnya.
- File template lama seperti `src/App.css`, `src/index.css`, serta asset React/Vite masih ada tetapi tidak menjadi sumber style/asset aktif melalui entry point saat ini. Pembersihan tidak diperlukan untuk kriteria fondasi ini.

## 8. Rekomendasi Phase 5C

Lanjutkan ke shell dan state DEMO yang konsisten untuk 17 route: header/breadcrumb, navigasi keyboard/responsif, empty/error/loading/forbidden lokal, dan fixture metadata saja. Tetapkan strategi QA route/state tanpa mengklaim authorization. Screen domain tetap read-only atau gated, memakai data dummy tanpa PII, dengan label DEMO persisten. Jangan menghubungkan API/backend/database atau mengaktifkan aksi operasional sampai keputusan teknis dan permission yang relevan ditetapkan melalui proses proyek.

## 9. File yang diubah

- `FrontEnd/Admin/src/routes/adminRoutes.js`
- `FrontEnd/Admin/src/routes/AppRouter.jsx`
- `FrontEnd/Admin/src/pages/AdminDashboardPage.jsx`
- `FrontEnd/Admin/src/pages/AdminFoundationPage.jsx`
- `FrontEnd/Admin/src/pages/AdminLoginPage.jsx`
- `FrontEnd/Admin/src/components/WebShell.jsx`
- `FrontEnd/Admin/src/components/StateViews.jsx`
- `FrontEnd/Admin/vite.config.js`
- `FrontEnd/Admin/src/styles/base.css`
- `FrontEnd/Admin/src/demo/adminDemoFixtures.js`
- `FrontEnd/Admin/README.md`
- Dihapus: `FrontEnd/Admin/src/api/client.js`, `FrontEnd/Admin/src/config/env.js`, `FrontEnd/Admin/.env.example`
- `documentation/ADMIN_PHASE_5B_FOUNDATION_RECONCILIATION_REPORT.md`


> **Catatan kebijakan Phase 6F-A (13 Desember 2026):** temuan Manager tanpa ekspor dalam audit ini merekam keadaan pada tanggal laporan. Kebijakan ekspor CSV bersyarat terbaru tercatat di documentation/MANAGER_CSV_EXPORT_POLICY.md; implementasi tetap memerlukan permission dan seluruh prasyarat data/gate.
