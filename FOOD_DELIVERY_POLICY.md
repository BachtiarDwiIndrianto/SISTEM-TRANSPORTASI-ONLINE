# Aturan awal Makanan dan Kirim

Status: tarif/batas pilot dan keputusan terbatas dalam `CR001_DECISION_REGISTER.md` disetujui. Operasi hanya boleh dimulai sebagai pilot terbatas setelah checklist kesiapan lulus; checkout tetap nonaktif sampai route provider, pembayaran pilot, dan syarat aktivasi siap.

Rincian aturan simulasi Merchant, Promo, pembatalan, komisi, pencarian Driver, dan bukti Kirim ditetapkan di `BUSINESS_RULES_COURSEWORK.md`. Aturan tersebut menyelesaikan baseline tugas fiktif dan tidak mengaktifkan checkout atau pilot nyata.

## Makanan

- Hanya merchant aktif dan item menu aktif dengan harga positif yang tampil di katalog Pelanggan.
- Untuk pilot, Admin memasukkan dan mengaktifkan merchant/menu secara manual; tidak ada pendaftaran mandiri.
- Keranjang dibatasi ke satu merchant per pesanan.
- Status pilot Makanan yang disetujui: `CREATED` → `MERCHANT_ACCEPTED` → `PREPARING` → `READY_FOR_PICKUP` → `DRIVER_ASSIGNED` → `PICKED_UP` → `IN_TRANSIT` → `DELIVERED`.
- Pembatalan pelanggan gratis sebelum merchant mulai menyiapkan pesanan. Merchant dapat menolak sebelum persiapan dimulai. Setelah persiapan dimulai, pelanggan menghubungi Bantuan; petugas menilai biaya/refund dan tidak ada refund otomatis.
- Harga menu berasal dari katalog Admin. Ongkir memakai tarif jarak Ojek pilot; biaya layanan pelanggan dan potongan merchant 0% selama pilot.
- Nilai minimum dan diskon mengikuti `BUSINESS_RULES_COURSEWORK.md`. Redemption Promo tetap nonaktif sampai backend mendukung reservasi dan pembalikan kuota secara atomik.

## Kirim Barang

- Wajib mencatat alamat jemput, alamat tujuan, rincian barang, nama penerima, dan nomor telepon penerima.
- Matching pilot memakai motor; tawaran hanya dikirim kepada Driver terverifikasi yang online. Wilayah dan kelayakan kendaraan tetap perlu ditetapkan.
- Pilot dibatasi satu paket motor dengan berat maksimal 5 kg dan dimensi maksimal 40 × 30 × 30 cm.
- Ongkir memakai tarif jarak Ojek pilot; biaya layanan tambahan 0%.
- Status yang direncanakan: `CREATED` → `DRIVER_ASSIGNED` → `PICKED_UP` → `IN_TRANSIT` → `DELIVERED`.
- Saat serah-terima, Driver mencatat nama penerima dan bukti foto. Simulasi membatasi akses dan retensi bukti menjadi 90 hari sesuai `BUSINESS_RULES_COURSEWORK.md`; aturan untuk operasi nyata memerlukan review terpisah.
- Tidak menerima barang ilegal, senjata, bahan berbahaya/mudah terbakar, obat terlarang, uang tunai, hewan hidup, atau barang yang tidak dapat diangkut dengan aman. Barang rapuh dan bernilai tinggi harus ditolak sampai ada aturan perlindungan yang disetujui.
- Pembatalan pelanggan gratis sebelum paket dijemput. Setelah dijemput, perubahan alamat dan pembatalan harus melalui Bantuan; petugas menilai biaya/refund dan tidak ada refund otomatis. Ganti rugi, batas berat/ukuran lain, dan sengketa masih perlu aturan.

## Gerbang sebelum checkout

QRIS dan E-Wallet eksternal telah disetujui untuk pilot sebagai pembayaran pascalayanan; Tunai tetap menjadi fallback sesuai requirement. Checkout kedua layanan tetap ditahan sampai provider, webhook, rekonsiliasi, prosedur refund, batas tanggung jawab, dan syarat teknis aktivasi siap. Katalog Makanan yang sudah aktif bersifat baca-saja; tombol pesanan tidak membuat transaksi atau pesanan backend.

Redemption Promo tetap nonaktif sampai dukungan backend lulus. Layanan hanya dibuka secara terbatas setelah integrasi pembayaran QRIS/E-Wallet, bantuan operasional, bukti Kirim, dan checklist kesiapan di `CR001_DECISION_REGISTER.md` terpenuhi. Aturan simulasi untuk pembatalan, biaya/refund, SLA, dan sengketa tercatat di `BUSINESS_RULES_COURSEWORK.md`; prosedur dan kontrak operasi nyata memerlukan review terpisah.
