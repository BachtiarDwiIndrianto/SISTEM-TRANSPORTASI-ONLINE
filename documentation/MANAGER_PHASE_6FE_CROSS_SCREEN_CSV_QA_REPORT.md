# Manager Phase 6F-E — Cross-Screen CSV Security & Consistency QA

**Tanggal:** 13 Desember 2026
**Cakupan:** MGR-003 sampai MGR-007, serializer Phase 6F-B, dan kebijakan CSV Manager
**Mode:** DEMO / read-only
**Keputusan QA:** **PASS** untuk source-level dan automated checks; browser/runtime QA **NOT VERIFIED** karena browser tidak tersedia. Tidak ada integrasi ekspor aktif.

## 1. Ringkasan

Audit source aktual menemukan kelima halaman mempertahankan status DEMO/read-only, menampilkan tombol native `Ekspor CSV` dalam keadaan `disabled`, dan menghubungkan tombol ke teks status melalui ID unik pada halaman masing-masing. Tiap status menjelaskan bahwa ekspor belum tersedia serta menyebut syarat data, definisi, izin, autentikasi/authorization dan gate yang relevan. Tidak ada copy yang menetapkan larangan CSV secara permanen.

Serializer CSV Phase 6F-B tetap merupakan fondasi reusable. Referensi dalam source Manager hanya terdapat pada utilitas dan test; tidak ada halaman MGR-003–007 yang mengimpor/memanggil serializer atau membuat Blob/URL/file. Pemeriksaan implementasi dan uji menunjukkan validasi struktur/tipenya, null/undefined, angka finite, CSV escaping, UTF-8, sanitasi filename, serta formula injection berjalan sesuai kebijakan. Tidak ditemukan bug yang memerlukan perubahan source atau regression test tambahan.

Hasil `npm.cmd run test`: 15/15 lulus; `npm.cmd run lint`: lulus; `npm.cmd run build`: lulus. Source-level route/aksesibilitas/export scan lulus. Browser runtime tidak dapat dijalankan: tidak ditemukan executable Chrome, Chromium, Edge, ataupun instalasi Playwright pada lingkungan proyek. Karena itu layout aktual, keyboard runtime, accessibility tree, console, Network, dan overflow browser tidak diklaim lulus.

**Kesiapan menuju Phase 6G:** fondasi CSV dan default-deny halaman **siap untuk review QA**, tetapi kelanjutan tetap menunggu persetujuan laporan. Ekspor pada lima halaman tetap nonaktif; browser/runtime masih belum diverifikasi. Phase 6G tidak dimulai.

## 2. Dokumen dan source yang diperiksa

### Kebijakan, desain, dan requirement

- `documentation/MANAGER_CSV_EXPORT_POLICY.md` — kebijakan aktif Phase 6F-A, syarat per MGR, privasi, dan TD-10/11/14/15/23/29 serta TD-09/26.
- `documentation/DESIGN_MANAGER.md` — DEMO/read-only, batas data, shell/komponen, route resmi, dan gate.
- `documentation/FEATURE_TO_SCREEN_MATRIX_FINAL.md` — scope resmi MGR-003–007 dan batas agregat/read-only.
- `documentation/PRD_SistemTransportasiOnline.md` §965–1005 — Addendum Final Requirement Lock serta addendum Phase 6F-A yang supersedes larangan ekspor lama; permission/gate/integrasi tetap belum dibuka.
- `documentation/TECHNICAL_PLAN.md` — register decision gate; statusnya tidak diubah oleh QA ini.

### Laporan fase

- Phase 6F-A: `MANAGER_PHASE_6FA_CSV_POLICY_REPORT.md`.
- Phase 6F-B dan revisi LF: `MANAGER_PHASE_6FB_CSV_UTILITY_REPORT.md`.
- Phase 6F-C1: `MANAGER_PHASE_6FC1_MGR003_CSV_REPORT.md`.
- Phase 6F-C2: `MANAGER_PHASE_6FC2_MGR004_CSV_REPORT.md`.
- Phase 6F-C3: `MANAGER_PHASE_6FC3_MGR005_CSV_REPORT.md`.
- Phase 6F-C4: `MANAGER_PHASE_6FC4_MGR006_CSV_REPORT.md`.
- Phase 6F-C5: `MANAGER_PHASE_6FC5_MGR007_CSV_REPORT.md`.
- Phase 6F-D: `MANAGER_PHASE_6FD_MGR010_AUDIT_REPORT.md`.
- Riwayat sebelumnya: `MANAGER_PHASE_6EB_REVENUE_REPORT.md` dan `MANAGER_PHASE_6EC_COMPANY_REPORT.md`. Pernyataan no-export lama di laporan 6E-B/6E-C diperlakukan sebagai riwayat; policy Phase 6F-A yang berlaku memperbolehkan CSV secara bersyarat.

### Source aktual

- `FrontEnd/Manager/src/utils/csv.js` dan `src/utils/csv.test.js`.
- Page: `ManagerOperationsAnalyticsPage.jsx`, `ManagerDriverAnalyticsPage.jsx`, `ManagerCustomerAnalyticsPage.jsx`, `ManagerRevenueReportPage.jsx`, `ManagerCompanyReportPage.jsx`.
- Komponen: `PagePrimitives.jsx`, `StateViews.jsx`, `StatusBadge.jsx`, `WebShell.jsx`.
- Routing/API: `src/routes/managerRoutes.js`, `src/routes/AppRouter.jsx`, `src/api/client.js`.
- Status visual disabled/responsive: `src/styles/base.css`.
- Seluruh referensi CSV dan primitive network di `FrontEnd/Manager/src` dipindai; tidak ditemukan halaman lain yang terhubung ke ekspor.

## 3. Hasil per screen

| Screen / route | Hasil source-level | Status ekspor dan aksesibilitas | Data/privacy |
|---|---|---|---|
| MGR-003 `/analytics/operations` | **PASS** — status `[DEMO]`, pemberitahuan read-only, gate TD-23, empty state tanpa data operasional. | **PASS** — tombol native disabled; accessible name “Ekspor CSV”; `aria-describedby="operations-export-status"` menunjuk ke paragraf penjelas unik. Tidak ada handler. | Tidak memuat angka/tren/perjalanan/finansial; menyatakan dataset dan definisi belum tersedia. |
| MGR-004 `/analytics/drivers` | **PASS** — status `[DEMO]`, read-only, TD-23, empty state; secara eksplisit menahan ranking/skor/metrik yang belum disahkan. | **PASS** — tombol native disabled; deskripsi unik `driver-export-status`; tidak ada handler. | Tidak memakai identitas/data Driver, fixture, atau metrik finansial; bukan nilai nol. |
| MGR-005 `/analytics/customers` | **PASS** — status `[DEMO]`, read-only, TD-23, empty state. | **PASS** — tombol native disabled; deskripsi unik `customer-export-status`; tidak ada handler. | Menyatakan PII pelanggan tidak dimuat/diekspor; tidak ada segmentasi/angka transaksi rekaan. |
| MGR-006 `/reports/revenue` | **PASS** — status `[DEMO]`, read-only, gate TD-14/15/23 dan empty state. | **PASS** — tombol native disabled; deskripsi unik `revenue-export-status`; tidak ada handler. | Tidak menampilkan nilai finansial/transaksi; menyatakan `COMPLETED` bukan `PAID`; TD-11/14/15 tetap menahan nilai terkait. |
| MGR-007 `/reports/company` | **PASS** — status `[DEMO]`, read-only, gate TD-10/29/23 dan empty state. | **PASS** — tombol native disabled; deskripsi unik `company-export-status`; tidak ada handler. Copy menyebut dukungan kebijakan secara bersyarat, bukan larangan permanen. | Tidak memuat data perusahaan, nilai nol, transaksi, fixture, atau PII. |

**Catatan penilaian:** accessible name berasal dari teks tombol native. Setiap `aria-describedby` memiliki target paragraf yang tepat pada source JSX. ID antar halaman berbeda; halaman dirender secara individual oleh router. Keadaan focus, pengumuman pembaca layar, dan keyboard pada runtime tetap **NOT VERIFIED** karena browser tidak tersedia.

## 4. Konsistensi ekspor dan UI

- Semua tombol ditemukan sebagai `<button type="button" ... disabled aria-describedby="…">`; tidak ada handler, submit handler, atau link unduhan di kelima page.
- Teks status pada tiap halaman menyebut ekspor belum tersedia. Penjelasannya konsisten dengan kebijakan kemampuan yang bersyarat, bukan izin menyeluruh.
- Komponen `SectionHeader` menerima action tanpa mengubah semantiknya. CSS `base.css` memberi cursor `not-allowed` pada `:disabled`, warna disabled yang berbeda, dan hover hanya untuk tombol yang tidak disabled. Layout section memakai flex-wrap; breakpoint layar kecil dan aturan judul/aksi responsif tersedia di source.
- Responsivitas CSS hanya ditinjau secara statis. Tanpa browser tidak ada klaim visual atau pengukuran viewport.
- Kelima route di `managerRoutes.js` tetap resmi: `/analytics/operations`, `/analytics/drivers`, `/analytics/customers`, `/reports/revenue`, dan `/reports/company`. Tidak ada route baru. `MGR-010` tetap `path: null`.

## 5. Audit serializer

| Area | Hasil | Bukti |
|---|---|---|
| Header eksplisit dan urutan kolom | **PASS** | `serializeCsv` menggunakan urutan konfigurasi; test “keeps configured header and column order”. |
| Struktur kolom dan baris | **PASS** | Kolom harus array tidak kosong, objek dengan `key`/`label` string valid, tipe `text`/`number`, key unik; setiap baris harus objek dengan key tepat, tanpa missing/extra fields. Test malformed header/rows lulus. |
| Tipe data | **PASS** | Teks menerima string; angka hanya `number` finite; tipe lain ditolak. Uji tambahan langsung mengonfirmasi `NaN`, `Infinity`, dan `-Infinity` ditolak. |
| `null` / `undefined` | **PASS** | Keduanya menjadi sel kosong; tidak dipaksa menjadi nol. Test mencakup keduanya. |
| Delimiter, quote, CR/LF | **PASS** | Koma dan kutip diuji; kutip digandakan. CR/LF memicu quoting. Newline di tengah nilai dipertahankan. |
| Encoding dan record separator | **PASS** | Blob bertipe `text/csv;charset=utf-8`, teks Unicode dipertahankan, BOM tidak ditambahkan. Record memakai CRLF dan trailing CRLF. |
| Filename | **PASS** | Karakter path/separator dan karakter filename terlarang diganti; ekstensi tunggal, Unicode dipertahankan, nama device Windows di-prefix, nama kosong ditolak. Test untuk slash/karakter unsafe, `CON`, dan nama kosong lulus; uji tambahan `CON.txt.csv` lulus. |
| Data sumber | **PASS** | Implementasi hanya membaca/map nilai; probe langsung memastikan object input tidak berubah. |
| Error messages | **PASS** | Kesalahan schema menyebut field/key yang diperlukan, bukan nilai sel atau isi record. Nilai baris tidak dimasukkan ke pesan error. |

Format yang dihasilkan konsisten dengan serializer: UTF-8, delimiter koma, CRLF, quoting CSV sesuai kebutuhan; nilai kosong tetap kosong. Serializer boleh membuat header-only CSV ketika dipanggil dengan rows kosong karena kontrak utilitasnya, tetapi **tidak ada page yang memanggil serializer**. Karena dataset halaman belum ada, header-only tidak menjadi jalur ekspor produk.

## 6. Formula injection dan regression tests

`FORMULA_PREFIX` dalam `csv.js` memeriksa awalan `=`, `+`, `-`, dan `@` setelah whitespace/control prefix, serta tab, CR, dan LF awal. Untuk kolom teks, apostrof ditambahkan sebelum CSV escaping. Kolom angka mengambil cabang terpisah dan menerima angka JavaScript finite, termasuk nilai negatif dan desimal valid; string mirip angka dalam kolom numerik ditolak.

Unit tests mencakup `=`, `+`, `-`, `@`, tab, CR, whitespace/control sebelum formula, LF awal, whitespace/tab/control sebelum LF, dan whitespace/LF sebelum formula. Test newline di tengah teks memastikan isi newline tetap dipertahankan dan di-quote. Angka `-12` dan `3.125` tetap tidak diberi apostrof.

**Hasil:** **PASS** — seluruh test formula injection termasuk regression test LF yang sudah ditambahkan pada Phase 6F-B-R1 lulus. Probe tambahan untuk control+LF sebelum formula lulus. Tidak ada kerentanan yang dapat direproduksi; tidak ada perubahan serializer/test dalam Phase 6F-E.

## 7. Audit privasi dan batas data

- **PASS, source-level:** kelima page tidak mengimpor dataset/fixture; empty states membedakan data belum tersedia dari angka nol.
- **PASS, source-level:** MGR-004 tidak menampilkan ranking/skor/performa belum disetujui; MGR-005 tidak memuat PII; MGR-006 tidak menampilkan nominal atau status lunas dan secara eksplisit memisahkan `COMPLETED`/`PAID`; MGR-003 dan MGR-007 tidak memuat data transaksi/perusahaan.
- **PASS, source-level:** tidak ditemukan KPI, tabel, grafik, angka bisnis atau transaksi yang dikarang pada lima page.
- **PASS, policy consistency:** status ekspor tidak aktif hanya karena serializer tersedia. Tidak ada request ke backend yang bisa memasok dataset dalam DEMO; `src/api/client.js` menyatakan `DISABLED_IN_DEMO` dan `apiRequest()` menolak request.
- **NOT VERIFIED, runtime:** tidak ada browser/Network runtime untuk memeriksa request saat halaman dibuka. Scan source tidak menemukan pemanggilan API dari halaman Manager.

## 8. Jalur ekspor dan source scan

Pencarian menyeluruh pada source Manager membedakan fondasi utilitas dari page:

| Pola | Hasil |
|---|---|
| `serializeCsv`, `createCsvBlob`, `createSafeCsvFilename` | **PASS** — referensi hanya pada `src/utils/csv.js` dan `src/utils/csv.test.js`; tidak ada pemakaian pada halaman/komponen. |
| `Blob`, `URL.createObjectURL`, `URL.revokeObjectURL`, atribut `download` | **PASS** — hanya `Blob` di helper utilitas; tidak ditemukan pemanggilan URL atau atribut download pada UI. |
| Click handler/aksi ekspor | **PASS** — tak ada handler pada tombol ekspor atau link file. |
| Request/endpoint backend | **PASS, source-level** — tidak ditemukan `fetch`, Axios, XHR, WebSocket, EventSource, sendBeacon, URL HTTP(S), `/api/v1`, atau pemanggilan `apiRequest` di halaman; hanya definisi `apiRequest` disabled yang ada di client. |
| Bypass permission atau fixture di jalur ekspor | **PASS, source-level** — tidak ada jalur ekspor dan tidak ada data fixture pada halaman MGR-003–007. |

Kesimpulan: serializer reusable tersedia; lima kontrol UI dinonaktifkan; tidak ada jalur yang dapat menghasilkan file dari kelima screen.

## 9. Browser QA dan keterbatasan

**Status browser QA: NOT VERIFIED / unavailable.** Pemeriksaan lingkungan tidak menemukan command Chrome/Chromium/Edge dan tidak menemukan instalasi `playwright` atau `@playwright/test` di `FrontEnd/Manager/node_modules`. Tidak ada percobaan yang dapat menghasilkan bukti runtime, screenshot, accessibility tree, browser console, Network log, atau pengukuran viewport.

Source-level CSS menunjukkan breakpoint pada 1023 px dan 600 px, flex-wrap pada header section, serta state visual disabled. Ini bukan pengganti visual/runtime QA. Keyboard navigation umum, accessible name/description pada accessibility tree, horizontal overflow, console/runtime errors, dan request jaringan saat lima route dirender tetap perlu diverifikasi dalam browser pada fase QA berikutnya.

## 10. Unit tests, lint, build, dan diff check

| Pemeriksaan | Status | Hasil |
|---|---|---|
| `npm.cmd run test` | **PASS** | 15 tests lulus, 0 gagal, 0 skipped. Termasuk format, null, delimiter/quote/newline, Unicode, formula injection, LF, angka negatif/desimal, struktur invalid, Blob UTF-8, dan filename. |
| `npm.cmd run lint` | **PASS** | ESLint selesai dengan exit code 0. |
| `npm.cmd run build` | **PASS** | Vite 8.3.8; 39 modul ditransformasi; production bundle berhasil dibuat. |
| Probe tambahan serializer | **PASS** | Angka non-finite ditolak; object sumber tidak berubah; control/LF prefix dinetralkan; newline embedded dipertahankan; reserved filename disanitasi. |
| `git diff --check` untuk source tercakup | **PASS** | Tidak ada output whitespace error. Fase tidak mengubah source. Laporan baru diperiksa terpisah untuk trailing whitespace. |
## 11. Bug dan perubahan

Tidak ditemukan bug yang dapat direproduksi. Tidak ada source code, test serializer, route, gate, permission, API, dataset, dependency, atau konfigurasi yang diubah. File yang dibuat oleh Phase 6F-E hanya laporan ini:

- `documentation/MANAGER_PHASE_6FE_CROSS_SCREEN_CSV_QA_REPORT.md`

Repository telah berisi perubahan dan file untracked lain sebelum fase ini. Perubahan lama tersebut tidak diklaim sebagai hasil Phase 6F-E dan tidak diubah dalam audit ini.

## 12. Risiko tersisa dan tindak lanjut

- Data dan metrik masih terhalang sumber/definisi dan TD-23; MGR-006 juga tunduk TD-11/14/15.
- Permission ekspor, autentikasi/sesi, role/provisioning, serta authorization operasional belum dibuktikan; TD-10/29/09/26 tetap berlaku.
- Source-level scan tidak membuktikan perilaku runtime. Ulangi browser QA untuk kelima route setelah lingkungan browser tersedia, termasuk keyboard, accessibility tree, viewport desktop/tablet/mobile, console dan Network.
- Integrasi ekspor memerlukan dataset/kolom yang disetujui, konsistensi tampilan-file, privasi, permission dan seluruh gate; jangan aktifkan hanya karena serializer tersedia.
- MGR-010 tetap BLOCKED dan tidak termasuk layar implementasi Phase 6F-E.

## 13. Keputusan menuju Phase 6G

**Source and automated QA: PASS. Browser/runtime QA: NOT VERIFIED.** Fondasi serializer dan status default-deny lima screen konsisten dengan kebijakan aktif Phase 6F-A. Tidak ada ekspor aktif atau perubahan kode.

Phase 6F-E diserahkan untuk review. **Phase 6G tidak dimulai** sebelum laporan ini diperiksa dan disetujui; bila runtime browser menjadi persyaratan pembukaan fase berikutnya, lengkapi terlebih dahulu di lingkungan yang menyediakan browser.
