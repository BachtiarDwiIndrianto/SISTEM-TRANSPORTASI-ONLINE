# OJEK ONLINE — Admin Phase 5G Final QA & Closure Report

**Target:** `FrontEnd/Admin`  
**Tanggal:** 12 Desember 2026  
**Baseline:** Phase 5A–5F  
**Design:** Urban Prestige — Burnished Amber  
**Mode:** DEMO only  
**Status:** Selesai untuk review; QA browser dan viewport belum terverifikasi.

## 1. Ringkasan akhir Admin

Source Admin memuat 17 screen sesuai urutan dan route pada `FEATURE_TO_SCREEN_MATRIX_FINAL.md` serta `src/routes/adminRoutes.js`. Login berada di luar shell. Screen monitoring dan gated memakai fixture lokal dan kontrol lokal. Tidak ada route resmi yang diubah atau fitur domain baru yang ditambahkan.

`npm.cmd run lint` dan `npm.cmd run build` berhasil pada source saat ini. Browser aktual tidak dapat dijalankan: Chrome dan Edge headless berhenti sebelum merender halaman dengan `GPU process isn't usable` (exit code `-1073741790`). Maka hasil browser lama Phase 5E/5F tidak dianggap sebagai bukti QA Phase 5G.

## 2. Inventaris 17 screen dan route

Alias Matrix adalah nomor baris traceability. ID Stitch literal dicantumkan terpisah; Dashboard tidak memiliki ID Stitch literal `ADM-001`.

| # / Alias Matrix | Nama screen Matrix | ID Stitch | Route resmi | Shell |
|---|---|---|---|---|
| ADM-01 | Dashboard Operasional Admin | — | `/dashboard` | Ya |
| ADM-02 | Login Admin | ADM-001 | `/login` | Tidak |
| ADM-03 | Daftar Pelanggan | ADM-003 | `/customers` | Ya |
| ADM-04 | Detail & Status Pelanggan | ADM-004 | `/customers/:userId` | Ya |
| ADM-05 | Antrean Verifikasi & Driver | ADM-005 | `/drivers` | Ya |
| ADM-06 | Verifikasi Dokumen & Kendaraan | ADM-006 | `/drivers/:driverId` | Ya |
| ADM-07 | Daftar Pemesanan & Perjalanan | ADM-007 | `/orders` | Ya |
| ADM-08 | Detail Pemesanan & Pelacakan | ADM-008 | `/orders/:orderId` | Ya |
| ADM-09 | Laporan Operasional Admin | ADM-009 | `/reports` | Ya |
| ADM-10 | Daftar Pembayaran Tunai | ADM-010 | `/payments` | Ya |
| ADM-11 | Layanan & Tarif (Gated) | ADM-011 | `/services-pricing` | Ya |
| ADM-12 | Antrean Keluhan (TD-21) | ADM-012 | `/complaints` | Ya |
| ADM-13 | Notifikasi Admin | ADM-013 | `/notifications` | Ya |
| ADM-14 | Profil & Sesi Admin | ADM-014 | `/profile` | Ya |
| ADM-15 | Manajemen Merchant | ADM-015 | `/merchants` | Ya |
| ADM-16 | Manajemen Menu Makanan | ADM-016 | `/menus` | Ya |
| ADM-17 | Pengelolaan Promo | ADM-017 | `/promotions` | Ya |

Pemeriksaan statis mencocokkan 17 entri route registry dengan matrix. Tiga route detail memiliki parameter dan sample path. `/` mengalihkan ke dashboard; wildcard memberi halaman tidak ditemukan. Nama pendek navigasi merupakan label menu; judul halaman sesuai screen. Tidak ada perubahan route.

## 3. Hasil audit desain

- Token source memakai navy `#162B4D`, amber `#B45309`/`#D97706`, latar hangat `#FAF8F5`, permukaan putih, Outfit/Plus Jakarta Sans, radius bertingkat, serta warna status semantik. Arah ini konsisten dengan Urban Prestige — Burnished Amber.
- CSS menyediakan focus-visible, reduced motion, breakpoint shell 1023 px, penyesuaian layar sempit, dan wrapper tabel dengan scroll internal. Komposisi membedakan ringkasan, daftar, detail, profil, dan gate; tidak ditemukan chart atau KPI bisnis tambahan dalam audit source.
- Login dirender tanpa `WebShell`; halaman shell mencakup main, navigasi, breadcrumb, dan label DEMO pada source.
- Rendering visual desktop/tablet/mobile belum diperiksa karena browser gagal start. Pemeriksaan token/CSS tidak membuktikan hasil visual aktual.
- `DESIGN_ADMIN.md` masih menyimpan palet hijau/abu dingin historis yang tidak selaras dengan Design Freeze. Konflik ini telah dicatat di Phase 5A dan tetap perlu sinkronisasi dokumentasi.

## 4. Hasil audit fungsional

- `AppRouter.jsx` memetakan dashboard, login, 15 screen lain, serta tiga route parameter. Pemeriksaan ini bersifat statis; direct-load seluruh route runtime belum diverifikasi pada Phase 5G.
- Source menunjukkan pencarian/filter lokal pada daftar, status baca notifikasi lokal, preferensi profil sementara, modal detail, navigasi daftar ke detail fixture, dan submit login yang membersihkan isian serta menyatakan autentikasi belum tersedia.
- Kontrol bersifat navigasi, filter, state UI lokal, dialog informasi, atau simulasi dengan label DEMO. Tidak ada handler source untuk keputusan verifikasi, perubahan tarif, penyelesaian keluhan, aktivasi promo, atau mutasi pembayaran.
- Perilaku runtime filter, modal, route parameter, state kosong, dan navigasi belum diuji browser dalam fase ini.

## 5. Hasil aksesibilitas

- `index.html` memiliki `lang="id"`, viewport, dan judul dokumen. Source menyediakan heading halaman, landmark `main`, label form terhubung, label navigasi/kontrol, dan role dialog/status yang sesuai pada komponen terkait.
- Modal dan drawer menangani Escape dan pemulihan fokus di source; `RouteFocusManager` memfokuskan heading saat pathname berubah. CSS menyediakan `:focus-visible`.
- Inspeksi ini bukan audit WCAG atau pengujian teknologi bantu. Urutan tab, trap focus, nama aksesibel hasil render, dan pemulihan fokus belum diverifikasi di browser Phase 5G.

## 6. Hasil responsivitas

Viewport target **1280×800, 1024×768, 768×1024, 390×844, dan 320×640** belum berhasil diukur untuk route mana pun. `scrollWidth`/`clientWidth`, clipping, keterbacaan, target sentuh, dan perilaku scroll tabel belum terverifikasi.

Chrome headless dan Edge headless sama-sama berhenti sebelum render dengan `GPU process isn't usable` / exit code `-1073741790`; endpoint Chrome DevTools juga tidak tersedia. Tidak ada klaim lulus viewport. CSS responsive dan containment tabel tersedia, tetapi bukan bukti bahwa halaman tidak overflow.

## 7. Hasil lint dan build

| Pemeriksaan | Hasil |
|---|---|
| `npm.cmd run lint` | **Lulus**, exit code 0, tanpa diagnostic ESLint. |
| `npm.cmd run build` | **Lulus**, Vite 8.3.8, 38 modul ditransformasi; JS 319.74 kB (gzip 96.11 kB), CSS 18.04 kB (gzip 3.81 kB). |

## 8. Hasil isolasi jaringan

- Source JS/JSX/CSS diperiksa untuk `fetch`, `XMLHttpRequest`, `WebSocket`, `EventSource`, `sendBeacon`, Axios, dan URL eksternal; tidak ditemukan primitive request aplikasi pada source yang diperiksa.
- Bundle produksi dibuat. Pemindaian tekstual bundle minified menghasilkan kecocokan generik yang tidak bisa diperlakukan sebagai bukti request aktual; pemeriksaan runtime DevTools dan request eksternal tidak selesai karena browser gagal start.
- Status isolasi source: tidak ada client API/request yang teridentifikasi. Status request browser: **belum terverifikasi**. Tidak ada backend, API, database, payment gateway, GPS, atau layanan eksternal yang diaktifkan Phase 5G.
- Fixture memakai ID `DEMO-` dan tetap sintetis. Tidak ada data orang/transaksi nyata. Tarif, formula, dan komisi tetap `BELUM DITETAPKAN`.

## 9. Status decision gate terkait Admin

Phase 5G tidak membuka atau memutuskan gate. Status mengikuti baseline 5F dan rekonsiliasi requirement.

| Area | Status |
|---|---|
| Autentikasi, sesi, keamanan akun, provisioning Admin | Belum tersedia/ditetapkan; login demonstrasi. |
| RBAC dan permission granular (TD-29; D-16 menurut baseline) | Belum ditetapkan/diimplementasikan; UI tidak melakukan enforcement. |
| Tarif, formula, pembulatan, komisi (TD-11, D-25, CR001-TBD-02, TD-15/D-17) | `BELUM DITETAPKAN`; screen gated dan read-only. |
| Keluhan (TD-21, D-24, TD-29) | Workflow, status resmi, SLA, lampiran, audit, dan permission belum ditetapkan. |
| Merchant/Menu dan lifecycle/harga/aktivasi (CR001-TBD-01/-02/-08 sampai -11 serta TD terkait) | Tetap terbuka; fixture bukan katalog atau status operasional. |
| Promo dan aturan/redemption (CR001-TBD-07/-08, TD-29) | Kelayakan, manfaat, periode, kuota, stacking, reversal, dan permission belum ditetapkan. |
| Pembayaran/refund/void | Monitoring kas baca-saja; tidak ada pelunasan/refund/void. Gate kebijakan tetap berlaku. |
| Dokumen privat, tracking/lokasi, audit log, storage/retensi | Tidak diaktifkan; keputusan teknis terkait tetap di luar Phase 5. |

Status ini bukan persetujuan atau keputusan baru.

## 10. Daftar temuan tersisa

1. **QA browser/viewport belum lengkap.** Chrome/Edge headless tidak start pada lingkungan ini. Runtime route, console, request, keyboard, modal/fokus, dan seluruh viewport perlu diuji ulang dalam browser yang berjalan sebelum kelulusan runtime/visual dapat dinyatakan.
2. **Dokumentasi desain historis tidak seragam.** `DESIGN_ADMIN.md` masih menyimpan palet lama yang tidak sesuai Design Freeze Burnished Amber.
3. **Belum ada test suite browser permanen.** Package Admin menyediakan lint/build/dev/preview saja.

Tidak ada perubahan source aplikasi pada Phase 5G. Temuan yang tidak dapat diperbaiki tanpa browser atau sinkronisasi keputusan dokumentasi dicatat di atas.

## 11. Batasan aplikasi Admin

- DEMO lokal berbasis fixture sintetis; tidak tersambung backend/API/database/provider eksternal.
- Autentikasi, sesi, keamanan akun, dan enforcement RBAC/permission sungguhan tidak tersedia.
- Monitoring/gated read-only; status, hitungan, notifikasi, preferensi, dan simulasi offline lokal/sementara.
- Dokumen privat dan koordinat/GPS aktual tidak tersedia. Tarif, formula, komisi, harga resmi, lifecycle Merchant/Menu, workflow keluhan, dan aturan Promo yang belum diputus tetap `BELUM DITETAPKAN`.
- Laporan ini bukan sertifikasi aksesibilitas formal dan tidak menyatakan QA browser lulus.

## 12. Pernyataan status penutupan Phase 5

**Phase 5G selesai untuk ditinjau dengan temuan terbuka pada §10.** Konsistensi source route dan nama 17 screen telah diaudit; lint dan build berhasil; batas DEMO dan decision gate tetap dijaga. QA visual, responsivitas, aksesibilitas runtime, console, dan request browser belum dapat diklaim sampai browser berhasil dijalankan dan temuan dokumentasi ditinjau.

Phase 5 berhenti pada laporan ini. Phase 6 belum dimulai.
