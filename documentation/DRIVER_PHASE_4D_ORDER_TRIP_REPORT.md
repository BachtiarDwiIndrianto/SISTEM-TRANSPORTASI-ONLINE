# Driver Phase 4D: Order & Trip Report

**Project:** OJEK ONLINE  
**Target:** `FrontEnd/driver`  
**Baseline:** Phase 4A, 4B, and 4C  
**Design:** Urban Prestige (Burnished Amber)  
**Scope:** SCR-DRV-009 through SCR-DRV-011  
**Status:** Phase 4D implementation and validation complete; Phase 4E not started

## 1. Ringkasan implementasi

Screen offer, pickup, dan in-trip menggunakan satu state order pada `DriverAppController`. Sesi siap-demo yang online dapat meminta contoh penawaran melalui aksi eksplisit di Beranda. Aksi itu membuat satu fixture Ojek atau Mobil dari `LocalDriverDemoRepository`, lalu membuka detail penawaran. Tidak ada fixture yang dimuat otomatis saat aplikasi/login dimulai dan tidak ada order dari pelanggan sungguhan.

Terima dan tutup penawaran meminta konfirmasi, lalu hanya mengubah fixture lokal. Pickup menunjukkan status menuju lokasi dengan diagram rute statis; tidak ada status tiba, penumpang dijemput, atau pembatalan. Aksi lanjut pada pickup hanya mengubah status simulasi ke `inTrip` dan secara eksplisit menyatakan bahwa itu bukan status tiba/penjemputan. Screen in-trip hanya menampilkan status, diagram statis, serta informasi keselamatan; tidak ada aksi penyelesaian.

## 2. Screen yang dikerjakan

| ID | Screen | Route | Perilaku |
|---|---|---|---|
| SCR-DRV-009 | Permintaan Pesanan Masuk | `/offers/:offerId` | Menampilkan detail fixture, nama pelanggan fiktif, titik jemput/tujuan dan catatan; terima atau tutup fixture dengan konfirmasi. ID tidak dikenal menampilkan error dan tidak membuat order. |
| SCR-DRV-010 | Menuju Penjemputan | `/trips/:orderId/pickup` | Menampilkan status lokal, ringkasan dan diagram statis. CTA hanya melanjutkan tampilan ke state in-trip; tidak ada tiba, dijemput, atau cancel. |
| SCR-DRV-011 | Perjalanan Berlangsung | `/trips/:orderId/in-trip` | Menampilkan status in-trip DEMO, tujuan, ilustrasi statis, TD-37, dan informasi keselamatan tanpa kanal SOS aktif. Tidak ada tombol penyelesaian. |

Inventory route tetap 18. Tidak ada route atau metadata gate yang diubah.

## 3. File dibuat/diubah

File yang diubah:

- `FrontEnd/driver/lib/features/home/driver_home_screen.dart`: entry point eksplisit untuk fixture lokal, tautan offer, dan resume layar berdasarkan status aktif.
- `FrontEnd/driver/lib/features/orders/presentation/driver_order_screens.dart`: detail offer, konfirmasi, route pickup/in-trip, status invalid, diagram statis, dan penghapusan CTA penyelesaian dari in-trip.
- `FrontEnd/driver/lib/features/driver/state/driver_app_controller.dart`: pembuatan fixture aktif, guard sesi/online/kendaraan untuk transisi, dan sequence offer yang tidak bentrok setelah logout/login.
- `FrontEnd/driver/lib/features/driver/data/driver_demo_repository.dart`: fixture lokal Ojek/Mobil dan fixture FOOD/DELIVERY yang tetap non-operasional.
- `FrontEnd/driver/lib/features/driver/models/driver_models.dart`: nama pelanggan fiktif dan catatan DEMO pada model order.
- `FrontEnd/driver/test/widget_test.dart`: test fase ini serta validasi Phase 4B/4C yang dipertahankan.

Laporan ini dibuat di `documentation/DRIVER_PHASE_4D_ORDER_TRIP_REPORT.md`. Tidak ada perubahan dependency, konfigurasi Android, Customer, Admin, Manager, backend, database, atau API.

## 4. Alur order DEMO

1. Login DEMO tetap tidak membuat order.
2. Driver siap-demo mengubah availability menjadi ONLINE DEMO.
3. Driver memilih “Tampilkan permintaan contoh DEMO”. Controller hanya membuat fixture sesuai kendaraan sesi aktif. Banner TD-12 menyatakan matching sungguhan nonaktif.
4. Detail menampilkan data fiktif tanpa kontak, tarif, komisi, rating, pendapatan, atau klaim assignment server.
5. Terima fixture meminta konfirmasi lokal dan mengubah status menjadi `enRoute`, lalu membuka pickup.
6. Pickup menjelaskan bahwa TD-13 tetap gated. CTA yang tersedia hanya mengubah state lokal ke `inTrip`; copy menyatakan ini tidak menandai Driver tiba atau pelanggan dijemput.
7. In-trip hanya menampilkan status DEMO. Tidak ada aksi complete, transaksi, tracking, atau navigasi.

Tolak penawaran mengubah fixture menjadi declined setelah konfirmasi dan menjelaskan bahwa hal itu bukan pembatalan order pelanggan. Fixture testing `seedDemoOfferFixtures()` tetap ditandai `@visibleForTesting` dan terpisah dari entry point aplikasi. Pembuatan contoh yang terlihat di aplikasi memakai metode DEMO tersendiri dan perlu aksi pengguna.

## 5. Perubahan controller/model

- Order tetap dibaca melalui `orderById`, `offers`, dan `activeOrder`; screen tidak menyimpan salinan domain state.
- `publishDemoOfferForActiveVehicle()` hanya berjalan saat sesi authenticated, siap-demo, online, memiliki Ojek/Mobil aktif, dan tidak sedang punya order aktif. Penawaran yang masih terbuka digunakan kembali, bukan digandakan.
- `acceptOffer`, `declineOffer`, dan `startTrip` memeriksa status/session/layanan/kendaraan dan order aktif sebelum mengubah state.
- ID fixture produksi memakai sequence tersendiri yang tetap bertambah selama umur controller; `resetDemoSession()` membersihkan semua order dan state online sehingga login ulang tidak mewarisi order lama atau ID fixture sesi sebelumnya.
- `DriverOrder` menambahkan nama pelanggan dan catatan yang fiktif serta berlabel DEMO. Tidak ada identitas kontak pelanggan.
- Method controller `completeTrip()` dan lifecycle completed tetap ada dari baseline untuk test regresi lama. Phase 4D tidak menambahkan aksi UI untuk memanggilnya; penyelesaian melalui UI tetap di Phase 4E.

## 6. Status seluruh gate

| Gate | Status |
|---|---|
| TD-11 tarif | Tidak ada tarif final pada offer/pickup/in-trip. Metadata tetap gated. |
| TD-12 matching | Matching sungguhan nonaktif; hanya fixture lokal dari aksi eksplisit. Metadata tetap gated. |
| TD-13 arrived/cancel | Tidak ada aksi arrived, dijemput, atau cancel. Tutup penawaran hanya decline fixture sebelum diterima. |
| TD-14 pembayaran | Tidak ada aksi pembayaran atau konfirmasi lunas. |
| TD-15 komisi/pendapatan | Tidak ada perhitungan atau angka finansial. |
| TD-18 push | Tidak ada push eksternal. |
| TD-21 complaint | Tetap gated; tidak ada form/pengiriman complaint. |
| TD-27 dokumen privat | Tidak ada perubahan; tetap nonaktif. |
| TD-36 eligibility server | Hanya jenis kendaraan lokal yang digunakan. Tidak ada klaim verifikasi server. |
| TD-37 GPS/foreground | Tidak ada GPS, peta aktif, tracking, navigasi, atau foreground service. Diagram route adalah visual statis. |
| FOOD/DELIVERY | Fixture tetap hanya informasi; tidak dapat diterima, ditolak, atau masuk ke lifecycle trip. |

Test memverifikasi metadata TD-11, TD-12, TD-13, TD-14, TD-15, TD-18, TD-21, TD-27, TD-36, dan TD-37 tetap memuat gate masing-masing.

## 7. Hasil test dan analyze

| Pemeriksaan | Hasil |
|---|---|
| `flutter analyze` | Lulus, exit 0: `No issues found!`. |
| `flutter test --reporter=expanded` | Lulus, exit 0: seluruh 22 test lulus. |
| Offer Ojek | Test Home → fixture lokal → detail → terima → pickup → in-trip. |
| Offer Mobil | Test service dan data pelanggan fiktif Mobil. |
| Penolakan dan sesi | Test konfirmasi decline, reset logout, login ulang, dan ID fixture baru. |
| Error/route guard | Test ID offer/pickup/in-trip invalid, tidak membuat fixture otomatis, dan retry/back kembali ke Home. |
| Pickup/in-trip gates | Test tidak ada tombol arrived/cancel/complete dan informasi keselamatan tidak mengklaim SOS. |
| FOOD/DELIVERY dan gate | Test transisi layanan tetap ditolak serta metadata gate tidak berubah. |
| Route inventory | Test seluruh 18 route masih dirender tanpa exception. |

## 8. Pengujian viewport

Offer, pickup, dan in-trip diuji pada seluruh ukuran berikut. Test memastikan aksi offer/pickup dapat dicapai dengan scroll, transisi berjalan, dan tidak ada Flutter layout exception.

| Viewport | Hasil |
|---|---|
| 320×480 | Lulus |
| 320×640 | Lulus |
| 360×640 | Lulus |
| 400×689 | Lulus |
| 412×915 | Lulus |

Ini adalah widget test Flutter, bukan validasi perangkat fisik atau peta/GPS.

## 9. Keterbatasan DEMO

- Fixture tidak berasal dari pelanggan atau matching sungguhan dan hanya hidup di memori sesi.
- Nama pelanggan, catatan, alamat, dan ID order semuanya data fiktif berlabel DEMO.
- Diagram visual hanya menunjukkan tahap dan dua titik rute; tidak menggambar peta wilayah atau memakai data lokasi.
- Aksi lanjut dari pickup sengaja tidak memodelkan arrival/pickup karena TD-13 gated. Ia hanya mengubah status simulasi agar screen in-trip dapat ditinjau.
- Keselamatan hanya berupa informasi statis; aplikasi tidak memanggil SOS atau layanan darurat.
- Outfit, Plus Jakarta Sans, dan JetBrains Mono tetap menggunakan fallback Phase 4B bila file font brand belum tersedia.

## 10. Temuan tersisa

- Matching, arrival/cancel, GPS, keselamatan eksternal, tarif, dan pembayaran tetap membutuhkan requirement/gate resmi sebelum dapat diaktifkan.
- Controller masih memiliki method penyelesaian dari baseline untuk test lama, tetapi tidak ada kontrol penyelesaian pada screen in-trip. Screen SCR-DRV-012 tidak diubah oleh pekerjaan UI Phase 4D.
- Pengujian layout mencakup widget test pada lima viewport; tidak mencakup Android fisik, koneksi, perangkat GPS, atau peta.

## 11. Batas fase

Phase 4E belum dimulai. Screen penyelesaian order, pembayaran tunai, riwayat, pendapatan/komisi, dan integrasi lintas aplikasi tidak dikerjakan.



## Antislop Delivery Gate: Mode DURING

Design Read menggunakan arah eksplisit `DESIGN_DRIVER.md`: aplikasi utilitas operasional Driver, ENERGY 2 / RHYTHM 2 / MOTION 1. Urban Prestige (Burnished Amber) tetap menjadi Design Freeze. Navy menjaga hierarki status, warm off-white memberi ruang baca, dan amber hanya menandai aksi/titik tujuan. Motif rute dua titik membantu membedakan tahap pickup dan in-trip tanpa peta aktif. Tidak ada aset gambar, font, atau animasi baru.

### Block 1: Hard Gate

- R-02 PASS: Tidak ada em dash pada copy UI yang diubah; scan file screen/model/repository.
- R-03 PASS: Test screen 009–011 pada lima viewport; kontrol offer dan pickup dicapai dengan scroll, tanpa exception.
- R-17 PASS: Tidak ada statistik atau angka finansial.
- R-18 PASS: Tidak ada testimonial/avatar pelanggan; nama data disajikan sebagai pelanggan fiktif DEMO.
- R-23 PASS: Tidak ada logo/foto/aset baru; diagram dibuat dari ikon native dan garis status sebagai placeholder statis yang dilabeli DEMO.
- R-24 PASS: Tidak ada tautan route baru; test inventory memverifikasi seluruh 18 route resmi.
- R-25 PASS: Kombinasi teks baru memakai token kontras tinggi yang sudah ada; contoh charcoal/warm 14.76:1, navy/putih 14.12:1, amber/putih 5.02:1, info/infoBg 6.59:1, warning/warningBg 5.41:1.
- R-26 PASS: Home fixture, offer accept/decline, pickup lanjut, Home resume, dan error retry memiliki aksi; widget tests menekan alur tersebut.
- R-27 PASS: ID tidak dikenal/status tidak cocok memiliki error/empty state dengan jalan kembali; data lokal sinkron sehingga tidak memerlukan loading state.
- R-28 PASS: Tidak ada FAQ pada screen yang dikerjakan.
- R-32 PASS: Aksi menggunakan kontrol Material Flutter focusable; tombol memiliki label dan state enabled/disabled. Pemeriksaan perangkat dengan keyboard fisik tidak termasuk test.
- R-33 PASS: Perubahan ditulis langsung pada Dart; tidak ada source patch script atau CSS.
- R-34 PASS: Tidak ada theme toggle atau dark mode yang diperkenalkan.
- R-35 PASS: Analyze dan test dijalankan; click-through widget test mencakup pemicu Home, detail offer, terima, tutup, pickup, resume, retry, dan viewport.
- R-36 PASS: Tidak ada klaim keamanan, performa, rating, matching, atau pelanggan sungguhan.
- R-37 PASS: Design Read dan dials ENERGY 2 / RHYTHM 2 / MOTION 1 berasal dari panduan Driver; arahan Urban Prestige eksplisit dari Design Freeze.
- R-38 PASS: Nama, catatan, alamat, dan ID hanyalah placeholder yang ditandai fiktif/DEMO pada fixture atau konteks layar.
- R-39 PASS: Kontrol memakai button native Material dengan semantic label dari teks; tidak ada image, hover-only control, atau motion baru.
- R-40 PASS: Tidak ada media eksternal, third-party script, atau klaim performa.

### Block 2: Purpose Gate

- R-01 PASS: Tidak ada gradient/glow; warna datar menjaga hierarki Urban Prestige.
- R-04 PASS: Ikon Material menggambarkan titik jemput, tujuan, rute, inbox, dan keselamatan; tidak ada ikon dekoratif generik.
- R-06 PASS: Typography token/brand dari Phase 4B dan panduan Driver dipertahankan; tidak ada perubahan font.
- R-07 PASS: Tidak ada grid atau pola latar.
- R-08 PASS: Tidak ada panah dekoratif pada CTA.
- R-09 PASS: Badge hanya menyatakan status DEMO/TD yang relevan dan tidak mengulang judul.
- R-10 PASS: Tidak ada glassmorphism.
- R-12 PASS: Tidak ada bayangan besar; elevation tetap nol sesuai komponen yang ada.
- R-13 PASS: Tidak ada glow.
- R-14 PASS: Ringkasan layanan yang seragam dipertahankan agar jenis layanan mudah dibandingkan; kartu order/detail mengikuti isi yang berbeda.
- R-19 PASS: Tidak ada animasi baru; status berubah melalui aksi eksplisit.
- R-22 PASS: Tidak ada ilustrasi stok/generatif; diagram rute adalah komponen fungsional statis.

### Block 3: Liveliness

- PASS: Dials ENERGY 2 / RHYTHM 2 / MOTION 1 dinyatakan di atas dan diikuti.
- PASS: Susunan berubah sesuai tugas: keputusan offer, status pickup, lalu ringkasan perjalanan.
- PASS: Focal point tiap screen adalah order/stage status yang sedang ditangani.
- PASS: Spacing memisahkan detail pelanggan, alamat, state, dan tindakan berikutnya.
- PASS: Amber dipakai selektif pada aksen tujuan/aksi; bukan untuk semua komponen.
- PASS: Motif timeline rute menghubungkan pickup dan in-trip tanpa mengklaim peta.
- PASS: Design Read didasarkan pada arahan Urban Prestige dan DESIGN_DRIVER.

### Block 4: Craftsmanship & Quality Locks

- C-1 PASS: Setiap komponen punya fungsi; diagram statis menjelaskan tahap tanpa lokasi aktif.
- C-2 PASS: Setiap kontrol baru punya aksi yang diuji; tidak ada tombol penyelesaian pada in-trip.
- C-3 PASS: Detail hanya memuat data yang dibutuhkan untuk keputusan dan status perjalanan.
- C-4 PASS: Widget test mencakup empty/error, state perjalanan, dan lima viewport; semua lulus.
- C-5 PASS: Tidak ada testimonial/angka atau klaim produksi; seluruh data rekaan ditandai DEMO/fiktif.
- R-05 PASS: Tidak ada hero, bento, pricing, atau rhythm template; layar mengikuti pekerjaan offer dan trip.
- R-11 PASS: Radius mengikuti token komponen yang bervariasi; CTA pill, badge/status kecil, surface kartu.
- R-15 PASS: Label CTA spesifik: “Tampilkan permintaan contoh DEMO”, “Terima Order DEMO”, dan “Lanjut ke tampilan perjalanan DEMO”.
- R-16 PASS: Tidak ada buzzword pemasaran.
- R-20 PASS: Navy/amber, istilah Driver, dan timeline rute memberi identitas sesuai Urban Prestige.
- R-21 PASS: Light theme mengikuti baseline; tidak ada dark mode paksa atau toggle yang ditunda.
- R-29 PASS: Palet mengikuti warna brand dan token status yang sudah disahkan; tidak ada warna dekoratif baru.
- R-30 PASS: Tidak menyalin komposisi produk populer.
- R-31 PASS: Alasan warna, urutan konten, komponen, dan diagram ditulis pada Design Read.



**Stop condition:** Phase 4D selesai untuk direview. Phase 4E menunggu review.

