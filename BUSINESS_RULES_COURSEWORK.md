# Baseline Aturan Bisnis untuk Tugas Akademik

Status: **ditetapkan sebagai baseline simulasi** atas permintaan pemilik proyek pada 20 Desember 2026.

Keputusan tambahan untuk fitur dan gate yang sebelumnya belum memiliki baseline coursework dicatat di [`ACADEMIC_SIMULATION_DECISIONS.md`](ACADEMIC_SIMULATION_DECISIONS.md). Jika ada perbedaan dengan catatan TBD historis, baseline akademik tersebut yang berlaku untuk simulasi lokal.

Semua nilai dan prosedur di dokumen ini hanya untuk aplikasi tugas dengan data fiktif. Ketetapan ini tidak menyatakan kesiapan usaha nyata, kepatuhan hukum, persetujuan penyedia pembayaran, ataupun izin membuka layanan kepada publik. Gate teknis yang tercatat di backend tetap berlaku.

## 1. Tarif dan biaya

- Tarif Ojek dan Mobil memakai nominal, jarak inklusif, ongkos per kilometer, dan pembulatan di `TARIFF_PROPOSAL.md`.
- Tarif Makanan dan Kirim memakai ongkir jarak Ojek. Harga makanan berasal dari menu Merchant. Batas Kirim tetap 5 kg dan 40 x 30 x 30 cm.
- Biaya layanan yang dibebankan kepada pelanggan adalah Rp0 selama simulasi.
- Tol dan parkir hanya boleh ditambahkan sebesar biaya aktual setelah pelanggan menyetujuinya. Tidak ada biaya tunggu atau biaya pembatalan selama simulasi.
- Jarak dihitung dari rute backend dalam meter. Pembulatan tarif hanya dilakukan sekali pada total akhir menurut tarif layanan.

## 2. Komisi dan pendapatan Driver — TD-15 / keputusan komisi D-17

- Komisi perusahaan adalah **15%** dan bagian kotor Driver **85%** dari ongkir yang memenuhi syarat.
- Dasar Ojek dan Mobil adalah tarif perjalanan sebelum Promo. Dasar Makanan dan Kirim hanya ongkir; harga menu tidak menjadi dasar komisi Driver.
- Biaya tol/parkir aktual tidak masuk dasar komisi. Tidak ada potongan Merchant selama simulasi; Merchant menerima seluruh subtotal makanan.
- Nilai komisi dibulatkan ke rupiah penuh terdekat. Bagian Driver dihitung sebagai dasar komisi dikurangi komisi perusahaan supaya jumlahnya selalu tepat sama dengan dasar tersebut.
- Komisi dicatat setelah layanan berstatus selesai dan pembayaran berstatus lunas. Pesanan batal, tanpa Driver, atau belum lunas tidak menghasilkan komisi final.
- Promo didanai perusahaan dan tidak mengurangi bagian Driver atau nilai Merchant. Biaya Promo dicatat terpisah; laporan harus membedakan komisi bruto dari dampak Promo.
- Pengembalian dana atau koreksi setelah settlement dicatat sebagai penyesuaian terpisah dan tidak mengubah snapshot pesanan awal.

**Penyelarasan istilah:** pada kode, `TD-15` adalah gate komisi. PRD lama menyebut pertanyaan komisi sebagai `D-17`; keduanya menunjuk topik yang sama untuk baseline akademik ini. `D-15` pada tabel keputusan PRD adalah akses data Manager dan merupakan keputusan berbeda.

## 3. Promo

- Satu kode Promo dapat dipakai paling banyak sekali dalam satu pesanan; Promo tidak dapat ditumpuk.
- Promo hanya berlaku untuk layanan yang dicantumkan. Waktu mulai berlaku inklusif dan waktu akhir tidak inklusif. Pesanan yang telah berhasil memesan Promo sebelum waktu akhir tetap memakai nilai yang tersimpan pada pesanan.
- Syarat minimum dihitung sebelum diskon: nilai tarif untuk Ojek/Mobil/Kirim dan subtotal menu untuk Makanan.
- Jenis diskon yang didukung adalah nominal tetap atau persentase. Keduanya dibatasi maksimal Rp20.000; diskon persentase dibulatkan ke bawah ke rupiah penuh. Diskon tidak boleh melebihi nilai yang memenuhi syarat atau membuat total yang dibayar menjadi kurang dari Rp1.
- Batas penggunaan global mengikuti `usage_limit`; satu akun hanya dapat memakai kode yang sama sekali. Nilai batas yang kosong berarti tidak dibatasi secara global.
- Validasi kelayakan, penguncian kuota, pencatatan redemption, dan pembuatan pesanan harus atomik di backend. Kode yang sama tidak boleh melampaui kuota akibat dua checkout bersamaan.
- Pesanan `NO_DRIVER` atau dibatalkan sebelum layanan dimulai melepaskan reservasi kuota. Pesanan yang sudah dimulai mempertahankan reservasi sampai hasil keluhan/refund diputuskan. Keputusan refund penuh membalik redemption dan mengembalikan kuota.
- Redemption tetap **nonaktif** sampai validasi backend, ledger, pembalikan, dan audit siap. Aturan ini menetapkan perilaku target, bukan izin untuk mengaktifkannya sekarang.

## 4. Pesanan dan pencarian Driver

- Untuk Ojek/Mobil, tawaran Driver berlaku 30 detik. Penolakan atau kedaluwarsa meneruskan pencarian kepada kandidat berikutnya. Pencarian berakhir setelah 10 menit; jika belum ada Driver yang menerima, pesanan menjadi `NO_DRIVER` dan pelanggan dapat memesan ulang.
- Penerimaan pertama yang lolos penguncian backend menang. Waktu server menjadi acuan saat aplikasi kehilangan koneksi.
- Driver menandai tiba di titik jemput sebelum memulai perjalanan. Pesanan tidak dapat dibatalkan melalui aksi biasa setelah perjalanan dimulai; pelanggan menghubungi Bantuan untuk sengketa.
- Untuk Kirim, kendaraan harus motor, Driver harus terverifikasi dan online, serta paket harus memenuhi batas ukuran/berat dan daftar barang yang diterima.

## 5. Operasi Merchant Makanan

- Merchant hanya menerima pesanan ketika status aktif dan waktu lokal `Asia/Jakarta` berada dalam jam operasional. Jam buka termasuk; jam tutup tidak termasuk.
- Merchant memiliki waktu 5 menit untuk menerima atau menolak. Jika tidak merespons, pesanan berakhir tanpa biaya kepada pelanggan. Persiapan baru boleh dimulai setelah Merchant menerima.
- Urutan target: `CREATED → MERCHANT_ACCEPTED → PREPARING → READY_FOR_PICKUP → DRIVER_ASSIGNED → PICKED_UP → IN_TRANSIT → DELIVERED`.
- Pencarian Driver dimulai setelah pesanan siap diambil. Jika Driver belum ditemukan dalam 10 menit, pesanan berstatus `NO_DRIVER`.
- Pembatalan pelanggan gratis sebelum `PREPARING`. Setelah persiapan dimulai, pelanggan menghubungi Bantuan; tidak ada biaya atau refund otomatis. Petugas menilai kasus dan mencatat alasan serta keputusan.

## 6. Kirim Barang, bukti, dan pembatalan

- Pesanan Kirim wajib memuat alamat jemput/tujuan, deskripsi paket, berat/ukuran, nama penerima, dan nomor telepon penerima.
- Nama penerima dan foto serah-terima wajib dicatat Driver. Bukti disimpan privat selama 90 hari setelah `DELIVERED`, lalu dihapus otomatis.
- Akses foto dibatasi kepada pelanggan pemilik pesanan, Driver yang ditugaskan selama pesanan aktif, dan Admin yang memiliki izin untuk menangani keluhan. Manager tidak mendapat akses ke foto atau data penerima.
- Pelanggan dapat mengajukan sengketa bukti serah-terima dalam 7 hari kalender setelah status `DELIVERED`. Bantuan menargetkan keputusan dalam 3 hari kerja.
- Pembatalan gratis sebelum `PICKED_UP`. Setelah paket dijemput, perubahan/pembatalan harus melalui Bantuan; tidak ada refund otomatis dan keputusan wajib dicatat.
- Barang terlarang, berbahaya, ilegal, uang tunai, hewan hidup, barang rapuh, dan barang bernilai tinggi tidak diterima dalam simulasi.

## 7. Pembayaran dan keluhan

- Pembayaran dilakukan setelah layanan selesai. Tunai, QRIS, dan E-Wallet adalah metode target; pembayaran digital memiliki batas 5 menit dan maksimal 3 percobaan total sebelum opsi Tunai.
- Pembayaran digital yang belum terkonfirmasi tidak dianggap lunas. Refund yang disetujui dikirim ke metode pembayaran asal; proses provider, webhook, rekonsiliasi, dan void tetap menunggu kesiapan teknis.
- Pembatalan Ojek/Mobil sebelum perjalanan dimulai tidak dikenai biaya. Pembatalan setelah perjalanan dimulai ditangani sebagai keluhan, bukan pembatalan biasa.
- Keluhan mendapat tanda terima paling lambat 1 hari kerja dan target penyelesaian 3 hari kerja. Kasus yang memerlukan bukti atau keputusan refund dapat diperpanjang dengan catatan alasan dan pemberitahuan kepada pelapor.
- Catatan tindak lanjut tidak boleh memuat informasi pembayaran rahasia atau dokumen identitas yang tidak diperlukan.

## 8. Keputusan yang sengaja tidak dibuka

- Rating dua arah tersedia untuk pesanan selesai sesuai TD-21. Pelanggan dan Driver yang terlibat dapat memberi nilai 1–5, satu rating per arah pada pesanan, dan memperbaruinya selama 24 jam. Runtime database menyimpan rating pada `order_ratings`; mode lokal menyimpannya di state lokal. Tidak ada rating awal, ulasan teks, atau pemblokiran akun otomatis.
- Tarif di dokumen ini adalah baseline simulasi. Pemeriksaan terhadap aturan dan biaya wilayah nyata bukan bagian persetujuan ini.
- Provider pembayaran, kredensial, rute produksi, wilayah/kapasitas pilot nyata, kontrak Merchant, perlindungan hukum barang, dan akses Admin granular tidak ditetapkan di sini.
- Ketetapan aturan bisnis tidak membuka checkout, matching, settlement, Promo redemption, atau layanan eksternal. Semua gate teknis dan kesiapan pilot tetap harus lulus terpisah.
