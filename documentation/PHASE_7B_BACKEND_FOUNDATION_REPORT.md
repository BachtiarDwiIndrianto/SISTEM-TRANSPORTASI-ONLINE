# Phase 7B Backend Foundation Report

**Project:** OJEK ONLINE
**Date:** 13 December 2026
**Scope:** Non-persistent backend foundation in `BackEnd` only.
**Status:** **COMPLETE WITH BLOCKERS**
**Meaning:** The limited Phase 7B scope is complete and tested. Persistence, auth, domain APIs, integrations, CSV export, and later phases remain blocked by open decisions.

---

## 1. Ringkasan Eksekutif

Phase 7B memperbaiki fondasi backend tanpa membuka database, gate, atau integrasi. Pekerjaan yang selesai:

- Migration guard sekarang sadar batch, memakai registry gate, menolak gate unknown, unregistered, atau missing, dan selalu fail-closed karena migration tool belum dikonfigurasi.
- Konflik `ratings` dan TD-21 diselesaikan pada manifest runtime: `ratings` tidak lagi ada di `CORE_TABLES`, tetap deferred dengan gate TD-21, dan tidak ada di batch eksekusi mana pun.
- `/health` sekarang hanya melaporkan liveness proses. `/ready` dan `/api/v1/ready` melaporkan readiness dependensi secara jujur dan mengembalikan `503` selama database dan integrasi tidak aktif.
- Validasi environment diperketat: `DB_ENABLED=true` ditolak, provider eksternal ditolak selama stub, secret production wajib ada, dan pesan error tidak membocorkan nilai sensitif.
- Logging dan error handling dipertahankan aman: request ID, penghapusan query string, redaksi data sensitif, batas payload `100kb`, dan tidak ada message atau stack error yang bocor.
- Dokumentasi draft dibuat untuk konvensi API, status adapter frontend, konvensi test dan CI, kebijakan data sintetis, serta catatan alignment keputusan.
- Secret guardrail ditambahkan melalui `.gitignore` di root dan `BackEnd`.

Hasil pengujian: `npm run check` PASS, seluruh suite backend PASS dengan 49 test, 7 suite, 0 gagal, dan suite security PASS dengan 9 test, 1 suite, 0 gagal. Tidak ada test database, migration, frontend, atau browser yang dijalankan karena berada di luar batas dan dilarang pada fase ini.

**Kesimpulan:** Phase 7B selesai untuk lingkup non-persisten. Status keseluruhan tetap **COMPLETE WITH BLOCKERS** karena seluruh pekerjaan persistence, auth, domain API, integrasi, CSV, dan frontend tetap memerlukan keputusan pemilik dan gate terkait.

---

## 2. File yang Diubah

### 2.1 File source yang diubah

| File | Perubahan |
|---|---|
| `BackEnd/src/db/migrationPlan.js` | Guard batch-aware, registry gate, penolakan gate unknown/unregistered/missing, status tool eksplisit, agregasi `pendingDecisions`, dan pemisahan ratings dari batch. |
| `BackEnd/src/db/schemaManifest.js` | `ratings` dihapus dari `CORE_TABLES`, tetap di `DEFERRED_TABLES` dengan TD-21, dan komentar status deferred diperjelas. |
| `BackEnd/src/db/databaseClient.js` | Pesan `MIGRATION_TOOL_NOT_CONFIGURED` diperjelas. Operasi database tetap selalu ditolak. |
| `BackEnd/src/config/env.js` | Validasi environment diperketat, termasuk penolakan `DB_ENABLED=true`, provider eksternal, dan production tanpa secret. |
| `BackEnd/src/modules/health/health.routes.js` | `/health` dipisahkan sebagai liveness proses. `/ready` dan `/api/v1/ready` ditambahkan dengan status dependensi yang jujur. |
| `BackEnd/src/middlewares/errorHandler.js` | Envelope error dipertahankan, logging error hanya nama dan request ID, serta tidak membocorkan message atau stack. |
| `BackEnd/src/middlewares/requestLogger.js` | Path log tanpa query string atau fragment, pembatasan panjang path, dan field log minimal. |
| `BackEnd/src/tests/dbGates.test.js` | Test manifest dan migration guard disesuaikan dengan kontrak baru serta ditambah negative gate tests. |

### 2.2 File test baru

| File | Isi |
|---|---|
| `BackEnd/src/tests/phase7bFoundation.test.js` | Test health, readiness, request ID, payload limit, log redaction, error leakage, validasi environment, dan database credential exposure. |

### 2.3 Dokumentasi baru

| File | Status |
|---|---|
| `documentation/API_CONVENTIONS_DRAFT.md` | DRAFT, bukan kontrak final. |
| `documentation/BACKEND_TEST_CI_CONVENTIONS.md` | Konvensi draft untuk test dan CI non-persisten. |
| `documentation/FRONTEND_ADAPTER_STATUS_PHASE_7B.md` | Status sumber data frontend, tanpa koneksi baru. |
| `documentation/PHASE_7B_DECISION_ALIGNMENT_NOTES.md` | Catatan alignment wallet, QRIS, ratings, guard, readiness, dan keputusan terbuka. |
| `documentation/SYNTHETIC_DATA_POLICY_DRAFT.md` | DRAFT dan **NEEDS OWNER CONFIRMATION**. |
| `documentation/PHASE_7B_BACKEND_FOUNDATION_REPORT.md` | Laporan ini. |

### 2.4 Dokumentasi yang disentuh

| File | Perubahan |
|---|---|
| `documentation/DATABASE.md` | Catatan Phase 7B ditambahkan pada klarifikasi `ratings` untuk menandai bahwa temuan batch 0005 sudah diperbaiki pada manifest runtime, tanpa membuka TD-21. |

### 2.5 Secret guardrail

| File | Isi |
|---|---|
| `.gitignore` | `.env`, `.env.*`, log, `.idea`, dan `.DS_Store` di root, dengan pengecualian `.env.example`. |
| `BackEnd/.gitignore` | `.env`, `.env.*`, `node_modules/`, `dist/`, `coverage/`, `storage/private/`, log, dan file editor, dengan pengecualian `.env.example`. |

Tidak ada file dependency, schema SQL, migration, seed, atau frontend yang diubah.

---

## 3. Migration Guard: Sebelum dan Sesudah

### 3.1 Sebelum

- `assertMigrationAllowed()` hanya menerima flag `td16Approved` dan `td17Approved`.
- Gate per batch tidak dibaca, sehingga batch lain bisa lolos dengan approval TD-16 dan TD-17 saja.
- `migrationToolLocked: false` ambigu dan bisa dibaca sebagai "tidak terkunci" atau "siap".
- `pendingDecisions` hanya berisi `['TD-16', 'TD-17']`.
- `ratings` ada di `CORE_TABLES` sekaligus `DEFERRED_TABLES`.
- Batch `0005_cr001_and_phase2_deferred` memasukkan `ratings` tanpa TD-21 pada `requiredGates`.

### 3.2 Sesudah

- `assertMigrationAllowed()` menerima `{ batch, approvedGates }`.
- Batch wajib disebutkan. Batch unknown ditolak.
- Setiap gate pada `requiredGates` harus ada di registry gate yang dikenal.
- Approval untuk gate unknown ditolak dengan `MIGRATION_APPROVAL_UNKNOWN`.
- Approval untuk gate yang dikenal tetapi tidak terdaftar pada batch yang diminta ditolak dengan `MIGRATION_APPROVAL_NOT_REGISTERED`.
- Gate yang belum disetujui ditolak dengan `MIGRATION_BLOCKED_BY_GATE`.
- Plan yang memuat gate atau tabel deferred yang tidak konsisten ditolak dengan `MIGRATION_PLAN_INVALID`.
- `pendingDecisions` sekarang merupakan gabungan seluruh `requiredGates` dari semua batch, tanpa duplikasi.
- `migrationToolConfigured` dan `migrationExecutionAllowed` eksplisit `false`.
- `ddlExecutionAllowed` tetap `false`.
- Semua batch tetap `executed: false`.
- Bahkan bila seluruh gate batch disetujui, eksekusi tetap ditolak dengan `MIGRATION_TOOL_NOT_CONFIGURED`.
- Flag lama `td16Approved` dan `td17Approved` tidak lagi membuka jalan migrasi. Pemanggilan lama gagal dengan `MIGRATION_BATCH_REQUIRED`.

### 3.3 Resolusi ratings dan TD-21

- `ratings` dihapus dari `CORE_TABLES`.
- `ratings` tetap di `DEFERRED_TABLES` dengan status `INACTIVE_MVP` dan gate `TD-21`.
- Tidak ada batch eksekusi yang memuat `ratings`.
- TD-21 tetap muncul di `pendingDecisions` melalui batch complaints dan tetap tercatat pada deferred table.
- Tidak ada schema rating, endpoint rating, atau migrasi rating yang dibuat.

### 3.4 Batas migration guard

Guard ini hanya metadata dan validasi. Tidak ada driver MySQL, ORM, migration runner, koneksi, query, DDL, seed, atau backup. Pembuatan tool migrasi tetap memerlukan TD-16 dan TD-17.

---

## 4. Health dan Readiness

### 4.1 Sebelum

Satu endpoint `/health` mencampur status proses, database, migration, dan integrasi dalam satu respons `status: ok`. Respons itu bisa disalahartikan sebagai kesiapan operasional.

### 4.2 Sesudah

#### `GET /health` dan `GET /api/v1/health`

- Hanya liveness proses.
- Mengembalikan `200` dengan `status: ok`.
- Memuat service, environment, phase, uptime, dan timestamp.
- Tidak memuat klaim database, migration, atau integrasi.

#### `GET /ready` dan `GET /api/v1/ready`

- Mengembalikan `503` selama dependensi belum aktif.
- `data.status` bernilai `not_ready` dan `data.ready` bernilai `false`.
- `reasons` memuat `DATABASE_INACTIVE` dan `INTEGRATIONS_INACTIVE`.
- `checks.database.active` bernilai `false` dan gate database tetap `['TD-16', 'TD-17']`.
- `checks.integrations.active` bernilai `0`.
- Seluruh provider integrasi dilaporkan `active: false` dan `isStub: true`.
- `checks.migration.toolConfigured` dan `executionAvailable` bernilai `false`.
- `checks.migration.pendingDecisions` memuat gate yang belum diputuskan.
- `checks.migration.planErrors` kosong untuk plan yang checked in.
- Bila plan memiliki error, readiness menambahkan `MIGRATION_PLAN_INVALID` dan tetap fail-closed.

Readiness tidak pernah mengklaim MySQL, maps, OTP, push, storage, QRIS, E-Wallet, atau gateway aktif.

---

## 5. Validasi Environment

### 5.1 Perilaku baru

- `NODE_ENV` hanya menerima `development`, `test`, atau `production`.
- `PORT` dan `DB_PORT` harus integer pada rentang yang valid.
- `LOG_LEVEL` harus salah satu nilai yang dikenal.
- `API_PREFIX` harus diawali `/`, tidak boleh berakhir `/`, dan hanya memakai karakter yang diizinkan.
- `CORS_ALLOWED_ORIGINS` tidak boleh memuat wildcard dan setiap entri harus URL http atau https yang valid.
- `RATE_LIMIT_WINDOW_MS`, `RATE_LIMIT_MAX`, dan `AUTH_RATE_LIMIT_MAX` harus integer positif.
- `JWT_ACCESS_SECRET` dan `JWT_REFRESH_SECRET` harus memenuhi aturan secret yang sudah ada bila diisi.
- `NODE_ENV=production` mewajibkan kedua JWT secret diisi dari secret manager.
- `DB_ENABLED=true` ditolak dengan pesan yang menyebut TD-16, TD-17, dan tidak adanya driver MySQL.
- `MAP_PROVIDER`, `OTP_PROVIDER`, dan `PUSH_PROVIDER` hanya menerima `stub` pada fase ini.
- `STORAGE_PROVIDER` hanya menerima `local_private` pada fase ini.
- Nilai `DB_USER` dan `DB_PASSWORD` tidak dibaca ke object config dan tidak pernah muncul pada output config.

### 5.2 Keamanan pesan error

Pesan validasi menyebut nama field dan nilai yang diizinkan, bukan nilai rahasia. Tidak ada password, token, atau connection string yang dicetak.

### 5.3 Yang tidak dilakukan

- Tidak ada pembacaan `.env` nyata pada test.
- Tidak ada pembuatan `.env`.
- Tidak ada aktivasi database.
- Tidak ada pemasangan driver, ORM, atau migration tool.

---

## 6. Keamanan dan Observability

### 6.1 Request ID

- Header `X-Request-Id` yang aman dipertahankan.
- Nilai yang tidak aman diganti UUID.
- Format yang diterima tetap `[A-Za-z0-9._-]{1,128}`.
- Nilai efektif dikembalikan pada response header dan metadata.

### 6.2 Logging

- Path log tidak memuat query string atau fragment.
- Panjang path dibatasi.
- Field log mencakup method, path, status, role bila ada, durasi, timestamp, dan request ID.
- Body request dan response tidak dicatat.
- Query string, token, password, OTP, cookie, dan nomor dokumen tidak dicatat.

### 6.3 Error handling

- Envelope error tetap `{ error: { code, message, details }, requestId }`.
- Malformed JSON menghasilkan `400 INVALID_JSON`.
- Payload melebihi batas menghasilkan `413 PAYLOAD_TOO_LARGE`.
- Route tidak dikenal menghasilkan `404 NOT_FOUND`.
- Error tak terduga menghasilkan `500 INTERNAL_SERVER_ERROR`.
- Log error tak terduga hanya memuat nama error, request ID, dan timestamp. Message dan stack tidak dicatat atau dikirim ke klien.

### 6.4 Batas payload dan redaksi

- Batas JSON tetap `100kb`.
- Redaksi audit untuk password, OTP, token, cookie, dan nomor dokumen tetap diuji dan lulus.
- Helmet, CORS allowlist, dan penonaktifan `X-Powered-By` tetap berlaku.

### 6.5 Secret guardrail

- Tidak ada file `.env` di repository.
- Tidak ada secret nyata yang ditambahkan.
- `.env.example` tetap menjadi template dengan nilai secret kosong.
- `.gitignore` root dan `BackEnd` mencegah commit `.env`, log, storage privat, dan dependency build.

---

## 7. Hasil Pengujian

### 7.1 Perintah yang dijalankan

| Perintah | Lokasi | Hasil |
|---|---|---|
| `npm run check` | `BackEnd` | **PASS** |
| `node --check` pada 9 file source dan test yang berubah | `BackEnd` | **PASS, 9 dari 9** |
| `npm test` | `BackEnd` | **PASS, 49 test, 7 suite, 0 gagal** |
| `node --test src/tests/securityReview.test.js` | `BackEnd` | **PASS, 9 test, 1 suite, 0 gagal** |

### 7.2 Ringkasan suite penuh

```text
tests 49
suites 7
pass 49
fail 0
cancelled 0
skipped 0
todo 0
```

### 7.3 Cakupan hasil per kategori

| Kategori | Hasil | Bukti |
|---|---|---|
| Migration guard dan manifest | **PASS** | Test batch wajib, batch unknown, gate unknown, gate unregistered, gate missing, all-approved tetapi tool belum siap, ratings deferred, dan plan bersih. |
| Health dan readiness | **PASS** | `/health` process-only, `/ready` 503, `/api/v1/ready` 503, reasons dan checks jujur. |
| Validasi environment | **PASS** | Nilai tidak valid ditolak, production secret wajib, provider eksternal ditolak, DB credential tidak terbaca. |
| Error handling dan request ID | **PASS** | 404, 400, 413, sanitasi request ID, dan envelope error. |
| Log redaction | **PASS** | Query string hilang, nilai rahasia tidak muncul, error message dan stack tidak bocor. |
| Auth, RBAC, dan security regression | **PASS** | Suite security 9 test lulus, termasuk JWT, rate limiter, dan validasi ketat. |
| Contracts dan gates | **PASS** | Suite kontrak dan gate yang ada tetap lulus. |
| Foundation | **PASS** | Suite foundation yang ada tetap lulus. |

### 7.4 Yang tidak dijalankan

| Pemeriksaan | Status | Alasan |
|---|---|---|
| Koneksi MySQL | **NOT RUN** | Dilarang pada Phase 7B. |
| Query database | **NOT RUN** | Dilarang dan tidak ada driver. |
| DDL, migration, seed, backup | **NOT RUN** | Dilarang. |
| Test integrasi eksternal | **NOT RUN** | Provider belum disetujui dan masih stub. |
| Test frontend | **NOT RUN** | Di luar scope. |
| Browser QA | **NOT RUN** | Di luar scope. |
| Manager CSV export | **NOT RUN** | Di luar scope dan masih digated. |

Hasil di atas adalah bukti fondasi in-memory, bukan bukti database, migrasi, domain API, atau integrasi siap produksi.

---

## 8. Konfirmasi Tidak Ada Perubahan Database atau Gate

Phase 7B tidak:

- menambah atau mengubah dependency. `package.json` tetap memakai `cors`, `dotenv`, `express`, dan `helmet`; tidak ada MySQL driver, ORM, atau migration tool;
- membuka koneksi database, menjalankan query, DDL, migration, seed, backup, atau restore;
- mengubah schema fisik, field, key, FK, index, constraint, atau status finalisasi schema;
- menyetujui atau mengubah status TD atau CR001;
- membuka login, OTP, session, JWT persistence, atau permission registry;
- menambah CRUD, pricing, matching, order lifecycle, settlement, commission, payment, refund, atau dispute endpoint;
- mengaktifkan QRIS, E-Wallet, gateway, webhook, GPS, maps, push, atau OTP provider;
- membuat Manager CSV export;
- menghubungkan frontend ke backend;
- mengisi nilai TBD bisnis.

Perubahan `schemaManifest.js` hanya metadata kontrol untuk memisahkan `ratings` dari daftar core yang dapat dieksekusi. Tidak ada DDL dan tidak ada tabel yang dibuat.

---

## 9. Konfirmasi Perubahan Pengguna Tetap Utuh

- Tidak ada `git reset`, `git clean`, forced checkout, atau tindakan destruktif lain.
- Tidak ada file tracked yang dihapus.
- `git status --short` menunjukkan 151 entri sebelum laporan ini: 36 modified tracked dan 115 untracked. Setelah laporan ini ditambahkan, jumlah entri bertambah satu.
- Entri untracked baru berasal dari dokumentasi Phase 7B, test baru, dan dua file `.gitignore`.
- `.gitignore` baru hanya mengabaikan `.env`, log, dependency, build output, storage privat, dan file editor. Tidak ada source, dokumentasi, atau fixture pengguna yang disembunyikan.
- Seluruh perubahan pengguna yang sudah ada sebelum Phase 7B tidak dihapus dan tidak di-revert.
- Tidak ada file `.env` yang dibuat atau diubah.
- `BackEnd/src` tetap berupa kumpulan file untracked seperti kondisi awal worktree. Perubahan Phase 7B dilakukan di dalam file tersebut dan diverifikasi dengan test, bukan dengan reset atau checkout.

Catatan: penambahan `BackEnd/.gitignore` membuat beberapa path dependency dan build yang sebelumnya muncul sebagai untracked kini terabaikan. Ini tidak menghapus file dan tidak mengubah source pengguna.

---

## 10. Blocker dan Keputusan yang Masih Terbuka

### 10.1 Blocker untuk Phase 7C dan seterusnya

| Area | Gate atau keputusan | Status |
|---|---|---|
| Schema dan tooling database | TD-16, TD-17 | **OPEN** |
| Rating dan complaint | TD-21 | **OPEN**, guard runtime sudah diperbaiki |
| Identity, OTP, session | TD-08, TD-09 | **OPEN** |
| Role dan permission | TD-26, TD-29 | **OPEN** |
| Pricing | TD-11 | **OPEN** |
| Cash confirmation | TD-14 | **OPEN** |
| Commission | TD-15 | **OPEN** |
| Reporting dan Manager access | TD-23 | **OPEN** |
| Document storage | TD-27 | **OPEN** |
| Vehicle selection | TD-36 | **OPEN** |
| QRIS, E-Wallet, gateway | TD-34 dan provider | **OPEN**, register revision **NEEDS OWNER CONFIRMATION** |
| CR-001 | CR001-TBD-01 sampai CR001-TBD-11 | **OPEN** |
| Refund, void, dan dispute | Owner approval | **OPEN** |
| Synthetic data policy | Owner confirmation | **NEEDS OWNER CONFIRMATION** |

### 10.2 Blocker spesifik CSV

- MGR-003, MGR-004, MGR-005, MGR-006, MGR-007, dan MGR-010 tetap mengikuti kebijakan yang ada.
- MGR-006 tetap digated oleh TD-11, TD-14, TD-15, dan TD-23.
- MGR-010 tetap `path: null`.
- Tidak ada CSV yang dibuat pada Phase 7B.

### 10.3 Keputusan yang tidak boleh dianggap selesai

- Wallet internal tetap ditutup untuk MVP.
- QRIS dan E-Wallet eksternal tetap metode pembayaran produk, bukan wallet internal.
- Status TD-34 pada register teknis masih perlu revisi eksplisit dari pemilik.
- Kebijakan data sintetis masih draft.
- Semua gate di atas tetap belum disetujui.

---

## 11. Rekomendasi Langkah Berikutnya

1. Pemilik meninjau laporan ini dan mengonfirmasi status **COMPLETE WITH BLOCKERS**.
2. Jangan memulai Phase 7C, persistence, auth, domain API, integrasi, CSV, atau koneksi frontend sebelum gate terkait disetujui.
3. Selesaikan TD-16 dan TD-17 terlebih dahulu: keputusan tabel per tabel, field, key, FK, index, deletion policy, lifecycle, serta pilihan driver dan migration tool.
4. Setelah TD-16 dan TD-17 disetujui, buat rencana migrasi terpisah dengan test database terisolasi, backup dan restore plan, serta bukti eksekusi. Jangan memakai data produksi.
5. Selesaikan TD-21 untuk schema rating dan complaint. Guard runtime sudah memisahkan `ratings` dari batch, tetapi gate schema tetap terbuka.
6. Selesaikan TD-08, TD-09, TD-26, dan TD-29 sebelum auth, session, role, dan permission diimplementasikan.
7. Selesaikan TD-11, TD-14, TD-15, dan TD-23 sebelum pricing, cash confirmation, commission, reporting, atau CSV.
8. Minta konfirmasi pemilik untuk revisi register TD-34 dan kebijakan data sintetis.
9. Pertahankan larangan integrasi eksternal sampai provider, kontrak, dan gate disetujui.
10. Setelah kontrak API dan gate disetujui, sambungkan frontend secara bertahap dengan adapter yang mematuhi envelope, request ID, redaksi, dan status gated.

Phase 7B berhenti di sini. Tidak ada pekerjaan Phase 7C yang dimulai.
