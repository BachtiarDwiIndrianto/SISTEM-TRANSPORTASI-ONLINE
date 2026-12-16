# PHASE 4A — Driver App Repository Audit & Implementation Blueprint

**Project:** OJEK ONLINE  
**Target:** `FrontEnd/driver`  
**Platform:** Flutter Android  
**Audit date:** 11 December 2026 (Asia/Jakarta)  
**Scope:** Read-only source/documentation audit; no implementation changes  
**Design baseline:** Urban Prestige — Burnished Amber, Design Freeze Final 9 December 2026

## 1. Ringkasan kondisi proyek

Driver merupakan aplikasi Flutter terpisah dengan 18 route resmi. Setiap route saat ini dipetakan ke screen khusus; tidak ada route resmi yang jatuh ke `DriverFoundationScreen`. Aplikasi sudah memiliki tema/token, reusable widgets, model domain sederhana, controller `ChangeNotifier`, repository DEMO lokal, onboarding/auth simulasi, alur order Ojek/Mobil, riwayat, akun, bantuan, dan notifikasi.

Implementasi saat ini adalah prototipe DEMO berbasis memori, bukan aplikasi Driver produksi. Tidak ada API client aktif, database, persistensi lintas sesi, GPS, peta, push notification, penyimpanan dokumen privat, atau layanan payment. Ojek dan Mobil memiliki alur state lokal. FOOD dan DELIVERY hanya ditampilkan sebagai assignment informasi; controller menolak transisi order untuk kedua layanan itu. Harga, pembayaran tunai, pendapatan/komisi, pembatalan, konfirmasi tiba, dan sejumlah bantuan tetap tidak diaktifkan sesuai gate.

Semua 18 layar memiliki UI khusus, tetapi cakupan interaksi belum seragam dan beberapa layar hanya menyajikan empty/gated state. Dengan definisi status pada tabel di bawah: **1 tersedia**, **17 parsial**, **0 placeholder**, **0 belum tersedia**. Status layar tidak menyatakan kesiapan produksi.

Validasi yang diminta dapat dijalankan setelah mengakses cache SDK di luar workspace. `flutter analyze` selesai tanpa issue. `flutter test` gagal pada 3 dari 9 tes: logout, complaint/SOS, dan viewport 320×480. Android toolchain tersedia; `flutter doctor -v` memberi peringatan tentang executable Dart yang berbeda dari SDK Flutter dan Visual Studio yang tidak terpasang (Visual Studio tidak dibutuhkan untuk target Android).

## 2. Struktur repository

```text
FrontEnd/driver/
├── android/                    # Gradle Kotlin DSL, manifest, MainActivity, resources
├── assets/                     # Tidak ditemukan file aset proyek
├── lib/
│   ├── app.dart, main.dart     # Composition root dan entry point
│   ├── core/
│   │   ├── config/             # AppConfig dan flag stub
│   │   ├── router/             # GoRouter dan 18 route inventory
│   │   ├── services/           # Integration stubs
│   │   ├── theme/              # Warna, tipografi, spacing, radius, ThemeData
│   │   └── widgets/            # Tombol, input, states, surfaces, nav, primitives
│   └── features/
│       ├── account/presentation/
│       ├── auth/presentation/
│       ├── common/             # Shell bersama dan foundation screen (tidak dipakai route)
│       ├── driver/data,models,state/
│       ├── history/presentation/
│       ├── home/
│       ├── onboarding/presentation/
│       └── orders/presentation/
├── test/widget_test.dart
├── pubspec.yaml, pubspec.lock, analysis_options.yaml
└── README.md                   # Masih README template Flutter
```

Kode screen dikelompokkan ke beberapa file presentasi besar; fitur belum seluruhnya dipisah menjadi data/domain/presentation layers. Folder iOS dan desktop/web scaffold juga ada, namun target audit ini Android.

## 3–4. Inventaris 18 screen resmi dan temuan

ID dan nama mengikuti `DriverRoutes.inventory` di kode serta rekonsiliasi terhadap Design Freeze Final/Feature-to-Screen Matrix Final. Route keluar/masuk yang disebut adalah alur yang tampak di kode; parameter dinamis memakai ID order sesi lokal.

| ID | Nama Screen | Route | Status | Temuan |
|---|---|---|---|---|
| SCR-DRV-001 | Splash Screen Driver | `/splash` | Tersedia | Screen dan perpindahan ke Masuk tersedia. Tidak memulihkan sesi persisten; sesi DEMO disimpan di memori. Masuk → SCR-DRV-002. |
| SCR-DRV-002 | Masuk & Pemulihan Sandi | `/auth/login` | Parsial | Form DEMO tervalidasi lokal, login menerima kredensial simulasi; pemulihan sandi hanya informasi/stub. Masuk menuju Beranda; tautan registrasi → SCR-DRV-003. Tidak ada autentikasi server. |
| SCR-DRV-003 | Registrasi Akun Driver | `/auth/register` | Parsial | Form dan consent lokal; lanjut ke SCR-DRV-004. Tidak membuat akun server atau mengirim data. |
| SCR-DRV-004 | Verifikasi Kode OTP | `/auth/otp` | Parsial | OTP tetap `123456` untuk DEMO; berhasil ke SCR-DRV-005. Tidak ada provider OTP, expiry, resend, atau verifikasi jarak jauh. |
| SCR-DRV-005 | Lengkapi Profil & Dokumen | `/onboarding/profile-documents` | Parsial | Checklist status dokumen dapat diubah lokal, tanpa foto/file upload atau penyimpanan privat. Lanjut ke SCR-DRV-006. Gate storage TD-27 belum selesai. |
| SCR-DRV-006 | Data & Pilih Kendaraan | `/vehicles` | Parsial | Input kendaraan Ojek/Mobil dan validasi lokal; kendaraan tunggal aktif. Tidak mendukung upload STNK atau multi-kendaraan/approval per kendaraan. Lanjut ke SCR-DRV-007. |
| SCR-DRV-007 | Status Verifikasi Mitra | `/onboarding/verification-status` | Parsial | Status simulasi dan navigasi ke Beranda/lanjut onboarding; tidak ada keputusan Admin atau status server. Bergantung pada state profil/dokumen/kendaraan lokal. |
| SCR-DRV-008 | Beranda Driver - OJEK ONLINE | `/home` | Parsial | Status online, antrean offer Ojek/Mobil, order aktif, error/offline scenario dan navigasi tersedia lokal. Tidak ada matching/GPS/network nyata. Home juga memuat fasilitas DEMO dan direktori 18 layar. |
| SCR-DRV-009 | Permintaan Pesanan Masuk | `/offers/:offerId` | Parsial | Rincian assignment dan terima/tolak Ojek/Mobil jika online dan kendaraan cocok. FOOD/DELIVERY informasional saja dan kontrol transisi tidak tersedia. Tidak ada expiry/matching, tarif, atau respons server. Masuk dari offer Home; terima → SCR-DRV-010; tolak → Home. |
| SCR-DRV-010 | Menuju Penjemputan | `/trips/:orderId/pickup` | Parsial | Transisi lokal ke perjalanan dimulai setelah konfirmasi. Tidak ada peta, navigasi, GPS, DRIVER_ARRIVED, atau pembatalan; TD-13 dicatat sebagai gate. Masuk setelah menerima offer; lanjut → SCR-DRV-011. |
| SCR-DRV-011 | Perjalanan Berlangsung | `/trips/:orderId/in-trip` | Parsial | Status IN_TRIP lokal dan aksi selesaikan layanan. Tidak ada tracking, lokasi/jarak/waktu, komunikasi pelanggan, atau tarif final. Lanjut → SCR-DRV-012. |
| SCR-DRV-012 | Ringkasan & Tunai | `/trips/:orderId/summary` | Parsial | Ringkasan selesai dan pembayaran `PENDING`; nominal tidak dihitung. Tombol konfirmasi Tunai tidak aktif (TD-11/TD-14). Navigasi ke Home dan SCR-DRV-014. |
| SCR-DRV-013 | Riwayat Pesanan Driver | `/history` | Parsial | Menampilkan order selesai pada sesi aktif, filter lokal dan empty state. Tidak ada persistensi; filter Dibatalkan selalu kosong karena model status tidak memuat status cancelled. Item → SCR-DRV-014. |
| SCR-DRV-014 | Detail Riwayat Pesanan | `/history/:orderId` | Parsial | Snapshot order completed dari memori, state pembayaran pending, rincian finansial gated. Data hilang saat logout/reset dan route ID yang tidak ada menampilkan error. Kembali → SCR-DRV-013. |
| SCR-DRV-015 | Pendapatan Driver | `/earnings` | Parsial | UI periode dan pemilih tanggal ada; nilai bruto/komisi/net tidak disajikan dan screen menunjukkan empty/gated state TD-15. Tidak ada data pendapatan. |
| SCR-DRV-016 | Akun & Pengaturan Driver | `/account` | Parsial | Profil read-only, status verifikasi, kendaraan, info GPS/push stub, bantuan, dan logout. Logout seharusnya menghapus state; tes interaksi saat ini gagal pada tap tombol di viewport tes. |
| SCR-DRV-017 | Bantuan & Keluhan Driver | `/help` | Parsial | Bantuan, form complaint lokal, dan catatan SOS lokal tersedia; tidak menghubungi pihak luar. Ada konflik dengan gate TD-21: inventory menyebut keluhan gated, sementara controller/UI menerima dan mencatat complaint DEMO. Perlu keputusan apakah simulasi lokal boleh ditampilkan. |
| SCR-DRV-018 | Notifikasi Driver | `/notifications` | Parsial | Daftar in-app, read state, navigasi kontekstual ke order/verifikasi tersedia dalam memori. Push tidak dipakai; data hilang saat logout. |

### Navigasi dan perlindungan route

`createDriverRouter` menggunakan GoRouter, inventory route menjadi sumber definisi builder dan nama route ID. Route berparameter menawarkan fallback `unknown`, sementara screen memeriksa keberadaan order dan statusnya. Redirect melindungi route privat ketika belum authenticated dan mengarahkan sesi authenticated dari halaman auth/splash ke Home. Auth yang dimaksud hanya state controller lokal.

Bottom navigation tersedia dari shell untuk Home/History/Earnings/Account; ikon Home menuju Notifications. Aksi lain menggunakan `context.go`/`context.push`; dialog konfirmasi memakai Navigator. `DriverFoundationScreen` memiliki navigasi directory/next/back generik tetapi tidak dipakai oleh router inventory yang diperiksa. Penolakan dari detail offer tidak mensyaratkan online pada controller, walaupun UI menonaktifkan tombol ketika offline.

## 5. Status business flow

| Alur | Kondisi kode | Kesiapan / batas |
|---|---|---|
| Login DEMO | Login form dan controller lokal; registration + kode OTP DEMO | Bisa walkthrough lokal. Tidak ada auth/reset/OTP sungguhan atau persistensi sesi. |
| Dashboard | Beranda membaca session controller dan repository offer lokal | UI online/offline/error ada. Bukan availability produksi dan tidak mengirim lokasi. |
| Online/offline | `setOnlineDemo`; syarat auth, verification approved, kendaraan tersedia | Toggle memengaruhi alur lokal; login shortcut membuat status approved dan kendaraan demo. TD-36/TD-37 tetap memblokir Online produksi. |
| Terima/tolak order | Model status offered/enRoute/inTrip/completed/declined | Ojek/Mobil cocok dengan kendaraan aktif; satu active order. Tidak ada alasan penolakan, timeout atau claim atomik server. FOOD/DELIVERY tidak dapat di-accept/decline. |
| Detail pesanan | Alamat, layanan, merchant/item atau paket/penerima DEMO | Beberapa bidang placeholder DEMO; tidak ada tariff, expiry, atau data kontak sensitif. |
| Penjemputan/perjalanan | Mulai dan selesai order melalui controller lokal | Tidak melacak rute, jarak, kedatangan, chat, lokasi, atau lifecycle di background. TD-13 dan TD-37 belum dipenuhi. |
| Penyelesaian/pembayaran | Status layanan complete terpisah dari payment pending | Tunai hanya informasi; konfirmasi lunas ditiadakan sampai TD-14. Tarif final tidak dihitung (TD-11). QRIS/E-Wallet tidak terintegrasi. |
| Pembatalan | Tidak ada state atau aksi cancel Driver | Gated TD-13; belum dapat di-demo sebagai jalur berbeda. |
| Pendapatan | Screen tersedia namun data kosong/gated | Tidak ada angka palsu; nilai pendapatan/komisi memerlukan sumber dan TD-15. |
| Riwayat | Order completed dari memori controller | Tidak persisten dan tidak punya completed/cancelled server records atau pagination. |
| Profil | Profil/kendaraan/status verifikasi dari controller lokal | Read-only di akun; pendaftaran dapat mengubah data lokal. Tidak ada edit profil atau backend. |
| Notifikasi | In-app lokal dan mark-as-read | Tidak ada push, polling, Android notification channel atau penyimpanan. TD-18. |
| Bantuan/keselamatan | Complaint dan SOS mencatat state/notifikasi lokal dengan label DEMO | Tidak ada call/SMS/contact center. TD-22 belum memberi kontak; complaint in-app harus direkonsiliasi dengan TD-21 sebelum dianggap requirement aktif. |
| Makanan | Assignment sample berisi merchant/item; hanya ditampilkan | Tidak ada accept, pickup/preparation/delivery state machine, eligibility, tarif, payment, atau data backend. |
| Kirim Barang | Assignment sample berisi alamat/deskripsi/penerima | Hanya ditampilkan. Tidak ada bukti foto penerimaan, verifikasi, kendaraan/capability, state machine, tarif, atau payment. |

## 6. Model, state management, repository, dan persistensi

- Model ada di `features/driver/models/driver_models.dart`: profile, vehicle, order, notification, complaint; enum layanan mencakup Ojek/Mobil/Food/Delivery. Order state yang tersedia tidak mencakup arrived, cancelled, payment status, fare, maupun proof-of-delivery.
- `DriverAppController` adalah `ChangeNotifier`, disediakan melalui `DriverScope` (`InheritedNotifier`). Controller menjalankan auth/onboarding/order/notification/help transitions dan menyimpan semua koleksi dalam list/map memori.
- `LocalDriverDemoRepository` menghasilkan empat assignment sample dan timestamp saat ini. Belum ada interface repository abstraction yang terpisah, fake clock, data source remote atau repository persistence.
- Persistensi lokal tidak ditemukan: tidak ada SQLite/Drift, SharedPreferences, secure storage, file storage, atau penyimpanan lokal lain. Logout memanggil reset state di controller.
- `AppConfig` menyediakan nilai default `API_BASE_URL` dan `APP_ENV`, namun hasil pencarian source tidak menemukan HTTP client atau pemakai API aktif. Dependency pubspec juga tidak memuat klien jaringan. `.env.example` bukan bukti integrasi.
- Tidak ada perubahan dependency/lockfile yang dilakukan selama audit.

## 7. Design system dan aset

| Acuan Urban Prestige | Implementasi saat ini |
|---|---|
| Deep Navy `#162B4D` | Ada pada `AppColors.navyPrimary`. |
| Warm Off-White `#FAF8F5` | Ada pada `AppColors.warmBg`. |
| Charcoal `#1E242B` | Ada pada `AppColors.charcoal`. |
| Amber `#B45309` | Ada pada `AppColors.accent`. |
| Bright Amber `#D97706` | Ada pada `AppColors.accentBright`. |
| Outfit | Nama family display dideklarasikan di `AppTypography`; tidak ada file font di assets/pubspec. Runtime memakai fallback platform. |
| Plus Jakarta Sans | Nama family body dideklarasikan; font file tidak ditemukan/didaftarkan. |
| JetBrains Mono | Nama family mono dideklarasikan; font file tidak ditemukan/didaftarkan. |

Spacing, radius, warna semantik, TextTheme, surface/button/input/state primitives, bottom navigation dan shell bersama sudah ada. UI menggunakan Material icons. `assets/` tidak memuat aset proyek. Gap utama adalah font brand belum benar-benar terbundel, tampilan dibangun dari code tanpa hasil pixel comparison terhadap layar Stitch pada audit ini, serta beberapa baseline route hanya menyajikan status/placeholder data yang jujur. Tidak ada desain baru diusulkan; Phase 4B harus mengikuti spesifikasi resmi yang sudah dibekukan. Audit tidak mengklaim pemeriksaan visual pixel-level atau kontras semua kombinasi.

## 8. Konfigurasi Android, dependency, entry point, tests

- Dependency runtime: Flutter SDK, `go_router ^18.2.0`, `cupertino_icons ^1.0.8`. Dev: `flutter_test`, `flutter_lints ^6.0.0`. `pubspec.lock` dan `.dart_tool` sudah ada di workspace.
- Entry point `main.dart` menjalankan `DriverApp`; `app.dart` menginisialisasi controller, GoRouter, DriverScope dan MaterialApp dengan `AppTheme.light`.
- Android: Gradle Kotlin DSL; Java/Kotlin target 17; `minSdk` minimal API 24; namespace dan `applicationId` masih `com.example.driver`; release menggunakan debug signing dan terdapat TODO identitas/signing. Manifest tidak mendeklarasikan izin lokasi/notifikasi/file, selaras dengan tidak adanya integrasi tersebut saat ini. `windowSoftInputMode=adjustResize` terpasang.
- README masih template baru Flutter. Tidak ditemukan font/aset aplikasi. `.env.example` ada.
- Satu file test (`test/widget_test.dart`) berisi 9 test untuk auth, onboarding, order Ojek/Mobil, penolakan Food/Delivery, logout, support/SOS, route inventory, dan compact viewport.

## 9. Validasi teknis

Perintah yang diminta dijalankan pada 11 Desember 2026. Cache Flutter berada di luar workspace, sehingga Flutter CLI pertama kali tertahan oleh sandbox; pemeriksaan dilanjutkan dengan akses SDK yang disetujui. Tidak ada perubahan dependency/lockfile yang diminta atau dibuat.

| Pemeriksaan | Hasil |
|---|---|
| `flutter --version` | Flutter 3.47.9 stable, framework `c197ca5199`; Dart SDK Flutter 3.13.7. |
| `flutter doctor -v` | Android toolchain OK (SDK 36, Java 25, licenses accepted); 3 device target terdeteksi. Doctor memberi warning Dart pada PATH mengarah ke Dart SDK terpisah, serta Visual Studio tidak terpasang. Kategori Visual Studio hanya memengaruhi Windows desktop, bukan Android. |
| `flutter analyze` | Exit 0 — `No issues found!` (47.5 detik). |
| `flutter test` | Exit 1 — 6 lulus, 3 gagal. Gagal: `logout resets order...` (tap logout berada di luar viewport default test), `complaint and SOS...` (tap SOS tidak mengenai widget; notification assertion gagal), `home and login ... 320x480` (tap login submit keluar viewport sehingga navigasi Home/switch tidak terjadi). Warning test juga menunjukkan tap missed pada widget di luar root bounds. |

## 10. Konflik dan hierarki dokumentasi

Dokumen yang diminta tersedia: PRD, `DESIGN_DRIVER.md`, Master Feature List Final, Feature-to-Screen Matrix Final, Design Freeze Final, Flowchart, Use Case Diagram, API Specification, Database, Technical Plan, Implementation Plan, Implementation Blueprint, dan Requirement Technical Reconciliation.

1. **Jumlah/nama screen dan visual.** Dokumen lama `IMPLEMENTATION_BLUEPRINT.md` masih memuat narasi 65 screen, hitungan per-aktor lama, struktur web/backend, serta detail desain pra-final. Addendum di awal dokumen (9 Desember) menyatakan bagian tersebut superseded untuk jumlah/identitas screen dan menunjuk Design Freeze Final + Feature-to-Screen Matrix Final (72 total; Driver 18), serta Urban Prestige — Burnished Amber. `DESIGN_DRIVER.md` juga memiliki addendum 9 Desember yang menggantikan hitungan/tema/keputusan MVP lama yang bertentangan. Untuk identitas screen gunakan matrix/freeze final; gunakan addendum `DESIGN_DRIVER.md` setelah membaca baseline tersebut.
2. **Kebutuhan bisnis vs kesiapan teknis.** Design Freeze/Master Feature List menetapkan empat layanan produk: Ojek, Mobil, Makanan, Kirim Barang. PRD/Technical Plan/API/Database mempertahankan beberapa kontrak legacy dan menyatakan detail transisi FOOD/DELIVERY serta capability kendaraan/merchant masih TBD. Penetapan scope bukan bukti alur Driver production. Implementasi demo saat ini benar membatasi kedua assignment tersebut ke informasi saja.
3. **Gates Driver.** `DESIGN_DRIVER.md` dan Technical Decision/Requirement Technical Reconciliation menjadi acuan batas TD: TD-11 tarif, TD-12 matching, TD-13 arrived/cancel, TD-14 tunai, TD-15 komisi/pendapatan, TD-18 push, TD-21 complaint, TD-22 bantuan/kontak, TD-27 penyimpanan privat, TD-36 kendaraan/eligibility, TD-37 lokasi/foreground. Implementasi belum mengintegrasikan hal-hal tersebut.
4. **Complaint DEMO.** Route inventory memberi status `Keluhan Gated TD-21`, sementara UI/controller menyimpan complaint lokal dan menyatakannya tidak dikirim. Ini tidak menimbulkan integrasi eksternal, tetapi tafsir apakah bentuk lokal boleh tersedia tetap perlu dicatat eksplisit sebelum menerima screen sebagai kesesuaian requirement.
5. **Implementasi plan.** `IMPLEMENTATION_PLAN.md` menjadwalkan backend dan aplikasi Driver production pada Tahap 1B dengan endpoint, lokasi, matching, penyimpanan dokumen dan dependensi gate. Scope Phase 4A ini secara eksplisit DEMO lokal tanpa integrasi; gunakan rencana fase yang baru disepakati untuk membingkai urutan 4B–4G dan jangan mengaktifkan endpoint dari rencana lama.
6. **Screen/table traceability.** Matrix final menggunakan daftar Driver 18 dan addendum traceability aliases; route source memuat `SCR-DRV-001` sampai `SCR-DRV-018`. Nama dan ID yang digunakan audit ini mengikuti route source yang cocok dengan inventori resmi, bukan membuat ID baru.

Jika nilai keputusan final berbeda dari kode lama, requirement final dan gate teknis yang telah disahkan menjadi acuan; konflik yang belum diputuskan tetap blocker, bukan asumsi implementasi.

## 11. Risiko dan blocker

### Blocker Phase 4B–4G yang nyata

- Tiga tes gagal, terutama test target 320×480 yang menunjukkan interaksi berada di bawah viewport/harus discroll. Logout dan SOS juga gagal di test karena kontrol berada di luar viewport; ini perlu dibedakan dari aksi aplikasi yang gagal saat benar-benar terlihat.
- Identitas Android masih `com.example.driver`; perlu ID aplikasi resmi sebelum distribusi/build rilis.
- Font Outfit, Plus Jakarta Sans, JetBrains Mono belum tersedia sebagai aset, walaupun family sudah ditulis di token.
- Complaint TD-21 perlu diselaraskan antara route metadata dan local DEMO intake.
- FOOD/DELIVERY belum mempunyai state machine/capability resmi untuk operasi Driver; tidak boleh menjalankan alur penumpang sebagai pengganti.
- Persistensi tidak ada. State dan riwayat hilang saat restart/logout; pastikan Phase 4B menerima perilaku DEMO ephemeral atau requirement memerlukan penyimpanan lokal (tanpa menambah backend).

### Gate produksi (tidak menjadi scope aktivasi Phase 4 DEMO)

OTP/session/auth, verifikasi dokumen privat, matching dan availability, peta/GPS/background service, order cancellation/arrival, harga, konfirmasi tunai, pendapatan/komisi, push, kanal bantuan dan refund/payment digital belum dapat diaktifkan tanpa keputusan/kontrak terkait. Phase 4 hanya merepresentasikan simulasi lokal secara jelas.

## 12. Rekomendasi arsitektur

1. Pertahankan GoRouter dan ID inventory sebagai sumber route tunggal; tambahkan route coverage agar setiap screen yang diregister punya builder dan uji navigasi masuk/keluar.
2. Pertahankan controller/repository DEMO lokal; tegaskan batas domain: state machine Ojek/Mobil terpisah dari assignment FOOD/DELIVERY yang read-only sampai aturan resmi tersedia. Jangan memasukkan HTTP/GPS/payment/push ke Phase 4.
3. Pisahkan model immutable, controller/use-case, repository interface, dan local fixture secara bertahap di dalam `FrontEnd/driver`; jangan membuat package baru tanpa kebutuhan. Inject clock/fixture bila diperlukan agar status dan tes deterministik.
4. Satu owner state untuk auth, vehicle, offer/order, notification, help dan logout. Logout/reset harus membersihkan seluruh state session; widget tidak boleh menyimpan salinan stale dari status controller.
5. Perlakukan gate sebagai data eksplisit (contoh `DriverScreenSpec.gateStatus`) dan pastikan metadata cocok dengan interaksi yang benar-benar aktif. Complaint/SOS lokal harus terlihat sebagai simulasi dan bukan laporan yang sudah terkirim.
6. Gunakan data yang diberikan fixture lokal; tampilkan label DEMO dan empty/error states. Jangan menghitung tarif/pendapatan atau mengarang transaksi, lokasi, penerima/bukti, ataupun status layanan.
7. Android app ID, signing rilis, font asset, manifest permissions, serta aksesibilitas/viewport harus ditinjau pada fase yang memang mengubah/menyiapkan distribusi; jangan menambah izin yang belum digunakan.

## 13. Blueprint implementasi Phase 4B–4G

Urutan di bawah adalah blueprint DEMO lokal; tidak mengubah scope bisnis atau menyelesaikan gate produksi.

| Fase | Cakupan yang disarankan | Exit evidence |
|---|---|---|
| 4B — Fondasi & konsistensi | Konfirmasi token/font source yang tersedia; rapikan kepemilikan state dan kontrak repo DEMO; selaraskan gate metadata↔aksi; perbaiki alur di viewport kecil dan interaksi test. Tidak menambah integrasi eksternal. | Inventory 18 konsisten; state reset/logout; `analyze` dan suite test lulus setelah masalah baseline ditangani. |
| 4C — Auth & onboarding DEMO | Lengkapi splash/login/register/OTP DEMO, profil/dokumen sebagai checklist simulasi, kendaraan Ojek/Mobil, verifikasi simulasi. Jelaskan batas tanpa upload/OTP/server. | Walkthrough lokal SCR-DRV-001..007; input validation dan transisi status teruji. |
| 4D — Home & lifecycle order | Home availability lokal, offer Ojek/Mobil, accept/decline, pickup, in-trip dan summary. Jaga aturan satu order aktif dan kendaraan cocok; cancellation/arrived/payment tetap gated. FOOD/DELIVERY ditampilkan informasional saja. | State transitions Ojek/Mobil deterministik; invalid transitions dan gated offer tidak dapat memutasi state. |
| 4E — History & earnings | Snapshot/empty history lokal dan detail; pendapatan tetap gated/empty tanpa angka. Uji reset/riwayat sesuai perilaku sesi yang dipilih. | History navigation dan data source satu session; tidak ada perhitungan nilai finansial rekaan. |
| 4F — Account, help, notifications | Profil read-only, logout lengkap, notifikasi in-app, mark read, bantuan/SOS lokal. Selesaikan interpretasi complaint TD-21 untuk bentuk DEMO. | Logout bersih; semua aksi berlabel lokal dan tidak memanggil pihak luar; gate/help copy konsisten. |
| 4G — Integrasi DEMO & release review | Audit ulang semua 18 route/flow untuk 4 jenis layanan; test viewport & error/empty/loading; analyze/test dan verifikasi APK Android debug bila termasuk mandat fase. Buat daftar gate tetap terbuka; jangan mengaktifkan service sungguhan. | 18 route teruji; test/analyze bersih; demo dapat diulang dari fixture lokal; checklist gate dan build artifact dilaporkan. |

Phase 4G test/build di atas adalah rekomendasi blueprint dan tidak dijalankan sebagai implementasi pada audit ini. Urutan dapat disesuaikan terhadap keputusan review, tetapi tidak boleh menyamakan flow FOOD/DELIVERY dengan Ojek/Mobil atau menyalakan integrasi nyata.

## 14. Daftar file yang diperiksa

### Driver source/config/test

- `FrontEnd/driver/pubspec.yaml`, `pubspec.lock`, `README.md`, `analysis_options.yaml`, `.env.example`
- `FrontEnd/driver/lib/main.dart`, `app.dart`
- `FrontEnd/driver/lib/core/config/app_config.dart`
- `FrontEnd/driver/lib/core/router/app_router.dart`, `driver_routes.dart`
- `FrontEnd/driver/lib/core/services/foundation_stubs.dart`
- `FrontEnd/driver/lib/core/theme/app_colors.dart`, `app_radius.dart`, `app_spacing.dart`, `app_theme.dart`, `app_typography.dart`
- `FrontEnd/driver/lib/core/widgets/app_buttons.dart`, `app_inputs.dart`, `app_states.dart`, `app_surfaces.dart`, `driver_bottom_nav.dart`, `driver_primitives.dart`
- `FrontEnd/driver/lib/features/account/presentation/driver_account_screens.dart`
- `FrontEnd/driver/lib/features/auth/presentation/driver_auth_screens.dart`
- `FrontEnd/driver/lib/features/common/driver_foundation_screen.dart`, `driver_screen_shell.dart`
- `FrontEnd/driver/lib/features/driver/data/driver_demo_repository.dart`, `models/driver_models.dart`, `state/driver_app_controller.dart`, `state/driver_scope.dart`
- `FrontEnd/driver/lib/features/history/presentation/driver_history_screens.dart`
- `FrontEnd/driver/lib/features/home/driver_home_screen.dart`
- `FrontEnd/driver/lib/features/onboarding/presentation/driver_onboarding_screens.dart`
- `FrontEnd/driver/lib/features/orders/presentation/driver_order_screens.dart`
- `FrontEnd/driver/test/widget_test.dart`
- Android: `android/settings.gradle.kts`, `android/build.gradle.kts`, `android/gradle.properties`, `android/app/build.gradle.kts`, `android/app/src/main/AndroidManifest.xml`, debug/profile manifests, `MainActivity.kt`, launch/style resources, `gradle-wrapper.properties`
- Aset/font scan: `FrontEnd/driver/assets/` (tidak ditemukan file aset)

### Requirement dan technical docs

- `documentation/PRD_SistemTransportasiOnline.md`
- `documentation/DESIGN_DRIVER.md`
- `documentation/MASTER_FEATURE_LIST_FINAL.md`
- `documentation/FEATURE_TO_SCREEN_MATRIX_FINAL.md`
- `documentation/DESIGN_FREEZE_FINAL.md`
- `documentation/Flowchart.md`
- `documentation/USE_CASE_DIAGRAM.md`
- `documentation/API_SPECIFICATION.md`
- `documentation/DATABASE.md`
- `documentation/TECHNICAL_PLAN.md`
- `documentation/IMPLEMENTATION_PLAN.md`
- `documentation/IMPLEMENTATION_BLUEPRINT.md`
- `documentation/REQUIREMENT_TECHNICAL_RECONCILIATION.md`

Tidak ditemukan file requirement bernama alternatif untuk daftar yang disebut user. Backups dokumentasi lama ada, tetapi tidak digunakan untuk menggantikan dokumen aktif final.

---

**Keputusan audit:** laporan ini tidak memulai Phase 4B. Tunggu review atas temuan, terutama tiga test failure, font Android app ID, dan konsistensi gate complaint sebelum pekerjaan berikutnya.
