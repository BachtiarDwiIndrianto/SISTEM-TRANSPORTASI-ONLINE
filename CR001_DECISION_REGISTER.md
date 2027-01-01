# Register Keputusan CR-001: Makanan dan Kirim

Status: konsolidasi keputusan yang sudah disetujui dan keputusan yang masih menunggu Owner.

Untuk demonstrasi coursework lokal, keputusan simulasi lengkap telah dikonsolidasikan di [`ACADEMIC_SIMULATION_DECISIONS.md`](ACADEMIC_SIMULATION_DECISIONS.md). Tabel gate di bawah hanya berlaku untuk kesiapan pilot/operasi nyata; jangan menahan simulasi lokal karena provider, kontrak, atau persetujuan peluncuran nyata belum tersedia.

Pembaruan 20 Desember 2026: baseline aturan bisnis untuk tugas akademik ditetapkan di `BUSINESS_RULES_COURSEWORK.md` atas permintaan pemilik proyek. Baseline tersebut menyelesaikan nilai dan kebijakan simulasi yang sebelumnya TBD, dan mengesampingkan uraian TBD yang bertentangan untuk simulasi ini. Gate teknis, kepatuhan, dan aktivasi layanan nyata tetap tertutup.

Dokumen ini merapikan perbedaan antara register TBD PRD, kebijakan pilot, dan kesiapan teknis. Tarif pilot serta batas kiriman yang sudah disepakati tetap mengikuti `TARIFF_PROPOSAL.md` dan `FOOD_DELIVERY_POLICY.md`. Kesiapan teknis tidak dianggap sebagai persetujuan kebijakan atau aktivasi layanan.

## Keputusan yang sudah disetujui

| Topik | Ketetapan |
|---|---|
| Scope | Empat lay
anan resmi adalah Ojek, Mobil, Makanan, dan Kirim. Promo menjadi scope untuk semua layanan. |
| Tarif pilot Makanan | Harga item berasal dari merchant aktif. Ongkir memakai tarif jarak Ojek. Biaya layanan pelanggan dan potongan merchant 0% selama pilot. |
| Tarif pilot Kirim | Satu paket motor standar; ongkir memakai tarif jarak Ojek; biaya layanan tambahan 0%. |
| Batas paket pilot | Berat maksimal 5 kg dan dimensi maksimal 40 x 30 x 30 cm. Barang ilegal, senjata, bahan berbahaya/mudah terbakar, narkotika, uang tunai, hewan hidup, serta barang yang tidak aman ditolak. Barang rapuh/bernilai tinggi belum diterima sampai kebijakan perlindungan disetujui. |
| Pembayaran | Tunai, QRIS, dan E-Wallet eksternal setelah layanan selesai. Status order selesai dan status pembayaran tetap terpisah. Attempt digital timeout 5 menit; maksimal 3 percobaan total (percobaan pertama dan 2 retry), lalu fallback Tunai tersedia setelah percobaan gagal/kedaluwarsa/dibatalkan. |
| Promo | Berlaku untuk empat layanan. Backend menentukan kelayakan dan nilai potongan; penggunaan harus atomik dan tercatat satu kali. |
| Komisi pilot (TD-15) | Komisi perusahaan 15% dari ongkir dasar; pendapatan kotor Driver 85%. Berlaku untuk Ojek, Mobil, dan ongkir Makanan/Kirim. Harga menu tidak menjadi dasar komisi Driver; potongan Merchant tetap 0%. Hitung setelah layanan selesai dan pembayaran terkonfirmasi. Pesanan batal/tanpa Driver tidak menghasilkan komisi. Simpan snapshot ongkir dan persentase per pesanan. Refund/koreksi dicatat sebagai penyesuaian terpisah. |
| Manajer | Read-only. Ekspor CSV hanya jika sumber data dan izin sudah disetujui serta gate terkait terpenuhi. |
| Merchant pilot | Merchant/menu dimasukkan dan diaktifkan Admin secara manual; tidak ada pendaftaran mandiri selama pilot. |
| Matching Kirim pilot | Paket motor saja; Driver harus terverifikasi dan online untuk menerima tawaran. Detail area dan kelayakan kendaraan tetap menunggu penetapan. |
| Promo pilot | Aturan Promo simulasi tercatat di `BUSINESS_RULES_COURSEWORK.md`; redemption tetap nonaktif sampai dukungan backend siap. |
| Aktivasi | Peluncuran sebagai pilot terbatas setelah checklist kesiapan lulus, bukan pembukaan umum. |
| Status Makanan | Urutan status dan hak merchant menolak sebelum persiapan mengikuti urutan pada bagian usulan yang kini disetujui di bawah. |
| Bukti Kirim | Nama penerima dan foto bukti serah-terima wajib; foto disimpan privat dengan akses terbatas dan retensi 90 hari. Bukti pada pesanan dengan keluhan/sengketa dipertahankan sampai penanganan selesai. |
| Pembayaran pilot | QRIS dan E-Wallet eksternal dibuka pada pilot, mengikuti pembayaran pascalayanan, timeout digital 5 menit, dan maksimum 3 percobaan total. Kesiapan provider, webhook, rekonsiliasi, fallback, serta refund tetap menjadi gate teknis/operasional sebelum checkout aktif. |
| Pembatalan pilot | Gratis sebelum merchant mulai menyiapkan Makanan atau sebelum paket Kirim dijemput. Setelah itu pelanggan menghubungi Bantuan; petugas menilai biaya/refund, tanpa refund otomatis. |

## Gate yang masih tersisa di luar simulasi akademik

Baseline aturan tugas dirinci di `BUSINESS_RULES_COURSEWORK.md`. Keputusan itu menyelesaikan kebijakan untuk simulasi, bukan untuk operasi nyata. Hal berikut tetap membutuhkan pemilik, persetujuan, atau kesiapan teknis sebelum layanan nyata dibuka.

| ID / topik | Usulan baseline | Yang perlu disetujui |
|---|---|---|
| CR001-TBD-08/09 Pembayaran | Kebijakan tugas menetapkan pembayaran pascalayanan, timeout 5 menit, maksimum 3 percobaan, dan fallback Tunai. | Provider, webhook/idempotensi, rekonsiliasi, callback terlambat, refund/void, dan uji integrasi nyata. |
| CR001-TBD-06 Pembatalan | Kebijakan biaya dan eskalasi simulasi ditetapkan di `BUSINESS_RULES_COURSEWORK.md`. | Prosedur refund provider nyata, kontrak petugas, dan review legal/sengketa nyata. |
| CR001-TBD-01 Merchant | Jadwal, jeda toko, dan batas respons simulasi ditetapkan di baseline tugas. | Kontrak Merchant, penanggung jawab hubungan, dan kesiapan jam/SLA aktual. |
| CR001-TBD-03 Matching Kirim | Motor, Driver terverifikasi, batas tawaran, dan waktu pencarian simulasi ditetapkan di baseline tugas. | Cakupan geografis, integrasi lokasi, dan kelayakan operasi aktual. |
| CR001-TBD-04 Kirim | Batas paket, bukti, retensi simulasi, dan jangka waktu sengketa ditetapkan di baseline tugas. | Tanggung jawab/perlindungan hukum nyata dan kebijakan retensi operasional. |
| CR001-TBD-10 Aktivasi | Checkout mock dapat dipakai untuk coursework lokal; checkout nyata tetap tertutup. | Wilayah, merchant/Driver, kapasitas, pemilik operasi, kriteria penghentian, dan persetujuan peluncuran nyata. |
| CR001-TBD-11 Status Makanan | Urutan status, timeout Merchant/Driver, dan kondisi no-driver ditetapkan di baseline tugas. | Uji end-to-end dan kesiapan Merchant untuk operasi nyata. |
| Promo redemption | Eligibility, diskon, kuota, serta pembalikan ditetapkan untuk tugas. | Ledger atomik, audit, dan uji pembatalan/refund sebelum redemption dibuka. |

## Checklist aktivasi teknis dan operasional

Semua poin berikut harus lulus sebelum checkout pelanggan dibuka:

- Keputusan usulan yang memengaruhi layanan telah disetujui Owner dan diselaraskan ke PRD/policy.
- Instance OSRM yang dikelola sendiri tersedia; jangan bergantung pada server demo publik.
- Tarif pilot, cakupan wilayah, merchant/menu, batas paket, serta ongkir ditampilkan dari backend.
- Pembayaran yang dibuka untuk tahap pilot tersedia dari ujung ke ujung; status pembayaran tidak disimpulkan dari status pesanan.
- Matching Driver, transisi status, pembatalan, kegagalan/no-driver, dan retry permintaan tercakup oleh backend.
- Bantuan menerima keluhan, pembatalan pasca-persiapan/penjemputan, dan eskalasi SOS; ada petugas serta prosedur tindak lanjut.
- Bukti Kirim tersimpan privat dengan aturan akses, retensi, dan penghapusan yang disetujui.
- Pemantauan, audit, rekonsiliasi pembayaran, dan prosedur penghentian pilot tersedia.
- Promo tetap nonaktif sampai aturan dan pencatatan redemption siap.
- Owner menyetujui wilayah, mitra, kapasitas, dan tanggal mulai pilot.

## Perbedaan dokumen yang diselaraskan

- `TARIFF_PROPOSAL.md` dan `FOOD_DELIVERY_POLICY.md` menyatakan tarif serta batas pilot Makanan/Kirim disetujui, sedangkan register lama PRD menandai seluruh topik tersebut TBD. PRD kini memisahkan bagian yang sudah final dari rincian yang masih terbuka.
- Keputusan metode pembayaran, waktu pascalayanan, timeout 5 menit, retry, dan fallback Tunai sudah final sebagai requirement. Provider, alur teknis, refund, dan rekonsiliasi belum final.
- Endpoint dan konfigurasi backend yang tersedia tidak berarti checkout telah diaktifkan. Aktivasi tetap melalui checklist dan persetujuan pilot.

## Urutan persetujuan

1. Selesaikan provider dan prosedur teknis/operasional QRIS serta E-Wallet sebelum checkout pilot diaktifkan. Pembukaan metode sudah disetujui; kesiapan integrasi belum.
2. Implementasikan ledger pembatalan, pembagian hasil, dan redemption Promo; checkout tetap tertutup sampai pengujian teknis lulus.
3. Verifikasi wilayah, kapasitas, merchant/Driver, provider, prosedur sengketa, serta pemilik operasi sebelum mempertimbangkan pilot nyata.
