# PRD SISTEM TRANSPORTASI ONLINE

> **Addendum Final Requirement Lock dan Design Freeze Final (9 Desember 2026):** keputusan baseline yang berlaku dicatat pada [Design Freeze Final](DESIGN_FREEZE_FINAL.md) dan [Master Feature List Final](MASTER_FEATURE_LIST_FINAL.md). Pemetaan layar resmi ada pada [Feature-to-Screen Matrix Final](FEATURE_TO_SCREEN_MATRIX_FINAL.md). Addendum ini menetapkan cakupan produk yang disetujui dan menggantikan pernyataan cakupan lama yang bertentangan. Ia tidak mengubah TD, API, database, atau keputusan teknis. Refund, void, dan sengketa setelah pembayaran digital terverifikasi tetap `NEEDS OWNER APPROVAL`.

> **Keputusan pembayaran tambahan (18 Desember 2026):** batas pembayaran digital ditetapkan maksimal 3 percobaan total, termasuk percobaan pertama (berarti paling banyak 2 retry). Nilai runtime diatur melalui `MIDTRANS_MAX_ATTEMPTS=3`; satu attempt berlaku 5 menit. Keputusan ini memperbarui catatan jumlah retry yang sebelumnya TBD.

**Status:** Draft untuk validasi produk (revisi pra-persetujuan)  
**Versi:** 1.2.1  
**Tanggal:** 7 Desember 2026  
**Pemilik:** Tim Produk  
**Platform:** Android dan Web  
**Backend:** Node.js, Express, dan MySQL

**Sumber acuan:**
1. `documentation/Laporan Project.docx` â€” sumber kebutuhan sistem, proses bisnis, aktor, dan rancangan basis data.
2. `documentation/DESIGN_PELANGGAN.md` versi 3.5.1 â€” sumber desain dan pengalaman pengguna Aplikasi Pelanggan.

> Dokumen ini merupakan spesifikasi produk tingkat sistem. Detail visual, token desain, ukuran komponen, dan aturan implementasi antarmuka mengikuti dokumen desain masing-masing aplikasi. Dokumen `DESIGN_DRIVER.md` v0.3, `DESIGN_ADMIN.md` v0.2, dan `DESIGN_MANAGER.md` v0.2 tersedia di `documentation/` sebagai draft untuk ditinjau; belum disetujui atau final.

---

## 1. Ringkasan Produk

Sistem Transportasi Online menghubungkan Pelanggan dengan penyedia layanan melalui empat layanan resmi: Ojek, Mobil, Makanan, dan Kirim (pengiriman barang). Ketersediaan operasional tiap layanan mengikuti konfigurasi dan fase rilis yang belum ditetapkan.

Sistem terdiri dari empat aplikasi yang memiliki fungsi dan batas kewenangan berbeda:

1. **Aplikasi Pelanggan (Flutter Android)**  
   Digunakan untuk melakukan pemesanan, menentukan titik jemput dan tujuan, memilih layanan, memantau perjalanan, melakukan pembayaran, dan melihat riwayat.

2. **Aplikasi Driver (Flutter Android)**  
   Digunakan untuk mengatur status ketersediaan, menerima atau menolak pesanan, menjalankan perjalanan, memperbarui status pesanan, dan melihat pendapatan.

3. **Website Admin (React Web)**  
   Digunakan untuk mengelola operasional sistem, memverifikasi Driver, memantau pesanan dan transaksi, menangani keluhan, serta mengelola data dan konfigurasi sesuai kewenangan.

4. **Website Manajer (React Web)**  
   Digunakan untuk melihat laporan, menganalisis transaksi dan kinerja layanan, serta mendukung pengambilan keputusan manajerial.

Keempat aplikasi menggunakan backend dan basis data yang terintegrasi. Masing-masing aplikasi memiliki navigasi, fungsi, dan hak akses sesuai perannya.

**Cakupan produk CR-001:** empat layanan resmi adalah Ojek, Mobil, Makanan, dan Kirim. Fase rilis tiap layanan belum ditetapkan. Alur Ojek/Mobil dan keputusan Tunai yang sudah ada tetap berlaku; operasi layanan baru, merchant/menu, Promo, dan ketentuan yang belum diputuskan tetap TBD.

Implementasi dapat dilakukan secara bertahap, tetapi keempat aplikasi tetap termasuk dalam cakupan produk MVP.

## 2. Masalah yang Ingin Diselesaikan

### 2.1 Pelanggan

- Pelanggan membutuhkan cara yang mudah untuk memesan transportasi.
- Pelanggan membutuhkan informasi biaya sebelum melakukan pemesanan.
- Pelanggan perlu mengetahui status pesanan dan posisi Driver.
- Pelanggan membutuhkan informasi identitas Driver dan kendaraan.
- Pelanggan membutuhkan informasi pembayaran dan riwayat perjalanan.
- Pelanggan membutuhkan akses Bantuan ketika mengalami kendala.

### 2.2 Driver

- Driver membutuhkan sistem untuk menerima dan menjalankan pesanan.
- Driver membutuhkan informasi titik jemput dan tujuan.
- Driver membutuhkan informasi perjalanan dan perubahan status pesanan.
- Driver membutuhkan pencatatan pendapatan dan riwayat pekerjaan.
- Driver membutuhkan proses pendaftaran dan verifikasi dokumen.

### 2.3 Operasional

- Admin membutuhkan sistem untuk mengelola data Pelanggan dan Driver.
- Admin membutuhkan pemantauan pesanan dan transaksi.
- Admin membutuhkan fasilitas verifikasi Driver.
- Admin membutuhkan fasilitas pengelolaan tarif, layanan, dan keluhan sesuai kewenangan.

### 2.4 Manajemen

- Manajer membutuhkan laporan transaksi dan pendapatan.
- Manajer membutuhkan informasi kinerja Driver dan layanan.
- Manajer membutuhkan data untuk mengevaluasi perkembangan operasional.
- Manajer membutuhkan informasi yang dapat digunakan sebagai dasar keputusan bisnis.

## 3. Tujuan dan Indikator Keberhasilan

### 3.1 Tujuan MVP

- Menyediakan alur Ojek dan Mobil end-to-end yang sudah ditetapkan serta alur Makanan/Kirim sesuai requirement CR-001 apabila aturan operasional layanan terkait disahkan.
- Menyediakan aplikasi terpisah untuk Pelanggan dan Driver.
- Menyediakan website operasional untuk Admin.
- Menyediakan website analisis dan pelaporan untuk Manajer.
- Menyediakan sistem autentikasi dan verifikasi pengguna.
- Menyediakan pencarian Driver dan pembaruan status perjalanan.
- Menyediakan pembayaran Tunai pada tahap awal.
- Menyediakan pencatatan pesanan, transaksi, dan pendapatan.
- Menyediakan laporan berdasarkan data yang tersimpan di sistem.
- Memisahkan hak akses berdasarkan peran pengguna.

### 3.2 Indikator Keberhasilan

Indikator berikut digunakan untuk mengukur keberhasilan produk setelah sistem memiliki data operasional:

| Indikator | Tujuan Pengukuran |
|---|---|
| Tingkat keberhasilan pemesanan | Mengukur persentase pesanan yang berhasil diselesaikan |
| Waktu pencarian Driver | Mengukur waktu dari pesanan dibuat sampai Driver ditemukan |
| Tingkat pesanan tanpa Driver | Mengukur jumlah pesanan yang tidak mendapatkan Driver |
| Tingkat pembatalan | Mengukur pembatalan oleh Pelanggan dan Driver |
| Tingkat keberhasilan pembayaran | Mengukur kesesuaian status pembayaran dengan penyelesaian perjalanan |
| Pendapatan Driver | Memantau pendapatan dari perjalanan |
| Komisi perusahaan | Memantau pendapatan perusahaan dari transaksi |
| Waktu penyelesaian keluhan | Mengukur efektivitas penanganan keluhan |
| Ketersediaan sistem | Memantau kestabilan layanan |
| Penggunaan laporan | Mengukur pemanfaatan laporan oleh Manajer |

Target numerik indikator produk ditetapkan setelah tersedia data baseline dan disetujui oleh pemilik produk.

> **Pembatasan komisi dan pendapatan Driver:** Informasi komisi perusahaan dan pendapatan bersih Driver hanya ditampilkan sebagai data final setelah formula perhitungan, pembulatan, dan aturan pencatatan disetujui melalui **D-17**. Sebelum keputusan tersebut disahkan, dashboard tidak boleh menampilkan nilai komisi sebagai data final.

## 4. Ruang Lingkup dan Batasan MVP

### 4.1 Cakupan Produk Resmi

- Layanan resmi: Ojek, Mobil, Makanan, dan Kirim (pengiriman barang).
- Promo merupakan fitur resmi, dikelola Admin, ditampilkan kepada Pelanggan, memiliki periode serta ketentuan penggunaan, dan dapat diterapkan pada transaksi sesuai aturan Promo.
- Fase rilis tiap layanan dan Promo belum ditetapkan. Status resmi dalam ruang lingkup tidak berarti layanan siap dioperasikan atau disetujui untuk rilis.

### 4.2 Batasan dan Keputusan yang Belum Ditentukan

- Belanja, Pulsa, dan Tiket tidak termasuk keputusan CR-001.
- Metode pembayaran final adalah Tunai, QRIS, dan E-Wallet eksternal setelah layanan selesai; timeout digital lima menit, retry, dan fallback Tunai. Provider/protokol dan detail teknis tetap terbuka.
- Chat teks, berbagi lokasi, SOS dasar, Bantuan, pengaduan, alamat tersimpan/favorit dan Audit Log masuk scope final. Rating Customer/Driver tetap deferred / INACTIVE_MVP berdasarkan Q-ODR-009. Pesanan terjadwal, berbagi perjalanan publik, SOS lanjutan, dan dark mode tidak disahkan oleh lock ini.
- Pengelolaan merchant/menu, operasi merchant, tarif Makanan/Kirim, kendaraan Kirim, batas jenis barang, komisi, pembatalan/refund, aturan/kuota/batas/masa berlaku spesifik Promo, pembayaran layanan baru, integrasi pihak ketiga, dan fase rilis bertanda TBD.

## 5. Pengguna dan Hak Akses

### 5.1 Pelanggan

Pengguna yang memesan layanan transportasi.

Fungsi utama:
- Registrasi dan masuk.
- Mengatur informasi akun.
- Memilih Ojek, Mobil, Makanan, atau Kirim dan melihat Promo yang tersedia.
- Menentukan titik jemput dan tujuan.
- Melakukan pemesanan.
- Melihat informasi Driver.
- Memantau perjalanan.
- Memilih pembayaran Tunai, QRIS, atau E-Wallet eksternal setelah layanan selesai; status pembayaran ditampilkan terpisah dari status layanan.
- Melihat riwayat pesanan.
- Mengakses Bantuan.

### 5.2 Driver

Pengemudi yang menerima dan menjalankan pesanan.

Fungsi utama:
- Registrasi Driver.
- Mengunggah dokumen persyaratan.
- Melihat status verifikasi.
- Mengatur status Online dan Offline.
- Menerima atau menolak pesanan.
- Melihat informasi penjemputan dan tujuan.
- Memperbarui status perjalanan.
- Melihat riwayat pesanan.
- Melihat pendapatan.

### 5.3 Admin

Pengelola operasional sistem.

Fungsi utama:
- Mengelola data Pelanggan.
- Mengelola data Driver.
- Memverifikasi dokumen Driver.
- Memantau pesanan.
- Memantau transaksi dan pembayaran.
- Mengelola data layanan dan tarif sesuai kewenangan.
- Menangani keluhan.
- Melihat laporan operasional.
- Mengelola hak akses sesuai kewenangan yang disetujui.

### 5.4 Manajer

Pihak manajemen yang menggunakan informasi sistem untuk analisis dan pengambilan keputusan.

Fungsi utama:
- Melihat ringkasan transaksi.
- Melihat pendapatan Driver.
- Melihat komisi perusahaan.
- Melihat kinerja layanan.
- Menganalisis tren transaksi.
- Memfilter laporan berdasarkan periode.
- Melihat detail laporan.
- **Keputusan historis (superseded Phase 6F-A, 13 Desember 2026):** saat versi PRD ini ditulis, ekspor laporan Manager belum tersedia. Kebijakan aktif kini memperbolehkan unduhan CSV bersyarat; lihat `MANAGER_CSV_EXPORT_POLICY.md`.

**Batasan hak akses:** Manajer tidak otomatis memiliki kewenangan untuk memverifikasi Driver, mengubah transaksi, mengelola akun Admin, atau menjalankan tindakan operasional. Hak perubahan tarif, promo, komisi, dan insentif harus ditetapkan secara eksplisit. Informasi komisi perusahaan dan pendapatan bersih Driver hanya ditampilkan sebagai data final setelah formula perhitungan, pembulatan, dan aturan pencatatan disetujui melalui **D-17**. Sebelum keputusan tersebut disahkan, dashboard tidak boleh menampilkan nilai komisi sebagai data final.

## 6. Ruang Lingkup Fungsional per Aplikasi

### 6.1 Aplikasi Pelanggan

**Platform:** Flutter Android  
**Dokumen desain:** `documentation/DESIGN_PELANGGAN.md` versi 3.5.1

#### A. Autentikasi

- Splash screen.
- Registrasi dan masuk.
- Verifikasi kode OTP (kebutuhan MVP).
- Validasi kode salah atau kedaluwarsa.
- Pengiriman ulang kode.
- Pengelolaan sesi pengguna.
- Keluar dari akun.
- Tautan Syarat dan Ketentuan serta Kebijakan Privasi.

**Owner Decision Record TD-08/TD-09 (Revision 9): policy konseptual disetujui.** Registrasi Customer dan Driver wajib mengisi nomor HP dan email; registrasi selesai setelah salah satunya diverifikasi, sementara identitas lain tetap belum terverifikasi. Login dapat memakai nomor HP atau email yang sudah terverifikasi. Password + OTP berlaku untuk Customer, Driver, Admin, dan Manager; OTP hanya dikirim melalui identitas tujuan yang sudah terverifikasi dan tersedia. Kanal konseptual adalah SMS, WhatsApp, dan email; simulasi lokal tetap tersedia untuk pengembangan. Provider utama/cadangan bersifat konseptual per kanal, failover hanya pada kanal sama, dan sistem tidak berpindah kanal otomatis tanpa pilihan pengguna. Status pengiriman mengikuti konfirmasi provider.

OTP wajib setiap login baru, login dari perangkat/sesi baru, dan tindakan sensitif. Sesi yang masih berlaku dan belum dicabut tidak meminta OTP berulang. Tindakan sensitif yang memerlukan OTP ulang ialah perubahan password, perubahan nomor HP/email, penghapusan akun, pencabutan seluruh sesi, dan pemulihan akun.

OTP berlaku 5 menit, maksimal 5 percobaan dan sekali pakai; OTP baru membatalkan OTP sebelumnya untuk proses sama. Cooldown resend 60 detik; batas permintaan 5 per jam dan 10 per 24 jam per identitas, dengan pembatasan tambahan per akun dan sumber permintaan. OTP disimpan sebagai hash aman, tidak plaintext dan tidak dicatat dalam application log. Perubahan nomor HP/email diverifikasi ke identitas baru; identitas lama tetap aktif sampai verifikasi berhasil dan perubahan dicatat pada audit log.

Password minimum 8 karakter, mendukung huruf besar/kecil, angka, dan simbol tanpa mewajibkan semua kategori; password umum/mudah ditebak ditolak dan lima password terdahulu tidak dapat digunakan kembali. Argon2id dipilih secara konseptual. Riwayat password hanya dipakai untuk validasi keamanan dan tidak dapat dilihat pengguna atau Admin. Tidak ada rotasi berkala wajib. Perubahan/reset password memerlukan OTP, mencabut seluruh sesi aktif, dan memicu notifikasi keamanan. Sesi memiliki idle timeout 30 menit dan umur maksimum 7 hari; batas perangkat Customer 3, Driver/Admin/Manager masing-masing 1. Sistem tidak mengeluarkan perangkat lama otomatis; pengguna memilih sesi yang dicabut. Lima kegagalan password berurutan membatasi login selama 15 menit.

Penghapusan akun memerlukan password + OTP dan masa peninjauan 30 hari; pembatalan selama masa itu juga memakai password + OTP. Sesudahnya data dihapus atau dianonimkan sesuai retensi dan hukum, tanpa menghapus data transaksi yang wajib dipertahankan. Pemulihan memerlukan pemeriksaan identitas tambahan. Admin tidak dapat melihat password/OTP; tindakan sensitif memerlukan alasan dan audit. Manager tetap Read-Only dan tidak dapat mengubah akun atau mengakses OTP. Registrasi publik hanya untuk Customer dan Driver; Admin/Manager dibuat melalui provisioning resmi.

OTP ulang juga wajib untuk perubahan identitas, perubahan password, penghapusan akun, pencabutan seluruh sesi, dan pemulihan; setiap challenge sensitif tetap berlaku 5 menit, maksimal 5 percobaan dan sekali pakai. Sesudah pemulihan disetujui, semua sesi lama dicabut, pengguna membuat password baru dan melakukan verifikasi ulang; proses dicatat pada audit log. Pengguna dapat mencabut sesi perangkat lain dan memilih sesi yang dicabut saat batas perangkat tercapai. Sistem memberi notifikasi login perangkat baru dan perubahan password, menyediakan riwayat login terbatas bagi pemilik akun/pihak berwenang berisi waktu, jenis perangkat, aplikasi/browser, status, dan lokasi perkiraan bila tersedia serta diizinkan; sistem mendeteksi kegagalan berulang/pola akses tidak biasa dan dapat membatasi login sementara. Admin tidak dapat melihat password/OTP atau mengubah nomor HP/email langsung; Admin dapat menonaktifkan akun sementara atas indikasi penyalahgunaan dan mengaktifkan kembali hanya dengan izin khusus, alasan, serta verifikasi ulang bila diperlukan. Bantuan pemulihan oleh Admin hanya melalui prosedur resmi dengan akses terbatas.

**OPEN/TBD dan batas implementasi:** provider aktual, biaya/kontrak, kredensial/konfigurasi produksi, legal/privacy/consent/compliance, detail hash OTP/callback/security produksi, dan prosedur pemulihan jika seluruh kanal komunikasi hilang belum ditetapkan. Detail token, penyimpanan sesi, rate limit, password history, schema fisik, retensi (TD-19), lokasi perkiraan (TD-28), permission granular (TD-29), model role/provisioning (TD-10/26), dan provider notifikasi keamanan (TD-18) tetap terbuka. Persetujuan konseptual tidak membuka TD-08/09 atau TD-16/17 dan tidak mengaktifkan autentikasi, endpoint, OTP/provider, atau database.

#### B. Beranda dan Pemesanan

- Menampilkan lokasi pengguna.
- Meminta izin lokasi.
- Memungkinkan pemilihan titik jemput secara manual.
- Memungkinkan pencarian tujuan.
- Menampilkan peta dan marker.
- Menampilkan empat layanan resmi Ojek, Mobil, Makanan, dan Kirim; status ketersediaan berasal dari backend dan fase aktivasi tiap layanan tetap TBD.
- Menampilkan estimasi biaya.
- Menampilkan metode Tunai, QRIS, dan E-Wallet eksternal untuk pembayaran pascalayanan sesuai ketersediaan teknis.
- Menyediakan tombol pemesanan sesuai layanan yang dipilih.

#### C. Pelacakan Perjalanan

- Menampilkan status pencarian Driver.
- Menampilkan informasi Driver yang menerima pesanan.
- Menampilkan informasi kendaraan dan plat nomor.
- Menampilkan lokasi Driver.
- Menampilkan rute dan perkiraan waktu tiba jika data tersedia.
- Menampilkan status perjalanan.
- Menyediakan akses Bantuan.

#### D. Penyelesaian dan Riwayat

- Menampilkan informasi perjalanan selesai.
- Menampilkan total biaya dari backend.
- Menampilkan status pembayaran.
- Menyediakan pembatalan sesuai aturan sistem.
- Menampilkan riwayat pesanan.
- Menampilkan detail pesanan dan transaksi.

#### E. Akun

- Melihat informasi profil.
- Mengakses Bantuan.
- Keluar dari akun.

Pengelolaan detail profil masih perlu dikonfirmasi.

### 6.2 Aplikasi Driver

**Platform:** Flutter Android  
**Status dokumen desain:** DESIGN_DRIVER.md v0.3 tersedia sebagai draft di `documentation/` untuk ditinjau; belum disetujui/final.

Ruang lingkup awal diturunkan dari laporan sistem dan kebutuhan proses bisnis Driver.

#### A. Autentikasi

- Registrasi Driver.
- Masuk ke akun Driver.
- Verifikasi identitas dan kode OTP sesuai ketentuan **D-07**.
- Pengelolaan sesi sesuai **D-08**.
- Keluar dari akun.

#### B. Registrasi dan Verifikasi

- Pengisian informasi pribadi.
- Pengisian informasi kendaraan.
- Unggah dokumen persyaratan.
- Melihat status verifikasi.
- Mendapatkan informasi apabila verifikasi ditolak atau membutuhkan perbaikan.

#### C. Beranda Driver

- Menampilkan ringkasan akun Driver.
- Mengatur status Online dan Offline.
- Menampilkan informasi pendapatan secara ringkas.
- Menampilkan informasi pesanan aktif.

#### D. Penerimaan Pesanan

- Menerima pemberitahuan pesanan masuk.
- Melihat informasi pesanan.
- Melihat lokasi penjemputan.
- Melihat tujuan perjalanan.
- Menerima atau menolak pesanan.
- Menampilkan hasil penerimaan pesanan.

#### E. Pelaksanaan Perjalanan

- Menampilkan navigasi menuju lokasi penjemputan.
- Memperbarui status menuju titik jemput.
- Memperbarui status perjalanan berlangsung.
- Memperbarui status perjalanan selesai.
- Menampilkan informasi perjalanan aktif.

#### F. Pendapatan dan Riwayat

- Melihat riwayat pesanan.
- Melihat rincian pendapatan.
- Melihat potongan atau komisi apabila datanya tersedia.
- Melihat status pembayaran.

Aturan komisi, pembatalan, dan konfirmasi pembayaran harus ditetapkan dalam spesifikasi teknis dan kebijakan operasional.

### 6.3 Website Admin

**Platform:** React Web  
**Status dokumen desain:** DESIGN_ADMIN.md v0.2 tersedia sebagai draft di `documentation/` untuk ditinjau; belum disetujui/final.

#### A. Dashboard Operasional

- Ringkasan jumlah Pelanggan.
- Ringkasan jumlah Driver.
- Ringkasan pesanan.
- Ringkasan transaksi.
- Informasi pesanan yang sedang berlangsung.
- Informasi aktivitas operasional.

#### B. Manajemen Pengguna

- Melihat data Pelanggan.
- Melihat data Driver.
- Melihat detail akun.
- Mengelola status akun sesuai izin.

#### C. Verifikasi Driver

- Melihat pendaftaran Driver.
- Memeriksa dokumen.
- Menyetujui atau menolak verifikasi.
- Memberikan informasi alasan penolakan.
- Melihat status verifikasi.

#### D. Manajemen Pesanan dan Transaksi

- Melihat daftar pesanan.
- Melihat detail pesanan.
- Memantau status perjalanan.
- Melihat transaksi.
- Melihat status pembayaran.
- Melihat rincian pendapatan yang tercatat.

#### E. Pengelolaan Operasional

- Mengelola data layanan.
- Mengelola tarif sesuai kewenangan.
- Menangani keluhan.
- Mengelola konfigurasi operasional yang disetujui.
- Melihat laporan operasional.

#### F. Hak Akses

- Menyediakan autentikasi Admin.
- Membatasi menu berdasarkan izin.
- Mencatat perubahan data penting.
- Membatasi tindakan sensitif kepada pengguna yang berwenang.

### 6.4 Website Manajer

**Platform:** React Web  
**Status dokumen desain:** DESIGN_MANAGER.md v0.2 tersedia sebagai draft di `documentation/` untuk ditinjau; belum disetujui/final.

Website Manajer berorientasi pada analisis dan pelaporan, bukan pengelolaan operasional harian.

> **Pembatasan data keuangan & KPI:**
> - **Total nilai transaksi:** nilai perjalanan sebelum perhitungan komisi.
> - **Pendapatan bruto Driver:** nilai sebelum potongan, apabila definisinya disetujui.
> - **Pendapatan bersih Driver:** nilai setelah komponen potongan sesuai **D-17**.
> - **Komisi perusahaan:** nilai berdasarkan formula **D-17**.
>
> Informasi komisi perusahaan dan pendapatan bersih Driver hanya ditampilkan sebagai data final setelah formula perhitungan, pembulatan, dan aturan pencatatan disetujui melalui **D-17**. Sebelum **D-17** disetujui, dashboard boleh menampilkan data transaksi yang memang sudah tersedia, tetapi tidak boleh mengarang nilai pendapatan bersih atau komisi. Rumus dan sumber setiap KPI tetap harus ditetapkan melalui **D-14** dan **D-17**.

#### A. Dashboard Manajemen

- Ringkasan jumlah transaksi.
- Total nilai transaksi dan pendapatan bruto (jika disetujui pada **D-14**).
- Ringkasan pendapatan bersih Driver (setelah **D-17** disetujui).
- Ringkasan komisi perusahaan (setelah **D-17** disetujui).
- Ringkasan aktivitas Driver.
- Ringkasan penggunaan empat layanan resmi jika data tersedia; definisi KPI dan sumber data mengikuti keputusan yang disahkan.

#### B. Analisis Kinerja

- Tren transaksi.
- Tren pendapatan.
- Perbandingan aktivitas layanan.
- Kinerja Driver berdasarkan data yang tersedia.
- Informasi perkembangan operasional.

#### C. Laporan

- Laporan transaksi.
- Laporan pendapatan.
- Laporan komisi.
- Laporan kinerja layanan.
- Filter berdasarkan periode.
- Detail data laporan.
- **Pernyataan historis (superseded Phase 6F-A, 13 Desember 2026):** larangan ekspor menyeluruh sebelumnya mengikuti interpretasi lama dari read-only. Read-only tetap melarang mutasi; unduhan CSV bersyarat kini mengikuti `MANAGER_CSV_EXPORT_POLICY.md`.

#### D. Hak Akses

- Manajer memiliki akun dan autentikasi tersendiri.
- Manajer hanya dapat mengakses data yang diizinkan.
- Hak akses default berorientasi baca.
- Manajer read-only terhadap operasi: tidak membuat, mengubah, menghapus, menyetujui atau memutasi data/transaksi. Salinan CSV boleh diunduh secara bersyarat sesuai kebijakan Manager; unduhan tidak mengubah data operasional.

## 7. Alur Bisnis Utama

### 7.1 Registrasi dan Verifikasi

1. Pelanggan atau Driver membuka aplikasi.
2. Pengguna mengisi informasi pendaftaran.
3. Sistem mengikuti policy OTP konseptual pada **D-07**; provider/kanal operasional hanya dapat dipakai setelah keputusan teknis, legal, dan implementasi yang relevan disetujui.
4. Data pengguna disimpan.
5. Jika pengguna merupakan Driver, dokumen persyaratan dikirim untuk pemeriksaan.
6. Admin memeriksa dokumen Driver.
7. Sistem menyimpan hasil verifikasi.
8. Driver yang disetujui dapat menggunakan fungsi operasional sesuai status akunnya.

### 7.2 Pemesanan Transportasi

1. Pelanggan masuk ke Aplikasi Pelanggan.
2. Pelanggan menentukan titik jemput.
3. Pelanggan menentukan tujuan.
4. Sistem menampilkan katalog empat layanan resmi serta status availability backend. Langkah 5â€“12 berikut menjelaskan alur perjalanan Ojek/Mobil; alur Makanan, Kirim, dan Promo mengikuti FR-26â€“28 dan CR001-TBD.
5. Pelanggan memilih layanan.
6. Sistem meminta estimasi biaya kepada backend.
7. Pelanggan melihat biaya dan metode Tunai/QRIS/E-Wallet eksternal yang disetujui; pembayaran dilakukan setelah layanan selesai.
8. Pelanggan mengonfirmasi pesanan.
9. Backend membuat pesanan.
10. Sistem mencari Driver yang memenuhi kriteria.
11. Driver menerima atau menolak pesanan.
12. Jika diterima, sistem menghubungkan Pelanggan dengan Driver.
13. Pelanggan melihat informasi Driver dan perjalanan.

### 7.3 Pelaksanaan Perjalanan

1. Driver menuju titik jemput.
2. Driver memperbarui status perjalanan.
3. Pelanggan melihat pembaruan status.
4. Driver memulai perjalanan.
5. Sistem memperbarui status menjadi Dalam Perjalanan.
6. Driver menyelesaikan perjalanan.
7. Sistem mencatat penyelesaian pesanan.
8. Sistem menghitung atau menetapkan total biaya sesuai data backend.
9. Status pembayaran diperbarui.
10. Pesanan masuk ke riwayat.

### 7.4 Tidak Mendapatkan Driver

1. Sistem mengakhiri pencarian apabila tidak ada Driver yang tersedia.
2. Backend mengirim status akhir pencarian.
3. Aplikasi Pelanggan menampilkan informasi bahwa Driver belum ditemukan.
4. Pelanggan dapat mencoba mencari kembali, mengganti layanan, atau kembali ke Beranda.
5. Sistem tidak menganggap pesanan berhasil apabila Driver belum ditemukan.

### 7.5 Pembatalan Pesanan

1. Pelanggan atau Driver mengajukan pembatalan sesuai aturan.
2. Sistem memeriksa apakah pembatalan masih diperbolehkan.
3. Sistem meminta konfirmasi apabila diperlukan.
4. Backend menentukan status pembatalan dan biaya apabila berlaku.
5. Aplikasi menampilkan hasil pembatalan.
6. Sistem mencatat pembatalan untuk kebutuhan operasional dan laporan.

### 7.6 Pembayaran Tunai dan Perhitungan Komisi (Release Gate D-17 dan D-18)

Untuk semua layanan, metode yang disetujui adalah Tunai, QRIS, dan E-Wallet eksternal setelah layanan selesai. Timeout digital lima menit, retry, dan fallback Tunai adalah requirement final. Detail gateway, webhook, jumlah retry dan transaksi Makanan/Kirim tetap memerlukan rancangan dan keputusan teknis.

Detail aktor/bukti konfirmasi Tunai dan perhitungan komisi **belum ditetapkan**. Rinciannya mengikuti **D-17** dan **D-18**. Requirement metode Tunai, pembayaran pascalayanan dan pemisahan state sudah final.

1. **Penyerahan pembayaran (`D-18`):** Apakah Pelanggan membayar Tunai secara langsung kepada Driver setelah perjalanan selesai.
2. **Konfirmasi pembayaran (`D-18`):** Apakah Driver wajib mengonfirmasi pembayaran diterima di Aplikasi Driver, atau terdapat mekanisme konfirmasi lain.
3. **Pencatatan status pembayaran (`D-18`):** Apakah sistem mencatat status pembayaran sebagai lunas setelah Driver mengonfirmasi, serta bagaimana penanganan apabila konfirmasi tertunda atau terjadi sengketa.
4. **Perhitungan dan pencatatan komisi (`D-17`):** Bagaimana komisi perusahaan dan pendapatan bersih Driver dihitung, dibulatkan, dan dicatat (termasuk saat pembatalan atau sebelum/sesudah konfirmasi pembayaran Tunai).

**Ketentuan pelaksanaan dan release gate:**
- `FR-16` tetap menjadi cakupan MVP.
- Pengembangan tampilan dan struktur dasar pembayaran dapat disiapkan selama fase pengembangan.
- Mekanisme konfirmasi pembayaran dan penetapan status lunas baru boleh difinalkan setelah **D-18** disetujui.
- Perhitungan komisi dan pendapatan bersih baru boleh difinalkan setelah **D-17** disetujui.
- **Release gate:** MVP tidak dapat dinyatakan selesai apabila keputusan yang diperlukan untuk alur pembayaran (`D-17` dan `D-18`) belum disahkan.

## 8. Kebutuhan Fungsional Sistem

Kebutuhan berikut mempertahankan penomoran dari laporan utama agar dapat ditelusuri, dilengkapi pemetaan fase rilis, status MVP, referensi Acceptance Criteria (Bagian 13), dan status konfirmasi kebutuhan.

| ID | Kebutuhan Fungsional | Aplikasi/Modul | Fase | Status Rilis | Acceptance Criteria | Status Kebutuhan |
|---|---|---|---|---|---|---|
| FR-01 | Registrasi Pelanggan | Pelanggan | 1A | MVP | AC-P01 *(bagian masuk/login adalah kebutuhan turunan)* | Policy konseptual disetujui Revision 9; implementasi gated |
| FR-02 | Registrasi Driver | Driver | 1B | MVP | AC-D01 *(AC-D11 untuk masuk/login adalah kebutuhan turunan)* | Policy konseptual disetujui Revision 9; implementasi gated |
| FR-03 | Verifikasi kode OTP | Pelanggan dan Driver | 1A-1B | MVP | AC-P02 *(mencakup Pelanggan dan Driver)* | Policy kanal/limit konseptual disetujui; provider dan implementasi TBD |
| FR-04 | Unggah dokumen Driver | Driver | 1B | MVP | AC-D02 | Terkonfirmasi |
| FR-05 | Verifikasi dokumen Driver oleh Admin | Admin | 1Bâ€“1C *(Backend verifikasi dikembangkan pada 1B; fungsi pemeriksaan dan persetujuan melalui Website Admin tersedia pada 1C)* | MVP | AC-D03, AC-A03, AC-A04 | Terkonfirmasi |
| FR-06 | Pemilihan layanan transportasi | Pelanggan | 1A | MVP | AC-P04 | Terkonfirmasi |
| FR-07 | Penentuan titik jemput dan tujuan | Pelanggan | 1A | MVP | AC-P03 | Sebagian TBD (D-03, D-12) |
| FR-08 | Estimasi biaya perjalanan | Backend dan Pelanggan | 1A | MVP | AC-P05 | Sebagian TBD (D-25) |
| FR-09 | Konfirmasi dan pembuatan pesanan | Pelanggan dan Backend | 1A | MVP | AC-P06, AC-P07, AC-P12 | Sebagian TBD (D-09) |
| FR-10 | Pencarian dan pencocokan Driver | Backend | 1Aâ€“1B | MVP | AC-P08, AC-I02 | Sebagian TBD (D-13, D-23) |
| FR-11 | Notifikasi pesanan kepada Driver | Driver | 1B | MVP | AC-I07 | Sebagian TBD (D-19) |
| FR-12 | Penerimaan atau penolakan pesanan | Driver | 1B | MVP | AC-D05, AC-D06, AC-P09 | Sebagian TBD (D-23) |
| FR-13 | Pelacakan lokasi Driver | Pelanggan, Driver, Backend | 1B | MVP | AC-P15, AC-P09, AC-P10, AC-I02 | Sebagian TBD (D-03, D-20) |
| FR-14 | Pembaruan status perjalanan | Driver dan Backend | 1B | MVP | AC-D07, AC-P10, AC-I02 | Sebagian TBD (Bagian 12, D-23) |
| FR-15 | Pencatatan riwayat perjalanan | Pelanggan, Driver, Backend | 1Aâ€“1B | MVP | AC-P14, AC-D08 | Terkonfirmasi |
| FR-16 | Pembayaran Tunai setelah layanan selesai | Pelanggan, Driver, Backend | MVP | MVP | AC-P13, AC-D10, AC-A06, AC-I03 | Metode dan urutan disetujui; konfirmasi aktor/bukti tetap perlu detail TD-14. |
| FR-17 | Pembayaran QRIS dan E-Wallet eksternal setelah layanan selesai; timeout 5 menit, retry, fallback Tunai | Customer, Backend, penyedia eksternal | Requirement final; aktivasi mengikuti kesiapan teknis/operasional | Scope produk disetujui | Kontrak attempt/status/webhook baru | Provider, protokol, jumlah maksimum retry dan idempotensi TBD; refund/void/sengketa NEEDS OWNER APPROVAL |
| FR-18 | Perhitungan pendapatan Driver | Backend dan Driver | 1Bâ€“1D | MVP | AC-D09, AC-M03 | TBD (D-17) |
| FR-19 | Rating dua arah Customer dan Driver (kandidat historis; deferred / INACTIVE_MVP) | Customer, Driver | INACTIVE_MVP | Tidak aktif dan bukan acceptance requirement MVP | Q-ODR-009; perubahan memerlukan keputusan Owner baru | Tidak ada fitur/schema/calculation aktif; pertahankan hanya sebagai kebutuhan historis sampai keputusan baru |
| FR-20 | Pengajuan pengaduan Customer/Driver dan tindak lanjut Admin | Customer, Driver, Admin | Scope produk final; fase mengikuti rencana delivery | MVP sesuai lock | AC-A07 untuk tindak lanjut; acceptance intake dipetakan terpisah dari AC-P11 Bantuan | Aktor/scope disetujui; endpoint/schema/permission dan SLA teknis masih TD-16/21/22/29 |
| FR-21 | Pengelolaan empat layanan, tarif, Promo, dan komisi | Admin sesuai permission | Fase rilis layanan/Promo TBD | Scope layanan dan Promo final; operasional/aturan dan izin teknis belum final | AC-A08, AC-A09, AC-A10, AC-A12 | Tarif/komisi dan granular permission tetap TD-11/15/29; Promo rules CR001-TBD-07/08/10 |
| FR-22 | Pemantauan aktivitas mencurigakan | Backend dan Admin | Perlu ditentukan | TBD | â€” (Menunggu penetapan D-21) | TBD (D-21) |
| FR-23 | Dashboard dan laporan | Admin dan Manajer | 1Câ€“1D | MVP | AC-A05, AC-A06, AC-M01â€“AC-M08 | Sebagian TBD (D-14, D-15, D-17) |
| FR-24 | Notifikasi sistem | Seluruh aplikasi sesuai kebutuhan | 1Aâ€“1D | MVP | AC-I07, AC-I02 | TBD (D-19) |

**Catatan implementasi:**
- **FR-01 & AC-P01:** `FR-01` dari laporan mencakup registrasi Pelanggan; kebutuhan masuk/login pada `AC-P01` dicatat sebagai kebutuhan turunan aplikasi (sesuai `documentation/DESIGN_PELANGGAN.md`), bukan dianggap isi `FR-01` laporan.
- **FR-03 (OTP):** Keputusan policy konseptual TD-08/09 telah dicatat berdasarkan Revision 9. Provider, legal/privacy, konfigurasi produksi, desain teknis, dan gate implementasi tetap terbuka; rincian yang masih open tidak membatalkan policy yang sudah disetujui.
- **FR-05 (Verifikasi Driver):** Backend verifikasi dikembangkan pada Fase 1B untuk mendukung status verifikasi Driver, sedangkan fungsi pemeriksaan dan persetujuan melalui Website Admin tersedia pada Fase 1C.
- **FR-08 (Estimasi biaya):** Formula dan pembulatan harga harus berasal dari backend. Ojek/Mobil mengikuti D-25; tarif Makanan dan Kirim belum ditetapkan. Klien tidak menghitung harga otoritatif.
- **FR-10 (Pencarian Driver):** Perilaku pencarian ulang ketika Driver menolak atau tidak merespons harus ditetapkan pada **D-13 / D-23**.
- **FR-13 (Pelacakan lokasi):** Kebijakan privasi, batasan akses, dan retensi data lokasi harus ditetapkan melalui **D-20** dan selaras dengan `NFR-13`.
- **FR-17:** metode pembayaran QRIS/E-Wallet eksternal, timeout lima menit, retry dan fallback Tunai adalah requirement produk final; provider/protokol/jumlah maksimum retry masih teknis TBD. **FR-19:** teks historis mengenai rating opsional tidak berlaku pada scope saat ini; Q-ODR-009 menetapkan Rating deferred / INACTIVE_MVP dan melarang aktivasi tanpa keputusan Owner baru.
- **FR-18 (Pendapatan Driver):** Perhitungan pendapatan Driver dan komisi perusahaan wajib mengikuti formula yang disetujui pada **D-17**.
- **FR-20 (Pengaduan):** Customer dan Driver dapat mengajukan pengaduan; Admin menindaklanjuti. Scope aktor final. `AC-P11` tetap menguji akses Bantuan, bukan intake; `AC-A07` mencakup tindak lanjut Admin. Acceptance intake, field, SLA dan permission harus didokumentasikan tanpa meminta keputusan ulang soal aktor (TD-16/21/22/29).
- **FR-21 (Master data):** Promo adalah fitur resmi dan dikelola Admin; periode dan ketentuan ditampilkan kepada Pelanggan. Aturan, kuota, pembatasan, mekanisme penerapan dan permission granular masih TBD. Komisi tetap menunggu D-17 dan hak Admin tunduk pada D-16.
- **FR-22 (Pemantauan aktivitas mencurigakan):** Status rilis dan ruang lingkupnya masih **TBD (`D-21`)**. Rekomendasi yang perlu diputuskan di **D-21** (bukan keputusan final sebelum disetujui):
  - **Opsi MVP (jika disetujui di D-21):** pencatatan aktivitas penting dan pemeriksaan manual oleh Admin.
  - **Opsi Fase berikutnya (Fase 2):** deteksi aktivitas mencurigakan secara otomatis berdasarkan definisi dan aturan deteksi yang disepakati.
- **FR-23 (Dashboard & laporan):** Harus menggunakan sumber data yang jelas, tidak boleh menampilkan angka simulasi sebagai data nyata, dan wajib memiliki definisi rumus KPI, sumber data, serta periode pengukuran (`D-14`). Sebelum **D-17** disahkan, dashboard tidak boleh menampilkan nilai komisi sebagai data final.
- **FR-24 (Notifikasi):** Harus memisahkan mekanisme **notifikasi dalam aplikasi (in-app)** dari **notifikasi push/SMS**, serta menetapkan kanal per peristiwa melalui **D-19**.

## 9. Kebutuhan Nonfungsional

Kebutuhan nonfungsional berikut mempertahankan acuan dari laporan utama dan dilengkapi metode verifikasi untuk membuktikan ketercapaian target.

| ID | Kebutuhan | Acuan / Target | Metode Verifikasi |
|---|---|---|---|
| NFR-01 | Performa | Waktu respons maksimal 3 detik dalam kondisi normal | Pengujian performa API dan pengukuran latensi end-to-end pada skenario utama |
| NFR-02 | Skalabilitas | Mendukung 1.000 pengguna secara bersamaan *(definisi metrik TBD pada D-22: 1.000 pengguna aktif bersamaan vs 1.000 permintaan pada periode tertentu)* | Load testing sesuai profil beban dan definisi metrik yang disepakati pada D-22 |
| NFR-03 | Ketersediaan | Target uptime 99% per bulan | Monitoring ketersediaan layanan dan pencatatan downtime bulanan |
| NFR-04 | Keamanan | Menggunakan TLS, hashing kata sandi, dan JWT sesuai kebutuhan | Pengujian keamanan konfigurasi (TLS, hashing, JWT) serta pengujian otorisasi negatif/RBAC |
| NFR-05 | Kemudahan penggunaan | Antarmuka sederhana dan mudah dipahami | Pengujian usabilitas pada alur utama dengan perwakilan pengguna |
| NFR-06 | Kompatibilitas | Kebutuhan sumber: Android, iOS, dan Web. Platform MVP: Android dan Web. Platform iOS tidak termasuk MVP dan dapat dipertimbangkan pada pengembangan berikutnya. | Pengujian build dan eksekusi pada perangkat Android dan browser Web yang ditargetkan |
| NFR-07 | Keandalan | Mencegah kehilangan data pesanan dan pembayaran | Pengujian transaksi, idempotensi request, serta skenario kegagalan jaringan/timeout |
| NFR-08 | Kemudahan pemeliharaan | Sistem modular dan terdokumentasi | Review arsitektur modular, kelengkapan dokumentasi teknis/API, dan uji build ulang |
| NFR-09 | Integritas data | Menjaga konsistensi transaksi dan data | Pengujian integrasi basis data, relasi/constraint, dan skenario concurrency |
| NFR-10 | Pencadangan | Backup otomatis harian | Pengujian backup otomatis terjadwal dan uji pemulihan (restore drill) |
| NFR-11 | Lokalisasi | Bahasa Indonesia | Inspeksi antarmuka, pesan kesalahan, dan notifikasi pada keempat aplikasi |
| NFR-12 | Interoperabilitas | Mendukung integrasi peta, pembayaran, dan SMS sesuai keputusan | Pengujian integrasi kontrak API/adapter dengan sandbox atau penyedia terpilih |
| NFR-13 | Kepatuhan hukum | Mematuhi ketentuan perlindungan data pribadi yang berlaku | Review alur data pribadi, pembatasan akses PII, dan daftar periksa kepatuhan sebelum rilis |

**Catatan:** Target numerik dari laporan merupakan target awal yang perlu divalidasi melalui pengujian dan kapasitas infrastruktur. Target tersebut bukan klaim bahwa sistem telah memenuhi semuanya. Khusus **NFR-02**, definisi *1.000 pengguna* wajib diperjelas melalui **D-22** sebelum skenario load testing ditetapkan.

Ketentuan tambahan:
- Aplikasi harus menangani kondisi loading, kosong, error, dan offline.
- Pengulangan permintaan tidak boleh membuat pesanan ganda.
- Data lokasi dan identitas hanya boleh diakses pihak berwenang.
- Perubahan data sensitif harus tercatat.
- Antarmuka harus mendukung aksesibilitas sesuai platform.
- Tampilan harus tetap dapat digunakan pada ukuran layar dan skala teks yang berbeda.

## 10. Entitas Data Minimum

Laporan utama mengidentifikasi 12 tabel konseptual berikut:

1. Users.
2. Drivers.
3. Vehicles.
4. Driver Documents.
5. Services.
6. Promos.
7. Orders.
8. Driver Locations.
9. Payments.
10. Driver Earnings.
11. Ratings (historical conceptual candidate only; deferred / INACTIVE_MVP under Q-ODR-009).
12. Complaints.

Untuk memenuhi kebutuhan produk, sistem juga perlu mempertimbangkan data pendukung berikut:

- Status pesanan.
- Riwayat perubahan status.
- Detail perjalanan.
- Rincian biaya.
- Konfigurasi tarif.
- Konfigurasi Bantuan.
- Peran dan izin.
- Audit log.
- Data laporan dan metrik analitik.

Daftar tambahan tersebut merupakan kebutuhan konseptual, bukan pernyataan bahwa seluruhnya sudah menjadi tabel pada rancangan basis data laporan. Struktur tabel, relasi, field, dan indeks ditetapkan pada dokumen teknis.

> **Catatan cakupan entitas:** `Ratings` dipertahankan pada daftar historis 12 entitas konseptual dan bukan fitur aktif; Q-ODR-009 menetapkan deferred / INACTIVE_MVP serta tidak mengizinkan schema atau aktivasi. Promo adalah fitur resmi berdasarkan CR-001. Fase rilis layanan dan Promo belum ditetapkan.

## 11. Integrasi Eksternal

| Integrasi | Kebutuhan | Status |
|---|---|---|
| Layanan peta | Peta, lokasi, geocoding, rute, dan ETA | Penyedia belum diputuskan |
| Payment gateway | QRIS dan E-Wallet eksternal yang disetujui; gateway/protokol webhook | Provider dan kontrak teknis belum dipilih; UI/mockup bukan integrasi |
| SMS/OTP | Pengiriman kode verifikasi | Kanal konseptual SMS, WhatsApp, dan email disetujui pada Revision 9; simulasi lokal tersedia untuk pengembangan. Provider aktual serta primary/fallback operasional per kanal belum dipilih. Failover hanya pada kanal yang sama dan tidak ada perpindahan otomatis kanal tanpa pilihan pengguna; status pengiriman mengikuti konfirmasi provider. Integrasi produksi belum aktif. |
| Notifikasi | Informasi pesanan dan perubahan status (memisahkan notifikasi dalam aplikasi dan push/SMS) | Kanal per peristiwa dan penyedia TBD (`D-19`) |

Catatan sumber historis menyebut Google Maps Platform, Midtrans, dan SMS sebagai kandidat integrasi. Untuk OTP, SMS merupakan salah satu kanal konseptual yang disetujui pada Revision 9; penyebutan kandidat tersebut merujuk pada provider SMS dan integrasi operasional yang masih OPEN/TBD, bukan pada keputusan kanal OTP saat ini. Penggunaan provider/integrasi final tetap memerlukan keputusan teknis dan bisnis.

Metode Tunai, QRIS dan E-Wallet eksternal disetujui setelah layanan selesai. Timeout digital lima menit, retry dan fallback Tunai adalah requirement final. Dokumen UI/mockup tidak membuktikan integrasi; API digital tetap GATED/PROPOSED sampai kontrak dan provider diputuskan.

## 12. Aturan Status Pesanan

Sistem harus memiliki status pesanan yang konsisten di seluruh aplikasi.

### 12.1 Daftar Status Konseptual

| Urutan | Status | Makna |
|---|---|---|
| 1 | Dibuat | Pesanan berhasil dibuat |
| 2 | Mencari Driver | Sistem sedang mencari Driver |
| 3 | Driver Ditemukan | Driver menerima pesanan |
| 4 | Menuju Penjemputan | Driver menuju titik jemput |
| 5 | Dalam Perjalanan | Perjalanan sedang berlangsung |
| 6 | Selesai | Perjalanan selesai |
| Alt-1 | Dibatalkan | Pesanan dibatalkan |
| Alt-2 | Driver Tidak Ditemukan | Pencarian berakhir tanpa Driver |

### 12.2 Alur Perpindahan Status Konseptual

**Jalur utama:**
`Dibuat` â†’ `Mencari Driver` â†’ `Driver Ditemukan` â†’ `Menuju Penjemputan` â†’ `Dalam Perjalanan` â†’ `Selesai`

**Jalur alternatif:**
`Mencari Driver` â†’ `Driver Tidak Ditemukan` atau `Dibatalkan`  
`Driver Ditemukan` / `Menuju Penjemputan` â†’ `Dibatalkan` *(dan kondisi khusus pada `Dalam Perjalanan` apabila ditetapkan)*

| Dari Status | Ke Status | Pemicu / Aktor | Kondisi & Status Aturan |
|---|---|---|---|
| (Awal) | Dibuat | Pelanggan / Backend | Pesanan dikonfirmasi Pelanggan dan divalidasi backend |
| Dibuat | Mencari Driver | Backend | Sistem memulai proses pencarian Driver |
| Mencari Driver | Driver Ditemukan | Driver (disahkan Backend) | Driver menerima tawaran pesanan; hanya satu Driver yang dapat diklaim |
| Mencari Driver | Driver Tidak Ditemukan | Backend | Pencarian berakhir tanpa Driver yang menerima (batas waktu/radius sesuai D-13) |
| Mencari Driver | Dibatalkan | Pihak berwenang (TBD D-09) | Pembatalan saat pencarian berlangsung |
| Driver Ditemukan | Menuju Penjemputan | Driver | Driver bergerak menuju titik jemput |
| Driver Ditemukan | Dibatalkan | Pihak berwenang (TBD D-09) | Pembatalan setelah Driver ditetapkan sesuai aturan D-09 |
| Menuju Penjemputan | Dalam Perjalanan | Driver | Driver menjemput Pelanggan dan memulai perjalanan |
| Menuju Penjemputan | Dibatalkan | Pihak berwenang (TBD D-09) | Pembatalan saat Driver menuju titik jemput sesuai aturan D-09 |
| Dalam Perjalanan | Selesai | Driver (disahkan Backend) | Perjalanan mencapai tujuan dan diselesaikan |
| Dalam Perjalanan | Dibatalkan | TBD (D-09 / kondisi darurat) | Memerlukan keputusan eksplisit apakah pembatalan diperbolehkan saat perjalanan berlangsung |

### 12.3 Aturan Operasional Transisi yang Harus Ditetapkan (TBD)

Sebelum kontrak API dan state machine teknis difinalkan di `documentation/TECHNICAL_PLAN.md`, pemilik produk dan operasional perlu menetapkan aturan berikut:

1. **Siapa yang boleh membatalkan pesanan?** (`D-09`: apakah Pelanggan, Driver, dan/atau Admin, serta pada kondisi apa masing-masing aktor diizinkan).
2. **Kapan pesanan dapat dibatalkan?** (`D-09`: batas status pembatalan, apakah pembatalan saat `Dalam Perjalanan` diizinkan pada kondisi darurat, dan apakah ada biaya pembatalan).
3. **Bagaimana alur kedatangan Driver di titik jemput?** (`D-23`: apakah kedatangan Driver menjadi status tersendiri atau direpresentasikan dengan event khusus seperti `DRIVER_ARRIVED`, apakah Driver wajib mengonfirmasi kedatangan, dan bagaimana Aplikasi Pelanggan menerima pemberitahuan bahwa Driver sudah tiba).
4. **Apa yang terjadi jika Driver tidak merespons?** (`D-13` / `D-23`: batas waktu tunggu respons Driver dan apakah penawaran langsung dialihkan ke Driver lain).
5. **Apakah sistem mencari Driver pengganti jika pesanan ditolak?** (`D-13` / `D-23`: perilaku pencarian ulang saat Driver menolak tawaran atau membatalkan setelah menerima).
6. **Bagaimana jika koneksi terputus ketika perjalanan berlangsung?** (`D-23`: status yang ditampilkan pada aplikasi saat offline, mekanisme sinkronisasi saat koneksi pulih, dan larangan menandai `Driver Tidak Ditemukan` akibat putus koneksi klien).

Nama status teknis, kode enum, validasi concurrency, dan detail transisi dijabarkan di `documentation/TECHNICAL_PLAN.md` setelah aturan operasional di atas disetujui.

Status pembayaran harus dipisahkan dari status perjalanan. Pesanan yang selesai tidak otomatis berarti pembayaran Tunai sudah terkonfirmasi (mengacu `D-18`).

## 13. Acceptance Criteria MVP

### 13.1 Aplikasi Pelanggan

- [ ] **AC-P01:** Pengguna dapat melakukan registrasi (`FR-01`) dan masuk *(kebutuhan masuk/login dicatat sebagai kebutuhan turunan aplikasi, bukan isi FR-01 laporan)*.
- [ ] **AC-P02:** Pelanggan dan Driver dapat memverifikasi identitas yang dituju sesuai policy konseptual D-07; tujuan OTP harus sudah terverifikasi dan provider/implementasi tetap gated.
- [ ] **AC-P03:** Pengguna dapat menentukan titik jemput dan tujuan.
- [ ] **AC-P04:** Katalog mengenali Ojek, Mobil, Makanan, dan Kirim. Status ketersediaan berasal dari backend; fase rilis tidak diasumsikan.
- [ ] **AC-P05:** Sistem menampilkan estimasi biaya dari backend.
- [ ] **AC-P06:** Pengguna dapat melakukan pemesanan.
- [ ] **AC-P07:** Pengulangan permintaan tidak membuat pesanan ganda.
- [ ] **AC-P08:** Pengguna dapat melihat status pencarian Driver.
- [ ] **AC-P09:** Pengguna dapat melihat identitas Driver dan kendaraan setelah pesanan diterima.
- [ ] **AC-P10:** Pengguna dapat melihat pembaruan status perjalanan.
- [ ] **AC-P11:** Pengguna dapat mengakses Bantuan selama pesanan aktif.
- [ ] **AC-P12:** Pengguna dapat melakukan pembatalan sesuai aturan.
- [ ] **AC-P13:** Pengguna dapat melihat total biaya dan status pembayaran.
- [ ] **AC-P14:** Pengguna dapat melihat riwayat pesanan dan detailnya.
- [ ] **AC-P15:** Pelanggan dapat melihat pembaruan lokasi Driver selama pesanan aktif, sesuai frekuensi pembaruan yang ditetapkan sistem *(diselaraskan dengan keputusan teknis dan `D-20`)*.

### 13.2 Aplikasi Driver

*(Verifikasi kode OTP Driver mengacu pada `AC-P02`.)*

- [ ] **AC-D01:** Driver dapat melakukan registrasi.
- [ ] **AC-D02:** Driver dapat mengunggah dokumen.
- [ ] **AC-D03:** Driver dapat melihat status verifikasi.
- [ ] **AC-D04:** Driver yang memenuhi syarat dapat mengatur status Online dan Offline.
- [ ] **AC-D05:** Driver dapat menerima atau menolak pesanan.
- [ ] **AC-D06:** Driver dapat melihat informasi titik jemput dan tujuan.
- [ ] **AC-D07:** Driver dapat memperbarui status perjalanan sesuai aturan.
- [ ] **AC-D08:** Driver dapat melihat riwayat pesanan.
- [ ] **AC-D09:** Driver dapat melihat pendapatan berdasarkan data backend.
- [ ] **AC-D10:** Driver dapat mengonfirmasi penerimaan pembayaran Tunai apabila mekanisme tersebut disetujui dalam **D-18** *(diselaraskan dengan keputusan bisnis dan teknis sebelum final)*.
- [ ] **AC-D11:** Driver masuk dengan password + OTP dan nomor HP/email yang sudah terverifikasi sesuai policy konseptual D-07/D-08; endpoint/runtime dan detail teknis tetap gated *(kebutuhan turunan aplikasi Driver di luar label FR-02 laporan)*.

### 13.3 Website Admin

- [ ] **AC-A01:** Admin dapat masuk sesuai hak akses.
- [ ] **AC-A02:** Admin dapat melihat data Pelanggan dan Driver yang diizinkan.
- [ ] **AC-A03:** Admin dapat memeriksa dokumen Driver.
- [ ] **AC-A04:** Admin dapat menyimpan hasil verifikasi.
- [ ] **AC-A05:** Admin dapat memantau pesanan.
- [ ] **AC-A06:** Admin dapat melihat transaksi dan status pembayaran.
- [ ] **AC-A07:** Admin dapat menangani keluhan.
- [ ] **AC-A08:** Admin hanya dapat mengubah data sesuai izin.
- [ ] **AC-A09:** Perubahan penting tercatat dalam audit log.
- [ ] **AC-A10:** Admin yang memiliki izin dapat menambah, mengubah, dan menonaktifkan layanan atau tarif.
- [ ] **AC-A11:** Admin yang memiliki izin dapat mengubah status akun Pelanggan atau Driver sesuai matriks kewenangan yang disetujui (**D-16**).

### 13.4 Website Manajer

- [ ] **AC-M01:** Manajer dapat masuk menggunakan akun tersendiri.
- [ ] **AC-M02:** Manajer dapat melihat dashboard sesuai hak akses.
- [ ] **AC-M03:** Manajer dapat melihat laporan transaksi dan pendapatan.
- [ ] **AC-M04:** Manajer dapat memfilter data berdasarkan periode.
- [ ] **AC-M05:** Manajer dapat melihat rincian laporan.
- [ ] **AC-M06:** Laporan menampilkan sumber data dan periode yang jelas.
- [ ] **AC-M07:** Manajer tidak dapat melakukan tindakan operasional tanpa izin khusus.
- [ ] **AC-M08:** Unduhan CSV hanya tersedia bila data/sumber valid, permission ekspor mengizinkan, dan gate relevan terpenuhi sesuai `MANAGER_CSV_EXPORT_POLICY.md`.

### 13.5 Integrasi Sistem

- [ ] **AC-I01:** Keempat aplikasi menggunakan sumber data backend yang konsisten.
- [ ] **AC-I02:** Perubahan status pesanan diterima oleh aplikasi yang relevan.
- [ ] **AC-I03:** Status pembayaran tidak tercampur dengan status perjalanan.
- [ ] **AC-I04:** Hak akses diperiksa di backend, bukan hanya disembunyikan pada antarmuka.
- [ ] **AC-I05:** Data sensitif tidak diberikan kepada peran yang tidak berwenang.
- [ ] **AC-I06:** Pengujian dilakukan pada kondisi normal, error, dan koneksi terputus.
- [ ] **AC-I07:** Sistem mengirimkan notifikasi kepada aplikasi dan pengguna yang relevan melalui kanal yang telah disetujui pada **D-19**, baik in-app maupun push/SMS sesuai kebutuhan setiap peristiwa.

## 14. Rencana Delivery

Rencana delivery membagi pekerjaan berdasarkan urutan implementasi, bukan mengubah cakupan produk.

### Fase 0 â€” Validasi dan Fondasi

- Memvalidasi laporan dan PRD.
- Menetapkan identitas aplikasi dan logo.
- Menetapkan jenis identitas dan kanal verifikasi.
- Menetapkan penyedia peta.
- Menetapkan aturan tarif dan pembatalan.
- Menetapkan aturan pembayaran Tunai.
- Menetapkan saluran Bantuan dan nomor darurat.
- Menetapkan kontrak API.
- Menetapkan autentikasi dan hak akses.
- Menetapkan rancangan basis data.
- Menyusun dokumen desain Driver, Admin, dan Manajer.
- Menyusun Technical Plan.

### Fase 1A â€” Fondasi Backend dan Aplikasi Pelanggan

- Backend autentikasi.
- Backend pengguna.
- Backend katalog empat layanan; tarif Ojek/Mobil mengikuti keputusan lama, tarif Makanan/Kirim tetap TBD.
- Backend pesanan.
- Aplikasi Pelanggan.
- Pemilihan lokasi dan tujuan.
- Estimasi biaya.
- Pemesanan Ojek dan Mobil sesuai kontrak yang ada. Katalog/availability Makanan dan Kirim tidak menetapkan fase aktivasi atau kesiapan transaksi.

### Fase 1B â€” Aplikasi Driver dan Integrasi Perjalanan

- Aplikasi Driver.
- Registrasi dan verifikasi Driver.
- Status Online dan Offline.
- Penerimaan pesanan.
- Pembaruan status perjalanan.
- Pelacakan lokasi.
- Penyelesaian perjalanan.

### Fase 1C â€” Website Admin

- Dashboard operasional.
- Manajemen Pelanggan dan Driver.
- Verifikasi Driver.
- Pemantauan pesanan.
- Pemantauan transaksi.
- Penanganan keluhan.
- Pengelolaan konfigurasi sesuai izin.

### Fase 1D â€” Website Manajer

- Dashboard manajemen.
- Laporan transaksi dan pendapatan.
- Analisis kinerja layanan.
- Filter periode.

### Fase 1E â€” Integrasi, Pengujian dan Penerimaan MVP
- Integrasi empat aplikasi, backend bersama, dan MySQL.
- Pengujian integrasi API/database dan alur end-to-end lintas aplikasi.
- Pengujian keamanan, hak akses, performa sesuai profil yang disetujui, serta backup/restore.
- Regression dan UAT terhadap AC PRD yang berlaku; perbaiki bug dan catat bukti penerimaan.
- Pengujian unit, API/kontrak, database, dan UI tetap berjalan pada fase modul; Fase 1E menambah validasi lintas modul.

### Fase 2 — Pengembangan Lanjutan

Lock produk ini tidak mengaktifkan fitur Fase 2. Fitur dalam scope final tetap harus mengikuti kontrak, kesiapan dan keputusan teknis/operasional yang relevan. Fitur lanjutan yang tidak disetujui dalam Final Requirement Lock tidak menjadi bagian requirement ini:

- OJEK Wallet/internal balance.
- Pesanan terjadwal.
- Berbagi perjalanan publik.
- Keselamatan lanjutan di luar SOS dasar.
- Dark mode dan pengembangan lanjutan berdasarkan evaluasi MVP.
## 15. Risiko dan Mitigasi

| Risiko | Dampak | Mitigasi |
|---|---|---|
| Penyedia peta belum dipilih | Integrasi lokasi dan rute tertunda | Lakukan evaluasi dan uji teknis sebelum implementasi penuh |
| Aturan tarif belum final | Estimasi biaya tidak konsisten | Tetapkan sumber tarif pada backend |
| Aturan pembatalan belum final | Status dan biaya pembatalan tidak jelas | Tetapkan kebijakan sebelum integrasi |
| Kontrak status pesanan belum tersedia | Pelacakan tidak konsisten | Tetapkan alur status dan transisi |
| Provider/integrasi OTP produksi belum dipilih | Autentikasi produksi tertunda; kanal konseptual sudah disetujui | Tetapkan provider per kanal, biaya/kontrak, kredensial, konfigurasi produksi, legal/privacy/consent/compliance dan detail keamanan sebelum aktivasi; implementation gate tetap BLOCKED |
| Hak akses belum terdefinisi | Risiko akses data tidak sesuai | Buat matriks peran dan izin |
| Data laporan belum tersedia | Dashboard tidak akurat | Definisikan sumber dan rumus setiap metrik |
| Koneksi tidak stabil | Status pesanan dapat tertinggal | Terapkan retry terkontrol dan penyimpanan status terakhir |
| Integrasi empat aplikasi kompleks | Jadwal implementasi bertambah | Kerjakan integrasi secara bertahap dan uji kontrak API |
| Data pribadi tidak terlindungi | Risiko kebocoran data | Terapkan kontrol akses, enkripsi, dan audit |

## 16. Keputusan yang Harus Dikonfirmasi

| ID | Keputusan | Pemilik Keputusan | Dampak |
|---|---|---|---|
| D-01 | Provider payment gateway, protokol webhook dan detail operasional; metode QRIS/E-Wallet serta pembayaran pascalayanan sudah final | Teknis, Keuangan | Integrasi pembayaran |
| D-02 | Tab navigasi Aplikasi Pelanggan | Produk | Navigasi Pelanggan |
| D-03 | Penyedia peta dan layanan terkait | Teknis, Backend, Keuangan | Lokasi, rute, ETA |
| D-04 | Fase aktivasi/urutan rilis layanan dan Promo (scope empat layanan dan Promo sudah final) | Produk | Roadmap operasional |
| D-05 | Nama aplikasi, logo, dan ikon final | Produk, Brand | Identitas produk |
| D-06 | Detail kanal, penerima, SLA dan operasi keselamatan/Bantuan; scope Bantuan dan SOS dasar sudah final | Produk, Hukum, Dukungan | Operasi dukungan |
| D-07 | Policy konseptual identitas, registrasi, kanal dan batas OTP disetujui pada Owner Decision Record Revision 9; provider aktual dan primary/fallback operasional per kanal, legal/privacy/consent/compliance, biaya/kontrak, kredensial, konfigurasi produksi, dan keamanan integrasi masih OPEN/TBD | Produk, Backend, Keamanan | Autentikasi, FR-01, FR-02, FR-03; gate TD-08 tetap BLOCKED untuk implementasi |
| D-08 | Policy konseptual password, sesi/perangkat, pemulihan dan penghapusan akun disetujui pada Owner Decision Record Revision 9; desain token/session, retensi, permission, dan detail keamanan masih OPEN/TBD | Produk, Backend, Keamanan | Autentikasi; gate TD-09 tetap BLOCKED untuk implementasi |
| D-09 | Aturan pembatalan dan biaya | Bisnis, Backend | Pesanan |
| D-10 | Nomor dukungan dan nomor darurat | Produk, Dukungan, Hukum | Bantuan |
| D-11 | Isi menu Akun dan pengelolaan profil | Produk | Pelanggan |
| D-12 | Perubahan lokasi setelah pesanan | Produk, Backend | Pemesanan |
| D-13 | Area layanan dan aturan pencarian Driver | Produk, Operasional, Backend | Pencocokan Driver |
| D-14 | KPI Manajer dan periode default | Manajemen, Produk | Website Manajer |
| D-15 | Data agregat yang boleh dibaca/diunduh Manager; mutasi operasional dilarang. CSV bersyarat mengikuti keputusan Phase 6F-A. | Manajemen, Keamanan | Hak akses dan laporan |
| D-16 | Matriks peran dan izin Admin | Operasional, Keamanan | Website Admin |
| D-17 | Aturan komisi, pembulatan, dan perhitungan pendapatan Driver (termasuk kasus pembatalan) | Bisnis, Keuangan, Backend | Pendapatan & FR-18 |
| D-18 | Alur pembayaran Tunai dan mekanisme konfirmasi penerimaan pembayaran (aktor, waktu, status lunas, sengketa) | Operasional, Keuangan, Backend | Pembayaran & FR-16 |
| D-19 | Kanal notifikasi (pemisahan in-app vs push/SMS) dan penyedia layanan per peristiwa | Produk, Backend | Notifikasi & FR-24 |
| D-20 | Kebijakan retensi, privasi lokasi, dan penghapusan data | Produk, Hukum, Keamanan | Privasi, FR-13 & NFR-13 |
| D-21 | Ruang lingkup dan status rilis FR-22 (Pemantauan aktivitas mencurigakan) pada MVP: pencatatan & pemantauan manual Admin (rekomendasi MVP jika disetujui) vs deteksi otomatis (Fase 2) | Produk, Operasional, Keamanan | Ruang lingkup FR-22 |
| D-22 | Definisi metrik NFR-02 (1.000 pengguna aktif bersamaan vs 1.000 permintaan pada periode tertentu) | Produk, Teknis, Infrastruktur | Pengujian NFR-02 |
| D-23 | Aturan alur kedatangan Driver di titik jemput (`DRIVER_ARRIVED`/konfirmasi), Driver tidak merespons, penolakan/pencarian Driver pengganti, dan putus koneksi saat perjalanan berlangsung | Produk, Operasional, Backend | Aturan Status Pesanan & FR-10 |
| D-24 | Rincian acceptance, alur intake, bukti dan tindak lanjut pengaduan Customer/Driver yang scope aktornya sudah final | Produk, Operasional, Dukungan | Pengaduan & FR-20 |
| D-25 | Formula tarif Ojek dan Mobil, komponen biaya, pembulatan, serta aturan perubahan tarif | Produk, Bisnis, Keuangan, Backend | Estimasi biaya, FR-08, FR-21 |

Keputusan yang belum disetujui harus tetap ditandai sebagai TBD dan tidak boleh diimplementasikan berdasarkan asumsi tanpa persetujuan.

## 17. Definition of Done Produk

MVP dapat dinyatakan siap untuk uji penerimaan apabila:

- Semua kebutuhan MVP telah memiliki implementasi atau keputusan pengecualian yang disetujui.
- Keputusan bisnis untuk alur pembayaran Tunai (`D-18`), perhitungan komisi/pendapatan bersih (`D-17`), dan formula tarif (`D-25`) telah disahkan sebelum MVP dinyatakan selesai.
- Keempat aplikasi telah tersedia sesuai ruang lingkup masing-masing.
- Alur utama Pelanggan dan Driver berjalan end-to-end.
- Website Admin dapat menjalankan fungsi operasional yang disetujui.
- Website Manajer dapat menampilkan laporan berdasarkan data yang tersedia.
- Kontrak API dan struktur data telah terdokumentasi.
- Hak akses diperiksa oleh backend.
- Status pesanan dan pembayaran berjalan konsisten.
- Tidak ada biaya, angka, status, atau klaim yang dibuat-buat.
- Pengujian happy path, loading, kosong, error, offline, pembatalan, dan tidak ada Driver telah dilakukan.
- Pengujian keamanan (TLS aktif, hashing kredensial, validasi JWT, pengujian akses negatif/RBAC lintas peran, dan tidak ada kebocoran data sensitif) telah lulus dengan bukti hasil pengujian terdokumentasi.
- Pengujian performa API (`NFR-01` â‰¤ 3 detik dalam kondisi normal) dan load testing (`NFR-02` sesuai metrik `D-22`) telah dijalankan serta hasil pengukurannya terdokumentasi.
- Mekanisme pencadangan otomatis harian (`NFR-10`) telah terkonfigurasi dan uji pemulihan (restore drill) untuk membuktikan integritas data (`NFR-07`, `NFR-09`) telah berhasil dijalankan dengan catatan hasil uji.
- Build aplikasi Android dan website berhasil.
- Semua kontrol interaktif memiliki fungsi yang dapat diuji.
- Temuan yang belum selesai dicatat sebagai risiko atau pekerjaan lanjutan.

---

## 18. Rujukan Penjabaran Teknis di Technical Plan

Hal-hal berikut tidak ditetapkan secara teknis di dalam PRD ini, tetapi wajib dijabarkan secara rinci pada `documentation/TECHNICAL_PLAN.md` setelah keputusan terkait disahkan:

| Referensi | Hal yang Wajib Dijabarkan di `TECHNICAL_PLAN.md` |
|---|---|
| FR-08 | Validasi tarif di backend dan struktur komponen biaya (mengacu `D-25`) |
| FR-10 | Mekanisme pencarian ulang Driver dan pencegahan dua Driver menerima pesanan yang sama (klaim atomik) |
| FR-13 | Frekuensi pembaruan GPS, izin lokasi, dan keamanan/retensi data lokasi (mengacu `D-20`) |
| FR-16 | Pemisahan status perjalanan dan status pembayaran (mengacu `D-18`) |
| FR-18 | Perhitungan pendapatan Driver dan komisi perusahaan berdasarkan `D-17` |
| FR-23 | Query, agregasi, sumber data, dan rumus KPI Manajer (mengacu `D-14` dan `D-17`) |
| NFR-01 | Persentil latensi target dan spesifikasi lingkungan pengujian performa |
| NFR-02 | Profil beban pengujian 1.000 pengguna sesuai definisi metrik `D-22` |
| NFR-04 | Implementasi autentikasi, otorisasi, dan keamanan API |
| NFR-10 | Jadwal backup otomatis harian dan prosedur pemulihan (restore drill) |

---

**Catatan status dokumen:** PRD v1.2.1 berstatus **Draft untuk validasi produk (revisi pra-persetujuan)**. Versi 1.1.4 adalah baseline sebelum CR-001. CR-001 menambah requirement dan mengubah scope produk, sehingga kenaikan minor ke 1.2.0 mengikuti pola versi semantik proyek: perubahan fitur/scope menaikkan minor, sedangkan patch tidak memuat perubahan scope. Pemilihan sebagai working acceptance baseline melalui `TD-31` bukan persetujuan resmi, tidak menutup TBD, dan bukan bukti implementasi.

## Riwayat Revisi

| Versi | Tanggal | Perubahan |
|---|---|---|
| 1.1.4 | 3 Desember 2026 | Baseline pra-CR-001; riwayat dipertahankan. |
| 1.2.0 | 6 Desember 2026 | CR-001 menambahkan empat layanan resmi, Promo dan FR-25â€¦31 beserta acceptance criteria. Minor dinaikkan dari 1.1.4 karena perubahan scope/fitur; status tetap draft dan TBD tetap terbuka. |
| 1.2.1 | 7 Desember 2026 | Memperbarui rujukan aktif DESIGN_PELANGGAN.md dari v3.4.0 ke v3.5.1. Patch dokumentasi tanpa perubahan scope atau requirement produk. |

## 15. Revisi CR-001 - Ruang Lingkup Terpadu (6 Desember 2026)

Bagian ini menetapkan perubahan pemilik proyek. Ketentuan sebelumnya yang membatasi produk hanya pada Ojek/Mobil atau menempatkan Makanan, Kirim, dan Promo sebagai larangan/Fase 2 telah disupersesi untuk ruang lingkup produk. Fase rilis layanan masih TBD. ID FR-01 sampai FR-24 dan AC lama dipertahankan; kebutuhan baru memakai nomor lanjutan.

### 15.1 Requirement tambahan

| ID | Requirement | Aktor | Aturan/status | Acceptance |
|---|---|---|---|---|
| FR-25 | Katalog empat layanan dan status ketersediaan | Pelanggan, Backend, Admin | Kode OJEK, MOBIL, FOOD, DELIVERY; fase rilis TBD | AC-P16 |
| FR-26 | Katalog merchant/menu dan pemesanan Makanan | Pelanggan, Backend, Driver; aktor merchant TBD | Operasi merchant TBD; harga dari backend | AC-P17, AC-D12 |
| FR-27 | Pemesanan, matching, pelacakan, penyelesaian Kirim | Pelanggan, Backend, Driver | Kendaraan, batas barang, tarif, status khusus, operasi TBD | AC-P18, AC-D13 |
| FR-28 | Pengelolaan, penayangan, validasi dan pencatatan Promo | Admin, Pelanggan, Backend | Periode/ketentuan wajib; aturan, kuota, batas dan fase TBD; audit wajib | AC-A12, AC-P19, AC-I08 |
| FR-29 | Laporan transaksi empat layanan | Manajer | Read-only, data faktual dan KPI terdefinisi | AC-M09 |
| FR-30 | Laporan agregat penggunaan Promo | Manajer | Hanya bila ledger tersedia; tanpa angka simulasi | AC-M10 |
| FR-31 | Pemilihan Driver dan Pelanggan terbaik menggunakan SPK SAW sebagai modul tersendiri | Admin/Manajer sesuai hak akses yang disetujui | Tetap terpisah dari katalog/operasi empat layanan; input, bobot, periode, dan hak akses mengikuti keputusan lama atau TBD bila belum ditentukan | AC-A14 |

### 15.2 Aturan bisnis tambahan

- CR001-BR-01: Nama/kode kanonis adalah Ojek/OJEK, Mobil/MOBIL, Makanan/FOOD, Kirim/DELIVERY.
- CR001-BR-02: Status resmi tidak menetapkan fase rilis, tarif, kapasitas, atau kesiapan operasional.
- CR001-BR-03: Admin mengelola Promo; Pelanggan melihat periode dan ketentuan backend; backend memutuskan kelayakan serta nilai potongan.
- CR001-BR-04: Penerapan Promo pada transaksi harus atomik dan tercatat satu kali; kuota dan batas penggunaan TBD.
- CR001-BR-05: Harga menu, tarif, total, diskon dan nilai bayar berasal dari backend; UI/laporan tidak mengarang nominal.
- CR001-BR-06: Manajer read-only; perubahan Admin yang sensitif diaudit.
- CR001-BR-07: Status perjalanan dan pembayaran tetap terpisah. Keputusan Tunai Ojek/Mobil dipertahankan; pembayaran Makanan/Kirim TBD.

### 15.3 Acceptance criteria tambahan

- AC-P16: Katalog menampilkan empat layanan resmi dan ketersediaan backend tanpa layanan lain yang belum disetujui.
- AC-P17: Katalog Makanan menampilkan merchant/menu tersedia; harga backend; data yang belum ada memakai empty state, bukan data rekaan.
- AC-P18: Form Kirim hanya meminta data yang disahkan; barang di luar kebijakan tidak diterima.
- AC-P19: Promo menampilkan periode/ketentuan; penerapan hanya jika validasi backend menyatakan memenuhi aturan.
- AC-D12/AC-D13: Driver menerima pekerjaan berdasarkan assignment dan kapabilitas terkonfigurasi; mapping kendaraan Kirim dan langkah Makanan tidak diasumsikan.
- AC-A12: Admin berizin dapat mengelola Promo dengan validasi periode/ketentuan dan audit log.
- AC-M09/AC-M10: Manajer membaca agregat per layanan dan redemption jika data tersedia, tanpa mutasi atau PII mentah.
- AC-I08: Redemption konsisten dengan pesanan/transaksi dan terlindung dari retry/race condition.
- AC-A14: SPK SAW tetap modul terpisah; hasil pemilihan Driver/Pelanggan terbaik dapat ditinjau hanya oleh role yang berizin dan tidak mengubah transaksi/assignment otomatis.

### 15.4 Register TBD CR-001

| ID | Keputusan yang belum ditetapkan |
|---|---|
| CR001-TBD-01 | Disetujui: pilot memakai merchant/menu yang dimasukkan dan diaktifkan Admin secara manual, tanpa pendaftaran mandiri. Penanggung jawab merchant, jam operasi, SLA, dan tata cara jeda toko masih TBD. |
| CR001-TBD-02 | Tarif pilot Makanan/Kirim sudah disetujui di `TARIFF_PROPOSAL.md`: harga item dari merchant, ongkir memakai tarif jarak Ojek, biaya layanan 0%. Perubahan tarif, biaya lain, dan cakupan wilayah di luar pilot masih TBD. |
| CR001-TBD-03 | Disetujui: pilot Kirim memakai motor dan tawaran hanya untuk Driver terverifikasi yang online. Bukti/kelayakan kendaraan, wilayah, radius matching, masa berlaku tawaran, dan eskalasi tanpa Driver masih TBD. |
| CR001-TBD-04 | Batas pilot Kirim sudah disetujui: berat maksimal 5 kg, dimensi maksimal 40 x 30 x 30 cm, serta daftar barang terlarang di `FOOD_DELIVERY_POLICY.md`. Disetujui: nama penerima dan foto bukti serah-terima wajib, dengan penyimpanan privat dan akses terbatas; nilai barang, tanggung jawab, retensi/penghapusan, dan sengketa masih TBD. |
| CR001-TBD-05 | Komisi/pembagian hasil empat layanan |
| CR001-TBD-06 | Disetujui: pembatalan gratis sebelum Makanan disiapkan atau paket dijemput; setelah itu melalui Bantuan tanpa refund otomatis. Kewenangan petugas, penilaian biaya/refund, SLA, dan sengketa termasuk pembayaran digital masih TBD. |
| CR001-TBD-07 | Disetujui: redemption Promo nonaktif selama pilot sampai aturan lengkap dan dukungan backend siap. Eligibility, stacking, kuota, limit, periode, reservasi, expiry, kalkulasi, dan reversal tetap TBD; Promo untuk empat layanan sudah final sebagai scope. |
| CR001-TBD-08 | Disetujui untuk pilot: QRIS dan E-Wallet eksternal setelah layanan selesai; timeout digital 5 menit. Requirement retry dan fallback Tunai tetap berlaku. Provider, protokol/webhook, retry rinci, callback terlambat, rekonsiliasi, refund/void, dan interaksi Promo masih TBD. |
| CR001-TBD-09 | Integrasi pihak ketiga dan kesiapan operasional. Backend memiliki adapter OSRM dan Midtrans, tetapi konfigurasi produksi, kredensial, webhook, rekonsiliasi, merchant, notifikasi, serta kesiapan provider harus diverifikasi sebelum checkout aktif. |
| CR001-TBD-10 | Disetujui: mulai dengan pilot terbatas setelah checklist kesiapan lulus, bukan pembukaan umum. Wilayah, kapasitas, peserta, pemilik operasi, dan kriteria penghentian masih TBD. |
| CR001-TBD-11 | Disetujui urutan status usulan Makanan dan hak merchant menolak sebelum persiapan seperti tercatat di `CR001_DECISION_REGISTER.md`. Timeout merchant dan status untuk kasus tanpa Driver/keterlambatan masih TBD. |

Rincian status yang sudah disetujui, usulan keputusan yang menunggu persetujuan, dan checklist aktivasi dikonsolidasikan di `CR001_DECISION_REGISTER.md`. Register ini tidak mengubah keputusan yang masih memerlukan persetujuan Owner.



## Addendum Final Requirement Lock — Sinkronisasi Tahap 2B (9 Desember 2026)

**Otoritas produk:** addendum ini menerapkan Final Requirement Lock dan Design Freeze Final. Jika uraian lama di PRD ini menyatakan hal yang berbeda untuk scope produk, catatan lama itu superseded oleh addendum ini. Addendum tidak mengesahkan provider, protokol, schema, permission granular, atau implementasi; status teknis tetap mengikuti TD/CR yang tercatat.

> **Addendum kebijakan Phase 6F-A (13 Desember 2026):** ketentuan Final Requirement Lock pada bagian ini yang melarang ekspor CSV Manager secara keseluruhan telah superseded. Manager boleh mengunduh salinan CSV analitik/laporan bila sumber data disetujui, data tersedia, permission mengizinkan, dan gate relevan terpenuhi. Manager tetap tidak boleh melakukan mutasi/approval operasional. Lihat `MANAGER_CSV_EXPORT_POLICY.md`; addendum ini tidak mengubah status TD atau mengaktifkan integrasi.

### Requirement final dan batas keputusan

- Empat layanan resmi adalah Ojek, Mobil, Makanan, dan Kirim. Promo berlaku bagi keempat layanan. Status katalog tidak menyatakan kesiapan operasi. Tarif dan batas pilot yang telah disetujui dicatat di `TARIFF_PROPOSAL.md` dan `FOOD_DELIVERY_POLICY.md`; model merchant, matching, komisi, rincian pembatalan, dan lifecycle Makanan/Kirim masih mengikuti register CR-001.
- Metode pembayaran yang dipilih adalah Tunai, QRIS, dan E-Wallet eksternal. Pembayaran dilakukan setelah layanan selesai. Order `COMPLETED` dan payment `PAID` tetap state terpisah.
- Untuk payment digital, attempt memiliki timeout **5 menit**. Retry dan fallback ke Tunai adalah requirement final. Jumlah maksimum retry, pemicu retry, gateway, protokol webhook, idempotensi rinci dan perilaku transaksi saat callback terlambat masih keputusan teknis/operasional terbuka. Refund, void, dan sengketa setelah pembayaran digital terverifikasi berstatus **NEEDS OWNER APPROVAL**.
- **Superseded by Q-ODR-009:** prior addendum language describing optional two-way Rating as available is not current product scope. Rating remains deferred / INACTIVE_MVP; no activation, schema, calculation, or fabricated rating data is approved.
- Bukti penyelesaian Kirim mencakup foto dan nama penerima. Media storage, retensi, akses dan penghapusan belum diputuskan.
- Chat teks, berbagi lokasi, SOS dasar, Bantuan dan pengaduan adalah scope produk yang disetujui. Detail transport chat, kanal/penerima/SLA bantuan dan SOS, aturan privasi/retensi serta permission tetap terbuka. Bantuan, intake pengaduan dan tindak lanjut Admin merupakan kebutuhan berbeda.
- Customer dapat menyimpan alamat dan menandai favorit. Field dan batas penyimpanan belum menjadi schema final.
- Audit Log adalah kebutuhan produk. Kebutuhan ini tidak membuktikan audit sink/persistence telah tersedia.
- Manager pada seluruh 10 screen dilarang membuat, mengubah, menghapus, menyetujui, atau memutasi data/transaksi. Unduhan salinan CSV tidak mengubah data dan hanya diperbolehkan secara bersyarat menurut `MANAGER_CSV_EXPORT_POLICY.md`. Definisi KPI, data agregat, periode, query, dan permission granular tetap mengikuti TD-10/23/29.
- Baseline screen tetap 72 (Customer 27, Driver 18, Admin 17, Manager 10). Tidak ada screen atau desain Stitch yang ditambahkan atau diubah oleh addendum.

### Tambahan traceability requirement

| ID requirement | Requirement final | Aktor | Traceability lanjutan |
|---|---|---|---|
| FR-32 | Metode Tunai, QRIS dan E-Wallet eksternal setelah layanan selesai; timeout digital 5 menit, retry dan fallback Tunai | Customer, backend, Driver untuk ringkasan sesuai alur | MF-09…11, MF-14; TD-14/16/17/34; CR001-TBD-08/09/10; endpoint PAY-001…004 dan webhook proposal pada API addendum; `orders`, `payments`, kandidat `payment_attempts` |
| FR-33 | Promo berlaku untuk semua layanan; ketentuan penerapan tetap harus ditetapkan | Customer, Admin, backend; Manager hanya agregat read-only | MF-13; TD-11/16/21/29; CR001-TBD-07/08/10; API Promo/Redemption; `promos`, kandidat `promo_redemptions` |
| FR-34 | Rating Customer untuk Driver pada runtime simulasi lokal: skor 1–5 setelah pesanan selesai, satu per pesanan, dapat diubah selama 24 jam; penyimpanan persisten tetap nonaktif | Customer | MF-12; TD-21; API Rating simulasi lokal; runtime dalam memori; tabel `ratings` tetap deferred untuk database |
| FR-35 | Bukti Kirim menyimpan foto dan nama penerima | Customer, Driver, backend; Admin sesuai izin | MF-08; TD-16/27/28/29/36; CR001-TBD-04/06/11; API Delivery Proof; `shipment_details` dan referensi private storage |
| FR-36 | Chat teks dan berbagi lokasi dalam konteks pesanan | Customer, Driver | MF-01/02; TD-06/16/18/28/37; API Messaging; kandidat `order_messages`/`message_location_shares` |
| FR-37 | SOS dasar dan akses Bantuan | Customer, Driver; petugas penerima sesuai keputusan | MF-01/02; TD-18/22/29; API SOS/Support; kandidat `sos_events`, `support_configs` |
| FR-38 | Pengaduan dapat diajukan Customer/Driver dan ditindaklanjuti Admin | Customer, Driver, Admin | MF-01/02/03; TD-16/21/22/29; API Complaints; `complaints` |
| FR-39 | Customer menyimpan alamat dan penanda favorit | Customer | MF-01; TD-08/16/26/29; API Saved Addresses; kandidat `saved_addresses` |
| FR-40 | Pencatatan Audit Log untuk aksi yang ditetapkan sebagai event audit | Aktor internal/backend; pembacaan mengikuti permission | MF-03; TD-16/19/27/29; API audit terbatas; kandidat `audit_logs` |
| FR-41 | Manager read-only terhadap operasi; unduhan CSV bersyarat | Manager | MF-04/16; `MANAGER_CSV_EXPORT_POLICY.md`; TD-10/23/29; API baca agregat dengan sumber dan permission yang disetujui, tanpa tabel mutasi Manager |

ID FR-01…31 dipertahankan. FR-32…41 adalah ID tambahan untuk traceability Tahap 2B, bukan penetapan fase rilis baru dan bukan persetujuan teknis.

### Status keputusan dan dokumen historis

Catatan ini merekam status sebelum persetujuan lokal TD-21 pada 20 Desember 2026. Q-ODR-009 tetap mengatur perilaku rating simulasi; TD-21 hanya dibuka untuk runtime lokal dalam memori. Rating persisten di database, skema `ratings`, dan rating produksi tetap tertutup. Interpretasi TD-34 untuk pembayaran tidak mengubah keputusan Rating.

`D-01`, D-04, D-06, D-10, D-15, dan D-24 di tabel keputusan lama hanya tetap berlaku untuk detail teknis/operasional yang belum ditetapkan. Item tersebut tidak meminta persetujuan ulang atas metode pembayaran, empat layanan/Promo sebagai scope, scope Bantuan/pengaduan/SOS dasar, kebijakan CSV bersyarat Manager, atau aktor Customer/Driver untuk pengaduan. Pengambilan keputusan rinci dan persetujuan kebijakan pada §16 tetap diperlukan hanya untuk hal yang belum ditetapkan.

### 15.5 Baseline Aturan Bisnis untuk Tugas Akademik — 20 Desember 2026

Atas permintaan pemilik proyek, `BUSINESS_RULES_COURSEWORK.md` menetapkan baseline simulasi untuk tarif, komisi, Promo, pencarian Driver, operasi Merchant, pembatalan, bukti Kirim, pembayaran, dan keluhan. Baseline ini supersedes status TBD terkait kebijakan untuk demonstrasi tugas fiktif saja; tidak mengubah izin penggunaan data nyata atau persetujuan operasi publik.

Keputusan simulasi tambahan untuk peta/GPS mock, OTP, notifikasi, rating, SOS, hak akses, retensi, analitik, dan kapasitas tugas ditetapkan di `ACADEMIC_SIMULATION_DECISIONS.md`. Keputusan itu menutup TBD coursework yang relevan, tetapi tidak membuka integrasi provider, database produksi, transaksi nyata, atau pilot publik.

- TD-11/D-25 memakai tarif dalam `TARIFF_PROPOSAL.md`.
- TD-15 dan topik komisi D-17 memakai komisi 15% dari ongkir yang memenuhi syarat dan bagian kotor Driver 85%; `D-15` tentang akses Manager adalah topik lain.
- Promo memiliki aturan eligibility, nilai, batas, kuota, dan pembalikan di `BUSINESS_RULES_COURSEWORK.md`. Redemption tetap nonaktif sampai ledger dan dukungan backend siap.
- Aturan operasional baseline Makanan/Kirim dan pembatalan mengikuti dokumen aturan bisnis; checkout, payout, provider eksternal, serta pilot nyata tetap memerlukan gate teknis dan kesiapan terpisah.
- Rating lokal mengikuti Q-ODR-009 dan TD-21: satu rating 1–5 per pesanan selesai, dapat diubah dalam 24 jam, tanpa seed atau pemblokiran otomatis. Runtime tidak menulis tabel rating; gate database dan produksi tetap tertutup.

### Addendum pemilik proyek — 22 Desember 2026

Keputusan terbaru mengaktifkan rating dua arah yang diberikan pengguna dan disimpan pada tabel `order_ratings` di runtime database. Keputusan ini menggantikan status FR-19/FR-34 dan keterangan Q-ODR-009 yang menyebut rating database nonaktif. Rating awal tidak dibuat; perilaku dan kriteria SPK mengikuti `SIMULATION_DECISION_POLICY.md`. Persetujuan peluncuran publik tetap terpisah.
