# Laporan Customer Phase 3G — Aktivitas dan Akun

**Status:** Implementasi tersedia; validasi teknis utama lulus. Seluruh data Aktivitas, Akun, alamat, pengaduan, dan notifikasi pada tahap ini adalah DEMO lokal di memori aplikasi.

## 1. Ringkasan audit

- Feature-to-Screen Matrix menetapkan 27 screen produksi Customer. Phase 3G hanya mengisi screen yang sudah ada: Aktivitas (8), Akun (9), Detail Pesanan & Transaksi (12), Bantuan & Keluhan (13), dan Notifikasi (15).
- Tidak ada screen, route produksi, atau entri inventory baru. `CustomerRoutes.inventory` tetap 27 dan diuji tetap unik.
- Audit awal menemukan screen 8, 9, 12, 13, dan 15 masih berupa placeholder/fondasi. Belum ada model riwayat terpadu, penyimpanan alamat, pengaturan akun, form pengaduan, atau daftar notifikasi lokal.
- Data pesanan yang ada sudah dimiliki controller masing-masing layanan: `RideController` (Ojek & Mobil), `FoodController` (Makanan), `DeliveryController` (Kirim), dan `PaymentController` (pembayaran demo). Phase 3G tidak menduplikasi order dan tidak menulis balik ke controller tersebut.
- Baseline sebelum perubahan: `flutter analyze` bersih dan 75/75 test lulus. Baseline itu dipertahankan; tidak ada test lama yang dihapus atau dilemahkan.
- Desain mengikuti `DESIGN_FREEZE_FINAL.md` dan implementasi Urban Prestige (Burnished Amber) yang sudah ada, bukan teks "Playful Urban Mobility" pada `DESIGN_PELANGGAN.md` §29.1 yang bertentangan dengan freeze.

## 2. Screen dan route yang digunakan

Screen berikut sudah tercantum dalam inventory resmi Customer:
`
| No. | Screen resmi | Route | Perubahan |
|---:|---|---|---|
| 8 | Pelanggan: Aktivitas - OJEK ONLINE | `/activity` | Placeholder diganti UI Aktivitas |
| 9 | Pelanggan: Akun - OJEK ONLINE | `/account` | Placeholder diganti UI Akun |
| 12 | Pelanggan: Detail Pesanan & Transaksi - OJEK ONLINE | `/activity/:orderId` | Placeholder diganti detail lintas layanan |
| 13 | Pelanggan: Bantuan & Keluhan - OJEK ONLINE | `/help` (opsional `?orderId=`) | Placeholder diganti pusat bantuan dan pengaduan |
| 15 | Pelanggan: Notifikasi - OJEK ONLINE | `/notifications` | Placeholder diganti daftar notifikasi lokal |

Catatan route:

- Detail Aktivitas memakai parameter path `orderId`; ID tidak dikenal menampilkan keadaan "Pesanan demo tidak ditemukan" dengan aksi kembali, bukan membuat data palsu.
- Bantuan menerima query `orderId` opsional dari tombol "Ajukan Pengaduan" pada detail. Penautan ini hanya menyimpan referensi order pada pengaduan demo.
- Notifikasi, Bantuan, dan Detail dibuka dari Aktivitas/Akun melalui `push`; kembali tetap mempertahankan state lokal controller.
- Tidak ada route produksi baru. Route `/help?orderId=` tetap route `/help` yang sudah ada.

## 3. File yang ditambahkan dan diubah

### File baru

| File | Isi |
|---|---|
| `FrontEnd/pelanggan/lib/features/activity/models/activity_models.dart` | Enum layanan/status/filter, `ActivityEntry`, `ActivityDetail`, formatter rupiah/tanggal |
| `FrontEnd/pelanggan/lib/features/activity/data/activity_aggregator.dart` | Proyeksi baca-saja dari order Ojek, Mobil, Makanan, dan Kirim |
| `FrontEnd/pelanggan/lib/features/activity/presentation/activity_screen.dart` | UI Aktivitas: tab Pesanan/Transaksi, filter, banner pesanan aktif, empty state |
| `FrontEnd/pelanggan/lib/features/activity/presentation/activity_detail_screen.dart` | UI Detail Pesanan & Transaksi untuk empat layanan |
| `FrontEnd/pelanggan/lib/features/account/models/account_models.dart` | `SavedAddress`, notifikasi, pengaduan, preferensi, validasi |
| `FrontEnd/pelanggan/lib/features/account/data/demo_account_repository.dart` | Seed alamat/notifikasi demo, clock, ID lokal |
| `FrontEnd/pelanggan/lib/features/account/state/account_controller.dart` | State akun: CRUD alamat, favorit, pengaduan, notifikasi, preferensi |
| `FrontEnd/pelanggan/lib/features/account/state/account_scope.dart` | InheritedNotifier untuk `CustomerAccountController` |
| `FrontEnd/pelanggan/lib/features/account/presentation/account_screen.dart` | UI Akun: profil, pengaturan, alamat, favorit, tautan bantuan/notifikasi, logout |
| `FrontEnd/pelanggan/lib/features/help/presentation/help_center_screen.dart` | UI Bantuan: FAQ demo, form pengaduan, daftar dan simulasi status |
| `FrontEnd/pelanggan/lib/features/notifications/presentation/notifications_screen.dart` | UI Notifikasi: daftar, tandai dibaca, tandai semua dibaca |
| `FrontEnd/pelanggan/test/phase_3g_customer_activity_account_test.dart` | 14 test Phase 3G |

### File yang diubah

| File | Perubahan |
|---|---|
| `FrontEnd/pelanggan/lib/app.dart` | Menerima/memiliki `CustomerAccountController`, menyediakan `CustomerAccountScope`, dispose controller |
| `FrontEnd/pelanggan/lib/core/router/app_router.dart` | Mengarahkan `/activity`, `/activity/:orderId`, `/account`, `/help`, `/notifications` ke screen baru; menghapus cabang `showBottomNav` yang tidak terpakai |
| `FrontEnd/pelanggan/lib/core/state/customer_session_controller.dart` | Menambah `updateDemoProfile` (nama & telepon) yang hanya mengubah state lokal |
| `FrontEnd/pelanggan/lib/core/widgets/app_inputs.dart` | `AppTextField` menerima `maxLines`/`minLines` untuk isi pengaduan |

Domain Driver, Admin, Manager, Backend, dan database tidak disentuh.

## 4. Fitur yang tersedia

### 4.1 Aktivitas dan riwayat

- Tab **Pesanan** memuat seluruh order lokal dari empat layanan; tab **Transaksi** memuat order yang sudah selesai. Pengelompokan ini adalah aturan tampilan DEMO, bukan definisi bisnis resmi.
- Riwayat digabung dari Ojek, Mobil, Makanan, dan Kirim Barang, diurutkan terbaru lebih dulu. Order dengan waktu sama mempertahankan urutan sumber agar hasil stabil.
- Filter layanan: Semua, Ojek, Mobil, Makanan, Kirim. Filter status: Semua, Aktif, Selesai, Dibatalkan (termasuk gagal).
- Banner "Pesanan aktif" menampilkan order berjalan pertama dan dapat membuka pelacakan yang sudah ada sesuai status Ojek/Mobil, atau status Makanan/Kirim.
- Empty state jujur: "Belum ada pesanan" saat memang tidak ada data, dan "Tidak ada data yang cocok" saat filter tidak menghasilkan apa pun. Tab Transaksi memakai "Belum ada transaksi".
- Badge notifikasi belum dibaca tampil pada AppBar Aktivitas dan Akun.
- Tarik-untuk-menyegarkan hanya membangun ulang proyeksi lokal; tidak memanggil backend.

### 4.2 Detail pesanan dan transaksi

- Satu layar menangani empat layanan dengan baris info, rincian jumlah, status pembayaran demo, dan catatan batas data.
- Ojek/Mobil: rute, jarak demo, driver demo bila ada, alasan batal, rincian biaya dasar/jarak/layanan, diskon promo, dan total setelah diskon.
- Makanan: merchant, alamat antar, item, catatan, subtotal, diskon, dan total demo di luar ongkir.
- Kirim: alamat jemput/tujuan, penerima, barang, status bukti serah; tanpa tarif karena tarif Kirim belum ditetapkan.
- ID pesanan dapat disalin. Tombol "Buka Status Pembayaran (Demo)" hanya muncul untuk order selesai dengan jumlah positif, dan memakai route pembayaran yang sudah ada. Tombol pengaduan membawa `orderId` ke halaman Bantuan.

### 4.3 Profil, pengaturan, dan akun

- Kartu profil menampilkan nama, telepon, dan label akun demo. Edit profil dibatasi nama dan nomor telepon dengan validasi lokal yang sudah ada.
- Preferensi lokal: pembaruan pesanan, info promo, dan pembaruan pengaduan. Switch hanya menyimpan preferensi tampilan; tidak mengaktifkan push notification.
- Logout memakai dialog konfirmasi dan `logoutDemo` yang sudah ada; tidak ada sesi server.
- Tautan ke Bantuan & Keluhan dan Notifikasi tersedia dari Akun.

### 4.4 Alamat tersimpan dan tujuan favorit

- Dua alamat demo awal: "Rumah" (favorit) dan "Kantor", keduanya berlabel `(Demo)`.
- Tambah, ubah, dan hapus alamat dengan validasi label minimal 2 karakter dan alamat minimal 5 karakter.
- Favorit dapat ditandai/dilepas dari daftar alamat. Bagian "Tujuan favorit (Demo)" menampilkan alamat berfavorit dan dapat dikosongkan.
- Perubahan hanya di memori aplikasi; tidak ada geocoding, service area, atau penyimpanan permanen.

### 4.5 Bantuan, pengaduan, dan status penanganan

- Pusat bantuan berisi jawaban singkat untuk topik pesanan/riwayat, pembayaran, dan kirim barang, dengan penanda bahwa kanal resmi dan SLA belum ditetapkan.
- Form pengaduan: kategori (Pesanan, Pembayaran, Driver, Aplikasi, Lainnya), isi minimal 10 karakter, dan order terkait opsional.
- Pengaduan baru berstatus "Diterima (Demo)" dan muncul di riwayat pengaduan.
- Aksi "Simulasikan status berikutnya (Demo)" memajukan `Diterima → Diproses → Selesai`. Status "Selesai" tidak dapat dimajukan lagi. Ini simulasi lokal, bukan alur penanganan resmi.
- Jika preferensi pembaruan pengaduan aktif, pengaduan baru dan perubahan status menghasilkan notifikasi lokal.

### 4.6 Notifikasi lokal

- Daftar notifikasi awal berisi satu pesan sistem "Mode DEMO aktif" yang belum dibaca.
- Notifikasi memiliki kategori Pesanan, Pembayaran, Promo, Pengaduan, dan Sistem.
- Notifikasi dapat ditandai dibaca satu per satu atau semua sekaligus; jumlah belum dibaca tampil di Akun dan Aktivitas.
- Tidak ada push notification, FCM, penjadwalan, atau pengiriman dari server.

## 5. Alur dan batas simulasi DEMO

- **Tanpa backend:** tidak ada API profil, alamat, pengaduan, notifikasi, atau riwayat yang dipanggil. Tidak ada perubahan Backend/database.
- **Tanpa persistensi:** seluruh state akun, alamat, favorit, pengaduan, preferensi, dan notifikasi hilang saat aplikasi ditutup. Data seed hanya ilustrasi UI.
- **Riwayat baca-saja:** Aktivitas tidak membuat, membatalkan, menyelesaikan, atau membayar order. Status dan nominal berasal dari controller pemilik order.
- **Tidak mengarang transaksi:** tidak ada order contoh tambahan yang dibuat untuk memenuhi riwayat. Riwayat kosong tetap kosong dan menampilkan empty state.
- **Tidak mengarang tarif:** nominal Kirim tidak dibuat. Makanan memakai total demo yang sudah ada dan menegaskan ongkir/pajak belum ditetapkan. Nominal Ojek/Mobil berasal dari fare demo dan promo lokal.
- **Pembayaran:** detail hanya menautkan ke layar pembayaran demo yang sudah ada. Status pembayaran baru terlihat setelah percobaan pembayaran teregistrasi pada `PaymentController`; tidak ada klaim pelunasan nyata.
- **Pengaduan:** tidak ada tiket server, email, WhatsApp, atau SLA. Status hanya berubah lewat aksi simulasi pengguna.
- **Notifikasi:** hanya state lokal. Preferensi tidak mengubah perilaku sistem operasi.
- **OJEK Wallet:** tidak diimplementasikan; tetap di luar scope dan dialokasikan ke Phase 8.

## 6. Test dan validasi aktual

Perintah dijalankan di `FrontEnd/pelanggan`:

| Pemeriksaan | Hasil |
|---|---|
| `flutter analyze` | Lulus; `No issues found!` |
| `flutter test` | Lulus; **89/89 test** |
| Test Phase 3G baru | Lulus; **14/14 test** |
| `flutter build apk --debug` | Tidak dijalankan pada Phase 3G (menunggu review hasil test) |
| `flutter build web` | Tidak dijalankan pada Phase 3G (menunggu review hasil test) |

Cakupan 14 test Phase 3G:

| Grup | Test | Cakupan |
|---|---|---|
| Activity projection | four services map to entries sorted newest first | Empat layanan masuk proyeksi dan urutan terbaru |
| Activity projection | status and service filters narrow entries without dropping data | Filter status/layanan tidak menghilangkan data sumber |
| Activity projection | detail supports every service and unknown IDs | Detail empat layanan dan ID tidak dikenal |
| Activity projection | rupiah formatter keeps demo amounts readable | Format Rupiah |
| Account controller | address CRUD validates and toggles favorites | Validasi, tambah/ubah/hapus, favorit |
| Account controller | complaint validation, lifecycle, preferences, and notifications | Validasi pengaduan, status, preferensi, notifikasi |
| Activity screen | empty Pesanan and Transaksi tabs show honest demo copy | Empty state jujur |
| Activity screen | history renders all four services from local controllers | Render riwayat empat layanan |
| Activity screen | detail route shows order information and missing state | Detail route dan order hilang |
| Account and support screens | account screen edits settings and favorites locally | Edit pengaturan dan favorit |
| Account and support screens | help form records a demo complaint and advances status | Form pengaduan dan status |
| Account and support screens | notifications mark read and mark all read | Baca satu/semua notifikasi |
| Routes and responsive layout | inventory remains 27 unique production screens | Inventory tetap 27 unik |
| Routes and responsive layout | Phase 3G screens have no overflow at 320x640 | Tidak ada overflow pada 320x640 |

Catatan validasi:

- Tidak ada test lama yang dihapus atau dilemahkan. Baseline 75 test bertambah menjadi 89 test.
- Suite responsive Phase 3C masih menampilkan warning non-fatal saat mencoba tap teks "Daftar 27 Layar" yang tidak menerima hit test pada salah satu ukuran layar. Suite tetap lulus; warning ini sudah ada sebelumnya dan dicatat untuk Phase 3I.
- Analyze dan test bukan validasi visual manual. Tidak ada klaim bahwa tampilan sudah diperiksa manual pada perangkat fisik.
- Build APK/Web sengaja belum dijalankan sampai hasil test ditinjau.

## 7. NEEDS CLARIFICATION

- **Definisi Transaksi:** saat ini tab Transaksi hanya memuat order selesai. Apakah transaksi harus mencakup pembayaran gagal/tertunda atau order aktif yang sudah dibayar belum ditetapkan.
- **Kanal dan SLA pengaduan:** kanal resmi, jam layanan, SLA, bukti pendukung, eskalasi, penutupan, dan siapa yang berwenang mengubah status belum ditetapkan.
- **Siklus status pengaduan:** `Diterima → Diproses → Selesai` adalah simulasi. Status resmi, alasan penolakan, dan komunikasi ke pelanggan belum diputuskan.
- **Model alamat:** geocoding, service area, alamat default, batas jumlah alamat, dan apakah favorit sama dengan alamat tersimpan belum ditetapkan.
- **Persistensi akun:** apakah profil, alamat, favorit, preferensi, pengaduan, dan notifikasi harus bertahan lokal, tersinkron ke backend, atau keduanya.
- **Notifikasi:** provider push, izin OS, deep link, riwayat server, dan aturan retensi belum ditetapkan. Preferensi saat ini hanya kosmetik.
- **Data profil:** hanya nama dan telepon yang dapat diubah. Email, foto, verifikasi identitas, dan penghapusan akun belum ditentukan.
- **Retensi dan privasi:** masa simpan riwayat/pengaduan, hak hapus data, dan kewajiban privasi belum ditetapkan.
- **Nominal Makanan/Kirim:** ongkir, pajak, dan tarif Kirim masih NEEDS CLARIFICATION; layar tidak boleh dianggap menampilkan harga resmi.
- **Pembayaran dari riwayat:** perilaku resmi saat order selesai namun belum dibayar, termasuk retry dan status akhir, mengikuti keputusan pembayaran yang masih terbuka.

## 8. Inventory, scope, dan status akhir

- Inventory resmi Customer tetap **27 screen**. Phase 3G memakai nomor 8, 9, 12, 13, dan 15 yang sudah ada; tidak ada screen atau route produksi baru.
- Fitur Aktivitas, Detail, Akun, Alamat/Favorit, Bantuan/Pengaduan, dan Notifikasi tersedia sebagai DEMO lokal tanpa backend.
- Driver, Admin, Manager, Backend, database, dan OJEK Wallet tidak diubah. Phase 8 tetap tidak diimplementasikan.
- Desain Urban Prestige dipertahankan; tidak ada perubahan tema atau token visual.
- Status akhir: **Phase 3G — implementasi tersedia dan validasi teknis utama lulus (analyze bersih, 89/89 test).** Build APK/Web belum dijalankan dan menunggu review. Aturan bisnis serta integrasi produksi yang masih terbuka tetap menjadi NEEDS CLARIFICATION dan tidak dianggap disetujui oleh simulasi ini.
