# TECHNICAL DECISION REVIEW & DATABASE READINESS — TAHAP 2C

> **Status kebijakan terbaru (Phase 6F-A, 13 Desember 2026):** tabel dan rekomendasi Manager read-only/no export di bawah mencatat keputusan serta pemeriksaan pada 9 Desember 2026. Larangan ekspor keseluruhan tersebut telah superseded oleh documentation/MANAGER_CSV_EXPORT_POLICY.md. Read-only mutasi operasional tetap berlaku; CSV hanya bersyarat setelah data, permission, autentikasi, dan gate relevan tersedia. Status source/guard dalam laporan ini adalah bukti historis, bukan klaim integrasi terkini.

Tanggal pemeriksaan: 9 Desember 2026  
Mode: **READ-ONLY** — inspeksi dokumentasi, source/config, package manifest, serta keberadaan executable/service secara statis. Tidak ada test, build, koneksi DB, perubahan kode/config/schema, instalasi, atau migration yang dijalankan.

## 1. Executive Summary

**Kesimpulan: BLOCKED untuk implementasi persistence dan backend bisnis; READY hanya untuk menutup keputusan dan melanjutkan perancangan.** MySQL 8.0.30 tersedia sebagai executable lokal Laragon, tetapi tidak ditemukan service/proses/listener MySQL yang berjalan. Backend belum memiliki driver MySQL, ORM/query builder, atau migration dependency. Klien DB masih stub yang menolak query, transaksi, dan migration. Schema manifest dan migration plan bersifat konseptual, bukan DDL siap pakai.

Penghambat paling kritis ialah migration gate yang tidak memverifikasi seluruh `requiredGates`, batch yang memasukkan `ratings` tanpa TD-21, serta status `migrationToolLocked:false` yang bertentangan dengan tool yang belum tersedia. Implementasi persistence belum aman untuk dimulai.

Rekomendasi teknis untuk diputuskan kemudian: **Knex + mysql2**, dengan SQL migration eksplisit dan gate batch yang memeriksa semua keputusan. Ini rekomendasi, bukan keputusan yang disetujui; TD-17 tetap TBD. Keputusan produk final tidak dibuka kembali. Refund, void, dan sengketa pembayaran digital terverifikasi tetap **NEEDS OWNER APPROVAL**.

## 2. Status Readiness Keseluruhan

| Area | Status | Dasar ringkas | Dampak |
|---|---|---|---|
| Produk dan baseline desain | CONFIRMED PRODUCT DECISION | Final Requirement Lock dan Design Freeze; 72 screen (27 Customer, 18 Driver, 17 Admin, 10 Manager) | Scope produk tetap; persetujuan fitur bukan persetujuan implementasi teknis. |
| MySQL lokal | READY terbatas | Executable versi 8.0.30 terdeteksi; service/proses/listener tidak teramati | Hanya membuktikan binary terpasang, bukan DB siap atau target deployment. |
| Driver, ORM, migration | BLOCKED | Tidak ada dependency database pada package manifest dan tidak ada migration SQL | Tidak dapat membuat koneksi, transaksi, locking, atau migration. |
| Schema dan gate | BLOCKED | Manifest konseptual; validator hanya memeriksa TD-16/17 | Risiko DDL berjalan walau prasyarat batch belum dipenuhi. |
| Auth/session/RBAC | BLOCKED untuk produksi | JWT verifier dan guard ada; issuance/session persistence/revocation dan registry izin belum aktif | Lifecycle sesi dan permission tidak dapat diaudit secara persisten. |
| Payment digital | BLOCKED | Handler/provider/webhook/attempt/reconciliation belum ada | Mock QR atau kontrak API tidak membuktikan pembayaran nyata. |
| Audit log dan private storage | BLOCKED | Helper audit tanpa persistence; storage berupa stub | Tidak ada jejak audit permanen atau bukti privat yang benar-benar tersimpan. |
| Integrasi dan operasi layanan | BLOCKED / GATED | Maps, OTP, push, storage stub; bisnis CR-001 gated | Tidak siap melayani order nyata. |
| Backup/deployment | UNKNOWN / NEEDS OWNER APPROVAL | Tidak ada bukti konfigurasi deployment/backup target; TD-19 terbuka | RPO/RTO, restore dan operasi belum dapat divalidasi. |

## 3. Bukti Kondisi Repository Aktual

| Temuan | Status | Lokasi/bukti pemeriksaan | Dampak | Rekomendasi |
|---|---|---|---|---|
| Paket backend mendeklarasikan Express, dotenv, Helmet, CORS dan script aplikasi; tidak ada DB dependency. | BLOCKED | `BackEnd/package.json`; inspeksi file, tanpa install | Belum ada client database, ORM/query builder atau migration runner | Putuskan TD-17 sebelum menambah dependency. |
| DB nonaktif default; config runtime hanya memuat enabled/host/port/name. | BLOCKED | `BackEnd/.env.example` dan `BackEnd/src/config/env.js`; tidak ada `BackEnd/.env` lokal (keberadaan diperiksa, isi secret tidak dibaca) | User/password, TLS, pool/timeouts tidak dipetakan | Rancang secret/config dan TLS; jangan aktifkan `DB_ENABLED` dalam audit ini. |
| Client database adalah fail-closed stub. | BLOCKED | `BackEnd/src/db/databaseClient.js` | query, withTransaction, runMigrations gagal; tidak ada koneksi nyata | Pertahankan gate sampai tooling dan batch gates tervalidasi. |
| Tidak ditemukan file SQL migration; migration plan berupa data JS. | BLOCKED | `BackEnd/src/db/migrationPlan.js`; pencarian file migration di BackEnd | Belum ada DDL, rollback, atau migration history nyata | Finalisasi rencana setelah schema dan tool disetujui. |
| Integration registry memakai provider stub. | BLOCKED | `BackEnd/src/integrations/index.js` dan modul integrations | Nama provider/config tidak berarti provider berfungsi | Pilih provider dan kontrak operasional sebelum aktivasi. |
| MySQL executable lokal ada; service/proses/listener tidak teramati. | READY terbatas / NOT VERIFIED runtime | `C:\laragon\bin\mysql\mysql-8.0.30-winx64\bin\mysql.exe` dan `mysqld.exe`; `mysql --version` saja; pemeriksaan service/proses/port 3306 read-only | Tidak membuktikan instance/database/user tersedia; koneksi tidak dicoba | Jangan menyalakan service; tentukan target engine/version dan lingkungan DB. |
| Banyak perubahan tracked/untracked telah ada sebelum audit. | READY (pelestarian) | `git status --short` mencatat perubahan backend/frontend/docs/artifacts; audit tidak mengubahnya | Worktree tidak bersih sehingga perubahan sebelumnya harus dipertahankan | Pertahankan semua pekerjaan tersebut; laporan ini satu-satunya file yang dibuat Tahap 2C. |

Dokumen kanonis yang diperiksa mencakup `TECHNICAL_PLAN.md`, `DATABASE.md`, `DATABASE_SCOPE_DECISION.md`, `DATABASE_DECISION_PROPOSAL.md`, `DATABASE_DECISION_READINESS_TAHAP_2B.md`, `API_SPECIFICATION.md`, PRD, Design Freeze, Master Feature List, Feature-to-Screen Matrix, dan laporan Tahap 2B. `IMPLEMENTATION_BLUEPRINT.md` mendahului Design Freeze (antara lain baseline 65 screen dan scope lama); perlakukan sebagai historis, bukan acuan untuk menggantikan baseline 72. Dokumen readiness/proposal database juga mendahului Final Requirement Lock: catatan lama seperti non-tunai Fase 2/rating nonaktif MVP superseded untuk scope produk, sedangkan status teknis/TD tetap terbuka.

## 4. Database Engine Readiness

| Pemeriksaan | Status | Bukti | Dampak | Rekomendasi |
|---|---|---|---|---|
| MySQL terpasang | READY terbatas | Binary lokal melaporkan MySQL Community Server 8.0.30 | Hanya binary; versi target produksi belum dipilih | TD-17 perlu menyepakati versi target dan kompatibilitas deployment. |
| MySQL berjalan | NOT VERIFIED / tidak teramati | Pemeriksaan service Windows, proses `mysqld`, listener lokal 3306 tidak menghasilkan temuan | Tidak ada bukti daemon aktif | Tidak menyalakan service; verifikasi runtime pada provisioning berwenang. |
| Database/schema/user tersedia | UNKNOWN | Tidak ada koneksi DB yang dicoba sesuai batas read-only | Database siap dan credential valid tidak dapat dipastikan | Siapkan lingkungan non-produksi setelah persetujuan. |
| Konfigurasi koneksi lengkap | BLOCKED | Env loader hanya memetakan enabled, host, port, name; tidak memetakan credential/TLS/pool | Koneksi tidak dapat dikonfigurasi lengkap | Desain env/secret manager, TLS, pool, timeout, least privilege, dan pemisahan environment. |
| Driver aktif | BLOCKED | Tidak ada driver/ORM pada manifest; client stub | Tidak dapat mengirim query | Jangan mengubah `DB_ENABLED` sebelum keputusan tooling. |

Tidak ada koneksi database, inspeksi database lokal, atau query yang dijalankan.

## 5. Database Driver / ORM Comparison

Penilaian berikut merupakan **TECHNICAL RECOMMENDATION**, bukan persetujuan TD-17.

| Opsi | Node/Express | Migration | Transaksi/locking/idempotency | Akademik/pemeliharaan/pengujian | Kompleksitas |
|---|---|---|---|---|---|
| mysql2 + SQL migration manual | Sangat sesuai; akses SQL langsung | Runner, urutan, rollback, metadata dan gate harus dirawat sendiri | Kontrol SQL penuh; transaksi dan `SELECT ... FOR UPDATE` eksplisit | SQL mudah dipelajari; tooling dan gate menjadi tanggung jawab proyek | Dependency minimum; risiko implementasi runner/gate buatan sendiri. |
| Prisma | Sesuai; model dan client terdefinisi | Workflow migration terintegrasi | Transaksi ada; lock khusus mungkin perlu raw SQL; idempotency domain-level | Developer experience baik; perlu disiplin codegen/client | Abstraksi lebih besar; SQL kritis harus dipahami bersama model. |
| **Knex + mysql2** | **Sangat sesuai dengan Express/JavaScript repo** | **Migration eksplisit dan terurut; rollback/metadata terintegrasi** | **Transaksi, raw SQL dan locking tersedia; kontrol alur payment eksplisit** | **SQL terbaca dan relatif mudah diajarkan/dirawat** | Menambah dependency; tetap perlu gate custom yang memverifikasi semua TD/CR per batch. **Rekomendasi utama.** |
| Drizzle ORM | Sesuai, manfaat terbesar pada TypeScript | Tool migration tersedia | SQL-like dan transaksi tersedia; idempotency tetap perlu desain domain | Type-safe untuk TypeScript; repo backend JavaScript | Manfaat typing lebih kecil untuk repo saat ini; dependency/abstraksi tambahan. |

Idempotency bukan fitur otomatis ORM: perlu key unik dalam lingkup aktor/operasi, penyimpanan hasil/request hash, transaksi dengan perubahan domain, penanganan retry bersamaan dan kebijakan expiry yang disetujui. Locking tidak menggantikan unique constraint atau verifikasi webhook.

## 6. Migration Tool Recommendation

**TECHNICAL RECOMMENDATION:** jika TD-17 menyetujui, gunakan Knex sebagai migration/query layer dan mysql2 sebagai driver MySQL. Gunakan SQL/constraint MySQL eksplisit untuk alur sensitif. Rekomendasi ini tidak mengunci versi MySQL, dependency, schema, atau memberi izin menjalankan migration.

Sebelum migration dapat dipertimbangkan:

1. TD-16 menyetujui entitas, field, relasi, constraint, lifecycle dan deletion policy per domain.
2. TD-17 menetapkan versi MySQL target, driver/tool, migration/test strategy dan rollback policy.
3. Runner mengidentifikasi batch, menghimpun seluruh `requiredGates`, membaca register keputusan otoritatif, dan menolak bila satu gate belum disetujui/berlaku.
4. Gate khusus rating (TD-21), storage (TD-27), role/permission, payment dan CR-001 diterapkan pada batch terkait.
5. Migration memakai akun DB terbatas sesuai environment; pisahkan credential DDL dan DML bila operasional memungkinkan.
6. Setiap migration punya urutan, metadata/checksum, strategi backup/rollback atau forward-fix, dan bukti penerapan per environment.
7. Tidak ada migration pada tahap audit ini.

## 7. Schema & Migration Gate Audit

| Temuan | Status | Lokasi/bukti | Dampak | Rekomendasi |
|---|---|---|---|---|
| Manifest mendata 12 core, 7 supporting, 6 CR-001 entities dan konvensi MySQL 8.0/8.4, InnoDB, utf8mb4 yang masih rancangan. | PROPOSED / BLOCKED | `BackEnd/src/db/schemaManifest.js`; `DATABASE.md`; TD-16 Proposed, TD-17 TBD | Daftar entity bukan schema: field, FK, key, constraint dan deletion policy belum final | Jangan menyimpulkan siap DDL; konsolidasikan manifest setelah keputusan. |
| `ratings` tercantum dalam `CORE_TABLES` tetapi juga `DEFERRED_TABLES` dengan status `INACTIVE_MVP`, TD-21. | BLOCKED untuk batch terkait | `schemaManifest.js`; `DATABASE_DECISION_READINESS_TAHAP_2B.md`; Technical Plan register/reconciliation | Arti “core” ambigu dan bertentangan dengan scope final rating opsional | Pisahkan scope produk confirmed dari schema/lifecycle/acceptance; gate TD-21 secara eksplisit. |
| Batch 0005 memasukkan `ratings` tetapi `requiredGates` hanya TD-16/17 dan CR001-TBD-01..11. | BLOCKED | `BackEnd/src/db/migrationPlan.js` | Gate TD-21 tidak diperiksa untuk tabel ratings | Jangan jalankan; selaraskan batch gate dan validasi menyeluruh pada tahap implementasi berizin. |
| `assertMigrationAllowed` hanya menerima dua boolean TD-16 dan TD-17, tidak menerima batch; requiredGates tiap batch tidak dievaluasi. | BLOCKED | `migrationPlan.js` | Batch lain dapat luput dari TD-27/36/21/23/CR-001 bila dua flag true | Rancang validator batch-aware, deny-by-default, gate unknown/unapproved menolak. |
| `getMigrationPlanStatus` melaporkan `migrationToolLocked:false` sementara dependency/tool belum tersedia; pendingDecisions hanya TD-16/17. | BLOCKED / status menyesatkan | `migrationPlan.js`, `databaseClient.js`, readiness report Tahap 2B | Operator dapat mengira tool siap dan tidak melihat gate per batch | Perjelas semantik pada pekerjaan implementasi nanti; status TD tetap. |
| Batch 0001–0005 semua `executed:false`, tetapi entity tumpang tindih dan label fase mencakup “Fase 2”. | PROPOSED | `migrationPlan.js`, `schemaManifest.js` | Scope MVP dan dependensi batch tidak jelas setelah product lock | Tinjau urutan berdasar requirement final, eksplisitkan dependency/exclusion. |
| Tidak ada DDL; client selalu fail-closed. | BLOCKED | `databaseClient.js`; tidak ada migration SQL | Schema tidak dapat diverifikasi terhadap DATABASE.md | Pertahankan DDL disabled sampai keputusan dan gate selesai. |
| DATABASE.md berstatus draft; readiness/proposal lama mencatat perbedaan scope yang kini superseded. | BLOCKED untuk finalisasi | DATABASE.md, DATABASE_DECISION_READINESS_TAHAP_2B.md, DATABASE_DECISION_PROPOSAL.md, TECHNICAL_PLAN.md | Source of truth berisiko bercampur dengan proposal lama | Tandai scope produk lama sebagai superseded pada sinkronisasi berwenang; jangan ubah register TD otomatis. |

Audit tidak mengubah status TD. TD-21 dan TD-34 yang memiliki konflik pencatatan tetap menunggu resolusi eksplisit oleh pihak berwenang.

## 8. Backend Security Readiness

| Area | Status | Bukti/lokasi | Dampak | Rekomendasi |
|---|---|---|---|---|
| Helmet, CORS allowlist, batas body JSON | READY sebagai fondasi | Backend app/middleware dan config env | Baseline HTTP tersedia; hardening deployment belum terbukti | Tinjau origin produksi, proxy/TLS dan header deployment. |
| Request logging/error handling | READY terbatas | Middleware logger/error handler; request ID dan log ringkas | Redaction menyeluruh untuk semua PII/payload belum dibuktikan | Audit semua log/error/provider path sebelum produksi. |
| Rate limiting | READY terbatas | Rate limiter Map dalam proses; configurable | Reset saat restart dan tidak sinkron multi-instance | Evaluasi shared store/edge rate limit dan aturan OTP/login. |
| Request validation | READY terbatas | Validator dan route guards | Validasi sintaks bukan validasi bisnis/ownership/state/DB constraint | Standarkan kontrak dan validasi domain. |
| Secret management | BLOCKED production | .env.example placeholder; JWT validator; env loader | Secret store, rotasi, DB TLS dan pemisahan credential belum terbukti | Putuskan secret manager/rotasi dan larangan logging secret. |
| Transaction boundaries | BLOCKED | databaseClient.js stub | Tidak ada transaksi order/payment/audit/outbox | Rancang boundary setelah schema; header idempotency saja tidak cukup. |
| Redaction | READY terbatas / NOT VERIFIED menyeluruh | Logger/sanitizer helper | Tidak terbukti semua stack traces dan integration logs bebas PII | Review redaction sebelum integrasi. |
| Audit persistence | BLOCKED | Helper membentuk/sanitasi entry; tidak ditemukan sink; audit table proposed | Tidak ada audit trail permanen | Setujui schema, permission, retention, append-only write dan audit access. |

## 9. Authentication & Permission Readiness

| Area | Status | Bukti/lokasi | Dampak | Rekomendasi |
|---|---|---|---|---|
| JWT verification | READY sebagai helper, bukan auth aktif | `BackEnd/src/utils/jwt.js` dan `middlewares/authenticate.js`; validasi signature/exp/nbf/aud/iss/sid | Bisa memverifikasi token bila dikonfigurasi, tetapi flow aplikasi belum menerbitkannya | Sebut sebagai fondasi verifier, bukan auth end-to-end. |
| JWT issuance/password/OTP | BLOCKED | `modules/auth/auth.routes.js` memakai handler TBD; tidak ada issuance terhubung | Tidak ada login/registrasi produksi | Tutup TD auth/password hashing/OTP provider. |
| Session lifecycle/revocation | BLOCKED | Middleware default `isSessionRevoked` selalu false; user_sessions proposed | Logout/revoke lintas perangkat tidak terjamin | Implementasikan persistence setelah TD-08/09/16/26. |
| Role registry/provisioning | NEEDS OWNER APPROVAL | Role map/constants; TD-26 TBD untuk satu/multi-role dan provisioning Admin/Manager | Akun istimewa/lifecycle belum final | Putuskan provisioning, recovery, deactivation dan audit. |
| Default-deny granular permission | READY sebagai guard; permission aktif belum tersedia | `middlewares/authorize.js`; approvedPermissions default kosong; TD-10/29 | Ditolak sampai registry/matriks sah; belum ada registry/persistensi | Pertahankan default deny; definisikan matrix per route/aksi. |
| Manager Read-Only/no export | CONFIRMED PRODUCT DECISION; READY sebagai guard parsial | `requireManagerReadOnly` menolak selain GET/HEAD; export route menolak 403 | Guard method-level ada; DB principal/query/UI belum diverifikasi menyeluruh | Pertahankan Read-Only semua layer dan tanpa ekspor. |

Auth routes, tabel sesi, dan guard tidak berarti autentikasi/persistence aktif. Manager tidak boleh memiliki create/update/delete/approve/tindakan operasional atau export.

## 10. Payment Architecture Readiness

| Requirement/komponen | Status | Bukti/lokasi | Dampak | Rekomendasi |
|---|---|---|---|---|
| Tunai, QRIS, E-Wallet eksternal; pascalayanan; order dan payment status terpisah | CONFIRMED PRODUCT DECISION | Final Requirement Lock, DESIGN_FREEZE_FINAL.md, TECHNICAL_PLAN.md | Scope tidak dikembalikan ke cash-only/Fase 2 | Implementasi menghormati lifecycle. |
| Timeout digital 5 menit, retry/fallback Tunai, verifikasi sebelum PAID | CONFIRMED PRODUCT DECISION | Product lock dan Technical Plan reconciliation | Timeout/retry/fallback bukan pertanyaan owner lagi | Implementasikan sebagai kontrak; max retry tetap terbuka. |
| Provider dan webhook protocol | NEEDS OWNER APPROVAL / BLOCKED | TD-34 dan CR001-TBD-08; tidak ditemukan provider/webhook handler | Pembayaran nyata/callback terverifikasi belum tersedia | Putuskan provider, environment, signature, retry delivery, settlement/reconciliation. |
| Attempts, idempotency persistence, deduplication | BLOCKED | payment_attempts deferred/TBD_PHASE_2; idempotency header hanya validasi bentuk; tidak ada persistence | Double charge/callback duplikat/retry bersamaan belum dicegah | Rancang state machine, unique key, transaksi/locking dan duplicate-event ledger. |
| Timeout worker/reconciliation | BLOCKED | Tidak ditemukan worker/scheduler/reconciliation module | Attempt bisa tertinggal atau berbeda dengan provider | Tetapkan scheduler/outbox, expiry race dan reconciliation. |
| Refund/void/dispute | NEEDS OWNER APPROVAL | Final lock, Design Freeze, reconciliation | Kebijakan tidak boleh diasumsikan | Tahan workflow sampai keputusan pemilik. |
| QR simulasi | CONFIRMED PRODUCT DECISION | Payment baseline | Mock QR bukan pembayaran nyata | PAID hanya setelah backend/provider memverifikasi. |
| PIN/password dompet | CONFIRMED SECURITY REQUIREMENT | Payment baseline | Penyimpanan credential dompet dilarang | Jangan kumpulkan/simpan credential; gunakan alur provider. |

## 11. Private Storage Readiness

| Temuan | Status | Bukti/lokasi | Dampak | Rekomendasi |
|---|---|---|---|---|
| Provider storage stub meskipun default config bernama local_private. | BLOCKED | integrations/storage/privateDocumentStorage.js, registry, env loader | Tidak ada upload/file I/O/kontrol privat | Nama provider bukan bukti implementasi; jangan unggah file nyata. |
| Bukti Kirim wajib foto + nama penerima. | CONFIRMED PRODUCT DECISION | Final Requirement Lock; Technical Plan/API | Kebutuhan final, storage design belum final | Rancang metadata, ownership, akses role, audit download, validasi dan malware checks. |
| Private storage untuk dokumen dan bukti kirim | NEEDS OWNER APPROVAL / BLOCKED | TD-27; DB proposal/readiness | Provider, encryption, proxy/signed link dan retensi TBD | Putuskan akses privat, key management, retention/deletion sebelum upload. |
| Retention/deletion | NEEDS OWNER APPROVAL | TD-27/28/19 dan kebijakan privasi belum lengkap | Risiko penyimpanan berlebih atau kehilangan bukti | Tetapkan retention per jenis dan proses deletion/audit. |

## 12. Integration & Operational Readiness

| Domain | Status | Bukti | Dampak | Ketergantungan/rekomendasi |
|---|---|---|---|---|
| Maps/GPS/matching/trip tracking | BLOCKED / GATED | Map stub; GPS/matching/trip routes mengarah ke TBD; TD-07/12/30/36 | Tidak ada geocoding/routing/dispatch/tracking aktif | Putuskan provider, coverage, cadence, location permission/retention dan matching rules. |
| Chat teks/location sharing | CONFIRMED PRODUCT DECISION; BLOCKED teknis | Tidak ditemukan transport/store endpoint atau WebSocket/SSE aktif | Screen/kontrak tidak membuat komunikasi realtime | Tentukan transport, auth room, delivery, abuse, retention dan share lifecycle. |
| Basic SOS, bantuan, notifikasi | CONFIRMED scope; BLOCKED operasional | Push/OTP stub; support config placeholder; tidak ada SOS handler | Tidak ada dispatch atau jaminan notifikasi | Putuskan kanal, penerima, jam, escalation, SLA dan fallback; TD-18/22. |
| Complaints | CONFIRMED product decision; GATED implementation | Customer/Driver intake dan Admin tindak lanjut gated; TD-21/29 | Aktor masuk scope; state/SLA/permission belum aktif | Lengkapi acceptance, ownership, status, attachment dan audit. |
| Saved addresses/favorites | CONFIRMED product decision; BLOCKED | Tidak ditemukan model/API persistence aktif | Preferensi tidak bertahan antar sesi | Tentukan data owner, CRUD, privacy, delete dan endpoint. |
| Makanan/merchant/menu/food order | CONFIRMED service scope; GATED lifecycle | CR-001 routes blocked oleh TBD; model operasional belum final | Tidak ada food order nyata | Tutup merchant, onboarding, menu, lifecycle dan settlement. |
| Kirim Barang | CONFIRMED service scope; GATED lifecycle | Shipment routes/entity proposed; flow belum aktif | Tidak ada quote/matching/pickup/delivery transition | Putuskan tarif, matching, limits, cancellation, proof storage. |
| Promo | CONFIRMED untuk 4 layanan; BLOCKED rules | Routes gated; promo_redemptions proposed; CR001-TBD-07/08 | Redemption konsisten belum tersedia | Putuskan eligibility, stacking, quota, validity, concurrency, reversal. |
| Ratings | CONFIRMED optional two-way; GATED schema/acceptance | ratings core/deferred conflict; TD-21 | Jangan nonaktifkan keputusan produk lama | Putuskan acceptance, direction/order uniqueness, moderation/privacy. |
| Audit Log | CONFIRMED product decision; BLOCKED persistence | Sanitizer/helper ada; sink tidak ditemukan; entity proposed | Tidak ada trail andal | Prioritaskan taxonomy, append-only access, retention dan transaksi. |
| Manager reporting | CONFIRMED Read-Only no export; BLOCKED data/KPI | Read routes gated TD-23/15/16; DB views/principal belum diverifikasi | Angka belum tervalidasi; export tetap tidak tersedia | Putuskan KPI/source/window; query agregat read-only least privilege. |

Endpoint/module tanpa handler aktif diperlakukan sebagai mock, placeholder, PROPOSED/GATED/BLOCKED sesuai bukti; nama route/API contract bukan bukti integrasi.

## 13. Backup, Recovery & Deployment Readiness

| Area | Status | Bukti/lokasi | Dampak | Rekomendasi |
|---|---|---|---|---|
| Backup schedule/retention/RPO/RTO | NEEDS OWNER APPROVAL / UNKNOWN | TD-19; Technical Plan mengusulkan encrypted backup/restore drill, tidak ada konfigurasi operasional yang diperiksa | Recovery objective/biaya belum dapat ditetapkan | Tetapkan RPO/RTO, retention, lokasi, encryption, akses dan jadwal; lakukan restore drill saat infra tersedia. |
| Konsistensi data/file | BLOCKED | DB/storage belum aktif | Backup DB tanpa file atau sebaliknya dapat membuat referensi rusak | Rancang backup bersama DB dan private storage. |
| Deployment/secrets/TLS | UNKNOWN / NEEDS OWNER APPROVAL | Tidak ada target infra/secret manager/TLS DB terverifikasi | Host, version, network boundary dan secret lifecycle tidak diketahui | Tentukan dev/staging/prod, private network, TLS, rotation dan deployment principal. |
| Migration rollback/recovery | BLOCKED | Tidak ada migration tool/DDL; gate berpotensi luput | Perubahan schema parsial berisiko | Tetapkan rollback/forward-fix, backup gate, maintenance window dan restore. |

## 14. Technical Decision Matrix

| TD/keputusan | Status tercatat / klasifikasi audit | Hal yang diperlukan | Readiness |
|---|---|---|---|
| TD-16 | Proposed | Entity/field/key/FK/constraint/lifecycle/deletion per domain; audit/session/payment/support dan lokasi OTP | BLOCKED schema final. |
| TD-17 | TBD | MySQL target, mysql2 + Knex atau alternatif, migration/test/rollback | BLOCKED driver/tool. |
| TD-21 | Status tidak diubah; catatan scope lama perlu direkonsiliasi | Rating opsional dan complaint Customer/Driver final; acceptance/data/state/permission teknis terbuka | Batch ratings tanpa gate TD-21 BLOCKED. |
| TD-34 | Status tidak diubah; catatan non-tunai Fase 2 konflik dengan lock | Provider, webhook, attempts/state, max retry, idempotency/reconciliation | Payment digital BLOCKED; scope produk tidak kembali Fase 2. |
| TD-08/09/10/26/29 | Terbuka sesuai register | Auth/session, role provisioning, granular permission dan MFA bila relevan | Auth/RBAC produksi BLOCKED. |
| TD-14/15 | Terbuka sesuai register | Cash confirmation, komisi/pendapatan | Metode Tunai confirmed; detail operasi/finansial terbuka. |
| TD-18/22 | Terbuka sesuai register | Notification provider; SOS/help channel, recipients, escalation/SLA | Safety/help operasional BLOCKED. |
| TD-19/28 | Terbuka sesuai register | Backup/RPO/RTO, retention/deletion | Recovery/privacy UNKNOWN. |
| TD-23 | Terbuka sesuai register | KPI/report definitions and sources | Manager read-only confirmed; report BLOCKED. |
| TD-27 | TBD | Private storage/access/encryption/retention | Upload dan proof BLOCKED. |
| TD-11/12/13/30/36/37 | Terbuka sesuai register | Pricing, area/matching, cancellation, location, concurrency/lifecycle | Order/trip nyata BLOCKED. |
| CR001-TBD-01..06/08..11 | Terbuka sesuai register | Merchant, service operations, tariffs/matching/limits/commission/cancellation/integration/phase/state | Makanan/Kirim gated. |
| CR001-TBD-07 | Terbuka sesuai register | Promo eligibility/stacking/quota/period/redemption/reversal | Promo scope final; rule implementation BLOCKED. |
| Refund/void/dispute policy | NEEDS OWNER APPROVAL | Policy after verified digital payment, authorization, timing, evidence and accounting effects | Jangan implementasikan workflow mutasi. |

TD status di atas dicatat untuk audit; laporan ini tidak mengubah register.

## 15. Owner Approval Required

Persetujuan yang benar-benar diperlukan sebelum implementasi domain terkait:

1. **Pembayaran:** kebijakan refund, void, dan sengketa setelah pembayaran digital terverifikasi — **NEEDS OWNER APPROVAL**. Provider/gateway, protokol webhook, max retry, reconciliation, settlement dan duplicate handling juga perlu diputuskan (TD-34/CR001-TBD-08). Timeout lima menit, retry capability, dan fallback Tunai tidak diminta ulang.
2. **Database:** TD-16 (entity dan skema); TD-17 (MySQL version, driver/query/migration/test tooling—Knex + mysql2 direkomendasikan); rollback/forward-fix.
3. **Identity/access:** TD-26 account role/provisioning Admin/Manager; TD-08/09 auth/session; TD-10/29 granular permission/MFA bila berlaku. Manager tetap Read-Only 100% tanpa export.
4. **Storage/retention:** TD-27 provider, access, encryption/key management; TD-28 retention/privacy; bukti foto/dokumen dan audit access retention.
5. **Operasi/recovery:** TD-19 backup, retention, lokasi, RPO/RTO/restore drill; deployment target, secret management dan DB access.
6. **Operasi layanan:** CR001-TBD-01..06/08..11 untuk merchant, harga, matching, komisi, cancellation, integration, lifecycle Makanan/Kirim; CR001-TBD-07 aturan Promo. TD-11/12/13/30/36/37 terkait.
7. **Safety & support:** TD-18/22 dan kebijakan kanal/penerima/SLA SOS/Bantuan, notification escalation dan tindak lanjut keluhan.
8. **Ratings/complaints/reporting:** detail teknis TD-21; TD-23 KPI/source untuk Manager reports. Scope rating dua arah opsional dan complaint Customer/Driver tidak diminta persetujuan ulang.

Persetujuan produk final bukan item approval. Rincian teknis bukan pembukaan kembali scope final.

## 16. Technical Recommendation

1. Pertahankan DB fail-closed dan jangan aktifkan `DB_ENABLED` sebelum TD-16/17, konfigurasi aman, dan seluruh batch gate tervalidasi.
2. Ajukan **Knex + mysql2** untuk keputusan TD-17; verifikasi terhadap target deployment sebelum persetujuan.
3. Buat validator migration batch-aware, deny-by-default, memeriksa seluruh TD/CR wajib dan menolak gate unknown/belum disetujui. Tool status tidak boleh menyatakan siap ketika dependency tidak tersedia.
4. Rekonsiliasi model ratings: scope produk final, schema/acceptance terbuka; batch migration wajib mengakui TD-21.
5. Pisahkan order lifecycle dan payment. Payment memerlukan attempt/state machine, persisted idempotency, signature verification, webhook dedupe, timeout worker, locking/constraints dan reconciliation; jangan set PAID dari QR mock/callback belum diverifikasi.
6. Desain audit sink append-only dan private storage/access control sebelum menyimpan data sensitif.
7. Pertahankan manager read-only di route, registry permission, query/DB principal dan UI; jangan sediakan export.
8. Test hanya pada tahap berikutnya setelah keputusan, izin implementasi dan DB non-produksi tersedia. Tidak ada test dijalankan pada audit ini.

## 17. Dependency dan Blocker

| Blocker | Status | Menghalangi |
|---|---|---|
| TD-16/17 dan schema detail belum final | BLOCKED | DDL, persistence, DB tests. |
| Driver/tool tidak ada, client stub, DB config incomplete | BLOCKED | Koneksi/query/transaksi. |
| Validator tidak memeriksa required gates per batch; ratings tanpa TD-21; status tool misleading | BLOCKED | Migration aman. |
| TD-08/09/26/29 terbuka; session tidak persist/revoke | BLOCKED | Auth/RBAC production. |
| Payment provider/webhook/attempt/dedupe/reconciliation belum tersedia | BLOCKED | Payment digital dan double-charge protection. |
| Refund/void/dispute belum disetujui | NEEDS OWNER APPROVAL | Workflow setelah verifikasi digital. |
| TD-27 storage/access/retention terbuka; adapter stub | BLOCKED | Foto/dokumen nyata. |
| CR-001 merchant/pricing/matching/cancellation/lifecycle terbuka | BLOCKED | Makanan/Kirim nyata. |
| Map/chat/notification/SOS providers and support SLA unknown | BLOCKED | Trip, komunikasi, safety dan bantuan. |
| TD-19 backup/recovery and deployment unknown | UNKNOWN | Go-live dan data recovery. |

## 18. Recommended Implementation Sequence

Urutan ini rekomendasi, bukan izin implementasi:

1. Tutup technical decisions/owner approvals; pertahankan produk final dan status TD sampai keputusan otoritatif dicatat.
2. Kunci target DB (MySQL version/hosting), TD-17, env configuration, secret/TLS, backup baseline dan lingkungan non-produksi.
3. Finalisasi schema manifest/ERD dan migration batch setelah TD-16; perbaiki validasi required gates sebelum framework dipakai.
4. Bangun migration framework/client fail-closed, observability dan test terhadap engine target; migration hanya setelah formal gates sah.
5. Implementasikan auth, hashing, OTP, session persistence/revocation, role provisioning dan default-deny permission; manager read-only semua layer.
6. Implementasikan audit persistence/retention dan private storage/access, encryption, validation serta delete lifecycle.
7. Implementasikan core service/order, quote/pricing, persisted idempotency, concurrency dan matching sesuai TD terkait.
8. Implementasikan trip lifecycle, GPS/maps dan location privacy/retention; lalu chat/location sharing dan notification.
9. Implementasikan payment pascalayanan; attempt, timeout 5 menit, retry/fallback, provider verification, webhook security/dedupe, reconciliation. Tahan refund/void/dispute sampai approval.
10. Implementasikan merchant/menu dan Makanan/Kirim setelah CR001-TBD selesai, termasuk shipment proof storage.
11. Implementasikan promo/redemption, ratings, complaints/support/SOS dan saved addresses/favorites dengan permission/retention yang disetujui.
12. Implementasikan Manager reports dari sumber tervalidasi dengan Read-Only tanpa export.
13. Integrasikan frontend ke API nyata setelah endpoint/domain aktif; mockups bukan integrasi.
14. Lakukan integration/security/privacy testing, UAT, restore drill, deployment rehearsal dan release approval.

## 19. Risiko Jika Implementasi Dimulai Terlalu Cepat

- Migration dapat melewati TD batch selain TD-16/17 karena validator tidak membaca `requiredGates`.
- `ratings` bisa dibuat tanpa gate TD-21 dan berkonflik dengan status deferred.
- Pembayaran digital berisiko double charge, callback palsu/duplikat, atau PAID tanpa verifikasi.
- Order dan file bukti dapat kehilangan konsistensi atau terbuka tanpa storage/retention model.
- Session tidak dapat dicabut dan permission Admin/Manager dapat tidak konsisten.
- Scope Makanan/Kirim, tarif, komisi, cancellation dan Promo dapat tertanam berdasarkan asumsi.
- Audit log, backup dan restore yang belum nyata memberi kesan kontrol palsu.
- Dokumen historis (termasuk blueprint 65-screen dan database readiness lama) dapat mengembalikan keputusan produk yang telah final jika dibaca tanpa lock terbaru.

## 20. Final Conclusion

**Status Tahap 2C: COMPLETED untuk audit read-only dan rekomendasi; implementasi database/backend tetap BLOCKED.** Binary MySQL lokal tersedia, tetapi server tidak teramati aktif, dependency/tooling tidak tersedia, database client berupa stub, migration belum ada, dan gate belum aman untuk eksekusi. Rekomendasi utama adalah mengevaluasi serta meminta keputusan TD-17 atas **Knex + mysql2**, setelah schema TD-16 dan persyaratan operasi/deployment dipenuhi.

### Ringkasan pemeriksaan READ-ONLY dan validasi

- Audit tidak mengubah source code, package/config, .env/.env.example, schema, manifest, database, migration, status TD, desain Stitch, atau screen.
- Tidak ada test, build, install, start MySQL, koneksi/query DB, ataupun migration dijalankan (**NOT RUN**, sesuai batas tahap).
- Tidak ada perubahan database lokal atau aktivasi `DB_ENABLED`.
- Design Freeze tetap 72 screen (27/18/17/10) menurut dokumen baseline; tidak ada desain/screen diedit.
- Manager Read-Only tanpa export diperlakukan final; guard method-level ditemukan, tetapi DB/report layer belum terbukti siap.
- Refund, void, dispute tetap **NEEDS OWNER APPROVAL**.
- Worktree memiliki perubahan tracked/untracked sebelum pemeriksaan; semuanya dipertahankan. Laporan ini satu-satunya file yang dibuat untuk Tahap 2C.
- Keterbatasan: tidak dilakukan koneksi DB atau pemeriksaan runtime aplikasi; keberadaan credential/database, deployment aktual, backup provider, status integrasi eksternal, dan perilaku runtime endpoint tetap UNKNOWN/NOT VERIFIED.

