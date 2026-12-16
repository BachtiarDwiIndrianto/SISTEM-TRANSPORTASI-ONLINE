# Phase 7D-07 — Backend / Architecture Review Checklist

**Project:** OJEK ONLINE  
**Tanggal persiapan:** 14 Desember 2026  
**Tanggal review statis:** 14 Desember 2026  
**Jenis dokumen:** Checklist review statis Codex (bukan persetujuan specialist manusia)  
**Review status:** REVIEWED (STATIC, CODEX) - FAIL  
**Phase 7D:** NOT STARTED — NOT AUTHORIZED  
**TD-08 / TD-09:** IMPLEMENTATION BLOCKED

## 1. Tujuan dan ruang lingkup

Checklist ini dipakai untuk review Backend/Architecture statis terhadap scaffold autentikasi, registrasi, OTP, session, authorization, dan integrasi backend. Pemeriksaan dilakukan tanpa menjalankan server, test, build, migration, DB, atau provider. Checklist bukan persetujuan desain teknis, gate, atau implementasi.

## 2. Keputusan Owner D-01 sampai D-05

Menurut `documentation/PHASE_7D_06_OWNER_DECISION_RECORD_AND_CONSISTENCY_AUDIT.md` (OWNER APPROVED, batas tercatat):

- **D-01:** scaffold auth boleh dipertahankan gated/non-produksi. Tidak mengizinkan aktivasi autentikasi atau secret produksi.
- **D-02:** registrasi mensyaratkan nomor HP dan email diberikan; pendaftaran selesai setelah satu identifier terverifikasi; identifier lain tetap belum verified. Challenge pendaftaran adalah proof kepemilikan identifier kandidat, bukan OTP login. Provider/integrasi produksi, digit OTP produksi, dan limit tambahan akun/sumber tidak disetujui.
- **D-03:** simulasi lokal demo only, tanpa pesan sungguhan; cooldown demo Customer 30 detik, produksi 60 detik, digit OTP produksi TBD.
- **D-04:** JWT/authentication/authorization scaffold gated/non-produksi; tidak operasional; tanpa secret produksi. Revocation belum siap. Manager Read-Only.
- **D-05:** seluruh koreksi prasyarat sebelum implementasi autentikasi dikonfirmasi; nilai TBD tidak diisi; review Security/Backend tetap diperlukan.

## 3. Checklist arsitektur dan implementasi

Status berdasarkan inspeksi statis Codex. Keberadaan source/test bukan bukti runtime PASS.

| ID | Area / pertanyaan pemeriksaan | Status | Temuan reviewer | Risiko | Rekomendasi reviewer | Referensi bukti |
|---|---|---|---|---|---|---|
| ARC-01 | Router auth dipasang dan handler fitur tetap gated; tidak ada aksi sebelum gate handler. | PASS | `app.js` memasang security/requestId/logger/parser dan semua router API termasuk auth; semua endpoint auth mengembalikan gated handler. | Runtime belum dieksekusi. | Pertahankan wiring gated. | `BackEnd/src/app.js`, `BackEnd/src/server.js`, `BackEnd/src/modules/auth/auth.routes.js` |
| ARC-02 | Kontrak registrasi mensyaratkan nomor HP dan email, bukan salah satu; public signup Admin/Manager dilarang. | FAIL | Validator menerima phone atau email (salah satu) tetapi signup admin/manager diblokir 403 di handler. | Kontrak drift dari D-02. | Wajibkan phone+email; pertahankan blokir role admin/manager. | `auth.routes.js:22-73`, D-02 7D-06/Rev9 addendum |
| ARC-03 | Registration proof dipisah dari login OTP; challenge membuktikan candidate identifier; verified berubah setelah proof berhasil. | NOT REVIEWED | Tidak ada implementasi challenge/persistence/state transition; endpoint hanya validator+gated. | Bukti perilaku tidak ada. | Desain purpose-bound proof terpisah sebelum implementasi. | `auth.routes.js`, no auth persistence module |
| ARC-04 | Registrasi selesai setelah satu identifier verified; yang lain tetap unverified; login OTP hanya ke verified/available identifier. | PARTIAL | Policy terdokumentasi, tidak ada state machine/logic di code. | Implementasi bisa salah menafsirkan. | Modelkan status per identifier saat desain TD-08. | D-02 7D-06, `auth.routes.js` |
| ARC-05 | OTP lifecycle: 5 menit, 5 attempts, one-time, invalidate previous, prod cooldown 60s, identity limits 5/hour and 10/24h. | NOT REVIEWED | Tidak ada lifecycle store/logic. | Kontrol OTP tidak terbukti. | Desain atomic lifecycle + persistence. | `auth.routes.js`, `rateLimiter.js` |
| ARC-06 | Digit produksi tetap TBD; batas tambahan akun/sumber belum diberi angka; identity vs account/source dipisah. | FAIL | Validator OTP menerima 4-8 digit; tidak ada kontrol akun/sumber. | Rentang bisa dianggap keputusan produksi. | Hapus implikasi 4-8 sebagai policy produksi; tetapkan digit TBD. | `auth.routes.js:87-89`, D-02/D-05 |
| ARC-07 | OTP adapter stub/inactive, tanpa credential/network path, tanpa real messages. | PASS | Stub melempar 501; env allowlist hanya `stub`. | Static only. | Pertahankan stub-only. | `otpProvider.js`, `config/env.js`, `integrations/index.js` |
| ARC-08 | Demo Customer/Driver fixed-code local only; demo 30s tidak diwariskan ke produksi. | PARTIAL | Backend tidak punya jalur kirim OTP nyata; isolasi build/demo frontend/mobile tidak diverifikasi penuh di review ini. | Risiko leakage build/demo tidak terbukti/tidak tertutup. | Verifikasi build isolation di review frontend/mobile. | D-03 7D-06, backend stubs |
| ARC-09 | Token issuance/verification/expiration/refresh/key/claims dipisah dan tidak disimpulkan sebagai policy final. | PARTIAL | JWT sign/verify HS256 + iss/aud/exp/nbf ada; tidak ada issuance/refresh/session store. | Mekanisme bisa disalahpahami sebagai approval. | Tetap gated; desain token policy TD-09 terpisah. | `utils/jwt.js`, `authenticate.js`, `env.js` |
| ARC-10 | Default revocation callback tidak dianggap approved; revocation mencakup event sensitif. | FAIL | `authenticate.js` default `isSessionRevoked` mengembalikan false; `app.js` tidak memberi store. | Sesi revoked bisa lolos jika dipakai tanpa override. | Fail-closed revocation design + persistence sebelum use. | `authenticate.js:5-8,107-117`, `app.js:35-38` |
| ARC-11 | Session persistence, idle/absolute age, device limits, no-auto-eviction, user-selected revocation. | NOT REVIEWED | Tidak ada session store/device policy implementation. | Policy TD-09 tidak enforceable. | Desain persistence/device/session lifecycle. | no session repo/store |
| ARC-12 | Authentication dipisah dari authorization; checks konsisten. | PARTIAL | Middleware auth dan guards terpisah; permission guard default-deny placeholder. | Coverage policy belum lengkap. | Matriks endpoint-permission saat TD-29. | `authenticate.js`, `authorize.js`, routers |
| ARC-13 | Admin/Manager provisioning unresolved; Manager GET/HEAD-only; Driver guards scoped. | PARTIAL | Manager router enforce client+role+read-only+export blocked; admin permission-guarded; driver verified guard ada. | Provisioning/authority belum final. | Pertahankan boundary; jangan asumsi provisioning. | `manager.routes.js`, `admin.routes.js`, `drivers.routes.js`, `auth.routes.js` |
| ARC-14 | Rate limiting membedakan identity/account/source; tidak mengklaim generic limiter memenuhi OTP policy. | PARTIAL | Limiter generik in-memory IP+path dengan cap bucket. | Tidak cukup untuk policy OTP. | Desain limit berlapis; tanpa angka baru tanpa Owner. | `rateLimiter.js`, `auth.routes.js` |
| ARC-15 | Error/audit/log aman/minimized; retention/readers unresolved. | PARTIAL | Request logger minim; error handler sembunyikan detail; audit redact sensitive keys. Belum ada event model/retention. | Governance belum lengkap. | Definisikan schema event/redaction/retention. | `requestLogger.js`, `errorHandler.js`, `audit.js` |
| ARC-16 | DB operations fail-closed; TD-16/17 eksplisit; tidak ada hidden DB path. | PASS | DB client selalu throw 501; env rejects DB_ENABLED=true; no DB usage in auth path. | Static only. | Pertahankan fail-closed. | `db/databaseClient.js`, `config/env.js`, `rg` auth path |
| ARC-17 | Request validation sesuai Owner policy; tidak menyajikan 4-8 digit/demo sebagai production contract; error non-enumerating. | FAIL | Mismatch phone/email dan 4-8 digit OTP; error shape umum. | Kontrak salah. | Selaraskan dengan D-02/D-05. | `auth.routes.js` |
| ARC-18 | Tests sebagai spesifikasi, tidak dijalankan; negative cases tercakup. | PARTIAL | Ada test auth/RBAC dan security source; tidak dijalankan; coverage OTP lifecycle/D-02 contract/revocation persistence belum ada. | False confidence. | Tambah test setelah desain disetujui; jalankan hanya jika diotorisasi. | `tests/authAndRbac.test.js`, `tests/securityReview.test.js` |
| ARC-19 | Dependency/scripts/env/secrets/provider allowlist/DB flags/server launch dipahami tanpa aktivasi. | PASS | No DB/auth provider deps; env stub-only and DB disabled; secrets empty. | Perlu disiplin operasional. | Jangan jalankan/start. | `package.json`, `.env.example`, `env.js`, `server.js` |
| ARC-20 | Traceability ke Owner decisions dan gates. | PARTIAL | Gate refs ada di code/docs; beberapa kontrak code divergen dari D-02/D-05. | Traceability tidak konsisten penuh. | Reconcile kontrak scaffold dengan D-02/D-05. | 7D-06, Rev9 addendum, 7D-07B, code refs |

## 4. Bukti yang diperiksa reviewer

- 7D-06 Owner decision record, Rev9 alignment addendum, 7D-07A, 7D-07B, 7D-03/04/05, TECHNICAL_PLAN.
- `BackEnd/src/app.js`, `server.js`, auth route/middlewares/utils/config/db/integration/health/router guards/tests.
- Static search for DB usage in auth path; no test/server/DB run.

## 5. Temuan reviewer dan keputusan

| Finding ID | Checklist ID | Severity | Finding/evidence | Risk/impact | Recommendation | Status |
|---|---|---|---|---|---|---|
| F-ARC-01 | ARC-02, ARC-17 | Medium | Registration validator accepts phone or email only. | Contract drift vs D-02. | Require both phone and email. | OPEN |
| F-ARC-02 | ARC-03, ARC-04 | High | No registration-proof purpose/state transition implementation. | Cannot prove D-02 flow. | Design state model before implementation. | OPEN |
| F-ARC-03 | ARC-05 | High | No OTP lifecycle persistence/atomicity controls. | OTP abuse/race risk unproven. | Design atomic OTP lifecycle. | OPEN |
| F-ARC-04 | ARC-06, ARC-17 | Medium | OTP validator allows 4-8 digits while production digit TBD. | Unapproved contract drift. | Keep digit TBD. | OPEN |
| F-ARC-05 | ARC-08 | UNASSESSED | Demo/build isolation not fully provable from backend static review. | Possible demo leakage. | Verify mobile/frontend build isolation. | OPEN |
| F-ARC-06 | ARC-09 | Medium | JWT mechanism exists without approved issuance/refresh/session policy. | Misread as approved auth. | Keep gated/non-operational. | OPEN |
| F-ARC-07 | ARC-10 | High (conditional) | `isSessionRevoked` defaults to false. | Revoked sessions accepted if reused unsafely. | Fail-closed revocation store required. | OPEN |
| F-ARC-08 | ARC-11 | High | No session persistence/device/timeout controls. | TD-09 unenforceable. | Design session policy/storage. | OPEN |
| F-ARC-09 | ARC-12, ARC-13 | Medium | Permission/provisioning model incomplete; manager read-only present. | Authz gaps on expansion. | Define TD-10/26/29 matrix. | OPEN |
| F-ARC-10 | ARC-14 | Medium | Generic in-memory IP/path limiter only. | OTP limits not enforceable. | Layered limits per policy. | OPEN |
| F-ARC-11 | ARC-15 | Medium | Audit/log governance incomplete. | Sensitive-event governance gap. | Define event/retention/redaction rules. | OPEN |
| F-ARC-12 | ARC-18 | Medium | Tests not run and coverage gaps. | No runtime assurance. | Add/run only with authorization. | OPEN |

### Hasil Backend / Architecture Review

- [ ] PASS
- [ ] PASS WITH CONDITIONS
- [x] FAIL
- [ ] NOT REVIEWED

Reviewer: Codex (static review; not human specialist)  Tanggal: 14 Desember 2026  Referensi: `PHASE_7D_07C_BACKEND_ARCHITECTURE_REVIEW_REPORT.md`

Checklist ini bukan persetujuan API, schema, gate, atau implementasi.

## 6. Gate dan keputusan TBD yang wajib dipertahankan

| Gate / nilai | Status yang dipertahankan |
|---|---|
| TD-08 / TD-09 | Conceptual policy Owner-approved; implementation BLOCKED. |
| TD-10 | Status otoritatif tetap: Manager Read-Only, detail authority belum selesai. |
| TD-26 | OPEN/TBD untuk model role dan provisioning. |
| TD-29 | TBD untuk granular permissions/MFA. |
| TD-16 | Physical schema/DDL PROPOSED / NOT APPROVED; BLOCKED. |
| TD-17 | Partial only; full DB/migration gate BLOCKED; TD17-01 PENDING — ENVIRONMENT CONFIRMATION REQUIRED. |
| TD-18/19/28 | Tetap TBD/conditional sesuai notification, retention/privacy, dan location scope. |
| OTP digit produksi; account/source limits; production provider/integration | Tetap TBD. |
| Token format/lifetime/refresh; session persistence/revocation | Belum disetujui. |
| Phase 7D | NOT STARTED — NOT AUTHORIZED. |

## 7. Kriteria hasil review

- **PASS:** bukti cukup dan tidak ada temuan blocker. Tidak membuka gate.
- **PASS WITH CONDITIONS:** syarat terdefinisi; tidak mengizinkan penggunaan sebelum syarat/gate selesai.
- **FAIL:** ketidaksesuaian/risiko/kekurangan bukti menghalangi status yang diminta.
- **NOT REVIEWED:** pemeriksaan belum selesai.

## 8. Batas otorisasi

Dokumen ini hanya mencatat review statis. Tidak ada source/config/dependency/test/db/schema/migration/gate/runtime yang diubah. Phase 7D tetap NOT STARTED — NOT AUTHORIZED.
