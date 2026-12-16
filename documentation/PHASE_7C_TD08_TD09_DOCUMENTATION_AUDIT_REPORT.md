# Phase 7C TD-08/TD-09 Documentation Consistency Audit

**Project:** OJEK ONLINE  
**Tanggal audit:** 14 Desember 2026  
**Mode:** READ-ONLY DOCUMENTATION AUDIT  
**Baseline keputusan:** `documentation/PHASE_7C_REVIEW_DECISION_RESOLUTION_REPORT.md`, Revision 9  
**Status akhir:** **DOCUMENTATION NEEDS ALIGNMENT**  
**Batas implementasi:** Phase 7C tetap **BLOCKED**.

## 1. Tujuan dan metode

Audit membandingkan dokumentasi yang tersedia dengan Executive Summary, daftar TD-08/09, Bagian 8, 10, 12.6, Implementation Gates Still Blocked, dan riwayat Revision 9 pada laporan acuan. Dokumen sumber tidak diubah.

Klasifikasi: `CONFLICT` berarti bertentangan dengan Revision 9; `OUTDATED` berarti belum mencatat keputusan terbaru; `MISSING` berarti keputusan penting tidak dicatat; `AMBIGUOUS` berarti redaksi dapat dibaca sebagai izin atau keputusan yang lebih luas; `CONSISTENT` berarti sesuai; `NOT_APPLICABLE` berarti dokumen tidak menetapkan kebijakan auth yang diaudit.

Revision 9 membedakan **keputusan konseptual Owner-approved**, **rekomendasi teknis**, **open issues/TBD**, dan **gate implementasi yang tetap BLOCKED**. Status “policy disetujui” tidak berarti provider, schema, endpoint, akses produksi, atau implementasi disetujui.

## 2. Ringkasan eksekutif

Semua sepuluh dokumen wajib ditemukan. Audit menemukan dokumentasi teknis utama yang belum diselaraskan: `API_SPECIFICATION.md`, `TECHNICAL_PLAN.md`, `DATABASE.md`, dan `PRD_SistemTransportasiOnline.md` masih menyebut identitas, kanal, masa berlaku OTP, atau strategi sesi sebagai TBD/Proposed. `DESIGN_PELANGGAN.md` juga masih menyebut jenis identitas dan kanal OTP menunggu keputusan. Beberapa sumber menawarkan bcrypt sebagai alternatif password, padahal Revision 9 mencatat pilihan konseptual Argon2id.

Sebaliknya, laporan Phase 7A/7B, desain Admin/Manager, serta kebijakan CSV tetap benar ketika menyatakan autentikasi belum end-to-end, memakai stub/demo, atau gate TD-09 masih terbuka. Perlu diberi konteks bahwa yang belum selesai adalah implementasi dan dependensinya; policy konseptual sebagian telah disetujui.

Isu utama adalah penyelarasan redaksi dan traceability. **Tidak ditemukan alasan untuk membuka gate:** TD-16/17, TD-19, TD-28, TD-29, TD-10/26, TD-18 serta kebutuhan keamanan dan integrasi tetap berlaku sesuai cakupannya. Tidak ada provider OTP produksi, autentikasi, atau database yang aktif.

## 3. Dokumen yang ditemukan dan diperiksa

| Dokumen | Bagian/bukti aktual yang diperiksa | Hasil ringkas |
|---|---|---|
| `API_SPECIFICATION.md` | §E.1, terutama baris 90–109; alur registrasi, OTP, login, token, logout, reset | `CONFLICT`, `OUTDATED`, `AMBIGUOUS` — F-01 sampai F-03 |
| `TECHNICAL_PLAN.md` | §8/§9, §14–15, crosswalk, register TD-08/09 | `CONFLICT`, `OUTDATED` — F-04 |
| `DATABASE.md` | §B.1, §keamanan, katalog `users`, tabel pendukung `otp_challenges`/`user_sessions` | `CONFLICT`, `OUTDATED`, dengan status `Proposed` yang tetap benar — F-05 |
| `PRD_SistemTransportasiOnline.md` | §6 autentikasi, §7.1, D-07/D-08, AC-D11 | `OUTDATED` — F-06 |
| `REQUIREMENT_TECHNICAL_RECONCILIATION.md` | Crosswalk akun/OTP/session dan daftar rule yang tetap gated | `CONSISTENT` pada status gate; `OUTDATED` pada pencatatan persetujuan parsial — F-07 |
| `PHASE_7C_DATABASE_DECISION_PREPARATION.md` | §3.1 identitas, rekomendasi dan checklist gate | `OUTDATED`; deskripsi gate source batch tetap benar — F-08 |
| `DESIGN_FREEZE_FINAL.md` | Headings §1–§10; tidak ditemukan kebijakan OTP/password/session | `NOT_APPLICABLE` untuk keputusan rinci auth |
| `MASTER_FEATURE_LIST_FINAL.md` | MF-01/02 dan daftar fitur; tidak memuat aturan TD-08/09 | `NOT_APPLICABLE` untuk rincian auth; ringkasan fitur tidak bertentangan |
| `PHASE_7A_REVIEW_DECISION_RESOLUTION_REPORT.md` | §3.4 dan daftar prasyarat 7D | `OUTDATED` bila dibaca sebagai status persetujuan terkini; klaim implementasi/gate tetap benar — F-09 |
| `PHASE_7B_BACKEND_FOUNDATION_REPORT.md` | §10.1 dan larangan membuka auth/provider | `CONSISTENT` pada gate implementasi; tidak mencatat persetujuan konseptual — F-10 |

### Dokumen tambahan yang relevan

| Dokumen | Alasan diperiksa | Hasil |
|---|---|---|
| `DESIGN_PELANGGAN.md` | Memuat alur login/OTP dan unresolved identity/channel | `CONFLICT`/`OUTDATED` — F-11 |
| `DESIGN_DRIVER.md` | Memuat screen auth “Aktif MVP” dan jumlah digit OTP 4–6 | `AMBIGUOUS`; implementasi auth tetap blocked dan jumlah digit belum diputuskan — F-12 |
| `DESIGN_ADMIN.md` | Menjelaskan login demonstrasi dan ketiadaan auth/session/RBAC aktif | `CONSISTENT` — F-13 |
| `DESIGN_MANAGER.md` | Menjelaskan Manager read-only dan autentikasi/session yang belum tersedia | `CONSISTENT` — F-13 |
| `MANAGER_CSV_EXPORT_POLICY.md` | Mengaitkan ekspor dengan TD-09/10/11/14/15/23/26/29 dan gate data | `CONSISTENT` bahwa auth/permission tetap prasyarat — F-14 |
| `PHASE_7C_OWNER_REVIEW_DECISION_REGISTER.md` | Formulir TD-08/09 masih TBD dan Owner decision kosong | `OUTDATED` terhadap keputusan terbaru; dokumen register tidak diubah — F-15 |

## 4. Dokumen yang tidak ditemukan

Tidak ada dokumen wajib yang hilang. Semua sepuluh path pada daftar audit ditemukan. Semua dokumen tambahan yang disebut di Bagian 3 juga ditemukan.

## 5. Matriks hasil audit TD-08

| Keputusan Revision 9 | Bukti pada dokumen yang diperiksa | Klasifikasi | Temuan |
|---|---|---|---|
| Nomor HP dan email wajib saat registrasi; satu verifikasi menyelesaikan registrasi, yang lain tetap belum terverifikasi | PRD §7.1 hanya menyebut data pendaftaran/OTP; API §E.1 menjelaskan `PENDING_OTP`, tidak merinci dua identitas dan status verifikasinya | `MISSING` | F-01, F-06 |
| Login dapat memakai nomor HP atau email yang sudah diverifikasi; OTP hanya ke identitas terverifikasi dan tersedia | API §E.1 masih bertanya “no HP vs email”; PRD D-07 masih menyatakan jenis identitas TBD | `CONFLICT`/`OUTDATED` | F-01, F-06, F-11 |
| OTP konseptual melalui SMS, WhatsApp, atau email; simulasi lokal untuk development | Technical Plan §14 masih menulis SMS/lainnya dan kanal TBD; Phase 7B hanya menerima provider stub | `CONFLICT` pada kanal TBD; `CONSISTENT` untuk stub lokal | F-04, F-10 |
| Multi-provider, primary/fallback per kanal; failover hanya pada kanal sama; tidak pindah kanal otomatis tanpa pilihan pengguna; status kirim mengikuti konfirmasi provider | Sumber hanya menyebut adapter `OtpProvider`; tidak mencatat failover/channel choice atau dasar status delivered | `MISSING` | F-04 |
| Provider, biaya, kontrak, kredensial, konfigurasi, integrasi produksi belum disetujui | Sumber menyebut provider TBD; belum ada keputusan provider aktual | `CONSISTENT` untuk status provider, tetapi perlu redaksi yang mengakui keputusan kanal telah dibuat | F-04, F-06 |
| OTP berlaku 5 menit, maksimal 5 percobaan, satu kali; resend cooldown 60 detik; batas 5/jam dan 10/24 jam per identitas | API §E.1 baris 98 menyatakan expiry dan batas percobaan belum dikunci; Technical Plan juga menyatakan masa berlaku/batas percobaan TBD | `CONFLICT` | F-01, F-04 |
| OTP baru membatalkan yang lama untuk proses sama; pengiriman dibatasi tambahan per akun dan sumber | Tidak ditemukan ketentuan ini pada API/PRD/Technical Plan yang diperiksa | `MISSING` | F-01, F-04 |
| OTP tidak plaintext, tidak masuk log, disimpan sebagai hash aman dan akses dibatasi; purge mengikuti retensi | `DATABASE.md` §keamanan melarang plaintext dan mencatat `otp_hash`; API/Technical Plan melarang kode OTP di log. Retensi belum dipilih | `CONSISTENT` untuk hash/no-log; `OPEN/TBD` untuk detail keamanan dan TD-19 | F-05 |
| Perubahan identitas diverifikasi ke tujuan baru; identitas lama aktif sampai verifikasi berhasil; perubahan diaudit | Tidak ditemukan alur perubahan nomor/email pada alur auth/API yang diperiksa | `MISSING` | F-01 |

## 6. Matriks hasil audit TD-09

| Keputusan Revision 9 | Bukti pada dokumen yang diperiksa | Klasifikasi | Temuan |
|---|---|---|---|
| Customer, Driver, Admin, Manager menggunakan password + OTP; OTP untuk login baru/perangkat baru/tindakan sensitif | API §E.1 memiliki alur login generik; registrasi publik dibatasi ke Customer/Driver. Tidak ditemukan ketentuan OTP semua role dan kondisi pemanggilan lengkap | `MISSING` | F-02 |
| Password minimum 8 karakter; mendukung huruf besar/kecil, angka, simbol tanpa mewajibkan semuanya; password umum ditolak; 5 password terdahulu tak boleh dipakai; tidak ada rotasi berkala wajib | Tidak ditemukan aturan panjang, komposisi, daftar umum, riwayat, atau rotasi di alur autentikasi API/PRD/Technical Plan | `MISSING` | F-02 |
| Argon2id dipilih secara konseptual | API §E.1 baris 100 dan `DATABASE.md` §keamanan menyebut “Argon2id/bcrypt” | `CONFLICT` | F-02, F-05 |
| Reset/perubahan password wajib OTP, mencabut sesi aktif, dan mengirim notifikasi keamanan | API §E.1 baris 107 menyebut pencabutan sesi setelah reset; tidak mensyaratkan OTP pada konfirmasi atau notifikasi keamanan | `OUTDATED`/`MISSING` | F-03 |
| OTP ulang untuk perubahan password/identitas, hapus akun, cabut seluruh sesi, dan pemulihan; 5 menit/5 percobaan/sekali pakai | Tidak ditemukan daftar tindakan sensitif dan aturan re-authentication pada API/PRD/Technical Plan | `MISSING` | F-03 |
| Idle timeout 30 menit; umur maksimum sesi 7 hari | API §E.1 membedakan usulan access JWT 15–30 menit dari refresh token yang durasinya TBD; tidak menetapkan idle/max session | `MISSING`/`AMBIGUOUS` | F-03 |
| Batas perangkat 3/1/1/1; pengguna memilih sesi lama untuk dicabut; tidak ada pengeluaran otomatis | Tidak ditemukan batas perangkat atau perilaku pemilihan sesi lama | `MISSING` | F-03 |
| Lima kegagalan password berturut-turut membatasi login 15 menit | API menyebut lockout `429` tanpa angka; Technical Plan menyebut rate limit umum | `MISSING` | F-03, F-04 |
| Penghapusan akun: password+OTP, peninjauan 30 hari, pembatalan selama masa review, selanjutnya hapus/anonymize sesuai hukum/retensi | `DATABASE.md` membahas `DELETED`/`RESTRICT`, tetapi tidak memuat masa 30 hari dan alur persetujuan | `MISSING`; dependency TD-19/28 tetap | F-05 |
| Pemulihan perlu pemeriksaan identitas tambahan; Admin terbatas; seluruh sesi dicabut dan password baru/verifikasi ulang setelah persetujuan | API memuat password-reset endpoint dan pencabutan sesi; tidak menetapkan pemeriksaan tambahan, pembatasan Admin, atau keseluruhan prosedur | `MISSING`/`OUTDATED` | F-03 |
| Admin: tidak melihat password/OTP; disable sementara, re-enable berizin khusus dengan alasan/audit; OTP ulang untuk perubahan permission/security | Technical Plan meminta audit/default-deny umum; tidak ditemukan prosedur admin khusus yang lengkap | `MISSING`; permission tetap TD-29/10/26 | F-13 |
| Manajer: Read-Only, tidak mengubah akun atau membaca OTP; password+OTP saat login; tanpa OTP ulang untuk membaca laporan | Design Manager menegaskan mode DEMO/read-only dan tidak ada auth aktif; tidak merinci policy login terbaru | `CONSISTENT` pada batas read-only; `MISSING` pada policy auth terperinci | F-13, F-14 |
| Notifikasi login/perubahan password; riwayat login dengan perkiraan lokasi bila diizinkan | Sumber tidak mencatat kebijakan ini. Notifikasi/provider tetap TD-18; lokasi perkiraan tunduk TD-28 | `MISSING`; `OPEN/TBD` | F-03, F-04 |

## 7. Rincian temuan dan rekomendasi

### F-01 — API_SPECIFICATION: pilihan identitas, kanal, timing, dan limit masih TBD

- **Klasifikasi:** `CONFLICT`, `OUTDATED`, `MISSING`.
- **Bagian/bukti aktual:** §E.1 “Alur Autentikasi”, baris 96–98 menyebut jenis identitas no HP/email, kanal SMS/lainnya, OTP setiap login, expiry, dan batas percobaan belum dikunci. Bagian yang diperiksa belum menjelaskan kedua identitas wajib, registrasi selesai setelah satu verifikasi, maupun hanya mengirim OTP ke identitas terverifikasi.
- **Pembanding Revision 9:** Bagian 12.6 menetapkan konsep identitas/registrasi, kanal SMS/WhatsApp/email, kondisi verifikasi, expiry 5 menit, 5 percobaan, resend 60 detik, dan batas permintaan per jam/24 jam.
- **Risiko:** alur API dapat menerima identitas belum terverifikasi atau menerapkan aturan OTP yang salah; client dan backend dapat berbeda.
- **Rekomendasi:** revisi narasi alur kontrak agar merekam keputusan konseptual dan batas gate. Provider/kontrak/config produksi tetap TBD; jangan mengubah endpoint/gate sebagai bagian audit ini.

### F-02 — API_SPECIFICATION dan TECHNICAL_PLAN: autentikasi/password belum mewakili semua role dan kebijakan

- **Klasifikasi:** `CONFLICT`, `OUTDATED`, `MISSING`.
- **Bagian/bukti aktual:** API §E.1 baris 100 menyebut password “Argon2id/bcrypt” dan password login secara kondisional. Technical Plan §15 baris 347 juga menawarkan Argon2id atau bcrypt. Alur API membatasi registrasi publik ke Customer/Driver (API §E.1 baris 92–95), tetapi belum menyatakan login password+OTP untuk empat role.
- **Pembanding Revision 9:** Argon2id dipilih konseptual; empat role menggunakan password+OTP. Akun Admin/Manager tidak boleh dibuat lewat registrasi publik.
- **Risiko:** pilihan algoritme dan metode login tampak terbuka atau sketsa login dianggap mencakup semua policy; pembatasan registrasi publik dapat salah dibaca sebagai larangan login Admin/Manager.
- **Rekomendasi:** catat Argon2id sebagai pilihan policy; jelaskan pemisahan antara registrasi publik Customer/Driver dan autentikasi akun empat role. Panjang/riwayat password, OTP, dan seluruh policy bukan izin implementasi.

### F-03 — API_SPECIFICATION/TECHNICAL_PLAN: sesi, reset, recovery, perangkat, dan keamanan akun belum lengkap

- **Klasifikasi:** `OUTDATED`, `MISSING`, `AMBIGUOUS`.
- **Bagian/bukti aktual:** API §E.1 baris 102–109 menandai strategi token `Proposed`, access JWT 15–30 menit usulan, dan refresh-token duration menunggu D-08; reset baris 107 mencabut sesi tetapi tidak menyebut verifikasi OTP. Technical Plan §15 menaruh strategi token/session sebagai Proposed dan menyebut mekanisme keamanan tingkat umum.
- **Pembanding Revision 9:** idle timeout 30 menit, masa sesi maksimum 7 hari, batas perangkat per role, pencabutan sesi, lockout lima kali/15 menit, kebijakan pemulihan, penghapusan 30 hari, serta re-authentication tindakan sensitif telah diputuskan secara konseptual.
- **Risiko:** durasi access token dapat disamakan dengan umur maksimum sesi; implementer dapat menghilangkan pencabutan sesi atau prosedur recovery yang diwajibkan.
- **Rekomendasi:** pisahkan umur access token yang masih perlu keputusan teknis dari idle timeout dan umur maksimum sesi yang sudah ditetapkan. Tambahkan prosedur konseptual pemulihan, device-limit, perubahan password, account deletion, security notifications, dan audit; detail penyimpanan/permission tetap gate.

### F-04 — TECHNICAL_PLAN: banyak pernyataan TD-08/09 belum diperbarui

- **Klasifikasi:** `CONFLICT`, `OUTDATED`, `MISSING`.
- **Bagian/bukti aktual:** §8 autentikasi/session sekitar baris 341–348 menyebut jenis identitas, kanal, timing OTP, provider, expiry, dan strategi sesi TBD/Proposed; §14 tabel provider sekitar baris 537 menyebut identitas, kanal, masa berlaku, biaya, dan provider belum ditetapkan; register TD sekitar baris 755–756 memberi status TD-08 `TBD` dan TD-09 `Proposed/TBD`.
- **Pembanding Revision 9:** sebagian kebijakan telah disetujui secara konseptual; provider, legal/privacy, keamanan produksi, skema fisik, dan implementasi tetap open. TD-08/09 tidak menjadi gate yang otomatis ditutup.
- **Risiko:** status TBD yang tidak dibatasi cakupannya menghapus jejak persetujuan owner atau memberi kesan keputusan belum dibuat sama sekali.
- **Rekomendasi:** nyatakan policy owner-approved; tandai subkeputusan teknis/produksi yang tersisa dan gate implementasi secara terpisah. Pertahankan adapter sebagai rekomendasi, bukan provider aktif.

### F-05 — DATABASE.md: kata sandi, nullability, dan status skema perlu diselaraskan

- **Klasifikasi:** `CONFLICT`, `OUTDATED`, `AMBIGUOUS`.
- **Bagian/bukti aktual:** §B.1 baris 34 masih menyebut kanal/jenis identitas TBD; prinsip “Keamanan Data” baris 107 menawarkan Argon2id/bcrypt; katalog `users` baris 452 menunda nullability ke TD-08; tabel pendukung baris 474–475 menandai `otp_challenges` dan `user_sessions` sebagai Proposed pada TD-08/09/16.
- **Pembanding Revision 9:** Argon2id dan policy kedua identitas wajib telah disetujui secara konseptual; desain fisik/nullability, pemodelan data, dan schema tetap menunggu TD-16/17.
- **Risiko:** pembaca dapat mengira identitas wajib masih belum diputuskan atau menganggap tabel Proposed dapat dibuat karena policy autentikasi telah disetujui.
- **Rekomendasi:** pisahkan kewajiban konseptual kedua identitas dari nullability fisik dan tegaskan tabel tetap Proposed/gated. Ganti alternatif bcrypt pada penjelasan policy setelah sinkronisasi resmi; jangan mengubah DDL/schema pada audit.

### F-06 — PRD_SistemTransportasiOnline.md: D-07/D-08 masih ditulis belum diputuskan

- **Klasifikasi:** `OUTDATED`, `MISSING`.
- **Bagian/bukti aktual:** §6 Autentikasi baris 210 masih menyebut jenis identitas, kanal, timing OTP, dan provider TBD; §7.1 baris 415 merujuk pilihan tersebut ke D-07. Register D-07/D-08 sekitar baris 834–835 masih berisi pilihan identity/OTP provider dan session duration/recovery untuk diputuskan.
- **Pembanding Revision 9:** identitas, channel concept, OTP limits, password/session policy, recovery, dan account-deletion review sudah diputuskan secara konseptual; provider/retensi/security implementation tetap open.
- **Risiko:** PRD sebagai sumber produk masih meminta owner memilih aturan yang telah diputuskan atau gagal memisahkan policy dari provider.
- **Rekomendasi:** tandai keputusan Revision 9 pada D-07/D-08 sebagai keputusan konseptual, kemudian biarkan provider/legal/config dan technical gates tetap terbuka.

### F-07 — REQUIREMENT_TECHNICAL_RECONCILIATION.md: dependency tetap benar, status persetujuan parsial belum dicatat

- **Klasifikasi:** `OUTDATED` (konteks keputusan); gate yang disebut `CONSISTENT`.
- **Bagian/bukti aktual:** crosswalk akun/OTP/session dan baris 104 tetap menyatakan area tersebut memiliki gate TD-07…09 sesuai register; daftar requirement memisahkan ketentuan produk dari detail teknis terbuka.
- **Pembanding Revision 9:** policy TD-08/09 sudah disetujui secara konseptual, tetapi TD-08/09 tetap gate implementasi dan dependency TD-16/17/19/28/29/10/26/18 tetap berlaku sesuai cakupan.
- **Risiko:** frasa “tetap menjadi gate” dapat terbaca sebagai kebijakan produk belum diputuskan, padahal yang tertahan ialah desain/operasi.
- **Rekomendasi:** tambahkan status policy owner-approved plus subbagian yang masih terbuka; jangan menghapus gate.

### F-08 — PHASE_7C_DATABASE_DECISION_PREPARATION.md: checklist pemilik dan rekomendasi masih meminta keputusan konseptual

- **Klasifikasi:** `OUTDATED`, `AMBIGUOUS`.
- **Bagian/bukti aktual:** §3.1 baris 123–142 menyebut nullability bergantung TD-08, merekomendasikan agar TD-08/09 ditambahkan sebagai gate batch atau memecah batch, dan menyatakan keputusan pemilik TD-08/09 dibutuhkan; checklist akhir sekitar baris 745 meminta TD-08/09 disetujui.
- **Pembanding Revision 9:** kebijakan konseptual telah disetujui; batch `requiredGates` source yang hanya TD-16/17 tetap merupakan fakta source, sementara TD-08/09 tetap domain/implementation gate.
- **Risiko:** saran menambah gate source dapat dibaca sebagai perubahan yang sudah disetujui, atau sebaliknya checklist lama menganggap policy masih belum diputuskan.
- **Rekomendasi:** tandai rekomendasi/checklist sebagai baseline sebelum Revision 9. Pada pembaruan dokumen berikutnya, pisahkan `requiredGates` saat ini dari dependency penggunaan dan sisa keputusan; jangan ubah source/migration plan lewat dokumentasi ini.

### F-09 — PHASE_7A_REVIEW_DECISION_RESOLUTION_REPORT.md: kebutuhan persetujuan pemilik sudah berubah, status implementasi tetap benar

- **Klasifikasi:** `OUTDATED` bila dianggap status terkini; klaim blocker implementasi `CONSISTENT`.
- **Bagian/bukti aktual:** §3.4 baris 145–147 menyebut implementasi menunggu keputusan TD-08/09/26/29 dan “Butuh persetujuan pemilik: Ya”. Laporan Phase 7A juga menempatkan auth di fase 7D.
- **Pembanding Revision 9:** owner telah menyetujui policy konseptual TD-08/09, tetapi 7D/auth, TD-16/17, provider, TD-19/28/29/10/26 tetap tertahan.
- **Risiko:** pembaca dapat salah menganggap persetujuan konseptual belum ada, atau menganggap approval itu membuka 7D.
- **Rekomendasi:** pertahankan sebagai temuan historis Phase 7A, tetapi beri catatan supersession yang merujuk Revision 9 dan menegaskan gate implementasi tetap blocked.

### F-10 — PHASE_7B_BACKEND_FOUNDATION_REPORT.md: blocker runtime konsisten, keputusan konseptual belum dicatat

- **Klasifikasi:** `CONSISTENT` dengan `MISSING` konteks persetujuan.
- **Bagian/bukti aktual:** §10.1 baris 316–317 menandai identity/OTP/session TD-08/09 dan role/permission TD-26/29 `OPEN`; larangan implementasi/provider berada di bagian scope.
- **Pembanding Revision 9:** auth/provider tetap belum aktif dan gate tetap open; hanya policy konseptual TD-08/09 yang telah dicatat owner-approved.
- **Risiko:** status `OPEN` dapat dianggap bahwa tak ada policy yang disepakati.
- **Rekomendasi:** laporan Phase 7B bersifat historis dan tidak memerlukan perubahan implementasi; bila dirujuk sebagai status sekarang, beri rujukan ke Revision 9.

### F-11 — DESIGN_PELANGGAN.md: identity/channel masih disebut menunggu keputusan

- **Klasifikasi:** `CONFLICT`, `OUTDATED`.
- **Bagian/bukti aktual:** §autentikasi sekitar baris 45 dan D-16 lokal sekitar baris 112 menyebut jenis identitas dan kanal kode masih menunggu keputusan. Angka D-16 pada dokumen desain adalah ID keputusan desain lokal, bukan TD-16 schema.
- **Pembanding Revision 9:** login memakai nomor HP/email terverifikasi dan OTP channel SMS/WhatsApp/email telah disetujui secara konseptual.
- **Risiko:** layar/input dapat dirancang dengan asumsi identitas atau channel belum dipilih.
- **Rekomendasi:** perbarui catatan design decision untuk mencerminkan policy terbaru; jelaskan provider/simulasi dan implementasi tetap belum aktif. Jangan menambahkan digit OTP tertentu karena belum diputuskan.

### F-12 — DESIGN_DRIVER.md: status “Aktif MVP” dan panjang OTP berisiko disalahartikan

- **Klasifikasi:** `AMBIGUOUS`, `OUTDATED`.
- **Bagian/bukti aktual:** §F.1 baris 236–239 menandai screen login/registrasi/verifikasi “Aktif MVP”; §F.2 baris 267–269 juga menyebut screen tersebut aktif sambil mencantumkan detail identity/OTP TD-08. OtpField sekitar baris 162 membiarkan jumlah digit 4–6 mengikuti TD-08.
- **Pembanding Revision 9:** auth policy konseptual disetujui, tetapi endpoint, provider, implementasi dan schema tetap BLOCKED; pemilik tidak menentukan jumlah digit OTP.
- **Risiko:** “Aktif MVP” dapat dibaca sebagai autentikasi benar-benar aktif; pilihan panjang OTP dapat dibuat tanpa keputusan.
- **Rekomendasi:** jelaskan bahwa “Aktif MVP” adalah scope/desain layar, bukan runtime authentication. Tetapkan panjang OTP sebagai TBD sampai keputusan terpisah.

### F-13 — DESIGN_ADMIN.md dan DESIGN_MANAGER.md: demo/read-only sesuai batas

- **Klasifikasi:** `CONSISTENT`.
- **Bagian/bukti aktual:** Design Admin baris 47/83 menyebut login demonstrasi dan autentikasi/session/RBAC belum tersedia; Design Manager baris 40/47/58 menyebut login placeholder, session belum tersedia, dan mode DEMO. Manager tetap read-only.
- **Pembanding Revision 9:** policy login telah dipilih secara konseptual, tetapi implementasi auth dan permission tetap blocked; Manager tidak memiliki kemampuan mutasi.
- **Risiko:** rendah bila label DEMO tetap jelas.
- **Rekomendasi:** tidak perlu perubahan untuk menyatakan implementasi aktif. Jika dokumen diperbarui, bedakan policy yang disetujui dari runtime demo.

### F-14 — MANAGER_CSV_EXPORT_POLICY.md: TD-09/permission sebagai prasyarat tetap konsisten

- **Klasifikasi:** `CONSISTENT`.
- **Bagian/bukti aktual:** bagian dependency (sekitar baris 60–61) menyatakan TD-09/26 autentikasi/session/role dan permission serta gate data/privacy harus tersedia sebelum ekspor runtime.
- **Pembanding Revision 9:** persetujuan konseptual sesi tidak membuka TD-09, TD-26, TD-29 atau akses data.
- **Risiko:** tidak ada jika “policy dipilih” tidak diterjemahkan menjadi ekspor aktif.
- **Rekomendasi:** pertahankan default-deny dan prasyarat tersebut; tidak perlu memperbarui status gate.

### F-15 — PHASE_7C_OWNER_REVIEW_DECISION_REGISTER.md: formulir TD-08/09 lama belum ditandai superseded

- **Klasifikasi:** `OUTDATED`, `AMBIGUOUS`.
- **Bagian/bukti aktual:** §3 baris 32–33 masih menyebut TD-08/09 `TBD`, mengajak pemilik menentukan policy, dan kolom Owner decision kosong.
- **Pembanding Revision 9:** policy konseptual telah disetujui dan direkam di laporan utama, tetapi subkeputusan provider/schema/security dan seluruh gate implementasi tetap terbuka.
- **Risiko:** dua dokumen owner-facing memberi status berbeda.
- **Rekomendasi:** dalam pembaruan terpisah, labeli baris tersebut sebagai historical/superseded untuk bagian konseptual dan rujuk daftar residual issues Revision 9; jangan mengosongkan/menafsirkan approval implementasi.

## 8. Dependency dan gate yang tetap terbuka

| Gate/dependency | Status menurut Revision 9 | Efek terhadap auth | Kesimpulan audit |
|---|---|---|---|
| TD-16 | BLOCKED untuk schema fisik/DDL | `users`, `otp_challenges`, `user_sessions`, nullability, constraint, dan password-history storage belum boleh dibuat | Tidak dibuka oleh policy wajib HP/email |
| TD-17 / TD17-01 | DDL/migration tetap blocked; TD17-01 masih `PENDING — ENVIRONMENT CONFIRMATION REQUIRED` | Pilihan tooling sebagian approved; lingkungan/version confirmation dan izin migration belum ada | Tidak dibuka oleh TD-08/09 |
| TD-19 | TBD | Retensi/purge OTP, sesi, riwayat login, audit, penghapusan akun dan kewajiban simpan transaksi belum ditetapkan | Masa review akun 30 hari bukan retensi universal |
| TD-28 | TBD | Lokasi perkiraan dalam login history hanya jika privasi/penggunaannya disetujui | Tidak ada pelacakan lokasi yang diaktifkan |
| TD-29 | TBD | Permission granular, pembaca login history, MFA dan tindakan Admin khusus | RBAC konseptual tidak sama dengan permission enforcement |
| TD-10 / TD-26 | Tetap terbuka sesuai register/role provisioning | Batas Admin vs Manager, provisioning, dan pengaktifan ulang Admin perlu izin formal | Login untuk 4 role bukan persetujuan akun publik Admin/Manager |
| TD-18 | TBD | Kanal/provider notifikasi login dan perubahan password belum ditetapkan | Tidak mengaktifkan push/SMS/email notification |
| TD-34 | Tidak berubah; integrasi pembayaran tetap gated | Tidak berhubungan dengan keputusan auth | Tidak dibuka oleh Revision 9 |

TD-08/09 sendiri tetap gate implementasi untuk batch 0001 dan autentikasi 7D. Nama provider, biaya/kontrak, legal/privacy, kredensial/config produksi, mekanisme pemulihan bila semua kanal tidak tersedia, detail hash OTP, keamanan produksi, dan desain teknis masih OPEN/TBD. Phase 7C dan autentikasi tetap BLOCKED.

## 9. Urutan pembaruan dokumentasi yang direkomendasikan

1. **Sumber requirement:** selaraskan `PRD_SistemTransportasiOnline.md` D-07/D-08 dengan Owner Decision Record; pisahkan keputusan konseptual dari provider/legal/config yang TBD.
2. **Kontrak alur:** perbarui `API_SPECIFICATION.md` agar identitas terverifikasi, kewajiban OTP, lockout/resend, password+OTP semua role, dan kebijakan sesi tercatat tanpa membuat endpoint aktif atau memilih token detail yang belum disetujui.
3. **Technical plan dan database:** selaraskan `TECHNICAL_PLAN.md` dan `DATABASE.md` dengan Argon2id dan policy konseptual; tandai schema fisik, provider, session-store, password history, permission, retention, serta security implementation masih gated.
4. **Rekonsiliasi dan kesiapan 7C:** sinkronkan `REQUIREMENT_TECHNICAL_RECONCILIATION.md`, `PHASE_7C_DATABASE_DECISION_PREPARATION.md`, dan `PHASE_7C_OWNER_REVIEW_DECISION_REGISTER.md`; pertahankan fakta `requiredGates` source dan jangan mengubahnya tanpa fase/otorisasi yang sesuai.
5. **Desain aplikasi dan riwayat fase:** perbarui catatan D-16 lokal pada `DESIGN_PELANGGAN.md`; tegaskan status “Aktif MVP” pada `DESIGN_DRIVER.md` merujuk scope screen, bukan runtime. Tambahkan rujukan Revision 9 ke laporan fase historis hanya bila perlu untuk status terkini.
6. Pertahankan `DESIGN_ADMIN.md`, `DESIGN_MANAGER.md`, `MANAGER_CSV_EXPORT_POLICY.md`, dan status `PHASE_7B` yang menyatakan autentikasi/demo masih belum aktif; lakukan sinkronisasi redaksional hanya jika status saat ini akan disajikan sebagai kebijakan terkini.

Urutan ini adalah rekomendasi dokumentasi. Audit ini tidak memberi izin memulai implementasi atau mengubah gate.

## 10. Hal yang tetap TBD/BLOCKED

- Provider SMS/WhatsApp/email, pilihan primary/backup aktual, harga, kontrak, kredensial, dan integrasi produksi.
- Persetujuan legal/privacy/consent untuk pengiriman pesan.
- Retensi OTP, sesi, login history, audit, data akun dan transaksi — TD-19.
- Privasi lokasi perkiraan bila dicatat — TD-28.
- Permission detail, MFA, audit reader, dan hak Admin khusus — TD-29, TD-10/26.
- Schema fisik, nullability/constraint, session storage, password history, OTP hash implementation — TD-16.
- Database/migration dan TD17-01 environment confirmation — TD-17.
- Detail token/access-token lifetime, device/session identifier, implementasi rate limit, prosedur pemulihan bila seluruh kanal hilang, serta threat model/config produksi.
- Notifikasi keamanan/provider — TD-18.
- Endpoint/API/authentication runtime, koneksi database, dan integrasi OTP nyata.
- Semua kewajiban lain yang tercantum di Revision 9; audit ini tidak menutup atau mengubah gate.

## 11. Worktree dan batas perubahan

- Sebelum audit, `git status --short --untracked-files=all` memuat **406 entri**. Worktree tidak bersih; perubahan tersebut dipertahankan.
- Laporan audit ini **belum ada** pada baseline.
- Setelah laporan dibuat, status/path baseline di luar laporan audit harus tetap identik; satu path baru yang diharapkan ialah `?? documentation/PHASE_7C_TD08_TD09_DOCUMENTATION_AUDIT_REPORT.md`.
- Dokumen sumber, source code, konfigurasi, schema, migration, dependency, database, frontend, dan gate tidak diedit atau diaktifkan.

## 12. Kesimpulan

### DOCUMENTATION NEEDS ALIGNMENT

Status ini dipilih karena dokumen utama API, Technical Plan, Database, PRD, persiapan 7C, desain Pelanggan, dan register keputusan masih memuat pernyataan TBD lama atau belum merekam policy konseptual Revision 9. Beberapa dokumen historis serta demo tetap benar menyatakan autentikasi belum beroperasi dan gate masih terbuka.

Revision 9 adalah baseline owner policy untuk TD-08/09; rekomendasi teknis tidak menggantikan keputusan itu, dan persetujuan konseptual tidak membuka TD-08/09, TD-16/17, TD-19, TD-28, TD-29, TD-10/26 atau TD-18. **Phase 7C tetap BLOCKED.**

