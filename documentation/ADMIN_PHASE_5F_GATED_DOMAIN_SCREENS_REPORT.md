# Admin Phase 5F - Gated Domain Screens Report

**Target:** `FrontEnd/Admin`  
**Design:** Urban Prestige - Burnished Amber  
**Mode:** DEMO only  
**Design read:** ENERGY 2 / RHYTHM 2 / MOTION 1. Navy anchors the Admin shell and reading hierarchy. Amber marks DEMO records and unresolved gates. Each screen centers its list or decision boundary; motion remains limited to existing short transitions.  
**Status:** Selesai untuk review

## 1. Ringkasan perubahan

Lima screen gated Admin telah diisi dengan fixture sintetis, pencarian/filter lokal, tabel responsif, keterangan gate, dan detail informasi DEMO yang hanya dibaca. Semua nilai yang belum disahkan tetap berstatus `BELUM DITETAPKAN`. Tidak ada aksi operasional, koneksi jaringan, atau dependency baru.

Registry tetap berisi **17 route**. Tidak ada route ditambah, dihapus, atau diganti.

## 2. Daftar screen dan route

| Alias Matrix | Screen | Route |
|---|---|---|
| ADM-11 / ADM-011 | Layanan & Tarif | `/services-pricing` |
| ADM-12 / ADM-012 | Antrean Keluhan | `/complaints` |
| ADM-15 / ADM-015 | Manajemen Merchant | `/merchants` |
| ADM-16 / ADM-016 | Manajemen Menu Makanan | `/menus` |
| ADM-17 / ADM-017 | Pengelolaan Promo | `/promotions` |

Nama dan route mengikuti Feature-to-Screen Matrix serta registry Admin.

## 3. Komponen dan fixture

Fixture Phase 5F berada pada `src/demo/adminDemoFixtures.js`:

- `ADMIN_DEMO_SERVICES`: empat layanan resmi dengan status tarif, formula, dan komisi `BELUM DITETAPKAN`.
- `ADMIN_DEMO_COMPLAINTS`: ID contoh, kategori contoh, status contoh, dan ringkasan generik tanpa identitas pelapor.
- `ADMIN_DEMO_MERCHANTS`: dua merchant rekaan untuk layanan Makanan.
- `ADMIN_DEMO_MENUS`: tiga menu ilustratif yang menunjuk ke ID merchant fixture.
- `ADMIN_DEMO_PROMOTIONS`: dua promo ilustratif dengan referensi layanan/merchant dan enam aturan yang belum ditetapkan.

Screen menggunakan `WebShell`, `DataTable`, `FilterToolbar`, `StatusBadge`, `ModalDialog`, `GatedNotice`, `EmptyState`, `NoResultsState`, dan token Phase 5C–5E. Implementasi screen ada di `src/pages/AdminGatedDomainPages.jsx`.

## 4. Detail masing-masing screen

- **Layanan & Tarif:** menampilkan Ojek, Mobil, Makanan, dan Kirim Barang. Kolom nilai tarif, formula/komponen, dan komisi semuanya `BELUM DITETAPKAN`. Tidak ada tarif resmi, kalkulasi, simpan, atau terbitkan.
- **Antrean Keluhan:** menampilkan tiga ringkasan generik sintetis, kategori contoh, dan status contoh. Pencarian ID/kategori/ringkasan serta filter kategori dan status hanya mengubah daftar lokal. Penanganan belum terintegrasi.
- **Manajemen Merchant:** menampilkan nama fiktif, kategori Makanan contoh, dan status `BELUM DITETAPKAN`. Pencarian/filter lokal tersedia. Tombol informasi membuka detail fixture, bukan form pendaftaran atau verifikasi.
- **Manajemen Menu Makanan:** menampilkan nama, kategori, deskripsi, merchant terkait, dan harga ilustrasi. Contoh nominal diberi label `ILUSTRASI` dan `bukan harga resmi`. Pencarian dan filter merchant/kategori bersifat lokal.
- **Pengelolaan Promo:** menampilkan dua promo ilustratif dengan status operasional `BELUM DITETAPKAN`. Detail menyebut kelayakan, manfaat, periode, kuota, penggunaan bersamaan, dan penukaran, masing-masing `BELUM DITETAPKAN`. Tidak ada klaim promo aktif.

## 5. Konsistensi relasi Merchant, Menu, dan Promo

- Setiap `merchantId` pada menu merujuk ke fixture merchant yang tersedia. Merchant A mempunyai dua menu, Merchant B mempunyai satu menu.
- Promo Ojek merujuk ke fixture layanan Ojek tanpa merchant.
- Promo Makanan merujuk ke fixture layanan Makanan dan `DEMO-MERCHANT-001` yang sama dengan menu Merchant A.
- Filter dan detail modal menampilkan nama/ID dari relasi fixture tersebut; tidak ada merchant atau layanan yang dibuat oleh halaman secara terpisah.

## 6. Decision gate yang tetap terkunci

- **Tarif dan komisi:** TD-11, D-25, CR001-TBD-02, TD-15/D-17. Formula, komponen, nilai tarif, pembulatan, dan komisi tidak ditampilkan sebagai nilai final.
- **Keluhan:** TD-21, D-24, TD-29. Alur, kepemilikan, status resmi, SLA, lampiran, audit, dan permission belum aktif.
- **Merchant/Menu:** CR001-TBD-01, 02, 08 sampai 11 mencakup siklus/onboarding, harga Makanan/Kirim, interaksi pembayaran/integrasi, fase operasi, dan status order/peran merchant.
- **Promo:** CR001-TBD-07/08 dan TD-29. Kelayakan, manfaat, periode, kuota, stacking, redemption, reversal, payment interaction, serta permission belum ditetapkan.

Empat layanan dan scope Promo tercantum sebagai scope produk. Status scope tersebut tidak dianggap sebagai persetujuan lifecycle, tarif, aturan, permission, atau aktivasi.

## 7. Bukti tidak ada mutasi operasional

Pemeriksaan DOM seluruh 17 route tidak menemukan tombol bertuliskan aksi setujui/tolak, balas/selesaikan keluhan, ubah status, aktivasi Promo, terbitkan, hapus, simpan, ubah tarif, atau verifikasi. Tombol Phase 5F hanya membuka/tutup dialog informasi atau detail fixture. Form hanya menyediakan pencarian; `select` hanya memfilter tampilan. Tidak ada handler untuk mutasi merchant, menu, tarif, keluhan, atau promo.

## 8. Hasil lint dan build

- `npm.cmd run lint` - **lulus**, exit code 0.
- `npm.cmd run build` - **lulus**, Vite 8.3.8; 38 modul ditransformasi ke bundle produksi.
- Tidak ada dependency baru.

## 9. Hasil QA route dan interaksi

Pemeriksaan dilakukan memakai Vite preview lokal dan Chrome headless melalui CDP. QA ini ad hoc, bukan test suite permanen.

- Kelima route Phase 5F memuat heading yang sesuai, shell Admin, dan label DEMO.
- Seluruh 17 route registry dibuka langsung, termasuk tiga parameter detail. Setiap halaman menampilkan satu `main`, satu `h1`, dan DEMO.
- Pencarian layanan `Mobil` menyisakan satu fixture. Pencarian keluhan dan kategori `Pembayaran` menyaring ke fixture yang sesuai.
- Pencarian merchant dan filter kategori membedakan dua fixture; detail menampilkan ID merchant yang dipilih.
- Filter menu Merchant A menyisakan dua menu, sedangkan Merchant B menyisakan satu. Detail menunjukkan merchant relasi dan harga ilustratif.
- Pencarian Promo dan filter scope Makanan/Merchant A menyisakan fixture yang cocok. Detail menampilkan enam aturan plus status operasional sebagai `BELUM DITETAPKAN`; tidak ada klaim Promo aktif.
- Modal detail Merchant dioperasikan dengan Enter, ditutup dengan Escape, dan mengembalikan fokus ke tombol pemanggil.
- Tidak ada runtime exception pada sesi browser.

## 10. Hasil aksesibilitas dan viewport

- Pemeriksaan DOM menemukan nol kontrol tanpa nama aksesibel dan nol ID duplikat pada 17 route. Filter menggunakan label yang terhubung ke input/select; tabel memakai region scroll yang dapat menerima fokus.
- Select filter dapat dioperasikan dengan keyboard. Tombol detail dapat dijalankan dengan Enter. Dialog menutup dengan Escape.
- Seluruh 17 route diukur pada **1280×800**, **1024×768**, **768×1024**, **390×844**, dan **320×640**, sebanyak 85 kombinasi. Tidak ada overflow horizontal tingkat halaman; tabel lebar tetap menggulir di dalam wrapper.
- Ini pemeriksaan aksesibilitas dasar, bukan audit WCAG formal.

## 11. Hasil isolasi jaringan

- Source dan bundle produksi dipindai untuk `fetch`, `XMLHttpRequest`, `WebSocket`, `EventSource`, `sendBeacon`, serta Axios; tidak ditemukan.
- Rekaman browser hanya meminta route preview dan asset lokal `127.0.0.1:4176`. Request eksternal: **0**.
- Tidak ada backend, database, server API, atau layanan eksternal yang dipakai.

## 12. Regresi Phase 5C–5E

- Semua 17 route tetap terdaftar dan memuat halaman yang sesuai. Shell sidebar, breadcrumb, dan label DEMO tetap hadir.
- Drawer shell pada mobile membuka dengan fokus pada tombol Tutup, menutup dengan Escape, lalu mengembalikan fokus ke Menu.
- Login tetap di luar shell; submit demo membersihkan field, tetap di `/login`, dan tidak mengautentikasi.
- Notifikasi mempertahankan filter kategori dan aksi tandai dibaca lokal. Profil tetap mempertahankan preferensi tampilan sementara.
- Dashboard, daftar/detail pelanggan, driver, pesanan, laporan, pembayaran, serta lima screen Phase 5F tetap dapat dibuka. Detail parameter menggunakan fixture lokal yang sesuai.

## 13. Temuan tersisa dan rekomendasi Phase 5G

- Decision gate bisnis dan teknis tetap terbuka sesuai dokumentasi. Screen ini hanya mengomunikasikan status, bukan menyelesaikan gate.
- QA browser belum menjadi test suite yang dipelihara dalam package.
- Menu dan promo menggunakan angka/harga contoh yang berlabel ilustrasi. Nilai tersebut tidak dapat dipakai sebagai harga atau aturan operasional.

Rekomendasi Phase 5G:

1. Tinjau dan putuskan gate tarif, komisi, keluhan, Merchant/Menu, Promo, lifecycle, serta permission melalui pemilik keputusan terkait.
2. Jika Phase 5G disetujui, pertahankan 17 route resmi dan tentukan apakah cakupannya read-only atau mutasi berdasarkan keputusan formal.
3. Pertimbangkan browser test permanen untuk route, relasi fixture, filter, keyboard, serta viewport sebelum integrasi data apa pun.

Phase 5G belum dimulai. Rekomendasi menunggu review laporan Phase 5F.
