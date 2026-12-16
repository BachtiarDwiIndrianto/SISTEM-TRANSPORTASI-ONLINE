# OJEK ONLINE — Master Feature List Final

**Status:** Acuan fitur resmi untuk Design Freeze Final  
**Berlaku sejak:** 9 Desember 2026  
**Otoritas:** keputusan Final Requirement Lock dari pemilik proyek  
**Baseline layar:** [Design Freeze Final](DESIGN_FREEZE_FINAL.md)

Fitur di bawah merangkum keputusan yang disetujui. Dokumen ini tidak menetapkan ulang Technical Decision, permission Admin, kontrak, arsitektur, atau aturan operasi yang belum diputuskan.

| ID | Fitur baseline | Cakupan/ketentuan |
|---|---|---|
| MF-01 | Aplikasi Customer | Akses akun, beranda, pemilihan layanan, detail pesanan, notifikasi, aktivitas, akun, dan bantuan sesuai screen baseline. |
| MF-02 | Aplikasi Driver | Akses akun dan verifikasi, status kerja, penawaran dan pelaksanaan order, ringkasan, riwayat, pendapatan, bantuan, serta notifikasi sesuai screen baseline. |
| MF-03 | Operasi Admin | Monitoring dan pengelolaan yang ditampilkan di 17 screen mengikuti hak akses dan gate yang sudah ditentukan. |
| MF-04 | Analitik Manager | Dashboard dan laporan baca-saja. Tidak ada kemampuan tulis atau mutasi. |
| MF-05 | Layanan Ojek | Layanan resmi; order dan pelaksanaan direpresentasikan dalam aplikasi Customer/Driver serta monitoring terkait. |
| MF-06 | Layanan Mobil | Layanan resmi; order dan pelaksanaan direpresentasikan dalam aplikasi Customer/Driver serta monitoring terkait. |
| MF-07 | Layanan Makanan | Layanan resmi; Customer melihat merchant/menu/pesanan. Admin memiliki layar merchant, menu, dan promo. Tidak ada portal Merchant terpisah. Merchant rating dan fitur yang ditandai Fase 2 dikecualikan dari MVP. |
| MF-08 | Layanan Kirim Barang | Layanan resmi; Customer memasukkan detail kiriman dan melihat status antar. Rincian operasi yang belum disepakati tetap mengikuti gate terkait. |
| MF-09 | Pembayaran Tunai | Metode pembayaran yang disetujui. Pembayaran dilakukan setelah layanan selesai. |
| MF-10 | Pembayaran QRIS | Metode pembayaran yang disetujui setelah layanan selesai. UI Stitch hanya mockup; integrasi nyata tidak diklaim tersedia. |
| MF-11 | Pembayaran E-Wallet eksternal | Metode pembayaran melalui penyedia eksternal setelah layanan selesai. Tidak mencakup wallet internal. UI hanya mockup; integrasi nyata tidak diklaim tersedia. |
| MF-12 | Rating Customer dan Driver | Opsional; tidak boleh dipaksakan sebagai prasyarat menyelesaikan alur layanan. |
| MF-13 | Promo | Promo berlaku untuk seluruh empat layanan. Ketentuan teknis, eligibility, kalkulasi, redemption, reversal, dan gate implementasi yang belum ditetapkan tidak disimpulkan oleh daftar ini. |
| MF-14 | Pembayaran pascalayanan | Urutan pengalaman: layanan diselesaikan dahulu, kemudian Customer membayar dengan metode yang disepakati. Penyelesaian layanan dan status pembayaran tetap konsep berbeda. |
| MF-15 | Batas MVP/Fase 2 | Merchant rating dan semua fitur yang telah ditetapkan Fase 2 berada di luar MVP. Tidak ada OJEK Wallet internal. |
| MF-16 | Manager read-only terhadap operasi | Seluruh sepuluh screen Manager tidak membuat, mengubah, menghapus, menyetujui, atau memutasi data/transaksi. Salinan CSV bersyarat tidak mengubah data dan mengikuti `MANAGER_CSV_EXPORT_POLICY.md`. |

## Keputusan terbuka terkait fitur

Kebijakan refund, void, dan penanganan sengketa setelah pembayaran digital terverifikasi berstatus **`NEEDS OWNER APPROVAL`**. Harus diputuskan sebelum alur refund terkait diimplementasikan. Master Feature List ini tidak mengisi keputusan tersebut.

## Status pemeliharaan

Jangan menambah, menghapus, atau mengubah definisi fitur dalam daftar ini tanpa dasar keputusan pemilik proyek. Perubahan yang disetujui harus dicatat sebagai revisi dengan sumber keputusan dan dampak terhadap matriks screen.

## Addendum Final Requirement Lock (9 Desember 2026)

ID MF-01…MF-16 tetap dipertahankan. Baris berikut menambahkan traceability bagi requirement final yang belum tercakup eksplisit; fitur-fitur ini dipetakan ke screen yang sudah ada di Feature-to-Screen Matrix dan tidak menambah jumlah screen.

| ID | Fitur baseline tambahan | Cakupan dan batas |
|---|---|---|
| MF-17 | Pembayaran digital pascalayanan | QRIS/E-Wallet eksternal; timeout 5 menit, retry, fallback Tunai. Provider, protokol, jumlah retry dan webhook tetap keputusan teknis terbuka. Refund/void/sengketa terverifikasi NEEDS OWNER APPROVAL. |
| MF-18 | Rating dua arah opsional | Customer menilai Driver dan Driver menilai Customer; tidak wajib untuk menyelesaikan alur. |
| MF-19 | Bukti pengiriman | Foto dan nama penerima pada penyelesaian Kirim; storage/retensi/akses TBD. |
| MF-20 | Chat teks dan berbagi lokasi | Dalam konteks order Customer–Driver; kanal, privasi dan retensi tetap TBD. |
| MF-21 | SOS dasar dan Bantuan | Akses keselamatan dasar; penerima, kanal, SLA dan nomor tetap TBD. |
| MF-22 | Pengaduan Customer/Driver | Pengajuan dan tindak lanjut Admin; proses/permission teknis mengikuti TD terkait. |
| MF-23 | Alamat tersimpan dan favorit | Data alamat milik Customer; field dan batas penyimpanan TBD. |
| MF-24 | Audit Log | Catat event sensitif yang ditetapkan; skema, sink dan retensi belum disahkan. |
| MF-25 | Manager read-only terhadap operasi | Semua 10 screen tidak menyediakan mutasi atau persetujuan operasional/keuangan. Unduhan salinan CSV dapat tersedia secara bersyarat tanpa mengubah data bisnis. |

MF-05…08 tetap empat layanan; MF-13 tetap Promo untuk empat layanan; MF-09…11 dan MF-14 tetap merekam pembayaran pascalayanan dan pemisahan status layanan/payment. Persetujuan produk tidak mengesahkan API, schema, permission granular, provider atau fase operasi.
