# Keputusan yang diperlukan untuk alur operasional

Baseline aturan untuk tugas akademik ditetapkan di `BUSINESS_RULES_COURSEWORK.md`. Ketetapan tersebut merinci tarif, komisi 15%/85%, Promo, pembatalan, dan batas waktu simulasi; kesiapan teknis serta pembukaan layanan tetap mengikuti gate di bawah.

## Alur sasaran

1. Pelanggan memilih layanan Ojek atau Mobil, memasukkan titik jemput dan tujuan, melihat tarif dari backend, lalu membuat pesanan.
2. Backend menyimpan satu pesanan dan membentuk tawaran untuk Driver yang terverifikasi, ONLINE, serta memiliki kendaraan yang sesuai.
3. Driver menerima tawaran. Backend mengunci penerimaan secara atomik dan mengirim perubahan status kepada Pelanggan.
4. Driver memulai penjemputan, memulai perjalanan, lalu menyelesaikan perjalanan. Pelanggan melihat status dan riwayat yang sama.
5. Admin memantau pesanan dan status operasional. Manager melihat ringkasan baca-saja dari data yang sama.

## Status teknis saat ini

- Login aplikasi dan beberapa repository sudah memakai backend bersama.
- Backend mempunyai service untuk membuat pesanan, membentuk tawaran, menerima/menolak tawaran, mencatat event perjalanan, dan membaca riwayat.
- Status database runtime perlu dicek per mesin. Maps, OTP, dan push memakai mock untuk coursework; storage privat lokal tersedia.
- Tarif Ojek/Mobil tersedia dalam `BackEnd/src/config/tariff.js`. Baseline simulasi mengizinkan fallback route dan layanan empat jenis setelah implementasi mode simulasi tersedia.
- Endpoint Admin menyediakan pemantauan operasional sesuai izin. Endpoint Manager menyediakan agregat baca-saja termasuk komisi/pendapatan simulasi dari ledger.
- Kontrak Admin/Manager tetap memerlukan izin; Manager harus tetap baca-saja.

## Persetujuan yang sudah diberikan

Baseline coursework kemudian diperluas untuk simulasi lokal empat layanan dan Promo; keputusan rinci ada di [`ACADEMIC_SIMULATION_DECISIONS.md`](ACADEMIC_SIMULATION_DECISIONS.md). Butir historis di bawah tidak membatasi demo fiktif terbaru.

- Tahap awal hanya Ojek dan Mobil.
- Matching broadcast kepada Driver yang sesuai; penerima pertama menang secara atomik.
- Driver mencatat pembayaran Tunai setelah perjalanan selesai.
- Admin dapat membaca pesanan/detail; Manager hanya melihat agregat baca-saja.
- Tarif awal Ojek/Mobil dan biaya pilot telah disetujui; lihat [tarif pilot](TARIFF_PROPOSAL.md).
- Biaya tambahan untuk pelanggan 0%; pembagian hasil simulasi mengikuti komisi perusahaan 15% dan bagian kotor Driver 85%. Angka ini belum dipakai untuk settlement atau payout nyata.
- Makanan/Kirim memakai harga menu merchant dan rumus ongkir pilot. Checkout lokal menggunakan mock setelah implementasi mode simulasi tersedia; transaksi/provider nyata tetap tertutup.
- Paket Kirim pilot dibatasi 5 kg dan 40 × 30 × 30 cm; biaya tunggu/pembatalan Rp0; tol/parkir hanya biaya aktual dengan persetujuan pelanggan.

## Keputusan simulasi dan kesiapan integrasi

Baseline simulasi untuk area, matching, pembatalan, pembayaran Tunai/digital, dan status order ditetapkan di [`ACADEMIC_SIMULATION_DECISIONS.md`](ACADEMIC_SIMULATION_DECISIONS.md). Gunakan mock/fiktif agar alur coursework dapat dijalankan; jangan mengaktifkan transaksi/provider nyata.

Hal berikut adalah blocker integrasi atau operasi nyata, bukan keputusan bisnis yang harus menahan demo lokal:

| Keputusan | Mengapa dibutuhkan | Yang harus diputuskan |
|---|---|---|
| Peta/GPS eksternal | Rute, geocoding, ETA, dan lokasi real-time | Pakai route/GPS mock untuk demo; provider terkelola dan konfigurasi produksi tetap belum tersedia |
| Pembayaran eksternal | QRIS/E-Wallet sungguhan, webhook, rekonsiliasi, refund/void | Pakai mock atau sandbox yang dilabeli; provider dan proses uang nyata tidak disetujui di baseline simulasi |
| Operasi layanan | Cakupan wilayah, kapasitas, merchant/Driver nyata, dan penanggung jawab | Gunakan fixtures lokal; keputusan pilot nyata tetap memerlukan checklist dan persetujuan tersendiri |
| Privasi/kepatuhan | Data orang nyata, retensi operasional, perlindungan barang dan sengketa nyata | Coursework hanya memakai data fiktif; review nyata di luar cakupan |

Merchant dan menu Makanan dapat dibaca dari backend. Checkout coursework dapat menggunakan route/pembayaran mock setelah implementasi mode simulasi tersedia. Checkout tetap tertutup untuk transaksi/provider nyata.

## Batas implementasi saat ini

- Order, penawaran Driver, perubahan status perjalanan, tampilan riwayat, pemantauan Admin, dan agregat Manager sudah tersambung melalui API dan database bersama.
- Penerimaan pesanan coursework dapat berjalan setelah konfigurasi mode simulasi, seed fiktif, dan adapter mock tersedia.
- Pembayaran Tunai dan digital simulasi dicatat terpisah dari status perjalanan.
- Maps, geocoding, OTP, push, dan GPS nyata tidak aktif; UI/API harus menyebut mode simulasi. Form koordinat fixture/manual tetap dapat dipakai.

## Acuan

PRD historis melarang asumsi untuk keputusan yang saat itu belum disetujui. Baseline akademik kini menetapkan perilaku simulasi; gate provider dan peluncuran nyata tetap terpisah.
