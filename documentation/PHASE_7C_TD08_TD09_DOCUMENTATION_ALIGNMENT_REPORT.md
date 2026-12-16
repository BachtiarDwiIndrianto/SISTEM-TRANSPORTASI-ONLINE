# Phase 7C TD-08/TD-09 Documentation Alignment Report

**Project:** OJEK ONLINE  
**Baseline keputusan:** Owner Decision Record Revision 9  
**Audit acuan:** `PHASE_7C_TD08_TD09_DOCUMENTATION_AUDIT_REPORT.md`  
**Mode:** DOCUMENTATION-ONLY UPDATE  
**Status:** DOCUMENTATION ALIGNMENT COMPLETED — IMPLEMENTATION GATES UNCHANGED AND STILL BLOCKED

## 1. Ringkasan perubahan

Empat dokumen utama telah diselaraskan dengan policy konseptual Owner Revision 9. Narasi lama yang menyebut identitas, kanal/limit OTP, penggunaan password, atau sesi sebagai keputusan konseptual yang belum diputuskan telah diperbarui. Pilihan teknis yang belum diputuskan tetap OPEN/TBD, dan persetujuan policy tidak dinyatakan sebagai izin implementasi.

Dokumen yang diperbarui:

- `PRD_SistemTransportasiOnline.md` — mencatat policy TD-08/TD-09 pada ruang lingkup autentikasi, memperbarui status FR-01/02/03 dan daftar D-07/D-08, serta membedakan keputusan konseptual dari detail teknis dan gate.
- `API_SPECIFICATION.md` — memperbarui alur registrasi, verifikasi OTP, login, sesi dan password hashing; menandai body, response, token, endpoint, dan integrasi sebagai sketsa/gated bila belum disetujui.
- `TECHNICAL_PLAN.md` — memperbarui ringkasan auth, dependency provider, pemetaan TD-08/09, dan status fase; adapter `OtpProvider` tetap rekomendasi teknis.
- `DATABASE.md` — memperbarui policy identitas/password/OTP dan menjelaskan bahwa definisi kolom/table merupakan sketsa; schema fisik, nullability, storage, DDL, dan migration tetap gated.

## 2. Temuan audit F-01 sampai F-06

| ID | Temuan audit | Hasil | Perubahan utama |
|---|---|---|---|
| F-01 | API menyatakan identitas, kanal, timing dan limit OTP belum dikunci | **RESOLVED** | Bagian E.1 dan endpoint auth kini merujuk policy Revision 9; provider dan integrasi tetap TBD/nonaktif. |
| F-02 | API/Technical Plan belum merekam password+OTP untuk empat role dan pilihan Argon2id | **RESOLVED** | Argon2id dan autentikasi empat role dicatat sebagai policy konseptual; registrasi publik tetap hanya Customer/Driver. |
| F-03 | Detail sesi, reset, pemulihan, perangkat, keamanan akun dan penghapusan belum lengkap | **RESOLVED** | Idle/max session, batas perangkat, lockout, re-authentication, pencabutan sesi, recovery, account deletion, notifikasi, audit, Admin dan Manager telah diringkas. Lifetime token tetap open dan dibedakan dari batas sesi. |
| F-04 | Technical Plan menandai policy TD-08/09 sebagai TBD/Proposed secara luas | **RESOLVED** | Register TD-08/09 membedakan policy konseptual yang disetujui dari detail teknis/produksi dan implementation gate yang BLOCKED. |
| F-05 | Database memberi kesan identitas/password masih opsional dan menawarkan bcrypt | **RESOLVED** | Policy kedua identitas wajib dan Argon2id dicatat; nullability serta sketsa tabel tetap belum disahkan di bawah TD-16/17. |
| F-06 | PRD D-07/D-08 meminta keputusan yang sudah dicatat Revision 9 | **RESOLVED** | Deskripsi D-07/D-08 serta status FR terkait kini menyatakan policy konseptual telah disetujui, sementara provider dan detail teknis tetap open. |

## 3. Keputusan Owner yang diselaraskan

Dokumen mencatat, sebagai **OWNER-APPROVED CONCEPTUAL POLICY**, kewajiban nomor HP dan email saat registrasi; verifikasi salah satu untuk menyelesaikan registrasi; login dengan identitas terverifikasi; password + OTP untuk empat role; kanal konseptual SMS, WhatsApp, email dan simulasi lokal; multi-provider/failover pada kanal yang sama tanpa perpindahan otomatis; batas dan keamanan OTP; perubahan identitas; kebijakan password Argon2id; batas sesi dan perangkat; pemulihan; penghapusan akun; audit tindakan sensitif; serta Manager Read-Only.

## 4. Open items yang tetap TBD

- Provider OTP aktual, primary/backup operasional, biaya, kontrak, kredensial dan konfigurasi produksi.
- Legal, privacy, consent dan compliance pengiriman pesan.
- Detail hash OTP, validasi callback, threat model dan keamanan produksi.
- Prosedur pemulihan jika semua kanal komunikasi tidak tersedia.
- Lifetime access/refresh token, session storage, device identifiers, password-history storage dan implementasi rate limit.
- Nullability/constraint/schema fisik dan desain tabel `users`, `otp_challenges`, `user_sessions`.
- Retensi TD-19, privasi lokasi perkiraan TD-28, permission TD-29, role/provisioning TD-10/26 dan notifikasi/provider TD-18.

## 5. Gate yang tetap BLOCKED

TD-08 dan TD-09 tetap implementation gates BLOCKED. TD-16 dan TD-17 tetap menghalangi schema fisik, DDL dan migration; TD17-01 tetap menunggu konfirmasi lingkungan. TD-19, TD-28, TD-29, TD-10/26 dan TD-18 tetap berlaku sesuai domainnya. Tidak ada provider OTP, autentikasi runtime, endpoint, schema, atau koneksi database yang diaktifkan.

## 6. Validasi dokumentasi

- Empat dokumen diperiksa ulang untuk referensi TD-08/TD-09 dan frasa lama terkait OTP, identitas, bcrypt, password/session, serta status Proposed/TBD.
- Keputusan konseptual dan technical open items diberi label terpisah.
- Batas sesi 30 menit idle dan 7 hari maksimum tidak disamakan dengan lifetime access/refresh token; response token contoh ditandai ilustratif.
- Registrasi publik Customer/Driver dibedakan dari autentikasi empat role dan provisioning Admin/Manager.
- Struktur tabel dan request/response tetap berupa rancangan; persetujuan konseptual tidak membuka schema maupun endpoint.
- Heading dan tabel Markdown pada laporan ini diperiksa secara struktural setelah pembuatan; lebar baris seluruh tabel dalam laporan sesuai. Baris tabel yang kami ubah pada empat dokumen sumber diperiksa terhadap header masing-masing. Pemeriksaan struktural seluruh dokumen juga menemukan ketidaksamaan jumlah kolom pada beberapa tabel lama yang tidak terkait di `TECHNICAL_PLAN.md` dan `DATABASE.md`; temuan itu tidak diubah dalam scope alignment ini.

## 7. Worktree dan daftar file

Pada awal pekerjaan, `git status --short --untracked-files=all` memuat **407 entri**. Worktree tidak bersih dan perubahan yang telah ada dipertahankan. Keempat dokumen sumber sudah berstatus `M` pada baseline; laporan alignment ini belum ada.

Perubahan isi yang dilakukan pada tugas ini:

- `documentation/PRD_SistemTransportasiOnline.md`
- `documentation/API_SPECIFICATION.md`
- `documentation/TECHNICAL_PLAN.md`
- `documentation/DATABASE.md`
- `documentation/PHASE_7C_TD08_TD09_DOCUMENTATION_ALIGNMENT_REPORT.md` (dibuat)

Sesudah pekerjaan, status/path keempat dokumen sumber tetap `M`; satu path baru ialah `?? documentation/PHASE_7C_TD08_TD09_DOCUMENTATION_ALIGNMENT_REPORT.md`. Jumlah akhir worktree **408 entri**, naik satu dari baseline. Tidak ada path baseline yang sengaja dihapus atau diubah statusnya. Dokumen Revision 9 dan laporan audit tidak diubah.

## 8. Konfirmasi batas pekerjaan dan status akhir

Tidak ada perubahan source code, route/endpoint runtime, schema manifest, migration, dependency, lockfile, konfigurasi, frontend, database, koneksi MySQL, provider OTP, ataupun gate approval. Tidak ada DDL, migration, query, atau instalasi dependency yang dijalankan. Phase 7C implementation tetap **BLOCKED**.

**DOCUMENTATION ALIGNMENT COMPLETED — IMPLEMENTATION GATES UNCHANGED AND STILL BLOCKED.**
