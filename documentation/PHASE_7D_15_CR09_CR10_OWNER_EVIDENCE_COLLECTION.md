# Phase 7D-15 — CR-09 & CR-10 Owner Evidence Collection

**Project:** OJEK ONLINE  
**Phase:** 7D-15  
**Date:** 2026-12-14  
**Mode:** READ-ONLY INVESTIGATION + OWNER DECISION PREPARATION  
**Evidence collection:** COMPLETED; evidence gaps remain open

## 1. Purpose and status boundary

This document records evidence found in the referenced project documents and inspected source/configuration paths, the remaining evidence gaps, Owner questions, and specialist review questions. It prepares later evidence collection and decisions. It is not an implementation plan authorization, security approval, independent review, or finding closure.

Canonical statuses remain:

- **CR-09:** NEEDS MORE EVIDENCE / UNASSESSED / OPEN.
- **CR-10:** NEEDS MORE EVIDENCE / UNASSESSED / OPEN.
- **Independent specialist validation:** PENDING.
- **Technical implementation:** NOT STARTED / NOT AUTHORIZED.
- **TD-08 / TD-09:** IMPLEMENTATION BLOCKED.

The 7D-13 record establishes Owner approval of recommendations. It does not establish independent Owner inspection of each evidence item, technical proof, specialist review, or new policy approval. No Owner decision is recorded in this phase. No OTP, phone, email, credential, token, or other sensitive fixture value is reproduced here.

## 2. Baseline documents and investigation scope

### 2.1 Required documents

The following requested references were found and read:

- `documentation/PHASE_7D_14_CR09_CR10_EVIDENCE_GAP_RESOLUTION_PLAN.md`
- `documentation/PHASE_7D_14_COMPLETION_VERIFICATION_REPORT.md`
- `documentation/PHASE_7D_13_OWNER_DECISION_RECORD.md`
- `documentation/PHASE_7D_08D_OWNER_LED_SELF_REVIEW_WORKBOOK.md`
- `documentation/PHASE_7D_07D_CROSS_REVIEW_FINDINGS_RECONCILIATION.md`
- `documentation/PHASE_7D_12_CR09_CR10_COMBINED_EVIDENCE_INVESTIGATION.md`
- `documentation/PHASE_7D_06_OWNER_DECISION_RECORD_AND_CONSISTENCY_AUDIT.md` for D-01 through D-05 and gate boundaries.

`documentation/PHASE_7D_14B_COMPLETION_VERIFICATION_REPORT.md`, `documentation/PHASE_7D_03_IDENTITY_OTP_TECHNICAL_DESIGN_BLUEPRINT.md`, and `documentation/TECHNICAL_PLAN.md` were also checked. No separate source file titled Revision 9 was located by repository filename search; the current 7D-03, 7D-06, and Technical Plan records were used for the conceptual policies they identify as Owner-approved. This limits direct verification against the underlying Revision 9 source.

The earlier reconciliation, evidence assessment, and investigation reports consistently keep CR-09 and CR-10 OPEN / UNASSESSED and identify missing provenance, build isolation, threat-model, password, recovery, and specialist evidence. The workbook and 7D-13 record distinguish Owner Review Result from Canonical Finding Status. The 7D-13 record records approval of 7D-11 recommendations, not new technical evidence or independent validation.

### 2.2 Additional evidence found during this phase

`documentation/SYNTHETIC_DATA_POLICY_DRAFT.md` exists, dated 13 December 2026, and is marked **DRAFT / NEEDS OWNER CONFIRMATION**. It proposes synthetic-data and simulation-disclosure principles and lists eight unresolved Owner questions. It is relevant policy-preparation material, but it is not an approved policy, fixture provenance record, or proof that current values are synthetic.

The repository `artifacts/` directory contains UI component PNG images in `wave-a` and `wave-b`. The listed files are not application release builds, so they do not establish production artifact contents or build isolation.

### 2.3 Read-only source/configuration paths checked

- Customer authentication: `FrontEnd/pelanggan/lib/features/auth/data/demo_auth_repository.dart`, `FrontEnd/pelanggan/lib/features/auth/models/demo_auth_models.dart`, `FrontEnd/pelanggan/lib/features/auth/presentation/login_otp_screen.dart`, and the customer session controller.
- Driver demo authentication and data: `FrontEnd/driver/lib/features/auth/presentation/driver_auth_screens.dart`, `FrontEnd/driver/lib/features/driver/data/driver_demo_repository.dart`, and the driver app controller.
- Admin fixtures and build configuration: `FrontEnd/Admin/src/demo/adminDemoFixtures.js`, `FrontEnd/Admin/package.json`, and `FrontEnd/Admin/vite.config.js`.
- Manager environment/API boundary: `FrontEnd/Manager/src/config/env.js`, `FrontEnd/Manager/src/api/client.js`, and `FrontEnd/Manager/package.json`.
- Mobile build declarations: customer/driver `pubspec.yaml` and Android app Gradle files.
- Backend auth/security: `BackEnd/src/integrations/otp/otpProvider.js`, `BackEnd/src/config/env.js`, `BackEnd/src/modules/auth/auth.routes.js`, `BackEnd/package.json`, and `BackEnd/src/utils/audit.js`.
- Documentation filename/content searches for threat-model, password-policy, recovery, provenance, and release/build evidence.

The search found local demo code and generic build configurations but no production application artifact. Static inspection cannot establish the contents of an uninspected release binary or prove runtime behavior.

## 3. Executive summary

### CR-09

Customer source contains a fixed local demo OTP and default identity fields; driver authentication and Admin/Driver fixtures use demo-oriented source. The values were not copied. Admin source and the separate synthetic-data policy draft use synthetic/demo language. The draft is not Owner-confirmed, and no fixture-specific provenance or private confirmation of non-real origin was found. Customer UI and local code label OTP simulation; Manager source disables its API in demo mode; backend OTP wiring is stub-only and auth routes are gated. These source-level boundaries do not prove that demo settings or values are excluded from production artifacts. No production artifact was inspected.

### CR-10

No completed, reviewed threat model or password hashing/verification implementation was found in the inspected scope. The 7D-03 blueprint and Technical Plan do record an **Owner-approved conceptual password policy including Argon2id**; they leave parameters, history storage, secret/configuration, and persistence open under TD-09. Password and reset routes remain gated validators. Recovery principles are conceptually Owner-approved, but the evidence standard, authority, reviewer/separation, escalation, and both-channel-loss process remain open. The backend audit utility contains sensitive-key redaction and an audit-entry builder, but no production call site or durable audit sink was found in the inspected backend source; access and retention evidence remains open.

The evidence matrices below describe the material found and missing. Their statuses do not change canonical CR status. Neither finding is ready for closure consideration based on this read-only collection.

## 4. CR-09 — Demo constants provenance and build isolation

| ID | Bukti yang diperlukan | Bukti tersedia | Sumber bukti | Status | Tindakan berikutnya |
|---|---|---|---|---|---|
| CR09-E01 | Provenance untuk konstanta autentikasi demo dan fixture: asal, pembuat/sumber, dan cara pembuatan | Field demo tetap dan fixture berlabel demo ada. Tidak ada catatan sumber/generator per fixture yang ditemukan; nilai tidak disalin | `FrontEnd/pelanggan/lib/features/auth/data/demo_auth_repository.dart`; driver demo/auth sources; `FrontEnd/Admin/src/demo/adminDemoFixtures.js`; Phase 7D-12 | NOT FOUND | Inventarisasi field tanpa menyalin nilai; minta catatan provenance kepada penanggung jawab data/fixture |
| CR09-E02 | Bukti bahwa field mirip identitas benar-benar sintetis dan bukan berasal dari data pribadi/operasional | Admin berisi pola placeholder; ada komentar dan label synthetic/demo. `SYNTHETIC_DATA_POLICY_DRAFT.md` melarang data pribadi nyata tetapi masih DRAFT. Tidak ada attestasi khusus atas fixture sekarang | Admin fixtures; customer demo auth source; `documentation/SYNTHETIC_DATA_POLICY_DRAFT.md`; Phase 7D-12 | NOT FOUND | Pemeriksaan provenance/privacy secara privat; catat kesimpulan dan cakupan tanpa nilai mentah; minta Owner mengonfirmasi kebijakan draft yang relevan |
| CR09-E03 | Lokasi pemakaian dan batas impor konstanta demo di aplikasi | Penggunaan customer demo auth dan UI helper teridentifikasi; alur auth Driver menggunakan controller demo; Admin fixtures menjadi sumber sample data | Customer login/repository/controller; Driver auth/controller/demo repository; Admin pages/fixtures; Phase 7D-12 | PARTIALLY VERIFIED | Buat peta import, entry point, dan surface per target; cek kembali seluruh jalur build yang akan disetujui |
| CR09-E04 | Pemisahan config/build demo dan produksi yang eksplisit dan enforced | Admin/Manager memakai script Vite generik; Manager env mempunyai default demo dan API client disabled di mode demo; manifest Flutter dan Android Gradle yang diperiksa tidak menunjukkan flavor demo/produksi; workflow umum yang dicari tidak ditemukan | Package/Vite configs; Manager env/client; customer/driver pubspec dan Android Gradle; Phase 7D-12 | NOT FOUND | Minta peta build/release untuk setiap target dan bukti guard produksi; periksa skema iOS/macOS serta pipeline aktual yang digunakan sebelum menyimpulkan cakupan lengkap |
| CR09-E05 | Bukti build/release isolation dan bahwa artifact produksi tidak memuat OTP/identitas/credential/config demo | Tidak ada aplikasi production artifact dalam hasil pemeriksaan. `artifacts/` berisi PNG komponen UI, bukan build aplikasi | Daftar file `artifacts/wave-a` dan `wave-b`; package/build configs; Phase 7D-12 dan 7D-14 | NOT ASSESSED | Jika tersedia, periksa artifact rilis yang sudah dihasilkan dan diotorisasi beserta manifest/config; jangan membuat build dalam tahap ini |
| CR09-E06 | Batas simulasi OTP dan pencegahan salah tafsir sebagai integrasi operasional | Customer source/UI menyebut simulasi lokal dan tidak mengirim pesan nyata; Manager API client disabled pada demo; backend OTP provider stub-only dan auth handlers gated. Ini bukti statis/source-level saja | Customer login/repository; Manager env/client; `BackEnd/src/integrations/otp/otpProvider.js`; `BackEnd/src/config/env.js`; `BackEnd/src/modules/auth/auth.routes.js`; D-03 | PARTIALLY VERIFIED | Cocokkan setiap disclosure di UI dengan flow/import di semua target; periksa config release tanpa menyalakan provider atau mengirim OTP |
| CR09-E07 | Policy demo/synthetic dan keputusan atas pertanyaan yang masih terbuka | Draft menyebut larangan data personal nyata, disclosure simulasi, dan daftar pertanyaan Owner; tidak disahkan | `documentation/SYNTHETIC_DATA_POLICY_DRAFT.md` | NEEDS OWNER DECISION | Owner menjawab pertanyaan yang relevan di Section 6; keputusan dicatat terpisah dan tidak disimpulkan dari draft |

### Batas bukti CR-09

- Label demo, placeholder, atau komentar bukan bukti asal-usul data.
- Kehadiran stub OTP backend tidak membuktikan semua target release bebas dari demo configuration.
- Tidak ada produksi artifact yang diperiksa; status isi artifact tetap **NOT ASSESSED**, bukan aman atau tidak aman.
- Approval Owner atas rekomendasi 7D-11 bukan provenance attestation, privacy review, atau build validation.

## 5. CR-10 — Threat model, password, recovery, dan audit

| ID | Bukti yang diperlukan | Bukti tersedia | Sumber bukti | Status | Tindakan berikutnya |
|---|---|---|---|---|---|
| CR10-E01 | Threat model autentikasi selesai dan ditinjau | Technical Plan menyebut threat model sebagai pekerjaan sebelum produksi; tidak ditemukan dokumen final/review record yang selesai dalam scope pencarian | `documentation/TECHNICAL_PLAN.md`; 7D-03; 7D-07B; filename/content search dokumentasi; Phase 7D-12 | NOT FOUND | Siapkan threat-model untuk direview setelah scope dan boundary disepakati; jangan menganggap rencana sebagai hasil |
| CR10-E02 | Policy password | Dokumen 7D-03 menyebut policy konseptual Owner-approved, termasuk Argon2id dan password + OTP; TD-09 tetap membuka parameter, password history, secret/config, persistence, serta threat model | `documentation/PHASE_7D_03_IDENTITY_OTP_TECHNICAL_DESIGN_BLUEPRINT.md` §4/§5; `documentation/TECHNICAL_PLAN.md` TD-09; 7D-06 | PARTIALLY VERIFIED | Pertahankan policy konseptual yang sudah disetujui; identifikasi hanya detail yang masih TBD untuk pertanyaan Owner/spesialis |
| CR10-E03 | Parameter, penyimpanan, dan upgrade/rehash design untuk pilihan Argon2id yang disetujui secara konseptual | Pilihan konseptual Argon2id tercatat; tidak ditemukan parameter atau desain penyimpanan/upgrade final | 7D-03 component traceability dan login design; TD-09; backend source/package search | NOT FOUND | Security/Backend menyiapkan proposal teknis dan batas residual; Owner memutuskan hanya dampak policy-level yang memang memerlukan keputusan Owner |
| CR10-E04 | Implementasi password hashing dan storage | Tidak ditemukan hash/verify implementation atau dependency hashing pada backend source yang diperiksa | `BackEnd/src`; `BackEnd/package.json`; Phase 7D-12 static search | NOT FOUND | Bukti hanya dapat dikumpulkan setelah implementasi memperoleh otorisasi tersendiri; tahap ini tidak memasang dependency atau mengubah source |
| CR10-E05 | Implementasi password verification yang sesuai policy | Login route memvalidasi input lalu menyerahkan ke gated handler; tidak ditemukan verifier atau storage lookup | `BackEnd/src/modules/auth/auth.routes.js`; `BackEnd/src/middlewares/gatedFeature.js`; Phase 7D-12 | NOT FOUND | Spesialis meninjau desain dan kelak implementasi yang diotorisasi; jangan menyebut validator sebagai verifier |
| CR10-E06 | Recovery workflow dengan identity check, authority, evidence, reviewer/separation, escalation, privacy, kedua kanal hilang | Blueprint menetapkan recovery memerlukan identity verification tambahan dan review/approval; kewenangan/evidence/reviewer/escalation dan workflow operasional tetap terbuka; route reset masih gated | 7D-03 §4/§5; 7D-06 recovery row; auth routes reset request/confirmation; D-05 | PARTIALLY VERIFIED | Owner putuskan aspek proses/policy yang terbuka setelah masukan spesialis; siapkan workflow yang dapat ditinjau tanpa implementasi |
| CR10-E07 | Purpose binding, expiry, one-time use, invalidation, batas percobaan dan revocation/session behavior | Reset request/confirmation hanya memvalidasi payload lalu gated; tidak ditemukan recovery lifecycle/store; konsep reset/recovery memerlukan sesi lama dicabut setelah proses yang disetujui | `BackEnd/src/modules/auth/auth.routes.js`; 7D-03 reset/recovery design; TD-08/TD-09/TD-16; Phase 7D-12 | NOT FOUND (IMPLEMENTATION); PARTIAL (CONCEPT) | Security/Backend mengusulkan lifecycle; Owner menetapkan policy values yang belum disetujui; bukti runtime/implementasi menunggu otorisasi lain |
| CR10-E08 | Logging, redaction, reader/access, retention, dan recovery audit trail | Audit utility memiliki recursive sensitive-key redaction dan builder entry. Static search menemukan builder digunakan di test source, bukan production call site; tidak ditemukan sink/persistence, access control, reader policy, atau retention enforcement dalam scope | `BackEnd/src/utils/audit.js`; search call sites under `BackEnd/src`; TD-19/TD-29; `TECHNICAL_PLAN.md` logging section | PARTIALLY VERIFIED (HELPER ONLY) | Rancang event fields, redaction assurance, sink/access/retention; Owner putuskan governance values; spesialis validasi flow dan exposure |
| CR10-E09 | Konsistensi dengan D-01 sampai D-05 dan TD-08/TD-09 | D-01 scaffold gated/non-production; D-02 registration identity boundary; D-03 demo OTP local/no real messages; D-04 middleware/JWT boundary; D-05 security corrections prerequisite. TD-08/TD-09 tetap blocked | 7D-06; 7D-13; 7D-03; Technical Plan; 7D-14 report | VERIFIED (CURRENT POLICY/GATE RECORDS) | Trace setiap desain dan bukti masa depan ke keputusan yang ada; jangan mengubah D, TD, atau TBD secara implisit |
| CR10-E10 | Independent specialist security/backend review | Status sebelumnya tercatat PENDING; tidak ada bukti spesialis ditunjuk, dihubungi, atau menyetujui hasil | 7D-13 Owner Decision Record; 7D-14/14B reports; 7D-07D | PENDING | Reviewer independen perlu dipilih melalui proses terpisah dan memeriksa dokumen final serta evidence yang tersedia |

### Batas bukti CR-10

- Policy konseptual Argon2id dan password + OTP dicatat sebagai Owner-approved dalam 7D-03/Revision 9; parameter teknis dan implementasi tetap terbuka di TD-09.
- Blueprint recovery bersifat konseptual dan tidak membuktikan workflow atau challenge controls telah diimplementasikan.
- Audit redaction helper tidak membuktikan log produksi aman, tersedia, tersimpan, dibatasi aksesnya, atau memiliki retensi yang disetujui.
- Planning, route validators, helper utilities, and test source presence are not implementation or execution evidence. No tests were run.

## 6. Owner Decision Preparation

Daftar ini memuat pertanyaan yang belum memiliki jawaban eksplisit dalam artefak yang diperiksa. Kolom aspek/konsekuensi bukan jawaban atau pilihan yang telah disetujui. Tidak ada keputusan Owner baru yang direkam.

| ID pertanyaan | Finding | Konteks dan alasan | Aspek yang perlu diputuskan | Dampak | Perlu rekomendasi spesialis terlebih dahulu? |
|---|---|---|---|---|---|
| OQ-09-01 | CR-09 | Draft synthetic-data meminta ambang kapan record perlu label DEMO; D-03 juga mewajibkan simulasi terlihat berbeda dari autentikasi nyata | Ambang label per record vs disclosure pada fitur/titik interaksi; pastikan tidak melemahkan D-03 | Menentukan disclosure konsisten; tanpa jawaban, fixture bisa tampak operasional | Ya, untuk review privacy/UX; keputusan kebijakan tetap Owner |
| OQ-09-02 | CR-09 | Draft belum menetapkan apakah nama/alamat/nomor yang tampak realistis dapat dipakai di demo publik | Terima, batasi, atau larang bentuk realistis; provenance tetap harus dibuktikan | Berpengaruh pada risiko identifikasi dan penggunaan publik | Ya, perlu privacy/security review sebelum keputusan |
| OQ-09-03 | CR-09 | Draft belum memutuskan penggunaan synthetic data di marketing screenshot/presentasi eksternal | Batas konteks eksternal dan disclosure yang wajib | Dapat membuat simulasi disangka layanan atau transaksi nyata | Ya, privacy/product review disarankan |
| OQ-09-04 | CR-09 | Draft menyisakan retensi/penghapusan synthetic record | Masa simpan dan kondisi penghapusan; jangan mengisi nilai tanpa keputusan | Menentukan exposure permukaan dan pengelolaan data demo | Ya, privacy/security memberi rekomendasi |
| OQ-09-05 | CR-09 | Draft mempertanyakan shared synthetic-data registry | Apakah registry diperlukan dan siapa pemiliknya | Registry dapat membantu provenance, tetapi menambah tata kelola yang harus dijalankan | Tidak wajib; rekomendasi data/privacy reviewer membantu |
| OQ-09-06 | CR-09 | Draft menyisakan interaksi policy dengan Manager CSV | Apakah dan bagaimana synthetic/demo data boleh muncul di CSV dan kondisi ketika output dilarang | Risiko data simulasi dianggap laporan operasional | Ya, perlu masukan Owner policy CSV dan reviewer Manager/privacy |
| OQ-09-07 | CR-09 | Draft belum menunjuk peran yang menyetujui fixture sebelum ditampilkan di luar tim | Tetapkan peran/approval path, bukan nama yang belum ditunjuk | Tanpa gate, provenance/disclosure tidak terverifikasi sebelum publikasi | Ya, specialist/privacy menyarankan kontrol; Owner menetapkan otoritas |
| OQ-09-08 | CR-09 | Draft bertanya apakah fixture sekarang melanggar policy dan harus dilabel ulang | Putuskan disposition setelah provenance/privacy review: sesuai, perlu disclosure/perubahan, atau belum dapat dinilai | Menentukan remediation; tanpa bukti jangan menganggap fixture aman | Ya, private provenance/privacy review wajib lebih dulu |
| OQ-09-09 | CR-09 | Catatan provenance untuk customer auth belum ditemukan | Tetapkan peran data owner/fixture maintainer yang wajib menyerahkan sumber dan generator record | Tanpa sumber yang dapat dimintai keterangan, provenance tetap unverified | Ya, rekomendasi Privacy/Security tentang bukti yang memadai |
| OQ-10-01 | CR-10 | Policy konseptual password termasuk Argon2id sudah Owner-approved; detail TD-09, termasuk history dan parameter/storage, masih open | Tetapkan detail product-policy yang memang keputusan Owner; biarkan parameter teknis menjadi proposal Security/Backend sampai ditinjau | Menghindari mengulang/mengubah pilihan Argon2id yang sudah ada dan menghindari implementer mengisi TBD | Ya, rekomendasi Security/Backend perlu lebih dulu untuk detail yang terkait teknis |
| OQ-10-02 | CR-10 | TD-09 menandai password history dan beberapa account-handling details terbuka | Putuskan kebutuhan history/lockout/reset policy atau pertahankan item tertentu sebagai TBD | Mengubah policy yang kelak harus dipenuhi login/reset; tanpa keputusan ada risiko tafsir berbeda | Ya, Security memberi analisis risiko; Owner memutuskan policy |
| OQ-10-03 | CR-10 | Recovery principles meminta verifikasi tambahan dan review/approval, tetapi bukti, reviewer, separation, escalation belum ditetapkan | Tetapkan peran authority/reviewer, standar evidence, separation, escalation, dan proses pengecualian | Mengontrol takeover dan akses pengguna sah | Ya, Security, Backend, dan Privacy/Legal memberi rekomendasi |
| OQ-10-04 | CR-10 | Proses ketika kedua kanal hilang masih terbuka dalam D-05/7D-06 | Tetapkan prinsip dan otoritas recovery saat seluruh kanal tidak tersedia | Tanpa proses, recovery bisa tidak aman atau tidak dapat dilakukan | Ya, spesialis privacy/security/operations harus menilai risiko lebih dulu |
| OQ-10-05 | CR-10 | Tidak ada policy recovery challenge untuk expiry, percobaan, resend, dan invalidation yang tercatat | Tentukan policy values/behavior yang benar-benar perlu Owner approval; jangan mengubah nilai OTP login Revision 9 atau TBD lain | Nilai terlalu longgar/ketat memengaruhi takeover dan denial-of-service risk | Ya, Security/Backend memberi proposal sebelum Owner memutuskan |
| OQ-10-06 | CR-10 | Retensi dan pembaca audit terkait recovery tetap unresolved di TD-19/TD-29 | Tetapkan siapa yang boleh membaca event recovery dan kebutuhan retensi/privasi | Terlalu luas/lama meningkatkan exposure; terlalu sempit menghambat investigasi | Ya, Security/Privacy/Legal memberi rekomendasi |
| OQ-10-07 | CR-10 | Threat model harus memuat residual risk, tetapi scope dan acceptance record belum tersedia | Konfirmasi cakupan review dan siapa otoritas menerima residual risk setelah spesialis menyajikan temuan | Tanpa otoritas yang jelas, temuan dapat dianggap diterima tanpa keputusan | Ya, threat-model reviewer memberi analisis dan residual-risk statement |

### Keputusan yang sudah tercatat dan tidak ditanyakan ulang

- D-01 mempertahankan auth scaffold gated/non-production; tidak mengizinkan aktivasi atau penggunaan secret produksi.
- D-02 menetapkan batas verifikasi identitas saat registrasi; ini bukan persetujuan provider atau seluruh recovery workflow.
- D-03 membatasi simulasi OTP ke demo lokal, tanpa pengiriman pesan nyata, dan mengharuskan simulasi berbeda jelas dari autentikasi sungguhan.
- D-04 tidak menyetujui token/session issuance atau mekanisme revocation; batas Manager Read-Only tetap berlaku.
- D-05 menjadikan koreksi keamanan sebagai prasyarat sebelum implementasi; nilai TBD tidak ditentukan otomatis.
- Konsep password verification termasuk pilihan Argon2id dan konsep recovery review/approval dicatat sebagai Owner-approved dalam 7D-03/Revision 9. Detailnya yang belum diputuskan tetap terbuka.

## 7. Specialist Validation Preparation

Belum ada spesialis yang disebut, dihubungi, atau menyetujui hasil. Owner self-review dan approval rekomendasi 7D-11 bukan independent specialist validation.

| Reviewer scope | Pertanyaan validasi | Bukti yang perlu diperiksa | Kondisi |
|---|---|---|---|
| Security specialist — CR-09 | Apakah provenance/synthetic attestation cukup untuk menyatakan tidak ada data personal/operasional nyata? Apakah disclosure menghindari simulasi disangka autentikasi/provider nyata? | Private provenance inventory, draft/Owner-confirmed synthetic data policy, point-of-use disclosures, provider boundaries, target-specific artifact evidence | PENDING; reviewer belum ditunjuk/dihubungi |
| Security specialist — CR-10 | Apakah threat model mencakup abuse case, account takeover, enumeration, brute force, recovery abuse, residual risk? Apakah parameter Argon2id dan verifikasi sesuai policy conceptual dan praktik keamanan? | Threat model, Owner policy record, hash/storage/verification proposal, negative/abuse evidence yang baru boleh dihasilkan setelah izin | PENDING |
| Security specialist — recovery/audit | Apakah purpose binding, expiry, one-time consumption, invalidation, attempt policy, session revocation, audit and privacy controls memadai? | Recovery workflow, challenge lifecycle proposal, audit fields/redaction/access/retention proposal, traceability to D-05 and TD-08/09/19/29 | PENDING |
| Backend/authentication specialist | Apakah request/identity/challenge state dan password/recovery transitions dapat dilaksanakan tanpa melanggar D-02, D-03, D-04, dan fail-closed gates? Apakah one-time consume/invalidation aman terhadap concurrency? | `auth.routes.js`, gated handlers, provider/environment wiring, source maps, persistence proposal (not schema approval), approved policy and workflow | PENDING |
| Architecture reviewer | Apakah source imports, environment selectors, entry points, profiles, release pipeline, and artifacts membuktikan pemisahan demo/produksi untuk setiap target? | App manifests, Vite/Flutter platform configs, iOS/macOS schemes where applicable, import graph, release configuration and existing authorized artifacts | PENDING |
| Backend + Security + privacy/legal | Apakah audit data minimization, redaction, access, retention, and reviewer authority mencakup recovery evidence without exposing credentials/PII? | Audit utility and call sites, event schema proposal, sink/access/retention decisions, synthetic data attestation | PENDING |

Validasi harus mencatat reviewer nyata, independensi untuk ruang lingkup tersebut, bahan yang diperiksa, keterbatasan, temuan, dan disposition. Dokumen ini tidak membuat identitas, tanda tangan, atau persetujuan.

## 8. Urutan penyelesaian dan syarat minimum untuk penilaian ulang

| Urutan | Tindakan | Bukti/hasil minimum | Batas |
|---:|---|---|---|
| 1 | Inventarisasi sumber fixture dan jalur pemakaian CR-09 secara privat | Daftar semua kelompok field dan import/use, tanpa nilai rahasia dalam laporan | Read-only; tidak mengganti/menghapus fixture |
| 2 | Selesaikan provenance dan synthetic confirmation | Bukti sumber/generator dan attestasi yang dapat dipertanggungjawabkan; pengecualian tetap unresolved | Owner/data steward memberi bukti; label/comment tidak cukup |
| 3 | Owner meninjau Synthetic Data Policy Draft dan menjawab pertanyaan CR-09 yang relevan | Keputusan policy eksplisit atau item tetap TBD | Tidak ada keputusan yang diasumsikan |
| 4 | Peta semua target config, build/release path, demo import, dan artifact yang sudah ada | Profil per target dan bukti isolasi; production artifact diperiksa hanya bila tersedia/diotorisasi | Tidak membangun artifact dalam tahap ini |
| 5 | Owner menjawab residual policy CR-10 dengan rekomendasi spesialis yang relevan | Keputusan password/recovery/audit yang tersisa; Argon2id conceptual policy tetap menjadi baseline | D-01..D-05 dan gate tidak berubah |
| 6 | Siapkan threat model, hash/verification proposal, recovery workflow, audit design, dan traceability | Dokumen reviewable; TBD dan risiko residual terlihat | Tidak membuat threat model final atau implementation |
| 7 | Security/Backend/Architecture/privacy review | Review records dengan scope, limitations, findings, and disposition | Independent specialist validation remains pending until real review complete |
| 8 | Owner menilai ulang evidence dan memutuskan disposition dalam proses terpisah | Explicit status decision berbasis bukti; closure tidak otomatis | CR tetap OPEN sampai keputusan terpisah |

**Syarat minimum CR-09 untuk reassessment:** provenance traceable; non-real/synthetic status diperiksa privat; policy draft dikonfirmasi/diubah oleh Owner; seluruh target build/release dipetakan; artifact produksi yang diotorisasi diperiksa atau tetap ditandai NOT ASSESSED; simulasi dan provider boundary dikaji spesialis.

**Syarat minimum CR-10 untuk reassessment:** threat model lengkap dan direview; konsekuensi policy password conceptual yang sudah disetujui dibedakan dari detail TD-09 yang belum diputuskan; parameter/storage/verifier proposal divalidasi spesialis; recovery authority/evidence/workflow dan challenge controls ditetapkan; audit/access/retention evidence disiapkan; traceability ke D-01..D-05 dan TD-08/TD-09 disetujui; independent review dicatat. Bukti implementasi hanya dapat dikumpulkan setelah otorisasi implementasi terpisah.

Memenuhi daftar minimum ini hanya mengizinkan penilaian ulang. Itu tidak otomatis menutup finding atau mengotorisasi implementasi.

## 9. Batasan dan risiko yang masih tersisa

- Tidak ada provenance attestation fixture, artifact produksi aplikasi, completed threat model, hash/verify implementation, atau recovery implementation yang ditemukan dalam pemeriksaan ini.
- `SYNTHETIC_DATA_POLICY_DRAFT.md` masih draft dan belum dapat diperlakukan sebagai policy approved.
- Source-level static review tidak membuktikan runtime behavior, actual release packaging, atau bahwa artifact produksi tidak membawa konstanta demo.
- Search cakupannya terbatas pada file dan lokasi yang dicatat di sini; tidak membuktikan tidak ada evidence di luar repository/lokasi yang diperiksa.
- File sumber Revision 9 tersendiri tidak ditemukan melalui filename search; keputusan konseptual yang digunakan dirujuk melalui 7D-03, 7D-06, dan Technical Plan.
- Worktree sudah dirty sebelum pekerjaan ini. Status Git tidak digunakan untuk mengatribusikan semua perubahan yang ada kepada phase ini.
- Tidak ada source/configuration/test edits, build, test, server, database, migration, deployment, OTP sending, atau kontak eksternal dilakukan.

Risiko privasi demo, kebocoran konfigurasi ke release, password credential handling, recovery account takeover/denial, dan audit access/retention tetap terbuka sampai evidence yang disebut di atas tersedia dan ditinjau.

## 10. Final status

- **PHASE 7D-15:** COMPLETE — EVIDENCE GAPS DOCUMENTED — OWNER DECISIONS PENDING — SPECIALIST VALIDATION PENDING — IMPLEMENTATION NOT AUTHORIZED.
- **CR-09:** NEEDS MORE EVIDENCE / UNASSESSED / OPEN.
- **CR-10:** NEEDS MORE EVIDENCE / UNASSESSED / OPEN.
- **Independent specialist validation:** PENDING.
- **Technical implementation:** NOT STARTED / NOT AUTHORIZED.
- **Owner decisions:** UNCHANGED; no new answer or approval recorded.
- **D-01..D-05 and TD gates:** UNCHANGED; TD-08/TD-09 remain IMPLEMENTATION BLOCKED.
