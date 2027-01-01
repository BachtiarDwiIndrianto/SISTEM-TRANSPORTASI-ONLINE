# Keputusan baseline untuk simulasi akademik

Status: baseline keputusan untuk demonstrasi lokal dengan data fiktif. Baseline ini tidak menyetujui operasi publik, memakai data orang nyata, membuka kredensial/provider produksi, atau menyatakan integrasi eksternal aktif. Nilai teknis yang masih membutuhkan provider diganti adapter simulasi yang diberi label.

## Keputusan produk dan alur

| ID/topik | Keputusan baseline simulasi |
|---|---|
| D-02 Navigasi | Navigasi Customer: Beranda, Pesanan, Promo, Bantuan, Akun. Navigasi Driver: Beranda, Tawaran, Riwayat, Pendapatan, Bantuan, Akun. |
| D-04 Fase rilis | Keempat layanan dan Promo tersedia dalam lingkungan coursework lokal setelah simulasi end-to-end lulus. Tidak ada pesanan yang dikirim ke Driver atau Merchant sungguhan. |
| D-05 Identitas | Nama tampilan aplikasi tetap “Ojek Online”; logo/ikon yang belum final memakai aset placeholder dan tidak memblokir alur fitur. |
| Scope layanan | Empat layanan dapat dicoba di lingkungan lokal: Ojek, Mobil, Makanan, dan Kirim. Semua transaksi berlabel simulasi. |
| Tarif | Gunakan tarif di `TARIFF_PROPOSAL.md`. Harga authoritative berasal dari backend. Tol/parkir hanya dapat ditambahkan sebagai biaya fiktif yang dikonfirmasi pada layar simulasi. |
| D-03 / TD-07 Peta; TD-08/09 OTP dan sesi | Gunakan fixture koordinat Jabodetabek dan mock lokal. Jika OSRM lokal tidak tersedia, hitung estimasi dari jarak garis lurus dikali 1,25; tampilkan sebagai estimasi simulasi, tanpa instruksi belok atau klaim rute jalan sebenarnya. OTP dibuat oleh provider mock; tidak mengirim SMS/WhatsApp/email. |
| Matching | Candidate hanya Driver fiktif berstatus terverifikasi, online, kendaraan cocok, dan berada dalam radius 10 km. Tawaran berlaku 30 detik; lanjut ke kandidat berikutnya; pencarian berakhir setelah 10 menit atau semua kandidat habis. Lingkungan tanpa worker mempercepat waktu lewat kontrol simulasi. |
| Status perjalanan | Driver menandai tiba, mulai perjalanan, lalu selesai. Backend menjadi sumber status; klien yang tersambung ulang memuat status terakhir. Pembatalan standar gratis sebelum perjalanan dimulai; sesudah dimulai hanya melalui keluhan. |
| Perubahan alamat | Alamat tidak dapat diganti setelah order dibuat. Sebelum perjalanan dimulai, pelanggan dapat membatalkan dan membuat pesanan baru. |
| Makanan | Satu keranjang hanya untuk satu Merchant. Merchant fiktif menerima/menolak dalam 5 menit; persiapan dimulai setelah menerima. Driver dicari setelah pesanan siap; no-driver mengikuti batas matching di atas. |
| Kirim | Motor, maksimum 5 kg dan 40 x 30 x 30 cm. Barang berbahaya, ilegal, uang tunai, hewan hidup, rapuh, dan bernilai tinggi ditolak. Nama penerima dan bukti serah-terima fiktif wajib pada simulasi selesai. |
| Promo | Berlaku untuk empat layanan mengikuti formula dan batas di `BUSINESS_RULES_COURSEWORK.md`. Satu kode per order, tidak ditumpuk. Reservasi, capture, pelepasan, dan refund harus tercatat atomik. |
| Pembatalan | Gratis sebelum perjalanan Ojek/Mobil dimulai, sebelum Makanan masuk PREPARING, dan sebelum paket Kirim dijemput. Setelah batas tersebut, buat kasus Bantuan; sistem tidak menghitung biaya atau refund otomatis. |
| D-06 / D-10 / D-24 Bantuan dan keluhan | Customer/Driver memilih kategori, order terkait bila ada, dan uraian. Admin fiktif menerima antrean; target simulasi tanda terima 1 hari kerja dan keputusan 3 hari kerja. Tidak ada nomor dukungan/darurat eksternal palsu. |
| SOS | Buat event prioritas tinggi di antrean internal Admin, kirim in-app notification, dan tampilkan teks bahwa tidak ada layanan darurat eksternal yang dihubungi. Jangan tampilkan nomor darurat palsu. |
| D-18 Pembayaran Tunai | Setelah layanan selesai, Driver memilih “diterima” atau “belum diterima”. Hanya “diterima” yang mengubah pembayaran simulasi menjadi PAID. Customer dapat membuka sengketa selama 24 jam; sengketa dibuat sebagai keluhan dan tidak ada transfer uang. |
| Pembayaran digital | QRIS/E-Wallet memakai mock provider default dengan pilihan hasil berhasil, pending, gagal, timeout, dan refund. Attempt berlaku 5 menit, maksimal 3 attempt termasuk yang pertama, lalu fallback Tunai. Midtrans sandbox tetap hanya sandbox; tidak ada pembayaran nyata. |
| Komisi | 15% perusahaan dan 85% pendapatan bersih simulasi Driver dari ongkir eligible, setelah order selesai dan pembayaran simulasi PAID. Formula rinci mengikuti `BUSINESS_RULES_COURSEWORK.md`; tidak ada payout. |
| Q-ODR-009 Rating | Aktif hanya pada simulasi: Pelanggan memberi Driver dan Driver memberi Pelanggan rating 1–5 setelah order selesai; masing-masing satu rating per arah pada setiap order, boleh diubah selama 24 jam. Rating tersimpan di state simulasi dan dipakai agregat SPK SAW. Tidak ada rating fiktif yang ditambahkan ke seed dan tidak ada rating yang memblokir akun otomatis. |

## Akun, akses, dan data

| ID/topik | Keputusan baseline simulasi |
|---|---|
| D-11 Akun | Customer dapat mengubah nama dan preferensi; perubahan nomor/email memerlukan verifikasi OTP mock. Penghapusan akun menjadi soft delete dan mempertahankan referensi transaksi fiktif. |
| Login dan OTP | Role Customer, Driver, Admin, Manager tetap terpisah. OTP lokal dibuat oleh provider mock, diberi label simulasi, dan kode hanya ditampilkan di lingkungan development. Tidak memakai SMS/WhatsApp/email nyata. |
| Sesi | Access token berumur 15 menit dan refresh session 7 hari; logout mencabut sesi perangkat saat ini. Reset akun pada tugas dilakukan melalui alur lokal, bukan provider eksternal. |
| Peran | Default-deny. Admin boleh mengelola katalog, order, keluhan, status akun, dan verifikasi sesuai permission eksplisit. Manager hanya membaca agregat dan mengunduh laporan agregat; Manager tidak memutasi order, akun, pembayaran, atau Promo. |
| Dokumen Driver | Dokumen hanya fixture fiktif atau gambar placeholder bertanda simulasi. Simpan privat lokal; Driver melihat miliknya, Admin terotorisasi dapat memeriksa, Manager tidak dapat membuka. Hapus otomatis setelah 90 hari simulasi. |
| Lokasi | Lokasi Driver direplay dari fixture hanya selama order aktif, dengan interval simulasi 10 detik. Hentikan saat selesai/batal. Jangan mengakses GPS perangkat atau mengirim data lokasi ke provider luar dalam mode simulasi. |
| Retensi | Data operasional fiktif dapat dipertahankan untuk penilaian. Koordinat simulasi dihapus setelah 30 hari; bukti Kirim setelah 90 hari; audit minimal berisi aktor, aksi, waktu, dan ID record tanpa OTP/token/dokumen. |
| Notifikasi | In-app notification menjadi kanal utama dan dapat ditandai dibaca oleh pemilik. Push/SMS/email tidak dikirim; mock hanya menampilkan status “simulasi”. |
| Fraud | Tidak ada pemblokiran otomatis. Aturan sederhana hanya membuat flag untuk pemeriksaan manual Admin; keputusan dan alasan dicatat. |
| D-14 / D-15 KPI dan akses Manager | Zona waktu Asia/Jakarta. Default 30 hari, harian. Nilai transaksi dihitung dari payment PAID; komisi hanya dari settlement selesai/lunas; pembatalan, promo, transaksi pending, dan refund ditampilkan terpisah. CSV hanya agregat. Manager hanya menerima agregat dan tidak dapat mengubah data. |
| D-16 / D-29 Izin Admin | Default-deny. Admin operasional dapat mengelola katalog, order, Promo, akun, dokumen, keluhan, dan SOS hanya dengan permission per aksi; aksi sensitif dicatat di audit log. |
| D-20 Retensi lokasi | Koordinat simulasi tidak dikirim keluar; replay hanya selama order aktif. Hapus koordinat setelah 30 hari. |
| D-21 Fraud | Pemeriksaan manual Admin saja. Flag tidak menolak order atau menonaktifkan akun otomatis. |
| D-22 Kapasitas | Target uji coursework 100 sesi aktif bersamaan, bukan 1.000; hasil harus diukur sebelum menyatakan target tercapai. |
| D-23 Status dan pencarian | Gunakan 30 detik per tawaran, 10 km radius, 10 menit total; backend status tetap authoritative saat koneksi putus dan sinkron saat tersambung. |
| D-25 Tarif | Tarif Ojek/Mobil dan rumus pembulatan mengikuti `TARIFF_PROPOSAL.md`; perubahan tarif hanya melalui Admin berizin dan audit log. |
| Beban tugas | Target uji lokal ditetapkan 100 sesi simulasi bersamaan. Ini target pengujian, bukan klaim kapasitas yang sudah tercapai. |

## Integrasi dan batas simulasi

- Provider map, OTP, push, pembayaran, dan GPS memakai mock secara default. Setiap respons API/UI harus menyebut mode simulasi; mock tidak boleh dilaporkan sebagai integrasi aktif.
- Provider eksternal hanya berjalan bila dikonfigurasi khusus dan menunjukkan status sandbox/test secara eksplisit. Tidak ada kredensial produksi, transaksi uang, kontak darurat, atau komunikasi pelanggan nyata.
- Data seed harus fiktif, konsisten, dan dapat di-reset tanpa menghapus data pengguna yang bukan fixture.
- Semua perubahan keputusan ini berlaku untuk coursework lokal saja. Penggunaan nyata tetap memerlukan penanggung jawab, legal/privacy, kontrak provider/merchant, wilayah, keamanan, dan persetujuan peluncuran.

## Pemetaan gate

Keputusan produk di atas menutup pertanyaan aturan untuk demonstrasi, tetapi tidak otomatis mengubah gate keamanan, database, provider, atau peluncuran. Fitur dapat dibuka dalam mode simulasi setelah implementasi memakai mock dan uji kontrak lulus. Gate produksi tetap tertutup. Khusus tabel, authentication/authorization, rating, dan CR-001, perubahan schema hanya boleh melalui migration yang dapat diulang dan tidak menghapus record yang sudah ada.

## Keputusan pemilik proyek — 22 Desember 2026

Rating dua arah untuk pesanan selesai diaktifkan pada runtime database. Pelanggan dan Driver yang menjadi peserta pesanan dapat memberi nilai 1–5, satu per arah per pesanan, serta mengubahnya sampai 24 jam setelah pesanan selesai. Nilai harus berasal dari pengguna; seed tidak boleh mengisi rating. Keputusan ini menggantikan status Q-ODR-009 yang menutup rating database. Gate peluncuran publik tetap mengikuti persetujuan terpisah.
