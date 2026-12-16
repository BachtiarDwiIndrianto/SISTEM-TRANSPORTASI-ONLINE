# Panduan Keputusan Owner Phase 7D

**Project:** OJEK ONLINE  
**Tanggal:** 14 Desember 2026  
**Tujuan:** Membantu Owner meninjau keputusan D-01 sampai D-05  
**Status keputusan:** Semua **PENDING**  
**Phase 7D:** **NOT STARTED — NOT AUTHORIZED**  
**Gate TD-08 / TD-09:** **IMPLEMENTATION BLOCKED**

## Ringkasan singkat

Panduan ini menjelaskan lima hal yang perlu diputuskan Owner sebelum pekerjaan autentikasi dapat direncanakan lebih lanjut. Dokumen tidak memilih jawaban untuk Owner.

Beberapa aturan sudah disetujui secara konseptual, seperti pendaftaran yang meminta nomor HP dan email, OTP dengan cooldown produksi 60 detik, dan Manager yang Read-Only. Namun, kode autentikasi yang ditemukan sebagian masih berupa scaffold yang digate, sebagian lain dapat menjalankan pemeriksaan token/izin jika dipanggil. Keberadaan kode tidak sama dengan izin mengaktifkan autentikasi.

## Acuan yang diperiksa

- `PHASE_7C_REVIEW_DECISION_RESOLUTION_REPORT.md` — Revision 9, sumber keputusan Owner.
- `PHASE_7D_05_OWNER_DECISION_RESOLUTION_PACKAGE.md` — bukti dan lima keputusan yang menunggu Owner.
- `PHASE_7D_04_AUTH_SCAFFOLD_RECONCILIATION_AUDIT.md` — hasil pemeriksaan statis artefak. Instruksi menyebut nama `PHASE_7D_04_AUTHENTICATION_SCAFFOLD_RECONCILIATION_AUDIT.md`, tetapi file aktual yang ada adalah `PHASE_7D_04_AUTH_SCAFFOLD_RECONCILIATION_AUDIT.md`.
- `PHASE_7D_01_IDENTITY_OTP_DECISION_PACKAGE.md`, `PHASE_7D_02_OWNER_DECISION_REVIEW.md`, dan `PHASE_7D_03_IDENTITY_OTP_TECHNICAL_DESIGN_BLUEPRINT.md` — konteks keputusan dan desain; rekomendasi di dalamnya bukan persetujuan Owner.

## Kebijakan yang sudah disetujui

Ringkasan ini mengikuti Revision 9:

- Pendaftaran publik Customer dan Driver meminta nomor HP **dan** email.
- Pendaftaran dapat selesai setelah salah satu identitas berhasil diverifikasi; identitas lainnya tetap belum terverifikasi.
- Login dan pengiriman OTP menggunakan identitas yang terverifikasi dan tersedia.
- Password + OTP merupakan kebijakan konseptual untuk Customer, Driver, Admin, dan Manager.
- OTP berlaku 5 menit, maksimal 5 percobaan, hanya dapat dipakai sekali; OTP baru membatalkan OTP sebelumnya untuk proses yang sama.
- Cooldown resend produksi adalah 60 detik. Batas per identitas adalah 5 permintaan per jam dan 10 per 24 jam. Batas tambahan per akun dan sumber masih belum diputuskan.
- Kanal SMS, WhatsApp, dan email disetujui secara konseptual. Provider dan integrasi produksi belum dipilih atau diaktifkan.
- Manager tetap Read-Only.
- Kebijakan konseptual tidak menyetujui schema, DDL, migration, endpoint, token/session runtime, provider, atau implementasi.

## D-01 — Status auth scaffold

### 1. Apa masalahnya?

**Auth scaffold** adalah kerangka kode autentikasi: bagian awal yang menyiapkan rute, pemeriksaan token, pembatasan peran, atau pengujian, tetapi belum tentu membentuk sistem siap pakai.

Audit menemukan antara lain:

- `auth.routes.js`: rute pendaftaran, OTP, sesi, dan reset sandi. Aksi fitur berakhir pada handler 501 yang menyatakan fitur masih digate. Rute ini terpasang pada aplikasi.
- `authenticate.js` dan `jwt.js`: kode dapat memeriksa tanda tangan JWT bila access secret tersedia. Ini adalah perilaku yang bisa dijalankan, bukan sekadar diagram.
- `authorize.js`: terdapat pemeriksaan role, pembatasan Manager Read-Only, pemeriksaan Driver, dan default-deny untuk izin.
- `app.js` dan `server.js`: aplikasi memasang router; entry point server dapat mulai mendengarkan jika dijalankan.
- `authAndRbac.test.js` dan `securityReview.test.js`: berisi test yang dapat menjalankan middleware dan server lokal jika test dijalankan. Audit tidak menjalankannya.

Sebagian tindakan autentikasi tetap digate, dan adapter OTP serta database yang diperiksa bersifat stub fail-closed. Namun, middleware JWT/RBAC memiliki perilaku fungsional apabila dipanggil. Audit tidak membuktikan server sedang berjalan atau autentikasi telah aktif.

### 2. Kenapa Owner perlu memutuskan?

Phase 7D belum diizinkan. Selain itu, file berstatus untracked tidak menunjukkan siapa pembuatnya atau kapan tepatnya dibuat. Owner perlu menetapkan apakah scaffold boleh dipertahankan dan dalam batas apa, atau apakah asal-usul dan cakupannya perlu diperiksa lebih lanjut.

### 3–4. Pilihan, kelebihan, dan kekurangan

| Pilihan | Kelebihan | Kekurangan / risiko |
|---|---|---|
| A. Pertahankan apa adanya sebagai scaffold non-produksi yang tetap digate | Tidak mengubah worktree; handler yang digate tetap memberi respons tidak aktif; menjadi bahan desain berikutnya. | Kode middleware tetap dapat dijalankan jika dipanggil. Perlu batas tegas: tidak menjalankan server/test, tidak memberi secret produksi, tidak mengaktifkan layanan, dan semua ketidaksesuaian harus diselesaikan sebelum pemakaian. Ini tidak menyetujui desain JWT/session. |
| B. Minta pemeriksaan teknis dan asal-usul terpisah sebelum menentukan status | Memberi gambaran lebih jelas tentang tujuan dan batas tiap file. | Asal pembuat/tanggal mungkin tidak dapat dibuktikan dari Git karena file untracked; keputusan tertunda. Pemeriksaan ini tidak boleh otomatis mengubah file. |
| C. Tunda keputusan dan biarkan file pada kondisi saat ini | Tidak membuat asumsi dan tidak mengubah file. | Status dan izin penggunaan tetap tidak jelas; file tidak boleh dianggap disetujui untuk aktivasi. |

### 5. Dampak terhadap OJEK ONLINE

Pilihan A mempertahankan bahan kerja tetapi tidak mengizinkan login, OTP, sesi, atau hak akses berjalan sebagai fitur proyek. Pilihan B menunda penetapan status sampai ada bukti tambahan. Pilihan C mempertahankan ketidakpastian dan tidak mengubah batas implementasi.

### 6. Risiko keamanan dan operasional

Jika kode dijalankan dengan secret atau dipasang pada route aktif, pemeriksaan JWT dan authorization dapat memengaruhi akses. Callback pencabutan sesi default yang ditemukan selalu mengembalikan `false`, sehingga belum menjadi mekanisme pencabutan sesi persisten yang disetujui. Test dapat membuat server lokal bila dijalankan. Tidak ada risiko aktivasi yang dibuktikan audit ini karena server/test tidak dijalankan.

### 7. Rekomendasi teknis — bukan persetujuan Owner

Jika Owner memilih mempertahankan scaffold, catat izin secara terbatas sebagai “tetap tidak berubah, gated, non-produksi”. Minta pemeriksaan Security/Backend terhadap rute dan middleware sebelum pemakaian di masa depan. Jangan memberi secret produksi atau menjalankan server/test atas dasar pilihan tersebut saja.

### 8–9. Pertanyaan dan keputusan Owner

Apakah scaffold boleh dipertahankan tanpa perubahan, hanya sebagai bahan non-produksi yang tetap digate? Apakah perlu pemeriksaan provenance terpisah? Syarat apa yang Owner tetapkan?

**Keputusan Owner: PENDING.** Pilihan dan alasan: ______________________________________

## D-02 — Verifikasi identitas awal

### 1. Apa masalahnya?

Pendaftaran meminta nomor HP dan email. Pendaftaran selesai setelah salah satunya diverifikasi, dan identitas lain tetap belum terverifikasi. Tetapi verifikasi awal harus membuktikan kendali atas nomor/email yang belum berstatus `verified`, sementara aturan pengiriman OTP menyebut tujuan harus terverifikasi dan tersedia. Dokumen Revision 9 belum menjelaskan pengecualian atau cara memulai pembuktian pertama. Ini adalah ambiguitas, bukan izin membuat pengecualian.

### 2. Kenapa Owner perlu memutuskan?

Tanpa aturan awal yang jelas, sistem bisa menemui jalan buntu (tidak dapat mengirim tantangan untuk membuktikan identitas pertama) atau berisiko mengirim OTP ke tujuan yang seharusnya belum boleh dipakai. Keputusan juga menentukan apakah pendaftaran dapat diselesaikan dan bagaimana batas penyalahgunaan diterapkan.

### 3–4. Pilihan, kelebihan, dan kekurangan

| Pilihan | Cara kerja | Kelebihan | Kekurangan / risiko |
|---|---|---|---|
| A. Tantangan khusus untuk verifikasi pendaftaran | Izinkan tantangan khusus untuk membuktikan kendali atas nomor/email yang baru dimasukkan. Identitas tetap belum terverifikasi sampai tantangan berhasil; setelah itu baru dapat dipakai untuk login sesuai policy. | Menyediakan cara memulai verifikasi dan tetap menjaga status tiap identitas. Tujuan “pembuktian awal” dapat dibedakan dari OTP login. | Owner harus menyetujui pengecualian tujuan ini dan menentukan bagaimana limit identitas, akun, dan sumber berlaku. Tanpa batas jelas, pihak lain dapat menyalahgunakannya untuk spam atau enumerasi. |
| B. OTP hanya ke kanal yang sudah terverifikasi | Semua OTP hanya dikirim melalui kontak yang telah diverifikasi sebelumnya. | Mematuhi pembacaan ketat aturan tujuan terverifikasi; tidak mengirim OTP ke kontak yang belum terbukti. | Pengguna baru tanpa kontak terverifikasi tidak memiliki kanal untuk memulai proses. Pendaftaran dapat macet, kecuali ada jalur lain yang secara terpisah disetujui. |
| C. Metode pembuktian terpisah | Gunakan metode lain untuk membuktikan kendali/identitas sebelum status kontak menjadi verified. | Dapat menghindari OTP ke kontak yang belum diverifikasi. | Metode tersebut belum ada dalam Revision 9. Membutuhkan keputusan baru tentang bukti, privasi, keamanan, operasional, dan kapan identitas dianggap verified. |

### 5. Dampak terhadap OJEK ONLINE

Pilihan A memungkinkan alur pendaftaran berlanjut setelah salah satu kontak terbukti. Pilihan B dapat membuat pendaftaran pengguna baru tidak dapat dimulai. Pilihan C menambah langkah dan kebijakan baru. Pada semua pilihan, login tetap hanya boleh memakai identitas yang sudah diverifikasi.

Limit yang sudah disetujui adalah 5 permintaan per identitas per jam dan 10 per 24 jam, serta batas 5 percobaan per OTP. Limit tambahan per akun dan sumber masih TBD. Owner perlu menentukan bagaimana limit itu berlaku pada tantangan pembuktian awal.

### 6. Risiko keamanan dan operasional

Tanpa pembatasan, tantangan awal dapat digunakan untuk mengirim pesan tanpa izin atau menguji apakah sebuah nomor/email terdaftar. Sebaliknya, larangan mutlak ke kontak belum terverifikasi dapat menghalangi pendaftaran. Metode pembuktian lain membawa risiko penyimpanan data tambahan dan proses operasional baru.

### 7. Rekomendasi teknis — bukan persetujuan Owner

Putuskan secara eksplisit apakah OTP pembuktian awal merupakan tujuan terpisah dari OTP login. Jika ya, pertahankan identitas dalam status belum verified sampai bukti benar; tentukan kontrol penyalahgunaan dan pemisahan event. Jika tidak, Owner perlu menerima keterbatasan pendaftaran atau memilih metode lain.

### 8–9. Pertanyaan dan keputusan Owner

Apakah tujuan verifikasi awal boleh mengirim tantangan ke nomor/email calon yang belum verified? Jika tidak, metode apa yang membuktikan identitas pertama? Bagaimana cooldown dan limit berlaku pada setiap tujuan?

**Keputusan Owner: PENDING.** Pilihan A/B/C atau kebijakan lain dan alasan: ____________________

## D-03 — Simulasi OTP lokal

### 1. Apa masalahnya?

Simulasi lokal menampilkan atau memeriksa kode contoh di perangkat/aplikasi tanpa mengirim pesan. OTP sungguhan memerlukan provider dan mengirim pesan melalui SMS, WhatsApp, atau email. Audit menemukan Customer dan Driver mempunyai alur demo lokal dengan kode tetap. Customer melaporkan cooldown demo 30 detik. UI/repository menyatakan tidak ada SMS/WhatsApp/backend delivery.

### 2. Kenapa Owner perlu memutuskan?

Simulasi bisa berguna untuk demo tanpa biaya/provider. Namun kode tetap dan angka cooldown demo dapat disalahartikan sebagai policy produksi, atau tidak sengaja dibawa ke aplikasi operasional.

### 3–4. Pilihan, kelebihan, dan kekurangan

| Pilihan | Kelebihan | Kekurangan / risiko |
|---|---|---|
| A. Izinkan behavior sekarang hanya untuk demo lokal | Mendukung presentasi dan pengujian UI tanpa mengirim pesan atau memerlukan provider. | Harus dipisahkan dengan jelas dari produk nyata; kode tetap tidak memberikan keamanan OTP; angka 30 detik bukan cooldown produksi. |
| B. Tunda/pause demo OTP sampai boundary ditinjau | Mengurangi risiko demo disangka autentikasi sungguhan. | Mengurangi fungsi demo yang ada; perubahan atau penghentian memerlukan tugas terpisah dan otorisasi yang sesuai. |
| C. Tetap gunakan simulasi lokal dengan parameter demo yang disetujui terpisah | Tujuan demo menjadi eksplisit dan dapat dibedakan dari production policy. | Menambah aturan demo; tetap tidak menguji pengiriman provider dan tidak menetapkan nilai produksi. |

### 5. Dampak terhadap OJEK ONLINE

Menjaga simulasi lokal dapat membantu demonstrasi, tetapi tidak membuktikan verifikasi identitas, keamanan akun, atau pengiriman. Provider dan OTP produksi tetap tidak aktif pada seluruh pilihan ini.

### 6. Risiko keamanan dan operasional

Kode tetap yang terlihat di UI dapat membuat demo terasa seperti verifikasi sungguhan dan dapat terbawa ke implementasi. Cooldown Customer demo 30 detik berbeda dari cooldown produksi 60 detik yang sudah disetujui. Digit demo enam angka tidak menetapkan jumlah digit produksi; jumlah digit produksi tetap TBD.

### 7. Rekomendasi teknis — bukan persetujuan Owner

Jika dipertahankan, beri label DEMO/local yang jelas, jangan gunakan data atau provider nyata, dan pastikan demo value/cooldown tidak menjadi kontrak produksi atau kriteria penerimaan produksi. Jangan mengubah kode dalam tugas ini.

### 8–9. Pertanyaan dan keputusan Owner

Apakah simulasi OTP fixed-code dan cooldown Customer 30 detik boleh tetap digunakan hanya untuk demo lokal? Apa batas penggunaan dan pelabelan yang Owner kehendaki?

**Keputusan Owner: PENDING.** Pilihan dan alasan: ______________________________________

## D-04 — Batas JWT dan middleware

### 1. Apa masalahnya?

- **JWT** adalah token bertanda tangan yang dapat membawa klaim identitas/peran. Kode di repository dapat menandatangani atau memeriksa token.
- **Authentication middleware** memeriksa token yang datang bersama permintaan. Kode yang ditemukan dapat menerima token valid jika secret tersedia.
- **Authorization/RBAC** memutuskan apakah role/izin boleh melakukan tindakan tertentu. Kode yang ditemukan memuat pembatasan Manager GET/HEAD, guard Driver, dan default-deny izin.

Artinya, ada perilaku yang bisa dijalankan. Namun, itu tidak berarti keseluruhan sistem autentikasi siap. Rute fitur masih digate, belum ada desain sesi persisten yang disetujui, dan daftar izin/provisioning belum diputuskan. Callback revocation default yang ditemukan selalu menjawab `false`, sehingga tidak memeriksa daftar pencabutan sesi yang persisten.

### 2. Kenapa Owner perlu memutuskan?

Perlu batas jelas tentang apakah kode tersebut hanya boleh tetap sebagai scaffold atau boleh dipakai di sebagian konteks. Login policy empat role tidak menyetujui arsitektur token, session storage, provisioning Admin/Manager, granular permissions, atau MFA.

### 3–4. Pilihan, kelebihan, dan kekurangan

| Pilihan | Kelebihan | Kekurangan / risiko |
|---|---|---|
| A. Izinkan middleware hanya sebagai scaffold gated/non-produksi | Dapat mempertahankan pemeriksaan defensif tanpa mengklaim auth aktif. | Kode tetap executable bila dipanggil; harus membatasi secret, server, test, dan endpoint. Callback revocation default bukan pengganti mekanisme sesi. |
| B. Minta Security/Backend menilai komponen satu per satu | Owner dapat membedakan helper umum dari perilaku yang memerlukan gate tertentu. | Memerlukan waktu dan bukti tambahan; sampai selesai, batas pemakaian tetap pending. |
| C. Tunda semua pemakaian sampai gate dan desain selesai | Batas paling sederhana: tidak ada middleware autentikasi/otorisasi yang dipakai untuk fitur Phase 7D. | Tidak dapat mengandalkan scaffold sebagai kontrol runtime untuk fase yang belum disetujui; setiap perubahan tetap menunggu otorisasi. |

### 5. Dampak terhadap OJEK ONLINE

Semua pilihan mempertahankan TD-08/09/10/26/29 sesuai status saat ini. Pilihan A mengizinkan hanya keberadaan scaffold dalam kondisi terbatas, bukan menjalankan auth. Pilihan B menunda keputusan penggunaan. Pilihan C menahan pemakaian sampai desain dan gate selesai.

### 6. Risiko keamanan dan operasional

Jika token diterima tetapi pencabutan sesi tidak diperiksa secara persisten, token yang seharusnya dicabut dapat tetap diterima sampai mekanisme lain menolaknya. Permission default-deny mengurangi akses tanpa izin, tetapi tidak menyelesaikan siapa yang berhak memperoleh izin. Secret yang diberikan ke server dapat membuat middleware memproses token; karena itu keberadaan `JWT_ACCESS_SECRET` bukan persetujuan menjalankan sistem.

### 7. Rekomendasi teknis — bukan persetujuan Owner

Jangan aktifkan middleware untuk autentikasi produk sampai Security/Backend meninjau penerbitan/validasi token, sesi, pencabutan, dan batas secret, serta Owner menutup gate terkait. Pertahankan Manager Read-Only sebagai policy, namun jangan menyimpulkan guard yang ada menyelesaikan TD-29.

### 8–9. Pertanyaan dan keputusan Owner

Apakah JWT/RBAC scaffold boleh tetap ada dalam konteks tertentu? Apakah boleh digunakan di environment development/test, atau harus menunggu review tertentu? Apakah perilaku default revocation dapat diterima hanya sebagai scaffold yang tidak dipakai?

**Keputusan Owner: PENDING.** Pilihan/ruang lingkup dan alasan: ____________________

## D-05 — Koreksi kebijakan sebelum implementasi

### 1. Apa masalahnya?

Paket 7D-04 menemukan perbedaan antara aturan Owner dan validator/demo yang ada. Sebelum implementasi autentikasi, alur dan kontrak harus mencerminkan policy yang disetujui tanpa mengarang nilai yang masih TBD.

### 2. Kenapa Owner perlu memutuskan?

Owner perlu menetapkan bagian policy/scope yang belum lengkap. Setelah itu, tim teknis dapat menyusun perubahan yang konsisten dan mengajukannya melalui otorisasi serta gate terpisah.

### 3–4. Status kebijakan dan koreksi yang perlu dipertimbangkan

| Item | Status | Apa yang perlu dilakukan sebelum implementasi |
|---|---|---|
| Pendaftaran meminta nomor HP dan email | **Sudah disetujui** | Kontrak pendaftaran masa depan harus mencerminkan keduanya. Validator saat ini yang menerima salah satu saja perlu dipertimbangkan untuk koreksi dalam tugas yang diotorisasi. |
| Verifikasi awal dan status tiap identitas | Pendaftaran selesai setelah satu identitas diverifikasi; status lainnya tetap belum verified. Cara mengirim bukti awal adalah **PENDING** | Owner memilih/menjelaskan aturan D-02; desain harus mempertahankan status terpisah per identitas. |
| Jumlah digit OTP | **TBD** | Jangan memakai rentang 4–8 dari validator atau enam digit demo sebagai keputusan. Owner harus memutuskan sebelum policy produksi dibekukan. |
| Cooldown resend produksi 60 detik | **Sudah disetujui** | Pisahkan dari cooldown demo 30 detik. Jangan mewarisi nilai demo ke produksi. |
| Batas OTP | 5 percobaan per OTP, 5 permintaan per identitas per jam, 10 per identitas per 24 jam **sudah disetujui**; batas tambahan per akun dan sumber **TBD** | Desain harus memisahkan dimensi identitas, akun, dan sumber. Owner menetapkan kebijakan tambahan; Security meninjau risiko lockout/abuse. |
| Sesi dan pencabutan | Idle 30 menit, maksimum usia sesi 7 hari, batas perangkat per role, tanpa eviction otomatis, dan pencabutan pada peristiwa terkait **sudah disetujui secara konseptual** | Mekanisme token, storage, deteksi aktivitas, pencabutan persisten, dan penyebaran status revoked memerlukan desain teknis dan gate. Jangan samakan usia sesi dengan masa berlaku access/refresh token. |
| Kehilangan akses ke kedua kanal | Pemeriksaan identitas tambahan dan review/approval sebelum akses dipulihkan **sudah disetujui sebagai prinsip**; bukti, reviewer, eskalasi, dan langkah rinci **TBD** | Owner/Security/Operations/Legal menetapkan proses; jangan memulihkan akun melalui jalur yang belum disetujui. |

### 5. Dampak terhadap OJEK ONLINE

Koreksi kontrak pendaftaran membantu menjaga konsistensi product policy. Keputusan verifikasi awal menentukan apakah pendaftaran dapat dimulai. Nilai OTP, limit tambahan, session persistence, dan recovery memengaruhi pengalaman login dan perlindungan akun. Tidak satu pun tabel di atas mengizinkan implementasi sebelum persetujuan dan gate terkait.

### 6. Risiko keamanan dan operasional

Menerima hanya satu kontak pada validasi dapat membuat kontrak berbeda dari policy pendaftaran. Menganggap kode demo/rentang kode sebagai policy produksi dapat mengunci parameter tanpa Owner. Limit yang tidak dibedakan dapat menyebabkan spam atau memblokir pengguna yang sah. Pencabutan sesi tanpa mekanisme persisten dapat tidak berlaku pada token yang telah diterbitkan. Recovery tanpa reviewer/evidence yang ditetapkan dapat membuka risiko pengambilalihan akun.

### 7. Rekomendasi teknis — bukan persetujuan Owner

Sebelum kode autentikasi diotorisasi, bentuk daftar keputusan dan spesifikasi yang memisahkan nilai yang sudah diputuskan dari nilai TBD. Minta review Security/Backend atas registrasi, OTP purpose/rate controls, sesi/revocation, serta recovery. Perubahan kode baru diajukan dalam tugas terpisah setelah Owner memberikan izin dan gate yang relevan ditutup.

### 8–9. Pertanyaan dan keputusan Owner

Apakah daftar prasyarat koreksi di atas lengkap? Apakah ada koreksi policy atau prioritas lain? Konfirmasi ini tidak sama dengan izin mengedit source atau memulai implementasi.

**Keputusan Owner: PENDING.** Persetujuan/koreksi dan alasan: ___________________________

## Ringkasan lima keputusan

| Kode | Topik | Pilihan tersedia | Rekomendasi teknis (bukan persetujuan) | Risiko utama | Status |
|---|---|---|---|---|---|
| D-01 | Status auth scaffold | Pertahankan terbatas; pemeriksaan asal-usul/teknis; tunda | Jika dipertahankan, batasi sebagai gated dan non-produksi | Middleware executable atau artefak disangka sudah disetujui | **PENDING** |
| D-02 | Verifikasi identitas awal | A. Challenge khusus; B. kanal verified saja; C. metode bukti terpisah | Tentukan batas tujuan verifikasi secara eksplisit, tanpa mengubah status sebelum bukti | Pendaftaran buntu atau OTP terkirim tanpa dasar policy | **PENDING** |
| D-03 | Simulasi OTP lokal | Izinkan demo saja; tunda/pause; aturan demo terpisah | Jika diizinkan, label dan isolasi sebagai demo | Kode tetap/cooldown demo disangka policy produksi | **PENDING** |
| D-04 | Batas JWT/middleware | Scaffold terbatas; review per komponen; tunda pemakaian | Jangan gunakan untuk auth produk sebelum review dan gate | Token diterima tanpa revocation persisten/permission yang disetujui | **PENDING** |
| D-05 | Prasyarat koreksi | Konfirmasi daftar; koreksi/tambah daftar; tunda | Selaraskan kontrak dengan policy setelah keputusan lengkap dan authorization terpisah | Validator/demo menyimpang dari policy atau TBD dianggap diputuskan | **PENDING** |

## Formulir keputusan Owner

Kolom keputusan sengaja dibiarkan kosong. Semua status tetap PENDING sampai Owner memilih secara eksplisit.

| ID | Pilihan Owner dan alasan | Syarat/ruang lingkup | Status |
|---|---|---|---|
| D-01 |  |  | **PENDING** |
| D-02 |  |  | **PENDING** |
| D-03 |  |  | **PENDING** |
| D-04 |  |  | **PENDING** |
| D-05 |  |  | **PENDING** |

## Batas keputusan dan status akhir

Rekomendasi dalam panduan ini bukan keputusan Owner. Tidak ada gate yang dibuka. TD-08 dan TD-09 tetap **IMPLEMENTATION BLOCKED**; TD-10, TD-26, dan TD-29 tetap mengikuti status terbuka pada dokumen otoritatif. Phase 7D tetap **NOT STARTED — NOT AUTHORIZED**.

**Status:** OWNER DECISION GUIDE READY — OWNER DECISIONS STILL PENDING

## Pemeriksaan worktree

Sebelum pembuatan dokumen, status Git berisi 427 entri: 36 modified tracked dan 391 untracked; target belum ada. Hash enam sumber utama dicatat sebelum pembuatan dan dibandingkan lagi setelahnya. Perbandingan status/path harus menunjukkan hanya file panduan ini sebagai tambahan; perubahan worktree lain dipertahankan. Tidak ada source, konfigurasi, database, gate, server, test, provider, atau integrasi yang diubah atau dijalankan.
