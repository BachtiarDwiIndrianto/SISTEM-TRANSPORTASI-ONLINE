# Documentation Sync Report — Tahap 2B

**Tanggal:** 9 Desember 2026  
**Status:** **COMPLETED** (sinkronisasi dokumentasi; implementasi tetap di luar tahap ini)  
**Acuan keputusan produk:** Final Requirement Lock dan Design Freeze Final, 72 screen.  
**Batas:** dokumentasi saja. Status TD tidak diubah.

## 1. Hasil pemeriksaan repository dan dokumen kanonis

Pemeriksaan file lokal menemukan satu PRD kanonis: `documentation/PRD_SistemTransportasiOnline.md`. Tidak ada `PRD.md` pada repository aktif; penyebutan `PRD.md`/namespace `PRD1:` di dokumen lama adalah referensi historis/sekunder. Technical Decision Register yang ditemukan berada pada `documentation/TECHNICAL_PLAN.md` §22 (TD-01…37); register mandiri yang lebih baru tidak ditemukan. Baseline screen kanonis adalah `DESIGN_FREEZE_FINAL.md` dan `FEATURE_TO_SCREEN_MATRIX_FINAL.md`; Master Feature List final melengkapi keputusan produk.

Repository memiliki banyak tracked modification dan file untracked di source, konfigurasi, artifacts serta dokumentasi sebelum sinkronisasi. Perubahan itu dipertahankan. Pekerjaan ini menambah addenda ke dokumen aktif dan membuat laporan ini; tidak menimpa/menghapus file lain.

## 2. Perubahan per dokumen

| Dokumen | Perubahan |
|---|---|
| `PRD_SistemTransportasiOnline.md` | Addendum Final Requirement Lock; menegaskan scope produk, FR-32…41, batas teknis, status refund/void/sengketa, dan menandai keputusan historis yang tidak boleh membatasi requirement final. FR-01…31 dipertahankan. |
| `MASTER_FEATURE_LIST_FINAL.md` | Addendum MF-17…25 untuk payment digital, rating opsional, shipment proof, chat/location, SOS/Bantuan, complaint, saved address/favorites, Audit Log dan Manager read-only. MF-01…16 tetap. |
| `FEATURE_TO_SCREEN_MATRIX_FINAL.md` | Addendum traceability ke screen yang sudah ada dengan alias berbasis nomor baris matriks. Hitungan tetap 27+18+17+10=72; tidak mengubah Stitch. |
| `TECHNICAL_PLAN.md` | Addendum normatif untuk Final Lock; membedakan produk dari implementasi, menjelaskan TD-21/34 tanpa mengubah status, dan menyelaraskan TBD-07/08/10. |
| `API_SPECIFICATION.md` | Addendum status API ACTIVE/PROPOSED/GATED/BLOCKED, kontrak rancangan untuk semua requirement wajib, endpoint/status terhadap backend lokal, Manager deny export, dan payment attempt timeout/retry/fallback/webhook. Tidak menyatakan proposal aktif. |
| `DATABASE.md` | Addendum pemetaan konseptual dengan tujuan, relasi, field-category, ownership, akses, retensi, status produk/schema untuk semua kandidat entitas. Tidak mengubah ERD inti/DDL/manifest/migrasi. |
| `DATABASE_SCOPE_DECISION.md` | Addendum supersession scope Final Lock; proposal/status tabel tetap terbuka. |
| `DATABASE_DECISION_READINESS_TAHAP_2B.md` | Addendum menyatakan konflik scope lama superseded; semua gate dan temuan batch tetap. |
| `DATABASE_DECISION_PROPOSAL.md` | Addendum mengontekstualisasi rekomendasi sebelum lock; tidak mengubah rekomendasi menjadi persetujuan. |
| `DOCUMENTATION_SYNC_REPORT.md` | Laporan ini, termasuk traceability, konflik, keputusan terbuka, daftar approval dan superseded docs. |

## 3. Konflik yang terselesaikan dalam dokumentasi

“Diselesaikan” di bawah berarti dokumen kini punya otoritas/interpretasi konsisten. Status TD, schema dan endpoint gated tidak berubah.

1. Empat layanan dan Promo tetap scope final; gate fase/operasi hanya menunda aktivasi operasional.
2. QRIS dan E-Wallet eksternal serta timeout digital lima menit, retry dan fallback Tunai adalah requirement final. TD-34 tercatat tetap seperti sebelumnya sebagai konflik yang menunggu revisi TD eksplisit, bukan alasan menunda scope produk.
3. Rating dua arah opsional; tidak mandatory dan tidak boleh menghalangi completion. TD-21 masih mengikat detail teknis/schema/acceptance.
4. Pengaduan Customer dan Driver termasuk scope; Bantuan, intake pengaduan dan tindak lanjut Admin dipisahkan. TD-21/22/29 masih mengikat detail teknis.
5. Bukti Kirim foto dan nama penerima telah dipetakan; storage/retensi/akses tetap TBD.
6. Chat teks, location sharing, SOS dasar, Bantuan, alamat tersimpan/favorit dan Audit Log tercatat sebagai requirement; API/model data tetap proposal/gated.
7. **Status saat laporan ini ditulis (7 Desember 2026; superseded Phase 6F-A):** Manager dicatat read-only tanpa ekspor dan API addendum menyebut export BLOCKED. Kebijakan aktif sekarang memperbolehkan CSV secara bersyarat menurut `MANAGER_CSV_EXPORT_POLICY.md`; catatan lama dipertahankan sebagai riwayat.
8. Materi lama yang menandai item final di atas sebagai keputusan scope belum disetujui diberi status historis/superseded pada addenda kanonis. Tidak ada mockup yang dinyatakan sebagai integrasi.

## 4. Traceability requirement → feature → screen → TD/CR → API → database

Screen key adalah alias nomor baris dalam `FEATURE_TO_SCREEN_MATRIX_FINAL.md`, bukan ID Stitch atau screen baru. Endpoint dengan status PROPOSED/GATED/BLOCKED bukan endpoint aktif. Status data menunjukkan kandidat konseptual, bukan schema final.

| Requirement | Feature ID | Screen key yang sudah ada | TD / CR | API dan status | Candidate database entity |
|---|---|---|---|---|---|
| Empat layanan Ojek/Mobil/Makanan/Kirim | MF-05…08 | CUS-01…04,17…23; DRV-01,09…12; ADM-01,007…008,015…016; MGR-01,003,010 | TD-11/12/25/36; CR001-TBD-01…04/06/10/11 | `GET /services` GATED menurut availability; food/delivery catalog/order routes GATED (routes CR-001 ada, handlers blocked) | `services` konseptual; `merchants`, `menu_items`, `food_orders`, `food_order_items`, `shipment_details` PROPOSED |
| Tunai pascalayanan dan pemisahan COMPLETED/PAID | MF-09, MF-14 | CUS-07/08/12/27; DRV-12/15; ADM-01/10; MGR-01/06 | TD-14/16; CR001-TBD-08/11 terkait layanan baru | `GET /orders/{id}/payment` GATED; `POST …/cash-confirm` GATED (501 route) | `orders`, `payments` konseptual/PROPOSED |
| QRIS/E-Wallet eksternal, timeout 5 menit, retry/fallback Tunai | MF-10/11/14/17 | CUS-07/12/25…27; DRV-12/15; ADM-01/10; MGR-01/06 | TD-14/16/17/34; CR001-TBD-08/09/10 | EP-PAY-003/004/006/007 PROPOSED; EP-PAY-005 webhook BLOCKED; no digital attempt route implemented | `payments` PROPOSED; `payment_attempts` TBD/GATED |
| Promo berlaku pada 4 layanan / redemption | MF-13 | CUS-01/04/18/19/22/24; ADM-01/017; MGR-01/010 | TD-11/16/21/29; CR001-TBD-07/08/10 | EP-PRO-001/002 GATED; redemption PROPOSED; Admin/Manager promo routes GATED | `promos` konseptual; `promo_redemptions` PROPOSED/GATED |
| Rating dua arah opsional | MF-12/18 | CUS-07; DRV-12 | TD-16/21 | EP-RATE-001/002 PROPOSED | `ratings` PROPOSED/GATED, bukan aktif batch MVP |
| Foto dan nama penerima untuk bukti Kirim | MF-08/19 | CUS-21…23; DRV-09…12; ADM-01/007/008; MGR-01/010 agregat | TD-16/27/28/29/36; CR001-TBD-04/06/11 | shipment detail GATED; proof upload/read PROPOSED sesudah storage/access rules | `shipment_details` PROPOSED; private object reference PROPOSED/GATED |
| Chat teks | MF-20 | CUS-06/16; DRV-10/11 | TD-06/16/18/28 | EP-CHAT-001/002 BLOCKED | `order_messages` candidate PROPOSED/GATED |
| Berbagi lokasi | MF-20 | CUS-06/16; DRV-10/11 | TD-06/28/37 | EP-CHAT-003 BLOCKED | `message_location_shares` candidate PROPOSED/GATED; jangan samakan dengan `driver_locations` |
| SOS dasar dan Bantuan | MF-21 | CUS-13; DRV-17 | TD-18/22/29/37 | `GET /support/config` ACTIVE hanya untuk response placeholder-null; operational help GATED; SOS EP-SOS-001 PROPOSED | `support_configs` PROPOSED; `sos_events` candidate GATED |
| Pengaduan Customer/Driver dan tindak lanjut Admin | MF-22 | CUS-13; DRV-17; ADM-01/012 | TD-16/21/22/29 | EP-SUP-002/003/004 GATED (routes ada; handler blocked) | `complaints` konseptual, schema PROPOSED/GATED |
| Alamat tersimpan dan favorit | MF-23 | CUS-03/09 | TD-08/16/26/29 | EP-ADDR-001/002 PROPOSED | `saved_addresses` / favorite relation candidate PROPOSED/TBD |
| Audit Log | MF-03/24 | ADM-01,004…012,014…017; Manager tanpa akses log mentah | TD-16/19/27/29 | EP-AUD-001 GATED; audit write internal, bukan endpoint publik | `audit_logs` PROPOSED/GATED |
| Manager read-only terhadap mutasi; CSV bersyarat | MF-04/16/25 | MGR-01…010 | TD-10/23/29 (permission/data tetap perlu dipenuhi) | EP-MGR-001/002 read agregat gated; EP-MGR-003 belum aktif dan tunduk pada kebijakan CSV Phase 6F-A | `orders/payments/services` calon sumber agregat; `manager_reports` optional PROPOSED; tidak ada mutasi bisnis |

## 5. Keputusan teknis yang masih terbuka

- Payment gateway/provider, webhook protocol/signature, settlement, max retries dan detail idempotensi; callback sukses terlambat; kaitan fallback Tunai dengan attempt lama (TD-14/16/17/34, CR001-TBD-08/09).
- Refund, void dan sengketa setelah digital terverifikasi: **NEEDS OWNER APPROVAL**, terkait TD-13/14/34 dan CR001-TBD-06/08.
- Rule Promo (eligibility, stacking, kuota/limit, periode, expiry/reservation/reversal) dan rollout (TBD-07/10).
- Fase aktivasi tiap layanan/Promo (TBD-10), model merchant, harga, komisi, matching, batas barang, lifecycle dan cancellation Makanan/Kirim (TBD-01…06/11; TD-11/12/13/15/36/37).
- Database detail schema/migration/tooling (TD-16/17), private storage/retention bukti foto (TD-27/28), access control/permission (TD-29), backup/DR (TD-19), deployment (TD-24).
- Chat/location privacy, transport and retention (TD-06/18/28/37); SOS/help routing, contact and SLA (TD-22); audit event coverage/retention (TD-16/19/29); saved address fields/limits/retention.
- KPI, timezone, aggregate sources and allowed manager metrics (TD-23). Manager write/export remains prohibited independent of the KPI decision.

## 6. Persetujuan pemilik yang masih diperlukan

Tidak perlu persetujuan ulang untuk requirement final di §4. Keputusan pemilik yang masih diperlukan:

1. Refund, void dan sengketa setelah payment digital terverifikasi — keputusan eksplisit sebelum alur terkait dibuat.
2. Kapan tiap layanan dan Promo boleh diaktifkan dan kriteria operasional (CR001-TBD-10).
3. Rule Promo (CR001-TBD-07) dan relasinya dengan payment/refund (TBD-08).
4. Operasi merchant/Makanan/Kirim: lifecycle, quote/tarif, capability/matching, batas barang, state/cancellation/komisi (CR001-TBD-01…06/11).
5. Kontak/kanal, penerima, SLA dan penanggung jawab SOS/Bantuan (TD-22); retensi media lokasi/percakapan/bukti sesuai review privasi.
6. Pemilik teknis perlu membawa rekomendasi untuk keputusan schema per tabel, tool MySQL/migrasi/test, role/provisioning, private storage, retention/backup, permission dan deployment. Persetujuan fitur bukan persetujuan teknis.

Status TD yang tercatat tidak berubah pada sync ini. Pembaruan register memerlukan keputusan eksplisit/berwenang di langkah berikutnya.

## 7. Dokumen superseded, duplikat, dan historis

| Dokumen/catatan | Perlakuan |
|---|---|
| `documentation/PRD.md` / PRD v1.0 (`PRD1:`) | File tidak ditemukan. Jangan diperlakukan sebagai PRD aktif; rujukan namespace lama hanya historis jika dokumen sumber tersedia. |
| `documentation/PRD_SistemTransportasiOnline.md` bagian sebelum Addendum Final Requirement Lock | Isi historis termasuk FR-17 non-tunai Fase 2, FR-19 rating Fase 2, keluhan NEEDS VALIDATION, manager export jika disetujui; superseded hanya sejauh konflik dengan lock. FR-01…31 dan catatan nonkonflik tetap traceable. |
| `TECHNICAL_PLAN.md` §22.1 TD-21/TD-34 dan §13.2/§14/§17 | Status register dipertahankan. Keterangan produk “rating lama/nonaktif” dan “non-tunai MVP nonaktif” adalah konflik historis; addendum §Final Requirement Lock menjadi interpretasi terbaru. |
| `API_SPECIFICATION.md` v0.2 bagian lama | Draft kontrak lama; status route/implementasi mengikuti route code dan readiness audit. Tambahan status Tahap 2B menjadi crosswalk terbaru; tidak mengaktifkan endpoint. |
| `DATABASE_SCOPE_DECISION.md`, `DATABASE_DECISION_READINESS_TAHAP_2B.md`, `DATABASE_DECISION_PROPOSAL.md` bagian sebelum addendum | Snapshot/proposal sebelum lock. Usulan lama tetap proposal; scope yang menolak requirement final superseded. Tidak ada tabel/batch/schema yang disahkan. |
| `CHANGE_REQUEST_CR-001_FINAL_REPORT.md` (6 Desember) dan `CHANGE_REQUEST_CR-001_RECONCILIATION_REPORT.md` | Laporan sejarah CR-001; bukan sumber keputusan Final Lock 9 Desember untuk payment, rating, complaint, chat/SOS, address/favorites dan audit. Tidak dihapus/ditimpa. |
| `documentation/backups/**` | Arsip historis; tidak diedit. |

## 8. Validasi dokumentasi dan batas pekerjaan

- Baseline jumlah screen dicek dari matriks: Customer 27 + Driver 18 + Admin 17 + Manager 10 = **72**; alias mapping merujuk baris yang sudah ada.
- ID awal MF-01…16 dan FR-01…31 tidak diganti; addendum menambah MF-17…25 dan FR-32…41.
- Requirement final berada di bagian keputusan produk, bukan berstatus menunggu persetujuan. Yang terbuka hanya detail kebijakan/teknis yang belum diputuskan dan kebijakan refund/void/sengketa yang eksplisit perlu approval.
- Manager tidak memiliki hak mutasi atau ekspor dalam addendum API/matrix; EP-MGR-003 BLOCKED.
- Refund/void/sengketa tetap `NEEDS OWNER APPROVAL`.
- API status dicatat terpisah dari status spesifikasi: endpoint yang route-nya ada tapi handler 501/403 tetap GATED/BLOCKED; support config ACTIVE hanya memberi response placeholder.
- Database candidate tidak dinyatakan schema final. Tidak ada source, konfigurasi, schema/manifest/migration, Stitch, DB lokal atau `DB_ENABLED` yang diubah.
- Pemeriksaan ini bersifat dokumentasi statis; tidak menjalankan build, test, migration, API atau database.

## 9. Pekerjaan berikutnya

Tahap dokumentasi sinkronisasi selesai. Sebelum implementasi, pemilik/teknis perlu menyelesaikan approval pada §6, memperbarui register TD secara eksplisit, lalu mengajukan review API/schema dan kontrol migration gates. Tahap 2B tidak memulai pekerjaan backend atau database.
