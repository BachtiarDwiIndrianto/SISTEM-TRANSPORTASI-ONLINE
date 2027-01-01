# Audit dan rencana integrasi 1–6

Tanggal audit: 21 Desember 2026. Cakupan: kode lokal dan dokumen repo; provider eksternal, kredensial, deployment, dan kesiapan operasi tidak diuji.

## Ringkasan status

Pembaruan 22 Desember 2026: rilis lokal Ojek/Mobil diaktifkan melalui `ALLOW_RIDE_CHECKOUT=true`. Aplikasi Pelanggan memakai layar pemesanan backend dengan GPS/pencarian tempat, estimasi tarif OSRM, dan order database. Driver terverifikasi yang ONLINE dengan kendaraan yang cocok menerima tawaran dari backend; transisi perjalanan, pembatalan, dan konfirmasi Tunai juga dibuka untuk runtime lokal tersebut. Food/Kirim tetap tertutup. Matching saat ini mengirim tawaran ke Driver ONLINE yang cocok menurut jenis kendaraan, belum memakai jarak GPS untuk mengurutkan tawaran. Ini bukan aktivasi produksi atau peluncuran umum.

| No. | Area | Status kode saat ini | Hasil pekerjaan/kelanjutan |
|---|---|---|---|
| 1 | Inventaris persistensi | Jalur runtime simulasi lokal telah dihapus dari backend; data operasional menggunakan PostgreSQL. Seed operasional tetap merupakan data latihan yang disimpan di database. | Tabel snapshot lokal yang mungkin sudah pernah dibuat di database tidak dihapus otomatis. |
| 2 | Persistensi dan transisi status | Migrasi Promo menambah status redemption; service Promo memiliki quote/list. Order/payment/refund tetap memerlukan audit atomicity, idempotensi, dan pemulihan callback. | Jangan aktifkan checkout nyata sampai rekonsiliasi dan lifecycle pembayaran diverifikasi. |
| 3 | Audit, idempotensi, ledger | Parsial: ada Promo redemption dan snapshot komisi/earnings, namun register mencatat ledger pembatalan, koreksi refund, dan settlement sebagai gate. | Bentuk ledger append-only dan rekonsiliasi sebagai pekerjaan berikut; belum dianggap selesai hanya karena ada tabel/status. |
| 4 | Pembayaran sandbox | Adapter Midtrans sudah membuat Snap checkout QRIS dan memverifikasi signature callback. | Belum lengkap: cek callback terhadap attempt/nominal/currency, idempotensi dan callback terlambat, inquiry rekonsiliasi, refund/void, serta settlement. Kredensial sandbox dibutuhkan untuk uji provider. |
| 5 | Lokasi/matching | OSRM lokal dan place search aktif; Ojek/Mobil lokal memakai koordinat pilihan/GPS, estimasi rute backend, tawaran bagi Driver ONLINE terverifikasi, dan transisi order backend. | Matching belum mengurutkan atau membatasi tawaran berdasarkan jarak GPS; uji alur perangkat dan kesiapan wilayah masih diperlukan sebelum penggunaan umum. |
| 6 | Push, OTP, telepon, bukti, pilot | Adapter push dan OTP backend adalah stub; alur lokal/demo tersedia. Bukti Kirim menyebut placeholder foto. Gate pilot tercatat di CR001. | Implementasi provider dan storage memerlukan akun/kredensial serta keputusan pemilik: kanal OTP, provider push, kebijakan privasi/retensi foto, telepon relay, wilayah dan petugas pilot. |

## Catatan audit teknis

- `BackEnd/src/integrations/payments/midtrans.js`: checkout QRIS Snap 5 menit dan signature verification sudah ada. Fungsi verifikasi memetakan status notifikasi, tetapi fungsi ini sendiri tidak membuktikan persistence, idempotensi, rekonsiliasi, atau refund.
- `BackEnd/src/integrations/notifications/pushProvider.js`, `maps/mapProvider.js`, dan `otp/otpProvider.js`: provider sengaja nonaktif dan melempar `INTEGRATION_NOT_ACTIVE`.
- Runtime lokal dan endpoint autentikasi simulator telah dihapus. Login memakai autentikasi backend dan database.
- `BackEnd/src/services/promoService.js` dan `BackEnd/src/db/promo-lifecycle-migration.sql`: lifecycle Promo memiliki status redemption dan aturan kuota; audit ledger settlement/refund masih diperlukan.
- `CR001_DECISION_REGISTER.md`: gate provider, callback terlambat, refund, rekonsiliasi, mitra/wilayah/petugas, bukti privat, dan persetujuan pilot masih tertutup.

## Urutan penyelesaian

1. Jalankan migrasi dan pemeriksaan DB lokal, lalu verifikasi setiap repository/service operasional memakai PostgreSQL dan transaksi untuk transisi penting. Jangan mengubah data fixture atau snapshot demo menjadi data produksi.
2. Lengkapi schema dan alur transaksi idempoten untuk order, payment attempt, webhook inbox, refund adjustment, promo, serta earnings ledger. Perubahan harus additive dan punya aturan retry/replay.
3. Uji Midtrans sandbox: signature invalid, duplikat, status out-of-order, callback setelah timeout, nominal/order mismatch, inquiry rekonsiliasi, dan refund. Aktifkan hanya dengan secret sandbox yang dikelola di environment.
4. Konfigurasikan provider peta nyata, OSRM terkelola, izin lokasi Driver, heartbeat stale, geocoding, ETA, dan matching. Jangan gunakan fixture untuk keputusan order nyata.
5. Pilih dan konfigurasi push, OTP, panggilan, serta penyimpanan foto privat. Terapkan token device, pembatasan kirim, akses minimum, retensi/penghapusan, dan audit akses.
6. Lengkapi checklist pilot di `CR001_DECISION_REGISTER.md`: peserta/mitra, wilayah, kapasitas, petugas, SOP sengketa/SOS/refund, monitoring, kriteria pause/stop, dan persetujuan owner.

## Gerbang yang membutuhkan input/lingkungan

Penyelesaian nomor 3–6 sampai operasi nyata memerlukan kredensial sandbox/provider, URL deployment, DB yang dapat diuji, serta keputusan owner untuk vendor, wilayah, kapasitas, kontak dukungan, kebijakan bukti/retensi, dan kriteria penghentian. Sampai itu tersedia, adapter tetap nonaktif dan checkout nyata tetap tertutup.
