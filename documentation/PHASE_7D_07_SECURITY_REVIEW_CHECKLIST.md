# Phase 7D-07 — Security Review Checklist

**Project:** OJEK ONLINE  
**Tanggal persiapan:** 14 Desember 2026  
**Jenis dokumen:** Checklist hasil static repository review; bukan sertifikasi specialist manusia  
**Review status:** STATIC REVIEW RECORDED - human specialist validation pending  
**Phase 7D:** NOT STARTED — NOT AUTHORIZED  
**TD-08 / TD-09:** IMPLEMENTATION BLOCKED

## 1. Tujuan dan ruang lingkup

Checklist ini membantu reviewer Security mengevaluasi kebijakan identitas/OTP dan scaffold yang ditemukan sebelum ada penggunaan berikutnya. Ini bukan uji penetrasi atau bukti kontrol berjalan. Inspeksi sumber dalam persiapan ini bersifat statis; tidak ada server, test, provider, atau database yang dijalankan. Hasil static inspection awal dicatat pada tabel di bawah; Security specialist manusia tetap perlu melakukan validasi independen.

## 2. Keputusan Owner yang menjadi batas review

D-01 sampai D-05 berstatus **OWNER APPROVED** sesuai [rekaman Phase 7D-06](PHASE_7D_06_OWNER_DECISION_RECORD_AND_CONSISTENCY_AUDIT.md), dengan batas:

- **D-01:** auth scaffold dipertahankan tanpa perubahan sebagai gated/non-produksi; tidak ada aktivasi auth atau secret produksi; bukan bukti JWT/RBAC siap produksi; Security dan Backend review sebelum penggunaan berikutnya.
- **D-02:** challenge khusus pendaftaran boleh membuktikan kepemilikan nomor/email baru yang belum verified; bukan OTP login. Status verified berubah setelah pembuktian berhasil; registrasi selesai setelah salah satu verified, yang lain tetap belum verified. Provider, integrasi produksi, digit OTP, dan limit tambahan akun/sumber tidak disetujui.
- **D-03:** Customer/Driver OTP simulasi boleh dipertahankan untuk demo lokal saja, tanpa pesan nyata. Cooldown demo Customer 30 detik; cooldown produksi 60 detik; digit OTP produksi TBD.
- **D-04:** JWT/authentication/authorization scaffold boleh dipertahankan gated dan non-produksi; tidak untuk autentikasi operasional dan tidak memakai secret produksi. Revocation belum dianggap siap; Manager Read-Only; Security/Backend review sebelum penggunaan berikutnya.
- **D-05:** daftar koreksi 7D-05 menjadi prasyarat sebelum implementasi autentikasi. Nilai TBD tetap TBD; Security dan Backend review tetap diperlukan; keputusan ini bukan izin implementasi.

Persetujuan tersebut tidak membuka TD-08, TD-09, TD-10, TD-26, TD-29, atau gate lain.

## 3. Threat model dan trust boundaries

Periksa ancaman terhadap akun, nomor/email, OTP, password, token, sesi, peran, provider, log, reviewer recovery, dan batas demo/produksi. Perlakukan client, request, provider callback, data log, dan artefak demo sebagai input/titik kepercayaan terpisah. Jangan menganggap ada provider atau database aktif.

## 4. Checklist pemeriksaan

Semua status awal **NOT REVIEWED**. Reviewer mengisi kolom temuan, risiko, rekomendasi, dan referensi setelah memeriksa bukti. Status `PASS` hanya boleh dipilih dengan bukti yang dirujuk.

| ID | Area / pertanyaan pemeriksaan | Kebijakan atau gate | Bukti yang harus diperiksa | Status | Temuan reviewer | Risiko | Rekomendasi reviewer | Referensi bukti |
|---|---|---|---|---|---|---|---|---|
| SEC-01 | Apakah threat model mencakup enumerasi identitas, pengambilalihan akun, brute force, replay, abuse delivery, credential theft, privilege abuse, dan kehilangan kanal? Apakah trust boundary jelas? | TD-08/09; TD-10/26/29 terkait | Threat model, data flow, assets/actors, abuse cases | NOT REVIEWED | TECHNICAL_PLAN §15 mensyaratkan threat model pra-rilis dan memberi contoh cakupan, tetapi itu rencana kerja, bukan threat model selesai. Data-flow/abuse-case khusus auth tidak ditemukan. | UNASSESSED: bukti inti tidak tersedia. | Sediakan threat model untuk review Security; blueprint bukan validasi ancaman. | E-SEC-01; 7D-03 §14 hanya test blueprint |
| SEC-02 | Apakah D-01 sampai D-05 diterapkan hanya dalam batas Owner, tanpa menganggap scaffold atau rekomendasi sebagai izin? | Owner Record 7D-06; semua gate tetap | Revision 9, 7D-06, catatan scope | PASS | 7D-06 membatasi D-01-D-05 sebagai scaffold non-produksi/prasyarat; TD-08/09 tetap BLOCKED dan Phase 7D tidak berizin. | Tidak ada dasar untuk membuka gate; bukan penilaian kesiapan operasional. | Pertahankan batas tercatat; minta persetujuan terpisah untuk setiap gate. | Revision 9; 7D-06 §§3, 6, 8; 7D-07A §2 |
| SEC-03 | Apakah challenge verifikasi pendaftaran dipisahkan dari OTP login/recovery dan status kontak berubah hanya setelah proof berhasil? | D-02; Revision 9; TD-08 | Challenge purpose binding, status transition, route/validation | FAIL | D-02 menyetujui challenge pendaftaran khusus. `auth.routes.js:30-37` membolehkan satu kontak saja; `:75-94` tidak menunjukkan purpose binding atau perubahan status. Handler tetap gated. | Kontrak berbeda dari policy; jika gate dibuka tanpa koreksi, payload dapat tidak mencerminkan identitas wajib dan tujuan challenge tidak terbukti. | Selaraskan kontrak dan desain purpose/status sebelum penggunaan; jangan aktifkan route. | F-SEC-01; `BackEnd/src/modules/auth/auth.routes.js:18-94`; 7D-06 §3 D-02 |
| SEC-04 | Apakah lifecycle OTP, batas yang disetujui, dan digit produksi TBD diterapkan aman? | Revision 9; TD-08; D-05 | Lifecycle design, state/concurrency evidence | FAIL | Verify/resend tetap gated dan provider inactive. Validator `auth.routes.js:87-89` menerima 4-8 digit, padahal digit produksi TBD. Enforcement lifecycle tidak ditemukan. | Rentang dapat dibaca sebagai kontrak digit produksi dan tidak membuktikan expiry, attempt, use-once, replacement, cooldown, atau limits. | Hapus interpretasi rentang sebagai keputusan di kontrak berwenang; buktikan lifecycle sebelum implementasi tanpa memilih digit. | F-SEC-02; `auth.routes.js:75-107`; `otpProvider.js:3-24`; Revision 9 §12.6 |
| SEC-05 | Apakah limit per identity dibedakan dari limit tambahan per akun/sumber dan abuse dipertimbangkan tanpa angka asumsi? | TD-08; account/source limits TBD | Abuse analysis; limiter design | PARTIAL | Limiter umum mengelompokkan berdasarkan IP dan path, tersimpan di memori; auth router memakai limiter umum. Kontrol OTP per identity/account tidak ditemukan; limit tambahan tetap TBD. | Limiter umum tidak membuktikan policy OTP atau kontrol terdistribusi/berbasis akun. | Rancang kontrol terpisah; nilai tambahan menunggu Owner. | F-SEC-03; `rateLimiter.js:3-51`; `auth.routes.js:11-16`; 7D-06 §4 |
| SEC-06 | Apakah replay, race resend/verify, cross-account/process challenge use, expiry/replacement, dan callback replay ditangani? | TD-08; TD-16/17 bila persistence | State/atomicity design, negative specifications | NOT REVIEWED | Implementasi challenge/persistence/callback tidak ditemukan; verify/resend gated. Static inspection tidak membuktikan replay, race, atomic consume, atau callback handling. | UNASSESSED: tidak ada lifecycle implementasi untuk diuji secara statis. | Sediakan state/atomicity design dan negative cases; tidak ada test dijalankan di review ini. | `auth.routes.js:75-107`; `otpProvider.js:3-24`; 7D-03 §§7-8, 13 |
| SEC-07 | Apakah password handling melindungi credential, reset/history, dan tidak menambah parameter Argon2id yang belum disetujui? | TD-09; TD-16/19 | Password design, storage/access/logging controls | NOT REVIEWED | Pencarian statis `BackEnd/src` tidak menemukan hash/verify/password-history implementation; reset endpoint hanya validator dan gated handler. | UNASSESSED: tidak ada kontrol penyimpanan/verifikasi untuk dinilai. | Sediakan desain saat fase berwenang; Argon2id tetap pilihan konseptual tanpa parameter baru. | `auth.routes.js:155-195`; Revision 9 §12.6; 7D-06 §4 |
| SEC-08 | Apakah batas JWT, secret custody, claims/expiry, dan error handling ditinjau tanpa memakai secret produksi? | D-01/D-04; TD-08/09 | Static `jwt.js`, `authenticate.js`, env structure | PARTIAL | `jwt.js` membatasi HS256, expiry/nbf/issuer/audience, signature compare constant-time, dan pemeriksaan secret. Env mewajibkan secret production; nilainya tidak dibaca. Token/key lifecycle belum disetujui. | Helper tidak membuktikan custody/rotation atau keseluruhan issuance policy aman. | Security specialist review desain token/secret sebelum penggunaan; jangan buat token atau gunakan secret. | F-SEC-04; `jwt.js:1-30,52-100,102-178`; `env.js:91-130,160-176` |
| SEC-09 | Apakah revocation tidak bergantung pada callback default false dan session policy dibedakan dari token lifetime? | TD-09; TD-16/17/19 | Revocation callback, session design, device policy | PARTIAL | `authenticate.js:5-8` default callback selalu false dan `app.js:35-38` meneruskan opsi tanpa persistence; device-limit/session store tidak ditemukan. Gate tetap menahan penggunaan. | Jika dipakai tanpa override, revoked session tidak akan terdeteksi; kebijakan sesi belum terbukti. | Jangan gunakan operasional; rancang persistence/revocation dan device enforcement lalu review ulang. | F-SEC-05; `authenticate.js:5-8,107`; `app.js:35-38`; Revision 9 §12.6 |
| SEC-10 | Apakah authentication dipisahkan dari authorization dan guard dinilai tanpa menganggap permission disetujui? | TD-10/26/29; D-04 | `authorize.js`, route guards, permission policy | PARTIAL | Middleware menyediakan role/client guard, Manager GET/HEAD-only, Driver verification dan permission default-deny. Admin/Manager routes memasang guard; tidak ada runtime/test hasil. Role provisioning dan granular permission tetap terbuka. | Keberadaan fungsi tidak membuktikan cakupan seluruh endpoint atau kelengkapan policy. | Backend/Security reviewer petakan seluruh route; pertahankan gate TD-10/26/29. | `authorize.js:1-79`; `manager.routes.js:27-28`; `admin.routes.js`; 7D-06 §6 |
| SEC-11 | Apakah recovery kedua kanal hilang memerlukan identity check tambahan, approval, session revoke, password baru, re-verification, audit, dan prosedur terdefinisi? | Revision 9; TD-08/09/10/26/29/19 | Workflow, evidence standard, reviewer/access, escalation | PARTIAL | Blueprint §10 menjelaskan prinsip dan alur konseptual, tetapi workflow operasional, standar bukti, reviewer, eskalasi dan pemisahan tugas tidak ditemukan; reset endpoints gated. | UNASSESSED: prosedur tidak cukup untuk menilai account-takeover/denial risk. | Lengkapi workflow serta privacy/access review; otoritas reviewer tetap perlu ditentukan. | Revision 9 §12.6; 7D-06 §§3-4; `auth.routes.js:155-195`; 7D-03 §10 |
| SEC-12 | Apakah audit/logging meminimalkan data, membatasi reader dan mengikuti retensi yang disetujui? | TD-19; TD-28 bila lokasi; TD-29; TD-18 bila notifikasi | Logging/audit design, reader matrix, retention | PARTIAL | Request logger mencatat method/path/status/role/requestId/duration; error logger hanya nama error. Model event auth/OTP/recovery, reader matrix dan retensi tidak ditemukan. TD-19/29 tetap terbuka. | Sanitasi dasar ada, tetapi akses, retensi dan cakupan audit keamanan tidak terbukti. | Tinjau allowlist field, path identifiers, reader access dan lifecycle bersama Security/Privacy/Owner. | F-SEC-07; `requestLogger.js:1-31`; `errorHandler.js:35-55`; Revision 9 §12.6 |
| SEC-13 | Apakah fixed-code demo benar-benar lokal, tanpa pesan, terpisah dari produksi, dan 30s demo tidak menggantikan 60s production? | D-03; TD-08 | Demo code/UI, config and deployment boundary | PARTIAL | Customer repository menyebut lokal/no API-message, fixed code dan cooldown 30s; Driver memakai local repository/fixed code. Build/deployment isolation tidak terbukti. Customer source memuat konstanta kontak/nama; apakah sintetis tidak dapat dipastikan, nilainya tidak disalin ke laporan. | Demo dapat tertukar bila boundary distribusi lemah; konstanta berpotensi memuat PII. | Verifikasi asal/sintetisnya secara privat dan pastikan demo tidak ikut build operasional; jaga production 60s terpisah. | F-SEC-08; `demo_auth_repository.dart:4-39,103-139`; `driver_app_controller.dart:7,72-88,180-187`; D-03 |
| SEC-14 | Apakah negative specifications mencakup identifier, OTP lifecycle, limits, callbacks, sessions, recovery, RBAC, Manager dan leakage? | TD-08/09/10/26/29; D-05 | Test plan and existing test source; execution evidence separate | PARTIAL | Blueprint §13 memberi T01-T24 untuk OTP/session/recovery/RBAC/logging, tetapi T02a masih memakai klarifikasi bootstrap lama yang disupersede D-02. Test source hanya mencakup sebagian perilaku auth/RBAC/JWT; test tidak dijalankan. | Test source bukan hasil kontrol; abuse cases masih kurang bukti. | Lengkapi test matrix; jalankan hanya setelah otorisasi terpisah di lingkungan terisolasi. | `authAndRbac.test.js:67-210`; `securityReview.test.js:51-299`; execution: NONE |
| SEC-15 | Apakah evidence, risk, recommendations dan outcome dicatat tanpa menganggap checklist sebagai gate approval? | Semua gate terkait; review outcome saja | Source versions/hashes, diagrams, test evidence, Owner record | PARTIAL | Inspeksi statis dan findings didokumentasikan; tidak ada reviewer manusia independen, specialist validation, test result atau closure evidence. | Ini bukan sertifikasi Security maupun persetujuan risiko/gate. | Minta Security specialist melakukan recheck dan mencatat otoritas serta disposition. | Laporan 7D-07B §§2-8; evidence hash register |## 5. Bukti yang perlu disiapkan reviewer

- Revision 9 and Phase 7D-06 Owner Decision Record.
- Current static source snapshot for auth routes, JWT/authentication/authorization middleware, OTP stub, environment/config, audit/logging, rate limiter, and DB gate stub.
- Data-flow and threat model including registration proof vs login OTP, account recovery, sessions, provider callback boundary, and demo/production separation.
- Proposed—not assumed—OTP verifier, attempt/rate-limit, token/session/revocation, secret handling, authorization, audit/privacy, and recovery designs.
- Negative/security test plan and separately authorized evidence if tests are later run. This package contains no test results.
- TD-19, TD-28, TD-29, TD-10/26 and TD-18 decisions where applicable.

## 6. Temuan, risiko, rekomendasi, dan keputusan reviewer

Catat setiap temuan dengan ID checklist, severity (Critical/High/Medium/Low/Informational), bukti yang dirujuk, dampak, rekomendasi, owner/assignee, dan status tindak lanjut. Severity diisi hanya jika dapat ditopang bukti; status finding tetap OPEN sampai ada closure evidence dan recheck.

| Finding ID | Checklist ID | Severity | Finding/evidence | Risk/impact | Recommendation | Owner/reviewer | Status |
|---|---|---|---|---|---|---|---|
| F-SEC-01 | SEC-03 | Medium | Registration validator accepts one identifier; see 7D-07B §5. | Contract mismatch; handler remains gated. | Align contract before use. | Pending assignment | OPEN |
| F-SEC-02 | SEC-04 | Medium | Validator accepts 4-8 OTP digits while production digit count is TBD; see 7D-07B §5. | Unapproved contract range. | Keep digits TBD and correct contract before use. | Pending assignment | OPEN |
| F-SEC-03 | SEC-05 | Medium | Generic IP/path limiter is not OTP identity/account/source control; see 7D-07B §5. | Approved abuse limits not evidenced. | Design controls; new values need Owner. | Pending assignment | OPEN |
| F-SEC-04 | SEC-09 | High (conditional on use) | Default revocation callback returns false; see 7D-07B §5. | Revoked sessions not rejected if used without override. | Keep gated; design persistence/revocation. | Pending assignment | OPEN |
| F-SEC-05 | SEC-12 | Medium | Auth audit event, reader and retention design not evidenced; see 7D-07B §5. | Security event access/retention unknown. | Complete design with authorities. | Pending assignment | OPEN |
| F-SEC-06 | SEC-13 | UNASSESSED | Demo has contact/name-like constants; provenance unknown; values withheld. | Potential PII; cannot rate without provenance. | Verify privately. | Pending assignment | OPEN |
| F-SEC-07 | SEC-01/06/07/11 | UNASSESSED | Threat model, lifecycle, password and recovery evidence gaps; see 7D-07B §5. | Risk cannot be scored from absent evidence. | Provide evidence for specialist review. | Pending assignment | OPEN |
| F-SEC-08 | SEC-14 | Medium | Blueprint has OTP/session/recovery cases but T02a is stale after D-02; source tests are partial and unrun. | Spec inconsistency and no execution evidence. | Reconcile blueprint and extend tests only in an authorized phase. | Pending assignment | OPEN |### Status hasil Security Review

- [ ] PASS
- [ ] PASS WITH CONDITIONS
- [x] FAIL
- [ ] NOT REVIEWED

Review performed: Codex static repository inspection; independent human specialist: NOT RECORDED.  Tanggal: 14 Desember 2026.  Referensi: laporan Phase 7D-07B.

Status review ini bukan persetujuan gate. TD-08/09 tetap BLOCKED sampai proses keputusan terpisah menutup persyaratan yang relevan.

## 7. Gate dan nilai TBD

| Item | Status yang harus dipertahankan |
|---|---|
| TD-08 / TD-09 | Implementation BLOCKED; kebijakan konseptual approved tidak berarti implementasi approved. |
| TD-10 / TD-26 / TD-29 | Tetap sesuai register otoritatif; provisioning, granular permission/MFA unresolved. |
| TD-16 / TD-17 | Tidak berubah; schema/DDL dan full DB/migration gate blocked; TD17-01 pending environment confirmation. |
| TD-18 / TD-19 / TD-28 | Tetap TBD/conditional sesuai ruang lingkup notification, retention/privacy, dan location. |
| OTP digit, account/source limits, providers, token/session/revocation design, recovery details | Tetap TBD. |
| Phase 7D | NOT STARTED — NOT AUTHORIZED. |

## 8. Kriteria hasil review

- **PASS:** seluruh scope yang ditinjau memiliki bukti cukup, tidak ada risiko yang menghalangi batas yang diminta, dan temuan ditutup/diterima oleh pihak berwenang. Tidak membuka gate otomatis.
- **PASS WITH CONDITIONS:** ada tindakan bersyarat, owner dan tenggat harus dicatat; tidak mengizinkan penggunaan sebelum kondisi dipenuhi dan gate terpisah ditutup.
- **FAIL:** ada temuan yang menghalangi keamanan/policy atau bukti tidak memadai untuk penggunaan berikutnya.
- **NOT REVIEWED:** reviewer belum melakukan/menyelesaikan pemeriksaan. Ini status awal checklist.

Status item di atas hanya menyatakan hasil static evidence review. Checklist tidak menyatakan human specialist certification; findings tetap OPEN dan tidak ada gate yang dibuka.

## 9. Batas otorisasi

Checklist ini tidak mengizinkan source/config/test/database/schema/migration changes, server/app execution, secret use, OTP/JWT activation, provider integration, atau gate opening. Phase 7D tetap NOT STARTED — NOT AUTHORIZED.
