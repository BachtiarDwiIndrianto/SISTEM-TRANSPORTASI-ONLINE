# Customer Phase 3I-B2: Saved Addresses & Favorites Integration

**Project:** OJEK ONLINE  
**Target:** `FrontEnd/pelanggan`  
**Status:** Selesai, DEMO lokal. Menunggu review sebelum Phase 3I-C.

## Arah UI

Reading this as: alur pemesanan lokal Customer untuk penggunaan mobile, memakai identitas PLAYFUL URBAN MOBILITY dan token Urban Prestige yang sudah ada, dial ENERGY 2 / RHYTHM 2 / MOTION 1. Picker memakai daftar Material agar detail label dan teks alamat mudah dipindai tanpa menyeragamkan bentuk tiap layanan. Bookmark menandai alamat tersimpan, bintang menandai favorit tujuan, dan transisi sheet hanya membuka konteks pemilihan.

## Akar masalah M-04

Alamat dan favorit telah dikelola oleh `CustomerAccountController`, tetapi alur pemesanan tidak membaca controller tersebut. Form Ojek/Mobil memakai input manual dan opsi tujuan demo dari repository Ride. Checkout Makanan dan form Kirim hanya menerima teks manual. Home memperoleh shortcut Rumah/Kantor statis dari repository Home, terpisah dari data Akun. Perubahan dan penghapusan alamat di Akun karena itu tidak tercermin pada alur tersebut.

## Model yang tersedia

`SavedAddress` menyediakan field berikut:

- `id`: identitas alamat.
- `label`: nama yang diberikan pelanggan, misalnya Rumah atau Kantor.
- `address`: teks alamat.
- `isFavorite`: penanda tujuan favorit.
- `isDemo`: penanda data DEMO.

Tidak ada koordinat, data geocoding, ataupun jenis favorit selain alamat. `CustomerAccountController` menyediakan daftar alamat dan favorit, pencarian berdasarkan ID, tambah, edit, hapus, toggle favorit, serta `resetDemoAccount()`. `favoriteAddresses` adalah subset `addresses` dengan `isFavorite == true`; tidak ada model atau dukungan favorit merchant.

## Integrasi

- **Ojek/Mobil:** picker alamat tersimpan tersedia terpisah untuk titik jemput dan tujuan. Picker tujuan favorit hanya membaca alamat yang ditandai favorit. Detail label dan teks alamat ditampilkan pada pilihan. Opsi tujuan demo lama tetap tersedia.
- **Makanan:** checkout dapat memilih alamat untuk penerima; nilai terpilih masuk ke `FoodCheckoutDraft`.
- **Kirim:** picker titik jemput dan tujuan terpisah mengisi field yang sesuai pada `DeliveryDraft`.
- **Home:** shortcut Rumah/Kantor kini berasal dari `CustomerAccountController`. Shortcut hanya tampil bila label cocok dan teks alamat valid. Memilihnya membuka layar Ride yang sama dan mengisi field tujuan dengan teks alamat tersimpan. Data Rumah/Kantor statis di model dan repository Home dihapus.
- **Perubahan saat aplikasi terbuka:** opsi picker membaca `CustomerAccountController` melalui scope notifier, sehingga tambah, edit, toggle favorit, dan hapus terlihat tanpa restart.
- **Daftar kosong:** picker menampilkan empty state serta tombol menuju Akun untuk mengelola alamat. Pada Home, shortcut tanpa alamat valid disembunyikan.

## Snapshot, logout, dan batasan

Draft menyimpan nilai teks yang dipilih. Perubahan sumber di Akun tidak menulis ulang draft. Saat pesanan dibuat, Ride menyimpan objek `RideLocation`, sedangkan Makanan dan Kirim menyimpan teks alamat pada order masing-masing. Karena order tidak merujuk langsung ke `SavedAddress`, edit alamat sumber tidak mengubah draft/pesanan secara diam-diam. Integrasi tidak membuat koordinat, geocoding, atau jarak rute dari alamat tersimpan. Estimasi Ride tetap memakai simulasi DEMO yang sudah tersedia.

Logout tetap menjalankan `resetDemoAccount()` bersama reset controller sesi lainnya. Test Phase 3I-A2 memverifikasi alamat dan favorit kosong setelah logout dan tetap kosong setelah sesi berikutnya masuk. Favorit merchant belum didukung model; perilaku tersebut tidak ditambahkan.

## File diperiksa

Model dan state Akun, repository demo Akun, layar Akun, model/controller/repository dan alur Ride, model/controller dan checkout Makanan, model/controller/form create/confirm Kirim, Home beserta model dan repository, router Customer, `app.dart`, serta test sesi Phase 3I-A2 dan inventory layar.

## File diubah

- `FrontEnd/pelanggan/lib/features/common/saved_address_picker.dart`: picker dan empty state alamat bersama.
- `FrontEnd/pelanggan/lib/features/ride/presentation/ride_destination_screen.dart`: pilihan alamat jemput, tujuan, favorit, dan alamat awal dari shortcut Home.
- `FrontEnd/pelanggan/lib/features/food/presentation/food_checkout_screen.dart`: pilihan alamat checkout.
- `FrontEnd/pelanggan/lib/features/delivery/presentation/delivery_create_screen.dart`: pilihan alamat jemput dan tujuan.
- `FrontEnd/pelanggan/lib/features/home/customer_home_screen.dart`: shortcut dinamis dari AccountController, termasuk pengisian tujuan.
- `FrontEnd/pelanggan/lib/features/home/models/home_models.dart` dan `data/demo_home_repository.dart`: menghapus model/data shortcut statis.
- `FrontEnd/pelanggan/lib/core/router/app_router.dart`: meneruskan alamat terpilih Home ke layar Ride yang sudah ada.
- `FrontEnd/pelanggan/test/phase_3i_b2_saved_addresses_test.dart`: regresi integrasi.
- `documentation/CUSTOMER_PHASE_3I_B2_REPORT.md`: laporan fase ini.

Tidak ada screen atau route baru. Inventory tetap 27 screen unik.

## Test dan validasi

Test baru mencakup Ojek, Mobil, favorit tujuan, tambah/edit/hapus alamat tanpa restart, empty state dan tautan Akun, shortcut Rumah/Kantor, checkout Makanan, field jemput/tujuan Kirim, snapshot order, serta inventory 27 screen.

- `flutter analyze` — lulus, `No issues found!`.
- `flutter test` — lulus, seluruh 117 test.
- Test logout Phase 3I-A2 termasuk dalam suite dan lulus.
- Suite menampilkan satu peringatan hit-test nonfatal dari test layout lama `phase_3c_responsive_layout_test.dart`; suite tetap lulus.

## Temuan tersisa

- Model favorit hanya mendukung alamat; merchant favorit tidak dapat diintegrasikan pada tahap ini.
- Model alamat tidak menyediakan koordinat/geocoding. Alamat tersimpan hanya berupa teks dan tidak menghasilkan rute atau jarak nyata.
- Peringatan hit-test nonfatal pada test layout Phase 3C tetap ada dan berada di luar cakupan fase ini.

## Antislop Delivery Gate

**Block 1: Hard Gate**

- R-02 PASS: tidak ada em dash pada copy UI baru atau judul laporan.
- R-03 PASS: picker dan daftar dapat di-scroll; suite responsif lama lulus.
- R-17 PASS: tidak ada statistik baru.
- R-18 PASS: tidak ada testimonial baru.
- R-23 PASS: tidak ada aset visual baru.
- R-24 PASS: CTA empty state menuju layar Akun yang ada.
- R-25 PASS: warna teks memakai tema Material aplikasi; tidak ada pasangan warna custom.
- R-26 PASS: semua tombol membuka picker, memilih alamat, atau membuka Akun.
- R-27 PASS: empty state tersedia; pembacaan sumber data sinkron dalam memori, tanpa proses loading/error.
- R-28 PASS: tidak ada FAQ baru.
- R-32 PASS: kontrol Flutter native memakai focus dan aktivasi keyboard bawaan.
- R-33 PASS: perubahan ditulis langsung pada source Flutter.
- R-34 PASS: tidak ada theme toggle atau tema baru.
- R-35 PASS: test widget mengoperasikan picker, empty CTA, Home shortcuts, field layanan, dan alur seleksi; `flutter test` lulus.
- R-36 PASS: tidak ada klaim performa, keamanan, atau kepatuhan baru.
- R-37 PASS: arah UI mengikuti Design Freeze Customer yang dibaca sebelum perubahan; dial dicatat pada bagian Arah UI.
- R-38 PASS: alamat yang tampil berasal dari model Account DEMO lokal.
- R-39 PASS: tombol dan ListTile native berlabel, fokus, dan state aktif Material.
- R-40 PASS: tidak ada media, script pihak ketiga, atau angka performa.

**Block 2: Purpose-Gate**

- R-01 PASS: tidak ada gradient atau glow baru.
- R-04 PASS: bookmark mengidentifikasi alamat tersimpan; bintang mengidentifikasi favorit tujuan.
- R-06 PASS: tipografi mewarisi tema Customer yang sudah ada.
- R-07 PASS: tidak ada pola latar baru.
- R-08 PASS: tidak ada panah dekoratif baru.
- R-09 PASS: tidak ada badge baru.
- R-10 PASS: tidak ada glassmorphism.
- R-12 PASS: tidak ada shadow baru.
- R-13 PASS: tidak ada glow.
- R-14 PASS: tidak ada grid kartu fitur.
- R-19 PASS: hanya transisi bottom sheet Material untuk membuka konteks pemilihan.
- R-22 PASS: tidak ada ilustrasi.

**Block 3: Liveliness**

- PASS: dial ENERGY 2 / RHYTHM 2 / MOTION 1 tercatat pada Arah UI.
- PASS: komposisi mengikuti tiap form layanan yang berbeda.
- PASS: pilihan alamat menjadi fokus sheet; field layanan tetap menjadi fokus form.
- PASS: label, alamat, dan kontrol dipisahkan dalam baris yang mudah dipindai.
- PASS: bintang berfungsi sebagai aksen penanda favorit.
- PASS: hierarki label alamat yang sama dipakai pada pilihan dan shortcut Home.
- PASS: Design Read mengikuti identitas PLAYFUL URBAN MOBILITY dan token Urban Prestige di Design Freeze.

**Block 4: Craftsmanship & Quality Locks**

- C-1 PASS: setiap ikon dan aksi punya fungsi sumber, favorit, pemilihan, atau navigasi Akun.
- C-2 PASS: semua kontrol baru beraksi dan diuji.
- C-3 PASS: tidak ada bagian baru yang hanya mengisi template.
- C-4 PASS: empty state, interaksi keyboard Material, dan test responsif tersedia.
- C-5 PASS: tidak ada klaim yang dibuat-buat.
- R-05 PASS: tidak ada susunan section template baru.
- R-11 PASS: radius mengikuti komponen tema yang ada.
- R-15 PASS: label aksi menyebut tujuan nyata, termasuk “Kelola alamat di Akun”.
- R-16 PASS: tidak ada buzzword pemasaran.
- R-20 PASS: integrasi mempertahankan konteks alamat tersimpan Customer dan identitas tema lokal.
- R-21 PASS: tidak ada dark mode atau perubahan tema.
- R-29 PASS: tidak ada warna baru.
- R-30 PASS: tidak meniru produk lain.
- R-31 PASS: alasan pilihan picker, ikon, hierarki, dan transisi dicatat di Arah UI.

**Phase 3I-B2 berhenti di sini. Menunggu review sebelum Phase 3I-C.**
