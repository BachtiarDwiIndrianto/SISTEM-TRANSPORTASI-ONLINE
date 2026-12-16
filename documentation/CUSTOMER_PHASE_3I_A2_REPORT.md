# Laporan Customer Phase 3I-A2 — Logout Reset & Auth Route Guard

Tanggal: 10 Desember 2026  
Target: `FrontEnd/pelanggan`  
Ruang lingkup: M-01 dan M-02, sesi DEMO lokal

## 1. Temuan dan akar masalah

**M-01:** `PelangganApp` memiliki controller lintas fitur yang hidup sepanjang aplikasi, tetapi `CustomerSessionController.logoutDemo()` hanya membersihkan profil dan sebagian state Home. Reset yang tersedia untuk Ride, Food, Delivery, dan Account tidak dipanggil oleh tombol logout. Payment dan Promo belum memiliki reset. Reset Account yang ada juga memulihkan alamat dan notifikasi seed, sehingga keduanya tetap terlihat setelah logout.

**M-02:** GoRouter membangun seluruh route inventory tanpa memeriksa sesi. Karena itu URL terlindungi dapat dibuka langsung tanpa autentikasi. Flow OTP DEMO sudah membuat sesi lokal, tetapi router tidak mengamati perubahan status sesi.

## 2. File yang diperiksa dan diubah

Pemeriksaan mencakup `lib/app.dart`, seluruh route di `lib/core/router/customer_routes.dart` dan `app_router.dart`, `CustomerSessionController` dan scope-nya, auth repository, controller/reset dan scope seluruh fitur, serta layar logout, login, bantuan, akun, dan notifikasi. Repository katalog, merchant/menu, pembayaran, promo, dan akun juga diperiksa untuk membedakan seed statis dari state sesi.

File kode/test yang diubah:

- `FrontEnd/pelanggan/lib/app.dart`
- `FrontEnd/pelanggan/lib/core/router/app_router.dart`
- `FrontEnd/pelanggan/lib/core/router/customer_routes.dart`
- `FrontEnd/pelanggan/lib/core/state/customer_session_controller.dart`
- `FrontEnd/pelanggan/lib/core/state/customer_session_scope.dart`
- `FrontEnd/pelanggan/lib/features/account/presentation/account_screen.dart`
- `FrontEnd/pelanggan/lib/features/account/state/account_controller.dart`
- `FrontEnd/pelanggan/lib/features/auth/presentation/login_otp_screen.dart`
- `FrontEnd/pelanggan/lib/features/delivery/state/delivery_controller.dart`
- `FrontEnd/pelanggan/lib/features/food/state/food_controller.dart`
- `FrontEnd/pelanggan/lib/features/home/customer_home_screen.dart`
- `FrontEnd/pelanggan/lib/features/payment/state/payment_controller.dart`
- `FrontEnd/pelanggan/lib/features/promo/state/promo_controller.dart`
- `FrontEnd/pelanggan/lib/features/ride/state/ride_controller.dart`
- `FrontEnd/pelanggan/test/widget_test.dart`
- `FrontEnd/pelanggan/test/phase_3f_payment_promo_test.dart`
- `FrontEnd/pelanggan/test/phase_3g_customer_activity_account_test.dart`
- `FrontEnd/pelanggan/test/phase_3i_a2_session_test.dart` (baru)
- `documentation/CUSTOMER_PHASE_3I_A2_REPORT.md`

## 3. Mekanisme reset saat logout

Kedua aksi logout Pelanggan kini menggunakan callback logout pada `CustomerSessionScope`. Callback tunggal milik `PelangganApp` memanggil metode reset setiap controller, lalu mengakhiri sesi pada repository autentikasi DEMO. Notifikasi perubahan sesi membuat router berpindah ke Login. Redirect saat logout tidak menyimpan route sebelumnya untuk login berikutnya.

Reset menginvalidasi operasi async yang sedang berjalan pada Home, Ride, Food, dan Delivery agar hasil yang terlambat tidak mengisi ulang state setelah logout. Timer percobaan pembayaran dibatalkan sebelum data pembayaran dihapus. Reset tidak menghapus data katalog, merchant, menu, atau konfigurasi repository.

## 4. State yang berhasil dibersihkan

- **Sesi dan Home:** profil/sesi autentikasi DEMO, nomor dan nama OTP sementara, challenge OTP, status autentikasi/loading/error, lokasi demo, snapshot/error/loading Home, flag pesanan aktif demo, dan flag offline.
- **Ojek/Mobil:** semua order, draft jemput/tujuan, error, status submit/search; pencarian async lama diinvalidasi.
- **Makanan:** semua order, cart, alamat/catatan checkout, filter pencarian/kategori, error/loading dan cache merchant layar; repository katalog/menu statis tetap utuh dan dapat dimuat lagi.
- **Kirim:** semua order, draft alamat/penerima/barang dan error submit.
- **Pembayaran DEMO:** timer, order registrasi, percobaan, dan status percobaan.
- **Promo DEMO:** promo terpasang per order dan error validasi.
- **Akun:** alamat tersimpan dan favorit, keluhan beserta statusnya, notifikasi beserta status baca, preferensi, error dan pesan aksi.

Selesai login kembali dalam aplikasi yang sama diuji dengan controller yang sama: state di atas tetap kosong dan tidak kembali dari sesi sebelumnya. Saat proses aplikasi dibuat ulang, repository akun dapat menambahkan contoh alamat/notifikasi seed lokal seperti perilaku awalnya; data itu adalah seed baru, bukan data yang dipertahankan saat logout. Semua state tetap in-memory dan DEMO.

## 5. Route publik dan terlindungi

Hanya dua route inventory yang publik:

- Splash: `/splash`
- Login: `/auth/login`

25 route lain memerlukan sesi: `/home`; seluruh alur Ride (tujuan, konfirmasi, mencari driver, jemput, perjalanan, pembatalan, selesai); Aktivitas dan detail; Akun; Izin Lokasi; Bantuan & Keluhan; Notifikasi; Makanan (merchant, menu, checkout, status); Kirim (detail, konfirmasi, status); Promo; dan ketiga route pembayaran (QRIS, e-wallet, status).

Guard mencocokkan seluruh pola inventory termasuk parameter `orderId` dan `merchantId`. Test memeriksa klasifikasi 27 path serta path/name yang unik.

## 6. Redirect dan pemulihan tujuan

- Akses URL route terlindungi tanpa sesi dialihkan ke `/auth/login`.
- Tujuan awal lokal disimpan sebagai parameter `from`; setelah OTP DEMO berhasil, tujuan dipulihkan jika cocok dengan salah satu pola route terlindungi dalam inventory.
- Tujuan eksternal atau bukan route terlindungi tidak dipakai. Login normal tanpa tujuan kembali melanjutkan ke Izin Lokasi seperti sebelumnya.
- Saat sesi DEMO aktif, route terlindungi dapat dibuka langsung. Splash dan Login tetap dapat dibuka tanpa sesi.
- Tidak ada route atau screen baru.

## 7. Test regresi baru/perubahan

File `phase_3i_a2_session_test.dart` menambahkan lima test: klasifikasi seluruh inventory, deep link tanpa sesi dan pemulihan tujuan setelah login, akses publik Splash/Login, logout yang membersihkan state lintas fitur dan login ulang, serta akses route terlindungi saat sesi aktif. Test logout mengisi order empat layanan, percobaan pembayaran, promo, alamat/favorit, keluhan/status, notifikasi/status baca, dan state Home sebelum menekan aksi logout.

Test Account lama diperbarui agar reset mengharapkan alamat, favorit, notifikasi, dan keluhan kosong. Test route pembayaran/merchant/promo lama kini menyuplai sesi aktif karena halaman-halaman tersebut memang terlindungi; test perilaku pembayaran dan promo tetap dijalankan.

## 8. Hasil validasi

- `flutter analyze`: **No issues found**.
- `flutter test`: **All tests passed — 95 test**.
- Test responsif lama masih mencetak peringatan bahwa tap “Daftar 27 Layar” tidak mengenai target pada viewport 320×480 (L-06 Phase 3H). Test tetap lulus; temuan Low tersebut tidak diubah pada tahap ini.
- Build APK/Web tidak dijalankan.

## 9. Inventory

Inventory resmi tetap **27 screen unik**, dengan 27 path unik dan 27 nama route unik. Tidak ada route atau screen ditambah.

## 10. Temuan yang belum ditangani dan keterbatasan

- M-03: Home belum menggabungkan order aktif Makanan dan Kirim.
- M-04: alamat tersimpan/favorit belum dipakai langsung dalam alur pemesanan.
- Temuan Low Phase 3H tetap belum ditangani, termasuk L-06 yang menghasilkan peringatan test responsif.
- Autentikasi, penyimpanan order, dan semua reset tetap lokal dalam memori; tidak ada sesi atau data yang tersimpan di backend. Reset transaksi aktif yang asinkron dibatalkan secara logis, tetapi tidak menghubungi atau membatalkan layanan eksternal karena tidak ada integrasi eksternal.

Phase 3I-A2 berhenti di M-01 dan M-02. M-03/M-04 dan temuan Low tidak dikerjakan.
