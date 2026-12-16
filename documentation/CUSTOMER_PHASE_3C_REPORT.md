# CUSTOMER PHASE 3C REPORT - AUTHENTICATION & HOME (DEMO MODE)

**Proyek:** OJEK ONLINE (Customer App)  
**Target:** `FrontEnd/pelanggan`  
**Platform:** Flutter Android  
**Tanggal:** 9 Desember 2026  
**Mode:** FULL DUMMY DATA / DEMO (tanpa backend, MySQL, Supabase, Firebase, SMS/WhatsApp OTP, atau GPS real-time)

---

## 1. Screen yang Berhasil Diimplementasikan

Seluruh cakupan Tahap 3C diimplementasikan mengikuti baseline 27 screen Design Freeze Final dan Feature-to-Screen Matrix Final tanpa menambah atau menduplikasi route:

| # Matrix | Nama Screen Resmi | Route Resmi | Implementasi |
|---:|---|---|---|
| 10 | Pelanggan: Splash Screen - OJEK ONLINE | `/splash` | `SplashScreen` (`lib/features/auth/presentation/splash_screen.dart`): identitas OJEK ONLINE Urban Prestige (Burnished Amber), progress bar terkendali, pemeriksaan status sesi demo lokal, dan navigasi otomatis ke `/auth/login` atau `/home`. |
| 2 | Pelanggan: Masuk & Verifikasi OTP - OJEK ONLINE | `/auth/login` | `LoginOtpScreen` (`lib/features/auth/presentation/login_otp_screen.dart`): satu screen dengan dua langkah (1. Masuk via nomor telepon + nama opsional, 2. Verifikasi OTP simulasi 6 digit) tanpa route OTP terpisah dan tanpa penyimpanan password. |
| 11 | Pelanggan: Izin Lokasi - OJEK ONLINE | `/onboarding/location-permission` | `LocationPermissionScreen` (`lib/features/auth/presentation/location_permission_screen.dart`): penjelasan kegunaan lokasi, status simulasi demo tanpa permintaan GPS perangkat, serta pilihan **Izinkan Lokasi (Demo)** atau **Lewati & Isi Manual**. |
| 1 | Beranda Pelanggan - OJEK ONLINE | `/home` | `CustomerHomeScreen` (`lib/features/home/customer_home_screen.dart`): header identitas OJEK ONLINE, badge `DEMO`, kartu profil Customer demo yang konsisten, titik jemput simulasi & search bar, 4 layanan (`Ojek`, `Mobil`, `Makanan`, `Kirim` / Kirim Barang), kartu pesanan aktif (beserta state kosong, loading, error, offline), banner promo demo, informasi layanan, serta Bottom Navigation (`Beranda`, `Aktivitas`, `Akun`). |

---

## 2. File yang Dibuat dan Diubah

### File Baru
- `FrontEnd/pelanggan/lib/features/auth/models/customer_profile.dart`
- `FrontEnd/pelanggan/lib/features/auth/models/demo_auth_models.dart`
- `FrontEnd/pelanggan/lib/features/auth/data/demo_auth_repository.dart`
- `FrontEnd/pelanggan/lib/features/auth/widgets/brand_mark.dart`
- `FrontEnd/pelanggan/lib/features/auth/presentation/splash_screen.dart`
- `FrontEnd/pelanggan/lib/features/auth/presentation/login_otp_screen.dart`
- `FrontEnd/pelanggan/lib/features/auth/presentation/location_permission_screen.dart`
- `FrontEnd/pelanggan/lib/features/home/models/home_models.dart`
- `FrontEnd/pelanggan/lib/features/home/data/demo_home_repository.dart`
- `FrontEnd/pelanggan/lib/core/state/customer_session_controller.dart`
- `FrontEnd/pelanggan/lib/core/state/customer_session_scope.dart`
- `FrontEnd/pelanggan/test/phase_3c_auth_home_test.dart`
- `documentation/CUSTOMER_PHASE_3C_REPORT.md`

### File Diubah
- `FrontEnd/pelanggan/lib/app.dart` (menyuntikkan `CustomerSessionScope` dan mendukung parameter pengujian `sessionController` & `splashDelay`)
- `FrontEnd/pelanggan/lib/core/router/app_router.dart` (mengubah default `initialLocation` ke `/splash` serta memetakan `/splash`, `/auth/login`, `/onboarding/location-permission`, dan `/home`)
- `FrontEnd/pelanggan/lib/core/widgets/app_inputs.dart` (membungkus teks `AppChip` dengan `Flexible` agar tidak overflow pada lebar layar sempit 320 dp)
- `FrontEnd/pelanggan/lib/features/home/customer_home_screen.dart` (upgrade ke implementasi Beranda Tahap 3C berbasis data demo lokal dan state terstruktur)
- `FrontEnd/pelanggan/test/widget_test.dart` (memperbarui pemanggilan `PelangganApp` pada test Beranda agar melewati `/splash` ke `CustomerRoutes.home` sambil mempertahankan seluruh assertion yang sudah ada)

---

## 3. Navigasi dan Alur Demo

1. **Initial Routing (`/splash`):**
   - Aplikasi dibuka pada `/splash`.
   - `CustomerSessionController.checkInitialSession()` memeriksa sesi demo lokal.
   - Jika belum login, diarahkan ke `/auth/login`. Jika sesi demo aktif sudah tersedia, diarahkan ke `/home`.
2. **Masuk & Verifikasi OTP (`/auth/login`):**
   - Pengguna memasukkan nomor HP Indonesia (format `08xx` atau `+628xx`, 10-13 digit) serta nama opsional. Tersedia chip **Isi Nomor Demo** (`081288402190`).
   - Nomor tidak valid atau kosong menampilkan error inline yang jelas.
   - Nomor valid memindahkan tab internal ke langkah **2. Verifikasi OTP** tanpa membuat route baru.
   - **Kode OTP Demo Resmi untuk Pengujian:** **`123456`** (ditampilkan jujur di banner simulasi; tidak ada SMS atau WhatsApp yang dikirim).
   - OTP salah (mis. `000000`) menampilkan pesan error validasi; OTP benar (`123456`) mengautentikasi sesi demo lokal dan berpindah ke `/onboarding/location-permission`.
3. **Izin Lokasi Demo (`/onboarding/location-permission`):**
   - **Izinkan Lokasi (Demo):** menetapkan status lokasi demo aktif (area simulasi Senayan, tanpa GPS perangkat) lalu menuju `/home`.
   - **Lewati & Isi Manual:** menetapkan status lokasi manual (titik jemput belum dipilih) lalu menuju `/home`.
4. **Beranda Customer (`/home`):**
   - Menampilkan nama dan nomor telepon Customer yang konsisten dari proses Login.
   - Kartu layanan terhubung ke route resmi (`customer_routes.dart`):
     - `Ojek` -> `/ride/destination` (placeholder informatif Tahap 3D)
     - `Mobil` -> `/ride/destination` (placeholder informatif Tahap 3D)
     - `Makanan` -> `/food/merchants` (placeholder informatif Tahap 3F)
     - `Kirim` (`Kirim Barang, paket dalam kota`) -> `/delivery/create` (placeholder informatif Tahap 3F)
   - Banner Promo -> `/promos`, Pesanan Aktif -> `/ride/pickup/draft-001`, Bantuan -> `/help`, Notifikasi -> `/notifications`.
   - Bottom Navigation berpindah antar `/home` (`Beranda`), `/activity` (`Aktivitas`), dan `/account` (`Akun`) sambil menjaga state Customer demo tetap konsisten.
   - Tombol **Keluar Sesi Demo** pada panel simulasi di Beranda mengosongkan sesi dan mengembalikan pengguna ke `/auth/login`.

---

## 4. Implementasi Mock Data

- **Auth Repository (`LocalDemoAuthRepository`):**
  - Validasi dan normalisasi nomor telepon Indonesia lokal (`08...` / `+628...`, 10-13 digit).
  - OTP simulasi deterministik dengan kode tetap `123456` dan cooldown kirim ulang lokal 30 detik.
  - Tidak menyimpan kata sandi maupun kredensial sensitif, dan tidak terhubung ke API/database/OTP eksternal.
- **Home Repository (`LocalDemoHomeRepository`):**
  - Menyediakan data dummy lokal untuk 4 layanan resmi, 1 contoh kartu pesanan aktif (`draft-001`, dapat di-toggle ke state kosong), 1 promo simulasi (`Hemat s.d. Rp10.000`), alamat jemput simulasi sesuai status izin lokasi demo, pintasan tempat tersimpan (`Rumah`, `Kantor`), dan ringkasan metode pembayaran demo.
- **Kontrol State UI (Loading / Empty / Error / Offline):**
  - Beranda menyediakan kontrol simulasi untuk menguji state loading, error (beserta aksi `Coba lagi`), kosong (tanpa pesanan aktif), dan banner offline (`OfflineStrip`).

---

## 5. Test yang Dijalankan beserta Hasilnya

Seluruh perintah dijalankan pada direktori `FrontEnd/pelanggan`:

1. **`dart format .`**
   - Hasil: `Formatted 32 files (1 changed) in 0.15 seconds.` (exit code `0`).
2. **`flutter analyze`**
   - Hasil: `No issues found!` (exit code `0`).
3. **`flutter test`**
   - Hasil: **12/12 test lulus** (`All tests passed!`, exit code `0`):
     - `widget_test.dart`:
       1. `Customer inventory matches the 27-screen Matrix Final` (PASS)
       2. `Home navigation and theme use Urban Prestige tokens` (PASS)
       3. `Payment routes accept orderId and remain explicitly inactive` (PASS)
       4. `Merchant route passes merchantId by its own parameter name` (PASS)
     - `phase_3c_auth_home_test.dart`:
       5. `Splash checks unauthenticated demo session and routes to Login` (PASS)
       6. `Splash checks authenticated demo session and routes to Home` (PASS)
       7. `Login validates empty and invalid phone numbers` (PASS)
       8. `OTP handles wrong code error and succeeds with demo code 123456` (PASS)
       9. `Demo location permission supports allow and skip paths` (PASS)
       10. `End-to-end Login -> OTP -> Location -> Home -> Aktivitas -> Akun preserves Customer state` (PASS)
       11. `All four service cards navigate to official routes` (PASS)
       12. `Phase 3C screens render cleanly on compact 320x640 Android width` (PASS, mencakup Login, OTP, Izin Lokasi, dan Beranda tanpa overflow)

---

## 6. Hasil Build APK

- Perintah: `flutter build apk --debug`
- Hasil: **BERHASIL** (exit code `0`, durasi Gradle `64.8s`)
- Artefak output: `FrontEnd/pelanggan/build/app/outputs/flutter-apk/app-debug.apk`

---

## 7. Hasil Visual QA & Pemeriksaan Kontras

- **Screenshot perangkat/emulator:** Tidak dijalankan pada perangkat fisik/emulator langsung pada sesi ini; verifikasi visual dilakukan melalui widget test render tree dan pemeriksaan viewport sempit Android `320 x 640` dp.
- **Temuan & perbaikan layout responsif:** Uji `320 x 640` mendeteksi overflow horizontal 25 px pada `AppChip` (`Gunakan Kode 123456`) dan potensi kepadatan header pada layar sempit. Keduanya diperbaiki dengan membungkus teks `AppChip` dalam `Flexible`, mengatur `contentPadding` horizontal `0` pada kotak OTP, dan memindahkan chip lokasi demo ke dalam kartu informasi Customer di Beranda.
- **Pemeriksaan Kontras Warna WCAG AA (via `contrast-check.py`):**
  - `#FFFFFF` di atas `#B45309` (`AppColors.accent`): `5.02:1` (PASS normal & large text)
  - `#78350F` di atas `#FEF3C7` (`AppColors.accentTint`): `8.15:1` (PASS normal & large text)
  - `#4E5661` di atas `#FAF8F5` (`AppColors.warmBg`): `7.01:1` (PASS normal & large text)
  - `#4E5661` di atas `#F3F0EA` (`AppColors.warmWell`): `6.53:1` (PASS normal & large text)

---

## 8. Blocker dan Keterbatasan

1. **Font Asset Lokal Belum Dibundel:** File `.ttf`/`.otf` untuk `Outfit`, `Plus Jakarta Sans`, dan `JetBrains Mono` belum tersedia di `FrontEnd/pelanggan/assets/fonts/` maupun didaftarkan di `pubspec.yaml`, sehingga Flutter saat ini memakai fallback font sistem platform (seperti tercatat di `AppTypography`).
2. **Lingkup Tahap 3C & Route Tujuan Placeholder:** Rute tujuan dari Beranda (`/ride/destination`, `/ride/pickup/:orderId`, `/food/merchants`, `/delivery/create`, `/promos`, `/activity`, `/account`, `/help`, `/notifications`) masih menampilkan `CustomerFoundationScreen` sebagai placeholder informatif sesuai batasan Tahap 3C.
3. **Mode Demo Lokal:** Autentikasi, OTP `123456`, izin lokasi, pesanan aktif, dan promo menggunakan data dummy in-memory; belum terhubung ke backend/storage persisten.
4. **Screenshot Emulator:** Tidak diambil pada sesi ini karena verifikasi dijalankan melalui `flutter test` dan `flutter build apk --debug`.

---

## 9. Status Akhir

**COMPLETED WITH ISSUES**

*Catatan:* Seluruh screen Tahap 3C (Splash, Login Customer, Verifikasi OTP, Izin Lokasi, dan Beranda Customer), mock repository & state konsisten, 12/12 unit/widget test, `dart format .`, `flutter analyze`, serta `flutter build apk --debug` telah selesai dan lulus penuh. Status dicatat sebagai **COMPLETED WITH ISSUES** secara jujur karena font asset lokal (`Outfit`, `Plus Jakarta Sans`, `JetBrains Mono`) belum dibundel/diregistrasikan di `pubspec.yaml` (masih fallback sistem) dan pengujian visual belum disertai screenshot emulator/perangkat fisik.
