# Kebijakan Ekspor CSV Manager

**Status:** Keputusan produk Phase 6F-A  
**Tanggal keputusan:** 13 Desember 2026  
**Mode implementasi saat ini:** DEMO; ekspor belum diimplementasikan  
**Cakupan:** MGR-003, MGR-004, MGR-005, MGR-006, MGR-007, dan MGR-010

## 1. Latar belakang

Arahan dosen menyatakan data pada halaman analitik dan laporan Manager dapat diunduh sebagai CSV. Arahan ini menggantikan larangan ekspor Manager yang dicatat oleh Final Requirement Lock dan dokumen terdahulu. Keputusan ini hanya mengubah kebijakan kemampuan ekspor; tidak mengaktifkan endpoint, autentikasi, permission granular, sumber data, metrik, atau implementasi.

## 2. Keputusan resmi

Manager boleh mengunduh salinan data analitik atau laporan dalam format CSV **apabila** data tersebut benar-benar tersedia dari sumber yang disetujui, definisi/data gate yang terkait telah terpenuhi, dan Manager memiliki permission ekspor yang sesuai. Ekspor adalah operasi baca untuk menghasilkan salinan; bukan mutasi data operasional.

Keputusan kebijakan ini tidak berarti tombol, API, backend, atau izin ekspor sudah tersedia. Selama prasyarat belum terpenuhi, kontrol ekspor tidak tersedia atau dinonaktifkan dengan alasan yang jelas. Kebijakan akses default-deny tetap berlaku.

## 3. Cakupan screen

| Screen | Nama | Kebijakan ekspor |
|---|---|---|
| MGR-003 | Analisis Operasional & Perjalanan | CSV dapat disediakan bila data tersedia, definisi analisis yang relevan disetujui, dan permission mengizinkan. |
| MGR-004 | Analisis Driver | CSV dapat disediakan bila data agregat yang diizinkan tersedia dan permission mengizinkan; minimalkan identifikasi individu. |
| MGR-005 | Analisis Pelanggan | CSV dapat disediakan bila data agregat yang diizinkan tersedia dan permission mengizinkan; lindungi privasi pelanggan. |
| MGR-006 | Laporan Pendapatan | CSV hanya setelah sumber/definisi tersedia, permission mengizinkan, dan seluruh gate finansial terkait terpenuhi. TD-11, TD-14, TD-15, serta TD-23 berlaku sesuai data yang hendak diekspor. |
| MGR-007 | Laporan Perusahaan & Ekspor | CSV dapat disediakan bila jenis data laporan, sumber, definisi, dan permission disetujui serta datanya tersedia. |
| MGR-010 | Performa Merchant & Operasional Makanan | CSV hanya bila screen resmi tersedia, route resmi ditetapkan, data tersedia, dan permission mengizinkan. Route tetap `path: null` sampai penetapan resmi. |

Daftar ini memberi kebijakan ekspor bersyarat, bukan definisi KPI, kategori laporan, skema kolom, ataupun hak baca untuk setiap field.

## 4. Read-only dan integritas data

- Manager tetap tidak boleh membuat, mengubah, menghapus, menyetujui, mengonfirmasi, merekonsiliasi, atau memutasi data/transaksi operasional.
- Ekspor hanya menghasilkan salinan dari data yang telah diizinkan untuk ditampilkan/diunduh. Ekspor tidak menambah atau mengubah record bisnis.
- CSV hanya menggunakan data nyata dari sumber yang disetujui. Jangan membuat angka contoh, data fiktif, transaksi palsu, atau nilai nol untuk mengisi file.
- Data kosong atau tidak tersedia tidak boleh diperlakukan sebagai angka nol. Bila tidak ada data yang sah, ekspor tidak tersedia atau dinonaktifkan dengan penjelasan.
- Header CSV harus konsisten dengan kolom yang terlihat dan definisi data yang disetujui. Jangan memasukkan kolom tersembunyi atau data tambahan tanpa permission.
- Jangan menyatakan ekspor telah terhubung ke backend/API sebelum implementasi dan validasi nyata dilakukan.

## 5. Privasi dan keamanan CSV

- Minimalkan data pribadi. Identitas, kontak, alamat, koordinat, dokumen, dan riwayat individu hanya boleh masuk jika benar-benar diperlukan, memiliki dasar yang disetujui, dan diizinkan oleh permission serta aturan privasi.
- Ekspor harus menghormati autentikasi, authorization, permission per route/aksi/field, dan decision gate yang berlaku. Tidak boleh ada bypass melalui URL langsung, endpoint, browser, atau file generator.
- Serialisasi harus menangani delimiter, tanda kutip, CR/LF/baris baru, encoding, dan karakter khusus secara konsisten (misalnya quoting/escaping sesuai format CSV yang dipilih).
- Cegah formula injection pada aplikasi spreadsheet: nilai teks yang dapat ditafsirkan sebagai formula, termasuk prefiks `=`, `+`, `-`, atau `@` (termasuk setelah whitespace/control prefix), harus dinetralkan sesuai kebijakan serializer dan diverifikasi dengan pengujian.
- Detail encoding, delimiter, locale, penamaan file, retensi file, audit event, dan batas ukuran merupakan keputusan teknis yang harus ditetapkan sebelum implementasi; jangan diasumsikan dari contoh API lama.

## 6. Decision gate

Persetujuan CSV tidak mengubah atau menutup gate mana pun.

| Gate | Status tetap | Pengaruh pada ekspor |
|---|---|---|
| TD-10 | Read-only default Confirmed; rincian permission granular tetap mengikuti register. | Tidak mengizinkan mutasi. Ekspor memerlukan permission baca/unduh yang eksplisit sesuai kebijakan. |
| TD-11 | Formula tarif tetap TBD. | Nilai yang bergantung pada tarif tidak diekspor sebagai hasil final sebelum aturan/data sah. |
| TD-14 | Konfirmasi pelunasan Tunai tetap TBD/release gate. | Jangan mengekspor status lunas atau nilai pembayaran Tunai berdasarkan asumsi; `COMPLETED` bukan bukti `PAID`. |
| TD-15 | Formula komisi/pendapatan bersih, pembulatan, pengakuan, dan pembatalan tetap TBD/release gate. | MGR-006 tidak mengekspor nominal terkait sebelum gate dan definisi relevan terpenuhi. |
| TD-23 | KPI, sumber data, periode, timezone, dan agregasi tetap TBD. | Tidak ada data analitik/laporan untuk diekspor sampai definisi yang relevan disahkan. |
| TD-29 | Matriks permission granular tetap TBD; MFA tetap sesuai status register. | Permission ekspor dan cakupan field harus diverifikasi; persetujuan kebijakan ini tidak membuat RBAC aktif. |
| TD-09 / TD-26 | Policy konseptual autentikasi dan sesi TD-09 telah disetujui Owner melalui Revision 9; detail implementasi autentikasi/sesi tetap gated. Model role dan provisioning TD-26 tetap TBD. | Tidak ada ekspor runtime sampai autentikasi dan authorization operasional tersedia dan tervalidasi. Persetujuan konseptual TD-09 tidak mengaktifkan sesi atau ekspor. |
| Gate data/privacy lain | TD-16/17/19/27/28 dan keputusan relevan tetap mengikuti register. | Sumber, skema, retensi, proteksi, dan minimisasi data harus disahkan sebelum dataset dipakai. |

Untuk MGR-006, TD-11, TD-14, TD-15, dan TD-23 harus diperiksa menurut komposisi data sebelum nominal finansial diekspor.

## 7. Status MGR-010

MGR-010 tetap masuk inventaris resmi sebagai **Performa Merchant & Operasional Makanan**, tetapi route belum ditetapkan (`path: null`). Tidak boleh dibuat route atau screen baru berdasarkan kebijakan ini. Dukungan CSV baru relevan setelah screen/route resmi tersedia, sumber data disetujui, data tersedia, dan permission mengizinkan.

## 8. Dokumen yang direkonsiliasi

Dokumen acuan yang diselaraskan dengan kebijakan ini: `FEATURE_TO_SCREEN_MATRIX_FINAL.md`, `MASTER_FEATURE_LIST_FINAL.md`, `DESIGN_FREEZE_FINAL.md`, `DESIGN_MANAGER.md`, `PRD_SistemTransportasiOnline.md`, `TECHNICAL_PLAN.md`, `API_SPECIFICATION.md`, `DATABASE.md`, `DATABASE_SCOPE_DECISION.md`, `DATABASE_DECISION_PROPOSAL.md`, `REQUIREMENT_TECHNICAL_RECONCILIATION.md`, `IMPLEMENTATION_BLUEPRINT.md`, `IMPLEMENTATION_PLAN.md`, dan `DOCUMENTATION_SYNC_REPORT.md`. `TECHNICAL_DECISION_REVIEW_TAHAP_2C.md` serta laporan fase selesai diberi catatan supersession historis, tanpa menghapus bukti keadaan saat pemeriksaan dilakukan.

Laporan fase selesai adalah catatan historis kondisi dan keputusan yang berlaku ketika fase itu ditutup. Pernyataan lama di dalamnya tidak dihapus; laporan yang memuat keputusan ekspor lama diberi catatan bahwa larangan ekspor telah superseded oleh kebijakan Phase 6F-A. `MANAGER_PHASE_6B_QA_REPORT.md` diperiksa dan tidak memiliki pernyataan kebijakan ekspor untuk disupersede. Dokumen di `documentation/backups/` tetap arsip historis dan bukan sumber kebijakan aktif.

## 9. Riwayat kebijakan

| Keputusan | Status |
|---|---|
| Final Requirement Lock sebelumnya melarang ekspor Manager secara keseluruhan dan menetapkan Manager 100% read-only termasuk tanpa ekspor. | **Superseded pada 13 Desember 2026** oleh keputusan Phase 6F-A. Catatan tersebut tetap dipertahankan sebagai riwayat, bukan kebijakan ekspor aktif. |
| Arahan dosen: data analitik dan laporan Manager boleh diunduh sebagai CSV jika data tersedia dan permission mengizinkan. | **Keputusan aktif Phase 6F-A**, bersyarat pada sumber, validitas data, seluruh gate terkait, privacy/security, dan permission. |

Read-only aktif tetap berarti tanpa mutasi data bisnis. Istilah tersebut tidak lagi berarti larangan mutlak atas unduhan salinan data yang sah.

## 10. Hal yang masih TBD

- Permission granular per screen, aksi, dataset, dan field; enforcement backend dan audit logging.
- Definisi metrik, sumber, periode, timezone, dan agregasi tiap laporan.
- Kesiapan autentikasi/session dan provisioning Manager.
- Kategori, field, schema, delimiter/encoding, penamaan, batas ukuran, dan retensi file CSV.
- Kebijakan audit event ekspor dan investigasi akses.
- Pengujian serializer, karakter khusus, formula injection, privasi, authorization, dan konsistensi data.
- Route resmi MGR-010 dan ketersediaan datanya.

## 11. Rekomendasi Phase 6F-B

Sebelum coding, tetapkan matriks permission dan dataset/kolom untuk screen yang dituju, inventarisasi gate yang wajib terpenuhi, pilih format CSV yang kompatibel, definisikan netralisasi formula injection dan audit trail, serta siapkan data uji sintetis yang hanya digunakan untuk pengujian serializer (tidak ditampilkan sebagai hasil operasional). Implementasikan per screen hanya setelah sumber sah dan permission dapat dibuktikan. Uji konsistensi header dengan tampilan, tidak adanya mutasi, default-deny, minimisasi PII, formula injection, dan request jaringan. Jangan mengaktifkan ekspor pada Phase 6F-A.
