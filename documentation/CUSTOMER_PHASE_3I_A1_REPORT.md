# Laporan Customer Phase 3I-A1 — Fix H-01 Pembayaran Kirim

Tanggal: 10 Desember 2026  
Target: `FrontEnd/pelanggan`

## Penyebab H-01

Status Antar Kirim sebelumnya mengarahkan pengguna ke halaman pembayaran tanpa nominal, padahal tarif dan metode pembayaran Kirim belum ditetapkan. Pembayaran tidak dapat dilanjutkan dan layar pembayaran tidak menyediakan metode.

Saat pemeriksaan implementasi aktual untuk Phase 3I-A1, aksi pembayaran di Status Antar sudah tidak aktif dan kalimat tarif belum ditetapkan sudah ada di layar tersebut. Kekurangan yang tersisa ada pada Detail Aktivitas: statusnya hanya menyebut tarif belum ditetapkan dan catatan belum memakai keterangan yang konsisten. Perubahan fase ini menyamakan keterangannya serta mengunci perilaku lewat test regresi.

## File yang diubah

- `FrontEnd/pelanggan/lib/features/activity/data/activity_aggregator.dart`
- `FrontEnd/pelanggan/test/phase_3e_food_delivery_test.dart`
- `FrontEnd/pelanggan/test/phase_3g_customer_activity_account_test.dart`
- `documentation/CUSTOMER_PHASE_3I_A1_REPORT.md`

## Perubahan perilaku

- Detail Aktivitas Kirim sekarang menampilkan status dan catatan: **“Pembayaran belum tersedia — tarif Kirim belum ditetapkan.”**
- Detail Kirim tidak memiliki nominal dan tidak dapat membuka pembayaran.
- Status Antar tetap tidak memiliki aksi pembayaran; setelah bukti serah dicatat, keterangan tarif ditampilkan dan aksi bukti serah menjadi nonaktif.
- Test memastikan interaksi pada Status Antar tetap berada di layar tersebut dan tidak membuka Status Pembayaran.
- Tidak ada tarif atau nominal Kirim yang dibuat. Ojek, Mobil, dan Makanan tetap memiliki aksi pembayaran seperti sebelumnya. Semua alur tetap berupa DEMO lokal.
- Tidak ada screen atau route yang ditambah. Inventory tetap 27 screen unik.

## Test baru/perubahan test dan hasil

- Test Status Antar memeriksa keterangan tarif, ketiadaan tombol pembayaran, dan tidak berpindah ke Status Pembayaran setelah bukti serah tercatat.
- Test proyeksi Detail Aktivitas memeriksa status tarif Kirim, ketiadaan nominal dan aksi bayar, serta aksi bayar tetap tersedia pada Ojek, Mobil, dan Makanan yang selesai.
- Test inventory yang ada memeriksa 27 screen dengan path dan nama route unik.
- `flutter analyze`: **No issues found**.
- `flutter test`: **All tests passed — 90 test**.
- Suite masih mencetak peringatan tap di test responsif pada viewport 320×480 (temuan L-06 Phase 3H); test lulus. Test tersebut tidak diubah dalam Phase 3I-A1.

## Konfirmasi cakupan

Perubahan kode dan test hanya pada target Pelanggan dan hanya untuk H-01. Ojek, Mobil, Makanan, Driver, Admin, Manager, Backend, dan database tidak diubah oleh pekerjaan ini. Build APK/Web tidak dijalankan.

## Sisa temuan Phase 3H yang belum dikerjakan

- **Medium:** M-01 logout tidak membersihkan state demo lintas fitur; M-02 router tidak menjaga sesi; M-03 Home tidak menggabungkan order aktif Makanan dan Kirim; M-04 alamat tersimpan dan favorit tidak dipakai alur pemesanan.
- **Low:** L-01 tab Transaksi memuat Kirim tanpa nominal; L-02 kontrol demo dan direktori 27 layar terlihat di UI; L-03 fallback router tidak terjangkau; L-04 metode reset tidak terpakai; L-05 registrasi order pembayaran hanya sekali menggunakan data pertama; L-06 test responsif memiliki tap yang tidak mengenai target pada 320×480; L-07 status pembayaran ganda pada model order; L-08 tombol pembayaran Makanan tetap muncul setelah simulasi berhasil.

Temuan High H-01 ditangani pada Phase 3I-A1. Temuan Critical tidak ada pada audit Phase 3H. Tidak ada tindak lanjut M-01 atau temuan lain yang dilakukan dalam laporan ini.
