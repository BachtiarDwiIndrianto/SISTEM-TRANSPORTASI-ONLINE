# OJEK ONLINE — Design Freeze Final

**Status:** DESIGN FREEZE FINAL — DOCUMENTATION SYNCHRONIZED  
**Tanggal pencatatan:** 9 Desember 2026  
**Proyek Stitch:** `projects/14270190164669929008` (proyek yang sudah ada; tidak dibuat ulang)  
**Design System:** Urban Prestige — Burnished Amber

## Baseline resmi

| Aplikasi | Screen produksi terkunci |
|---|---:|
| Customer | 27 |
| Driver | 18 |
| Admin | 17 |
| Manager | 10 |
| **Total** | **72** |

Hitungan di atas mengikuti revisi final yang ditetapkan pemilik proyek. Inventaris Stitch berisi screen produksi tersebut serta satu screen referensi palet warna yang bukan screen produksi. Kanvas juga memiliki instance Design System; keduanya tidak dihitung ke dalam 72 screen. Tidak ada screen produksi yang ditambah atau dihapus dalam pencatatan baseline ini.

Design Freeze membekukan struktur screen, alur representasi, dan bahasa visual yang disetujui. Mockup pembayaran adalah representasi UI; keberadaannya tidak menyatakan integrasi QRIS atau E-Wallet telah tersedia.

## Keputusan Final Requirement Lock

Keputusan berikut dicatat sebagai persetujuan pemilik proyek untuk baseline produk:

1. Empat layanan: Ojek, Mobil, Makanan, dan Kirim Barang.
2. Cara bayar: Tunai, QRIS, dan E-Wallet eksternal.
3. Pembayaran terjadi setelah layanan selesai.
4. Rating Customer dan Driver opsional.
5. Promo dapat digunakan pada seluruh layanan.
6. Merchant rating dan fitur lain yang telah ditetapkan Fase 2 tidak termasuk MVP.
7. Tidak ada portal Merchant terpisah.
8. Tidak ada OJEK Wallet internal pada MVP.
9. Hak Manajer read-only terhadap data/transaksi operasional: tidak membuat, mengubah, menghapus, menyetujui, atau memutasi. Keputusan Phase 6F-A memperbolehkan unduhan salinan CSV secara bersyarat sesuai `MANAGER_CSV_EXPORT_POLICY.md`; gate data dan permission tetap berlaku.

### Keputusan terbuka

`NEEDS OWNER APPROVAL` — kebijakan refund, void, dan penanganan sengketa setelah pembayaran digital terverifikasi. Keputusan ini harus diselesaikan sebelum implementasi alur refund terkait. Tidak ada perilaku refund/void/sengketa yang ditetapkan oleh dokumen ini.

## Catatan validasi lima alur lintas aplikasi

> Pemeriksaan ini adalah walkthrough dokumentasi dan inventaris UI Stitch, bukan uji runtime, uji API, atau bukti integrasi pembayaran.

| Alur | Pemeriksaan representasi lintas aplikasi | Hasil dokumentasi |
|---|---|---|
| Ojek/Mobil: pilih layanan, pencarian, perjalanan, selesai | Screen Customer pemilihan, pencarian, pelacakan, selesai; Driver penawaran, menuju jemput, perjalanan, ringkasan | Cakupan screen ditemukan; pembayaran ditempatkan setelah layanan selesai. Integrasi operasional tidak diuji. |
| Makanan: temukan merchant, pilih menu, konfirmasi, status | Screen Customer Makanan; screen Admin merchant, menu, pesanan; Manager hanya analitik agregat | Representasi screen ditemukan; tidak ada portal Merchant. Aturan operasi dan integrasi tetap mengikuti keputusan produk/gate yang berlaku. |
| Kirim Barang: detail, konfirmasi, status antar | Screen Customer Kirim; monitoring Admin dan analitik Manager hanya jika tersedia sebagai agregat | Screen Customer ditemukan; pencocokan Driver dan operasi Kirim belum dibuktikan oleh mockup yang diperiksa. |
| Promo lintas empat layanan | Screen promo Customer dan pengelolaan Promo Admin; tampilan layanan/pemesanan terkait | Representasi UI ditemukan. Eligibility, perhitungan, dan redemption tidak divalidasi sebagai fungsi berjalan. |
| Pembayaran pascalayanan: Tunai/QRIS/E-Wallet eksternal | Screen selesai, detail/transaksi, QRIS, otorisasi E-Wallet, status bayar; Driver ringkasan; Admin pembayaran; Manager laporan baca-saja | Urutan pascalayanan tercermin pada rancangan. Pembayaran digital hanya mockup; refund/void/sengketa tetap terbuka. |

**Batas hasil:** walkthrough memastikan pemetaan layar dan kesesuaian dengan keputusan produk yang tercatat. Ia tidak mengesahkan aturan bisnis yang masih TBD, kesiapan backend, integrasi pihak ketiga, ataupun perilaku pada seluruh state perangkat.

## Pemeriksaan visual empat aplikasi

Walkthrough Design Freeze pada 9 Desember 2026 menelaah markup rancangan yang ada, termasuk empat screen representatif. Pada saat itu ekspor CSV di Dashboard dinonaktifkan dan ekspor laporan perusahaan terkunci. Catatan tersebut mendokumentasikan keadaan saat Freeze; kebijakan ekspor baru tanggal 13 Desember 2026 supersedes larangan umum, tanpa mengubah hasil historis walkthrough.

| Aplikasi | Hasil pemeriksaan dokumentasi visual |
|---|---|
| Customer | Lulus kesesuaian arah Urban Prestige—Burnished Amber: navy, amber, permukaan hangat, tipografi Outfit/Plus Jakarta Sans. Layout mobile 390 px. |
| Driver | Lulus kesesuaian palet dan tipografi bersama; layout mobile 390 px dan informasi operasional berorientasi tugas. |
| Admin | Lulus kesesuaian bahasa visual bersama; dashboard desktop 1280 px. Mutasi yang ditampilkan tetap terikat permission/gate, bukan disetujui oleh pemeriksaan visual. |
| Manager | Walkthrough pada tanggal Freeze tidak menemukan aksi tulis data operasional; kontrol ekspor yang terlihat saat itu disabled/terkunci. Read-only mutasi berlaku di seluruh 10 screen. Kebijakan CSV bersyarat terkini mengikuti Phase 6F-A. |

Pemeriksaan ini adalah pemeriksaan dokumenter berbasis rancangan/markup Stitch, bukan uji render pixel atau audit seluruh state, kontras, responsivitas breakpoint lain, atau implementasi aktual.

## Dokumen acuan dan aturan konflik

- [Master Feature List Final](MASTER_FEATURE_LIST_FINAL.md) adalah acuan resmi fitur.
- [Feature-to-Screen Matrix Final](FEATURE_TO_SCREEN_MATRIX_FINAL.md) adalah acuan resmi pemetaan 72 screen.
- Empat dokumen desain per aplikasi dan blueprint harus membaca baseline ini sebagai addendum final.
- Catatan atau matriks lama yang menyebut 65 screen, 24 Customer, 14 Admin, 9 Manager, cakupan layanan/pembayaran lama, rating/promo Fase 2, atau tema Playful Urban Mobility dinyatakan superseded untuk baseline desain/produk ini.
- Tidak ada Technical Decision (TD), kontrak API, model database, atau aturan refund yang diubah/disahkan melalui pencatatan baseline ini. Konflik teknis yang terdampak tetap dicatat terbuka.

## Catatan perubahan

| Revisi | Perubahan |
|---|---|
| Final | Menetapkan 72 screen produksi sebagai baseline; mencatat keputusan Final Requirement Lock; menetapkan Master Feature List dan matriks pemetaan; mencatat walkthrough lima alur, pemeriksaan visual empat aplikasi, batas Read-Only Manager, dan keputusan refund terbuka. |

## Keputusan/konflik yang belum terselesaikan

1. Refund, void, dan sengketa pembayaran digital terverifikasi: `NEEDS OWNER APPROVAL`.
2. Dokumen teknis lama masih memuat asumsi dan gate MVP yang berbeda tentang layanan tambahan, Promo, rating, dan metode pembayaran. Baseline desain ini tidak mengubah TD/API/database; pemilik produk dan pemilik teknis perlu merekonsiliasi dampak teknis sebelum implementasi.
3. Mockup pembayaran belum membuktikan integrasi QRIS/E-Wallet.
4. Screen Manager terkait pendapatan dan performa Merchant hanya menggunakan data yang berizin dan tetap read-only terhadap operasi. Unduhan CSV bersyarat mengikuti kebijakan Phase 6F-A; tidak ada hak ekspor menyeluruh yang aktif tanpa sumber data, permission, dan gate yang terpenuhi.

## Tahap berikutnya

Rekonsiliasi pemilik produk dan pemilik teknis atas dampak keputusan final terhadap PRD/TD/API/database, tanpa mengubah baseline 72 screen. Sebelum implementasi alur refund, dapatkan persetujuan eksplisit untuk kebijakan refund, void, dan sengketa digital.
