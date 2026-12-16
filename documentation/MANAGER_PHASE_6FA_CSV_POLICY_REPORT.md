# Manager Phase 6F-A — CSV Export Policy & Documentation Reconciliation

**Tanggal:** 13 Desember 2026  
**Cakupan:** rekonsiliasi kebijakan dokumentasi saja  
**Status source aplikasi:** tidak diubah; ekspor CSV belum diimplementasikan

## 1. Audit awal

Audit menemukan konflik kebijakan yang jelas: Final Requirement Lock dan turunan dokumennya sebelumnya menafsirkan read-only sebagai larangan ekspor keseluruhan. Technical Plan/API memiliki desain ekspor berstatus default-deny/TBD, sedangkan beberapa laporan Phase 6 sebelumnya merekam ekspor tidak tersedia. Arahan terbaru menyatakan Manager boleh mengunduh salinan data analitik/laporan dalam CSV jika data tersedia dan permission mengizinkan.

Pemeriksaan menegaskan bahwa keputusan baru mengubah kebijakan produk ekspor, bukan status permission teknis, ketersediaan data, rumus bisnis, endpoint, atau implementasi. Read-only terhadap mutasi operasional tetap berlaku.

## 2. Dokumen yang diperiksa

Dokumen acuan utama yang ditemukan dan diperiksa:

- `FEATURE_TO_SCREEN_MATRIX_FINAL.md`
- `DESIGN_MANAGER.md`
- `DESIGN_FREEZE_FINAL.md` dan Final Requirement Lock di PRD
- `TECHNICAL_PLAN.md` dan register TD di dalamnya
- `PRD_SistemTransportasiOnline.md`
- `API_SPECIFICATION.md`
- `DATABASE.md`, `DATABASE_SCOPE_DECISION.md`, `DATABASE_DECISION_PROPOSAL.md`
- `MASTER_FEATURE_LIST_FINAL.md`
- `REQUIREMENT_TECHNICAL_RECONCILIATION.md`
- `IMPLEMENTATION_BLUEPRINT.md`, `IMPLEMENTATION_PLAN.md`, `DOCUMENTATION_SYNC_REPORT.md`
- `TECHNICAL_DECISION_REVIEW_TAHAP_2C.md`
- Laporan Manager Phase 6A sampai 6E-C.
- Laporan Admin Phase 5A dan 5B yang memuat kebijakan Manager read-only/no-export.

Tidak ditemukan register keputusan Manager terpisah yang lebih otoritatif daripada register TD dalam `TECHNICAL_PLAN.md` dan Final Requirement Lock pada `DESIGN_FREEZE_FINAL.md`/PRD. Dokumen di `documentation/backups/` merupakan salinan arsip; tidak diubah dan bukan sumber kebijakan aktif.

## 3. Dokumen yang dibuat/diperbarui

Dokumen kebijakan baru:

- `MANAGER_CSV_EXPORT_POLICY.md`

Dokumen sumber/pedoman aktif yang direkonsiliasi:

- `FEATURE_TO_SCREEN_MATRIX_FINAL.md`
- `MASTER_FEATURE_LIST_FINAL.md`
- `DESIGN_FREEZE_FINAL.md`
- `DESIGN_MANAGER.md`
- `PRD_SistemTransportasiOnline.md`
- `TECHNICAL_PLAN.md`
- `API_SPECIFICATION.md`
- `DATABASE.md`
- `DATABASE_SCOPE_DECISION.md`
- `DATABASE_DECISION_PROPOSAL.md`
- `REQUIREMENT_TECHNICAL_RECONCILIATION.md`
- `IMPLEMENTATION_BLUEPRINT.md`
- `IMPLEMENTATION_PLAN.md`
- `DOCUMENTATION_SYNC_REPORT.md`
- `TECHNICAL_DECISION_REVIEW_TAHAP_2C.md` diberi catatan bahwa hasil ekspor/no-export adalah snapshot historis.

Laporan fase historis tidak dihapus atau ditulis ulang substansinya. Catatan supersession ditambahkan pada:

- `MANAGER_PHASE_6A_AUDIT_BLUEPRINT_REPORT.md`
- `MANAGER_PHASE_6A1_FOUNDATION_RECONCILIATION_REPORT.md`
- `MANAGER_PHASE_6B_UI_FOUNDATION_REPORT.md`
- `MANAGER_PHASE_6B_QA_REPORT.md`
- `MANAGER_PHASE_6C_DASHBOARD_REPORT.md`
- `MANAGER_PHASE_6D1_OPERATIONAL_ANALYTICS_REPORT.md`
- `MANAGER_PHASE_6D2_DRIVER_ANALYTICS_REPORT.md`
- `MANAGER_PHASE_6D3_CUSTOMER_ANALYTICS_REPORT.md`
- `MANAGER_PHASE_6EA_REPORTS_BLUEPRINT_REPORT.md`
- `MANAGER_PHASE_6EB_REVENUE_REPORT.md`
- `MANAGER_PHASE_6EC_COMPANY_REPORT.md`
- `ADMIN_PHASE_5A_REPOSITORY_AUDIT_BLUEPRINT.md`
- `ADMIN_PHASE_5B_FOUNDATION_RECONCILIATION_REPORT.md`
- Laporan ini.

## 4. Keputusan lama dan penggantinya

Final Requirement Lock tanggal 9 Desember 2026 sebelumnya menyebut Manager read-only “tanpa ekspor” dan tidak memberikan hak ekspor. Pernyataan tersebut dipertahankan di catatan historis, tetapi **superseded pada 13 Desember 2026 oleh kebijakan Phase 6F-A**.

Keputusan aktif: Manager boleh mengunduh salinan CSV dari MGR-003, MGR-004, MGR-005, MGR-006, MGR-007, dan MGR-010 hanya bila sumber/data valid tersedia, permission mengizinkan, dan semua gate terkait terpenuhi. Manager tetap read-only terhadap mutasi data/transaksi operasional. Persetujuan kebijakan ini tidak mengaktifkan API atau tombol.

## 5. Cakupan dan ketentuan kebijakan baru

Policy mencantumkan masing-masing enam screen, termasuk syarat finansial tambahan MGR-006. MGR-010 tetap `path: null` dan tidak boleh dibuatkan route sebelum penetapan resmi.

Aturan dokumentasi meliputi: gunakan hanya data sungguhan dari sumber yang disetujui; tanpa angka/data bisnis fiktif atau pengisian nol; ekspor tidak mengubah data operasional; header harus konsisten dengan tampilan; minimisasi data pribadi; authorization dan gate tidak boleh dilewati; serta jangan klaim integrasi sebelum implementasi diuji. Serializer CSV harus menangani delimiter, quotes, newline, karakter khusus, dan formula injection dengan aman.

Jika sumber atau data belum ada, tombol ekspor tidak tersedia atau dinonaktifkan dengan penjelasan yang jelas. Data kosong bukan angka nol.

## 6. Gate yang tetap terkunci

Tidak ada status TD yang diubah.

- **TD-10:** read-only default Confirmed; rincian permission tetap sesuai register. Tidak memberi hak mutasi.
- **TD-11:** formula tarif tetap TBD.
- **TD-14:** mekanisme bukti/konfirmasi Tunai tetap TBD; `COMPLETED` bukan bukti `PAID`.
- **TD-15:** formula komisi/pendapatan bersih dan aturannya tetap TBD.
- **TD-23:** KPI, sumber, periode, timezone, dan agregasi tetap TBD.
- **TD-29:** permission granular tetap TBD; MFA tetap sesuai status register.
- **TD-09/TD-26:** autentikasi/session/provisioning tetap TBD/Proposed sebagaimana register.
- Gate sumber data, skema, privasi, dan retensi tetap mengikuti TD terkait.

MGR-006 tidak boleh mengekspor nilai finansial sampai TD-11, TD-14, TD-15, TD-23 dan definisi/source yang relevan selesai. Persetujuan CSV tidak membuka gate finansial, privasi, permission, atau autentikasi.

## 7. Hasil pemeriksaan konsistensi

- Final Requirement Lock pada `DESIGN_FREEZE_FINAL.md` dan addendum final PRD telah diperbarui agar tidak lagi melarang ekspor CSV Manager secara keseluruhan.
- Pernyataan lama yang tetap tampak pada dokumen historis ditandai eksplisit sebagai superseded; konteks saat laporan ditulis tetap dipertahankan.
- Matrix dan Master Feature List membedakan larangan mutasi dari unduhan salinan yang bersyarat.
- API menyebut EP-MGR-003 sebagai rancangan belum aktif dan default-deny sampai autentikasi, permission, sumber/data, serta gate berlaku. Status 403/runtime terdahulu tidak dinyatakan sebagai integrasi aktif.
- Database, Technical Plan, dan rencana implementasi tidak menyatakan export tersedia; mereka merujuk ke kebijakan bersyarat dan tetap memerlukan permission/gate.
- MGR-003/004/005/006/007/010 tercakup. MGR-010 tetap tanpa route (`path: null`).
- Pencarian ulang terhadap dokumen aktif hanya menemukan pernyataan no-export di catatan audit/laporan terdahulu yang diberi banner tanggal/supersession. Salinan dalam `documentation/backups/` sengaja dipertahankan sebagai arsip.
- Tidak ada source code aplikasi, route, fixture, komponen UI, status gate, backend, atau integrasi yang diubah.

## 8. Temuan dan risiko tersisa

- Permission granular ekspor per screen/dataset/field dan enforcement backend belum ditetapkan/diimplementasikan.
- TD-09/TD-26 menyisakan prasyarat autentikasi/session dan provisioning.
- TD-23 dan gate finansial membuat sebagian besar data belum dapat disajikan/diunduh.
- Schema/kontrak API ekspor masih rancangan. Contoh endpoint bukan bukti tersedia.
- Kebijakan teknis encoding, delimiter, nama file, audit trail, batas ukuran, serta retensi file perlu ditetapkan sebelum implementasi.
- Arsip di `documentation/backups/` masih berisi redaksi keputusan lama secara sengaja dan tidak termasuk kebijakan aktif.

Lint/build tidak dijalankan karena tidak ada perubahan source aplikasi dan tidak diwajibkan pada tahap dokumentasi ini.

## 9. Status Phase 6F-A

**Phase 6F-A selesai sebagai rekonsiliasi kebijakan dokumentasi.** Manager tetap read-only terhadap mutasi operasional; ekspor CSV diperbolehkan secara bersyarat apabila data tersedia, permission mengizinkan, dan gate terpenuhi. Tidak ada ekspor yang diimplementasikan atau dinyatakan aktif. Phase 6F-B belum dimulai dan menunggu review laporan ini.
