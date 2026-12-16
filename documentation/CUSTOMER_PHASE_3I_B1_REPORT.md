# Laporan Customer Phase 3I-B1 — Home Active Order Aggregation

Tanggal: 10 Desember 2026  
Target: `FrontEnd/pelanggan`  
Temuan: M-03 Phase 3H

## Akar masalah

Home sebelumnya membaca satu `RideController` dan, ketika belum ada order Ride, memakai `DemoHomeRepository` untuk menampilkan order contoh statis Ojek ber-ID `draft-001`, lengkap dengan nama Driver dan ETA contoh. Order Makanan dan Kirim tidak ikut dihitung. Tampilan simulasi itu dapat memberi kesan bahwa pelanggan memiliki order yang sebenarnya tidak pernah dibuat.

## Mekanisme agregasi empat layanan

`HomeActiveOrderAggregator` menggabungkan order dari controller yang digunakan oleh alur pelanggan:

- Ride controller menyumbang Ojek dan Mobil.
- Food controller menyumbang Makanan.co
- Delivery controller menyumbang Kirim Barang.

Setiap hasil menyertakan ID, layanan, label status dari model order, ikon, waktu pembuatan, dan route status untuk order tersebut. Hasil diurutkan dari order terbaru ke terlama; jika waktunya sama, urutan layanan dan ID menjadi pemecah seri yang stabil. Tidak ada tarif atau status baru yang dibuat.

Home menghitung agregasi langsung saat build, dengan membaca `RideScope`, `FoodScope`, dan `DeliveryScope`. Ketiganya adalah `InheritedNotifier`, sehingga perubahan status dari controller membangun ulang Home tanpa restart. Data lokasi, layanan, promo, dan alamat contoh pada `DemoHomeRepository` tetap terpisah dari daftar order.

## Definisi status aktif

| Layanan | Status aktif menurut model yang ada | Status yang dikecualikan |
|---|---|---|
| Ojek / Mobil | `searchingDriver`, `driverAssigned`, `driverArriving`, `inTrip` melalui `RideOrderStatus.isActive` | `draft`, `completed`, `cancelled`, `driverNotFound` |
| Makanan | `received`, `preparing`, `onTheWay`; status selain terminal | `completed` melalui `FoodOrderStatus.isTerminal` |
| Kirim Barang | `submitted`, `courierAssigned`, `pickedUp`, `onTheWay`; status selain terminal | `arrived` melalui `DeliveryOrderStatus.isTerminal` |

Route Ride mengikuti status (`searching`, `pickup`, atau `in-trip`); Makanan menuju `/food/orders/:orderId`, Kirim menuju `/delivery/orders/:orderId`.

## Perilaku beberapa order aktif

Home menampilkan seluruh order aktif sebagai kartu terpisah, terbaru lebih dahulu. Label jumlah, misalnya “2 pesanan aktif”, dan akses “Lihat Aktivitas” tetap terlihat. Tidak ada order aktif yang digantikan oleh satu pilihan tersembunyi.

Jika agregat kosong, Home menampilkan “Belum ada pesanan aktif” dengan keterangan bahwa order berjalan dari semua layanan akan muncul di sana. Tombol mengarah ke Aktivitas. Banner contoh, ETA rekaan, dan Driver statis tidak lagi ditampilkan atau diproduksi.

## File yang diperiksa dan diubah

Pemeriksaan mencakup status dan controller Ride/Food/Delivery, Home repository dan snapshot, provider scope, route resmi, serta test auth/Home dan reset logout Phase 3I-A2.

File kode/test yang diubah:

- `FrontEnd/pelanggan/lib/core/state/customer_session_controller.dart` — menghapus state/toggle `includeActiveOrder` yang hanya mengendalikan order contoh.
- `FrontEnd/pelanggan/lib/features/home/customer_home_screen.dart`
- `FrontEnd/pelanggan/lib/features/home/data/demo_home_repository.dart`
- `FrontEnd/pelanggan/lib/features/home/data/home_active_order_aggregator.dart` (baru)
- `FrontEnd/pelanggan/lib/features/home/models/home_active_order.dart` (baru)
- `FrontEnd/pelanggan/lib/features/home/models/home_models.dart`
- `FrontEnd/pelanggan/test/phase_3c_auth_home_test.dart`
- `FrontEnd/pelanggan/test/phase_3c_responsive_layout_test.dart`
- `FrontEnd/pelanggan/test/phase_3i_a2_session_test.dart`
- `FrontEnd/pelanggan/test/phase_3i_b1_home_orders_test.dart` (baru)
- `documentation/CUSTOMER_PHASE_3I_B1_REPORT.md`

## Test dan validasi

Test baru mencakup kartu aktif Ojek dan Mobil, Makanan, Kirim, navigasi ke status masing-masing, empty state tanpa order palsu, order selesai/dibatalkan/tiba yang tidak dianggap aktif, pembaruan status di Home, daftar multi-order beserta jumlah/akses Aktivitas, dan hasil agregasi kosong setelah reset logout. Test lama yang mengharapkan banner statis kini memeriksa empty state yang jujur; test tersebut tetap dijalankan.

Test Phase 3I-A2 untuk logout juga memeriksa agregator memakai controller yang sama setelah logout dan memperoleh daftar kosong.

- `flutter analyze`: **No issues found**.
- `flutter test`: **All tests passed — 106 test**.
- Suite masih mencetak peringatan tap lama pada “Daftar 27 Layar” di viewport 320×480 (L-06 Phase 3H). Test lulus dan area tersebut tidak diubah pada tahap ini.
- Build APK/Web tidak dijalankan.

## Inventory dan cakupan tersisa

Inventory tetap **27 screen unik** dengan 27 path dan 27 nama route unik. Tidak ada screen atau route baru.

M-03 ditangani. M-04 (pemakaian alamat tersimpan/favorit dalam alur pemesanan) dan temuan Low Phase 3H belum dikerjakan. Aturan pembayaran, tarif, database, backend, dan integrasi eksternal tidak diubah; seluruh order tetap DEMO lokal.
