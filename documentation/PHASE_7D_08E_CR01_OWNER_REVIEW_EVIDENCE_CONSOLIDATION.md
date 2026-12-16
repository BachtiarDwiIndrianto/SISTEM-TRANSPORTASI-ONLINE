# Phase 7D-08E — CR-01 Owner Review Evidence Consolidation

**Project:** OJEK ONLINE
**Phase:** 7D-08E — CR-01 Owner Review Evidence Consolidation Preparation
**Date prepared:** 14 Desember 2026
**Mode:** READ-ONLY REVIEW + DRAFT PREPARATION
**Status:** DRAFT PREPARED — OWNER SELF-REVIEW NOT COMPLETED — NO FINDING STATUS CHANGE — NO IMPLEMENTATION AUTHORIZATION

## 1. Tujuan dan ruang lingkup

Dokumen ini mengonsolidasikan bukti read-only untuk CR-01 (`Registration contract requires one identifier instead of both`) agar Owner dapat meninjau dasar bukti secara terpisah sebelum mengisi workbook 08D.

Ruang lingkup:
- Bukti statis backend registration (`BackEnd/src/modules/auth/auth.routes.js`, test terkait, handler gating).
- Bukti kebijakan yang tersedia: kutipan Revision 9 sebagaimana direkam di 7D-02, D-02 proposal context di 7D-05, dan keputusan D-02 yang direkam di 7D-06.
- Pemisahan baseline registration requirement vs D-02 bootstrap verification decision.
- Ketidakakuratan atribusi redaksi di 7D-07D dan 7D-08D.
- Konfirmasi yang dapat/tidak dapat didukung oleh bukti saat ini.

Di luar ruang lingkup: perubahan kode/config/DB/schema/migration/test, eksekusi test/server/DB/provider, pengisian hasil Owner Self-Review, perubahan status CR/finding, perubahan D-02/Revision 9/TBD/gate, atau otorisasi implementasi.

## 2. Bukti statis backend

### 2.1 `BackEnd/src/modules/auth/auth.routes.js` (baris 30-38)

```js
30:         if (body.phone !== undefined && !isValidPhone(body.phone)) {
31:           errors.push({ field: 'phone', message: 'Format nomor HP tidak valid.' });
32:         }
33:         if (body.email !== undefined && !isValidEmail(body.email)) {
34:           errors.push({ field: 'email', message: 'Format email tidak valid.' });
35:         }
36:         if (body.phone === undefined && body.email === undefined) {
37:           errors.push({ field: 'phone', message: 'Minimal phone atau email harus disertakan.' });
38:         }
```

Observasi statis:
- `phone` divalidasi hanya jika field ada (`!== undefined`) (L30-32).
- `email` divalidasi hanya jika field ada (`!== undefined`) (L33-35).
- Request ditolak hanya ketika **keduanya tidak ada** (`phone === undefined && email === undefined`) (L36-38).
- Tidak ada kondisi yang mewajibkan `phone` dan `email` sama-sama ada.

Konteks route (bukti pendukung, read-only):
- `POST /auth/registrations` memakai `authRateLimiter` dan `validateRequest` (L18-21).
- Setelah validasi, role non-customer/non-driver diblokir dengan 403 `ROLE_SIGNUP_FORBIDDEN` (L58-71).
- Handler akhir route registrasi adalah `createTbdFeatureHandler({ gateId: 'TD-08, TD-16, TD-17', featureName: 'registrasi akun & OTP' })` (L72).

### 2.2 `BackEnd/src/tests/authAndRbac.test.js` (baris 85-98)

```js
85:     const res = await fetch(`${baseUrl}/api/v1/auth/registrations`, {
86:       method: 'POST',
87:       headers: { 'Content-Type': 'application/json' },
88:       body: JSON.stringify({
89:         name: 'Budi Santoso',
90:         phone: '+6281234567890',
91:         role: 'customer',
92:       }),
93:     });
94:     const body = await res.json();
95:     assert.equal(res.status, 501);
96:     assert.equal(body.error.code, 'FEATURE_GATED_TBD');
97:   });
98: 
```

Observasi statis:
- Test mengirim payload registrasi customer dengan `name`, `phone`, `role` saja (tanpa `email`) (L88-92).
- Test mengharapkan `501` dan `FEATURE_GATED_TBD` (L95-96), bukan validation error.
- Ini menunjukkan jalur validasi route menerima payload phone-only sampai handler gated.

Catatan bukti: ini bukti isi test source; tidak ada eksekusi test pada pemeriksaan ini.

### 2.3 Gated handler dan keterbatasan bukti implementasi

`BackEnd/src/middlewares/gatedFeature.js` (L1-20):

```js
10:   return function tbdFeatureHandler(_req, _res, next) {
11:     next(
12:       new AppError(
13:         statusCode,
14:         code,
15:         message || `Fitur ${featureName} belum aktif dan menunggu persetujuan ${gateId}.`,
16:         [{ gateId, active: false }]
17:       )
18:     );
19:   };
```

Observasi statis:
- Handler gated mengembalikan error terkontrol (default 501 `FEATURE_GATED_TBD`) dan tidak melakukan persistence/state transition.
- Route registrasi tidak berlanjut ke logika penyimpanan akun, pembuatan challenge registrasi, binding purpose, atau perubahan status verifikasi identifier.

Keterbatasan bukti implementasi (tidak ditemukan dalam route yang diperiksa):
- Tidak ada penyimpanan identifier registrasi.
- Tidak ada model status verified/unverified per identifier (phone/email) atau transisinya.
- Tidak ada logika penyelesaian registrasi berdasarkan "satu identifier terverifikasi, lainnya tetap unverified".
- Tidak ada registration-proof purpose binding yang membedakan registration proof dari login OTP.
- Tidak ada implementasi lifecycle OTP (issuance/target binding/expiry/attempt/one-time-use/resend linkage) di route registrasi/OTP yang diperiksa; endpoint OTP hanya memvalidasi payload lalu gated.

## 3. Bukti kebijakan

### 3.1 Revision 9 sebagaimana dikutip 7D-02 (L29)

`documentation/PHASE_7D_02_OWNER_DECISION_REVIEW.md` L27-31:

```text
27: ## 3. Existing Owner-approved conceptual decisions
28: 
29: - Public Customer and Driver registration requires a phone number and email address. Registration may complete after either one is verified; the other remains unverified until separately verified.
30: - A phone number or email may be used for login or OTP delivery only when that specific identifier is verified and available.
31: - Password + OTP applies conceptually to Customer, Driver, Admin, and Manager. Admin and Manager are provisioned through an authorized process; this does not approve public registration or provisioning details.
```

Konteks dokumen 7D-02 (L18-L25): 7D-02 menyatakan Revision 9 sebagai authority untuk kebijakan konseptual yang disetujui Owner; 7D-02 adalah dokumen persiapan review (recommendations are not approvals).

### 3.2 7D-05 (L76-78)

`documentation/PHASE_7D_05_OWNER_DECISION_RESOLUTION_PACKAGE.md` L76-80:

```text
76: ### D-02 — Initial identifier verification
77: 
78: **Confirmed Owner policy (Revision 9):** Public Customer/Driver registration requires phone and email; registration completes once either is verified; the other remains unverified. Login and OTP delivery are restricted to verified, available identifiers. The record does not explicitly describe bootstrap delivery to an identifier before its first verification. Phase 7D-03 flags this as an open policy clarification.
79: 
80: | Option | Proposed rule (not selected) | Registration and identifier-state consequence | Login / OTP consequence | Rate-limit and TD-08 consequence |
```

Konteks 7D-05: D-02 di 7D-05 masih PENDING (L90-91 menyatakan Owner decision PENDING pada paket tersebut) dan menawarkan opsi A/B/C; bukan record keputusan Owner yang final.

### 3.3 D-02 7D-06 (L55-67)

`documentation/PHASE_7D_06_OWNER_DECISION_RECORD_AND_CONSISTENCY_AUDIT.md` L53-69:

```text
53: ### D-02 — Verifikasi Identitas Awal
54: 
55: **Pilihan Owner:** A — **OWNER APPROVED**
56: 
57: **Keputusan:** Tantangan khusus verifikasi pendaftaran boleh dikirim ke nomor HP atau email yang baru dimasukkan meskipun identitas tersebut belum berstatus verified.
58: 
59: **Batas persetujuan:**
60: 
61: - Tantangan ini hanya untuk membuktikan kepemilikan identitas saat pendaftaran; ini bukan OTP login.
62: - Identitas baru berstatus verified hanya setelah pembuktian berhasil.
63: - Pendaftaran selesai setelah salah satu dari nomor HP atau email berstatus verified.
64: - Identitas lainnya tetap belum verified sampai diverifikasi secara terpisah.
65: - Provider, integrasi produksi, jumlah digit OTP produksi, dan batas tambahan per akun/sumber tidak disetujui oleh keputusan ini.
66: 
67: Keputusan ini menyelesaikan ambiguitas bootstrap pada 7D-03: verifikasi awal boleh menantang tujuan yang sedang dibuktikan, sementara OTP login tetap mengikuti ketentuan identitas verified dan available. Batas tujuan ini tidak menyetujui provider atau cara pengiriman produksi.
68: 
69: Nilai batas permintaan per identitas yang telah disetujui pada Revision 9 tetap tidak berubah. Detail penerapan teknisnya pada tantangan pendaftaran harus dibuktikan dalam desain; keputusan D-02 tidak menambah angka atau mengubah batas tersebut. Limit tambahan per akun/sumber tetap TBD.
```

Observasi bukti:
- Blok keputusan D-02 di 7D-06 L55-67 secara eksplisit menyatakan bootstrap verification challenge (L57), purpose boundary (L61), completion setelah salah satu verified (L63), dan identifier lain tetap unverified (L64).
- Blok D-02 7D-06 L55-67 **tidak memuat kalimat eksplisit** “phone dan email keduanya wajib diberikan saat pendaftaran / both identifiers must be provided at registration”.

Catatan tambahan (bukan blok keputusan D-02): 7D-06 L135 (matriks konsistensi) memuat: `Nomor HP dan email wajib; pendaftaran selesai setelah satu identitas verified; ... D-02 mengizinkan challenge khusus pembuktian awal ...` — ini adalah ringkasan matriks, bukan kalimat di blok keputusan D-02.

## 4. Pemisahan baseline registration requirement dan D-02 bootstrap verification decision

| Aspek | Baseline registration requirement (Revision 9 sebagaimana dikutip) | D-02 bootstrap verification decision (7D-06, L55-67) |
|---|---|---|
| Sumber bukti | 7D-02 L29; 7D-05 L78 (keduanya mengutip/meringkas Revision 9). | 7D-06 L53-67 (Owner decision record D-02). |
| Kedua identifier diberikan saat registrasi? | Eksplisit disebut: "requires a phone number and email address" / "requires phone and email" (7D-02 L29 / 7D-05 L78). | Tidak disebut eksplisit dalam blok keputusan D-02 L55-67. |
| Kapan registrasi selesai? | "Registration may complete after either one is verified; the other remains unverified until separately verified" (7D-02 L29). | "Pendaftaran selesai setelah salah satu dari nomor HP atau email berstatus verified." (7D-06 L63). |
| Status identifier lain | Tetap unverified (7D-02 L29, 7D-05 L78). | "Identitas lainnya tetap belum verified sampai diverifikasi secara terpisah." (7D-06 L64). |
| Bootstrap challenge ke identifier belum verified | 7D-05 L78 mencatat Revision 9 tidak secara eksplisit menjelaskan bootstrap delivery ke identifier sebelum verifikasi pertama; 7D-03 menandai ambiguity. | D-02 menyelesaikan ambiguity: challenge khusus verifikasi pendaftaran boleh dikirim ke nomor HP atau email yang baru dimasukkan meskipun belum berstatus verified (7D-06 L57, L67). |
| Batas purpose | 7D-02 L30: login/OTP delivery hanya ke identifier verified & available. | Registration proof bukan OTP login (7D-06 L61, L67). |
| Hal yang tidak disetujui | — | Provider/integrasi produksi, jumlah digit OTP produksi, batas tambahan per akun/sumber tidak disetujui (7D-06 L65). |

Kesimpulan pemisahan (berbasis bukti): baseline "phone and email required at registration" didukung oleh kutipan Revision 9 di 7D-02/7D-05. D-02 7D-06 secara eksplisit memutuskan bootstrap proof boundary dan mengulang completion/other-unverified, tetapi tidak mengulang kalimat "both identifiers required at registration" di blok keputusannya.

## 5. Ketidakakuratan atribusi di 7D-07D dan 08D

### 5.1 7D-07D

`documentation/PHASE_7D_07D_CROSS_REVIEW_FINDINGS_RECONCILIATION.md`:
- L41: menyatakan `D-02 | OWNER APPROVED: both phone and email must be provided at registration; ...`
- L55 (F-SEC-01): `Wording normalized to D-02: both identifiers provided at registration; ...`
- L85 (CR-01): `D-02 requires both identifiers provided; completion after one verified; other remains unverified.`
- L113: `Not a policy conflict. D-02 requires both identifiers provided at registration ...`
- L172: `D-02 interpretation is fixed by record: both identifiers provided; registration completes after one verified; other remains unverified.`

Ketidakakuratan atribusi: 7D-07D mengatribusikan "both identifiers provided at registration" langsung kepada D-02 sebagai kalimat keputusan D-02. Bukti menunjukkan syarat "phone and email required" berasal dari baseline Revision 9 yang dikutip (7D-02 L29, 7D-05 L78) dan muncul di ringkasan matriks 7D-06 L135; blok keputusan D-02 7D-06 L55-67 tidak memuat kalimat tersebut.

### 5.2 7D-08D

`documentation/PHASE_7D_08D_OWNER_LED_SELF_REVIEW_WORKBOOK.md`:
- L109 (CR-01 problem summary): `... while D-02 requires both identifiers provided at registration; ...`
- L424 (Owner Decision Register D-02): `Both phone and email must be provided at registration; registration completes after one identifier is verified; the other identifier remains unverified. ...`

Ketidakakuratan atribusi: 08D mewarisi formulasi 7D-07D yang melekatkan "both identifiers provided at registration" ke D-02 secara langsung.

### 5.3 Dampak atribusi (faktual)

- Dampak pada isi kebijakan baseline: tidak terbukti ada kontradiksi isi. Baseline Revision 9 (sebagaimana dikutip) memang menyatakan phone and email required at registration.
- Dampak pada ketertelusuran keputusan: ada ketidakakuratan atribusi sumber spesifik (D-02 vs baseline Revision 9) sehingga audit trail kurang presisi.
- Status CR-01/finding/gate/TBD tidak diubah oleh dokumen ini.

## 6. Tabel konsolidasi

| Ketentuan | Sumber kebijakan (bukti) | Bukti kode (statis) | Hasil pemeriksaan | Batasan bukti |
|---|---|---|---|---|
| Registrasi membutuhkan phone dan email (keduanya diberikan) | 7D-02 L29 (kutipan Revision 9): "requires a phone number and email address". 7D-05 L78 (Confirmed Owner policy Revision 9): "requires phone and email". 7D-06 L135 (matriks): "Nomor HP dan email wajib". Tidak eksplisit di blok D-02 7D-06 L55-67. | `auth.routes.js` L30-38: validasi hanya menolak jika phone dan email sama-sama undefined; menerima phone-only atau email-only. `authAndRbac.test.js` L85-98: payload phone-only lolos validasi sampai gated 501. | **Mismatch teramati** antara validator/test source saat ini dan baseline "phone and email required" (Revision 9 sebagaimana dikutip). | Pemeriksaan statis saja; tidak ada eksekusi runtime/test. Atribusi sumber ke D-02 vs Revision 9 perlu klarifikasi Owner (lihat Bagian 5). |
| Pendaftaran selesai setelah salah satu identifier terverifikasi; lainnya tetap unverified | 7D-02 L29; 7D-05 L78; 7D-06 D-02 L63-64. | Tidak ada implementasi completion logic / per-identifier verification state di route registrasi; route berakhir di gated handler (L72, gatedFeature L10-19). | **Belum diimplementasikan / tidak terbukti oleh kode route yang diperiksa.** | Hanya route/middleware/test yang diperiksa; tidak ada DB/runtime evidence. |
| Bootstrap registration proof boleh ke identifier belum verified; bukan login OTP | 7D-06 D-02 L57, L61, L67. | OTP verify/resend hanya menerima `challengeId`/`code` tanpa purpose/identifier context (auth.routes.js L76-108). Login terpisah (L110-139). Semua gated. | **Purpose binding tidak terbukti di kontrak route yang diperiksa.** | Tidak ada implementasi challenge issuance; hanya bentuk payload/gating yang terlihat. |
| Validasi payload registrasi dan gating | N/A (implementasi teknis) | `auth.routes.js` L18-72; `validate.js` L7-52; `gatedFeature.js` L1-20. | Validator + gate berfungsi sebagai kontrak/gate statis; tidak ada persistence. | Tanpa runtime execution. |
| Admin/Manager public signup diblokir | Selaras dengan batas public registration (customer/driver) di 7D-02/7D-05. | `auth.routes.js` L58-71; `authAndRbac.test.js` L68-83. | Terbukti di source: non-customer/non-driver diblokir 403. | Source evidence only. |

## 7. Ruang lingkup konfirmasi CR-01 (berdasarkan bukti saat ini)

Dapat dikonfirmasi (statis):
1. **Validator menerima satu identitas saja:** `auth.routes.js` L36-38 menolak hanya bila phone dan email keduanya undefined; L30-35 memvalidasi masing-masing hanya bila ada. Payload phone-only diterima oleh validasi (selaras dengan test source L85-98).
2. **Baseline mengharuskan phone dan email:** 7D-02 L29 dan 7D-05 L78 (keduanya merujuk Revision 9) secara eksplisit menyatakan registrasi membutuhkan phone dan email; 7D-06 L135 juga menyatakan "Nomor HP dan email wajib".
3. **Alur verifikasi dan completion belum diimplementasikan:** route registrasi berakhir pada gated TBD handler (L72; gatedFeature L10-20). Tidak ada state transition/persistence/completion logic di route.

Dapat dikonfirmasi sebagai isu dokumentasi:
4. **Atribusi "both identifiers provided" ke D-02 di 7D-07D/08D tidak presisi** terhadap teks blok keputusan D-02 7D-06 L55-67; dasar "phone+email required" lebih tepat ditelusurkan ke baseline Revision 9 sebagaimana dikutip 7D-02/7D-05 (dan ringkasan 7D-06 L135).

## 8. Hal yang belum dapat dikonfirmasi

- Persistensi identifier registrasi (phone/email) ke storage/DB.
- Status verified/unverified per identifier dan transisinya.
- Registration proof purpose binding (pemisahan teknis registration proof vs login OTP) dalam challenge/payload/state.
- OTP lifecycle aktual (issuance, target binding, expiry, attempt limit enforcement, one-time-use, invalidation, resend linkage) pada backend.
- Perilaku runtime aktual (test/server/DB tidak dijalankan).
- Isi lengkap dokumen Revision 9 Owner Decision Record asli sebagai file terpisah (tidak ditemukan berdasarkan nama file dalam pemeriksaan ini; hanya kutipan/ringkasan di 7D-02/7D-05/7D-06 yang diperiksa).

## 9. Rekomendasi klarifikasi atribusi dokumentasi untuk Owner

1. Owner mengklarifikasi secara tertulis bahwa syarat "phone and email required at registration" adalah baseline Revision 9 yang tetap berlaku (sebagaimana dikutip 7D-02 L29 / 7D-05 L78), dan D-02 7D-06 menambah/menjelaskan bootstrap proof boundary tanpa membatalkan syarat tersebut.
2. Jika klarifikasi diterima, fase dokumentasi terotorisasi berikutnya dapat merapikan redaksi 07D/08D agar menyebut "baseline Revision 9 (phone+email required) + D-02 bootstrap/completion boundary" alih-alih mengatribusikan seluruh kalimat ke D-02 saja.
3. Lampirkan rujukan lokasi dokumen Revision 9 asli (file/section) bila tersedia agar audit trail tidak bergantung pada ringkasan turunan.
4. Jangan mengubah status CR-01, severity, D-02, gate, atau TBD sebagai bagian dari klarifikasi redaksi; perlakukan sebagai koreksi atribusi dokumentasi terpisah yang diautorisasi.

## 10. Pernyataan status

- Dokumen ini adalah konsolidasi bukti read-only, bukan hasil Owner Self-Review.
- Tidak ada hasil review Owner yang diisi atau disimpulkan.
- Tidak ada status CR-01 / source findings yang diubah.
- Tidak ada D-02, Revision 9, gate, atau TBD yang diubah.
- Tidak ada kode/konfigurasi/DB/schema/migration yang diubah.
- Tidak ada test/server/database/provider yang dijalankan.
- Implementasi **tidak** diizinkan oleh dokumen ini.

**PHASE 7D-08E DRAFT PREPARED — OWNER SELF-REVIEW RESULT PENDING OWNER INPUT/APPROVAL — FINDINGS OPEN — IMPLEMENTATION NOT AUTHORIZED**
