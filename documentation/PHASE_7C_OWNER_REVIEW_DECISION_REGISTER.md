# Phase 7C Owner Review Decision Register

**Project:** OJEK ONLINE  
**Tanggal:** 14 Desember 2026  
**Status:** OWNER REVIEW REGISTER PREPARED — WAITING FOR EXPLICIT OWNER DECISIONS — PHASE 7C IMPLEMENTATION STILL BLOCKED  
**Dokumen acuan utama:** `documentation/PHASE_7C_REVIEW_DECISION_RESOLUTION_REPORT.md`, Owner Decision Record Revision 9. Register ini berawal dari Revision 7; status TD-08/09 konseptual di bawah diperbarui dengan merujuk Revision 9.

## 1. Tujuan dan batas register

Register ini menyiapkan keputusan yang masih perlu ditinjau dan diisi pemilik proyek; keputusan konseptual TD-08/09 sudah dicatat pada Revision 9 dan tidak diminta ulang. Rekomendasi teknis di dalamnya bukan persetujuan. Kolom **Owner decision** sengaja dikosongkan untuk keputusan residual yang belum diberikan.

Register ini tidak mengubah status gate, persetujuan sebelumnya, manifest, migration plan, atau scope produk. **READY FOR OWNER REVIEW** pada laporan Revision 7 hanya berarti dokumen siap ditinjau; status implementasi Phase 7C tetap **BLOCKED**.

## 2. Ringkasan status Owner Review

| Area | Status saat ini | Catatan |
|---|---|---|
| TD-16 | Belum disetujui secara menyeluruh; klasifikasi review 13 kelompok terdiri dari 2 RECOMMENDED FOR APPROVAL, 8 CONDITIONAL, 2 BLOCKED, 1 DEFERRED, 0 TBD | Persetujuan tabel harus diberikan per kelompok/tabel dan tidak membuka tabel deferred atau blocked secara otomatis. |
| TD-17 | Persetujuan parsial | TD17-02 sampai TD17-08 APPROVED sesuai batas; TD17-01 PENDING — ENVIRONMENT CONFIRMATION REQUIRED. TD-17 tidak sepenuhnya approved. |
| TD dengan bagian keputusan/gate masih terbuka | **17 ID unik** | Daftar ada di Bagian 3. TD-08/09 memiliki policy konseptual yang disetujui tetapi residual teknis/gate terbuka; TD-17 dan TD17-01 dihitung terpisah. |
| MONEY | MONEY-01 dan MONEY-02 APPROVED; MONEY-03 TBD | Persetujuan teknis tipe/serialisasi dan pembulatan tidak mengesahkan formula bisnis atau DDL. |
| CR-001 | CR001-TBD-01 sampai CR001-TBD-11 masih terbuka sesuai cakupannya | Batch 0005 tetap tertahan gate source. Pemetaan retensi bukti kirim terkait CR001-TBD-06 tetap BLOCKED karena konflik sumber. |
| Tabel bertatus khusus | `payment_attempts` DEFERRED; `promo_redemptions` BLOCKED/GATED | `promo_redemptions` bukan anggota `DEFERRED_TABLES`. |
| Implementasi Phase 7C | **BLOCKED** | Tidak ada izin membuat schema/DDL atau menjalankan migration dari register ini. |

## 3. Daftar 17 TD dengan bagian keputusan atau gate yang masih terbuka

**Status TD-08/09:** Owner Decision Record Revision 9 menyetujui policy konseptual. Baris TD-08/09 di bawah mencatat residual open items dan gate implementasi, bukan permintaan persetujuan ulang atas policy tersebut. Jumlah 17 adalah ID TD yang masih memiliki bagian keputusan/dependency/gate terbuka, bukan 17 ID yang seluruh cakupannya belum pernah disetujui.

Rekomendasi berikut adalah opsi untuk pertimbangan pemilik, bukan pilihan yang sudah diputuskan. Jangan memasukkan angka, provider, aturan bisnis, atau nilai default yang belum disetujui.

| Decision ID | Domain | Current status | Recommendation (for owner review only) | Impact if unresolved | Owner decision | Notes |
|---|---|---|---|---|---|---|
| TD-08 | Identitas login dan OTP | **PARTIALLY APPROVED - residual technical items OPEN/TBD; implementation gate BLOCKED** | Policy konseptual (identitas, kanal, verifikasi, expiry/attempt/resend, keamanan konseptual, perubahan identitas dan recovery) telah disetujui pada Revision 9. Provider, biaya/kontrak, konfigurasi, compliance, detail hash/callback dan recovery teknis tetap terbuka. | Alur runtime/provider belum dapat diaktifkan; nullability dan schema identitas belum disetujui. | Policy konseptual tercatat pada Revision 9; keputusan residual belum diberikan. | Persetujuan konseptual bukan persetujuan provider, schema, endpoint atau implementasi. Berkaitan dengan `users` dan `otp_challenges`. |
| TD-09 | Sesi, password dan keamanan akun | **PARTIALLY APPROVED - residual technical items OPEN/TBD; implementation gate BLOCKED** | Policy konseptual password, sesi/perangkat, lockout, pemulihan, penghapusan akun serta batas Admin/Manager telah disetujui pada Revision 9. Detail token/session storage, password history, rate limit dan keamanan produksi tetap terbuka. | Sesi dan autentikasi runtime belum dapat diimplementasikan; izin role/permission tetap tunduk pada TD-10/26/29. | Policy konseptual tercatat pada Revision 9; keputusan residual belum diberikan. | Tidak menetapkan konfigurasi token atau schema `user_sessions`. TD-16/17 tetap menghalangi DDL/migration. |
| TD-11 | Tarif Ojek dan Mobil | TBD | Tetapkan komponen, formula, pembulatan bisnis, surge bila ada, dan masa berlaku estimasi sebelum harga final digunakan. | Estimasi dan total biaya nyata tidak boleh difabrikasi; laporan yang bergantung tarif belum dapat menghitung nilai final. |  | Tidak mengisi tarif, persentase, atau nominal. MONEY-02 tidak menentukan formula ini. |
| TD-12 | Matching Driver | TBD | Tetapkan aturan matching, peran Haversine, area, timeout, re-offer, dan batas percobaan setelah parameter operasional ditinjau. | Penawaran dan pencarian Driver belum dapat berjalan dengan aturan final. |  | Tidak menentukan radius, timeout, atau jumlah retry. Berkaitan dengan `order_offers`. |
| TD-13 | State machine order | TBD | Sahkan enum/transisi, aktor, aturan pembatalan, biaya terkait, dan keputusan `DRIVER_ARRIVED`. | Transisi order dan pencatatan histori berisiko tidak konsisten atau menimbulkan status/biaya sengketa. |  | `COMPLETED` tetap berbeda dari `PAID`; perubahan enum menunggu keputusan ini dan gate terkait. |
| TD-14 | Konfirmasi pembayaran Tunai | TBD | Putuskan aktor, waktu, bukti, idempotensi, koreksi dan penanganan sengketa konfirmasi. | Order tidak boleh ditandai lunas berdasarkan asumsi; endpoint konfirmasi tetap tertutup. |  | `COMPLETED` bukan bukti `PAID`. |
| TD-15 | Komisi dan pendapatan Driver | TBD | Tetapkan formula komisi/pendapatan, waktu pengakuan, pembulatan bisnis dan perlakuan pembatalan. | Nilai `driver_earnings` dan laporan pendapatan tidak boleh ditampilkan sebagai nilai final. |  | Nilai tetap NULL/`PENDING_RULE` selama aturan belum disetujui. MONEY-02 tidak menetapkan formulanya. |
| TD-18 | Notifikasi dan kanal | TBD | Tentukan kanal/provider dan pemetaan event untuk in-app, push, dan SMS; pertimbangkan isi payload dan kebutuhan token perangkat. | Kanal eksternal tidak boleh diaktifkan; pemetaan dan provider belum dapat dikunci. |  | Retensi isi notifikasi tetap TD-19, bukan TD-18. |
| TD-19 | Retensi, backup, dan pemulihan | TBD | Tetapkan kebijakan per kategori data: retensi/purge, backup, lokasi salinan, RPO/RTO dan prosedur restore setelah tinjauan hukum, keamanan, dan operasi. | Kategori data terkait belum siap untuk penggunaan produksi dan belum ada kebijakan pemulihan yang disetujui. |  | Bukan satu durasi universal atau gate DDL untuk semua tabel. Lihat pemetaan kategori pada Revision 7 Bagian 8.1. |
| TD-21 | Rating dan pengaduan | TBD | Tetapkan acceptance/schema rating opsional dan lifecycle, izin serta penerimaan pengaduan sebelum membuka fungsi terkait. | `ratings` tetap DEFERRED; intake/tindak lanjut `complaints` tetap tertutup. |  | Scope rating opsional dan aktor pengaduan tidak dibuka ulang oleh keputusan teknis ini. TD-29 mengatur akses. |
| TD-23 | KPI dan laporan Manager | TBD | Sahkan definisi KPI, sumber, periode, timezone, agregasi dan batas field/data untuk setiap laporan. | Laporan Manager belum dapat menghasilkan metrik terdefinisi atau ekspor yang sah. |  | Manager tetap read-only. CSV hanya memakai data aktual yang diizinkan serta permission/gate yang terpenuhi. |
| TD-27 | Private storage dokumen dan akses | TBD | Pilih pendekatan private storage dan pola akses Admin berizin untuk dokumen driver; tetapkan retensi bersama keputusan terkait. | `driver_documents` dan media privat terkait belum boleh diunggah/diakses secara operasional. |  | Pada `audit_logs`, TD-27 hanya berlaku jika event audit mencakup akses file/objek privat. Pemetaan media bukti tetap tunduk konflik CR001-TBD-06. |
| TD-28 | Retensi, arsip, presisi, privasi dan penghapusan lokasi | TBD | Putuskan kebijakan lokasi `driver_locations`, termasuk arsip/purge, presisi, privasi dan penghapusan berdasarkan kebutuhan serta dasar yang disetujui. | Penyimpanan/penggunaan historis lokasi belum siap untuk produksi. |  | Lifecycle izin/background/koneksi dan freshness dipisahkan ke TD-37. Tidak menetapkan durasi atau presisi default. |
| TD-29 | Permission granular dan akses | TBD | Tetapkan matriks permission per route, aksi, data/field, role Admin/Manager dan kebutuhan MFA sesuai register. | Akses data sensitif dan ekspor harus default-deny; tidak ada hak baca/ekspor yang dapat diasumsikan. |  | Tidak mengubah Manager read-only. Ekspor CSV tetap memerlukan izin eksplisit dan sumber data sah. |
| TD-34 | Pembayaran digital | TBD | Putuskan integrasi pembayaran digital, kesiapan aktivasi dan provider melalui keputusan yang berwenang; selaraskan register tanpa mengubah scope produk. | QRIS/E-Wallet eksternal belum dapat memindahkan uang sungguhan; attempt/webhook dan settlement tetap gated. |  | Tidak memilih provider, protokol, signature atau aturan bisnis. Berbeda dari CR001-TBD-08 yang merinci payment/attempt dan interaksi Promo. |
| TD-36 | Kendaraan aktif Driver | TBD | Sahkan model kendaraan aktif, verifikasi per kendaraan, kecocokan layanan dan invariant penyimpanan. | Eligibility Driver dan matching per layanan tidak dapat dikunci. |  | Pilihan model relasi/kolom tetap bahan review, bukan DDL yang disetujui. |
| TD-37 | Lifecycle lokasi Driver | TBD | Tetapkan lifecycle operasional untuk background, izin, stale, koneksi pulih dan replay berdasarkan review produk/privasi. | Tracking dan pemakaian lokasi Driver tidak dapat dijalankan dengan perilaku final. |  | Tidak menetapkan ambang freshness, interval, atau masa simpan; retensi tetap TD-19/28. |

## 4. TD-17: persetujuan parsial dan konfirmasi lingkungan

TD17-02 sampai TD17-08 telah disetujui hanya dalam batas berikut. Persetujuan ini tidak menyetujui TD-16, pemasangan dependency, aktivasi database, pembuatan DDL, atau eksekusi migration.

| Decision ID | Keputusan tercatat | Current status | Batas persetujuan |
|---|---|---|---|
| TD17-01 | MySQL 8.4 sebagai kandidat utama | PENDING — ENVIRONMENT CONFIRMATION REQUIRED | Perlu konfirmasi server/hosting/lingkungan target dan kompatibilitas. Versi final belum disetujui. |
| TD17-02 | Driver `mysql2` Promise API | APPROVED | Pilihan driver/API; dependency belum boleh dipasang atas dasar persetujuan ini saja. |
| TD17-03 | Repository tipis dengan raw SQL terparameterisasi | APPROVED | Tidak mengizinkan implementasi query domain. |
| TD17-04 | Tidak memakai ORM pada tahap ini | APPROVED | Tidak menutup review teknologi di masa depan melalui keputusan tersendiri. |
| TD17-05 | Umzug utama; dbmate alternatif | APPROVED | Tool belum dipasang; tidak mengizinkan migration dijalankan. |
| TD17-06 | Migration bernomor empat digit, immutable, SHA-256 checksum | APPROVED | Pendekatan versioning; tidak mengizinkan pembuatan atau penerapan DDL. |
| TD17-07 | Rollback development; production forward-only | APPROVED | Prosedur staging dan backup/restore tetap memerlukan keputusan lain, termasuk TD-19. |
| TD17-08 | Pengujian migration dengan MySQL terisolasi dan data sintetis | APPROVED — APPROACH ONLY | Hanya menyetujui pendekatan. Kebijakan formal data sintetis, pelabelan, penggunaan, dan pengisian dataset tetap menunggu persetujuan. |

## 5. Uang: persetujuan teknis dan keputusan terbuka

| Decision ID | Current status | Batas |
|---|---|---|
| MONEY-01 | APPROVED | `DECIMAL(12,2)`, serialisasi API sebagai string desimal, tanpa FLOAT/DOUBLE. Tidak mengizinkan DDL sebelum TD-16 dan keputusan schema yang relevan. |
| MONEY-02 | APPROVED | Pembulatan `HALF_UP` pada batas transaksi. Tidak menetapkan formula atau nilai bisnis. |
| MONEY-03 | TBD | Formula tarif, komisi dan diskon menunggu pemilik yang berwenang; termasuk keputusan bisnis TD-11/TD-15. Tidak menambahkan angka contoh atau default. |

## 6. CR-001 yang masih terbuka atau terblokir

Setiap CR001-TBD berikut tetap terbuka. Gate batch source 0005 memuat CR001-TBD-01 sampai CR001-TBD-11; pemetaan ini tidak berarti seluruh keputusan mempunyai fungsi atau cakupan tabel yang sama.

| Decision ID | Domain | Current status | Hal yang perlu diputuskan | Dampak jika belum diputuskan | Owner decision |
|---|---|---|---|---|---|
| CR001-TBD-01 | Lifecycle merchant | TBD | Onboarding dan operasi merchant. | Model merchant dan operasi FOOD tidak dapat diaktifkan. |  |
| CR001-TBD-02 | Harga menu | TBD | Sumber dan aturan harga menu. | Harga makanan tidak dapat ditetapkan sebagai nilai operasional. |  |
| CR001-TBD-03 | Kendaraan FOOD/DELIVERY | TBD | Kebutuhan kendaraan dan kapabilitas layanan. | Assignment dan operasi Driver untuk layanan tersebut belum final. |  |
| CR001-TBD-04 | Detail kiriman | TBD | Jenis barang, dimensi, berat, nilai dan detail terkait. | Struktur/data kiriman belum dapat dikunci. |  |
| CR001-TBD-05 | Komisi per layanan | TBD | Perbedaan komisi antar layanan. | Komisi untuk layanan CR-001 tidak boleh dihitung final. |  |
| CR001-TBD-06 | Pembatalan, biaya, refund, sengketa per layanan | TBD; pemetaan retensi bukti kirim BLOCKED | Aturan pembatalan/biaya/refund/sengketa per layanan. | Aturan bisnis pembayaran/pembatalan belum final. Pemetaan gate CR-001 untuk retensi bukti kirim tetap BLOCKED karena C-07 bertentangan dengan definisi register 06. | Jangan ubah definisi kanonis CR001-TBD-06 atau gunakan 06 sebagai gate bukti kirim tanpa rekonsiliasi berwenang. |
| CR001-TBD-07 | Aturan Promo | TBD | Eligibility, stacking, kuota, limit, periode, reservasi, expiry, kalkulasi dan reversal. | Promo/redemption tetap gated dan tidak dapat dipakai operasional. |  |
| CR001-TBD-08 | Detail teknis payment dan interaksi Promo | TBD | Provider/protokol, attempt, retry maksimum, idempotensi, callback, settlement dan interaksi Promo. | Attempt digital/webhook dan interaksi payment-Promo tidak dapat dirancang atau diaktifkan secara final. | Timeout 5 menit, retry dan fallback Tunai tetap requirement yang sudah ditetapkan; jangan menetapkan detail lain lewat asumsi. |
| CR001-TBD-09 | Integrasi pihak ketiga | TBD | Integrasi merchant, peta, pembayaran, notifikasi dan pihak ketiga lainnya. | Tidak ada provider atau integrasi yang dapat dianggap aktif. |  |
| CR001-TBD-10 | Fase operasi dan aktivasi | TBD | Urutan/fase layanan dan Promo, kriteria kesiapan serta rollout. | Scope produk tidak menjadi izin aktivasi operasional. |  |
| CR001-TBD-11 | Status order khusus dan peran merchant | TBD | Status khusus FOOD/DELIVERY dan peran merchant. | Alur operasional makanan/kiriman belum final. |  |

`promo_redemptions` tetap **BLOCKED/GATED**, bukan DEFERRED. Dependency konseptual FK ke `promos`, `orders`, dan `users` tetap harus dipenuhi, tetapi tidak menetapkan urutan migration baru. `payment_attempts` tetap **DEFERRED** dan tidak berada pada batch executable saat ini.

## 7. Keputusan tambahan yang menjadi prasyarat

| Decision ID / item | Current status | Keputusan atau konfirmasi yang dibutuhkan | Dampak jika terbuka | Owner decision |
|---|---|---|---|---|
| TD-16 per kelompok/tabel | Belum disetujui menyeluruh | Pemilik meninjau rekomendasi TD-16 per tabel/kelompok; persetujuan harus menyebut cakupan yang disetujui dan dikecualikan. | DDL tetap tertutup; rekomendasi Customer tidak mengesahkan tabel fisik `users`. |  |
| ENV-01 / TD17-01 | PENDING — ENVIRONMENT CONFIRMATION REQUIRED | Konfirmasi versi server, dukungan, driver, hosting dan lingkungan target. | MySQL 8.4 tetap kandidat, bukan versi final. |  |
| ENV-02 | Belum dikonfirmasi | Konfirmasi lingkungan pengujian migration yang benar-benar terisolasi. | Pendekatan TD17-08 belum berarti lingkungan tersedia atau dapat dijalankan. |  |
| ENV-03 / TD-19 | TBD | Konfirmasi lokasi backup dan prosedur restore bersama kebijakan TD-19. | Jalur backup/restore belum disetujui. |  |
| Kebijakan formal data sintetis | DRAFT / NEEDS OWNER CONFIRMATION | Putuskan pelabelan, penggunaan, pengisian dataset, paparan demo/screenshot, retensi, dan persetujuan fixture. | TD17-08 hanya menyetujui pendekatan testing terisolasi; bukan kebijakan umum data sintetis. |  |
| Refund, void, dispute pembayaran digital terverifikasi | NEEDS OWNER APPROVAL | Putuskan secara terpisah sebelum alur terkait diimplementasikan. | Tidak ada default refund/void/dispute; operasi digital tetap simulasi/gated. |  |
| TD-22 Bantuan / support (bila domain dipilih) | TBD | Tetapkan saluran, pemilik tindak lanjut, nomor/kontak dan SLA sebelum konfigurasi bantuan digunakan. | Jangan tampilkan kontak atau target bantuan fiktif. |  |
| TD-24 deployment/CI/observability (sebelum deployment/release) | TBD | Tetapkan hosting, CI/CD, observability dan target operasional pada fase yang berwenang. | Tidak ada klaim kesiapan deployment/production. |  |
| TD-26 model role/provisioning (sebelum auth) | TBD | Putuskan satu/multi-role dan provisioning Admin/Manager. | Auth dan provisioning tetap tertutup; tidak mengubah status kelompok TD-16. |  |

TD-16 dan TD-17 adalah prasyarat DDL/migration. TD-19 adalah dependency retensi, backup, dan pemulihan per kategori/use case; bukan gate DDL universal. Gate domain lain berlaku pada tabel, fungsi, atau penggunaan terkait.

## 8. Dampak keputusan terhadap batch migration

Kolom **source `requiredGates`** di bawah merujuk pada `migrationPlan.js` yang diperiksa. Dependency tambahan adalah keputusan domain, akses, retensi, atau aktivasi yang belum tercatat sebagai gate migration source; pencantuman di sini tidak mengubah source.

| Batch | Isi menurut source | `requiredGates` source saat ini | Keputusan/dependency tambahan yang perlu disetujui sesuai domain | Dampak jika belum selesai |
|---|---|---|---|---|
| 0001 | `users`, `otp_challenges`, `user_sessions`, `services`, `promos`, `orders`, `payments`, `order_status_history`, `notifications`, `support_configs`, `audit_logs` | TD-16, TD-17 | TD-08/09 (identitas/OTP/sesi); TD-11 (tarif); TD-14 (konfirmasi Tunai); TD-18 (kanal/provider); TD-19 untuk kategori identitas, OTP/sesi, order/history, payment, isi notifikasi dan audit; TD-29 (pembaca/akses); CR001-TBD-07 rules Promo dan TD-10/CR001-TBD-10 aktivasi sesuai fungsinya. | Source hanya mencatat TD-16/17 pada batch; tanpa keputusan domain, tabel mungkin tersedia tetapi penggunaan/aktivasi domain tetap dilarang. Gate yang belum ada tidak boleh dianggap otomatis terpenuhi. |
| 0002 | `drivers`, `vehicles`, `driver_documents`, `order_offers`, `driver_locations`, `driver_earnings` | TD-16, TD-17, TD-27, TD-36 | TD-12/13 untuk matching/order offers; TD-15 earnings; TD-19 untuk dokumen, lokasi, earnings; TD-28 privasi lokasi; TD-37 lifecycle lokasi. TD-27 pada batch ini berkaitan dengan private storage dokumen, bukan seluruh tabel Driver. | Batch menggabungkan storage dokumen, kendaraan, matching, lokasi dan finansial; approval satu domain tidak otomatis menyetujui domain lainnya. |
| 0003 | `complaints` | TD-16, TD-17, TD-21 | TD-19 untuk retensi kasus/bukti; TD-29 untuk akses pembaca. | Intake dan akses pengaduan tetap tertutup jika lifecycle, retensi, dan permission belum disetujui. |
| 0004 | Views laporan (tidak ada tabel pada array batch source) | TD-16, TD-17, TD-23 | TD-29 untuk permission/akses Manager. Retensi mengikuti kategori sumber; TD-19 tidak ditambahkan otomatis pada view. | Definisi laporan dan akses tidak boleh diasumsikan. Manager tetap read-only; CSV tetap default-deny. |
| 0005 | `merchants`, `menu_items`, `food_orders`, `food_order_items`, `shipment_details`, `promo_redemptions` | TD-16, TD-17, CR001-TBD-01..11 | TD-27 untuk private storage bukti/media; TD-28 untuk privasi/pembatasan akses media sejauh didukung sumber; TD-19 untuk kategori kiriman/bukti dan ledger promo; seluruh CR-001 sesuai fungsi masing-masing. CR001-TBD-06 tetap konflik untuk retensi bukti. | Seluruh batch tetap BLOCKED sampai gate source yang diwajibkan terpenuhi. `promo_redemptions` tetap BLOCKED/GATED; pemetaan bukti kirim tetap BLOCKED. |

`payment_attempts` tidak tercantum pada batch executable: tetap DEFERRED hingga TD-16 (struktur), TD-17 (database/migration), TD-34 (integrasi digital), CR001-TBD-08 (detail teknis) disetujui terpisah; TD-19 tetap mengatur retensi finansial bila kategori itu dipakai.

## 9. Prasyarat sebelum Phase 7C implementation

1. Pemilik mencatat keputusan TD-16 per kelompok/tabel dengan batas yang eksplisit.
2. TD17-01 tetap menunggu konfirmasi lingkungan; persetujuan TD17-02 sampai TD17-08 tidak menggantikan konfirmasi ini atau TD-16.
3. Pemilik memutuskan TD dan CR yang relevan untuk domain/batch yang dipertimbangkan, termasuk retensi/privasi, akses, dan penggunaan produksi.
4. Rekonsiliasi konflik sumber CR001-TBD-06 untuk bukti pengiriman oleh pihak/dokumen yang berwenang; sampai saat itu pemetaan tersebut BLOCKED.
5. Kebijakan formal data sintetis serta ENV-02/03 harus diselesaikan sebelum lingkungan pengujian migration dijalankan.
6. Setelah keputusan terdokumentasi, perubahan source/schema/migration hanya boleh dilakukan melalui tugas implementasi terpisah yang memiliki otorisasi dan gate relevan. Register ini bukan izin untuk memulai Phase 7C atau Phase 7D.

## 10. Formulir keputusan pemilik proyek

Isi kolom **Owner decision**, nama/peran, tanggal, dan referensi persetujuan. Biarkan kosong sampai pemilik proyek mengisi. Persetujuan harus menyatakan cakupan, syarat, dan keputusan yang ditolak/ditunda; tidak ada nilai default jika kosong.

| Decision ID | Ringkasan keputusan yang perlu dicatat | Owner decision / syarat | Nama dan peran pemilik | Tanggal | Referensi persetujuan |
|---|---|---|---|---|---|
| TD-08 | Residual teknis/provider/security (policy konseptual tercatat Revision 9) |  |  |  |  |
| TD-09 | Residual teknis sesi/token/security (policy konseptual tercatat Revision 9) |  |  |  |  |
| TD-11 | Tarif Ojek/Mobil |  |  |  |  |
| TD-12 | Matching Driver |  |  |  |  |
| TD-13 | State machine order |  |  |  |  |
| TD-14 | Konfirmasi pembayaran Tunai |  |  |  |  |
| TD-15 | Komisi dan pendapatan Driver |  |  |  |  |
| TD-18 | Provider dan kanal notifikasi |  |  |  |  |
| TD-19 | Retensi, backup, pemulihan |  |  |  |  |
| TD-21 | Rating dan pengaduan |  |  |  |  |
| TD-23 | KPI dan laporan Manager |  |  |  |  |
| TD-27 | Private storage dokumen/media |  |  |  |  |
| TD-28 | Retensi/privasi/lifecycle data lokasi |  |  |  |  |
| TD-29 | Permission granular dan akses |  |  |  |  |
| TD-34 | Pembayaran digital |  |  |  |  |
| TD-36 | Kendaraan aktif Driver |  |  |  |  |
| TD-37 | Lifecycle lokasi Driver |  |  |  |  |
| TD17-01 | Konfirmasi MySQL 8.4 dan lingkungan target |  |  |  |  |
| TD-16 | Persetujuan per kelompok/tabel schema |  |  |  |  |
| MONEY-03 | Formula tarif, komisi, diskon |  |  |  |  |
| CR001-TBD-01 | Lifecycle merchant |  |  |  |  |
| CR001-TBD-02 | Harga menu |  |  |  |  |
| CR001-TBD-03 | Kendaraan FOOD/DELIVERY |  |  |  |  |
| CR001-TBD-04 | Detail kiriman |  |  |  |  |
| CR001-TBD-05 | Komisi per layanan |  |  |  |  |
| CR001-TBD-06 | Pembatalan/biaya/refund/sengketa per layanan (definisi kanonis); resolusi konflik bukti kirim dicatat terpisah |  |  |  |  |
| CR001-TBD-07 | Aturan Promo |  |  |  |  |
| CR001-TBD-08 | Detail teknis payment/attempt dan interaksi Promo |  |  |  |  |
| CR001-TBD-09 | Integrasi pihak ketiga |  |  |  |  |
| CR001-TBD-10 | Fase operasi dan aktivasi |  |  |  |  |
| CR001-TBD-11 | Status order khusus dan peran merchant |  |  |  |  |
| POLICY-SYNTHETIC-DATA | Kebijakan formal data sintetis |  |  |  |  |
| REFUND-VOID-DISPUTE | Kebijakan pembayaran digital |  |  |  |  |
| ENV-02 | Lingkungan migration test terisolasi |  |  |  |  |
| ENV-03 | Lokasi backup dan prosedur restore |  |  |  |  |

TD17-02 sampai TD17-08 serta MONEY-01/02 dicatat sebagai APPROVED dalam Owner Decision Record Revision 7; formulir ini tidak meminta persetujuan ulang dan tidak memperluas batas keputusan tersebut.

**Catatan Revision 9 - TD-08/09.** Pertanyaan konseptual TD-08/09 yang sebelumnya menunggu keputusan telah **SUPERSEDED** oleh Owner Decision Record Revision 9. Residual teknis dan implementation gates tetap terbuka. Kolom Owner decision untuk residual dibiarkan kosong karena belum ada keputusan tambahan.

## 11. Batasan yang tetap berlaku

- Internal OJEK Wallet tetap di luar MVP.
- QRIS dan E-Wallet eksternal adalah metode dalam scope produk, tetapi transaksi uang sungguhan tetap simulasi sampai integrasi dan gate disetujui.
- FOOD dan DELIVERY adalah scope produk; aktivasi operasional menunggu CR-001 yang relevan.
- Manager tetap read-only. CSV hanya boleh memuat data aktual, tersedia, diizinkan dan sesuai permission/gate; tidak boleh memuat data sintetis, contoh, angka nol pengisi atau hasil fabrikasi.
- TD17-08 hanya menyetujui pendekatan pengujian migration dengan lingkungan terisolasi dan data sintetis. Kebijakan formal data sintetis tetap menunggu persetujuan.
- `payment_attempts` tetap DEFERRED. `promo_redemptions` tetap BLOCKED/GATED, bukan DEFERRED.
- CR001-TBD-06 tidak digunakan untuk memetakan retensi bukti kirim; konflik sumber tersebut tetap BLOCKED.
- TD17-01 tetap PENDING — ENVIRONMENT CONFIRMATION REQUIRED. Persetujuan parsial TD-17/MONEY tidak membuka gate lain.
- Tidak ada DDL, schema, migration, seed, instalasi dependency, koneksi/query database, aktivasi DB_ENABLED, autentikasi/OTP/session/RBAC, CRUD/API domain, frontend, integrasi pembayaran, atau gate yang aktif melalui register ini.
- Tidak ada gate yang terbuka hanya karena fase proyek dimulai. Tidak ada izin untuk Phase 7C implementation atau Phase 7D.

## 12. Rekomendasi langkah berikutnya

1. Pemilik meninjau tabel 17 TD dan formulir keputusan pada Bagian 10, lalu mengisi keputusan hanya untuk cakupan yang secara eksplisit disetujui.
2. Catat setiap keputusan dengan nama/peran, tanggal, syarat, serta referensi persetujuan; biarkan keputusan yang belum disepakati tetap TBD/BLOCKED.
3. Selesaikan konfirmasi lingkungan TD17-01 dan prasyarat terkait tanpa menganggapnya sebagai persetujuan TD-16.
4. Rekonsiliasi konflik CR001-TBD-06 untuk bukti kirim dengan pemilik sumber yang berwenang.
5. Setelah keputusan/gate ditutup dan dicatat secara resmi, ajukan rencana implementasi terpisah untuk review. Register ini sendiri tidak memulai Phase 7C atau Phase 7D.

## Status akhir

**OWNER REVIEW REGISTER PREPARED — WAITING FOR EXPLICIT OWNER DECISIONS — PHASE 7C IMPLEMENTATION STILL BLOCKED**
