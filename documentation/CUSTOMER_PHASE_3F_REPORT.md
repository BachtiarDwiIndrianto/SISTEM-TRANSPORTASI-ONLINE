# Laporan Customer Phase 3F — Pembayaran dan Promo

**Status:** Implementasi tersedia; validasi teknis utama lulus. Seluruh alur transaksi pada tahap ini adalah simulasi lokal DEMO.

## 1. Ringkasan audit

- Feature-to-Screen Matrix menetapkan 27 screen produksi Customer. Phase 3F memakai screen yang sudah ada dan tidak menambah screen atau route produksi.
- Master Feature List dan PRD menetapkan Tunai, QRIS, dan E-Wallet eksternal setelah layanan selesai. Status layanan dan status pembayaran harus dipisahkan.
- QRIS dan E-Wallet dalam aplikasi ini berupa simulasi. PRD menegaskan bahwa mockup tidak membuktikan adanya integrasi provider.
- Promo termasuk scope produk untuk empat layanan. Kelayakan, kuota, stacking, aturan kalkulasi, redemption, reversal, dan fase aktivasi tertentu tetap terbuka.
- OJEK Wallet internal tidak termasuk scope Phase 3F; Master Feature List menempatkannya di luar MVP dan perencanaan proyek mengalokasikannya ke Phase 8.

## 2. Screen dan route yang digunakan

Screen berikut sudah tercantum dalam inventory resmi Customer:

| No. | Screen resmi | Route |
|---:|---|---|
| 12 | Pelanggan: Detail Pesanan & Transaksi — OJEK ONLINE | `/activity/:orderId` |
| 24 | Pelanggan: Daftar & Ketentuan Promo — OJEK ONLINE | `/promos` |
| 25 | Pelanggan: Pembayaran QRIS — OJEK ONLINE | `/payment/qris/:orderId` |
| 26 | Pelanggan: Pilih & Otorisasi E-Wallet — OJEK ONLINE | `/payment/e-wallet/:orderId` |
| 27 | Pelanggan: Status Pembayaran — OJEK ONLINE | `/payment/status/:orderId` |

Nomor 12 tetap bagian dari inventory 27; nomor 25–27 adalah screen pembayaran yang juga sudah berada di inventory tersebut. Tidak ada route produksi Phase 3F baru.

## 3. Model, repository, dan state

- Pembayaran menggunakan `PaymentService` untuk Ojek, Mobil, Makanan, dan Kirim Barang; `PaymentMethod` untuk Tunai, QRIS Demo, dan E-Wallet eksternal Demo; serta `PaymentStatus` (`pending`, `processing`, `paid`, `failed`, `expired`, `cancelled`).
- `PaymentAttempt` menyimpan ID percobaan, order ID, metode, status, waktu mulai, dan waktu kedaluwarsa. `DemoPaymentOrder` memisahkan kelayakan pembayaran dari status layanan.
- `PaymentController` menolak percobaan baru saat masih berjalan atau sudah berhasil. Simulasi hasil memerlukan aksi eksplisit. Percobaan ulang setelah gagal/kedaluwarsa/dibatalkan memperoleh ID baru. Timeout digital adalah lima menit.
- `LocalDemoPaymentRepository` menghasilkan waktu, ID percobaan, dan timeout secara lokal. Controller menyimpan state dalam memori aplikasi; transaksi dan percobaan tidak dijamin bertahan setelah aplikasi ditutup.
- Promo menggunakan `DemoPromo`, `PromoQuote`, dan `PromoValidationResult`, dengan `LocalDemoPromoRepository` serta `PromoController`. Validasi lokal memeriksa kode, periode, cakupan layanan, minimum contoh bila tersedia, dan subtotal positif; kalkulasi diskon dibatasi maksimum contoh dan subtotal. Satu promo hanya dapat diterapkan sekali per order dalam state controller.
- Angka dan aturan promo yang tertanam adalah data DEMO untuk pengujian alur, bukan ketentuan bisnis resmi atau harga otoritatif.

## 4. Alur dan batas simulasi

- Pembayaran baru dapat dimulai untuk order yang ditandai selesai dan memiliki jumlah positif. Status order tidak diubah menjadi selesai oleh status pembayaran; pembayaran pun tidak otomatis lunas ketika order dibuat.
- Pembayaran Tunai dimulai dengan status `pending`. QRIS dan E-Wallet generik dimulai dengan status `processing`, menyediakan aksi simulasi berhasil/gagal, dan dapat kedaluwarsa setelah lima menit. Kegagalan tidak menghapus order.
- QR berupa gambar lokal bertanda DEMO dan dinyatakan tidak valid untuk pembayaran. E-Wallet tidak membuka aplikasi/provider. Tidak ada bank, uang, payment gateway, API provider, atau transfer sungguhan.
- Promo Customer ditampilkan dan divalidasi secara lokal untuk empat layanan. Tidak ada Admin CRUD atau redemption backend pada Phase 3F.
- OJEK Wallet, saldo, top-up, penarikan, ledger internal, dan refund ke wallet tidak diimplementasikan; semuanya tetap di luar Phase 3F dan dialokasikan ke Phase 8.

## 5. NEEDS CLARIFICATION dan batas bisnis

- Tarif Kirim serta biaya Makanan/Kirim belum ditetapkan. Jumlah pembayaran untuk layanan dengan tarif belum tersedia tidak boleh dianggap harga bisnis resmi.
- Aturan bisnis promo resmi masih terbuka, termasuk eligibility, minimum transaksi, kuota, limit penggunaan, stacking, masa berlaku operasional, reservasi, kalkulasi resmi, redemption, dan reversal.
- Provider dan protokol QRIS/E-Wallet, kontrak gateway/webhook, jumlah maksimum retry, idempotensi rinci, serta perilaku callback terlambat belum diputuskan. Tidak ada integrasi pembayaran atau provider sungguhan dalam build ini.
- Detail operasional pembayaran Tunai, termasuk aktor/bukti konfirmasi dan saat status dicatat lunas, tetap mengikuti keputusan D-18. Kebijakan refund, void, dan sengketa setelah pembayaran terverifikasi memerlukan owner approval.
- Fase aktivasi operasional Makanan, Kirim, dan Promo tetap TBD. Simulasi lokal tidak menyatakan layanan siap beroperasi.

## 6. Test dan validasi aktual

Hasil validasi yang diberikan untuk Customer App:

| Pemeriksaan | Hasil |
|---|---|
| `flutter analyze` | Lulus |
| `flutter test` | Lulus, 75/75 test |
| `flutter build apk --debug` | Berhasil; `build/app/outputs/flutter-apk/app-debug.apk` |
| `flutter build web` | Berhasil; output `build/web` |

Catatan warning:

- Test responsive Phase 3C pernah menampilkan warning saat mencoba tap teks “Daftar 27 Layar” yang tidak menerima hit test. Suite tetap berakhir sukses; ini bukan kegagalan test dan dicatat untuk ditinjau pada Phase 3I.
- Build APK menampilkan warning Java/Gradle tentang restricted method `java.lang.System::load`; build tetap berhasil.
- Build Web melaporkan Wasm dry run berhasil dan menyarankan opsi `--wasm`. Aset CupertinoIcons dan MaterialIcons mengalami tree-shaking; build tetap berhasil.
- Tidak ada pemeriksaan visual/manual tersendiri yang membuktikan responsivitas atau kelulusan visual. Kelulusan analyze, test, dan build tidak diklaim sebagai validasi visual manual.

## 7. Inventory, scope, dan status akhir

- Inventory resmi Customer tetap **27 screen** menurut Feature-to-Screen Matrix. Implementasi pembayaran memakai screen 24–27 yang sudah ada, serta detail transaksi yang sudah tercatat; tidak ada penambahan screen produksi.
- Layanan eksternal pembayaran/provider tidak terhubung. Semua payment dan promo dalam Phase 3F hanya simulasi DEMO lokal.
- Phase 3G dan Phase 8 tidak diimplementasikan dalam pekerjaan Phase 3F ini. OJEK Wallet tetap dialokasikan ke Phase 8.
- Status akhir: **Phase 3F — implementasi tersedia dan validasi teknis utama lulus.** Aturan bisnis dan integrasi produksi yang masih terbuka tetap menjadi NEEDS CLARIFICATION dan tidak dianggap disetujui oleh simulasi ini.
