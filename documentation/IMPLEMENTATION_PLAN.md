# IMPLEMENTATION_PLAN.md â€” Sistem Transportasi Online

> **Addendum Design Freeze Final (9 Desember 2026):** rencana ini masih memuat baseline lama dan status draft. Baseline desain/fitur final untuk dokumentasi adalah 72 screen produksi, sebagaimana dicatat pada [Design Freeze Final](DESIGN_FREEZE_FINAL.md), [Master Feature List Final](MASTER_FEATURE_LIST_FINAL.md), dan [Feature-to-Screen Matrix Final](FEATURE_TO_SCREEN_MATRIX_FINAL.md). Addendum ini tidak mengubah Technical Decision atau mengotorisasi implementasi.

**Versi:** 0.2 (CR-001)
**Tanggal:** 6 Desember 2026
**Status:** Draft / Planned â€” rencana kerja, belum ada tahap implementasi yang dinyatakan selesai; belum disetujui secara resmi.  
**Baseline acceptance:** PRD aktif `documentation/PRD_SistemTransportasiOnline.md` v1.2.0 (draft untuk validasi produk; working baseline ditetapkan melalui `TD-31`). Riwayat 1.1.4 adalah baseline pra-CR-001, bukan versi aktif.  
**Acuan proses bisnis:** `documentation/Laporan Project.docx`, terutama Bab III dan flowchart proses bisnis.  
**Arsitektur:** Flutter Android (Pelanggan dan Driver), React Web (Admin dan Manajer), satu backend Node.js + Express, MySQL.

## 1. Tujuan dan aturan pelaksanaan

Dokumen ini mengurutkan pekerjaan berdasarkan ketergantungan yang dinyatakan dalam spesifikasi. Produk mencakup Ojek, Mobil, Makanan, Kirim, dan Promo resmi. Fase rilis tiap layanan TBD. Keputusan Tunai untuk Ojek/Mobil dipertahankan; metode layanan baru TBD. Semua aplikasi memakai backend bersama; klien tidak mengakses MySQL langsung.

Status dalam rencana ini menunjukkan status perencanaan. Tidak ada pekerjaan yang ditandai `Done`. Pada pelaksanaan, status tugas dapat diperbarui menjadi `In Progress`, `Blocked`, atau `Done` hanya setelah kriteria tahap terpenuhi dan bukti implementasi serta pengujian dicatat.

Gunakan ID dengan namespace sumbernya. `LP:FR-*` merujuk laporan, `PRD_S:FR-*`, `PRD_S:NFR-*`, `PRD_S:D-*` dan `AC-*` merujuk PRD baseline, sedangkan `TD-*` merujuk Technical Plan. Jangan menganggap ID serupa dari dokumen berbeda mempunyai makna yang sama.

### Arti status penyelesaian dan release gate

- **Implementasi selesai:** kode dan konfigurasi tahap tersedia sesuai kontrak yang disetujui.
- **Pengujian selesai:** bukti pengujian yang disepakati lulus dan tersimpan.
- **Keputusan bisnis disetujui:** pemilik keputusan telah mencatat persetujuan atas keputusan terkait; status `COMPLETED` pada order bukan persetujuan pembayaran.
- **Siap dirilis:** ketiga kondisi di atas terpenuhi, gate keamanan/operasional rilis lulus, serta tidak ada blocker yang relevan.

`TD-14` (pelunasan Tunai) dan `TD-15` (komisi dan pendapatan bersih) adalah release gate finansial. Sampai diputuskan, jangan menganggap `COMPLETED` berarti `PAID`, mengaktifkan konfirmasi Tunai, atau menampilkan angka komisi/pendapatan bersih sebagai final. `TD-11` memblokir penggunaan tarif nyata/final. Gate lain mengikuti cakupan fitur pada tahap terkait.

## 2. Prioritas dan ketergantungan utama

| Prioritas | Makna | Pekerjaan utama |
|---|---|---|
| **P0** | Fondasi dan keselamatan data | DB/API/auth; satu katalog empat layanan; order/quote idempoten; pemisahan service domains; akses empat aplikasi. Transaksi layanan baru tetap Blocked bila operasi, harga, matching atau pembayaran belum disetujui. |
| **P1** | Kelengkapan MVP dan operasi/penerimaan | Verifikasi Driver oleh Admin; riwayat; Bantuan sesuai konfigurasi; notifikasi sesuai keputusan; dashboard/laporan yang memiliki definisi dan sumber data; audit, backup, dan dokumentasi operasional. |
| **P2** | Kandidat tanpa fase rilis yang ditetapkan | Payment gateway/non-tunai dan rating/ulasan mengikuti keputusan lama. Makanan, Kirim dan Promo bukan fitur di luar scope; implementasi/aktivasi menunggu TBD dan persetujuan release. |

Urutan dependency lintas modul:

1. Keputusan dan kontrak yang mengubah skema/flow (identitas dan OTP `TD-08`, sesi `TD-09`, migrasi/tabel `TD-16`, tarif `TD-11`, peta `TD-07`, matching/pembatalan `TD-12`/`TD-13`) harus diperjelas sebelum mengunci implementasi modul yang bergantung padanya.
2. Skema MySQL dan migrasi menjadi dasar repository backend; repository dan layanan backend menjadi dasar integrasi aplikasi.
3. Akun/role dan verifikasi Driver mendahului status Online; status Online, kendaraan yang layak (`TD-36`), lokasi yang segar (`TD-37`), dan kontrak offer mendahului matching.
4. Estimasi backend dan aturan `estimateRef` mendahului pembuatan pesanan; pesanan dan offer mendahului tracking, event perjalanan, riwayat, serta transaksi.
5. Mekanisme konfirmasi Tunai (`TD-14`) mendahului status `PAID`; aturan komisi (`TD-15`) mendahului angka final pendapatan Driver/Manajer.
6. Definisi KPI (`TD-23`), otorisasi (`TD-10`/`TD-29`), data pembayaran, dan data tarif yang valid mendahului laporan final Manajer.
7. Seluruh tahap aktor mendahului pengujian end-to-end dan UAT lintas aplikasi.

## 3. Tahap implementasi

### Tahap 0 â€” Persiapan dan fondasi

| Elemen | Rencana |
|---|---|
| **Tujuan** | Mengunci baseline kerja, lingkungan, skema dan kontrak lintas aplikasi, serta menyelesaikan keputusan yang diperlukan sebelum modul bergantung padanya dibangun. |
| **Aktivitas** | Audit versi dan konflik dokumen; sepakati aturan kontribusi, branching/review, format, penamaan dan pengelolaan rahasia; siapkan environment development terpisah, konfigurasi lokal dan contoh env tanpa kredensial; sepakati migrasi/seed dan koneksi MySQL; siapkan struktur aplikasi yang sudah ada; tetapkan pipeline build dan pencatatan bukti; konfirmasi kontrak API/envelope, error, auth, role dan ownership. Catat keputusan yang belum disetujui sebagai blocker, bukan asumsi. |
| **Modul** | Repository; `BackEnd`; `FrontEnd/pelanggan`; `FrontEnd/driver`; `FrontEnd/Admin`; `FrontEnd/Manager`; MySQL dan migrasi; CI/build; dokumentasi keputusan. |
| **Dependensi** | Tidak ada. Menjadi prasyarat seluruh tahap berikutnya. |
| **Dokumen acuan** | `TECHNICAL_PLAN.md` Â§Â§2â€“9, 15â€“22; `DATABASE.md` Â§Â§Aâ€“P; `API_SPECIFICATION.md` Â§Â§Aâ€“M; PRD Â§Â§8â€“14; seluruh DESIGN; laporan Bab III dan flowchart. |
| **Output** | Baseline dan daftar blocker tervalidasi; lingkungan dev dapat direproduksi; kontrak DB/API versi kerja; struktur proyek dan aturan Git; daftar keputusan dengan pemilik dan dampak. Tidak mengubah arsitektur yang telah dipilih. |
| **Pengujian** | Jalankan build awal masing-masing aplikasi; uji koneksi DB development dan penerapan migrasi kosong; validasi konfigurasi tanpa membocorkan rahasia; lint/format bila tersedia. Ini hanya verifikasi fondasi, bukan bukti fitur selesai. |
| **Acceptance Criteria** | Keempat aplikasi dan backend dapat dibangun secara terpisah; developer dapat menjalankan lingkungan dev dari instruksi; skema/migrasi versi awal terdokumentasi; kontrak auth, envelope API, status dan error disepakati untuk modul awal; blocker yang belum diputuskan tercatat beserta fitur yang ditahannya. |
| **Status** | Planned |
| **Traceability** | `PRD_S:NFR-04`, `NFR-08`, `NFR-09`; `AC-I01`; `TD-05`, `TD-08`, `TD-09`, `TD-16`, `TD-17`, `TD-20`, `TD-31`, `TD-35`. |

### Tahap 1A â€” Backend bersama dan aplikasi Pelanggan

| Elemen | Rencana |
|---|---|
| **Tujuan** | Menyediakan alur Pelanggan dari autentikasi, pemilihan layanan dan estimasi, sampai pemesanan dan pemantauan status melalui backend bersama. |
| **Aktivitas** | Implementasikan registrasi/login/OTP dan sesi setelah keputusan identitas, kanal, expiry, dan sesi tersedia; validasi role, ownership dan input di server; implementasikan katalog Ojek/Mobil, adapter lokasi/peta sesuai provider terpilih, dan estimasi tarif server setelah formula disetujui; implementasikan pembuatan order atomik/idempoten, status pencarian, pembatalan hanya sesuai aturan yang disahkan; sediakan API riwayat/detail, status pembayaran dan Bantuan yang dikonfigurasi; buat UI Flutter sesuai `DESIGN_PELANGGAN.md`, integrasikan dan tangani loading/error/offline. Jangan hitung harga otoritatif di klien. |
| **Modul** | Backend: `AUTH`, `CUST`, `PRC`, `ORD`, `CNC`, bagian `HST`, `SUP`, `NTF`; tabel `users`, `user_sessions`, `otp_challenges` (Proposed), `services`, `orders`, `order_status_history` (Proposed), `payments`, `support_configs`/`notifications` bila dipakai. Frontend: Pelanggan Flutter Android. |
| **Dependensi** | Tahap 0; kontrak `DATABASE.md`/`API_SPECIFICATION.md`; keputusan `TD-05`, `TD-07`, `TD-08`, `TD-09`, `TD-11`, `TD-13`, `TD-22`; endpoint backend tersedia. Tanpa `TD-11`, hanya integrasi kontrak/mock berlabel, tidak ada tarif nyata atau rilis pemesanan bertarif. |
| **Dokumen acuan** | PRD Â§Â§6.1, 7.2, 8, 12, 13.1; `DESIGN_PELANGGAN.md`; `API_SPECIFICATION.md` modul AUTH/CUST/PRC/ORD/CNC/HST/SUP/NTF; `DATABASE.md` tabel terkait; laporan Bab III dan flowchart. |
| **Output** | API dan aplikasi Pelanggan yang mendukung login, Ojek/Mobil, titik jemput/tujuan, estimasi, pemesanan, status pencarian, Bantuan dan riwayat sesuai keputusan aktif. |
| **Pengujian** | Unit validasi, otorisasi dan idempotensi; API contract untuk `EP-AUTH-*`, `EP-CUST-*`, `EP-PRC-*`, `EP-ORD-001`, `EP-CNC-001`, `EP-HST-*`, `EP-SUP-*`; uji MySQL transaksi/constraint; UI pada alur registrasi dan pemesanan dengan gagal jaringan/izin lokasi; pastikan retry tidak membuat order ganda (`AC-P07`). |
| **Acceptance Criteria** | AC-P01?AC-P19 sesuai ketergantungan; katalog memuat empat layanan resmi; harga berasal dari backend; operasi yang belum disahkan tetap Blocked dan tidak diluluskan dengan mock. |
| **Status** | Planned |
| **Traceability** | `PRD_S:FR-01`, `FR-03`, `FR-06`â€“`FR-09`, `FR-15`, `FR-20` (pengajuan keluhan belum memiliki AC penerimaan); `AC-P01`â€“`P08`, `AC-P11` (Bantuan saja), `AC-P12`, `AC-P14`; `AC-I04`, `AC-I06`; `EP-AUTH-001`â€“`008`, `EP-CUST-*`, `EP-PRC-001`â€“`002`, `EP-ORD-001`, `EP-CNC-001`, `EP-HST-*`, `EP-SUP-*`; tabel DB sesuai endpoint. Tarif: `PRD_S:D-25` / `TD-11`; OTP/sesi: `TD-08`/`TD-09`. |

### Tahap 1B â€” Backend Driver dan aplikasi Driver

| Elemen | Rencana |
|---|---|
| **Tujuan** | Memungkinkan Driver mendaftar, menyelesaikan verifikasi, menjadi tersedia bila memenuhi syarat, menerima atau menolak offer, mengirim lokasi, dan menjalankan perjalanan. |
| **Aktivitas** | Implementasikan profil/kendaraan/dokumen privat dan status verifikasi; alur pemeriksaan Admin disiapkan di backend tetapi UI persetujuan dibuat pada 1C; implementasikan ketersediaan dengan prasyarat verifikasi/kendaraan yang disepakati; offer dengan timeout dan klaim atomik; penerimaan/penolakan; event perjalanan dengan transisi state tervalidasi; pembaruan lokasi dan tracking sesuai kebijakan stale, background, izin dan retensi; riwayat dan status pembayaran. Terapkan desain Driver; angka pendapatan final tidak ditampilkan sebelum `TD-15`. |
| **Modul** | Backend: `DRV`, `VEH`, `LOC`, `MTC`, `TRP`, bagian `HST`, `PAY`, `ERN`, `NTF`; tabel `drivers`, `vehicles`, `driver_documents`, `order_offers` (Proposed), `driver_locations`, `orders`, `order_status_history`, `payments`, `driver_earnings`. Frontend: Driver Flutter Android. |
| **Dependensi** | Tahap 0 dan kontrak Tahap 1A; auth; skema penyimpanan dokumen; keputusan `TD-12`, `TD-13`, `TD-14`, `TD-15`, `TD-27`, `TD-36`, `TD-37`; untuk matching perlu alur pelanggan/order dan eligibility Driver. Jika `TD-36`/`TD-37` belum disetujui, tahap tetap Blocked untuk aktivasi Online/matching/tracking produksi. |
| **Dokumen acuan** | PRD Â§Â§6.2, 7.1, 7.3, 8, 12, 13.2; `DESIGN_DRIVER.md`; `TECHNICAL_PLAN.md` Â§Â§6â€“9, 12, 15, 22; `API_SPECIFICATION.md` DRV/VEH/LOC/MTC/TRP/PAY/ERN/HST; `DATABASE.md` tabel terkait; laporan Bab III dan flowchart. |
| **Output** | Aplikasi Driver dan layanan backend untuk registrasi, verifikasi status, ketersediaan, offer, proses perjalanan, lokasi dan riwayat sesuai aturan yang disetujui. |
| **Pengujian** | Unit state machine, validasi eligibility dan perhitungan status; API untuk `EP-DRV-*`, `EP-VEH-*`, `EP-LOC-*`, `EP-MTC-*`, `EP-TRP-001`, `EP-PAY-*`, `EP-ERN-001`; concurrency accept satu order hanya oleh satu Driver; uji GPS stale/offline/izin dicabut; akses dokumen privat dan audit; UI pada kondisi offer kedaluwarsa/koneksi putus. |
| **Acceptance Criteria** | `AC-D01`â€“`AC-D08`, `AC-P09`, `AC-P10`, `AC-P15`, `AC-I02`, `AC-I05`, `AC-I06` terpenuhi sesuai keputusan yang disahkan. `AC-D10` hanya setelah mekanisme `TD-14` disetujui; `AC-D09` hanya menyajikan nilai final setelah `TD-15`, selain itu status nilai harus jelas belum tersedia. Driver yang belum disetujui tidak dapat Online; order tidak dapat diklaim ganda. |
| **Status** | Planned |
| **Traceability** | `PRD_S:FR-02`, `FR-04`, `FR-05`, `FR-10`â€“`FR-16`, `FR-18`; `AC-P02`, `AC-P09`, `AC-P10`, `AC-P15`, `AC-D01`â€“`D11`, `AC-I02`, `AC-I03`, `AC-I05`â€“`I07`; `EP-DRV-001`â€“`005`, `EP-VEH-001`â€“`002`, `EP-LOC-001`â€“`002`, `EP-MTC-001`â€“`003`, `EP-TRP-001`, `EP-PAY-001`â€“`002`, `EP-ERN-001`, `EP-HST-*`; `TD-12`â€“`TD-15`, `TD-27`, `TD-36`, `TD-37`. |

### Tahap 1C â€” Website Admin

| Elemen | Rencana |
|---|---|
| **Tujuan** | Menyediakan kendali operasional berizin untuk verifikasi Driver, pemantauan pengguna/order/transaksi, dan penanganan data operasional MVP. |
| **Aktivitas** | Implementasikan login Admin terpisah, otorisasi backend default-deny dan audit mutasi; antrean pemeriksaan dokumen Driver dengan akses storage privat; dashboard dan detail order/transaksi; pengelolaan pengguna dan status akun hanya dengan izin yang ditetapkan; pengelolaan layanan/tarif hanya sesuai matriks kewenangan dan keputusan tarif; penanganan keluhan sesuai cakupan yang disetujui. Buat React Web berdasarkan `DESIGN_ADMIN.md`, dengan state loading/error/empty dan tanpa tindakan yang tidak didukung kontrak. |
| **Modul** | Backend: `ADM-DSH`, `ADM-MGT`, `SUP`, `AUTH`, audit. Frontend: Admin React Web. Tabel terkait: `users`, `drivers`, `driver_documents`, `orders`, `payments`, `services`, `audit_logs` (Proposed), `complaints`. |
| **Dependensi** | Tahap 0â€“1B; API dan data operasional tersedia; persetujuan permission `TD-10`/`TD-29` (termasuk `PRD_S:D-16`), penyimpanan privat `TD-27`, cakupan keluhan `TD-21`, serta aturan tarif `TD-11` sebelum mutasi tarif. |
| **Dokumen acuan** | PRD Â§Â§6.3, 7.1, 8, 13.3; `DESIGN_ADMIN.md`; API ADM-DSH/ADM-MGT/SUP/AUTH; `DATABASE.md`; `TECHNICAL_PLAN.md` Â§Â§9, 15, 22; laporan Bab III dan flowchart. |
| **Output** | Website operasional Admin yang hanya menampilkan dan menjalankan aksi yang tersedia bagi permission akun, dengan catatan audit untuk perubahan penting. |
| **Pengujian** | API dan UI role matrix positif/negatif; uji Admin tanpa izin ditolak server; uji verifikasi approve/reject dan alasan; audit log perubahan; akses dokumen tidak publik; konsistensi dashboard dengan query sumber; uji sesi habis dan error jaringan. |
| **Acceptance Criteria** | `AC-A01`â€“`AC-A11` yang kontrak dan permission-nya disetujui terpenuhi; `AC-I04` ditegakkan di backend; perubahan penting diaudit (`AC-A09`); Admin tidak dapat menandai pembayaran lunas melalui aksi yang tidak disetujui. Fitur tarif/akun diblokir sampai permission dan aturan terkait disahkan. |
| **Status** | Planned |
| **Traceability** | `PRD_S:FR-05`, `FR-16`, `FR-20`â€“`FR-23`; `AC-A01`â€“`A11`, `AC-I03`â€“`I05`; `EP-ADM-001`â€“`012`, `EP-SUP-003`â€“`004`, `EP-AUTH-*`; tabel `users`, `drivers`, `driver_documents`, `orders`, `payments`, `services`, `complaints`, `audit_logs`; `TD-10`, `TD-14`, `TD-16`, `TD-27`, `TD-29`. |

### Tahap 1D â€” Website Manajer

| Elemen | Rencana |
|---|---|
| **Tujuan** | Menyajikan ringkasan dan analisis operasional dari data tervalidasi kepada Manajer dengan akses baca-saja sebagai default. |
| **Aktivitas** | Implementasikan login Manajer terpisah; API agregasi dan filter hanya-baca; sumber data dan periode ditampilkan; pisahkan transaksi selesai dari pembayaran lunas; jangan hitung KPI atau komisi di frontend; tandai nilai finansial yang menunggu keputusan sebagai belum tersedia. Ekspor CSV hanya sesuai `MANAGER_CSV_EXPORT_POLICY.md` bila data, permission, dan gate tersedia; mutasi kebijakan tetap mengikuti keputusan terpisah. Buat UI React berdasar `DESIGN_MANAGER.md`. |
| **Modul** | Backend: `MGR-DSH`, `MGR-RPT`, auth, agregasi. Frontend: Manager React Web. Tabel: `orders`, `payments`, `driver_earnings`, `services`, `drivers`, `audit_logs` bila ekspor kelak disetujui. |
| **Dependensi** | Tahap 0â€“1C dan data transaksi konsisten; kontrak endpoint Manajer; `TD-23` untuk definisi KPI/zona waktu/periode; `TD-10`/`TD-29` untuk izin; `TD-14` untuk pemisahan pembayaran; `TD-15` untuk komisi/pendapatan bersih. Pembuatan kerangka baca-saja dapat dimulai dengan nilai gated, namun laporan finansial final tetap Blocked sampai gate lulus. |
| **Dokumen acuan** | PRD Â§Â§5.4, 6.4, 8, 13.4; `DESIGN_MANAGER.md`; API MGR-DSH/MGR-RPT; `DATABASE.md`; `TECHNICAL_PLAN.md` Â§Â§9, 22; laporan Bab III dan flowchart. |
| **Output** | Dashboard dan laporan baca-saja sesuai data yang telah didefinisikan; endpoint tidak memberi akses ke route Admin atau PII yang tidak dibutuhkan. |
| **Pengujian** | Uji role Manajer ditolak pada route Admin; filter tanggal/layanan; rekonsiliasi agregat terhadap data uji; verifikasi `COMPLETED` tidak dihitung sebagai `PAID`; komisi/bersih null atau gated sebelum persetujuan; uji tanpa PII; CSV konsisten dengan tampilan dan terlindungi dari formula injection hanya saat seluruh izin/gate terpenuhi. |
| **Acceptance Criteria** | `AC-M01`â€“`AC-M07` terpenuhi sesuai keputusan; `AC-M08` hanya bila kebijakan CSV dan prasyarat data/permission/gate terpenuhi. Sumber/periode jelas (`AC-M06`); Manajer tidak bisa melakukan aksi mutasi operasional (`AC-M07`, `AC-I04`); angka komisi/net hanya final setelah `TD-15`; pembayaran tidak disimpulkan lunas sebelum `TD-14`. |
| **Status** | Planned |
| **Traceability** | `PRD_S:FR-18`, `FR-23`; `AC-M01`â€“`M08`, `AC-I03`â€“`I05`; `EP-MGR-001`â€“`003`, `EP-AUTH-004`â€“`008`; tabel `orders`, `payments`, `driver_earnings`, `services`, `drivers`; `TD-10`, `TD-14`, `TD-15`, `TD-23`, `TD-29`; `MANAGER_CSV_EXPORT_POLICY.md`. `EP-MGR-003` belum aktif dan hanya dapat dipertimbangkan setelah prasyarat ekspor terpenuhi. |

### Tahap 1E â€” Integrasi, pengujian dan penerimaan MVP

| Elemen | Rencana |
|---|---|
| **Tujuan** | Memastikan empat aplikasi menggunakan sumber data konsisten dan proses pemesanan sampai perjalanan serta pencatatan pembayaran berjalan sesuai kontrak. |
| **Aktivitas** | Integrasikan seluruh klien terhadap environment backend terpadu; jalankan suite API dan DB; uji jalur normal serta alternatif dari flowchart laporan; verifikasi transisi status, retry, matching, tracking, pembatalan dan gangguan jaringan; uji Tunai sesuai keputusan yang disahkan; uji role/ownership dan batas PII; perbaiki temuan; lakukan UAT dengan kriteria PRD dan catat hasil, defect, keputusan serta penerimaan. Jalankan regression untuk setiap perubahan. |
| **Modul** | Keempat aplikasi, seluruh modul backend dan database, konfigurasi environment integrasi, observability, dan dokumentasi rilis. |
| **Dependensi** | Tahap 1Aâ€“1D; versi kontrak API dan migrasi kompatibel; keputusan yang menjadi release gate bagi skenario yang diuji. |
| **Dokumen acuan** | PRD Â§Â§7, 9, 12â€“14; seluruh API/DB/Technical Plan/Design; laporan Bab III, flowchart dan Tabel 3.1 skenario alternatif. |
| **Output** | Catatan hasil pengujian dan UAT; matriks AC dengan bukti; daftar defect/risiko dan keputusan; kandidat rilis hanya jika gate lulus. |
| **Pengujian** | Unit, integrasi, API, database, UI, end-to-end, UAT, regression; uji performa dan keamanan sesuai profil yang disepakati; uji backup/restore sebelum rilis operasional. |
| **Acceptance Criteria** | AC yang termasuk MVP memiliki bukti lulus atau pengecualian/blocker yang diterima eksplisit; `AC-I01`â€“`AC-I07` tervalidasi; tidak ada defect kritis terbuka; integritas pembayaran, role, ownership, idempotensi dan transisi status lulus; UAT ditandatangani pihak berwenang. Status **Siap dirilis** hanya bila implementasi, pengujian, persetujuan keputusan bisnis, dan release gate terkait semuanya lengkap. |
| **Status** | Planned |
| **Traceability** | Seluruh `AC-P*`, `AC-D*`, `AC-A*`, `AC-M*`, `AC-I*` yang berstatus MVP; `PRD_S:NFR-01`â€“`NFR-13`; `LP:NFR-01`â€“`LP:NFR-13` sesuai crosswalk valid; `TD-14`, `TD-15` serta blocker release lain yang terkait. |

### Tahap 2 â€” Pengembangan lanjutan (belum disetujui sebagai pekerjaan aktif)

| Elemen | Rencana |
|---|---|
| **Tujuan** | Menampung fitur yang secara eksplisit ditunda atau disebut sebagai kandidat lanjutan, setelah prioritas, kebutuhan, kontrak dan persetujuannya ditetapkan. |
| **Aktivitas** | Buat proposal perubahan PRD/API/DB, analisis dampak, threat/privacy review, dan acceptance criteria sebelum menjadwalkan implementasi. Jangan mengaktifkan modul/tabel yang sudah ada tetapi ditandai nonaktif hanya karena skemanya tersedia. |
| **Modul** | Payment gateway/non-tunai dan rating/ulasan mengikuti keputusan lama. Aktivasi Makanan, Kirim, dan Promo ditentukan CR-001-TBD serta persetujuan fase, bukan dikeluarkan dari scope produk. |
| **Dependensi** | Keputusan fase dan scope yang disahkan; penutupan gate finansial/teknis yang relevan; revisi PRD, Technical Plan, API dan DB yang disetujui. Aktivasi payment gateway tetap TBD (`TD-34`). |
| **Dokumen acuan** | PRD Â§4.2 dan status Fase 2 per fitur; `TECHNICAL_PLAN.md` register `TD-21`, `TD-25`, `TD-34`; `DATABASE.md` bagian fitur nonaktif/TBD; API bagian TBD. |
| **Output** | Proposal dan perubahan dokumen yang disetujui sebelum pekerjaan implementasi dimulai. Tidak ada scope Tahap 2 yang dianggap sudah dipesan atau disetujui. |
| **Pengujian** | Ditentukan dalam perubahan spesifikasi masing-masing; cakup regresi MVP dan integrasi eksternal bila ada. |
| **Acceptance Criteria** | Tiap fitur mempunyai persetujuan scope, ID traceability, kontrak, migrasi, test plan dan kriteria rilis sendiri; fitur tidak memengaruhi MVP sebelum aktivasi resmi. |
| **Status** | Planned â€” menunggu persetujuan scope |
| LP:FR-06 / PRD_S:FR-06; TP ?17.1 | Katalog empat layanan OJEK/MOBIL/FOOD/DELIVERY | AC-P04, AC-P16 | Pelanggan ?29; Driver CR-001 | EP-PRC-001 | services, orders | Fase rilis TBD | MAPPED WITH GATES - official scope, release not assumed. |

## 4. Crosswalk traceability lintas dokumen

ID laporan (`LP:`) dan ID baseline PRD (`PRD_S:`) dipertahankan sebagai namespace berbeda. Rujukan ke Technical Plan pada setiap baris menunjuk matriks rekonsiliasi sumber (`Â§17.1` untuk FR dan `Â§17.2` untuk NFR); endpoint dan tabel adalah rancangan yang tercantum, bukan bukti implementasi. Tabel Database masih mencakup struktur `Proposed`. `GAP` berarti artefak yang diperlukan tidak ditemukan; `NEEDS VALIDATION` berarti keputusan, kriteria, atau kontrak belum cukup jelas.

Rekap 37 requirement pada matriks ini: `MAPPED` 0, `PARTIALLY MAPPED` 14, `GAP` 1, `NEEDS VALIDATION` 21, `NOT APPLICABLE` 1. Status menilai kecukupan dokumentasi, bukan bukti implementasi.

| Sumber Requirement | Requirement | Acceptance Criteria | Desain | API | Database | Fase | Status |
|---|---|---|---|---|---|---|---|
| `LP:FR-01` / `PRD_S:FR-01/02`; TP Â§17.1 | Registrasi Pelanggan dan Driver; PRD_S memisahkannya di FR-01/02 | `AC-P01`, `AC-D01` | Pelanggan Â§24; Driver SCR-DRV-003 | EP-AUTH-001 | `users`; `otp_challenges` Proposed | 1A-1B | PARTIALLY MAPPED - makna sumber dan PRD_S berbeda; TP Â§17.1. |
| `LP:FR-02` / `PRD_S:FR-03`; TP Â§17.1 | OTP melalui SMS pada sumber; kanal PRD_S TBD | `AC-P02` | Pelanggan Â§24; Driver SCR-DRV-004 | EP-AUTH-002/003 | `otp_challenges`, `users`, `user_sessions` Proposed | 1A-1B | NEEDS VALIDATION - identitas, kanal, expiry/sesi TD-08/09. |
| `LP:FR-03` / `PRD_S:FR-02/04`; TP Â§17.1 | Dokumen dan data kendaraan Driver | `AC-D01/D02`, `AC-P09` untuk kendaraan | Driver SCR-DRV-005/006 | EP-DRV-001/004; EP-VEH-001/002 | `drivers`, `vehicles`, `driver_documents` | 1B | NEEDS VALIDATION - syarat kendaraan TD-36 dan storage privat TD-27. |
| `LP:FR-04` / `PRD_S:FR-05`; TP Â§17.1 | Admin verifikasi dokumen dengan alasan | `AC-D03`, `AC-A03/A04` | Admin matriks verifikasi; Driver SCR-DRV-007 | EP-DRV-005; EP-ADM-008/009/010 | `drivers`, `driver_documents`, `vehicles`, `audit_logs` Proposed | 1B-1C | PARTIALLY MAPPED - aturan kendaraan dan akses dokumen masih gated. |
| `LP:FR-05` / `PRD_S: Tidak ada ID FR khusus`; TP Â§17.1 | Login, RBAC, reset password; tidak ada nomor FR PRD_S khusus | AC-P01, AC-D11, AC-A01, AC-M01, AC-I04 | Alur auth di empat desain | EP-AUTH-004..008 | `users`, `user_sessions` Proposed | 0-1D | NEEDS VALIDATION - TD-08/09/10/29; TP mencatat gap ID PRD_S. |
| `LP:FR-06` / `PRD_S:FR-06`; TP section 17.1 | Katalog resmi empat layanan Ojek/Mobil/Makanan/Kirim; fase rilis TBD | AC-P04, AC-P16 | Pelanggan Â§24/Â§29; Driver CR-001 | EP-PRC-001 | `services`, `vehicles` | Bertahap; rilis TBD | MAPPED WITH GATES - ruang lingkup resmi empat layanan; availability operasional TBD. |
| `LP:FR-07` / `PRD_S:FR-07`; TP Â§17.1 | Titik jemput dan tujuan | AC-P03 | Pelanggan Â§24.2/24.9; Driver SCR-DRV-009/010 | EP-PRC-002; EP-ORD-001 | `orders` koordinat asal/tujuan | 1A-1B | NEEDS VALIDATION - provider/area peta TD-07 dan keputusan wilayah. |
| `LP:FR-08` / `PRD_S:FR-08`; TP Â§17.1 | Rute, jarak, ETA, tarif | AC-P05 | Pelanggan komponen estimasi/ringkasan Â§24 | EP-PRC-002 gated | `services`, `orders` snapshot tarif | 1A | NEEDS VALIDATION - formula final TD-11. |
| `LP:FR-09` / `PRD_S:FR-09`; TP Â§17.1 | Konfirmasi dan pembatalan order | AC-P06/P07/P12 | Pelanggan alur order/pembatalan Â§24 | EP-ORD-001; EP-CNC-001 gated | `orders`, `payments`, `order_status_history` Proposed | 1A | NEEDS VALIDATION - state, timeout, cancellation TD-12/13. |
| `LP:FR-10` / `PRD_S:FR-10`; TP Â§17.1 | Pencarian Driver menurut layanan dan lokasi | AC-P08, AC-I02 | Pelanggan status pencarian; Driver SCR-DRV-009 | EP-MTC-001..003 | `drivers`, `vehicles`, `driver_locations`, `orders`, `order_offers` Proposed | 1A-1B | NEEDS VALIDATION - ranking, radius dan timeout TD-12. |
| `LP:FR-11` / `PRD_S:FR-11/12`; TP Â§17.1 | Notifikasi offer dan accept/reject | AC-D05/D06; AC-I07 umum | Driver SCR-DRV-009; Pelanggan status pencarian | EP-MTC-001..003; kanal push belum spesifik | `order_offers`, `notifications` Proposed | 1B | PARTIALLY MAPPED - offer ada; kanal notifikasi TD-18. |
| `LP:FR-12` / `PRD_S:FR-12 (makna berbeda)`; TP section 17.1 | Teruskan order ke Driver lain dan status no-driver | AC khusus retry/no-driver tidak ditemukan; `AC-D05` menguji respons offer Driver | Driver SCR-DRV-009; alur no-driver perlu validasi | EP-MTC-003 menyebut pencarian kandidat berikutnya dan `NO_DRIVER` saat kandidat habis | `order_offers` Proposed (`sequence_no`, status, expiry); `orders` memiliki status `NO_DRIVER` | 1A-1B | PARTIALLY MAPPED - dukungan kontrak/skema masih rancangan; AC khusus serta algoritma, timeout, dan retry menunggu TD-12/TD-13. |
| `LP:FR-13` / `PRD_S:FR-13`; TP Â§17.1 | Lokasi berkala dan live tracking | AC-P09/P10/P15, AC-I02 | Pelanggan tracking Â§24; Driver SCR-DRV-008/010/011 | EP-LOC-001/002 | `driver_locations`, `drivers`, `orders` | 1B, integrasi 1E | NEEDS VALIDATION - background, permission, staleness TD-37; retensi TD-28. |
| `LP:FR-14` / `PRD_S:FR-14`; TP Â§17.1 | Transisi status perjalanan | AC-D07, AC-P10, AC-I02 | Driver SCR-DRV-010..012; Pelanggan tracking | EP-TRP-001 | `orders`, `order_status_history` Proposed, `payments` | 1B, integrasi 1E | NEEDS VALIDATION - event/state TD-13. |
| `LP:FR-15` / `PRD_S:FR-15`; TP Â§17.1 | Riwayat order; PRD_S memperluas ke Driver | AC-P14, AC-D08 | Pelanggan riwayat; Driver SCR-DRV-013/014 | EP-HST-001/002 | `orders`, `services`, `payments`, `order_status_history` | 1A-1B | PARTIALLY MAPPED - ownership dan aturan transaksi wajib diuji. |
| `LP:FR-16` / `PRD_S:FR-16`; TP Â§17.1 | Tunai dan non-tunai di sumber; MVP Tunai saja | AC-P13, AC-D10, AC-A06, AC-I03 | Pelanggan pembayaran; Driver SCR-DRV-012; Admin pembayaran | EP-PAY-001/002; konfirmasi placeholder gated | `payments`, `orders` | 1B-1E | NEEDS VALIDATION - konfirmasi lunas TD-14; COMPLETED bukan PAID. |
| `LP:FR-17` / `PRD_S:FR-17 (makna berbeda)`; TP Â§17.1 | Status, retry, bukti transaksi; PRD_S:FR-17 bermakna non-tunai fase berikutnya | AC-I03 hanya mendukung pemisahan status; AC retry non-tunai MVP tidak ditemukan | Pelanggan/Driver status transaksi | EP-PAY-001; retry gateway tidak ada di MVP | `payments` | 1A-1E; non-tunai Fase 2 | PARTIALLY MAPPED - status Tunai dirancang; retry gateway ditunda. |
| `LP:FR-18` / `PRD_S:FR-18`; TP Â§17.1 | Komisi dan pendapatan Driver | AC-D09, AC-M03 | Driver SCR-DRV-015; Manajer MGR-006 | EP-ERN-001; EP-MGR-001/002 gated | `driver_earnings`, `orders`, `payments` | 1B/1D; gate 1E | NEEDS VALIDATION - komisi/net TD-15. |
| `LP:FR-19` / `PRD_S:FR-19`; TP Â§17.1 | Rating dan ulasan | Tidak ada AC MVP; PRD_S menunda | Nonaktif pada desain MVP | Endpoint rating tidak ditemukan | `ratings` nonaktif | Fase 2 jika disetujui | NOT APPLICABLE - ditunda menurut PRD_S FR-19 dan TP Â§17.1. |
| `LP:FR-20` / `PRD_S:FR-20`; TP Â§17.1 | Pengajuan keluhan dan tindak lanjut Admin; cakupan Driver belum diputuskan | AC-P11 Bantuan; AC-A07 penanganan Admin; tidak ada AC penerimaan pengajuan | Pelanggan HelpSheet; Driver SCR-DRV-017 kondisional; Admin ADM keluhan kondisional | EP-SUP-001 Bantuan; EP-SUP-002 gated; EP-SUP-003/004 Admin gated | `support_configs` Proposed; `complaints` | 1A/1C hanya bila disetujui | NEEDS VALIDATION - scope/alur/bukti PRD_S:D-24 dan TD-21. |
| LP:FR-21 / PRD_S:FR-21; TP ?17.1 | Admin mengelola katalog dan Promo resmi; komisi gated | AC-A08/A09/A10/A12 | Admin CR-001 | EP-ADM-PRO-001..003 | services, promos, audit_logs | Fase rilis TBD | MAPPED WITH GATES - Promo rules/permission TBD. |
| `LP:FR-22` / `PRD_S:FR-22`; TP section 17.1 | Pemantauan transaksi/aktivitas mencurigakan | AC-A05/A06 mencakup transaksi; AC khusus antrean aktivitas mencurigakan tidak ditemukan | Admin area pemantauan; antrean aktivitas belum dirancang aktif | EP-ADM-013 hanya placeholder nonaktif, tanpa response sukses terdefinisi | `orders`, `payments` mendukung data transaksi; `activity_flags` belum memiliki definisi tabel/kolom/relasi | Belum ditetapkan | GAP - placeholder endpoint bukan dukungan fitur; cakupan, acceptance, kontrak data, dan skema menunggu TD-32/PRD_S:D-21. |
| `LP:FR-23` / `PRD_S:FR-23`; TP Â§17.1 | Dashboard/laporan operasional dan keuangan | AC-A05/A06, AC-M01..M08 sesuai aktor | Admin dashboard; Manajer Â§Â§F-J | EP-ADM-001..004; EP-MGR-001/002; ekspor gated | `orders`, `payments`, `driver_earnings`, `services`, `drivers` | 1C-1D; validasi 1E | NEEDS VALIDATION - KPI TD-23, finansial TD-14/15, akses TD-10/29. |
| `LP:FR-24` / `PRD_S:FR-24`; TP Â§17.1 | Notifikasi status dan informasi | AC-I07; AC-I02 sesuai konteks | Matriks notifikasi di desain aktor | EP-NTF-001/002 | `notifications` Proposed | 1A-1D; integrasi 1E | NEEDS VALIDATION - kanal dan provider TD-18. |
| `LP:NFR-01` / `PRD_S:NFR-01`; TP Â§17.2 | Kinerja pencarian <=10 detik, estimasi <=3 detik; PRD_S:NFR-01 <=3 detik | Tidak ada AC dengan profil/persentil beban final | Pelanggan estimasi/pencarian | API estimasi/matching | Indeks orders, driver_locations, services | 1E | NEEDS VALIDATION - workload/persentil TD-24. |
| `LP:NFR-02` / `PRD_S:NFR-02 (makna berbeda)`; TP Â§17.2 | Lokasi 3-5 detik; PRD_S:NFR-02 kapasitas 1.000 pengguna | AC-I02 tidak menetapkan seluruh threshold lokasi/load | Driver lokasi; Pelanggan tracking | EP-LOC-001/002 | `driver_locations` | 1B/1E | NEEDS VALIDATION - beda makna; TD-33/37. |
| `LP:NFR-03` / `PRD_S:NFR-03`; TP Â§17.2 | Availability 99% per bulan | AC uptime terukur tidak ditemukan | Tidak langsung berlaku | Operasi API/availability | Tidak ada tabel khusus | 1E/release | NEEDS VALIDATION - target SLO TD-24. |
| `LP:NFR-04` / `PRD_S:NFR-04`; TP Â§17.2 | HTTPS, password hash, AES-256; PRD_S menambah JWT | AC-I04 sebagian; bukan bukti semua kontrol | Auth/privacy desain aktor | AUTH dan API security Â§J | `users`; dokumen privat sesuai rancangan | 0/1E | PARTIALLY MAPPED - kontrol dideskripsikan, belum dibuktikan terimplementasi; TD-09. |
| `LP:NFR-05` / `PRD_S:NFR-05 (usability)`; TP Â§17.2 | RBAC, OTP, login limit, audit; PRD_S:NFR-05 adalah usability | AC-I04 dan AC role terkait | Desain role; Manajer read-only default | AUTH/permission matrix | `users`, `user_sessions` Proposed, `audit_logs` Proposed | 0-1E | NEEDS VALIDATION - ID tidak ekuivalen; TD-08/09/10/29. |
| `LP:NFR-06` / `PRD_S:NFR-06 (kompatibilitas)`; TP Â§17.2 | Privasi/minimisasi/persetujuan/retensi; PRD_S:NFR-06 kompatibilitas dan NFR-13 legal | AC privasi menyeluruh tidak ditemukan | Privacy/lokasi per aktor | Ownership/data minimization | `users`, `driver_locations`, dokumen privat | 0-1E | PARTIALLY MAPPED - retensi/penghapusan/persetujuan belum lengkap; TD-28. |
| `LP:NFR-07` / `PRD_S:NFR-07 (keandalan)`; TP Â§17.2 | Skalabilitas/antrean; PRD_S:NFR-07 keandalan | AC-I01/I02 sebagian, bukan profil beban | Tidak ada UI khusus | Matching/worker rancangan | Indeks order/lokasi | 1E | NEEDS VALIDATION - kapasitas TD-33. |
| `LP:NFR-08` / `PRD_S:NFR-08 (maintainability), NFR-05/NFR-11 terkait usability/bahasa`; TP Â§17.2 | Usability Bahasa Indonesia, alur ringkas/pesan jelas; PRD_S:NFR-05/11 berbeda | AC usability terukur tidak ditemukan | Empat desain punya state/komponen; belum bukti UAT | Tidak langsung berlaku | Tidak langsung berlaku | 1A-1E | PARTIALLY MAPPED - desain tersedia; bukti UAT perlu dikumpulkan. |
| `LP:NFR-09` / `PRD_S:NFR-06 (kompatibilitas)`; TP Â§17.2 | Android/iOS/browser; MVP Android dan Web | AC kompatibilitas rinci tidak ditemukan | Flutter Android; React Web | API lintas klien | Tidak langsung berlaku | 0-1E | PARTIALLY MAPPED - iOS di luar MVP; versi platform TD-20. |
| `LP:NFR-10` / `PRD_S:NFR-10`; TP Â§17.2 | Backup/retry/recovery; PRD_S:NFR-10 backup harian | AC restore terukur tidak ditemukan | Tidak langsung berlaku | Tidak langsung berlaku | Migrasi/backup strategy rancangan | 0/1E/release | NEEDS VALIDATION - frekuensi, retensi, RPO/RTO TD-19. |
| `LP:NFR-11` / `PRD_S:NFR-09`; TP Â§17.2 | Akurasi/integritas data; PRD_S:NFR-09 integritas | AC-I01/I03 sebagian | Ringkasan harga/status | Validasi server/harga/pembayaran | DECIMAL, FK/constraint rancangan | 1A-1E | NEEDS VALIDATION - tarif TD-11 dan komisi TD-15. |
| `LP:NFR-12` / `PRD_S:Â§9 (tanpa NFR ID audit khusus)`; TP Â§17.2 | Audit transaksi/perubahan penting | AC-A09, AC-I05 sesuai lingkup | Admin audit action | Endpoint mutasi dengan audit | `audit_logs` Proposed | 0-1E | PARTIALLY MAPPED - retensi/immutability dan penerapan TD-16. |
| `LP:NFR-13` / `PRD_S:NFR-08 (maintainability)`; TP Â§17.2 | Maintainability, REST docs, version control; PRD_S:NFR-08 maintainability | AC-I01 sebagian | Semua dokumen desain | API spec tersedia | Schema/migrasi tercatat | 0-1E | PARTIALLY MAPPED - draft tersedia; build/CI/repo perlu bukti. |

Rujukan desain merujuk layar/screen ID di file aktor: `DESIGN_PELANGGAN.md` Â§24-25, `DESIGN_DRIVER.md` Â§N, `DESIGN_ADMIN.md` Â§N, dan `DESIGN_MANAGER.md` Â§P. Untuk endpoint gunakan `API_SPECIFICATION.md` Â§L dan untuk entitas gunakan `DATABASE.md` Â§Â§F-J/O. Requirement `LP:` dirujuk ke rekonsiliasi `TECHNICAL_PLAN.md` Â§Â§17.1-17.2. Status ini menilai kelengkapan dokumentasi, bukan implementasi.
## 5. Strategi pengujian dan pemetaan acceptance

Pengujian dilakukan berlapis dan setiap hasil diberi versi build/commit, environment, data uji, langkah reproduksi, hasil aktual, dan kaitan ke ID AC/FR/NFR. AC dalam PRD adalah baseline yang dipilih, tetapi PRD masih berstatus draft; status baseline tidak menutup keputusan TBD. Jangan membuat ID AC baru atas nama PRD.

| Jenis | Fokus dan bukti | Kaitan kebutuhan |
|---|---|---|
| **Unit** | Aturan validasi, kalkulasi hanya setelah formula disahkan, transisi state, role/ownership guard, normalisasi/error mapping, idempotensi. | AC yang terkait tiap FR; `PRD_S:NFR-04`, `NFR-07`, `NFR-09`; `LP:NFR-05`. |
| **Integration** | Backendâ€“MySQL, transaksi atomik order/offer/payment, storage dokumen privat, worker timeout, adapter peta/OTP/notifikasi sesuai provider yang disetujui. | `AC-P07`, `AC-I01`â€“`I03`, `AC-I07`; `PRD_S:NFR-07`, `NFR-09`, `NFR-12`. |
| **API/contract** | Request/response/error, autentikasi, permission, ownership, pagination, validasi, retry, concurrency, gated endpoint. Ikuti checklist API; tidak mengaktifkan endpoint TBD. | `AC-P*`, `AC-D*`, `AC-A*`, `AC-M*`, `AC-I02`â€“`I05`; endpoint `EP-*` yang terkait. |
| **Database** | Migrasi naik/turun sesuai kebijakan, constraint/FK/index, transaksi, isolasi data, duplikasi, concurrency, konsistensi status order/payment, backup dan restore. | `AC-P07`, `AC-I01`, `AC-I03`; `PRD_S:NFR-07`, `NFR-09`, `NFR-10`; tabel `DATABASE.md`. |
| **UI** | Alur per aktor, validasi input, loading/empty/error/offline, permission di layar, aksesibilitas dan kecocokan desain; konfirmasi tidak ada tombol palsu. | AC per aplikasi; `PRD_S:NFR-05`, `NFR-06`, `NFR-11`; `DESIGN_*`. |
| **End-to-end** | Registrasi/verifikasi â†’ Pelanggan membuat order â†’ matching â†’ Driver menerima â†’ lokasi/status perjalanan â†’ selesai â†’ status pembayaran/riwayat â†’ tampilan Admin dan Manajer sesuai hak. Uji skenario alternatif flowchart, retry dan putus jaringan. | `AC-I01`â€“`I07`, `AC-P06`â€“`P15`, `AC-D04`â€“`D10`, `AC-A03`â€“`A07`, `AC-M02`â€“`M07`. |
| **UAT** | Pemilik/representatif aktor memeriksa proses bisnis dan keluaran terhadap AC, termasuk status yang belum tersedia dan tindakan yang dibatasi. Rekam persetujuan/penolakan dan defect. | Seluruh AC MVP yang disepakati; laporan Bab III dan flowchart adalah konteks proses, bukan ID acceptance pengganti. |
| **Regression** | Jalankan ulang suite terdampak setiap perubahan kode/skema/kontrak; fokus pada alur pemesanan, race condition, role, status pembayaran dan laporan. | ID AC terdampak dan `AC-I01`â€“`I07`; jangan memperlakukan kelulusan lama sebagai bukti build baru. |

**Pemetaan penting:** `AC-P13`, `AC-D10`, `AC-A06`, `AC-I03` memerlukan pemisahan status pembayaran dari perjalanan. Konfirmasi Tunai hanya mengikuti keputusan `TD-14`. `AC-D09`, `AC-M03` dan bagian finansial laporan Manajer mengikuti `TD-15`. `AC-P05` mengikuti tarif backend `TD-11`. `AC-P11` adalah Bantuan; jangan menganggapnya acceptance pengajuan keluhan. `AC-I07` bergantung pada kanal notifikasi yang ditetapkan (`TD-18`). Target kapasitas 1.000 pengguna pada `PRD_S:NFR-02` belum punya definisi beban final (`TD-33`), sehingga profil load test perlu persetujuan lebih dahulu.

## 6. Persiapan integrasi dan deployment

1. **Environment:** pisahkan local/development, integration/test, staging/UAT, dan production; simpan konfigurasi per environment dan rahasia di secret store yang sesuai. Jangan gunakan data pelanggan produksi pada test.
2. **Database:** semua perubahan melalui migrasi berversi dan ditinjau; uji migrasi pada salinan bersih serta upgrade; tetapkan backup, retensi, restore drill, RPO/RTO dan frekuensi sesuai keputusan `TD-19` sebelum rilis.
3. **API dan klien:** versi kontrak yang dipakai tiap build dicatat; perubahan skema/API dibuat kompatibel atau dirilis berkoordinasi; konfigurasi URL API dan izin lokasi tidak ditanam sebagai rahasia di klien.
4. **Keamanan:** TLS, hashing kredensial, validasi server, rate limiting, least privilege/default-deny, audit perubahan sensitif, penyimpanan dokumen privat, pengendalian PII dan strategi sesi sesuai keputusan; lakukan review keamanan dan uji akses negatif sebelum release gate.
5. **Build dan distribusi:** buat artefak Android untuk Pelanggan/Driver dan build web Admin/Manajer yang dapat direproduksi; catat versi, konfigurasi dan hasil pipeline. Target store, domain, hosting, signing, proses rollback dan observability produksi harus disepakati; jangan menganggap tersedia tanpa konfigurasi.
6. **Operasi:** siapkan log terstruktur, metrik/error monitoring, health check, prosedur insiden dan rollback. Target uptime, alert, kapasitas, jadwal backup dan dukungan browser/perangkat mengikuti keputusan `TD-19`, `TD-20`, `TD-24`, `TD-33`.
7. **Gate rilis:** checklist harus memisahkan implementasi, hasil uji, keputusan bisnis, dan kesiapan operasional. Rilis terbatas hanya setelah pemilik menyetujui scope dan seluruh blocker yang berkaitan ditutup. `TD-14`/`TD-15` tidak boleh dianggap selesai hanya karena endpoint atau layar sudah diimplementasikan.

## 7. Konflik, keterbatasan sumber, dan keputusan TBD

### Konflik/ketidaksesuaian yang perlu dipelihara

| Topik | Temuan | Dampak/rencana penanganan |
|---|---|---|
| Sumber ID | Nomor FR/NFR pada laporan dan `PRD_S` tidak selalu satu makna; `D-*` pada PRD dan `DP` juga namespace berbeda. `AC-P11` adalah Bantuan; `AC-A07` adalah penanganan keluhan Admin; belum ada AC penerimaan pengajuan keluhan. | Gunakan prefix sumber; pertahankan `LP:*` dan `PRD_S:*` terpisah. Klarifikasi keluhan (`TD-21`) sebelum menganggapnya diterima melalui UI. |
| Scope layanan | CR-001 menetapkan empat layanan resmi dan Promo; keputusan Tunai Ojek/Mobil lama dipertahankan. | Empat layanan/Promo berada dalam scope produk; fase rilis dan operasi yang belum diputuskan tetap TBD. |
| Selesai vs lunas | Alur perjalanan `COMPLETED` terpisah dari pembayaran `PAID`. | Pertahankan pemisahan status; konfirmasi aktor/bukti/sengketa Tunai menunggu `TD-14`. |
| Pendapatan | Formula komisi, pembulatan dan pendapatan bersih belum disahkan. | Jangan tampilkan angka final atau menghitung ulang di klien sebelum `TD-15`. |
| Admin/Manajer | Laporan akademik menyebut kewenangan manajemen menentukan kebijakan; spesifikasi menetapkan Manajer read-only default dan hak tertentu belum disetujui. | Terapkan read-only/default-deny; hak edit/ekspor mengikuti `TD-10`/`TD-29`. |
| Bantuan/keluhan | `AC-P11` untuk Bantuan tidak sama dengan pengajuan keluhan; cakupan Driver juga TBD. | Pisahkan saluran Bantuan dan modul keluhan; konfirmasi lingkup melalui `TD-21` sebelum UI/API terkait diaktifkan. |
| Pengelolaan layanan | PRD_S:AC-A10 menyebut tambah, ubah, dan nonaktifkan layanan/tarif, sedangkan kontrak API yang ditemukan hanya mendefinisikan PATCH untuk layanan/tarif; Technical Plan mencatat endpoint tambah layanan belum disetujui. | Jangan membuat endpoint tambah baru diam-diam. Kunci perilaku AC-A10 melalui revisi kontrak/API dan otorisasi sebelum pekerjaan terkait dinyatakan lengkap. |
| Status dokumen desain | `DESIGN_DRIVER.md` v0.3, `DESIGN_ADMIN.md` v0.2 dan `DESIGN_MANAGER.md` v0.2 tersedia sebagai draft; belum disetujui/final. | Review draft dan pertahankan statusnya sebagai draft sampai disetujui; `TD-35` tetap berlaku. |
| Ketersediaan dokumen DB/API | `DATABASE.md` dan `API_SPECIFICATION.md` draft v0.2; bukan dokumen yang disetujui atau bukti implementasi. | Gunakan sebagai kontrak rancangan, audit Proposed/TBD dan sinkronkan Technical Plan. Jangan menganggap draft sebagai persetujuan produksi. |
| Rencana vs implementasi | Technical Plan menyatakan implementasi kode belum dilakukan; repository berisi kerangka aplikasi. | Rencana ini tetap `Planned`; keberadaan skeleton atau spesifikasi tidak membuktikan fitur selesai. |

### Catatan tindak lanjut audit dokumentasi

Tabel ini mencatat perlakuan atas temuan audit terdahulu. **Mitigasi dokumentasi bukan persetujuan keputusan dan bukan bukti implementasi.** Keputusan berstatus `TBD` dipertahankan; tidak ada nilai tarif, alur pembayaran, formula komisi, aturan kendaraan/lokasi, permission, ataupun scope produk yang ditetapkan melalui rencana ini.

| ID audit | Perubahan/pengamanan dokumentasi | Status setelah revisi |
|---|---|---|
| B-01 | Baseline `PRD_S` dicatat sebagai pilihan baseline acceptance saja; status Draft dan kebutuhan persetujuan formal dipertahankan pada PRD/Technical Plan/Implementation Plan. | **Belum terselesaikan:** persetujuan produk belum tercatat. |
| B-02 | `TD-11` tetap gate tarif; endpoint estimasi/pemesanan nyata dan acceptance terkait tidak boleh dianggap siap tanpa keputusan. | **Belum terselesaikan:** keputusan tarif belum ada. |
| B-03 | `TD-14` tetap gate; `COMPLETED` tidak menyiratkan `PAID`, dan endpoint konfirmasi tetap nonaktif. | **Belum terselesaikan:** mekanisme Tunai belum diputuskan. |
| B-04 | `TD-15` tetap gate; komisi dan pendapatan final tidak dihitung/disajikan sampai disetujui. | **Belum terselesaikan:** formula belum ada. |
| B-05 | Tahap 1B tidak dapat menutup Online/matching/tracking produksi sebelum `TD-36` dan `TD-37` diputuskan; aturan belum dipilih. | **Belum terselesaikan:** keputusan kendaraan/lokasi belum ada. |
| B-06 | PRD, Technical Plan, API, desain dan traceability membedakan Bantuan (`AC-P11`), pengajuan keluhan yang belum punya AC, dan tindak lanjut Admin (`AC-A07`); tidak ada pemetaan yang diklaim final. | **Belum terselesaikan:** acceptance dan cakupan keluhan menunggu `TD-21`/`PRD_S:D-24`. |
| W-01 | Gap `AC-A10` vs API Admin (baca/buat vs PATCH yang tersedia) dicatat pada API Â§M.2, Design Admin Â§I/P, Technical Plan crosswalk, dan register ini; endpoint baru tidak diasumsikan. | **Belum terselesaikan:** pemilik produk perlu mengonfirmasi cakupan, kemudian kontrak diselaraskan. |
| W-02 | Definisi KPI dan struktur report Manajer tetap gated `TD-23`; field yang belum tersedia tidak boleh dianggap kontrak final. | **Belum terselesaikan:** definisi dan schema belum disetujui. |
| W-03 | Kebutuhan lockout berulang dicatat terpisah dari mekanisme penyimpanan yang belum dipilih; DB tidak diasumsikan punya state lockout final. | **Belum terselesaikan:** strategi store dan kebijakan belum ditetapkan. |
| W-04 | `FR-22`/`EP-ADM-013`/`activity_flags` dipertahankan nonaktif dan TBD; tidak dimasukkan sebagai fitur implementasi yang disetujui. | **Belum terselesaikan:** scope dan sinyal belum diputuskan. |
| W-05 | Keputusan teknis lain tetap pada register `TD-*`; setiap fase harus menghentikan hanya pekerjaan yang benar-benar bergantung pada keputusan tersebut. | **Belum terselesaikan:** register berisi keputusan terbuka. |
| W-06 | Prinsip Manajer read-only dan Admin default-deny dipertahankan; hak granular/ekspor tidak diasumsikan dari desain UI. | **Belum terselesaikan:** matriks izin formal belum disahkan. |
| W-07 | Database v0.2 tetap Draft; tabel/field Proposed tidak diperlakukan sebagai DDL final atau migrasi yang telah dijalankan. | **Belum terselesaikan:** validasi DDL/migrasi belum dilakukan. |
| W-08 | Contoh response API dinyatakan sebagai ilustrasi kontrak, bukan data produksi/fixture faktual; dilarang memakai nilai contoh sebagai statistik nyata. | **Diperbaiki dalam dokumentasi;** tetap perlu pemeriksaan fixture/demo saat implementasi. |
| W-09 | Crosswalk memakai namespace ID sumber dan status `NEEDS VALIDATION`/`NOT MAPPED` bila bukti pemetaan tidak tersedia. | **Belum terselesaikan:** crosswalk belum menghasilkan pemetaan penuh yang tervalidasi. |

### Keputusan TBD yang dapat memblokir pekerjaan atau rilis

| ID sumber | Keputusan/efek | Tahap terdampak |
|---|---|---|
| `TD-05` | Prefix/envelope dan konsistensi kontrak API. | 0, semua integrasi. |
| `TD-07` | Provider peta, geocoding, rute dan ETA. | 1A, 1B, 1E. |
| `TD-08`, `TD-09` | Identitas/OTP, sesi dan keamanan klien. | 0â€“1D; autentikasi tidak dapat dikunci. |
| `TD-10`, `TD-29` | Permission Admin/Manajer, MFA, ekspor dan hak edit. | 0, 1C, 1D, release. |
| `TD-11` | Tarif, rincian, pembulatan dan masa berlaku estimasi. | 1A dan setiap rilis harga/pesanan nyata. |
| `TD-12`, `TD-13` | Matching, timeout, event kedatangan, pembatalan/biaya. | 1A, 1B, 1E. |
| `TD-14` | Aktor, waktu, bukti dan sengketa konfirmasi pembayaran Tunai. `COMPLETED` tidak berarti `PAID`. | 1B, 1C, 1D, 1E; release gate MVP finansial. |
| `TD-15` | Formula komisi dan pendapatan bersih Driver. | 1B, 1D, 1E; release gate MVP finansial. |
| `TD-16`, `TD-17` | Persetujuan tabel Proposed dan keputusan ORM/migrasi. | 0 dan seluruh backend. |
| `TD-18`, `TD-22` | Kanal notifikasi; Bantuan, nomor darurat dan konfigurasi. | 1Aâ€“1D. |
| `TD-19`, `TD-20`, `TD-24` | Backup/retensi/RPO-RTO, target platform, SLO/performa. | 0, 1E, release. |
| TD-21 | Rating dan keluhan mengikuti keputusan lama; Promo menjadi fitur resmi CR-001. | Jangan menempatkan Promo di Fase 2 sebagai keputusan; aturan Promo, kuota, limit dan fase aktivasi tetap CR001-TBD-07/10. |
| `TD-23` | Definisi KPI, zona waktu/periode, struktur agregat Manajer. | 1D dan UAT laporan. |
| `TD-27`, `TD-28`, `TD-37` | Penyimpanan privat dokumen, retensi dan lifecycle lokasi. | 1B, 1C, privasi dan release. |
| `TD-31` | Baseline acceptance telah dipilih, tetapi PRD masih berstatus draft; penerimaan produk formal tetap perlu dicatat sesuai tata kelola proyek. | 0 dan UAT. |
| `TD-32`, `TD-33` | Cakupan pemantauan aktivitas mencurigakan dan definisi uji kapasitas. | 1C (fitur gated), 1E. |
| `TD-34` | Non-tunai terkonfirmasi tidak aktif di MVP; aktivasi gateway pada Fase 2 belum diputuskan. | Tahap 2 saja setelah persetujuan. |
| `TD-35`, `TD-36` | Pengesahan desain aplikasi serta aturan kendaraan aktif/terverifikasi. | 0, 1Bâ€“1D. |

## 8. Daftar dokumen acuan yang diperiksa

- `documentation/Laporan Project.docx` â€” laporan akademik; Bab III dan flowchart dipakai untuk urutan alur bisnis dan skenario alternatif. Tidak membuat flowchart baru.
- `documentation/PRD_SistemTransportasiOnline.md` â€” versi 1.1.4, draft untuk validasi produk; dipakai sebagai baseline AC berdasarkan `TD-31`.
- `documentation/TECHNICAL_PLAN.md` â€” versi 0.9; arsitektur, modul, urutan delivery, keputusan teknis, release blocker dan crosswalk.
- `documentation/DATABASE.md` â€” versi 0.2 draft; tabel, relasi, Proposed/TBD, migrasi dan status data.
- `documentation/API_SPECIFICATION.md` â€” versi 0.2 draft; kontrak endpoint, traceability, gate dan checklist API.
- `documentation/DESIGN_PELANGGAN.md` â€” versi 3.3.0; UI/UX Pelanggan dan register keputusan terkait.
- `documentation/DESIGN_DRIVER.md` â€” versi 0.3 draft; UI/UX Driver dan keterkaitan API/DB.
- `documentation/DESIGN_ADMIN.md` â€” versi 0.2 draft; UI/UX Admin dan permission.
- `documentation/DESIGN_MANAGER.md` â€” versi 0.2 draft; laporan read-only.
- `documentation/DESIGN_PELANGGAN.md` â€” versi 3.4.0; identitas visual bersama dan UI/UX Pelanggan.
- `documentation/DESIGN_MANAGER.md` â€” versi 0.1 draft; UI/UX Manajer read-only dan gate laporan.

Sebelum implementasi dimulai, validasi keputusan yang menahan modul pada Â§7, status draft seluruh spesifikasi, konflik keluhan/Bantuan, permission, tarif, pelunasan Tunai, formula pendapatan, serta kebijakan penyimpanan dan lokasi. Tahap yang tidak bergantung pada keputusan tertentu dapat dikerjakan hanya dalam batas kontrak yang sudah disetujui.

## 9. Revisi CR-001 ? Urutan Implementasi dan Dependensi

Versi 0.2 ? 6 Desember 2026. Urutan berikut adalah urutan engineering, bukan keputusan fase rilis produk. Status tugas tetap Planned sampai implementasi serta bukti uji tersedia.

### 9.1 Urutan kerja

1. **Kontrak dan keputusan:** setujui CR001-TBD yang memblokir tiap layanan; review PRD, flowchart, use case, API, ERD, role/permission, klasifikasi data, dan rencana uji.
2. **Database/backend foundation:** validasi MySQL/constraint; siapkan katalog empat code; buat migrasi setelah persetujuan skema; auth/RBAC, audit, idempotency, error envelope dan observability.
3. **Domain order:** pertahankan ride Ojek/Mobil; implementasikan food catalog/order dan delivery order hanya setelah merchant, harga, vehicle, item policy, state, cancellation/refund ditetapkan. Promo engine setelah rule dan ledger disahkan.
4. **Pelanggan Flutter:** identitas Playful & Expressive global; katalog empat layanan, Promo, state loading/empty/error/offline, alur layanan dan aksesibilitas. Hubungkan ke API; jangan memakai harga/Promo fake.
5. **Driver Flutter:** offer/task cards untuk layanan aktif; capability validation server; tracking/status sesuai event API; tindakan per layanan setelah state disetujui.
6. **Admin React:** katalog/operasi yang diizinkan, Promo management, merchant/menu visibility, audit. Mutasi default-deny.
7. **Manajer React:** laporan empat layanan dan redemption bersyarat data; read-only, agregat, KPI tervalidasi.
8. **Integrasi dan rilis:** contract tests, DB integration, idempotency/concurrency/quota, RBAC/ownership, privacy, accessibility, failure/offline, regresi, UAT per service dan release gates.

### 9.2 Matriks dependensi

| Domain | Backend/DB | Flutter Pelanggan | Flutter Driver | Admin React | Manager React | Gate |
|---|---|---|---|---|---|---|
| Katalog layanan | services empat code + availability API | Beranda/katalog | label order/riwayat | availability/operasi | filter | fase release TBD |
| Ojek/Mobil | pertahankan API/DB dan keputusan lama | alur ride | offer/trip | monitor | analitik | tarif, matching, payment gates lama |
| Makanan | merchants/menu_items/food_orders/items | katalog/cart/checkout | offer/task | merchant/menu/order view | transaksi | CR001-TBD-01,02,05,06,08,09,10,11 |
| Kirim | shipment_details/quote/order | form/track | capability/task | antrean/detail | transaksi | CR001-TBD-02..06,08..11 |
| Promo | promos/redemptions/validate/audit | list/detail/checkout | read-only bila relevan | create/edit/publish | aggregate | CR001-TBD-07,08,10 |
| SPK SAW | modul/skema/API terpisah | tidak diasumsikan | tidak mengubah matching order | hak kelola mengikuti aturan | tidak diasumsikan | kriteria/akses sesuai keputusan atau TBD |

### 9.3 Pengujian penerimaan tambahan

- Katalog menampilkan empat kode resmi dan availability backend.
- Harga, diskon dan redemption diverifikasi server-side; retry tidak menggandakan order/redemption.
- Merchant/menu yang tidak aktif/tidak terkonfigurasi tidak dapat dipesan.
- Kirim ditolak aman bila policy barang, kendaraan atau quote belum tersedia.
- Promo berlaku hanya pada transaksi yang lolos rule; kuota concurrency, expiry, cancel/refund mengikuti rule.
- Role Admin, Manajer read-only, ownership, assigned Driver, audit log dan minimisasi data diuji.
- Semua layar Pelanggan memakai identitas visual global serta uji accessibility/mobile reflow.
- Dashboard tidak menampilkan data simulasi sebagai produksi dan menyebut data unavailable.

### 9.4 Catatan artefak

PRD.md yang dirujuk dokumen lama tidak ditemukan. PRD kanonis aktif adalah PRD_SistemTransportasiOnline.md v1.2.0; v1.1.4 adalah baseline historis pra-CR-001. Flowchart.md tidak ada di working tree dan versi HEAD kosong; file dipulihkan dengan diagram CR-001. Use case diagram sebelumnya tidak ditemukan dan dibuat sebagai artefak baru.

### 9.5 Traceability requirement CR-001

| Requirement | Use Case | Flowchart | UI/UX | Database | API | Acceptance | Implementasi |
|---|---|---|---|---|---|---|---|
| `PRD_S:FR-25` | UC1, UC12, UC15 | Katalog | Pelanggan Â§29.2; Driver/Admin/Manajer scope | `services` existing; availability mapping gated | `EP-PRC-001` | `AC-P16` | Fondasi katalog; aktivasi TBD-10 |
| `PRD_S:FR-26` | UC3, UC7, UC13, UC17 | Makanan | Pelanggan Â§29.3; Driver gated; Admin/Manajer sesuai izin | merchant/menu/order Proposed | `EP-CAT-001/002`, `EP-FOD-001/002` Proposed | `AC-P17`, `AC-D12` | TBD-01/02/05/06/08/09/10/11 |
| `PRD_S:FR-27` | UC4, UC7â€“UC9, UC17 | Kirim | Pelanggan Â§29.4; Driver gated | `shipment_details` Proposed | `EP-DEL-001/002` Proposed | `AC-P18`, `AC-D13` | TBD-02/03/04/05/06/08/09/10/11 |
| `PRD_S:FR-28` | UC5, UC11, UC17 | Pengelolaan/penggunaan Promo | Pelanggan Â§29.5; Admin CR-001; Manajer read-only | `promos` existing; redemption Proposed | Promo Admin/Pelanggan Bagian P, Proposed/gated | `AC-A12`, `AC-P19`, `AC-I08` | TBD-07/08/10 |
| `PRD_S:FR-29` | UC14â€“UC16 | Admin/Manajer | Manajer MGR-002/003 | `orders`, `payments`, `services` existing | `EP-MGR-001/002` | `AC-M09` | Setelah KPI dan sumber data disahkan |
| `PRD_S:FR-30` | UC16â€“UC17 | Promo/laporan | Manajer read-only | ledger redemption Proposed | `EP-MGR-PRO-001` Proposed | `AC-M10` | TBD-07/08; gated |
| `PRD_S:FR-31` | UC18 | Modul tersendiri, di luar flow order | Admin/Manajer hanya bila hak lama disahkan | Tidak membuat skema baru | Tidak membuat endpoint baru | `AC-A14` | SPK SAW terpisah; kriteria/bobot/sumber/periode/akses dari sumber lama atau TBD |

ID lama dipertahankan. FR-25â€¦31 melanjutkan urutan PRD; status Proposed/TBD bukan persetujuan desain atau implementasi.

## Riwayat Revisi

| Versi | Tanggal | Perubahan |
|---|---|---|
| 0.2 | 6 Desember 2026 | Menyusun dependensi empat layanan, Promo, empat klien, backend/DB/API, QA dan release gate tanpa mengasumsikan fase aktivasi. |


