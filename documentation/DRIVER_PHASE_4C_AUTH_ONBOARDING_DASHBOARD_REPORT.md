# Driver Phase 4C — Auth, Onboarding & Dashboard Report

**Project:** OJEK ONLINE  
**Target:** `FrontEnd/driver`  
**Baseline:** Phase 4A audit and Phase 4B foundation report, 11 December 2026  
**Design:** Urban Prestige — Burnished Amber  
**Status:** Phase 4C implementation and validation complete; Phase 4D not started

## 1. Ringkasan implementasi

Alur masuk, registrasi, OTP, profil dan status dokumen, pilihan kendaraan, status onboarding, serta dashboard kini berjalan melalui `DriverAppController`, `DriverScope`, dan GoRouter yang sudah tersedia. Semua data dibuat lokal dan fiktif. Tidak ada service autentikasi, pengiriman OTP, kontak, upload dokumen, database, atau API eksternal.

Login siap pakai menggunakan kredensial DEMO yang ditampilkan secara jelas. Kredensial hanya dicocokkan lokal, password tidak dipersistenkan, dan form password registrasi dibersihkan sebelum berpindah ke OTP. Login DEMO menyediakan profil/kendaraan sesi siap-demo; registrasi membuat state onboarding tersendiri dan belum membuka kontrol online.

Dashboard menampilkan kesiapan, kendaraan, ringkasan layanan, kontrol online/offline DEMO yang dibatasi status, dan empty state order. Dashboard tidak menyediakan aksi penerimaan atau pengerjaan order.

## 2. Tujuh screen yang dikerjakan

| ID | Screen | Route | Implementasi |
|---|---|---|---|
| SCR-DRV-002 | Masuk & Pemulihan Sandi | `/auth/login` | Validasi dasar, login lokal, error kredensial, navigasi daftar, dan informasi pemulihan DEMO tanpa email/OTP eksternal. |
| SCR-DRV-003 | Registrasi Akun Driver | `/auth/register` | Nama fiktif, sandi sementara dan konfirmasi, validasi dan persetujuan data fiktif; tanpa nomor telepon/email. |
| SCR-DRV-004 | Verifikasi Kode OTP | `/auth/otp` | Kode `123456` dilabeli DEMO, validasi salah/benar, kirim ulang simulasi; tidak ada SMS/WhatsApp. |
| SCR-DRV-005 | Lengkapi Profil & Dokumen | `/onboarding/profile-documents` | Profil fiktif serta status KTP/SIM/STNK DEMO; tanpa nomor identitas, foto, file, upload atau storage privat. |
| SCR-DRV-006 | Data & Pilih Kendaraan | `/vehicles` | Pilihan Ojek/Mobil, isian contoh kendaraan, validasi lokal dan peringatan eligibility server belum aktif. |
| SCR-DRV-007 | Status Verifikasi Mitra | `/onboarding/verification-status` | Menampilkan status dokumen/kendaraan DEMO dan langkah berikutnya; menyatakan tidak diperiksa Admin/server. |
| SCR-DRV-008 | Beranda Driver | `/home` | Kesiapan akun, ringkasan profil/kendaraan, availability DEMO, informasi empat layanan, dan empty state order. |

Inventory tetap berjumlah 18 route. Tidak ada route resmi yang ditambahkan atau dihapus.

## 3. File dibuat dan diubah

File yang diubah untuk Phase 4C:

- `FrontEnd/driver/lib/features/auth/presentation/driver_auth_screens.dart` — login, pemulihan, registrasi dan OTP DEMO.
- `FrontEnd/driver/lib/features/onboarding/presentation/driver_onboarding_screens.dart` — profil, status dokumen, pilihan kendaraan, dan verifikasi lokal.
- `FrontEnd/driver/lib/features/home/driver_home_screen.dart` — dashboard dan empty state tanpa aksi order.
- `FrontEnd/driver/lib/features/driver/state/driver_app_controller.dart` — autentikasi lokal, status dokumen, profil, kendaraan, verification readiness, dan availability DEMO.
- `FrontEnd/driver/lib/features/driver/models/driver_models.dart` — status dokumen dan salinan profil.
- `FrontEnd/driver/test/widget_test.dart` — test alur Phase 4C, route guard, reset sesi, gate, dan viewport.

Laporan ini dibuat pada `documentation/DRIVER_PHASE_4C_AUTH_ONBOARDING_DASHBOARD_REPORT.md`. File fondasi seperti `app.dart`, router, scope, tema dan komponen tetap digunakan, bukan dibangun ulang. Tidak ada perubahan Phase 4C pada dependency, lockfile, Android config, Customer, Admin, Manager, atau backend.

## 4. Alur navigasi dan state

- `DriverAppController` menjadi sumber state autentikasi, profil, dokumen, kendaraan, readiness, availability dan data sesi. Screen tidak menyimpan salinan state domain.
- Login memakai ID/sandi DEMO tetap yang dicocokkan lokal. Logout tetap menggunakan `resetDemoSession()` dan membersihkan profil, dokumen, kendaraan, order fixture, notifikasi, availability, serta status autentikasi.
- Registrasi membentuk profil lokal, lalu OTP DEMO lokal mengaktifkan sesi dan mengarahkan ke profil/dokumen. Pemulihan sandi hanya menjelaskan keterbatasan DEMO.
- Profil/dokumen harus lengkap sebelum kendaraan dapat disimpan. Kendaraan tersimpan lokal dan status verifikasi tetap menunggu; status ini tidak menjadi keputusan eligibility dari server.
- Route guard GoRouter tetap menolak route privat untuk sesi yang belum login. Test menguji redirect `/home` ke login.
- Availability hanya dapat diubah jika sesi memiliki status siap-demo dan kendaraan. Registrasi yang menunggu verifikasi tidak dapat mengaktifkannya.
- Order biasa tidak dibuat dari login maupun dashboard. `seedDemoOfferFixtures()` ditandai `@visibleForTesting` agar test regresi controller lama dapat menyediakan fixture secara eksplisit.

## 5. Status gate

| Gate | Status Phase 4C |
|---|---|
| TD-11 tarif | Nonaktif; tidak ditampilkan atau dihitung. |
| TD-13 arrived/cancel | Tidak diaktifkan pada fase ini. |
| TD-14 pembayaran tunai | Tidak ada pembayaran/konfirmasi transaksi. |
| TD-15 pendapatan/komisi | Tidak ada saldo, pendapatan atau komisi. |
| TD-18 push notification | Tidak ada push eksternal; state notifikasi yang sudah ada tetap lokal. |
| TD-21 complaint | Tetap gated; tidak ada form atau pengiriman keluhan. |
| TD-22 bantuan/kontak | Tidak ada kontak atau bantuan eksternal yang diaktifkan. |
| TD-27 dokumen privat | Tetap gated; hanya status dokumen DEMO, tidak ada unggahan/file privat. |
| TD-36 eligibility kendaraan | Tetap gated; Ojek/Mobil dipilih dan divalidasi lokal, tanpa klaim kelayakan server. |
| TD-37 lokasi/foreground | GPS dan foreground service tidak diaktifkan. |
| FOOD/DELIVERY | Hanya informasi; tidak memperoleh order transition atau alur operasional baru. |

## 6. Bukti validasi dan hasil test

| Pemeriksaan | Hasil |
|---|---|
| `flutter analyze` | Lulus, exit 0: `No issues found!` |
| `flutter test --reporter=expanded` | Lulus, exit 0: seluruh 14 test lulus. |
| Login, registrasi, OTP, pemulihan | Test validasi input, navigasi, kredensial salah/benar, kode OTP salah/benar dan kirim ulang simulasi. |
| Onboarding dan kendaraan | Test status dokumen lokal, pilihan Ojek/Mobil, status menunggu, dan availability yang terkunci. |
| Dashboard dan route guard | Test empty state, onboarding belum siap, route privat sebelum login, dan inventory seluruh 18 route. |
| Gate/regresi sesi | Test TD-21/SOS, FOOD/DELIVERY yang tidak dapat bertransisi, dan reset sesi/logout. |
| Viewport | Test login dan akses kontrol Home pada 320×480, 320×640, 360×640, 400×689, dan 412×915. |

Kontrol yang berada di bawah viewport dijangkau melalui gesture scroll dalam test, bukan dengan memindahkan aksi ke posisi yang mengubah desain. Test memeriksa tidak ada exception Flutter pada halaman login dan Home di ukuran tersebut.

## 7. Catatan keterbatasan DEMO

- Kredensial dan OTP adalah nilai demonstrasi publik, bukan autentikasi atau verifikasi identitas. Password tidak disimpan sebagai akun.
- Pemulihan sandi tidak mengirim email atau pesan. OTP tidak dikirim melalui jaringan.
- Status dokumen hanyalah pilihan status; tidak ada dokumen privat yang diminta atau disimpan.
- Kendaraan tidak diverifikasi oleh Admin, server atau layanan eksternal. Status “siap” hanya berlaku bagi sesi siap-demo.
- Status online/offline hanya label state lokal. Tidak ada GPS, matching, order atau layanan produksi.
- Outfit, Plus Jakarta Sans dan JetBrains Mono masih mengikuti fallback yang dicatat Phase 4B; implementasi ini tidak menambahkan atau mengklaim aset font brand.

## 8. Temuan tersisa

- Login siap-demo dan registrasi menghasilkan jalur state berbeda secara sengaja: login menyiapkan sesi demonstrasi, sedangkan registrasi masuk status onboarding menunggu. Keduanya bukan akun yang sama dan tidak tersimpan lintas restart.
- Validasi responsif adalah widget test Flutter, bukan uji perangkat Android fisik, keyboard/IME fisik, atau pixel-diff dengan desain acuan.
- Aset font brand, identitas package Android resmi dan konfigurasi signing rilis tetap mengikuti blocker dari laporan Phase 4B.
- Status onboarding dan keputusan eligibility sesungguhnya memerlukan requirement serta layanan yang belum menjadi bagian fase ini.

## 9. Batas fase

Phase 4C tidak memulai Phase 4D. Penerimaan order, perjalanan menuju jemput, layanan berlangsung, penyelesaian dari UI, pembayaran/komisi, riwayat dan pendapatan tidak dikerjakan. Perilaku order yang masih dites merupakan regresi controller dari fondasi sebelumnya dengan fixture test-only; dashboard Phase 4C tidak menyediakan entry point untuk alur tersebut.

**Stop condition:** laporan Phase 4C tersedia untuk review. Tunggu review sebelum memulai Phase 4D.

