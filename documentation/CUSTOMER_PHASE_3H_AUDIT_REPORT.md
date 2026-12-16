# Laporan Audit Integrasi Customer Phase 3H

**Status:** Audit baca-saja selesai. Tidak ada kode aplikasi yang diubah. Laporan ini menunggu review sebelum Phase 3I dimulai.

**Tanggal audit:** 10 Desember 2026
**Ruang lingkup:** `FrontEnd/pelanggan` (Customer App), 27 screen resmi, router, controller, state, dan test.
**Sifat data:** seluruh alur berjalan sebagai DEMO lokal di memori aplikasi. Tidak ada backend, database, Driver, Admin, Manager, peta, OTP, atau gateway pembayaran yang dihubungkan.

## 1. Ringkasan audit

Audit memeriksa seluruh 27 screen pada `CustomerRoutes.inventory`, pemetaan route di `app_router.dart`, dependency controller di `app.dart`, serta alur Ojek/Mobil, Makanan, Kirim, pembayaran, promo, Aktivitas, Detail, Akun, Bantuan, dan Notifikasi.

Hasil utama:

- Inventory tetap 27 screen dengan path unik. Tidak ada screen atau route produksi baru.
- Seluruh path inventory ditangani oleh `switch` pada `app_router.dart`. Fallback `CustomerFoundationScreen` tidak dapat dijangkau.
- Empat alur layanan memiliki state in-memory yang konsisten di dalam controller masing-masing, dengan penjagaan double submit dan ID pesanan unik.
- Integrasi lintas fitur belum merata. Temuan paling serius ada pada tombol pembayaran Kirim yang mengarah ke layar tanpa nominal, sehingga aksi utama berujung buntu dan bertentangan dengan teks di layar yang sama.
- Batas sesi demo tidak bersih. Logout tidak mengosongkan order, pembayaran, alamat, pengaduan, dan notifikasi. Login berikutnya melihat data sesi sebelumnya.
- Router tidak memiliki penjagaan sesi. URL langsung ke `/home`, `/activity`, atau `/account` tetap dirender, dan profil demo pengganti dipakai tanpa login.
- Home hanya membaca order Ojek/Mobil. Order Makanan dan Kirim yang masih aktif tidak muncul di kartu "Pesanan Aktif".
- Alamat tersimpan dan favorit di Akun belum dipakai oleh alur Ojek/Mobil, Makanan, atau Kirim.
- `flutter analyze` bersih. `flutter test` lulus 89/89 dengan satu peringatan tap non-fatal yang sudah ada sebelumnya.

Jumlah temuan: 0 Critical, 1 High, 4 Medium, 8 Low.

Kesimpulan singkat: Customer App sudah layak sebagai demo terintegrasi di dalam masing-masing alur, tetapi belum layak disebut terintegrasi penuh antar fitur. Phase 3I dapat dimulai setelah review menentukan penanganan temuan H-01 dan menyetujui prioritas Medium.

## 2. Matriks 27 screen

Kolom "Sumber state" menyebut controller yang benar-benar dipakai screen. Kolom "Status" menilai perilaku demo saat ini, bukan kesiapan backend.

| No | Screen resmi | Route | Sumber state | Status demo | Catatan integrasi |
|---:|---|---|---|---|---|
| 1 | Beranda Pelanggan | `/home` | Session, Ride | Berfungsi | Kartu pesanan aktif hanya Ojek/Mobil; kontrol demo dan direktori 27 layar terlihat pengguna |
| 2 | Masuk & Verifikasi OTP | `/auth/login` | Session | Berfungsi | OTP demo `123456`, tanpa SMS; tidak ada guard pada route lain |
| 3 | Tentukan Tujuan | `/ride/destination` | Ride | Berfungsi | Input manual, tanpa peta; `?service=` dibaca untuk pilihan awal |
| 4 | Pilih Layanan & Konfirmasi | `/ride/confirm` | Ride, Promo | Berfungsi | Order unik, double submit ditolak, promo diterapkan ke tarif |
| 5 | Mencari Driver | `/ride/searching/:orderId` | Ride | Berfungsi | Pencarian otomatis lokal, retry, dan pembatalan pra-perjalanan |
| 6 | Pelacakan Perjalanan | `/ride/pickup/:orderId` | Ride | Berfungsi | Status Driver demo dan pembatalan pra-perjalanan |
| 7 | Perjalanan Selesai | `/ride/completed/:orderId` | Ride, Payment | Berfungsi | Handoff ke pembayaran, tidak mengklaim lunas |
| 8 | Aktivitas | `/activity` | Ride, Food, Delivery, Payment, Account | Berfungsi | Tab Pesanan/Transaksi dan filter; badge notifikasi |
| 9 | Akun | `/account` | Session, Account | Berfungsi | Profil, preferensi, alamat/favorit, tautan, logout |
| 10 | Splash Screen | `/splash` | Session | Berfungsi | Cek sesi demo lalu arahkan ke Home atau Login |
| 11 | Izin Lokasi | `/onboarding/location-permission` | Session | Berfungsi | Izin simulasi, tanpa GPS perangkat |
| 12 | Detail Pesanan & Transaksi | `/activity/:orderId` | Ride, Food, Delivery, Payment | Berfungsi | Empat layanan, tautan pembayaran dan pengaduan |
| 13 | Bantuan & Keluhan | `/help` | Account | Berfungsi | FAQ statis, pengaduan lokal, simulasi status |
| 14 | Konfirmasi Pembatalan | `/ride/cancel/:orderId` | Ride | Berfungsi | Hanya untuk status pra-perjalanan |
| 15 | Notifikasi | `/notifications` | Account | Berfungsi | Daftar lokal, tandai dibaca, tanpa push |
| 16 | Perjalanan Berlangsung | `/ride/in-trip/:orderId` | Ride | Berfungsi | Mulai dan selesai eksplisit, peta stub |
| 17 | Makanan Daftar Merchant | `/food/merchants` | Food | Berfungsi | Pencarian, kategori, loading, error, empty |
| 18 | Makanan Menu & Keranjang | `/food/merchants/:merchantId` | Food | Berfungsi | Keranjang satu merchant, kuantitas dibatasi |
| 19 | Makanan Konfirmasi | `/food/checkout` | Food, Promo | Berfungsi | Validasi alamat, catatan, promo, double submit |
| 20 | Makanan Status Pesanan | `/food/orders/:orderId` | Food, Payment | Berfungsi | Simulasi status, handoff pembayaran dengan nominal |
| 21 | Kirim Detail Barang | `/delivery/create` | Delivery | Berfungsi | Validasi lima field sebelum lanjut |
| 22 | Kirim Konfirmasi | `/delivery/confirm` | Delivery | Berfungsi | Checkbox persetujuan dan satu order per submit |
| 23 | Kirim Status Antar | `/delivery/orders/:orderId` | Delivery | Berfungsi sebagian | Status dan bukti serah lokal; CTA pembayaran berujung buntu (H-01) |
| 24 | Daftar & Ketentuan Promo | `/promos` | Promo | Berfungsi | Satu promo demo dan kalkulator manual |
| 25 | Pembayaran QRIS | `/payment/qris/:orderId` | Payment | Berfungsi | Percobaan lokal, QR tidak valid untuk transfer |
| 26 | Pilih & Otorisasi E-Wallet | `/payment/e-wallet/:orderId` | Payment | Berfungsi | Provider generik, tanpa aplikasi eksternal |
| 27 | Status Pembayaran | `/payment/status/:orderId` | Payment | Berfungsi | Registrasi order dari query, metode, hasil simulasi |

## 3. Alur layanan

### 3.1 Ojek dan Mobil

Rantai: Home -> Tentukan Tujuan -> Pilih Layanan & Konfirmasi -> Mencari Driver -> Pelacakan -> Perjalanan Berlangsung -> Perjalanan Selesai -> Status Pembayaran.

- `RideController.createOrder` menolak order baru bila `activeOrder != null`. Ini mencegah dua perjalanan aktif, tetapi juga berarti order aktif harus diselesaikan atau dibatalkan sebelum order berikutnya.
- Pencarian Driver dijalankan lokal oleh `searchDriver`, dengan hasil ditemukan atau tidak ditemukan, lalu retry tersedia.
- Pembatalan hanya berlaku sebelum perjalanan dimulai. Pembatalan saat in-trip dinyatakan NEEDS CLARIFICATION dan tidak ditawarkan.
- Perjalanan selesai harus ditekan eksplisit. Setelah selesai, tombol pembayaran memanggil `markPaymentHandoff` lalu membuka Status Pembayaran dengan nominal `totalFare - promoDiscount`.
- Status pembayaran yang terlihat berasal dari `PaymentController`, bukan dari field `RideOrder.paymentStatus`. Field tersebut hanya dipakai pada teks pembatalan.

### 3.2 Makanan

Rantai: Home -> Daftar Merchant -> Menu & Keranjang -> Konfirmasi -> Status Pesanan -> Pembayaran.

- Merchant dimuat dari repository lokal dengan state loading, error, dan empty yang nyata.
- Keranjang hanya boleh berisi satu merchant. Penambahan dari merchant lain ditolak dengan pesan, bukan mengganti isi keranjang diam-diam.
- Konfirmasi memvalidasi alamat, menyimpan catatan, dan menerapkan promo. `createOrder` menolak submit ganda, membuat ID unik, mengosongkan keranjang, lalu membuka status.
- Status pesanan disimulasikan bertahap sampai selesai. Setelah selesai, tombol membuka Status Pembayaran dengan `amount=order.total` dan `service=FOOD`, sehingga pembayaran demo dapat dijalankan.
- Total Makanan adalah subtotal item setelah diskon, di luar ongkir. Layar pembayaran memakai label "Subtotal item demo (di luar ongkir)".

### 3.3 Kirim Barang

Rantai: Home -> Detail Barang -> Konfirmasi -> Status Antar.

- Form memvalidasi alamat jemput, alamat tujuan, nama penerima, telepon, dan deskripsi barang sebelum lanjut. Alamat jemput dan tujuan yang sama ditolak.
- Konfirmasi mewajibkan persetujuan, lalu `createOrder` membuat satu order, mengosongkan draft, dan membuka status.
- Status berjalan dari "Pesanan dibuat" sampai "Tiba di tujuan". Bukti serah hanya dapat dicatat setelah status tiba dan hanya sekali.
- Tarif Kirim belum ditetapkan, sehingga layar menampilkan badge "Belum ada tagihan" dan teks bahwa demo tidak menagih.
- Setelah bukti serah tercatat, tombol utama berubah menjadi "Buka Pembayaran (Demo)" dan membuka Status Pembayaran tanpa parameter `amount`. Layar pembayaran lalu menyatakan nominal belum tersedia dan tidak menampilkan satu metode pun. Ini temuan H-01.
- Tidak ada integrasi pembayaran yang berfungsi untuk Kirim. Detail Aktivitas menandai hal ini dengan "Tarif Kirim belum ditetapkan", tetapi Status Antar justru menawarkan pembayaran.

### 3.4 Pembayaran dan promo

- `PaymentStatusScreen` mendaftarkan order ke `PaymentController` dari parameter URL, lalu memilih metode Tunai, QRIS, atau E-Wallet.
- Tunai masuk status pending dan diselesaikan lewat aksi eksplisit. QRIS dan E-Wallet masuk processing dengan batas waktu 5 menit, lalu dapat disimulasikan berhasil, gagal, kedaluwarsa, atau dibatalkan.
- Tidak ada status lunas otomatis. Semua label memakai "Demo" atau "Simulasi", dan layar menyatakan tidak ada uang yang dipindahkan.
- Promo `HEMAT10` memberi diskon 10% dengan batas Rp10.000. Promo dipakai di Konfirmasi Ojek/Mobil dan Checkout Makanan. Kirim tidak memakai promo karena tarif belum ada.
- Halaman Promo adalah kalkulator mandiri, bukan pusat redemption. Kode tidak dapat dibeli, disimpan, atau dipakai lintas order.

### 3.5 Aktivitas, Detail, Akun, Bantuan, dan Notifikasi

- `ActivityAggregator` memproyeksikan order dari empat controller tanpa menulis balik. Tab Pesanan memuat semua order, tab Transaksi memuat order yang selesai.
- Detail menggabungkan informasi order, rincian biaya, status pembayaran dari `PaymentController`, tautan pembayaran, dan tautan pengaduan dengan `orderId`.
- Akun mengelola profil lewat session, preferensi lokal, alamat tersimpan, favorit, tautan bantuan/notifikasi, dan logout.
- Bantuan mencatat pengaduan lokal. Bila preferensi pembaruan pengaduan aktif, pengaduan baru dan perubahan statusnya menambah notifikasi lokal.
- Notifikasi hanya berasal dari pengaduan dan seed awal. Order yang selesai atau pembayaran yang berhasil tidak menghasilkan notifikasi.

## 4. Integrasi fitur

| Fitur | Sumber state | Konsumen | Status integrasi |
|---|---|---|---|
| Order Ojek/Mobil | `RideController` | Home, Aktivitas, Detail, Pembayaran | Terhubung |
| Order Makanan | `FoodController` | Aktivitas, Detail, Pembayaran | Terhubung, tidak muncul di Home |
| Order Kirim | `DeliveryController` | Aktivitas, Detail | Terhubung, pembayaran tidak valid (H-01) |
| Percobaan pembayaran | `PaymentController` | Status Pembayaran, Detail, Perjalanan Selesai, Status Makanan | Terhubung, registrasi sekali jalan (L-05) |
| Promo | `PromoController` | Konfirmasi Ojek/Mobil, Checkout Makanan, halaman Promo | Terhubung, tidak untuk Kirim |
| Profil pelanggan | `CustomerSessionController` | Home, Akun | Terhubung |
| Alamat dan favorit | `CustomerAccountController` | Akun | Tidak terhubung ke alur pemesanan (M-04) |
| Pengaduan | `CustomerAccountController` | Bantuan, Detail, Notifikasi | Terhubung di dalam fitur Akun |
| Notifikasi | `CustomerAccountController` | Notifikasi, badge Aktivitas/Akun | Hanya dari pengaduan, bukan dari order/pembayaran |
| Logout | `CustomerSessionController` | Login | Tidak mengosongkan controller lain (M-01) |

Dependency controller pada `app.dart` sudah benar: `RideScope`, `FoodScope`, `DeliveryScope`, `PaymentScope`, `PromoScope`, dan `CustomerAccountScope` tersedia global di bawah `CustomerSessionScope`. Tidak ada layar yang mengandalkan scope yang tidak terpasang.

Integrasi yang belum ada:

- Order selesai tidak menambah notifikasi.
- Pembayaran berhasil tidak menambah notifikasi.
- Alamat favorit tidak dipakai sebagai titik jemput, alamat antar, atau tujuan.
- Home tidak menggabungkan order aktif dari Makanan dan Kirim.
- Aktivitas tidak menyediakan aksi "lacak" untuk Kirim selain membuka status yang sama.
- Tidak ada tautan dari kartu promo di Home ke kalkulator promo dengan kode terisi.

## 5. Temuan menurut severity

Severity yang dipakai:

- Critical: crash, kehilangan data, atau alur inti terblokir.
- High: aksi utama rusak, atau layar menampilkan keadaan yang bertentangan dan dapat membuat penguji menyimpulkan integrasi berhasil.
- Medium: celah integrasi antar fitur atau batas state yang tidak terjaga.
- Low: kosmetik, dead code, semantik label, atau higiene test.

### 5.1 Critical

Tidak ada temuan Critical. Tidak ditemukan crash pada jalur yang diuji, dan seluruh alur utama dapat diselesaikan sampai keadaan akhir masing-masing, kecuali pembayaran Kirim yang tidak dirancang untuk diselesaikan.

### 5.2 High

#### H-01 Tombol "Buka Pembayaran (Demo)" pada Kirim berujung buntu

**Lokasi:**
- `FrontEnd/pelanggan/lib/features/delivery/presentation/delivery_order_status_screen.dart:46` (`canPay` hanya memeriksa `handover != null`)
- `delivery_order_status_screen.dart:54-78` (tombol membuka `/payment/status/:orderId?service=DELIVERY&ready=true` tanpa `amount`)
- `delivery_order_status_screen.dart:89-110` (layar yang sama menyatakan "Belum ada tagihan" dan tarif belum ditetapkan)
- `FrontEnd/pelanggan/lib/features/payment/presentation/payment_screens.dart:111-118` dan `:171-177` (nominal kosong, metode tidak ditampilkan)
- `FrontEnd/pelanggan/lib/features/payment/models/payment_models.dart:89` (`canPay` mensyaratkan `amount != null && amount > 0`)

**Dampak:** setelah bukti serah dicatat, tombol utama menawarkan pembayaran. Layar berikutnya menyatakan nominal belum tersedia dan tidak menampilkan metode. Pengguna kembali tanpa hasil. Teks "Belum ada tagihan" di layar asal bertentangan dengan tombol yang membuka pembayaran. Penguji dapat salah menyimpulkan bahwa pembayaran Kirim sudah terintegrasi.

**Bukti:** tidak ada test yang menekan tombol ini. Test Kirim berhenti pada pencatatan bukti serah. Tidak ada sumber nominal Kirim di controller atau repository.

**Catatan:** ini bukan bug perhitungan. Ini integrasi yang dipaksakan sebelum tarif Kirim ditetapkan. Perbaikan yang mungkin: hapus tombol sampai tarif ada, atau nonaktifkan dengan penjelasan dan label yang konsisten.

### 5.3 Medium

#### M-01 Logout tidak membersihkan state demo lintas fitur

**Lokasi:**
- `FrontEnd/pelanggan/lib/core/state/customer_session_controller.dart:284-297` (logout hanya mengosongkan state session)
- `FrontEnd/pelanggan/lib/app.dart:56-78` (controller order dan akun dimiliki app, bukan session)
- `FrontEnd/pelanggan/lib/features/ride/state/ride_controller.dart:278`
- `FrontEnd/pelanggan/lib/features/food/state/food_controller.dart:288`
- `FrontEnd/pelanggan/lib/features/delivery/state/delivery_controller.dart:148`
- `FrontEnd/pelanggan/lib/features/account/state/account_controller.dart:250`

**Dampak:** setelah logout lalu login lagi, order, percobaan pembayaran, alamat, favorit, pengaduan, dan notifikasi sesi sebelumnya masih terlihat. Pada perangkat bersama, pengguna berikutnya melihat data pengguna sebelumnya. Dialog logout hanya menyatakan data "tidak dijamin bertahan", bukan bahwa data akan dibersihkan.

**Bukti:** metode `resetDemo*` tersedia di empat controller, tetapi tidak dipanggil dari mana pun. Tidak ada test logout yang memeriksa state setelah login ulang.

#### M-02 Router tidak menjaga sesi

**Lokasi:**
- `FrontEnd/pelanggan/lib/core/router/app_router.dart:33-140` (tidak ada `redirect` atau guard)
- `FrontEnd/pelanggan/lib/core/state/customer_session_controller.dart:67-73` (`effectiveCustomer` mengembalikan profil demo pengganti bila belum login)

**Dampak:** URL langsung ke `/home`, `/activity`, `/account`, atau `/help` dirender tanpa login. Pada build Web, alamat dapat diketik langsung. Pengguna melihat profil demo pengganti dan dapat membuat order tanpa melewati OTP. Data yang dibuat tetap lokal, tetapi batas autentikasi tidak tercermin di navigasi.

**Bukti:** Splash mengarahkan ke Home atau Login, tetapi router sendiri tidak memeriksa `isAuthenticated`. Tidak ada test deep link tanpa sesi ke route terproteksi.

#### M-03 Home tidak menggabungkan order aktif Makanan dan Kirim

**Lokasi:**
- `FrontEnd/pelanggan/lib/features/home/customer_home_screen.dart:411-439` (hanya `RideController` yang dibaca)
- `customer_home_screen.dart:374-391` (toggle "Pesanan Aktif / Tanpa Pesanan" adalah state session, bukan state order nyata)
- `FrontEnd/pelanggan/lib/features/home/data/demo_home_repository.dart:111-122` (order aktif contoh dengan driver fiktif berlabel Demo)

**Dampak:** setelah membuat order Makanan atau Kirim, Home dapat menampilkan "Belum ada pesanan aktif" atau banner Ojek contoh, sementara Aktivitas menampilkan order yang benar-benar aktif. Dua layar memberi jawaban berbeda untuk pertanyaan yang sama.

**Bukti:** `customer_home_screen.dart` tidak mengimpor `FoodScope` atau `DeliveryScope`. Test Home hanya memeriksa kartu layanan dan state contoh.

#### M-04 Alamat tersimpan dan favorit tidak dipakai alur pemesanan

**Lokasi:**
- `FrontEnd/pelanggan/lib/features/account/state/account_controller.dart:28-33` dan `:55-132` (CRUD alamat dan favorit)
- `FrontEnd/pelanggan/lib/features/account/presentation/account_screen.dart:199-300` (hanya tampilan dan editor)
- `FrontEnd/pelanggan/lib/features/food/presentation/food_checkout_screen.dart:40` (alamat mulai kosong dari draft)
- `FrontEnd/pelanggan/lib/features/delivery/presentation/delivery_create_screen.dart:38` (field mulai dari draft kosong)
- `FrontEnd/pelanggan/lib/features/home/data/demo_home_repository.dart:89-102` (chip Rumah/Kantor memakai data statis terpisah)

**Dampak:** fitur Alamat dan Favorit hanya menjadi daftar di Akun. Mengubah alamat "Rumah" tidak mengubah chip Rumah di Home, tidak mengisi alamat Makanan, dan tidak mengisi titik jemput Kirim. Pengguna mengetik ulang alamat di setiap alur. Dua sumber data alamat yang berbeda dapat menampilkan alamat yang bertentangan.

**Bukti:** pencarian `addresses` di `lib` hanya menemukan pemakaian di fitur account. Tidak ada pemakaian di ride, food, delivery, atau home.

### 5.4 Low

#### L-01 Tab Transaksi memuat Kirim yang tidak punya nominal

**Lokasi:** `FrontEnd/pelanggan/lib/features/activity/models/activity_models.dart:91` (`isTransaction` hanya memeriksa status selesai), `FrontEnd/pelanggan/lib/features/activity/data/activity_aggregator.dart:274-294` (Kirim tiba tanpa nominal), `FrontEnd/pelanggan/lib/features/activity/presentation/activity_screen.dart:269-275` (teks empty state menyebut transaksi "memiliki nominal").

**Dampak:** Kirim yang tiba muncul di tab Transaksi tanpa nominal, sementara teks empty state menyiratkan nominal wajib ada. Label "Transaksi" juga dapat dibaca sebagai bukti pembayaran, padahal status pembayaran terpisah dan bisa belum dibayar.

#### L-02 Kontrol demo dan direktori 27 layar tampil di UI pengguna

**Lokasi:** `FrontEnd/pelanggan/lib/features/home/customer_home_screen.dart:83-87`, `:374-391`, `:852-909`.

**Dampak:** aksi "Daftar 27 Layar" ditempatkan sebagai aksi section "Pesanan Aktif", sehingga label aksi tidak sesuai isi. Chip "Simulasi Loading", "Simulasi Error", "Simulasi Offline", dan "Keluar Sesi Demo" adalah alat uji yang terlihat sebagai bagian produk. Untuk demo masih dapat diterima, tetapi harus digerbangi sebelum build non-demo.

#### L-03 Fallback router tidak terjangkau

**Lokasi:** `FrontEnd/pelanggan/lib/core/router/app_router.dart:121-134`.

**Dampak:** seluruh 27 path inventory tertangani oleh `case`, sehingga cabang `default` dan `CustomerFoundationScreen` tidak pernah dipakai. Kode `routeParameterName` di cabang itu juga tidak pernah dieksekusi. Dead code menambah beban perawatan dan menyamarkan route yang benar-benar belum diimplementasikan.

#### L-04 Metode reset tidak terpakai

**Lokasi:** `FrontEnd/pelanggan/lib/features/ride/state/ride_controller.dart:74` dan `:278`, `FrontEnd/pelanggan/lib/features/delivery/state/delivery_controller.dart:69` dan `:148`, `FrontEnd/pelanggan/lib/features/food/state/food_controller.dart:288`, `FrontEnd/pelanggan/lib/features/account/state/account_controller.dart:250`.

**Dampak:** tidak ada pemanggil untuk `resetDraft`, `resetDemoRide`, `resetDemoFood`, `resetDemoDelivery`, atau `resetDemoAccount`. Metode ini tampak seperti jalur pembersihan yang siap dipakai, tetapi tidak terhubung ke logout atau aksi lain. Berhubungan langsung dengan M-01.

#### L-05 Registrasi order pembayaran hanya sekali dan memakai data pertama

**Lokasi:** `FrontEnd/pelanggan/lib/features/payment/state/payment_controller.dart:30-32` (`putIfAbsent`), `FrontEnd/pelanggan/lib/features/payment/presentation/payment_screens.dart:42-51` (registrasi dari query URL).

**Dampak:** bila sebuah order pertama kali dibuka tanpa nominal, data itu tersimpan permanen di `PaymentController`. Pembukaan berikutnya dengan nominal yang benar tidak memperbarui order. Saat ini pemicu utamanya adalah H-01, tetapi pola ini juga berisiko bila kelak ada beberapa titik masuk pembayaran.

#### L-06 Peringatan tap pada test responsif membuat sheet tidak benar-benar diuji

**Lokasi:** `FrontEnd/pelanggan/test/phase_3c_responsive_layout_test.dart:139-144`.

**Dampak:** pada viewport 320x480, `tester.tap` pada "Daftar 27 Layar" memperingatkan bahwa offset tidak kena hit test. Test tetap lulus karena peringatan bersifat non-fatal. Akibatnya isi sheet direktori tidak benar-benar dibuka dan digulir pada viewport tersebut, sehingga klaim "tidak ada overflow" untuk sheet itu belum terbukti di ukuran terkecil.

#### L-07 Status pembayaran ganda pada model order

**Lokasi:** `FrontEnd/pelanggan/lib/features/food/models/food_models.dart:169` (field `FoodPaymentStatus`), `FrontEnd/pelanggan/lib/features/food/presentation/food_order_status_screen.dart:136` (status yang ditampilkan berasal dari `PaymentScope`), `FrontEnd/pelanggan/lib/features/ride/models/ride_models.dart:184` dan `ride_controller.dart:257-270`.

**Dampak:** `FoodOrder.paymentStatus` tidak pernah diperbarui dan tidak dipakai untuk tampilan. Status pembayaran Riwayat, Detail, dan Status Makanan berasal dari `PaymentController`. Pada Ride, `RidePaymentStatus` hanya muncul di teks pembatalan. Dua sumber kebenaran ini belum menimbulkan salah tampil saat ini, tetapi rawan saat integrasi nyata masuk.

#### L-08 Tombol pembayaran Makanan tetap muncul setelah simulasi berhasil

**Lokasi:** `FrontEnd/pelanggan/lib/features/food/presentation/food_order_status_screen.dart:53-64`.

**Dampak:** setelah pembayaran disimulasikan berhasil, tombol "Lanjut ke Pembayaran (Demo)" tetap aktif dan membuka kembali layar pembayaran yang sudah berstatus berhasil. Tidak ada kerugian data, tetapi aksi tidak lagi relevan dan dapat membingungkan penguji.

## 6. Fitur yang belum terintegrasi

| Fitur | Keadaan saat ini | Alasan atau gate |
|---|---|---|
| Peta, lokasi perangkat, pencarian tempat | Stub dan input manual | TD-07 belum aktif (`AppConfig.isMapStub`) |
| OTP SMS/WhatsApp | Kode demo `123456` | TD-08 dan penyedia OTP belum ada |
| Matching Driver | Simulasi lokal | Backend Driver belum dihubungkan |
| Merchant, menu, ketersediaan | Repository lokal | Katalog merchant belum ada |
| Kurir dan pelacakan Kirim | Simulasi lokal | Aturan kurir dan tarif belum ditetapkan |
| Tarif dan pembayaran Kirim | Tidak ada nominal | CR001-TBD-02/08 |
| Ongkir, pajak, biaya layanan Makanan | Di luar total demo | CR001-TBD terkait Makanan |
| Status pesanan Makanan nyata | Simulasi tombol | CR001-TBD-10/11 |
| Gateway pembayaran, QRIS, e-wallet | Simulasi lokal | Provider dan aturan retry belum ditetapkan |
| Push notification, email, SMS | Daftar lokal | Tidak ada push token atau kanal resmi |
| Backend autentikasi dan sesi | State memori | Belum ada API dan penyimpanan aman |
| Persistensi order dan akun | Hilang saat app ditutup | Tidak ada database lokal atau server |
| Pemakaian ulang alamat tersimpan | Hanya di layar Akun | Celah integrasi internal (M-04) |
| Order aktif lintas layanan di Home | Hanya Ojek/Mobil | Celah integrasi internal (M-03) |
| Notifikasi dari order dan pembayaran | Tidak ada | Hanya pengaduan yang memicu notifikasi |
| SLA dan kanal pengaduan resmi | Pengaduan lokal | Tiket tidak dikirim ke tim dukungan |
| Aturan redemption promo | Kalkulator demo | Ketentuan bisnis belum ditetapkan |

## 7. Hasil analyze dan test

Perintah dijalankan dari `FrontEnd/pelanggan` pada 10 Desember 2026:

```
flutter analyze
flutter test
```

Hasil:

- `flutter analyze`: `No issues found!` dengan exit code 0, waktu 2,9 detik.
- `flutter test`: `All tests passed!` dengan 89 test lulus, exit code 0.
- Tidak ada test yang dihapus, dilewati, atau diubah pada audit ini.

Sebaran test:

| File | Jumlah deklarasi | Cakupan |
|---|---:|---|
| `phase_3c_auth_home_test.dart` | 8 | Splash, login/OTP, izin lokasi, kartu layanan Home |
| `phase_3c_responsive_layout_test.dart` | 1 | Lima viewport, seluruh inventory, state Home, login |
| `phase_3d_ride_flow_test.dart` | 19 | Validasi, tarif, siklus order, double submit, pembatalan, handoff |
| `phase_3e_food_delivery_test.dart` | 20 | Merchant, keranjang, checkout, status, form Kirim, bukti serah |
| `phase_3f_payment_promo_test.dart` | 15 | Metode bayar, retry, kedaluwarsa, promo, viewport sempit |
| `phase_3g_customer_activity_account_test.dart` | 14 | Agregasi, filter, detail, alamat, pengaduan, notifikasi, overflow |
| `widget_test.dart` | 4 | Smoke test app dan route pembayaran |

Peringatan yang muncul: satu peringatan `tap()` pada `phase_3c_responsive_layout_test.dart:140` karena offset "Daftar 27 Layar" tidak kena hit test di viewport 320x480. Peringatan ini non-fatal dan sudah ada sebelum audit. Dampaknya dicatat sebagai L-06.

Celah bukti test yang relevan dengan temuan:

- Tidak ada test yang menekan "Buka Pembayaran (Demo)" pada Status Antar (H-01).
- Tidak ada test logout lalu login ulang yang memeriksa order, alamat, dan pengaduan (M-01).
- Tidak ada test deep link tanpa sesi ke route terproteksi (M-02).
- Tidak ada test Home setelah order Makanan atau Kirim aktif (M-03).
- Tidak ada test yang memakai alamat tersimpan sebagai titik jemput atau alamat antar (M-04).
- Tidak ada test yang membuka Status Pembayaran dari Detail Aktivitas.

Build APK dan Web tidak dijalankan ulang. Artefak Phase 3G masih ada: `build/app/outputs/flutter-apk/app-debug.apk` dan `build/web`. Audit ini tidak mengubah kode, sehingga build ulang tidak diperlukan dan tidak diminta.

## 8. Bukti dan batasan

**Bukti yang diperiksa:**

- Inventory dan route: `core/router/customer_routes.dart`, `core/router/app_router.dart`.
- Dependency dan lifecycle controller: `lib/app.dart`, seluruh file `state/*_scope.dart` dan `state/*_controller.dart`.
- Alur Ojek/Mobil: layar destination, confirm, searching, pickup, in-trip, cancel, completed, dan `RideController`.
- Alur Makanan: merchant list, merchant detail, checkout, order status, `FoodController`, `DemoFoodRepository`.
- Alur Kirim: create, confirm, order status, `DeliveryController`, model status dan validasi.
- Pembayaran dan promo: `PaymentController`, `PromoController`, layar status/QRIS/e-wallet, `PromoEntryCard`.
- Aktivitas dan detail: `ActivityAggregator`, model aktivitas, layar Aktivitas dan Detail.
- Akun, bantuan, notifikasi: controller dan repository akun, layar Akun, Bantuan, Notifikasi.
- Test: tujuh file test, termasuk peringatan responsif dan cakupan per alur.

**Batasan:**

- Audit ini tidak melakukan klik manual pada emulator atau perangkat. Verifikasi perilaku bersandar pada pembacaan kode, test widget yang ada, dan hasil `flutter analyze`/`flutter test`.
- Tidak ada pengujian backend, jaringan, database, peta, kamera, atau gateway pembayaran karena semuanya tidak terhubung.
- Mock UI dan state in-memory bukan bukti integrasi backend. Semua klaim "berfungsi" berarti berfungsi sebagai DEMO lokal.
- Severity adalah penilaian audit, bukan keputusan produk. Khusus H-01, keputusan antara menghapus tombol atau menonaktifkannya menunggu review.
- Working tree berisi perubahan lintas fase. Audit tidak melakukan reset, clean, atau penghapusan file. Satu-satunya file yang ditulis pada audit ini adalah laporan ini.

## 9. Rekomendasi prioritas

Urutan ini untuk Phase 3I, bukan untuk dikerjakan pada audit ini.

**P0: hentikan klaim pembayaran Kirim yang tidak dapat dipenuhi**

- Tangani H-01 sebelum demo berikutnya. Pilihan paling aman: hapus tombol pembayaran dari Status Antar sampai tarif Kirim ditetapkan. Alternatif: nonaktifkan tombol, ubah label menjadi "Pembayaran belum tersedia", dan tampilkan alasan.
- Samakan teks Status Antar, Detail Aktivitas, dan Status Pembayaran. Jangan menampilkan dua pesan yang bertentangan pada satu alur.
- Tambahkan test yang memastikan tidak ada aksi pembayaran aktif untuk order tanpa nominal.

**P1: rapikan batas sesi dan navigasi**

- Putuskan apakah logout harus mengosongkan seluruh state demo. Bila ya, panggil metode reset yang sudah ada secara terpusat dan tambahkan test logout lalu login ulang.
- Tambahkan guard sesi pada router, minimal untuk Home, Aktivitas, Akun, Bantuan, dan Notifikasi. Arahkan ke Login bila belum terautentikasi, atau beri state "masuk untuk melanjutkan".
- Satukan sumber order aktif untuk Home, atau ubah label kartu menjadi khusus Ojek/Mobil agar tidak menjawab untuk semua layanan.

**P2: sambungkan fitur Akun ke alur nyata**

- Pakai alamat tersimpan sebagai pilihan titik jemput Ojek/Mobil, alamat antar Makanan, dan alamat jemput/tujuan Kirim. Hilangkan chip statis di Home atau turunkan dari data Akun.
- Tetapkan apakah "Transaksi" berarti order selesai atau pembayaran berhasil. Bila tetap order selesai, perbaiki teks empty state dan tampilkan nominal "belum tersedia" secara eksplisit untuk Kirim.
- Tambahkan notifikasi lokal untuk perubahan status order dan hasil pembayaran, atau nyatakan tegas bahwa notifikasi hanya untuk pengaduan.

**P3: bersihkan sisa demo dan dead code**

- Gerbangi direktori 27 layar dan kontrol simulasi di balik mode debug, atau pindahkan dari area "Pesanan Aktif".
- Hapus cabang `default` router yang tidak terjangkau dan kode parameter yang tidak terpakai, atau ubah menjadi guard yang benar-benar berfungsi.
- Hapus atau gunakan `resetDemo*` dan `resetDraft` agar tidak menyesatkan.
- Perbaiki peringatan tap pada test responsif dan pastikan sheet benar-benar diuji pada 320x480.
- Kurangi duplikasi `FoodPaymentStatus` dan `RidePaymentStatus` bila status pembayaran sudah sepenuhnya dimiliki `PaymentController`.

## 10. Kesimpulan kesiapan Phase 3I

Audit Phase 3H selesai. Customer App memiliki 27 screen yang seluruhnya terhubung ke router, state demo yang konsisten di dalam setiap alur, analisis statis bersih, dan 89 test yang lulus. Tidak ditemukan Critical dan tidak ada indikasi crash pada jalur yang diuji.

Kesiapan menuju Phase 3I: **siap dengan syarat**.

Syarat sebelum implementasi Phase 3I:

1. Review memutuskan penanganan H-01. Jangan menambah integrasi pembayaran Kirim sebelum tarif dan aturan pembayarannya ditetapkan.
2. Review menyetujui prioritas Medium, terutama keputusan logout dan guard sesi, karena keduanya menyentuh perilaku lintas screen.
3. Tetap pertahankan inventory 27 screen. Phase 3I tidak boleh menambah screen atau route produksi tanpa pembaruan matriks fitur resmi.

Tidak ada pekerjaan Phase 3I yang dimulai pada audit ini. Laporan ini menjadi dasar review dan keputusan prioritas.
