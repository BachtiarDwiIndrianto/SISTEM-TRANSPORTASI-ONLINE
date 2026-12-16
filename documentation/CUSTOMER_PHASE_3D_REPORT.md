# Customer App Phase 3D Report — Ojek & Mobil Demo Flow

Status: selesai untuk lingkup demo lokal.
Aplikasi: `FrontEnd/pelanggan` (Flutter).
Tanggal: 9 Desember 2026.

Laporan ini hanya mencakup Phase 3D. Phase 3E (Activity/Activity Detail dan layar lain di luar Ojek/Mobil) tidak dikerjakan.

## 1. Ringkasan

Phase 3D membuat tujuh layar resmi Ojek/Mobil berfungsi end-to-end dengan state lokal:

1. Tentukan Tujuan
2. Pilih Layanan & Konfirmasi
3. Mencari Driver
4. Pelacakan Perjalanan
5. Perjalanan Berlangsung
6. Perjalanan Selesai
7. Konfirmasi Pembatalan

Semua data pesanan, Driver, tarif, dan lokasi adalah mock di memori aplikasi. Tidak ada backend, database, peta/GPS, matching Driver, pembayaran, atau layanan eksternal yang dipanggil.

## 2. Layar dan Rute yang Diimplementasikan

| ID | Nama resmi | Rute | File |
| --- | --- | --- | --- |
| CUS-03 | Pelanggan: Tentukan Tujuan - OJEK ONLINE | `/ride/destination` | `lib/features/ride/presentation/ride_destination_screen.dart` |
| CUS-04 | Pelanggan: Pilih Layanan & Konfirmasi - OJEK ONLINE | `/ride/confirm` | `lib/features/ride/presentation/ride_confirm_screen.dart` |
| CUS-05 | Pelanggan: Mencari Driver - OJEK ONLINE | `/ride/searching/:orderId` | `lib/features/ride/presentation/ride_searching_screen.dart` |
| CUS-06 | Pelanggan: Pelacakan Perjalanan - OJEK ONLINE | `/ride/pickup/:orderId` | `lib/features/ride/presentation/ride_pickup_screen.dart` |
| CUS-16 | Pelanggan: Perjalanan Berlangsung - OJEK ONLINE | `/ride/in-trip/:orderId` | `lib/features/ride/presentation/ride_in_trip_screen.dart` |
| CUS-07 | Pelanggan: Perjalanan Selesai - OJEK ONLINE | `/ride/completed/:orderId` | `lib/features/ride/presentation/ride_completed_screen.dart` |
| CUS-14 | Pelanggan: Konfirmasi Pembatalan - OJEK ONLINE | `/ride/cancel/:orderId` | `lib/features/ride/presentation/ride_cancel_screen.dart` |

Delapan layar lain tetap memakai `CustomerFoundationScreen` (placeholder), termasuk CUS-08 Aktivitas, CUS-12 Detail Pesanan & Transaksi, dan CUS-25/26/27 Pembayaran. Jumlah layar tetap 27 dan tidak ada rute baru di luar inventory resmi.

## 3. Fitur yang Selesai

### CUS-03 — Tentukan Tujuan
- Input titik jemput dan tujuan dengan validasi: wajib diisi, minimal 3 karakter, tujuan tidak boleh sama dengan titik jemput.
- Titik jemput terisi otomatis dari izin lokasi demo bila tersedia.
- Daftar tujuan demo, filter pencarian lokal, status loading, hasil kosong, dan simulasi error.
- Pilihan tujuan manual tetap tersedia.
- Service Ojek/Mobil dari Beranda diteruskan lewat query `?service=OJEK|MOBIL` dan disimpan ke draft.
- Tombol lanjut nonaktif sampai input valid; data draft disimpan ke `RideController`.

### CUS-04 — Pilih Layanan & Konfirmasi
- Ringkasan rute, pilihan Ojek/Mobil, dan estimasi biaya demo.
- Perubahan layanan langsung memperbarui estimasi dan service pesanan.
- Tombol pesan menampilkan loading dan guard double-submit.
- ID pesanan demo unik per pesanan (`OJK-DEMO-...` atau `MBL-DEMO-...`).
- Status awal pesanan `Mencari Driver`, status pembayaran `Belum dibayar`.
- Empty state bila rute belum lengkap, plus error state lokal.

### CUS-05 — Mencari Driver
- Simulasi pencarian lokal dengan delay pendek.
- Hasil ditemukan menampilkan Driver demo, kendaraan, plat, rating, dan tombol ke pelacakan.
- Hasil tidak ditemukan dan timeout punya tampilan berbeda.
- Pemulihan mengikuti desain: "Cari Driver Lagi", "Ganti Layanan", "Kembali ke Beranda"; tidak ada tombol batal pada status terminal ini.
- Tombol batal tersedia hanya saat pencarian masih berlangsung.

### CUS-06 — Pelacakan Perjalanan
- Menampilkan Driver demo, stub peta, ETA simulasi, dan ringkasan rute.
- Aksi eksplisit "Driver Tiba — Mulai Perjalanan (Demo)" memindahkan status ke `Dalam perjalanan`.
- Batal tersedia sebelum perjalanan dimulai dan selalu lewat layar konfirmasi.
- Empty/redirect state untuk pesanan tidak ada, sudah selesai, atau sudah dibatalkan.

### CUS-16 — Perjalanan Berlangsung
- Status perjalanan aktif, Driver, stub peta, dan ringkasan rute.
- Tombol "Selesaikan Perjalanan (Demo)" adalah satu-satunya jalan menyelesaikan trip.
- Pembatalan saat perjalanan tidak ditawarkan dan dijelaskan sebagai `NEEDS CLARIFICATION (D-09)`.
- State aman bila pesanan belum ditemukan, belum mulai, selesai, atau batal.

### CUS-07 — Perjalanan Selesai
- Ringkasan Driver, rute, dan total biaya demo.
- Status pembayaran tetap terpisah dan tidak pernah menjadi lunas.
- Tombol handoff memanggil `markPaymentHandoff` lalu membuka rute pembayaran resmi `/payment/status/:orderId` (masih placeholder).
- Belum ada klaim pembayaran, settlement, atau penyelesaian backend.
- State peringatan bila perjalanan belum benar-benar selesai.

### CUS-14 — Konfirmasi Pembatalan
- Pembatalan hanya terjadi setelah konfirmasi eksplisit.
- Tombol kembali tidak membatalkan pesanan.
- Tidak ada nominal/biaya pembatalan karena aturan masih `NEEDS CLARIFICATION (D-09)`.
- Status pembayaran tetap `Belum dibayar` setelah batal.
- Pesanan selesai tidak dapat dibatalkan; pembatalan saat perjalanan tidak ditawarkan.

### Integrasi Beranda
- Kartu layanan Ojek dan Mobil mengarah ke rute tujuan dengan service yang sesuai.
- Banner pesanan aktif memakai state ride nyata saat sudah ada pesanan.
- Banner hilang setelah pesanan selesai atau dibatalkan.
- Fallback banner demo lama tetap dipakai saat belum ada pesanan ride agar perilaku Phase 3C tidak berubah.

## 4. Model, Repository, dan State

### Model — `lib/features/ride/models/ride_models.dart`
- `RideServiceType` (`ojek`, `mobil`) dengan label, ikon, dan parsing service.
- `RideOrderStatus` (`draft`, `searchingDriver`, `driverAssigned`, `driverArriving`, `inTrip`, `completed`, `cancelled`, `driverNotFound`).
- `RidePaymentStatus` (`pending`, `handedOffToPaymentStage`) — tidak punya status lunas.
- `RideLocation`, `RideDriver`, `RideFareEstimate`, `RideOrder`, `RideDraft`.
- `RideLocationValidation` untuk aturan input.
- `formatRupiah` untuk tampilan nominal demo.

### Repository — `lib/features/ride/data/demo_ride_repository.dart`
- `DemoRideRepository` (kontrak lokal) dan `LocalDemoRideRepository` (mock).
- Lima tujuan demo dengan jarak simulasi.
- Estimator tarif demo dengan komponen dasar, jarak, dan platform.
- Driver demo per layanan.
- Generator ID pesanan unik berprefiks layanan.
- Simulasi hasil pencarian: `found`, `notFound`, `timedOut`.

### State — `lib/features/ride/state/`
- `RideController` (`ChangeNotifier`): draft, service, pickup/tujuan, preview tarif, pembuatan pesanan, guard double-submit, pencarian Driver, retry, gagal/timeout, mulai trip, selesai, batal, dan handoff pembayaran.
- `RideScope` (`InheritedNotifier`) membagikan controller ke layar ride dan Beranda.
- `PelangganApp` membuat/menyediakan controller dan menerima controller injeksi untuk pengujian.

## 5. Alur dan State Pesanan

Alur utama:

`Draft → Mencari Driver → Driver ditemukan → Menuju titik jemput → Dalam perjalanan → Selesai`

Aturan yang diterapkan:
- Satu pesanan aktif pada satu waktu; pesanan baru ditolak selama masih ada pesanan aktif.
- Double-submit tidak membuat pesanan ganda.
- Pembatalan hanya untuk status sebelum perjalanan (`Mencari Driver`, `Driver ditemukan`, `Menuju titik jemput`).
- Status `Driver tidak ditemukan` bersifat terminal dengan opsi cari ulang, ganti layanan, atau kembali ke Beranda.
- Perjalanan hanya selesai lewat aksi eksplisit.
- Status perjalanan dan status pembayaran dipisahkan.
- Handoff pembayaran tidak mengubah status menjadi lunas/settled.

## 6. Data Mock

- Tujuan: Rumah, Kantor, Stasiun MRT Senayan, Plaza Senayan, Gelora Bung Karno (semua bertanda Demo).
- Ojek: Budi Santoso, Honda Vario 160, B 4821 XYZ, rating 4,9 (Demo).
- Mobil: Agus Pratama, Toyota Avanza, B 1290 KJU, rating 4,8 (Demo).
- Tarif estimasi demo:
  - Ojek: dasar Rp8.000 + Rp2.500/km + platform Rp1.000.
  - Mobil: dasar Rp12.000 + Rp4.000/km + platform Rp1.500.
- ID pesanan: `<OJK|MBL>-DEMO-<timestamp>-<counter>`.
- ETA dan posisi hanya teks simulasi; stub peta tetap berlabel belum aktif.

## 7. Batasan Demo dan Keputusan yang Belum Jelas

- Formula tarif resmi Ojek/Mobil belum ditetapkan. Semua nominal diberi label "Estimasi demo" dan `NEEDS CLARIFICATION (D-25)`. Angka demo bukan aturan bisnis final.
- Aturan pembatalan dan biaya pembatalan belum ditetapkan (`NEEDS CLARIFICATION (D-09)`). Demo tidak menampilkan nominal dan tidak menawarkan pembatalan saat perjalanan.
- Peta, GPS, routing, dan lokasi Driver nyata belum terhubung (`TD-07`).
- Batas waktu pencarian Driver nyata belum ditetapkan (`D-13/D-23`); timeout hanya simulasi.
- Pembayaran QRIS/E-Wallet belum diimplementasikan. Handoff hanya membuka rute status pembayaran yang masih placeholder.
- Tidak ada backend, database/MySQL, Firebase, Supabase, OTP SMS/WhatsApp, push notification, atau payment gateway.

## 8. Pengujian

File baru: `test/phase_3d_ride_flow_test.dart` (19 tes).

Cakupan:
- Validasi titik jemput dan tujuan (kosong, terlalu pendek, sama).
- Perhitungan tarif demo Ojek dan Mobil sesuai komponen yang didokumentasikan.
- ID pesanan unik dan service konsisten untuk Ojek/Mobil.
- Double-submit hanya membuat satu pesanan.
- Driver ditemukan menyimpan Driver sesuai layanan.
- Driver tidak ditemukan vs timeout memiliki flag berbeda dan bisa diulang.
- Mulai perjalanan dan selesai hanya lewat aksi eksplisit.
- Pembatalan hanya sebelum perjalanan dan tidak mengubah status pembayaran.
- Handoff pembayaran tidak pernah mengklaim lunas.
- Banner pesanan aktif Beranda hilang setelah selesai, riwayat tetap ada.
- Inventory tetap 27 layar unik dan pemetaan rute ride benar.
- Tidak ada impor paket layanan eksternal di `lib/`.
- Widget test: validasi tujuan, double tap konfirmasi, pemulihan Driver tidak ditemukan tanpa tombol batal, alur pickup → in-trip → selesai → handoff pembayaran, pembatalan eksplisit tanpa biaya.
- Widget test responsif: semua layar ride di 320×640 tanpa overflow.

Hasil akhir:

- `dart format .` → 46 file, 0 berubah.
- `flutter analyze` → `No issues found!`
- `flutter test` → 36 tes lulus (17 tes Phase 3C + 19 tes Phase 3D).
- `flutter build apk --debug` → sukses, `build/app/outputs/flutter-apk/app-debug.apk`.
- `flutter build web` → sukses, `build/web`.

## 9. File yang Berubah/Ditambahkan

Baru:
- `lib/features/ride/models/ride_models.dart`
- `lib/features/ride/data/demo_ride_repository.dart`
- `lib/features/ride/state/ride_controller.dart`
- `lib/features/ride/state/ride_scope.dart`
- `lib/features/ride/presentation/ride_widgets.dart`
- `lib/features/ride/presentation/ride_destination_screen.dart`
- `lib/features/ride/presentation/ride_confirm_screen.dart`
- `lib/features/ride/presentation/ride_searching_screen.dart`
- `lib/features/ride/presentation/ride_pickup_screen.dart`
- `lib/features/ride/presentation/ride_in_trip_screen.dart`
- `lib/features/ride/presentation/ride_completed_screen.dart`
- `lib/features/ride/presentation/ride_cancel_screen.dart`
- `test/phase_3d_ride_flow_test.dart`

Diubah:
- `lib/app.dart` — menyediakan `RideController`/`RideScope` dan injeksi untuk tes.
- `lib/core/router/app_router.dart` — memetakan tujuh rute ride ke layar fungsional; rute lain tetap placeholder.
- `lib/features/home/customer_home_screen.dart` — banner pesanan aktif dari state ride, empty state setelah selesai/batal, entry service dengan query.
- `lib/features/home/data/demo_home_repository.dart` — target rute Ojek/Mobil membawa `?service=OJEK|MOBIL`.

Laporan ini: `documentation/CUSTOMER_PHASE_3D_REPORT.md`.

Perubahan Phase 3C yang sudah ada tetap dipertahankan dan tidak diubah oleh Phase 3D kecuali penyesuaian layout bersama yang diperlukan.

## 10. Masalah yang Masih Tersisa

- Activity (CUS-08) dan Activity Detail (CUS-12) masih placeholder; konsistensi riwayat penuh belum ada.
- Rute pembayaran CUS-25/26/27 masih placeholder; belum ada status pembayaran nyata.
- Peta/GPS, matching Driver, tarif resmi, aturan pembatalan, dan batas waktu pencarian menunggu keputusan/integrasi.
- State hanya di memori: restart aplikasi menghapus pesanan demo.
- Tombol "Ganti Layanan" dari status Driver tidak ditemukan membuka konfirmasi dengan draft yang sudah ada, bukan membuat draft baru; ini disengaja agar demo tetap sederhana.
- Belum ada tes golden/screenshot visual; validasi responsif memakai pump widget dan pemeriksaan overflow.

## 11. Konfirmasi Lingkup

- Jumlah layar/rute resmi Customer tetap 27 dan tidak berubah.
- Tidak ada layar Driver, Admin, Manager, Backend, API, database, atau Stitch yang disentuh.
- Tidak ada layanan eksternal yang dihubungkan.
- Phase 3D berhenti di sini; Phase 3E belum dimulai.
