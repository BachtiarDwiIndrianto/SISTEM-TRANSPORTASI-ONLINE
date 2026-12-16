# PHASE 4B — Driver Foundation & Design System Report

**Project:** OJEK ONLINE  
**Target:** `FrontEnd/driver`  
**Baseline:** Phase 4A audit, 11 December 2026  
**Design:** Urban Prestige — Burnished Amber  
**Scope:** Foundation, gate consistency, phone viewport interaction tests  
**Status:** Phase 4B complete; Phase 4C not started

## 1. Ringkasan perubahan

Fondasi tetap menggunakan composition root `DriverApp`, `DriverScope`, `DriverAppController`, `LocalDriverDemoRepository`, GoRouter dan inventory 18 route. Tidak ada dependency baru, backend, persistensi, permission Android, atau integrasi layanan nyata.

Perbaikan utama:

- Test logout dan login sekarang melakukan swipe scroll sungguhan sebelum mengetuk kontrol di bawah viewport. Pengujian mencakup 320×480, 320×640, 360×640, 400×689, dan 412×915.
- Test bantuan memverifikasi TD-21 tetap gated. Form/penyimpanan complaint lokal dihapus dari UI, model, dan controller sehingga tidak ada jalur yang dapat disalahartikan sebagai laporan terkirim atau diterima.
- SOS tetap hanya simulasi lokal. Label dan snack bar menyebut bahwa tidak ada pihak yang dihubungi.
- Reset session juga mereset urutan ID notifikasi agar state sesi baru benar-benar dimulai ulang.
- Tipografi menyebut Outfit, Plus Jakarta Sans, dan JetBrains Mono dengan fallback platform `Roboto`/`monospace`. Font resmi tidak ditemukan dan tidak dikarang atau diklaim terpasang.

## 2. File dibuat/diubah

Laporan ini dibuat pada `documentation/DRIVER_PHASE_4B_FOUNDATION_REPORT.md`.

File source yang diubah pada Phase 4B:

- `FrontEnd/driver/lib/features/account/presentation/driver_account_screens.dart` — Help screen menjadi stateless; TD-21 ditampilkan sebagai gate; complaint form/aksi dihapus; SOS DEMO memberi konfirmasi lokal yang eksplisit.
- `FrontEnd/driver/lib/features/driver/state/driver_app_controller.dart` — complaint state/mutator dihapus; sequence ID di-reset saat sesi dibersihkan.
- `FrontEnd/driver/lib/features/driver/models/driver_models.dart` — model complaint DEMO yang tidak lagi digunakan dihapus.
- `FrontEnd/driver/lib/core/theme/app_typography.dart` — keluarga font resmi ditambahkan ke TextStyle dan fallback Android/platform ditetapkan.
- `FrontEnd/driver/test/widget_test.dart` — gesture scroll nyata pada aksi offscreen, verifikasi TD-21, reset sequence, dan login/Home pada lima ukuran viewport.

Konfigurasi Android dan dependency tidak diubah. Perubahan lokal yang sudah ada di file lain tetap dipertahankan.

## 3. Perbaikan tiga test gagal Phase 4A

### Logout resets order/session state

Tes semula mengetuk tombol logout yang pusatnya berada di y=664, melewati batas test viewport default 800×600. Akun dirender di `ListView` yang dapat discroll; alur aplikasi tidak memberi akses scroll pada tester karena tes langsung melakukan tap. Tes sekarang menggeser daftar ke atas, mengetuk logout, mengonfirmasi, lalu memverifikasi autentikasi, profil, kendaraan, order, notifikasi dan online state telah kosong/offline. Tes juga memastikan ID notifikasi sesi selanjutnya mulai dari `driver-notice-1`.

### Complaint and SOS interaction

Tes lama juga mengetuk SOS tanpa scroll, dan menggunakan `pumpAndSettle` yang dapat melewati snackbar yang memang sementara. Pemeriksaan mengungkap isu requirement tambahan: UI/controller menerima complaint meski TD-21 tercatat gated. Jalur complaint sekarang dihilangkan sampai keputusan tersedia; tes memastikan gate tampil dan tidak ada field atau tombol simpan complaint. Tes menggeser daftar ke SOS, melakukan tap, lalu memverifikasi notifikasi/snakbar menjelaskan simulasi tidak menghubungi siapa pun.

### Login dan navigasi pada 320×480

Pada lebar 320 dan tinggi 480, tombol login terletak sekitar y=544. Layar menggunakan konten vertikal yang scrollable; kegagalan terjadi karena tes melakukan tap tanpa swipe. Tes kini mensimulasikan swipe sebelum tap dan menjalankan login serta verifikasi akses switch Home pada lima ukuran yang diminta.

Tidak ada test yang dilonggarkan untuk menyembunyikan perilaku gagal. Scroll yang digunakan merupakan gesture pengguna pada `ListView` yang aktif.

## 4. Status foundation dan state management

- Composition root dan route guard dipertahankan. Auth/session tetap satu controller yang diberikan melalui `DriverScope`; tidak ada controller paralel atau dependency injection framework baru.
- State profile, kendaraan, dokumen, order, notifikasi, autentikasi, dan online demo tetap berasal dari `DriverAppController`. Screen hanya menyimpan state presentasi lokal yang bersifat sementara.
- `resetDemoSession()` membersihkan session dan mengirim notifikasi perubahan. ID sequence di-reset bersama data agar sesi baru tidak membawa state internal sebelumnya.
- `LocalDriverDemoRepository` tetap menjadi fixture DEMO untuk empat jenis assignment. Tidak ada adapter network atau database.
- Complaint tidak lagi menjadi domain state karena TD-21 belum disetujui. SOS hanya menambahkan notifikasi sesi lokal.
- Empty/error state dan GoRouter redirect/inventory 18 tidak diubah. Test inventory 18 tetap lulus.

## 5. Design system dan font

- Warna token yang diuji pada Phase 4A tetap: Deep Navy `#162B4D`, Warm Off-White `#FAF8F5`, Charcoal `#1E242B`, Amber `#B45309`, Bright Amber `#D97706`.
- Spacing, radius, surface, input, button, card, status badge, navigation, dialog dan bottom sheet yang ada dipertahankan; tidak ada identitas visual baru.
- Heading memakai keluarga Outfit; teks umum Plus Jakarta Sans; angka mono JetBrains Mono. Setiap style memiliki fallback `Roboto`; angka mono memiliki fallback `monospace`.
- Scan repository untuk `.ttf`/`.otf` source assets tidak menemukan font brand; hanya asset hasil build Material/Cupertino. Tidak ada file lisensi font resmi yang dapat diverifikasi. Karena itu tidak ada font ditambahkan ke `pubspec.yaml`; fallback aman dipakai dan kebutuhan aset font resmi tetap terbuka.
- Pemeriksaan pada tahap ini memvalidasi fallback dan layout test, bukan pixel comparison terhadap Stitch atau audit rasio kontras setiap pasangan warna.

## 6. Responsive layout

`DriverScreenShell` memakai konten vertikal scrollable; aksi form, logout, dan SOS tetap dapat dicapai dengan swipe ketika konten melebihi tinggi layar. Test login dan navigasi Home lulus pada:

| Viewport | Hasil |
|---|---|
| 320×480 | Lulus |
| 320×640 | Lulus |
| 360×640 | Lulus |
| 400×689 | Lulus |
| 412×915 | Lulus |

Setiap viewport memeriksa Home switch berada di area layar dan `tester.takeException()` tidak menemukan overflow/layout exception pada login maupun Home. Logout dan SOS juga diuji melalui swipe di layar scrollable. Pemeriksaan ini adalah widget test Flutter, bukan pengujian perangkat Android fisik, IME aktual, atau semua layar pada kelima ukuran.

## 7. Status gate

| Gate | Status Phase 4B |
|---|---|
| TD-11 tarif | Tetap nonaktif; tidak ada tarif dihitung. |
| TD-13 arrived/cancel | Tetap nonaktif. |
| TD-14 pembayaran Tunai | Tetap `PENDING`; tidak ada konfirmasi lunas. |
| TD-15 pendapatan/komisi | Tetap kosong/gated; tidak ada angka atau saldo rekaan. |
| TD-18 push | Tetap stub; notifikasi in-app lokal saja. |
| TD-21 complaint | Tetap gated di metadata dan UI; mutator/model complaint dihapus. Tidak ada laporan yang dibuat/dikirim. |
| TD-22 bantuan/kontak | Tidak ada kontak atau saluran eksternal yang ditampilkan/diaktifkan. |
| TD-27 dokumen privat | Tetap stub; tidak ada upload/storage privat. |
| TD-36 eligibility kendaraan | Flow DEMO Ojek/Mobil tetap mensyaratkan jenis kendaraan cocok; tidak ada eligibility server/multi-kendaraan. |
| TD-37 lokasi/foreground | Tetap stub; tidak ada GPS atau foreground service. |
| FOOD/DELIVERY | Assignment informasional; order transition tetap ditolak. |

## 8. Status Android configuration

Tidak ada perubahan pada Android configuration. `applicationId` dan namespace tetap `com.example.driver` karena identitas package resmi belum ditemukan pada dokumen yang diperiksa. Signing release masih menggunakan debug signing seperti baseline; tidak dibuat signing key baru. `minSdk` tetap maksimal antara default Flutter dan API 24; `targetSdk` mengikuti nilai Flutter Gradle plugin. Manifest tidak diberi permission tambahan. Identitas package dan signing tetap pekerjaan sebelum distribusi, bukan diubah dengan asumsi pada Phase 4B.

## 9–10. Validasi

| Perintah | Hasil |
|---|---|
| `flutter analyze` | Exit 0 — `No issues found!` |
| `flutter test --reporter=expanded` | Exit 0 — seluruh 9 test lulus, termasuk login/order flow, logout reset, TD-21/SOS, 18 route dan lima ukuran viewport. |

Validasi Flutter menggunakan Flutter 3.47.9 / Dart SDK 3.13.7 dari baseline audit. Tidak ada dependency atau lockfile yang diubah.

## 11. Temuan tersisa

- Outfit, Plus Jakarta Sans, dan JetBrains Mono memerlukan file aset resmi beserta lisensinya agar sesuai secara visual; fallback saat ini berarti brand font belum benar-benar terpasang.
- Package ID Android resmi belum ditetapkan/ditemukan; jangan mengganti placeholder sebelum keputusan itu tersedia.
- Release signing belum disiapkan dan tetap menggunakan debug signing.
- Keluhan tetap tidak tersedia sampai TD-21 diputuskan. Bantuan kontak eksternal tetap menunggu TD-22.
- Login, OTP, GPS, peta, push, pembayaran, database, dan state lintas restart tetap tidak terintegrasi; sesuai scope Phase 4B DEMO lokal.
- Validasi tidak mencakup build APK release, device fisik, dialog pada lima viewport, atau pixel comparison terhadap desain Stitch.

**Stop condition:** Phase 4B selesai. Phase 4C belum dimulai dan menunggu review.
