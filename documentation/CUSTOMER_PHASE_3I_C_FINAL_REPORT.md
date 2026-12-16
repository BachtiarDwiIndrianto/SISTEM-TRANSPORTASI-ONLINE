# Customer Phase 3I-C — Final UI Polish, Low Findings Remediation & Release QA

**Project:** OJEK ONLINE  
**Target:** `FrontEnd/pelanggan`  
**Mode:** DEMO lokal  
**Status:** Implementasi dan validasi selesai; menunggu review.

## Ringkasan

Seluruh temuan Low L-01 sampai L-08 telah ditangani tanpa menambah screen atau route. Integrasi alamat Phase 3I-B2 dipertahankan dan ditinjau pada kode terkini. Tab Transaksi kini mensyaratkan order selesai, nominal tersedia, dan pembayaran berstatus berhasil; status layanan dan pembayaran tetap terpisah. Kontrol uji Home dipindahkan ke bagian Fasilitas DEMO yang dapat dibuka saat diperlukan.

Semua data dan pembayaran tetap lokal DEMO. Tidak ada tarif Kirim, koordinat, geocoding, peta eksternal, pembayaran sungguhan, atau OJEK Wallet yang ditambahkan.

## L-01 sampai L-08

| ID | Status | Hasil |
|---|---|---|
| L-01 | Selesai | `ActivityEntry.isTransaction` hanya benar untuk order selesai dengan nominal dan `PaymentStatus.paid`. Order Kirim selesai tanpa nominal tetap ada di Pesanan dan tidak menjadi transaksi. Empty state Transaksi menjelaskan bahwa yang ditampilkan adalah pembayaran demo berhasil. |
| L-02 | Selesai | Aksi direktori di samping Pesanan Aktif dihapus. Kontrol simulasi, logout DEMO, dan direktori 27 layar tetap tersedia dalam expansion “Fasilitas DEMO”; directory sheet tetap dapat dipakai untuk navigasi. |
| L-03 | Selesai | Cabang `default` yang tak terjangkau pada screen builder tidak lagi membangun `CustomerFoundationScreen`; ia melempar `StateError` bila inventory memiliki screen tanpa builder. Daftar route tetap melalui `GoRouter`, termasuk penanganan lokasi yang tidak cocok bawaan router. Tidak ada route yang dihapus. |
| L-04 | Selesai | `resetDraft()` yang tak dipakai di Ride dan Delivery dihapus setelah pencarian referensi kode dan test. Reset demo seluruh controller tetap dipanggil `_logoutDemo()` dan tetap diuji lintas sesi. |
| L-05 | Selesai | Registrasi kedua dapat melengkapi order awal dengan `serviceCompleted` dan nominal positif ketika data awal belum lengkap. Nominal valid yang telah tercatat tidak ditimpa. Pencegahan attempt ganda, retry, sumber status payment, dan timeout digital 5 menit tetap dipertahankan. Test mencakup registrasi awal tanpa nominal lalu registrasi ulang dengan nominal valid. Tidak ada tarif Delivery. |
| L-06 | Selesai | Test directory pada setiap viewport menggulir ke fasilitas, membuka expansion, membuka sheet, menemukan target, menekannya, lalu memverifikasi Home tampil. Kasus 320×480 lulus tanpa peringatan hit-test pada run akhir. |
| L-07 | Selesai | `FoodOrder` tidak lagi memiliki status pembayaran duplikat. Field Ride yang sebelumnya bernama status pembayaran diganti menjadi `paymentHandoffStatus` karena hanya menandai apakah tahap pembayaran dibuka; status hasil pembayaran berada pada `PaymentController`. Delivery memang tidak mempunyai field status pembayaran. |
| L-08 | Selesai | CTA Makanan setelah pembayaran demo berhasil berubah menjadi status berhasil dan `onPressed` nonaktif. Riwayat dan detail pembayaran tetap tersedia di layar Payment. Test widget memverifikasi status, tombol nonaktif, dan status order tetap selesai. |

## Model dan integrasi alamat/favorit

Model aktual `SavedAddress` hanya menyediakan `id`, `label`, `address`, `isFavorite`, dan `isDemo`; tidak ada koordinat atau geocoding. Favorit yang didukung adalah flag pada alamat tersimpan sehingga mendukung favorit destinasi. Tidak ditemukan model atau flag favorit merchant, maka favorit merchant tidak dibuat dan belum dapat dipakai di Makanan.

`CustomerAccountController` menjadi sumber alamat bersama. `SavedAddressPicker` membaca controller tersebut dengan `AnimatedBuilder`, memfilter alamat kosong, menampilkan detail label/alamat, menyediakan empty state dan akses ke Akun, serta memperbarui pilihan setelah perubahan tanpa restart.

- **Ojek/Mobil:** picker terpisah untuk penjemputan, tujuan, dan tujuan favorit. Pilihan dipetakan ke field lokasi sesuai perannya. Alamat manual dan opsi tujuan yang ada tetap dapat digunakan.
- **Makanan:** picker alamat pengantaran mengisi field checkout dan draft Makanan.
- **Kirim:** picker terpisah mengisi alamat penjemputan dan tujuan; tidak memaksakan pola input satu field.
- **Home:** chip Rumah/Kantor hanya dibuat dari alamat Akun berlabel Rumah/Kantor yang memiliki teks alamat valid. Pemilihan mengirim objek alamat ke flow tujuan Ojek sehingga mengisi alamat tujuan, bukan hanya label. Tidak ada chip untuk alamat yang tidak valid.
- **Snapshot:** order Ride menyimpan nilai `RideLocation`; order Makanan menyimpan string alamat checkout; order Kirim menyimpan string pickup dan tujuan. Setelah order dibuat, perubahan atau penghapusan alamat sumber tidak mengubah field snapshot order.

## Final UI dan regresi

Review kode difokuskan pada seluruh 27 entry inventory dan layout/test responsif yang sudah ada. Token aplikasi tetap menggunakan baseline Design Freeze Urban Prestige (Deep Navy, Warm Off-White, Charcoal, Warm Amber dan token tipografi yang tersedia); identitas PLAYFUL URBAN MOBILITY tidak dihidupkan kembali. Tidak ada screen atau route baru.

Test suite meliputi autentikasi, route guard, ride, food, delivery, payment, promo, Aktivitas/Detail, Akun/alamat/favorit, keluhan/notifikasi, Home empat layanan, reset logout, dan inventory. Responsif Customer diuji pada 320×480, 320×640, 360×640, 400×689, dan 412×915. Test Food/Delivery tambahan juga memeriksa layout kecil. Seluruh `flutter test` akhir lulus: **119 test**.

## Validasi dan build

Perintah dijalankan dari `FrontEnd/pelanggan`.

| Perintah | Exit code | Hasil |
|---|---:|---|
| `flutter analyze` | 0 | No issues found. |
| `flutter test --reporter=expanded` | 0 | 119 test lulus; tidak ada test gagal. |
| `flutter build apk --debug` | 0 | Berhasil. APK: `FrontEnd/pelanggan/build/app/outputs/flutter-apk/app-debug.apk`, 175,545,379 bytes. |
| `flutter build web` | 0 | Berhasil. Output: `FrontEnd/pelanggan/build/web/`, total file 42,208,000 bytes. |

Peringatan nonfatal build: Gradle/JVM memberi peringatan akses native terbatas untuk `System.load`; build APK tetap berhasil. Build Web menyebut Wasm dry-run berhasil dan tree-shaking ikon Material/Cupertino; tidak ada error build.

## Perubahan dan file yang diperiksa

**Diubah pada Phase 3I-C:**

- `FrontEnd/pelanggan/lib/features/activity/models/activity_models.dart`
- `FrontEnd/pelanggan/lib/features/activity/data/activity_aggregator.dart`
- `FrontEnd/pelanggan/lib/features/activity/presentation/activity_screen.dart`
- `FrontEnd/pelanggan/lib/features/payment/state/payment_controller.dart`
- `FrontEnd/pelanggan/lib/features/food/models/food_models.dart`
- `FrontEnd/pelanggan/lib/features/food/state/food_controller.dart`
- `FrontEnd/pelanggan/lib/features/food/presentation/food_order_status_screen.dart`
- `FrontEnd/pelanggan/lib/features/ride/models/ride_models.dart`
- `FrontEnd/pelanggan/lib/features/ride/state/ride_controller.dart`
- `FrontEnd/pelanggan/lib/features/ride/presentation/ride_cancel_screen.dart`
- `FrontEnd/pelanggan/lib/features/delivery/state/delivery_controller.dart`
- `FrontEnd/pelanggan/lib/features/home/customer_home_screen.dart`
- `FrontEnd/pelanggan/lib/core/router/app_router.dart`
- `FrontEnd/pelanggan/test/widget_test.dart`
- `FrontEnd/pelanggan/test/phase_3c_responsive_layout_test.dart`
- `FrontEnd/pelanggan/test/phase_3d_ride_flow_test.dart`
- `FrontEnd/pelanggan/test/phase_3e_food_delivery_test.dart`
- `FrontEnd/pelanggan/test/phase_3f_payment_promo_test.dart`
- `FrontEnd/pelanggan/test/phase_3g_customer_activity_account_test.dart`
- `documentation/CUSTOMER_PHASE_3I_C_FINAL_REPORT.md`

**Laporan dan spesifikasi yang dibaca:** `CUSTOMER_PHASE_3H_AUDIT_REPORT.md`, laporan `CUSTOMER_PHASE_3I_A1`, `3I_A2`, `3I_B1`, `3I_B2`, serta Design Freeze. Kode yang ditinjau mencakup router/inventory, model dan controller Akun, `SavedAddressPicker`, flow Home, Ride, Makanan, Kirim, Payment, Aktivitas, dan logout.

## Reset sesi, inventory, dan batasan

Logout tetap memanggil reset Ride, Food, Delivery, Payment, Promo, dan Account sebelum mengakhiri sesi. Test Phase 3I-A2 tetap ada dan lulus; alamat serta favorit tidak dibawa ke sesi berikutnya. Inventory resmi tetap **27 screen unik**.

Keterbatasan tersisa yang diketahui: favorit merchant belum didukung model Akun; nominal/tarif Kirim belum ditetapkan sehingga pembayaran dan transaksi Kirim tetap tidak tersedia; lokasi, koordinat, dan geocoding memang tidak disediakan dalam DEMO. Temuan tersebut tidak diisi dengan data atau perilaku buatan.

**Kesiapan demonstrasi:** Customer App siap untuk demonstrasi lokal DEMO berdasarkan analyze, 119 regression test, build APK debug, dan build Web yang seluruhnya berhasil. Phase 3I-C dihentikan di sini untuk review; tidak ada pekerjaan Phase 4 dimulai.
