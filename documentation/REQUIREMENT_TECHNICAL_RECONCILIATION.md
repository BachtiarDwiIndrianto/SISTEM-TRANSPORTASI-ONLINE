# Rekonsiliasi Requirement dan Keputusan Teknis

**Tanggal:** 9 Desember 2026  
**Cakupan:** rekonsiliasi dokumentasi terhadap Design Freeze Final, Master Feature List Final, dan Final Requirement Lock.  
**Status:** dokumen rekonsiliasi; bukan persetujuan TD, perubahan schema, atau izin implementasi.

## 1. Acuan dan aturan membaca status

Urutan otoritas untuk requirement produk pada dokumen ini: keputusan Final Requirement Lock dan `DESIGN_FREEZE_FINAL.md` → `MASTER_FEATURE_LIST_FINAL.md` → `FEATURE_TO_SCREEN_MATRIX_FINAL.md` → PRD dan dokumen teknis terkait. Baseline layar tetap 27 Customer + 18 Driver + 17 Admin + 10 Manager = 72. Dokumen ini tidak mengubah screen atau keputusan desain.

Label **Disetujui** berarti keputusan produk telah diberikan pemilik dan tidak meminta persetujuan ulang. Label tersebut tidak menyatakan API/DB/implementasi siap. Label **TD status tercatat** menyalin status yang ada di register; laporan ini tidak mengubahnya. Kode endpoint di matriks adalah kontrak yang sudah ada jika disebut, atau area API yang harus diselaraskan; keberadaan kontrak bukan bukti route aktif. Nama entitas DB adalah kandidat konseptual/proposed, bukan persetujuan migrasi.

Sumber diperiksa: `IMPLEMENTATION_READINESS_AUDIT.md` (9 Desember 2026), `DESIGN_FREEZE_FINAL.md`, `MASTER_FEATURE_LIST_FINAL.md`, `FEATURE_TO_SCREEN_MATRIX_FINAL.md`, PRD kanonis, `TECHNICAL_PLAN.md` (register TD-01…37), `API_SPECIFICATION.md`, `DATABASE.md`, `DATABASE_SCOPE_DECISION.md`, `DATABASE_DECISION_READINESS_TAHAP_2B.md`, `DATABASE_DECISION_PROPOSAL.md`, serta laporan CR-001. Tidak ditemukan register TD terpisah yang lebih baru; Technical Plan §22 adalah register TD kanonis yang ditemukan.

## 2. Daftar konflik

| ID | Konflik dokumentasi | Keputusan acuan | Dampak / rekonsiliasi yang diperlukan |
|---|---|---|---|
| C-01 | `TD-34`, API §3.4/§6, PRD §8, DB scope/DB menyebut pembayaran non-tunai hanya Fase 2 atau nonaktif MVP. API `EP-ORD-001` menerima CASH saja; belum ada alur digital. | QRIS dan E-Wallet eksternal disetujui; pembayaran sesudah layanan selesai; timeout digital 5 menit; retry dan fallback Tunai. | Konflik scope dan lifecycle. TD-34 tidak boleh dipakai sebagai alasan menurunkan keputusan final; status TD tetap tercatat sampai pemilik teknis memperbarui register secara eksplisit. Susun kontrak attempt, status, timeout, retry/fallback, idempotensi, dan webhook. Refund/void/sengketa terverifikasi tetap perlu persetujuan pemilik. |
| C-02 | Payment Tunai di API dan DB tertahan `TD-14`; sumber menyatakan endpoint cash-confirm 501 sampai kebijakan Tunai ditetapkan. | Pembayaran setelah layanan selesai disetujui. | Tetap perlukan detail teknis pencatatan/pengonfirmasi Tunai agar order `COMPLETED` terpisah dari `PAID`; pertanyaan tersebut tidak membatalkan urutan produk pascalayanan. Minta keputusan hanya atas hal yang benar-benar belum ditetapkan. |
| C-03 | `TD-21`, PRD/DB/API/Technical Plan menyebut rating/keluhan masih scope lama atau rating nonaktif/Fase 2. Migration batch 0005 memasukkan `ratings` meski disebut `INACTIVE_MVP`. | Rating dua arah opsional; tidak menjadi syarat penyelesaian. | Reconcile TD-21 dan API/schema opsional rating; perbaiki ketidakkonsistenan register migrasi secara manual setelah review. Jangan ubah status TD atau jalankan migrasi pada tahap ini. |
| C-04 | `TD-21` dan dokumen PRD/DB menandai pengajuan keluhan Customer/Driver belum disetujui atau Driver TBD; `FEATURE_TO_SCREEN_MATRIX_FINAL` masih menulis keluhan tunduk gate. | Bantuan dan pengaduan termasuk kebutuhan Final Requirement Lock. | Pisahkan akses Bantuan, intake pengaduan, dan tindak lanjut Admin. Perbarui acceptance, aktor, endpoint, permission, serta persistence; detail SLA/kanal/nomor darurat tetap TBD sesuai TD-22. Pastikan baseline screen yang ada tetap dipakai. |
| C-05 | API dan DB menyatakan chat internal, SOS, share trip, dan/atau fitur komunikasi tidak masuk MVP; Technical Plan CR-001 tidak mencatat bentuk yang disetujui. | Chat teks, berbagi lokasi, SOS dasar, bantuan, pengaduan disetujui. | Hapus konflik scope dari dokumen aktif; definisikan kontrak teks/lokasi dan SOS dasar di batas screen yang telah ada. Jangan memperluas ke voice/video, share trip publik, atau SOS lanjutan yang tak disetujui. TD-22 memerlukan klarifikasi kebijakan kanal bantuan/nomor darurat. |
| C-06 | Tidak ada kebutuhan alamat tersimpan/favorit dan schema/API yang jelas; PRD lama hanya membahas profil/alamat atau membatasi field. | Alamat tersimpan dan favorit disetujui. | Tambahkan requirement/traceability pada PRD dan kontrak profil/alamat; tentukan data minimum, kepemilikan, serta akses. Kandidat endpoint customer dan tabel/kolom perlu diidentifikasi; belum boleh dianggap ada pada `users`/`orders`. |
| C-07 | Bukti kiriman hanya `shipment_details` Proposed, sementara foto/nama penerima, storage dan API tidak ditetapkan; CR-001-TBD-03/04/06 juga belum lengkap. | Bukti pengiriman berupa foto dan nama penerima disetujui. | Tambahkan field/endpoint bukti dan alur upload/akses; aturan jenis barang, retensi foto, storage privat dan perlindungan akses tetap perlu keputusan teknis/pemilik sesuai TD-27/28 dan CR001-TBD-04/06. |
| C-08 | Promo ada pada CR-001, tetapi `DATABASE_SCOPE_DECISION` dan proposal DB menahan `promos`/redemption; register CR-001 menahan rules dan fase. | Promo berlaku pada empat layanan. | Scope berlaku; aturan eligibility, stacking, kuota, periode, perhitungan, redemption/reversal dan rollout belum ditetapkan. Tandai kontrak/table gated oleh CR001-TBD-07/08/10; jangan mengartikan persetujuan fitur sebagai persetujuan rule atau migrasi. |
| C-09 | Makanan/Kirim tercatat sebagai empat layanan resmi, tetapi dokumen DB scope dan Technical Plan membatasi MVP/operasi ke Ojek/Mobil dan menunda layanan baru. | Empat layanan resmi: Ojek, Mobil, Makanan, Kirim. | Katalog empat kode dan representasi screen adalah final. Fase operasional, merchant, quote/tarif, capability/matching, barang, state, dan metode pembayaran FOOD/DELIVERY tetap terbuka pada CR001-TBD. Hapus bahasa yang menyatakan dua layanan baru bukan scope produk; pertahankan gate operasional. |
| C-10 | Audit Log disebut persyaratan/dokumen, namun `audit_logs` tetap Proposed TD-16/19/27/29; source helper belum persisten menurut audit. | Audit Log disetujui sebagai kebutuhan. | Rekonsiliasi requirement, cakupan event, actor, append-only, akses dan retensi; keputusan tabel/field/storage masih TD-16/19/29 serta TD-27 bila log akses dokumen. Tidak menyatakan sistem audit telah aktif. |
| C-11 | Riwayat sebelum Phase 6F-A: hak ekspor belum final dan label kebijakan lama saling bertentangan. | Manager read-only terhadap mutasi operasional; CSV analitik/laporan dapat diunduh bersyarat menurut `MANAGER_CSV_EXPORT_POLICY.md`. | Mutasi/approval tetap dilarang; CSV memerlukan sumber/data sah, permission, dan gate terkait. TD-23/29 serta permission teknis tetap berlaku. |
| C-12 | API/DB/Technical Plan tidak mengenal timeout digital lima menit, retry/fallback Tunai dan attempt/webhook. `payment_attempts` ditulis Fase 2 dan CR001-TBD-08. | Timeout digital 5 menit, retry, fallback Tunai disetujui. | Ubah crosswalk TD-34 serta CR001-TBD-08 agar memisahkan produk flow yang sudah ditetapkan dari provider/protokol, jumlah retry, idempotensi, webhook, dan persistensi yang belum disetujui. Jangan menebak angka retry atau gateway. |
| C-13 | `DATABASE_DECISION_READINESS_TAHAP_2B` mencatat gate migrasi batch tidak memeriksa semua `requiredGates`, `ratings` tanpa TD-21, `pendingDecisions` tidak lengkap, dan flag tooling ambigu. | Tidak ada persetujuan migrasi atau perubahan database pada tahap ini. | Pertahankan semua gate. Sebelum implementasi, perbaiki kontrol batch-specific dan rekonsiliasi daftar tabel terhadap requirement baru; tidak ada migrasi atau pengaktifan DB dalam tahap dokumen ini. |

## 3. Matriks requirement → TD dan CR001-TBD

Pemetaan berikut mengidentifikasi keputusan yang tersentuh; status TD tidak disimpulkan ulang atau diubah.

| Requirement final | ID sumber / fitur | TD terdampak (status tercatat di register) | CR-001 terkait | Tindakan dokumen/kontrak |
|---|---|---|---|---|
| Empat layanan OJEK, MOBIL, FOOD, DELIVERY | MF-05…08; CR-001 FR-25…27 | TD-11, TD-12, TD-25, TD-36; TD-16 untuk schema | TBD-01…04, 06, 10, 11 | Tegaskan katalog final, pisahkan dari aktivasi operasi. Perbarui API/schema per layanan setelah keputusan operasi. |
| Tunai setelah layanan selesai; status layanan dan pembayaran berbeda | MF-09, MF-14; AC-I03 | TD-14 (TBD release gate), TD-16 | TBD-06, 08, 11 | Kontrak status dan aktor konfirmasi Tunai; jangan menyamakan COMPLETED dengan PAID. |
| QRIS dan E-Wallet eksternal pascalayanan | MF-10, MF-11, MF-14 | TD-34 (Confirmed nonaktif MVP / aktivasi Fase 2 TBD pada register), TD-14, TD-16, TD-17, TD-18 bila notifikasi status | TBD-08, 09, 10 | Reconcile konflik fase; API attempt/status/webhook dan persistence masih perlu rancangan. Tak ada wallet internal. |
| Timeout digital lima menit; retry dan fallback Tunai | Final Requirement Lock | TD-34, TD-14, TD-16, TD-17 | TBD-08, 09, 10 | Cantumkan timeout 5 menit; pemicu retry, batas retry, idempotensi dan protokol provider belum ditetapkan. |
| Promo berlaku pada empat layanan | MF-13; FR-28 | TD-11 (harga/quote), TD-16, TD-21 (register mencakup rating/Promo legacy), TD-29 (Admin permission) | TBD-02, 07, 08, 10 | Scope final; rule, redemption, reversal, permission serta phase gate masih CR-TBD. |
| Rating dua arah opsional | MF-12 | TD-21, TD-16 | — | Hilangkan label “nonaktif/Fase 2” sebagai keputusan produk; tetapkan rating tidak wajib. DB/API optional perlu reconciled. |
| Bukti Kirim: foto dan nama penerima | MF-08; screen Kirim yang sudah ada | TD-16, TD-27, TD-28, TD-29 | TBD-03, 04, 06, 10, 11 | Field/endpoint/upload/access/retention perlu ditetapkan; jangan gunakan URL publik. |
| Chat teks, berbagi lokasi, SOS dasar | Final Requirement Lock; MF-01/02 | TD-06 (real-time), TD-18 (notifikasi), TD-22 (bantuan/keselamatan), TD-16/17, TD-28/37 untuk lokasi | TBD-09/10 bila integrasi/fase terkait | Scope feature final; channel real-time, retensi, keselamatan, provider dan data model teknis belum lengkap. |
| Bantuan dan pengaduan | Matrix screen 13/17; PRD FR-20 | TD-21 (scope keluhan), TD-22 (kanal/SLA), TD-16, TD-29 | — | Pisahkan Bantuan dari pengajuan dan tindak lanjut keluhan; pemetaan acceptance perlu dibetulkan. |
| Alamat tersimpan dan favorit | Final Requirement Lock | TD-16, TD-08/26 bila identitas/kepemilikan terkait, TD-29 untuk akses Admin | — | Tambah requirement, API customer dan rancangan persistence dengan minimisasi data; bukan penambahan screen. |
| Audit Log | MF-03, Final Requirement Lock; AC-A09 | TD-16, TD-19, TD-27, TD-29 | TBD-01…11 hanya pada perubahan CR-001 yang diaudit | Requirement audit final; skema, retensi, akses, cakupan event teknis masih perlu finalisasi. |
| Manager read-only terhadap mutasi; CSV bersyarat | MF-04, MF-16 | TD-10, TD-23, TD-29, TD-16 | — | Tidak ada mutasi. Unduh hanya salinan data sah setelah permission dan gate terpenuhi; lihat kebijakan Phase 6F-A. |

## 4. Matriks requirement → API → database

| Requirement | Kontrak API saat ini / gap | Entitas atau model database saat ini / gap | Status rekonsiliasi |
|---|---|---|---|
| Katalog empat layanan | `GET /services` (`EP-SVC`/service catalog dalam spesifikasi); availability per fase belum final | `services` konseptual | Empat kode final. Status operasi FOOD/DELIVERY gated CR001-TBD-10. |
| Tunai pascalayanan | `EP-PAY-001` baca payment; `EP-PAY-002` cash-confirm berstatus 501/gated TD-14 menurut API | `payments`, `orders`; keduanya konseptual | Perlu menyelaraskan aktor dan event pelunasan. Pisahkan `COMPLETED` dan `PAID`. |
| QRIS/E-Wallet, timeout 5 menit, retry/fallback | Tidak ada kontrak attempt digital atau webhook; `EP-ORD-001` lama hanya menerima `CASH`; API menyebut gateway nonaktif MVP. | `payments` konseptual; `payment_attempts` TBD/Fase 2 | Konflik langsung dengan Final Lock. Desain kontrak dan schema belum disahkan, implementasi tetap dilarang. |
| Promo empat layanan | Kontrak Promo di bagian CR-001 adalah Proposed/gated; endpoint katalog/validasi/admin/redemption perlu dicocokkan dengan rule final | `promos`, `promo_redemptions` konseptual/Proposed | Scope final; kalkulasi dan ledger bergantung TBD-07/08/10 serta TD-16. |
| Rating opsional dua arah | Tidak ada kontrak rating MVP final pada API yang ditemukan | `ratings` hadir sebagai konseptual dan sekaligus `INACTIVE_MVP`; batch 0005 memasukkannya tanpa TD-21 | Kontradiksi wajib diselesaikan dalam dokumentasi dan kontrol batch sebelum DDL. |
| Bukti Kirim foto + penerima | Rancangan endpoint DEL/CR-001 Proposed; belum ada kontrak upload, metadata response, pembatasan akses atau error | `shipment_details` Proposed; belum ada keputusan storage bukti foto | Field bukti disetujui sebagai requirement; TD-27/28 dan CR TBD-04/06 membatasi desain teknis. |
| Chat teks dan berbagi lokasi | Tidak ditemukan modul/endpoint chat; location API yang ada untuk GPS tracking Driver tidak otomatis mencakup berbagi lokasi dalam chat | Belum ada entitas chat/message/share location | Kontrak terpisah perlu dirancang; channel real-time TD-06 dan retensi/privasi TD-28/37 relevan. |
| SOS dasar dan Bantuan | `EP-SUP-001` support config ada sebagai placeholder; tidak ditemukan kontrak SOS yang lengkap | `support_configs` Proposed; tidak ada model SOS yang disetujui | Perlu tetapkan event, penerima, status dan audit; nomor/kontak/SLA mengikuti TD-22. |
| Pengaduan | `EP-SUP-002` intake dan `EP-SUP-003/004` Admin disebut; akses/acceptance masih konflik TD-21 | `complaints` konseptual, bukan schema final | Update aktor/acceptance dan permission; Bantuan (`EP-SUP-001`) tidak setara pengaduan. |
| Alamat tersimpan/favorit | Tidak ditemukan kontrak saved-address/favorite yang jelas pada inventory API | Tidak ditemukan entitas/table tersendiri; `users`/`orders` tidak boleh diasumsikan menampungnya | Tambah mapping API/DB pada dokumen desain teknis berikutnya; belum ada keputusan schema. |
| Audit Log | Mutasi sensitif dirancang teraudit; belum semua event/reader API atau persistence aktif. Manager harus tidak dapat membaca data mentah kecuali agregat yang disetujui | `audit_logs` Proposed TD-16; helper audit bukan bukti persistence (readiness audit) | Requirement disetujui; persetujuan tabel, event, retention, permission dan storage tetap terbuka. |
| Manager tanpa mutasi | `EP-MGR-001/002` read-only namun gated TD-15/23; `EP-MGR-003` belum aktif menurut audit terdahulu. Route guard GET/HEAD ada menurut audit | Laporan dapat berasal dari query agregat; `manager_reports` opsional Proposed; `audit_logs` terpisah | CSV bersyarat mengikuti Phase 6F-A. Definisi KPI, periode dan agregasi tetap TD-23; permission ekspor tetap diverifikasi. |
| Fitur 72 screen | API bukan pemilik jumlah screen; matrix menetapkan 27/18/17/10 | Tidak berdampak langsung pada tabel; per screen tidak menyatakan persistence | Pertahankan baseline 72; tidak menambah atau menghapus screen. |

## 5. Keputusan produk yang sudah disetujui

Daftar ini menyalin Final Requirement Lock dan dokumen final. Tidak diminta persetujuan ulang:

- Empat layanan resmi: Ojek, Mobil, Makanan, dan Kirim.
- Pembayaran Tunai, QRIS, dan E-Wallet eksternal; pembayaran terjadi setelah layanan selesai.
- Timeout pembayaran digital lima menit, retry, dan fallback ke Tunai.
- Promo berlaku untuk keempat layanan.
- Rating Customer dan Driver bersifat opsional dan bukan prasyarat penyelesaian layanan.
- Bukti pengiriman berupa foto dan nama penerima.
- Chat teks, berbagi lokasi, SOS dasar, Bantuan, dan pengaduan.
- Alamat tersimpan dan favorit.
- Audit Log.
- Manager read-only terhadap operasi: tidak membuat, mengubah, menghapus, menyetujui, atau memutasi data/transaksi. Ekspor CSV bersyarat mengikuti kebijakan Phase 6F-A.
- Baseline Design Freeze Final berjumlah 72 screen; tidak ada perubahan screen atau desain Stitch dalam rekonsiliasi ini.
- Refund, void, dan sengketa pembayaran digital terverifikasi belum disetujui dan tidak termasuk daftar persetujuan final.

## 6. Keputusan teknis yang masih terbuka

Status TD di bawah tetap seperti tercatat. Daftar ini bukan perubahan status.

| Keputusan | TD / CR | Dampak |
|---|---|---|
| Skema tabel, field, key/FK, constraint, deletion policy, batch dan model persistence | TD-16 Proposed; TD-17 TBD | Semua kebutuhan baru harus dipetakan per tabel sebelum DDL; tooling migrasi dan DB test belum dipilih. |
| Kontrak payment digital: attempt, idempotency, callback/webhook, status provider, timeout/retry state machine, fallback ke Tunai | TD-34 (Confirmed nonaktif MVP / aktivasi Fase 2 TBD pada register), TD-14, TD-16/17; CR001-TBD-08/09/10 | Requirement timeout 5 menit/retry/fallback final; rincian integrasi/protokol, aturan jumlah retry, provider, ledger dan rollout belum disahkan. |
| API/table Promo dan transaksi redemption | TD-11/16/29; CR001-TBD-07/08/10 | Rule bisnis dan atomisitas redemption belum final. |
| Lifecycle order Makanan/Kirim, quote/tarif, merchant, matching, kendaraan dan jenis barang | TD-11/12/13/36/37; CR001-TBD-01…04/06/10/11 | Empat layanan final sebagai produk; workflow operasi dan data model belum lengkap. |
| Penempatan rating opsional, kontrak dua arah, data/retensi | TD-21/16 | Konflik manifest dan gate batch 0005 harus diperbaiki setelah diputuskan. |
| Foto bukti Kirim: private storage, akses, metadata, retensi dan penghapusan | TD-27/28/16/29; CR001-TBD-04/06 | Field kebutuhan final; storage dan siklus data belum dipilih. |
| Chat teks dan location sharing: transport, otorisasi, penyimpanan, retensi, freshness | TD-06/18/28/37 | Tidak ada kontrak/API/model yang ditemukan; parameter tidak boleh diasumsikan. |
| SOS dan kanal bantuan: penerima, routing, kontak, SLA, audit | TD-22/18 | SOS dasar final; tujuan/nomor dan operasi dukungan tetap perlu ketetapan. |
| Saved addresses/favorites: field, batas jumlah, urutan favorit, API dan retensi | TD-16; TD-08/26/29 jika berdampak identitas/akses | Fitur final; detail struktur dan akses belum ada di kontrak yang diperiksa. |
| Audit event, actor, append-only, retention, reader access dan sink | TD-16/19/27/29 | Kebutuhan final; mekanisme persistence belum ada. |
| Definisi KPI, periode, timezone, sumber data dan agregasi Manager | TD-23/29; TD-10 untuk enforcement read-only | Read-only final; metrik yang boleh dilihat belum final. |
| Rule operasional yang telah ada: tarif Ojek/Mobil, matching, state/cancel, komisi, akun/OTP/session, notifikasi, retensi, permission Admin, storage/deployment | TD-07…09, 11…15, 17…20, 22…29, 32…37 sesuai register | Tetap menjadi gate untuk area masing-masing. Kebutuhan final baru tidak otomatis menyetujui detail teknis lama yang belum diputuskan. |
| Refund, void, sengketa setelah digital terverifikasi | `NEEDS OWNER APPROVAL`; terkait TD-13/14/34 dan CR001-TBD-06/08 | Kebijakan pemilik harus diputus sebelum alur terkait diimplementasikan. Jangan memilih perilaku default. |

**Status autentikasi menurut Owner Decision Record Revision 9.** Policy konseptual TD-08/TD-09 telah disetujui Owner, termasuk identitas, kanal dan batas OTP, password, sesi/perangkat, pemulihan, serta penghapusan akun. Persetujuan tersebut tidak menyetujui detail teknis, keamanan produksi, provider, storage, atau konfigurasi. TD-08/TD-09 tetap implementation gates **BLOCKED**. TD-16/TD-17 tetap menghalangi schema/DDL/migration; TD-19, TD-28, TD-29, TD-10, TD-26, dan TD-18 tetap menjadi dependency sesuai kategori dan fungsinya. Tidak ada autentikasi atau OTP runtime yang diaktifkan.

## 7. Persetujuan pemilik yang benar-benar diperlukan

Tidak perlu mengulang persetujuan atas fitur pada §5. Minta pemilik hanya untuk pilihan kebijakan yang sumbernya memang belum final:

1. **Refund, void, dan sengketa setelah pembayaran digital terverifikasi** — eksplisit `NEEDS OWNER APPROVAL`; tentukan tanggung jawab, hasil finansial dan status terkait sebelum alur tersebut dibangun.
2. **Kesiapan/urutan rilis operasional Makanan, Kirim, dan Promo** — CR001-TBD-10. Status empat layanan dan cakupan Promo tidak diperdebatkan; keputusan yang dibutuhkan adalah kapan dan dengan prasyarat apa operasi dinyalakan.
3. **Rule Promo** — eligibility, stacking, kuota/limit, periode, reservasi, expiry, pembatalan/reversal, dan penerapan diskon per layanan (CR001-TBD-07/08). Jangan minta pemilik mengesahkan fitur Promo kembali.
4. **Aturan operasi merchant/Makanan dan Kirim** — model merchant/menu dan order (TBD-01/11), quote/tarif/komisi (TBD-02/05), capability/matching Driver (TBD-03), batas/jenis barang (TBD-04), dan state/cancel per layanan (TBD-06/11). Bukti foto/nama penerima tetap requirement final; minta keputusan hanya pada retensi/akses dan detail operasional yang belum ada.
5. **Kanal dan operasi SOS/Bantuan** — kontak/nomor, penerima alert, SLA dan pemilik tindak lanjut menurut TD-22. Chat teks/location/SOS dasar sebagai scope tidak perlu persetujuan ulang.
6. **Kebijakan data baru** bila teknis memerlukan pilihan produk: masa simpan lokasi, chat, bukti foto dan audit; hak akses Admin ke data tersebut; serta isi/kendali alamat tersimpan. Hindari meminta keputusan yang sudah ditetapkan tentang keberadaan fitur.

Pemilik teknis perlu mengajukan rekomendasi dan dampak sebelum meminta keputusan untuk aspek arsitektur berikut; ini bukan persetujuan fitur produk: TD-16 (schema/tabel), TD-17 (MySQL/runtime/query/migration/test tooling), TD-26 (role dan provisioning), TD-27 (private storage), TD-28/19 (retensi/backup), TD-29 (permission), dan TD-06/18 (real-time/notifikasi). Pilihan teknis tidak boleh diubah otomatis oleh dokumen rekonsiliasi ini.

## 8. Urutan pekerjaan berikutnya

1. Jadikan dokumen ini crosswalk; pertahankan status seluruh TD dan CR001-TBD sampai pemilik teknis memperbarui register secara eksplisit.
2. Rekonsiliasi PRD dan Master Feature List dengan requirement final: perbaiki keluhan, alamat/favorit, chat/location/SOS, bukti pengiriman, Audit Log dan payment. Pertahankan ID lama dan screen 72; tambahkan requirement traceability tanpa menambah screen.
3. Reconcile `TECHNICAL_PLAN.md` §22, TD-21/34, CR001-TBD-08/10 dan semua kalimat lama yang menyatakan Fase 2/nonaktif. Catat fakta produk final terpisah dari status TD yang belum diputuskan; jangan ubah status lewat mekanisme otomatis.
4. Perbarui API specification per kelompok requirement: payment digital pascalayanan dan Tunai, Promo, rating opsional, complaint intake, bukti Kirim, chat/location/SOS, address/favorites, Audit Log, serta Manager read-only terhadap operasi dengan ekspor CSV bersyarat. Bedakan kontrak Proposed dari route aktif.
5. Siapkan keputusan teknis dan proposal skema per tabel untuk review: `payments`/payment attempts, promo/redemption, ratings, shipment proof/private storage, messages/location sharing, complaints/support/SOS, saved addresses/favorites, audit logs. Sinkronkan `schemaManifest` dan migration batch hanya pada tahap perubahan teknis yang diotorisasi; rating harus tunduk pada gate yang benar.
6. Pemilik menyelesaikan persetujuan pada §7, terutama refund/void/sengketa. Catat keputusan, tanggal, lingkup dan TD/CR yang terdampak pada register; jangan menutup TBD lain yang tidak tercakup keputusan.
7. Setelah dokumen dan keputusan review selaras, buat rencana perubahan implementasi terpisah. Implementasi, DB_ENABLED, migration, dan perubahan Stitch tetap di luar tahap rekonsiliasi ini.

## 9. Batas hasil

Dokumen ini tidak mengubah source code, database, schema/migration, `DB_ENABLED`, status TD, desain Stitch, atau jumlah screen. Fitur Fase 2 tidak diaktifkan. Endpoint dan tabel yang disebut berstatus sesuai sumber dan tidak dinyatakan aktif hanya karena dicantumkan di matriks.
