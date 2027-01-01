# Kebijakan keputusan simulasi lokal

Status: **dinonaktifkan dan digantikan**. Atas permintaan pemilik proyek, runtime simulasi backend, login fixture, endpoint simulasi, serta penyimpanan snapshot telah dihapus. Jangan gunakan instruksi runtime di bawah ini untuk menjalankan server. Seed database operasional tetap tersedia untuk pengujian database.

Status: disetujui pemilik proyek pada 20 Desember 2026.

Dokumen ini menetapkan aturan keputusan umum untuk implementasi coursework lokal. Ia melengkapi `ACADEMIC_SIMULATION_DECISIONS.md` dan `BUSINESS_RULES_COURSEWORK.md`; ketentuan khusus di dua dokumen tersebut tetap menjadi sumber perilaku fitur.

## Mandat implementasi

- Gunakan baseline akademik yang telah disetujui sebagai keputusan produk baku untuk simulasi lokal empat layanan.
- Untuk rincian teknis yang belum ditetapkan, pilih implementasi lokal paling sederhana yang menjaga perilaku baseline, hak akses, dan integritas data. Catat keputusan yang berdampak lintas fitur di dokumentasi ini.
- Gunakan data fiktif dan adapter simulasi untuk OTP, pembayaran, peta/rute, lokasi, notifikasi, Merchant, serta Driver. Tampilkan status simulasi dengan jelas.
- Implementasi boleh memakai backend bersama dan database lokal yang diperlukan. Perubahan database harus berupa migrasi yang dapat diulang, mempertahankan data, dan hanya mengaktifkan tabel yang diperlukan simulasi.
- Aktifkan fitur lokal setelah alur terkait tersambung dan dapat diverifikasi. Kegagalan integrasi lokal harus menghasilkan pesan yang dapat ditindaklanjuti; jangan mengklaim keberhasilan yang belum terjadi.
- Provider produksi, uang nyata, komunikasi eksternal, data orang nyata, operasi publik, dan peluncuran pilot tidak termasuk dalam mandat ini.

## Keputusan teknis baku

| Area | Keputusan |
|---|---|
| Mode | Simulasi lokal dengan penanda yang terlihat; tidak ada fallback diam-diam ke perilaku produksi. |
| Integrasi eksternal | Mock lokal sebagai default. Sandbox hanya boleh dipakai bila konfigurasi eksplisit menyatakan sandbox/test. |
| Peta dan rute | Gunakan OSRM lokal bila tersedia; selain itu gunakan fallback garis lurus x 1,25 sebagaimana baseline dan labeli sebagai estimasi simulasi. |
| Identitas | OTP lokal melalui provider mock; kode hanya terlihat pada development lokal. Tidak mengirim SMS, WhatsApp, atau email. |
| Pembayaran | Mock provider mendukung hasil berhasil, pending, gagal, timeout, dan refund simulasi. Tidak membuat transaksi uang nyata. Tunai mengikuti keputusan baseline. |
| Data awal | Fixture fiktif yang konsisten dan dapat di-reset; jangan menghapus data non-fixture saat reset. |
| Keamanan | Default-deny untuk permission. Manager baca-saja dan hanya menerima agregat. Dokumen serta bukti tetap privat dan dibatasi per peran. |
| Waktu | Zona waktu tampilan Asia/Jakarta; timestamp tersimpan konsisten dalam UTC. |
| Rating | Pelanggan dan Driver masing-masing dapat memberi rating 1–5 untuk pihak lain pada pesanan selesai, satu rating per arah, dan dapat memperbarui rating selama 24 jam sejak selesai. Simpan rating dari pengguna pada tabel `order_ratings` untuk runtime database dan pada state runtime untuk mode lokal. Jangan isi rating awal atau rating buatan. |
| SPK pengguna | Admin memakai SAW terpisah untuk Driver dan Pelanggan. Bobot Driver: rating 25%, pesanan selesai 20%, tingkat penyelesaian 20%, ketepatan jemput 20%, pembatalan 15%. Bobot Pelanggan: rating 15%, pesanan selesai 20%, nilai transaksi lunas 25%, frekuensi 25%, pembatalan 15%. Kriteria benefit dinormalisasi dengan nilai dibagi maksimum; cost memakai minimum dibagi nilai. Ketepatan jemput dihitung tiba paling lambat 15 menit setelah status diterima/ditugaskan. Nilai rating yang belum tersedia tidak boleh diimputasi; sistem menahan peringkat sampai data rating kedua arah tersedia. Hasil hanya untuk evaluasi Admin. |

## Keputusan turunan untuk Makanan dan Kirim

- `ALLOW_LOCAL_SERVICE_RUNTIME=true` pada runtime nonproduksi mengizinkan alur backend simulasi. Flag ini tidak membuka operasi saat `NODE_ENV=production`.
- Runtime tanpa database memakai state dalam memori proses yang sama untuk Pelanggan dan Driver. Login simulasi memakai fixture lokal; sesi dan pesanan direset ketika proses backend berhenti. Tidak ada data yang ditulis ke database.
- Checkout backend Makanan/Kirim pada mode simulasi memakai pembayaran Tunai pascalayanan. Checkout pilot produksi tetap memerlukan gate pilot, provider, dan konfigurasi yang berlaku.
- Provider Midtrans hanya menawarkan QRIS. Runtime lokal coursework menyediakan adapter mock untuk QRIS dan E-Wallet beserta hasil uji; koneksi E-Wallet eksternal tetap tertutup sampai transaksi uji provider dikonfirmasi.
- Percobaan pembayaran digital lokal berlaku 5 menit dengan maksimal 3 percobaan total per pesanan. Pelanggan dapat memilih hasil adapter mock (lunas, gagal, tetap menunggu, kedaluwarsa, atau refund setelah lunas); fallback Tunai tersedia setelah percobaan gagal, kedaluwarsa, atau dibatalkan. Status layanan dan pembayaran disimpan terpisah.
- Merchant simulasi lokal menerima pesanan Makanan dan langsung mencatat urutan `CREATED`, `MERCHANT_ACCEPTED`, `PREPARING`, lalu `READY_FOR_PICKUP` dalam satu transaksi. Tidak ada Merchant sungguhan yang dihubungi.
- Jika OSRM lokal tidak tersedia pada mode tersebut, estimasi memakai jarak garis lurus dikali 1,25 dan respons API menyebut sumber rute simulasi.
- Kirim simulasi mencatat nama penerima pesanan dan waktu serah-terima. Referensi bukti diberi label placeholder tanpa foto; UI atau laporan tidak boleh menyebut placeholder itu sebagai foto bukti nyata.

## Aturan pencatatan keputusan turunan

Keputusan turunan boleh dibuat tanpa menunggu pemilik bila memenuhi mandat di atas. Catat perubahan yang menyentuh kontrak API, skema data, hak akses, status order/pembayaran, atau pengalaman lintas aplikasi di bagian berikut sebelum fitur dinyatakan selesai. Jika implementasi membutuhkan provider nyata, data nyata, atau kebijakan operasi publik, fitur tetap di luar mode lokal sampai ada persetujuan dan kesiapan tersendiri.

## Aktivasi QRIS/E-Wallet mock lokal (23 Desember 2026)

- Flag `ALLOW_LOCAL_PAYMENT_MOCK=true` (hanya untuk `NODE_ENV` nonproduksi; default `false`) membuka adapter mock QRIS dan E-Wallet berbasis tabel `payments` dan `payment_attempts`. `MIDTRANS_MAX_ATTEMPTS=3` tetap menjadi batas total percobaan digital per pesanan dan masa berlaku tiap percobaan 5 menit.
- Kontrak API baru: `POST /api/v1/orders`, `POST /api/v1/orders/food`, dan `POST /api/v1/orders/deliveries` menerima `paymentMethod` `QRIS`, `EWALLET`, `MIDTRANS` (saat Midtrans sandbox siap), atau `CASH` dengan gate yang sama; default Makanan/Kirim tetap `QRIS` saat mock aktif dan `MIDTRANS` saat tidak. `POST /api/v1/orders/:id/payment/local` memulai percobaan mock dengan body `{ method }`; `POST /api/v1/orders/:id/payment/local/result` mencatat `{ status }` (`PAID`, `PENDING`, `FAILED`, `EXPIRED`, `CANCELLED`, `REFUNDED`). `GET /api/v1/orders/:id/payment` mengembalikan `isLocalMock`, `attemptCount`, `maxAttempts`, `expiresAt`, `latestAttemptStatus`, `canStartPayment`, dan `canFallbackToCash`. `POST /api/v1/orders/:id/payment/cash-fallback` kini berlaku untuk kegagalan Midtrans maupun mock lokal.
- TD-34 tetap menahan metode digital tanpa flag eksplisit; test kontrak memastikan default `false` mengembalikan 422 `PAYMENT_METHOD_NOT_SUPPORTED`. Kredensial Midtrans sandbox di `.env` tetap sandbox untuk jalur checkout Ojek/Mobil (`ALLOW_RIDE_CHECKOUT=true`, `MIDTRANS`) maupun Makanan/Kirim, bukan aktivasi produksi.
- Status layanan (`orders.status`) dan status pembayaran (`orders.payment_status`, `payments.status`) tetap terpisah. Pembayaran digital baru dimulai setelah layanan `COMPLETED`/`DELIVERED`; `PAID` mencatat promo dan pendapatan Driver, `REFUNDED` membalik capture promo; fallback Tunai tersedia setelah `FAILED`, `EXPIRED`, atau `CANCELLED`.
- Aplikasi Pelanggan memakai `PaymentMethodSelector` yang sama pada konfirmasi Ojek, Mobil, Makanan, dan Kirim: QRIS Midtrans sandbox, QRIS simulasi mock lokal, E-Wallet simulasi, atau Tunai. Semua layanan lalu memakai `BackendPaymentCard` yang sama. Di kartu tersebut `isLocalMock: true` berarti adapter mock lokal aktif, bukan QRIS tidak tersedia; tombol mulai pembayaran, pilihan hasil (`PAID`, `FAILED`, `EXPIRED`, `CANCELLED`, `REFUNDED`), dan fallback Tunai dirender sesuai flag server.

## Catatan penerapan

Persetujuan payung tidak berarti semua fitur sudah aktif. Gate implementasi, koneksi backend/database, migrasi, alur UI, dan verifikasi tiap fitur tetap harus diselesaikan. Dokumen kebijakan ini tidak mengubah kredensial, environment lokal, database runtime, atau status layanan eksternal.

## Persetujuan gate simulasi lokal

Pada 20 Desember 2026, pemilik proyek menyetujui gate berikut untuk implementasi dan demonstrasi coursework lokal dengan data fiktif:

| Gate | Cakupan yang disetujui |
|---|---|
| TD-10 | Endpoint ekspor laporan agregat Manajer, tanpa ekspor identitas, data penerima, dokumen, atau rincian transaksi individu. Manajer tetap baca-saja. |
| TD-11 | Pengaturan tarif simulasi oleh Admin berizin sesuai `TARIFF_PROPOSAL.md`, dengan validasi dan audit. Tidak mengubah tarif produksi atau biaya dunia nyata. |
| TD-12 | Matching lokal memakai kandidat Driver fiktif yang terverifikasi, online, dengan kendaraan cocok; radius 10 km, penawaran 30 detik, dan batas pencarian 10 menit. |
| TD-13 | Transisi dan pembatalan lokal mengikuti state machine serta batas pembatalan pada `ACADEMIC_SIMULATION_DECISIONS.md` dan `BUSINESS_RULES_COURSEWORK.md`. |
| TD-21 | Rating dua arah hanya dapat diberikan oleh Pelanggan atau Driver yang menjadi peserta pada pesanan selesai, bernilai 1–5, satu rating per arah pada tiap pesanan, dan dapat diubah selama 24 jam sejak pesanan selesai. Rating tersimpan di database pada runtime database dan di state runtime pada mode lokal. Tidak ada ulasan teks, rating awal, atau pemblokiran akun otomatis. |
| TD-23 (analitik agregat lokal) | Laporan Driver menampilkan rata-rata dan jumlah rating terkini per Driver dari rating yang diperbarui dalam rentang terpilih. Laporan Operasional menampilkan jumlah, status selesai, batal, tanpa Driver, gagal, dan tingkat penyelesaian untuk Makanan/Kirim berdasarkan pesanan yang dibuat dalam rentang terpilih. Analitik Pelanggan membedakan pesanan pertama tercatat, pelanggan kembali, frekuensi pesanan, dan retensi terhadap rentang sebelumnya yang sama panjang. Laporan hanya agregat, tanpa identitas Pelanggan atau detail pesanan, dan baca-saja. |
| TD-27 | Alur dokumen Driver memakai fixture fiktif atau placeholder bertanda simulasi di penyimpanan privat. Tidak menerima KTP/SIM/STNK nyata. Akses mengikuti peran pada baseline. |
| TD-29 | Akses Admin lokal memakai permission per aksi dan audit log sesuai baseline; Manager tetap hanya membaca agregat operasional. Pada runtime lokal, Manager boleh menandai notifikasi milik akunnya sendiri sebagai dibaca; aksi ini hanya mengubah metadata notifikasi, bukan data operasional. Tidak membuka akses produksi atau menghapus pemeriksaan autentikasi. |
| TD-36 | Pemilihan kendaraan simulasi mengikuti jenis layanan dan fixture Driver. Tidak mendaftarkan kendaraan nyata. |
| TD-37 | Lokasi Driver direplay dari fixture selama pesanan aktif, berhenti saat selesai/batal, dan tidak memakai GPS perangkat atau layanan lokasi luar. |

Persetujuan ini tidak mengaktifkan database, migrasi, atau environment runtime dengan sendirinya. Gate autentikasi/database dan gate `CR001-TBD-*` tetap mengikuti keputusan masing-masing; persetujuan TD di atas bukan persetujuan menyeluruh atas gate CR001. E-Wallet, layanan darurat eksternal, SMS/telepon, dan provider produksi tetap tertutup.

## Persistence runtime coursework lokal

Pada 21 Desember 2026, pemilik proyek meminta persistence untuk state runtime coursework. Implementasi memakai satu baris snapshot JSONB pada `local_simulation_state`, hanya untuk state fiktif lokal dan hanya saat `LOCAL_SIMULATION_DB_PERSISTENCE=true`. Sesi autentikasi dan estimasi sementara tidak disimpan. Migration khusus tidak mengaktifkan modul database produk lainnya; target remote tetap memerlukan pemeriksaan dan kredensial yang aman sebelum migration atau integration check dijalankan.
