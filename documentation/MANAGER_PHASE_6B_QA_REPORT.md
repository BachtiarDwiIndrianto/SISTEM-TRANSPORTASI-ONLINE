# Manager Phase 6B-QA Browser Runtime Verification Report

**Tanggal:** 12 Desember 2026  
**Target:** `FrontEnd/Manager`  
**Mode:** DEMO only  
**Browser:** Chrome normal, version `158.0.8127.108`  
**Preview:** `http://127.0.0.1:4173/`

## 1. Ringkasan

QA runtime dijalankan pada Chrome normal terhadap seluruh 9 route aktif dari registry di lima viewport. Semua route menampilkan satu `main`, satu heading utama yang menerima fokus setelah navigasi, dan shell yang sesuai; Login tetap di luar shell. Pengukuran lebar halaman tidak menunjukkan horizontal overflow. Tabel tetap di dalam scroll region pada viewport sempit.

Drawer diuji sebagai dialog, termasuk urutan fokus, Tab/Shift+Tab pada batas trap, Escape, pemulihan fokus, dan penutupan setelah navigasi. Search/filter lokal, reset, state kosong/loading/error/offline, dan route tidak dikenal juga diperiksa. Console error/runtime exception tidak ditemukan dan request yang diamati semuanya menuju preview lokal serta aset lokal.

Satu perubahan foundation dilakukan: `min-width: 0` pada sidebar agar keadaan ciut dapat memakai lebar token 72 px. Setelah build terbaru, QA desktop terdepan mengukur sidebar 72 px saat ciut dan 240 px setelah dipulihkan. Lint dan build lulus setelah perbaikan.

## 2. Hasil per route aktif

Setiap baris diperiksa pada kelima viewport yang tercantum pada Bagian 3.

| ID | Route | Heading dan fokus | Main landmark | Shell | Label input | Overflow halaman |
|---|---|---|---|---|---|---|
| MGR-002 | `/dashboard` | LULUS | LULUS | LULUS | LULUS | LULUS |
| MGR-001 | `/login` | LULUS | LULUS | LULUS: Login tanpa shell | LULUS: tidak ada input kredensial | LULUS |
| MGR-003 | `/analytics/operations` | LULUS | LULUS | LULUS | LULUS | LULUS |
| MGR-004 | `/analytics/drivers` | LULUS | LULUS | LULUS | LULUS | LULUS |
| MGR-005 | `/analytics/customers` | LULUS | LULUS | LULUS | LULUS | LULUS |
| MGR-006 | `/reports/revenue` | LULUS | LULUS | LULUS | LULUS | LULUS |
| MGR-007 | `/reports/company` | LULUS | LULUS | LULUS | LULUS | LULUS |
| MGR-008 | `/notifications` | LULUS | LULUS | LULUS | LULUS | LULUS |
| MGR-009 | `/profile` | LULUS | LULUS | LULUS | LULUS | LULUS |

MGR-010 tidak diuji sebagai route karena tetap rencana tanpa path dan bukan screen aktif. Route tak dikenal `/unknown-route` menampilkan heading “Halaman tidak ditemukan” di dalam shell.

## 3. Hasil lima viewport

Seluruh 9 route aktif dibuka langsung pada setiap viewport. Hasil berikut berdasarkan pengukuran `document.documentElement.scrollWidth`, `document.body.scrollWidth`, lebar viewport, serta lebar `.table-wrap`/tabel.

| Viewport | Route diperiksa | Horizontal overflow halaman | Tabel di area scroll internal |
|---|---:|---|---|
| 1280×800 | 9 | LULUS | LULUS; tidak diperlukan scroll horizontal pada lebar ini |
| 1024×768 | 9 | LULUS | LULUS; tidak diperlukan scroll horizontal pada lebar ini |
| 768×1024 | 9 | LULUS | LULUS; tidak diperlukan scroll horizontal pada lebar ini |
| 390×844 | 9 | LULUS | LULUS; tabel memiliki scroll internal |
| 320×640 | 9 | LULUS | LULUS; tabel memiliki scroll internal |

Pada 390 px dan 320 px, lebar region tabel sekitar 365 px dan 294 px, sedangkan lebar tabel 560 px. Scroll berada pada pembungkus tabel; lebar halaman tetap sama dengan viewport.

## 4. Sidebar, drawer, dan navigasi

- Sidebar desktop mulai pada 240 px. Setelah klik ciut, `aria-expanded=false` dan pengukuran browser terdepan menunjukkan 72 px. Klik pulihkan menghasilkan `aria-expanded=true` dan lebar 240 px.
- Pada 390×844, drawer terbuka dengan `role="dialog"`, `aria-modal="true"`, dan fokus awal pada tombol “Tutup menu navigasi”.
- Shift+Tab dari kontrol pertama berpindah ke tautan terakhir (`MGR-009`); Tab dari kontrol terakhir kembali ke tombol tutup.
- Escape menutup drawer dan mengembalikan fokus ke tombol pemicu. Memilih tautan sidebar juga menutup drawer.
- Setelah navigasi, fokus berpindah ke heading utama route baru.

**Batas metode keyboard:** event `Input.dispatchKeyEvent` dari Chrome DevTools tidak menghasilkan event DOM pada target tab dalam environment ini. Pengujian Tab, Shift+Tab, dan Escape karenanya dilakukan dengan `KeyboardEvent` yang didispatch pada `document` di tab Chrome, lalu perpindahan fokus dan state drawer diperiksa. Jalur handler dan focus management lolos; input fisik dari keyboard tidak diverifikasi secara independen.

## 5. Aksesibilitas dasar dan interaksi

- Semua route memiliki tepat satu landmark `main` dan satu heading `h1` pada `main`.
- Seluruh input yang ada memiliki label terhubung; halaman Login tidak meminta kredensial.
- Login tidak memuat sidebar; halaman shell memiliki landmark navigasi.
- Pencarian berlabel “Cari registry screen”; memasukkan `MGR-010` menyaring tabel lokal menjadi satu hasil. Reset mengosongkan kembali pencarian.
- State kosong tampil dengan heading; loading menggunakan `aria-busy="true"`; error menggunakan `role="alert"`; offline menggunakan `role="status"`.
- Kontrol simulasi state menggunakan `aria-pressed`; state tersebut hanya mengubah tampilan lokal.
- Tidak ada modal/confirmation dialog dalam pola UI Manager saat ini; tidak ada aksi bisnis yang memerlukan konfirmasi.

## 6. Console dan runtime exception

**LULUS.** Chrome DevTools Protocol memantau `Runtime.exceptionThrown`, `Runtime.consoleAPICalled` untuk level error/assert, dan entri error Log selama route/interaction dijalankan. Hasil: **0 console error/assert dan 0 runtime exception**.

## 7. Network dan isolasi DEMO

**LULUS untuk tab preview yang diuji.** `Network.requestWillBeSent` menunjukkan hanya request GET berikut pada origin lokal `http://127.0.0.1:4173`:

| URL/pola | Initiator |
|---|---|
| Dokumen route aktif (`/dashboard`, `/login`, `/analytics/*`, `/reports/*`, `/notifications`, `/profile`) dan `/unknown-route` | `other` |
| `/assets/index-Ixyq3gkx.js` | `parser` |
| `/assets/index-BjoM2vif.css` | `parser` |

**Request eksternal/backend teramati: 0.** Tidak terlihat request API, backend, layanan pihak ketiga, atau request mutasi pada tab Manager. Kesimpulan ini terbatas pada Network tab preview yang direkam selama pengujian, bukan tab browser lain.

## 8. Temuan, perbaikan, dan pengujian ulang

| Temuan | Tindakan | Status ulang |
|---|---|---|
| Sidebar menyatakan ciut tetapi ukuran flex minimum dapat menahannya pada lebar penuh | Tambahkan `min-width: 0` pada `.web-sidebar` | LULUS; Chrome terdepan mengukur 240 px → 72 px → 240 px |

Tidak ditemukan temuan lain yang memerlukan perubahan aplikasi. MGR-010 tetap belum memiliki route dan tidak diimplementasikan.

## 9. Lint dan build

| Pemeriksaan | Hasil |
|---|---|
| `npm.cmd run lint` | **LULUS**, exit code 0 |
| `npm.cmd run build` | **LULUS**, exit code 0; Vite 8.3.8, 34 modul ditransformasi |

Keduanya dijalankan setelah perubahan sidebar.

## 10. Bukti dan batas QA

Bukti yang tersedia berupa hasil pengukuran DOM/layout, state fokus, console/exception events, serta URL dan initiator request dari Chrome DevTools Protocol pada Chrome normal. Screenshot tidak diambil. Pemeriksaan ini mencakup route dan interaksi yang disebutkan; tidak menggantikan evaluasi visual manual atau pengujian perangkat fisik.

## 11. Kesimpulan

QA runtime seluruh route aktif dan lima viewport **LULUS** untuk heading, landmark, shell, overflow halaman, area scroll tabel, label input, filter/state lokal, serta navigasi/fokus drawer. Console bersih dan Network tab preview hanya menunjukkan request lokal. Pemeriksaan keyboard handler lulus melalui event DOM sintetis; input keyboard fisik masih belum diverifikasi secara independen.

Phase 6B-QA selesai. Berhenti di sini; Phase 6C tidak dimulai.
