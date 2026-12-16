# Driver Phase 4F - Account, Help & Notifications Report

**Project:** OJEK ONLINE  
**Target:** `FrontEnd/driver`  
**Review baseline:** Phase 4A-4E reports and current repository  
**Date:** 12 December 2026  
**Design:** Urban Prestige - Burnished Amber  
**Phase status:** **PARTIAL** - screen implementation and automated validation pass; device TalkBack verification for these new/expanded screens is pending. Phase 4G belum dimulai.

## 1. Ringkasan implementasi

SCR-DRV-016, SCR-DRV-017, dan SCR-DRV-018 sudah memiliki alur DEMO lokal yang dapat digunakan. Route dan builder yang sudah ada dipertahankan. Profile/settings mengambil model sesi; catatan bantuan simulasi dan kategori notifikasi dimiliki controller; daftar notifikasi tidak disimpan terpisah dari state aplikasi.

Tidak ada backend, database, Firebase/FCM, API eksternal, izin Android, autentikasi/OTP, layanan kontak, atau laporan pengaduan resmi. TD-18 dan TD-21 tetap gated. Perubahan status payment dan lifecycle order tidak dilakukan.

## 2. Hasil audit sebelum implementasi

Source aktual menunjukkan tiga screen dan route-nya sudah terdaftar serta dibangun melalui `DriverRoutes.inventory` dan `createDriverRouter`; bukan screen atau route baru.

| Screen | Kondisi awal aktual | Gap Phase 4F |
|---|---|---|
| SCR-DRV-016 - Akun & Pengaturan Driver, `/account` | Profil ringkas, tautan verifikasi/kendaraan/bantuan, informasi izin, dan logout dengan konfirmasi sudah ada. | Belum menampilkan rincian profil/kendaraan secara jelas sebagai DEMO, versi aplikasi, dan preferensi/penjelasan tampilan serta daftar notifikasi in-app. |
| SCR-DRV-017 - Bantuan & Keluhan Driver, `/help` | Banner TD-22/TD-21 dan tombol SOS lokal sudah ada. Form/FAQ tidak tersedia karena gate TD-21. | Belum ada FAQ/kategori bantuan. Requirement fase meminta simulasi catatan lokal dengan validasi dan konfirmasi, sambil menjaga pengajuan resmi tetap gated. |
| SCR-DRV-018 - Notifikasi Driver, `/notifications` | Daftar state controller ada; tapping item menandai baca dan kadang membuka order. | Belum ada kategori/filter, aksi tandai baca terpisah, label status baru yang eksplisit, dan empty state kategori. |

Arsitektur yang digunakan adalah GoRouter dengan 18 screen metadata, `DriverScope`, `DriverAppController`, model pada `driver_models.dart`, repository fixture `LocalDriverDemoRepository`, token/theme dan widget Material reusable. `DriverDemoNotification` dan `markNotificationRead()` telah ada. Belum ada model catatan bantuan pada baseline; model sebelumnya memang dihapus pada Phase 4B untuk memastikan TD-21 tidak dianggap aktif. Seluruh state aplikasi saat ini berbasis memori dan `resetDemoSession()` membersihkan session.

Dokumen Driver Phase 4A, 4B, 4C, 4D, Phase 4E Completion, Phase 4E Accessibility Review, `DESIGN_DRIVER.md`, Feature-to-Screen Matrix, Design Freeze, serta rekonsiliasi gate TD-18/TD-21 diperiksa. `pubspec.yaml` menetapkan versi `1.0.0+1`; versi ditampilkan sebagai informasi DEMO.

## 3. Screen dan fitur yang selesai

### SCR-DRV-016 - Account & Settings

- Menampilkan profil, kontak/email fiktif yang sudah berada di model sesi, status verifikasi DEMO, serta kendaraan contoh. Tidak menampilkan ID dokumen atau mengubah status verifikasi.
- Memberi navigasi ke verifikasi, kendaraan, bantuan, dan notifikasi lokal.
- Menjelaskan tema Urban Prestige yang digunakan tetap sesuai design freeze.
- Menampilkan versi `1.0.0+1` dari konfigurasi pubspec dan status izin perangkat yang tidak diminta.
- Logout tetap menampilkan dialog konfirmasi sebelum `resetDemoSession()`; test memastikan memilih tetap masuk tidak menghapus data dan konfirmasi logout menghapus state session.

### SCR-DRV-017 - Help & Complaints

- Menambahkan FAQ yang dapat dibuka/tutup dan topik Pesanan, Akun/Kendaraan, Aplikasi/Notifikasi, dan Keselamatan.
- Menambahkan kategori serta validasi catatan DEMO: minimal 10 dan maksimal 300 karakter.
- Menampilkan peringatan agar tidak memasukkan identitas, nomor kontak, alamat pribadi, atau data pelanggan.
- Dialog konfirmasi menjelaskan catatan hanya disimpan dalam memori sesi, tidak dikirim, bukan pengajuan resmi, dan tidak diterima petugas/tim.
- Riwayat berlabel SIMULASI LOKAL, bukan status pengajuan/penanganan.
- SOS tetap berupa catatan lokal; tidak menelepon, mengirim pesan, atau menghubungi layanan darurat.
- TD-22 tetap tanpa kontak resmi. TD-21 tetap gated untuk EP-SUP-002/pengaduan resmi.

**Keputusan TD-21:** permintaan Phase 4F meminta form lokal, sedangkan `DESIGN_DRIVER.md` tetap menutup EP-SUP-002 sebelum keputusan TD-21. Implementasi ini hanya membuat `DriverDemoHelpNote` untuk catatan simulasi sesi, bukan entitas/permintaan complaint resmi. Metadata route dan gate tidak diubah; tidak ada API, klaim diterima, atau tindak lanjut.

### SCR-DRV-018 - Notifications

- Memfilter daftar in-app lokal menurut Semua, Akun, Pesanan, Keselamatan, dan Sistem.
- Kartu menampilkan kategori, status Baru/Sudah dibaca, label DEMO, pesan, dan waktu lokal.
- Aksi tandai baca eksplisit memakai tombol ikon dengan semantic label dan target minimum 48×48 dp.
- Notifikasi terkait order dapat membuka screen yang sesuai dengan status order yang sama; item ditandai baca melalui controller.
- Empty state seluruh daftar dan empty state kategori difilter disediakan.
- Tidak ada Firebase, FCM, push service, polling, OS notification permission, atau klaim notifikasi transaksi sungguhan.

## 4. File yang diubah/dibuat

Diubah:

- `FrontEnd/driver/lib/features/account/presentation/driver_account_screens.dart`: memperluas tiga screen yang sudah ada.
- `FrontEnd/driver/lib/features/driver/models/driver_models.dart`: kategori notifikasi dan model catatan bantuan simulasi.
- `FrontEnd/driver/lib/features/driver/state/driver_app_controller.dart`: kategori notifikasi yang dibuat controller, penyimpanan in-memory catatan bantuan, dan reset catatan saat logout.
- `FrontEnd/driver/lib/core/widgets/app_buttons.dart`: semantic container, button label, aksi, dan focusability eksplisit untuk AppIconButton; subtree visual dikecualikan agar tidak menggandakan label.
- `FrontEnd/driver/test/widget_test.dart`: test Phase 4F dan regresi lama.

Dibuat:

- `documentation/DRIVER_PHASE_4F_ACCOUNT_HELP_NOTIFICATIONS_REPORT.md`

Tidak ada route/router, dependency, lockfile, Android configuration, aplikasi Customer/Admin/Manager, backend, atau database yang diubah.

## 5. Model dan controller

- `DriverDemoHelpNote` memuat ID lokal, kategori, pesan, dan waktu; model bukan complaint server.
- `DriverAppController.demoHelpNotes` menjadi sumber state tunggal untuk riwayat catatan. `addDemoHelpNote()` hanya menerima sesi authenticated dan panjang 10-300 karakter.
- Catatan dibuat di memori dan dibersihkan oleh `resetDemoSession()`.
- `DriverDemoNotificationCategory` memberi tipe Akun/Pesanan/Keselamatan/Sistem pada event lokal controller.
- Notifikasi tetap berada di `DriverAppController.notifications`; filter adalah state tampilan saja. `markNotificationRead()` memperbarui item sumber yang sama.
- No notification or help-note persistence after logout/restart.

## 6. Bukti fitur hanya DEMO lokal dan status gate

| Batas | Bukti/kondisi |
|---|---|
| Complaint | Salinan UI dan dialog menyebut catatan DEMO lokal, bukan pengajuan resmi/tidak dikirim; state berada di memori controller dan dihapus saat reset. |
| TD-21 | `DriverRoutes.inventory` tetap menyatakan Keluhan Gated TD-21; tidak ada perubahan metadata atau jalur EP-SUP-002. |
| Notifications | Dibuat oleh event lokal controller, dikategorikan, dan dibersihkan saat reset; tidak ada paket/konfigurasi push. |
| TD-18 | Gate push tetap tertulis di metadata route; UI menyatakan push eksternal nonaktif. |
| Payment/lifecycle | Model dan mutator order/payment tidak berubah Phase 4F; test Phase 4E payment PENDING tetap lulus. |
| Other gates | TD-11, TD-12, TD-13, TD-14, TD-15, TD-27, TD-36, TD-37 tidak diubah. |

## 7. Accessibility dan design review

| Pemeriksaan | Hasil | Bukti |
|---|---|---|
| Urban Prestige tokens | **PASS** | Memakai theme dan token yang sudah ada: navy #162B4D, warm off-white #FAF8F5, charcoal #1E242B, amber #B45309 dan tipe Outfit/Plus Jakarta Sans/JetBrains Mono dengan fallback yang ada. Tidak membuat identitas visual baru. |
| Teks normal dan status | **PASS** | Kombinasi token yang dipakai mengikuti nilai terukur baseline: Charcoal/warm off-white 14.76:1; muted/white 7.43:1; navy/white 14.12:1; amber/white 5.02:1; status success/info/warning/error masing-masing 6.49/6.59/5.41/6.80:1. Input memakai foreground charcoal dan hint muted. |
| Category chips/status | **PASS** | FilterChip menunjukkan state selected melalui komponen Material; status unread juga memakai teks Baru DEMO selain ikon/warna. Amber bright hanya aksen/border, bukan teks isi. |
| Semantic labels/roles | **PASS** | Test memastikan tombol Tandai Keselamatan sudah dibaca diekspos sebagai button dengan label dan tap action. AppIconButton diubah agar tidak menutupi label dengan semantics subtree anak. FAQ ExpansionTile, TextFormField label, tombol teks, dan ListTile memakai semantics Material. |
| Focusability | **PASS** | Semantic control diberi focusable; test memastikan InkWell aksi Tandai-baca canRequestFocus. FilterChip, ExpansionTile, dropdown, text field, dan tombol memakai kontrol Material focusable. |
| Target sentuh | **PASS** | Test mengukur tombol tandai-baca minimal 48×48 dp. Tombol reusable dan ListTile memiliki target Material minimal 48 dp; semua CTA utama dapat discroll ke viewport. |
| Screen reader/TalkBack | **PARTIAL** | Semantics tree Flutter diuji. Baseline Phase 4E menyatakan verifikasi manual Vivo V2250 Android 15; tidak ada perangkat terhubung pada sesi ini (`adb devices -l` kosong), jadi screen baru/semantik AppIconButton belum bisa diverifikasi secara lisan pada perangkat. |
| Empty/error/navigation | **PASS** | Test FAQ, filter-notification empty state, no-event notification empty state, status note, navigation to related pickup, account preference navigation dan route fallback tetap berjalan tanpa exception. |
| Ukuran layar | **PASS** | Account, Help, dan Notifications diuji pada 320×480, 320×640, 360×640, 400×689, 412×915; CTA logout/form/tandai-baca di-scroll dan tidak menghasilkan exception. |

## 8. Regression dan validasi teknis

- `flutter analyze`: **PASS**, no issues found.
- `flutter test --reporter=expanded`: **PASS**, 33 test lulus.
- Test seluruh 18 route unik tetap render tanpa router exception.
- Test Phase 4A-4E tetap dijalankan: login, onboarding, order Ojek/Mobil, FOOD/DELIVERY boundaries, completion/payment pending, history, earnings, logout, dan screen berukuran kecil.
- Test Phase 4F memeriksa profile/version, pembatalan logout, catatan pendek/valid, cancel vs confirm local save, reset catatan, FAQ, SOS lokal, notification category/filter/read/unread, related route, semantics, empty state, serta lima viewport.
- Tidak ada test lama dihapus atau dilonggarkan.

## 9. Temuan yang belum selesai

- TalkBack fisik untuk tiga screen setelah perubahan belum dijalankan karena tidak ada perangkat Android terhubung. Baseline manual Vivo V2250 Android 15 adalah informasi dari brief dan bukan verifikasi baru pada build Phase 4F.
- Catatan bantuan hanya berada di memori; hilang saat logout/restart dan tidak punya status complaint resmi.
- Theme tampilan adalah setting informatif/fixed, bukan theme switch. Versi aplikasi dicantumkan dari pubspec, bukan dibaca lewat package metadata runtime.
- Saluran bantuan eksternal/nomor darurat tidak tersedia karena TD-22; tidak dibuat nomor dummy.
- Kontur bright amber pada beberapa border adalah dekoratif; status tetap terbaca lewat label dan copy, bukan border/warna saja.

## 10. Status Phase 4F dan rekomendasi Phase 4G

**Status: PARTIAL.** Tiga screen, local-demo behavior, route inventory, analyze, automated regressions, dan viewport checks lulus. Device-level TalkBack check untuk perubahan Phase 4F belum dapat diverifikasi dan perlu dilakukan pada Vivo V2250 Android 15 sebelum menyatakan seluruh kriteria selesai.

Phase 4G belum dimulai. Setelah review dan TalkBack check, rekomendasi 4G adalah integration/readiness pass untuk 18 screen: verifikasi alur DEMO end-to-end, semua gate tetap tertutup, reset sesi, error/empty state, seluruh lima viewport, analyze/test, dan dokumentasi release/debug build jika disetujui dalam scope berikutnya. Jangan mengaktifkan service sungguhan sebagai bagian dari audit readiness.

