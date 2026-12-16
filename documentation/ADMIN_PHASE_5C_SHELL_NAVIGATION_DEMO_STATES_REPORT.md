# Admin Phase 5C — Shell, Navigation & DEMO States Report

**Target:** `FrontEnd/Admin`  
**Design:** Urban Prestige — Burnished Amber  
**Mode:** DEMO only  
**Status:** Shell foundation ready for Phase 5D domain page work

## 1. Ringkasan perubahan

Shell Admin menyediakan identitas aplikasi, status DEMO, breadcrumb, judul halaman yang menerima fokus setelah navigasi, pengelompokan sidebar, sidebar desktop yang dapat diciutkan, dan drawer navigasi mobile. Route tidak dikenal tetap menampilkan halaman not-found. Login tetap berada di luar shell.

Sistem state lokal reusable mencakup loading, empty, no results, error, offline/stale, forbidden, gated, dan success lokal. Semuanya bersumber dari metadata/fixture lokal, diberi label DEMO, dan tidak melakukan request. State success hanya menyatakan pratinjau UI tersedia; tidak menyatakan operasi atau transaksi berhasil.

Perubahan hanya menyentuh source Admin; tidak ada dependency baru. Laporan ini berada di `documentation/` sesuai output yang diminta.

## 2. Kondisi shell dan navigasi

- Sidebar desktop mengelompokkan halaman menjadi **Operasional**, **Keuangan & Layanan**, serta **Sistem**. Grup hanya memuat route resmi dalam matriks.
- Active route diberi `aria-current="page"` dan penanda visual.
- Breadcrumb dan identitas Admin tampil pada header shell; route change memindahkan fokus ke judul `h1`.
- Drawer mobile memakai dialog berlabel, fokus awal pada tombol tutup, perangkap Tab/Shift+Tab, penutupan Escape, dan pengembalian fokus ke tombol Menu.
- Tautan dan tombol memiliki nama aksesibel; fokus keyboard terlihat. Area tabel dapat menerima fokus dan menggulir horizontal secara internal pada layar sempit.
- `/login` menggunakan layout tersendiri di luar shell. Path tidak dikenal menampilkan halaman not-found, bukan dashboard.
- Tombol navigasi header Notifikasi dan Profil merujuk ke route yang memang ada pada inventaris.

## 3. Pemetaan 17 screen dan route

Alias pada kolom pertama mengikuti nomor baris Admin di Feature-to-Screen Matrix. ID literal Stitch dicantumkan terpisah; alias `ADM-01` sampai `ADM-17` adalah alias rekonsiliasi, bukan ID desain baru. Dashboard tidak mencantumkan ID literal Stitch.

| Baris / alias Matrix | ID literal Stitch | Nama screen resmi | Route | Shell |
|---|---|---|---|---|
| 1 / ADM-01 | — | Dashboard Operasional Admin — OJEK ONLINE | `/dashboard` | Ya |
| 2 / ADM-02 | ADM-001 | Login Admin | `/login` | Tidak |
| 3 / ADM-03 | ADM-003 | Daftar Pelanggan | `/customers` | Ya |
| 4 / ADM-04 | ADM-004 | Detail & Status Pelanggan | `/customers/:userId` | Ya |
| 5 / ADM-05 | ADM-005 | Antrean Verifikasi & Driver | `/drivers` | Ya |
| 6 / ADM-06 | ADM-006 | Verifikasi Dokumen & Kendaraan | `/drivers/:driverId` | Ya |
| 7 / ADM-07 | ADM-007 | Daftar Pemesanan & Perjalanan | `/orders` | Ya |
| 8 / ADM-08 | ADM-008 | Detail Pemesanan & Pelacakan | `/orders/:orderId` | Ya |
| 9 / ADM-09 | ADM-009 | Laporan Operasional Admin | `/reports` | Ya |
| 10 / ADM-10 | ADM-010 | Daftar Pembayaran Tunai | `/payments` | Ya |
| 11 / ADM-11 | ADM-011 | Layanan & Tarif (Gated) | `/services-pricing` | Ya |
| 12 / ADM-12 | ADM-012 | Antrean Keluhan (TD-21) | `/complaints` | Ya |
| 13 / ADM-13 | ADM-013 | Notifikasi Admin | `/notifications` | Ya |
| 14 / ADM-14 | ADM-014 | Profil & Sesi Admin | `/profile` | Ya |
| 15 / ADM-15 | ADM-015 | Manajemen Merchant | `/merchants` | Ya |
| 16 / ADM-16 | ADM-016 | Manajemen Menu Makanan | `/menus` | Ya |
| 17 / ADM-17 | ADM-017 | Pengelolaan Promo | `/promotions` | Ya |

Rute parameter telah dicek menggunakan path contoh DEMO untuk pelanggan, driver, dan pemesanan. Sampel tidak merepresentasikan record nyata.

## 4. Implementasi DEMO state

Komponen reusable berada di `src/components/StateViews.jsx`; pemilih state lokal ada pada halaman fondasi Admin. Penjelasan membedakan:

- **Loading:** skeleton pratinjau lokal, bukan proses server.
- **Empty:** fixture tidak memiliki record; tidak sama dengan query tanpa hasil.
- **No results:** query metadata screen tidak menemukan kecocokan; tersedia reset lokal.
- **Error:** simulasi kondisi tampilan, bukan kegagalan request.
- **Offline/stale:** simulasi tanpa server dan tanpa cache/data operasional yang sebenarnya.
- **Forbidden:** contoh visual akses ditolak, tanpa identitas, sesi, role, atau permission sungguhan.
- **Gated:** fitur atau aksi tetap terkunci mengikuti decision gate proyek.
- **Success lokal:** hanya pratinjau antarmuka tampil; tidak ada transaksi atau mutasi.

Seluruh state menyebut DEMO pada badge/copy, memakai teks dan metadata lokal, serta tidak menampilkan data pelanggan, driver, order, atau transaksi. Aksi operasional create/update/delete/approve/publish/mark-paid/refund dan mutasi lain tidak tersedia. Filter dan tombol state hanya mengubah UI lokal.

## 5. Hasil pemeriksaan keyboard dan aksesibilitas

**Skrip browser lokal (headless Chrome/CDP, bukan test runner proyek):**

- Seluruh 17 route dimuat; judul screen yang diharapkan dan satu active navigation terdeteksi untuk route shell.
- Login tampil di luar shell; path acak menampilkan judul not-found.
- Drawer membuka sebagai dialog modal dengan fokus awal pada tombol Tutup. Shift+Tab dari elemen pertama berpindah ke elemen terakhir; Tab dari elemen terakhir kembali ke elemen pertama. Escape menutup drawer dan mengembalikan fokus ke Menu.
- Navigasi melalui keyboard ke route pelanggan berhasil; fokus route berpindah ke `h1` halaman.
- Pemeriksaan halaman menemukan satu landmark `main`, navigasi berlabel, tidak ada kontrol tanpa nama, dan tidak ada ID duplikat. Focus indicator tombol Menu terhitung `solid`.
- Delapan state DEMO tampil dengan live semantic role yang sesuai (`status` untuk informasi dan `alert` untuk error/forbidden), serta label DEMO.
- Tidak ada uncaught exception browser.

Tidak ada test runner otomatis di `package.json`; hasil di atas adalah pengujian browser ad hoc yang dijalankan lokal, bukan automated test suite permanen. Pengujian Enter khusus pada pemilih tombol state tidak dimasukkan sebagai hasil terverifikasi; interaksi pemilih telah diperiksa pada state melalui browser.

## 6. Hasil responsivitas

Pengukuran dilakukan di browser lokal pada lima viewport. `documentElement.scrollWidth` sama dengan lebar client viewport, sehingga shell tidak meluap horizontal. Pada lebar mobile, tabel mempertahankan layout melalui scrolling internal.

| Viewport | Client width | Scroll width shell/root | Tabel: lebar client / scroll | Navigasi |
|---|---:|---:|---:|---|
| 1280 × 800 | 1265 | 1265 | 975 / 975 | Sidebar desktop |
| 1024 × 768 | 1009 | 1009 | 719 / 719 | Sidebar desktop |
| 768 × 1024 | 753 | 753 | 719 / 719 | Tombol Menu / drawer |
| 390 × 844 | 375 | 375 | 341 / 560 | Tombol Menu / drawer; tabel scroll internal |
| 320 × 640 | 305 | 305 | 279 / 560 | Tombol Menu / drawer; tabel scroll internal |

Perbedaan 15 px antara viewport dan client width berasal dari scrollbar vertikal browser. Screenshot 1280, 390, dan 320 px diperiksa secara visual: kartu menumpuk pada mobile, teks tetap terbaca, dan tabel tidak memperlebar shell.

## 7. Bukti isolasi jaringan

- Source aplikasi Admin dipindai untuk `fetch`, XMLHttpRequest, WebSocket, EventSource, `sendBeacon`, dan Axios: tidak ditemukan.
- Bundle JavaScript produksi hasil build dipindai dengan daftar primitive yang sama: tidak ditemukan.
- Browser mencatat seluruh resource yang diminta berasal dari preview lokal `127.0.0.1:4174`; tidak tercatat request ke origin eksternal. Tidak ada backend yang dijalankan atau dihubungi.
- Hasil ini membuktikan tidak ada primitive/integrasi jaringan pada source dan bundle saat ini serta tidak ada request eksternal pada sesi QA lokal. Pemindaian statis sendiri bukan jaminan untuk semua perilaku browser di masa depan.

## 8. Hasil lint dan build

- `npm.cmd run lint` — **lulus**.
- `npm.cmd run build` — **lulus**, Vite 8.3.8; menghasilkan bundle produksi.
- Tidak ada dependency yang ditambahkan.
- Tidak ada test runner khusus pada script package; lint/build dan pemeriksaan browser dilaporkan terpisah.

## 9. Temuan tersisa

- Screen selain dashboard dan login masih berupa fondasi/stub route; halaman domain belum dibuat.
- Autentikasi, sesi, dan RBAC nyata belum ada dan tidak boleh disimpulkan dari menu/route.
- Gate bisnis dan izin operasional tetap mengikuti keputusan yang belum disahkan; state Forbidden/Gated hanya ilustrasi lokal.
- Tidak ada test runner browser permanen; QA browser dilakukan sebagai skrip lokal ad hoc.
- Viewport 320 px sudah bebas overflow shell, tetapi tabel memerlukan scroll internal untuk kolom di luar area tampak.
- Asset bawaan Vite yang tidak dipakai masih ada; tidak memengaruhi shell atau jaringan aplikasi.

## 10. Rekomendasi Phase 5D

1. Tetapkan satu halaman domain pertama berdasarkan prioritas produk dan keputusan gate, lalu implementasikan hanya dengan fixture lokal berlabel DEMO.
2. Gunakan shell, route registry, DataTable, FilterToolbar, ModalDialog, StatusBadge, dan state views yang tersedia; pertahankan semua mutasi operasional terkunci.
3. Perluas filter, tabel, detail, empty/error state sesuai Feature-to-Screen Matrix tanpa menambahkan KPI/chart atau data yang tidak ditetapkan.
4. Tambahkan pemeriksaan regresi route, keyboard, dan viewport bila strategi test runner disetujui; jangan menyebut route/menu sebagai authorization.
5. Pertahankan Manager sebagai aplikasi terpisah read-only dan jangan hubungkan Admin ke backend atau layanan eksternal pada fase DEMO.

