# Admin Phase 5D - Login, Profile & Notifications Report

**Target:** `FrontEnd/Admin`  
**Design:** Urban Prestige - Burnished Amber  
**Mode:** DEMO only  
**Design read:** ENERGY 2 / RHYTHM 2 / MOTION 1. Navy anchors the Admin shell and primary actions; amber marks DEMO and status details. The pages vary between a focused login form, a filtered list, and account information groups. Motion remains limited to existing short shell/control transitions.  
**Status:** Selesai untuk review

## 1. Ringkasan perubahan

Phase 5D mengisi screen Login Admin, Notifikasi Admin, serta Profil & Sesi Admin dengan tampilan dan interaksi lokal. `/login` tetap di luar shell; dua screen lainnya memakai shell Phase 5C. Registry resmi tidak diubah dan tetap berisi 17 route. Tidak ada dependency, backend, API, autentikasi, sesi nyata, atau integrasi eksternal yang ditambahkan.

## 2. Screen dan route

| Screen | Route | Shell | Hasil |
|---|---|---|---|
| Login Admin | `/login` | Tidak | Form demonstrasi dengan keterangan autentikasi belum tersedia. Submit tidak mengautentikasi, tidak berpindah route, dan mengosongkan field. |
| Notifikasi Admin | `/notifications` | Ya | Daftar fixture lokal, filter kategori/status, serta aksi tandai dibaca lokal. |
| Profil & Sesi Admin | `/profile` | Ya | Informasi profil contoh, preferensi tampilan sementara, dan keterangan sesi/keamanan DEMO. |

Pemeriksaan source registry menemukan **17 route resmi**. Path dan definisi route tidak diubah.

## 3. Komponen dan fixture

- Menggunakan `WebShell`, `StatusBadge`, `GatedNotice`, `EmptyState`, dan `NoResultsState` dari Phase 5C.
- Fixture baru ditambahkan pada `src/demo/adminDemoFixtures.js`: tiga notifikasi generik dan satu profil Admin DEMO. Isinya tidak memuat data pribadi atau peristiwa operasional nyata.
- Screen baru berada di `src/pages/AdminNotificationsPage.jsx` dan `src/pages/AdminProfilePage.jsx`. Form login berada di `src/pages/AdminLoginPage.jsx`.
- Gaya memakai token Burnished Amber pada `src/styles/tokens.css` dan komponen dasar `src/styles/base.css`. Tidak ada palet hijau lama atau asset dekoratif baru.

## 4. Interaksi dan batasan DEMO

- **Login:** email dan kata sandi hanya tampil sebagai field; browser tidak mengirim atau memeriksa nilainya. Submit mencegah perilaku default, membersihkan kedua field, menampilkan status DEMO, dan tetap di `/login`. Tidak ada penyimpanan kredensial, autentikasi, token, cookie autentikasi, maupun sesi.
- **Notifikasi:** filter kategori dan status serta tombol tandai dibaca hanya mengubah state halaman. Label kategori, waktu relatif, dan status baca ditandai DEMO. Tidak ada push notification atau koneksi eksternal.
- **Profil:** informasi akun merupakan fixture; pilihan kepadatan dan tampilan notifikasi hanya mengubah state lokal halaman. Tidak ada perubahan profil/password, logout autentikasi, atau manajemen sesi. Keamanan akun dan RBAC dinyatakan belum tersedia.
- Empty state terhubung ke kondisi fixture kosong; no-results state tampil ketika filter tidak menemukan hasil. Fixture Phase 5D saat ini berisi tiga item, sehingga kondisi empty tidak aktif pada pemuatan normal.
- Perubahan state tidak dipersistenkan dan akan kembali ke fixture ketika halaman dimuat ulang.

## 5. Hasil lint dan build

- `npm.cmd run lint` — **lulus**, exit code 0.
- `npm.cmd run build` — **lulus**, Vite 8.3.8; menghasilkan bundle produksi.
- Tidak ada dependency yang ditambahkan.

## 6. Hasil QA route, keyboard, dan aksesibilitas

Pemeriksaan dilakukan dengan preview lokal Vite dan Chrome headless melalui CDP. Ini pemeriksaan browser ad hoc, bukan test suite permanen atau audit WCAG formal.

- `/login`, `/notifications`, dan `/profile` memuat heading yang benar serta label DEMO. Login tidak menampilkan shell; dua route lainnya memakai shell.
- Login tetap berada di `/login` setelah submit, field email dan kata sandi kosong kembali, dan pesan menyatakan autentikasi tidak tersedia.
- Filter kategori menyaring daftar menjadi satu fixture kategori Akun. Kombinasi filter yang tidak cocok menampilkan no-results state. Tombol tandai dibaca memperbarui status lokal dan mengurangi jumlah tombol aksi.
- Pada login, urutan Tab mencapai email, kata sandi, lalu tombol submit; focus ring terhitung `solid`. Tombol notifikasi dapat dicapai dengan Tab dan menjalankan aksi memakai Enter. Checkbox profil berubah memakai Space.
- Setiap route memiliki satu landmark `main` dan satu `h1`; pemeriksaan menemukan nol kontrol tanpa nama aksesibel dan nol ID duplikat. Label DEMO tetap terlihat pada ketiga route.
- Kombinasi token teks utama/sekunder pada putih, teks primer putih pada navy, serta badge info, warning, dan amber pada latarnya masing-masing memiliki rasio kontras terhitung 5.02:1 atau lebih.
- Empty state tersedia pada cabang kondisi fixture kosong, tetapi tidak dapat dipicu dari UI karena fixture statis berisi item.

## 7. Hasil viewport

Browser diperiksa pada **1280×800**, **1024×768**, **768×1024**, **390×844**, dan **320×640** untuk ketiga route. Pada semua kombinasi, lebar scroll root sama dengan lebar client viewport; tidak terdeteksi overflow horizontal. Heading terlihat dan label DEMO tetap ada. Filter dan kartu profil menumpuk pada ukuran sempit.

## 8. Hasil pemeriksaan isolasi jaringan

- Pemindaian source dan JavaScript bundle produksi untuk `fetch`, `XMLHttpRequest`, `WebSocket`, `EventSource`, `sendBeacon`, dan Axios tidak menemukan primitive tersebut.
- Rekaman request browser saat membuka tiga route hanya memuat route preview `127.0.0.1:4174` dan asset JS/CSS dari origin yang sama. Request eksternal: **0**.
- Tidak ada backend, server API, atau layanan eksternal yang dihubungi selama pemeriksaan.

## 9. Temuan tersisa

- Tidak ada runner browser otomatis permanen dalam script package; pemeriksaan interaksi dan viewport dilakukan secara ad hoc di Chrome headless.
- Empty state notifikasi belum dapat dicapai lewat kontrol UI selama fixture lokal tersedia. Cabang empty akan dipakai bila sumber fixture memang kosong.
- Autentikasi, keamanan akun, RBAC, penyimpanan preferensi, dan manajemen sesi tetap belum tersedia sesuai batas Phase 5D.

## 10. Rekomendasi Phase 5E

1. Tentukan screen berikutnya melalui Feature-to-Screen Matrix dan gate produk sebelum implementasi.
2. Pertahankan fixture lokal berlabel DEMO dan larangan mutasi operasional sampai backend/API secara resmi masuk ke scope fase yang disetujui.
3. Pertimbangkan test browser regresi yang dipelihara bila strategi dan dependency testing disetujui; cakup route, keyboard, filter, dan viewport.
4. Lanjutkan konsistensi token, shell, dan state komponen Phase 5C pada screen berikutnya.

Rekomendasi ini hanya catatan untuk review; Phase 5E belum dimulai.
