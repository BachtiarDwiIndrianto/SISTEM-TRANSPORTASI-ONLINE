# Laporan Customer Phase 3E - Makanan & Kirim Barang

**Status:** Selesai untuk cakupan Phase 3E; implementasi tersedia dan seluruh validasi teknis lulus.
**Target:** `FrontEnd/pelanggan`
**Cakupan resmi:** CUS-17 sampai CUS-23 (7 screen).
**Mode:** Demo lokal (in-memory), tanpa layanan eksternal.

## 1. Ringkasan

Phase 3E mengimplementasikan alur Makanan dan Kirim Barang sebagai demo lokal di aplikasi Customer. Ketujuh screen resmi pada inventaris 27 screen sekarang memiliki isi nyata, bukan placeholder, dan dapat dicapai dari kartu Home. Seluruh data merchant, menu, harga, tarif, status, dan bukti serah terima adalah data demo di memori; tidak ada backend, API, peta, kamera, atau pembayaran sungguhan yang dihubungkan.

## 2. Dokumen dan keputusan acuan

- `documentation/MASTER_FEATURE_LIST_FINAL.md` dan `documentation/FEATURE_TO_SCREEN_MATRIX_FINAL.md`: daftar screen, urutan, dan route resmi.
- `documentation/DESIGN_PELANGGAN.md`: gaya visual, status gated, dan batas klaim.
- `documentation/CUSTOMER_PHASE_3D_REPORT.md`: pola arsitektur model/repository/controller/scope dan integrasi Home.
- `documentation/CHANGE_REQUEST_CR-001_*`: penanda `CR001-TBD-*` untuk aturan bisnis yang belum ditetapkan.
- Instruksi Phase 3E terbaru dipakai sebagai acuan implementasi ketika terjadi konflik dengan dokumen desain (lihat bagian 13).

## 3. Cakupan dan batas

**Termasuk:**

- CUS-17 Daftar Merchant, CUS-18 Menu & Keranjang, CUS-19 Konfirmasi Makanan, CUS-20 Status Pesanan Makanan.
- CUS-21 Detail Barang Kirim, CUS-22 Konfirmasi Kirim, CUS-23 Status Antar.
- Integrasi kartu Home Makanan dan Kirim.
- Unit test dan widget test untuk seluruh alur di atas.

**Tidak termasuk:**

- Phase 3F (pembayaran/promo), Phase 3G (Activity/Akun), dan fase setelahnya.
- Screen atau route baru di luar inventaris 27 screen.
- Driver, Admin, Manager, Backend, API, database, dan Stitch.
- Pembayaran nyata, QRIS, e-wallet, OTP, GPS, peta, kamera, upload foto, dan push notification.

## 4. Screen resmi dan route

| Screen | Nama resmi | Route |
|---|---|---|
| CUS-17 | Pelanggan: Makanan Daftar Merchant - OJEK ONLINE | `/food/merchants` |
| CUS-18 | Pelanggan: Makanan Menu & Keranjang - OJEK ONLINE | `/food/merchants/:merchantId` |
| CUS-19 | Pelanggan: Makanan Konfirmasi - OJEK ONLINE | `/food/checkout` |
| CUS-20 | Pelanggan: Makanan Status Pesanan - OJEK ONLINE | `/food/orders/:orderId` |
| CUS-21 | Pelanggan: Kirim Detail Barang - OJEK ONLINE | `/delivery/create` |
| CUS-22 | Pelanggan: Kirim Konfirmasi - OJEK ONLINE | `/delivery/confirm` |
| CUS-23 | Pelanggan: Kirim Status Antar - OJEK ONLINE | `/delivery/orders/:orderId` |

Relasi alur: CUS-17 -> CUS-18 -> CUS-19 -> CUS-20, dan CUS-21 -> CUS-22 -> CUS-23. Parameter `:merchantId` dan `:orderId` memakai nilai contoh `merchant-001` dan `draft-001` dari inventaris. ID yang tidak dikenal menampilkan empty state aman, bukan error atau layar kosong tanpa penjelasan.

## 5. Alur Makanan

1. **Daftar merchant:** 5 merchant demo dengan nama, kategori, deskripsi, dan ikon. Tersedia pencarian nama/kategori/deskripsi, filter kategori (Nusantara, Kopi, Cepat Saji), state loading, state error dengan retry, dan state kosong saat filter tidak menemukan hasil.
2. **Detail merchant:** daftar menu milik merchant terpilih, harga demo berformat Rupiah, dan kontrol jumlah.
3. **Keranjang:** tambah item, naik/turun jumlah, hapus baris, kosongkan keranjang, jumlah item, dan subtotal. Keranjang hanya boleh berisi satu merchant; percobaan menambah merchant kedua ditolak dengan pesan eksplisit, bukan menimpa keranjang.
4. **Checkout:** alamat penerima wajib diisi minimal 5 karakter, catatan opsional, ringkasan merchant/item/subtotal, dan tombol konfirmasi eksplisit. Pesanan dibuat satu kali dengan ID unik berformat `FD-DEMO-<timestamp>-<counter>`.
5. **Status pesanan:** status bergerak satu langkah per aksi simulasi: diterima -> disiapkan -> menuju alamat -> selesai. Setiap label memakai akhiran `(Demo)`.

Harga dan ketersediaan menu adalah data mock, bukan harga bisnis. Aturan merchant dan harga Makanan tetap `CR001-TBD-01/02`.

## 6. Alur Kirim Barang

1. **Detail barang:** alamat jemput, alamat tujuan, nama penerima, nomor kontak penerima, dan detail barang. Semua wajib; alamat jemput dan tujuan tidak boleh sama.
2. **Konfirmasi:** ringkasan data, penanda bahwa tarif, biaya layanan, jenis kendaraan, aturan barang, dan metode pembayaran belum ditetapkan (`NEEDS CLARIFICATION` / `CR001-TBD`). Tidak ada nominal tarif yang dikarang.
3. **Konfirmasi eksplisit:** pengguna harus mencentang pernyataan persetujuan sebelum tombol konfirmasi aktif. Pesanan dibuat satu kali dengan ID unik berformat `KR-DEMO-<timestamp>-<counter>`.
4. **Status antar:** simulasi berurutan: pesanan dibuat -> kurir demo ditugaskan -> paket dijemput -> paket dalam perjalanan -> tiba di tujuan. Semua label menegaskan status demo.
5. **Bukti serah terima:** hanya dapat dicatat setelah status tiba dan hanya sekali. Isinya nama penerima, label foto placeholder lokal, status bukti demo, dan waktu perangkat. Tidak ada kamera, galeri, atau upload.

Tidak ada klaim bahwa barang benar-benar dijemput, dikirim, atau diterima. Tidak ada tagihan atau pelunasan; status pembayaran ditampilkan sebagai "Belum ada tagihan".

## 7. Model data

**Makanan:**

- `FoodMerchant`, `FoodMenuItem`, `FoodCartItem`, `FoodCart`, `FoodOrderLine`, `FoodCheckoutDraft`, `FoodOrder`.
- Enum `FoodOrderStatus` (received, preparing, onTheWay, completed) dan `FoodCartAddResult`.

**Kirim:**

- `DeliveryDraft`, `DeliveryRecipient`, `DeliveryPackage`, `DeliveryOrder`, `DeliveryHandover` (dengan alias `DeliveryProof`).
- Enum `DeliveryOrderStatus` (submitted, courierAssigned, pickedUp, onTheWay, arrived) dan `DeliveryHandoverStatus` (notRecorded, recordedDemo).

Status pesanan tidak menyatu dengan status pembayaran. Makanan dan Kirim memiliki model, repository, controller, dan scope terpisah sehingga state tidak tercampur.

## 8. Arsitektur state

- Pola mengikuti Phase 3D: `ChangeNotifier` + `InheritedNotifier` scope.
- Makanan: `DemoFoodRepository` / `LocalDemoFoodRepository`, `FoodController`, `FoodScope`.
- Kirim: `DemoDeliveryRepository` / `LocalDemoDeliveryRepository`, `DeliveryController`, `DeliveryScope`.
- Scope disediakan di `lib/app.dart` dan dapat diinjeksi controller untuk pengujian.
- State bertahan selama sesi aplikasi berjalan dan hilang setelah restart; tidak ada persistensi.
- Repository demo mensimulasikan delay singkat untuk menguji state loading tanpa memanggil layanan eksternal.

## 9. Aturan validasi

**Makanan:**

- Alamat wajib, minimal 5 karakter.
- Jumlah item 1-99.
- Keranjang kosong tidak dapat di-checkout.
- Diskon demo tidak boleh negatif, melebihi subtotal, atau tanpa kode promo (dipakai oleh fase berikutnya).

**Kirim:**

- Alamat jemput wajib, minimal 5 karakter.
- Alamat tujuan wajib, minimal 5 karakter, dan harus berbeda dari alamat jemput.
- Nama penerima wajib, minimal 2 karakter.
- Nomor kontak wajib, 9-15 digit setelah karakter non-angka dibuang.
- Detail barang wajib, minimal 5 karakter.

Pesan kesalahan ditampilkan di dekat field terkait dan pada kartu error alur.

## 10. Anti double-submit dan ID unik

- `FoodController.createOrder` dan `DeliveryController.createOrder` memakai flag `_isSubmitting`; panggilan berulang saat proses berjalan diabaikan.
- Tombol konfirmasi dinonaktifkan selama proses.
- ID pesanan memakai timestamp milidetik ditambah counter internal, sehingga dua pesanan dalam sesi yang sama tidak mendapat ID yang sama.
- `resetDemo*` menaikkan generation counter agar hasil proses lama tidak menimpa state baru.

## 11. Penanda demo dan klaim yang dihindari

- Nama merchant dan menu memakai akhiran `(Demo)`.
- Setiap status pesanan dan status bukti memakai label `(Demo)` atau "demo".
- Kartu Home menampilkan status `Demo`.
- Tidak ada teks "Lunas", "Terkirim", atau "Diterima" sebagai klaim nyata.
- Bukti serah terima memakai label placeholder, bukan file foto.
- Catatan pada layar menegaskan tidak ada merchant, kurir, dapur, atau pembayaran nyata yang terlibat.

## 12. Integrasi Home dan regresi Phase 3D

- Kartu Makanan pada Home membuka `/food/merchants`.
- Kartu Kirim pada Home membuka `/delivery/create`.
- Status kartu diubah dari placeholder menjadi `Demo` dan aktif.
- Alur Ojek/Mobil Phase 3D, banner aktif, serta navigasi kartu layanan lain tidak diubah dan tetap lulus test regresi.
- Activity, Activity Detail, dan pembayaran tetap di luar cakupan Phase 3E.

## 13. Konflik dokumentasi dan NEEDS CLARIFICATION

**Konflik:** `DESIGN_PELANGGAN.md` bagian 29.3/29.4 melarang menampilkan merchant, menu, harga, dan status rekaan. Instruksi Phase 3E justru meminta dummy data untuk demo lokal.

**Keputusan:** instruksi Phase 3E terbaru dipakai, dengan kompensasi:

- Semua data rekaan diberi label `(Demo)`.
- Harga dan tarif tidak diklaim sebagai nilai bisnis.
- Tidak ada klaim transaksi, pengiriman, atau pembayaran nyata.

**NEEDS CLARIFICATION / CR001-TBD yang masih terbuka:**

- Aturan operasi merchant, katalog, dan harga Makanan.
- Tarif, biaya layanan, jenis kendaraan, dan aturan barang Kirim.
- Lifecycle status operasional yang resmi.
- Aturan pembatalan, refund, dan penyelesaian sengketa.
- Metode pembayaran dan pelunasan.
- Aturan bukti serah terima yang sah.

## 14. Pengujian

**File utama:** `FrontEnd/pelanggan/test/phase_3e_food_delivery_test.dart` - 26 test lulus.

Cakupan:

1. Katalog merchant konsisten, menu unik, ID pesanan unik.
2. Pencarian dan filter kategori mempersempit daftar.
3. Tambah/kurangi/hapus item dan subtotal konsisten.
4. Keranjang menolak item dari merchant kedua.
5. Checkout memvalidasi alamat dan mengabaikan submission berulang.
6. Status Makanan maju satu langkah per aksi.
7. Validasi seluruh field Kirim.
8. Pembuatan order Kirim unik dan terlindung dari double submit.
9. Bukti serah terima mensyaratkan status tiba dan tidak dapat dicatat dua kali.
10. Kartu Home membuka alur resmi Makanan dan Kirim.
11. State loading, error, dan empty daftar merchant.
12. Aksi menu tambah, naik, turun, dan hapus.
13. Peringatan satu-merchant saat membuka merchant kedua.
14. Checkout membuat satu pesanan lokal dan membuka status.
15. Status Makanan tidak menandai pembayaran lunas.
16. CTA pembayaran demo (dari fase lanjutan) tidak aktif lagi setelah simulasi.
17. Status Kirim tidak menautkan pembayaran dan menampilkan "Belum ada tagihan".
18. Form Kirim memvalidasi, mengonfirmasi sekali, mensimulasikan status, dan mencatat bukti demo.
19. ID Makanan/Kirim yang tidak dikenal menampilkan empty state aman.
20. Inventaris tetap 27 screen dengan path dan index unik.
21. Tidak ada import paket layanan eksternal di `lib/`.
22-26. Tidak ada RenderFlex overflow pada 320x480, 320x640, 360x640, 400x689, dan 412x915.

**Test lama:** tidak ada yang dihapus atau dinonaktifkan. Satu ekspektasi di `widget_test.dart` diperbarui karena rute merchant lama kini menampilkan screen resmi CUS-18, bukan placeholder.

## 15. Hasil validasi

Dijalankan dari `FrontEnd/pelanggan` pada working tree saat laporan ini diperbarui.

| Perintah | Hasil |
|---|---|
| `dart format .` | PASS - 96 file diproses, 13 diformat ulang, 0 error |
| `flutter analyze` | PASS - `No issues found!` |
| `flutter test test/phase_3e_food_delivery_test.dart` | PASS - 26/26 test |
| `flutter test` | PASS - 120/120 test |
| `flutter build apk --debug` | PASS - `build\app\outputs\flutter-apk\app-debug.apk` (sekitar 167 MB) |
| `flutter build web` | PASS - `build\web` |

Catatan:

- Total 120 test mencakup seluruh fase yang sudah ada di working tree (3C, 3D, 3E, 3F, 3G, 3I), bukan hanya Phase 3E.
- Build APK dan web menghasilkan warning non-fatal: restricted method `java.lang.System::load` dari Gradle, saran `--wasm` pada dry run web, dan tree-shaking font ikon. Artefak tetap berhasil dibangun.
- Test responsif Phase 3C masih mencatat warning tap non-fatal pada teks "Daftar 27 Layar"; seluruh suite tetap lulus.
- Pemeriksaan visual manual terpisah pada perangkat fisik belum dilakukan; validasi layout dilakukan lewat widget test pada lima viewport.

## 16. Berkas utama yang terlibat

**Makanan:** `lib/features/food/models/food_models.dart`, `data/demo_food_repository.dart`, `state/food_controller.dart`, `state/food_scope.dart`, `presentation/food_merchants_screen.dart`, `food_merchant_detail_screen.dart`, `food_checkout_screen.dart`, `food_order_status_screen.dart`, `food_widgets.dart`.

**Kirim:** `lib/features/delivery/models/delivery_models.dart`, `data/demo_delivery_repository.dart`, `state/delivery_controller.dart`, `state/delivery_scope.dart`, `presentation/delivery_create_screen.dart`, `delivery_confirm_screen.dart`, `delivery_order_status_screen.dart`, `delivery_widgets.dart`.

**Integrasi:** `lib/core/router/app_router.dart`, `lib/core/router/customer_routes.dart`, `lib/app.dart`, `lib/features/home/customer_home_screen.dart`, `lib/features/home/data/demo_home_repository.dart`, `lib/features/common/flow_screen_shell.dart`.

**Test:** `test/phase_3e_food_delivery_test.dart`, `test/widget_test.dart` (satu ekspektasi diperbarui).

## 17. Keterbatasan dan risiko

- State hanya di memori; restart aplikasi menghapus pesanan dan bukti demo.
- Tidak ada pembayaran, penagihan, atau pelunasan pada cakupan Phase 3E.
- Tidak ada pencocokan kurir, pelacakan lokasi, atau bukti foto nyata.
- Data demo tidak boleh dipakai sebagai spesifikasi bisnis.
- Fase lanjutan di working tree menambahkan CTA pembayaran demo pada status Makanan; ini di luar laporan Phase 3E dan tetap tidak melunasi pembayaran nyata.
- Perubahan fase lain yang sudah ada di working tree dipertahankan; laporan ini tidak mengklaim kepemilikannya.

## 18. Kesimpulan dan batas lanjutan

Phase 3E selesai untuk tujuh screen resmi dengan alur Makanan dan Kirim yang dapat didemokan secara lokal, terlindung dari double submit, memakai ID unik, dan konsisten menandai seluruh data sebagai demo. Tidak ada layanan eksternal, screen baru, atau perubahan pada Driver/Admin/Manager/Backend yang dilakukan.

Pekerjaan berikutnya di luar laporan ini: Phase 3F ke atas, penyelesaian aturan bisnis `CR001-TBD`, dan pemeriksaan visual manual pada perangkat. Tidak ada implementasi lanjutan yang dimulai berdasarkan laporan ini tanpa instruksi baru.
