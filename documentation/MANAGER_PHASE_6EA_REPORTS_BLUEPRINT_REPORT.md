# Manager Phase 6E-A — Audit & Blueprint Reports

**Tanggal:** 13 Desember 2026  
**Target:** `FrontEnd/Manager` dan dokumentasi terkait  
**Screen:** MGR-006 `/reports/revenue`; MGR-007 `/reports/company`  
**Mode:** DEMO only, read-only  
**Jenis pekerjaan:** audit dan perencanaan saja

## 1. Ringkasan audit

Matrix menetapkan MGR-006 sebagai laporan pendapatan baca-saja dengan gate pembayaran/komisi. MGR-007 adalah laporan perusahaan baca-saja dan baseline tidak mengaktifkan ekspor. Keduanya saat ini memakai halaman foundation generik, bukan laporan yang membaca data bisnis.

TD-14, TD-15, dan TD-23 menahan nilai dan interpretasi laporan pendapatan. Manager tetap 100% read-only; Final Requirement Lock melarang ekspor. Tidak ada transaksi, pembayaran, pendapatan, komisi, data perusahaan, atau hasil laporan yang boleh direka untuk mengisi halaman DEMO.

Kedua screen dapat dibuat sebagai struktur status, gate, dan empty state tanpa menunggu keputusan bisnis, dengan syarat tidak menyajikan metrik, filter yang belum didefinisikan, data, atau kontrol ekspor. Rekomendasi urutan: MGR-006 lebih dahulu, lalu MGR-007 agar keduanya memakai pola laporan read-only yang konsisten.

**Tidak ada source code, route, atau decision gate yang diubah dalam audit ini.**

## 2. Acuan dokumen dan prioritas spesifikasi

Audit membaca `FEATURE_TO_SCREEN_MATRIX_FINAL.md`, `DESIGN_MANAGER.md`, `DESIGN_FREEZE_FINAL.md`, `TECHNICAL_PLAN.md`, `DATABASE.md`, `API_SPECIFICATION.md`, `PRD_SistemTransportasiOnline.md`, laporan Manager Phase 6A sampai 6D-3, serta source route, page, dan komponen Manager.

Urutan interpretasi yang digunakan:

1. **Matrix dan Final Requirement Lock PRD** menetapkan nama/ruang layar, Manager 100% read-only, dan larangan ekspor/mutasi.
2. **Technical Plan** menjelaskan status TD dan release gate; status TBD/Proposed tidak mengaktifkan kemampuan.
3. **DESIGN_MANAGER / Design Freeze** mengatur identitas visual dan mencatat status implementasi, bukan mengesahkan metrik atau integrasi.
4. **DATABASE dan API Specification** adalah rancangan teknis yang memiliki status Proposed/Gated/Blocked. Contoh response, nominal, tanggal, nama endpoint, atau tabel di dalamnya bukan bukti data maupun kontrak aktif.
5. **Laporan Phase 6A–6D-3** mendokumentasikan baseline audit dan foundation; tidak memberi persetujuan untuk laporan atau ekspor nyata.

PRD §6.4 lama menyebut kategori laporan dan filter periode secara umum, serta AC-M08 pernah merumuskan ekspor “hanya apabila disetujui”. Addendum Final Requirement Lock yang lebih baru melarang ekspor Manager sepenuhnya. Daftar kategori dan perilaku umum PRD tidak otomatis menjadi spesifikasi MGR-007 pada tingkat screen; Matrix tetap menjadi acuan screen, sedangkan metrik/data mengikuti gate.

## 3. Inventaris MGR-006 dan MGR-007

| ID | Nama Matrix | Route source | Cakupan resmi yang dapat dipastikan | Status implementasi source |
|---|---|---|---|---|
| MGR-006 | Laporan Pendapatan (TD-14/TD-15) | `/reports/revenue` | Ringkasan laporan baca-saja; gate pembayaran dan komisi berlaku | Route gated ke `ManagerFoundationPage`; belum ada halaman laporan pendapatan khusus atau data laporan |
| MGR-007 | Laporan Perusahaan & Ekspor (TD-10) | `/reports/company` | Tampilan baca-saja; ekspor tidak diaktifkan pada baseline | Route gated ke `ManagerFoundationPage`; belum ada data laporan perusahaan; ada tombol Ekspor CSV `disabled` tanpa handler |

Route resmi dipertahankan. Route registry memuat 10 entri Manager; MGR-010 tetap `path: null`. Tidak ditemukan halaman laporan khusus untuk kedua route di source yang diaudit.

## 4. Status decision gate

| Gate | Status resmi dalam register/sumber | Keputusan yang belum ditetapkan | Dampak MGR-006 | Dampak MGR-007 | Yang masih aman ditampilkan dalam UI DEMO |
|---|---|---|---|---|---|
| **TD-14** | **TBD (Release Gate)** | Aktor, waktu, bukti, dan penanganan sengketa konfirmasi pelunasan Tunai | Tidak boleh menyamakan `COMPLETED` dengan `PAID`, atau menjumlahkan nilai “lunas” berdasarkan asumsi | Jangan membuat ringkasan status/nominal pembayaran perusahaan seolah sudah terkonfirmasi | Teks bahwa status pelunasan Tunai belum dapat ditafsirkan; status gate dan empty state |
| **TD-15** | **TBD (Release Gate)** | Formula komisi perusahaan, pendapatan bersih Driver, pembulatan, waktu pengakuan, dan perlakuan pembatalan | Komisi/pendapatan bersih tidak boleh dihitung atau ditampilkan sebagai nilai final | Jangan memasukkan komisi/pendapatan final dalam laporan perusahaan | Keterangan gate tanpa angka; nilai finansial tidak dimuat |
| **TD-10** | Read-only default **Confirmed**; rincian permission/edit/ekspor dalam register teknis masih **TBD** | Rincian permission granular Admin/Manager. Rumusan lama mengenai kemungkinan persetujuan ekspor bertentangan dengan Final Lock | Menegaskan tidak ada mutasi; tidak membuka laporan finansial | Final Requirement Lock melarang ekspor Manager tanpa syarat. Ekspor bukan kemampuan yang menunggu tombol/izin untuk diaktifkan | Label akses hanya baca dan status bahwa ekspor tidak tersedia menurut baseline final |
| **TD-29** | Matriks permission granular **TBD**; MFA **Proposed** | Permission per route/aksi dan kebijakan MFA | Tidak memberi hak tulis atau akses data di luar scope | Tidak memberi dasar untuk ekspor. API Addendum terbaru menetapkan EP-MGR-003 **BLOCKED** dan deny permanen berdasarkan Manager 100% Read-Only | Notice permission/read-only; tanpa aksi bisnis atau ekspor |
| **TD-23** | **TBD** | Definisi KPI/formula, sumber data, periode default, timezone, parameter agregasi/query | Tidak ada definisi laporan pendapatan, periode, filter, atau agregasi yang dapat dipakai | Tidak ada daftar KPI/kolom, periode, kategori, atau detail laporan yang dapat ditetapkan dari asumsi | Status “BELUM DITETAPKAN”, penjelasan singkat, empty state tanpa nilai nol |
| **TD-11** | **TBD** | Formula tarif Ojek/Mobil, komponen, pembulatan, dan validitas estimasi | Nilai bruto berbasis tarif tidak boleh direka atau dihitung di UI | Hindari nominal/total perusahaan yang bergantung pada tarif belum ditetapkan | Keterangan bahwa komponen bernilai belum disajikan; tidak ada nominal |
| **TD-16 / TD-17** | TD-16 **Proposed** untuk skema tambahan; TD-17 **TBD** untuk DB/query/migrasi | Persetujuan schema, DB, ORM/query dan tool migrasi | `payments`, `driver_earnings`, dan sumber lain belum menjadi data laporan live yang terverifikasi | `manager_reports` adalah tabel materialisasi opsional Proposed; bukan sumber aktif | Status kesiapan sumber lokal/DEMO; tanpa klaim database aktif |
| **TD-34 / CR001-TBD-08** | Konflik teknis lama tercatat; status TD tidak diubah. Payment digital adalah requirement produk, tetapi integrasi teknis masih Gated/Proposed | Provider, attempt, webhook, idempotensi dan rekonsiliasi digital | Jangan mengklaim sumber pembayaran digital tersedia/terverifikasi | Jangan memasukkan agregat digital atau status settlement dari kontrak yang belum aktif | Penanda bahwa integrasi/data pembayaran tidak tersedia pada DEMO |
| **TD-09 / TD-26** | Sesi **Proposed/TBD**; model role/provisioning **TBD** | Autentikasi Manager, provisioning dan kebijakan sesi | Tidak mengklaim identitas, kewenangan, atau sesi terautentikasi pada preview | Sama; status read-only di UI bukan enforcement authorization backend | Label pratinjau lokal/DEMO; pernyataan autentikasi belum tersedia |

Tidak ada status gate yang diubah oleh audit ini. **Konflik dokumentasi ekspor:** baris register TD-10/TD-29 dan isi awal API/AC-M08 masih menggunakan bahasa “TBD/menunggu persetujuan”, tetapi Final Requirement Lock melarang ekspor Manager dan API Addendum terbaru menetapkan EP-MGR-003 blocked/deny permanen. Interpretasi produk saat ini adalah tidak ada ekspor; register teknis perlu direkonsiliasi oleh pemilik berwenang tanpa membuka kembali larangan produk.

## 5. Batas data dan privasi

- Tidak menggunakan transaksi, pembayaran, pendapatan, komisi, laba, saldo, atau ringkasan perusahaan nyata maupun rekaan.
- Tidak menggunakan nama, kontak, alamat, identitas, dokumen, GPS individu, atau riwayat transaksi pribadi pelanggan/Driver.
- Tidak menampilkan chart, tren, ranking, rincian baris, atau agregat seolah hasil operasi aktual.
- Data kosong berarti sumber/definisi tidak tersedia; bukan angka nol atau nilai performa.
- Contoh angka, tanggal, service breakdown, nama data source, query parameter, atau JSON pada EP-MGR-001/002 adalah materi kontrak lama/contoh, bukan fixture approved dan bukan data runtime.
- Tidak mengklaim laporan akurat, siap keputusan bisnis, atau tersambung ke MySQL/API.

## 6. Batas fungsi laporan dan ekspor

Manager 100% read-only untuk semua 10 screen. Filter lokal hanya boleh hadir setelah makna periode, timezone, dan query resmi tersedia; pada struktur awal, hindari filter periode agar UI tidak mengesankan kontrak yang belum disahkan.

MGR-007 tidak boleh memiliki download PDF/Excel/CSV, generator file, handler ekspor, URL unduhan, maupun tombol aksi yang dapat diaktifkan. Tombol Ekspor CSV yang saat ini `disabled` di `ManagerFoundationPage` tidak mengirim operasi, tetapi blueprint implementasi sebaiknya menggantinya dengan status teks/notice yang menjelaskan bahwa ekspor tidak tersedia pada baseline final. Status ini bukan affordance untuk ekspor mendatang.

## 7. Blueprint implementasi MGR-006 — Laporan Pendapatan

### Cakupan resmi

Hanya identitas screen laporan pendapatan dan status bahwa tampilan read-only menunggu definisi pembayaran, finansial, KPI, serta sumber agregat. Matrix tidak mengesahkan komponen nilai atau rincian per baris.

### Boleh ditampilkan sebelum keputusan tersedia

- PageHeader/Breadcrumb untuk “Laporan Pendapatan”, route, mode `[DEMO]`, dan badge read-only.
- Penjelasan bahwa sumber finansial/laporan tidak dimuat.
- Gated notices TD-14, TD-15, dan TD-23; TD-11 dapat disebut bila nilai transaksi/tarif dijelaskan.
- EmptyState yang menyatakan laporan belum tersedia dan data kosong tidak berarti nol.
- Link navigasi internal ke route Manager yang sudah ada.

### Harus ditahan

- Nominal transaksi bruto/neto, pendapatan bruto/neto Driver, komisi, status pelunasan, laba, saldo, persentase, atau total periode.
- Definisi laporan, baris detail, tabel, chart, tren, filter tanggal/periode, timezone, dan service breakdown yang belum disahkan.
- Informasi individu atau transaksi yang bisa mengidentifikasi pelanggan/Driver.
- Aksi mutasi, rekonsiliasi, konfirmasi pembayaran, ekspor, atau klaim sesi/authorization.

### Ketergantungan

TD-14 mengunci apakah Tunai benar-benar lunas; TD-15 mengunci nilai komisi/pendapatan dan pembulatan; TD-23 mengunci KPI, sumber, periode, timezone, dan agregasi; TD-11 mengunci nilai yang bersandar pada tarif. TD-16/17 serta status API/DB juga perlu diselesaikan sebelum data nyata dapat dipertimbangkan. Tidak satu pun dibutuhkan untuk membangun kerangka status UI.

## 8. Blueprint implementasi MGR-007 — Laporan Perusahaan & Ekspor

### Cakupan resmi

Matrix memastikan screen baca-saja dan bahwa ekspor tidak tersedia pada baseline. Screen-level breakdown perusahaan tidak dijelaskan cukup rinci untuk menetapkan kategori laporan. PRD menyebut laporan transaksi, pendapatan, komisi, dan kinerja layanan secara umum; FR-29/FR-30 menambah transaksi empat layanan dan agregat Promo bila ledger tersedia, tetapi pemetaan rinci ke route MGR-007 tidak ditetapkan Matrix.

### Boleh ditampilkan sebelum keputusan tersedia

- PageHeader/Breadcrumb “Laporan Perusahaan & Ekspor”, route, penanda `[DEMO]`, dan ReadOnlyNotice.
- `GatedFeatureNotice`/`EmptyState` untuk ketersediaan laporan dan definisi/sumber yang belum ditetapkan.
- Status teks tegas “Ekspor tidak tersedia” sesuai Final Requirement Lock, tanpa tombol ekspor.
- Penjelasan bahwa data perusahaan dan laporan tidak dimuat di pratinjau.

### Harus ditahan

- Tabel agregat, angka transaksi, nilai finansial, komisi, performa layanan, promo/redemption, atau KPI sebelum kategori, sumber, periode, query, dan izin baca data ditetapkan.
- Filter, pemilihan format, detail perusahaan, raw audit log, PII, dan seluruh akses Admin.
- Tombol export, unduhan, file generator, handler, link file, atau endpoint API.

### Ketergantungan

TD-10/TD-29 mengatur pemisahan hak dan rincian teknis permission; Final Lock tetap melarang ekspor. TD-23 menahan definisi/report query; TD-14/15/11 relevan pada bagian pembayaran, nilai, tarif, atau komisi jika kelak terdapat dasar yang sah. TD-16/17 dan status API/DB menghalangi klaim sumber live. Pemetaan FR-29/30 atau kategori PRD ke MGR-007 perlu penetapan spesifikasi yang berwenang, tanpa memperluas hak ekspor.

## 9. Rekomendasi urutan subfase

Rekomendasi: kerjakan **MGR-006 lebih dahulu**, kemudian MGR-007.

MGR-006 perlu membedakan status transaksi, status pembayaran, dan status pendapatan dengan jelas; pengerjaan struktur gate/empty state dapat menghasilkan pola yang kemudian dipakai MGR-007. MGR-007 sesudahnya dapat mengadopsi pola tersebut dan menegaskan larangan ekspor sebagai status, bukan kontrol yang menunggu persetujuan.

**Kedua screen dapat dibangun sebagai struktur UI tanpa menunggu keputusan finansial atau laporan final**, selama hanya memuat identitas, label DEMO/read-only, gate, dan empty state. Filter periode, KPI, nilai, detail, sumber laporan, tabel data, dan agregasi harus menunggu TD/spec terkait. MGR-007 tidak mendapatkan aksi ekspor meskipun keputusan permission lain berubah.

## 10. Kriteria penerimaan masing-masing screen

### MGR-006

- Route `/reports/revenue` tidak berubah; heading dan breadcrumb konsisten dengan Matrix.
- Menunjukkan status DEMO, read-only, TD-14/TD-15/TD-23, dan empty state yang menjelaskan data tidak tersedia bukan nol.
- Tidak menunjukkan angka, data bisnis, tabel, chart, tren, periode/filter yang belum disahkan, atau identitas pribadi.
- Tidak menyediakan mutasi, konfirmasi pembayaran, ekspor, backend/API, atau sesi autentikasi.
- Tidak menyatakan laporan akurat atau siap untuk keputusan bisnis.

### MGR-007

- Route `/reports/company` tidak berubah; heading dan breadcrumb sesuai Matrix.
- Menunjukkan DEMO/read-only, data belum tersedia, gate definisi, serta ekspor tidak tersedia pada baseline final.
- Tidak memiliki tombol/handler/unduhan/file generator ekspor, termasuk dalam keadaan enabled/disabled.
- Tidak menampilkan kategori/angka perusahaan yang belum dipetakan dan disahkan, PII, raw logs, atau data aktual.
- Tidak mengklaim backend/API/permission/session tersedia.

## 11. Risiko dan dependensi

| Risiko/dependensi | Dampak | Penanganan blueprint |
|---|---|---|
| TD-14/TD-15/TD-23 masih terbuka | Angka laporan pendapatan tidak memiliki definisi yang disahkan | Gunakan gate dan empty state; tanpa angka atau filter |
| Final Lock konflik dengan bahasa lama “ekspor menunggu persetujuan” | Implementer dapat salah menganggap ekspor bisa diaktifkan setelah approval | Perlakukan ekspor sebagai terlarang; rekonsiliasi dokumen register/API oleh owner |
| Kategori MGR-007 tidak terpetakan per route | Risiko menciptakan laporan perusahaan yang tidak ditetapkan | Gunakan UI status; minta pemetaan produk sebelum kategori/kolom data |
| API examples memuat payload dan angka contoh | Risiko contoh dianggap contract atau fixture | Anggap sample lama sebagai ilustrasi; EP-MGR-001/002 masih GATED |
| `manager_reports` masih Proposed opsional | Belum ada sumber tabel/materialisasi yang disahkan | Jangan mengasumsikan tabel atau koneksi; schema/query menunggu TD-16/17/23 |
| UI Manager DEMO belum memiliki auth enforcement | Status UI tidak membuktikan identitas atau hak pengguna | Jangan menyatakan autentikasi/RBAC aktif; semua operasi tetap tidak tersedia |

## 12. Keputusan yang masih membutuhkan persetujuan

- TD-14: proses konfirmasi pelunasan Tunai.
- TD-15: formula komisi/pendapatan, pembulatan, waktu pengakuan, dan pembatalan.
- TD-23: KPI, definisi/sumber data, periode, timezone, query, dan agregasi laporan.
- TD-11: formula tarif yang memengaruhi nilai transaksi.
- TD-16/TD-17: schema, DB/query, migrasi, dan tool teknis.
- TD-10/TD-29: permission granular, MFA, serta penyelarasan redaksi register terhadap Final Lock. Penyelarasan ini tidak boleh membuka ekspor yang dilarang Final Lock.
- Pemetaan kategori laporan perusahaan ke MGR-007 bila diperlukan; tidak boleh disimpulkan dari contoh API atau daftar umum PRD.

## Lampiran A. Pemeriksaan baseline Phase 6A–6D-3

- Phase 6A menemukan MGR-006/MGR-007 masih placeholder gated, tanpa data laporan. MGR-006 dicatat memerlukan TD-14/15/11/23; MGR-007 tidak mengekspor dan TD-10/29 tetap membatasi akses.
- Phase 6A-1 merekonsiliasi inventaris 10 screen, read-only, dan isolasi DEMO; kedua report route tetap placeholder.
- Phase 6B membangun reusable UI states, notice, routing, shell, dan tabel; tidak membuat business report.
- Phase 6B-QA memverifikasi route placeholder dan shell/responsivitas, bukan keakuratan laporan.
- Phase 6C mempertahankan gate pendapatan dan ekspor pada Dashboard, tanpa KPI finansial.
- Phase 6D-1 sampai 6D-3 membangun struktur analitik operasional, Driver, dan Pelanggan; tidak mengubah MGR-006/MGR-007 atau menutup gate laporan.

Audit ini tidak menjalankan lint/build atau browser QA karena tidak ada perubahan aplikasi dan jenis pekerjaan dibatasi pada audit/blueprint. **MGR-006 dan MGR-007 belum diimplementasikan dan belum dinyatakan selesai.**


> **Catatan kebijakan Phase 6F-A (13 Desember 2026):** pernyataan ekspor dalam laporan ini merekam baseline dan implementasi saat fase ditutup. Larangan umum ekspor Manager yang dicatat di sini telah superseded oleh documentation/MANAGER_CSV_EXPORT_POLICY.md. Keputusan baru memperbolehkan CSV bersyarat, tetapi tidak mengubah hasil uji fase ini atau menyatakan ekspor saat ini telah diimplementasikan.
