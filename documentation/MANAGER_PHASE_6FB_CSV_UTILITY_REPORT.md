# Manager Phase 6F-B — Laporan Utilitas CSV Reusable

**Tanggal:** 13 Desember 2026  
**Cakupan:** utilitas serialisasi CSV dan pengujian otomatis  
**Status aplikasi:** DEMO; belum ada halaman Manager yang terintegrasi dengan ekspor

## 1. Ringkasan

Utilitas CSV reusable ditambahkan untuk membentuk CSV dari skema kolom eksplisit dan baris terstruktur. Implementasi mencakup serialisasi teks, angka, Blob UTF-8, dan sanitasi nama file. Tidak ada dependency baru.

Tidak ada tombol atau handler unduhan, route, endpoint, permintaan backend, dataset bisnis, permission, maupun decision gate yang ditambahkan atau diubah. MGR-010 tetap `path: null`.

## 2. File yang dibuat dan diubah

- `FrontEnd/Manager/src/utils/csv.js` — serializer, pembuat Blob, dan sanitasi nama file.
- `FrontEnd/Manager/src/utils/csv.test.js` — unit tests berbasis `node:test`.
- `FrontEnd/Manager/package.json` — script `test` menggunakan runner bawaan Node.js.
- `documentation/MANAGER_PHASE_6FB_CSV_UTILITY_REPORT.md` — laporan fase ini.

Tidak ada dependency yang ditambahkan. `package-lock.json` tidak diubah oleh implementasi fase ini.

## 3. Desain API utilitas

`serializeCsv({ columns, rows })` menerima kolom berbentuk `{ key, label, type }`, dengan `type` wajib `text` atau `number`. Urutan pada `columns` menentukan urutan header dan setiap sel. Baris wajib objek dengan field yang tepat sama seperti konfigurasi; field hilang atau tambahan ditolak agar kolom tak terdaftar tidak ikut terserialisasi.

String kosong, `null`, dan `undefined` menjadi sel kosong. Nilai teks harus string. Nilai numerik harus bertipe `number` dan finite. Ketidakcocokan tipe, header invalid/duplikat, baris invalid, dan input rows yang bukan array melempar `TypeError` dengan pesan spesifik. Data sumber hanya dibaca.

`createCsvBlob(dataset)` membungkus hasil serialisasi sebagai `Blob` dengan MIME `text/csv;charset=utf-8`. `createSafeCsvFilename(filename)` menormalkan Unicode, mengganti karakter path/control yang tidak aman, menangani nama perangkat Windows, serta memastikan satu ekstensi `.csv`.

## 4. Format CSV

- Karakter delimiter: koma.
- Line ending record: CRLF, termasuk setelah record terakhir.
- Header: berasal dari label kolom yang diwajibkan eksplisit.
- Quoting: sel yang berisi koma, tanda kutip, CR, atau LF dibungkus tanda kutip; tanda kutip internal digandakan.
- Unicode dipertahankan. Blob menggunakan MIME charset UTF-8 tanpa BOM.
- Dataset tanpa baris menghasilkan header saja.

## 5. Perlindungan formula injection

Sel bertipe teks, termasuk label header, diawali apostrof jika dimulai dengan `=`, `+`, `-`, atau `@`, termasuk setelah whitespace/control prefix. Awalan tab, CR, dan LF juga dinetralkan, termasuk LF setelah whitespace/control prefix. Escape CSV dilakukan setelah netralisasi.

Kolom numerik hanya menerima angka JavaScript finite, sehingga angka negatif dan desimal valid ditulis sebagai angka tanpa apostrof. String seperti `"-12"` pada kolom numerik ditolak, bukan diam-diam diperlakukan sebagai angka atau teks. Pengujian mencakup prefiks formula, tab, CR, whitespace/control prefix, angka negatif, dan angka desimal.

## 6. Hasil unit tests

Perintah: `npm.cmd run test` di `FrontEnd/Manager`.

**Lulus: 14; gagal: 0.** Cakupan pengujian:

1. Header eksplisit dan urutan kolom.
2. Baris normal.
3. String kosong, `null`, dan `undefined`.
4. Koma dalam teks.
5. Tanda kutip dalam teks.
6. Newline dalam teks.
7. Unicode.
8. Formula injection pada teks, whitespace/control, tab, CR, dan LF.
9. Angka negatif.
10. Angka desimal.
11. Dataset kosong.
12. Header, tipe, dan struktur baris tidak valid.
13. Nama file dengan karakter tidak aman, ekstensi, dan nama perangkat terlarang.
14. Blob UTF-8 tanpa BOM.

## 7. Lint dan production build

- `npm.cmd run lint` — lulus.
- `npm.cmd run build` — lulus dengan Vite 8.3.8.
- `git diff --check` pada file fase ini — bersih. Pemindaian seluruh repo menampilkan whitespace dari file lain di luar cakupan fase ini; file tersebut tidak diedit oleh implementasi ini.

Pemanggilan awal melalui `npm` diblokir execution policy PowerShell karena memilih `npm.ps1`; validasi diulang melalui `npm.cmd` dan memperoleh hasil di atas. Tidak ada perubahan execution policy.

## 8. Pemeriksaan keamanan dan source scan

- Source scan file `.js`/`.jsx` Manager tidak menemukan pemanggilan `fetch`, Axios, `XMLHttpRequest`, `WebSocket`, `EventSource`, `sendBeacon`, pola `/api/v1`, `URL.createObjectURL`, atribut `download`, atau tombol/aksi ekspor CSV baru.
- Pemeriksaan route registry menunjukkan MGR-010 masih memiliki `path: null`.
- Utilitas tidak mengimpor client API atau halaman Manager dan tidak membuat efek samping unduhan.
- Tidak dibuat fixture bisnis maupun finansial.

## 9. Batasan yang tetap berlaku

Utilitas ini hanya serializer fondasi. Dataset, definisi metrik, sumber data, permission granular, autentikasi, audit ekspor, gate finansial/privacy, batas ukuran, serta retensi file tetap mengikuti kebijakan `MANAGER_CSV_EXPORT_POLICY.md` dan belum dibuka oleh fase ini. Dataset kosong yang diserialisasi hanya menghasilkan header teknis; hal tersebut bukan bukti bahwa ekspor halaman tertentu valid atau tersedia.

Belum ada halaman Manager yang terintegrasi dengan ekspor. Ekspor belum aktif dan laporan ini menghentikan pekerjaan pada Phase 6F-B; Phase 6F-C menunggu pemeriksaan dan persetujuan laporan.

## 10. Revisi R1 — verifikasi LF

Pemeriksaan ulang menemukan regex sebelumnya menetralkan LF bila diikuti prefiks formula, tetapi belum menetralkan LF awal yang berdiri sendiri. Regex sekarang secara eksplisit menangani tab/CR/LF pada awalan teks, juga bila didahului control atau whitespace prefix. Perlakuan angka tidak berubah.

Unit test baru memverifikasi LF awal, whitespace lalu LF, tab lalu LF, control character lalu LF, serta whitespace/LF sebelum prefiks formula. Test newline di tengah nilai tetap lulus dan membuktikan newline tersebut tetap di-quote serta dipertahankan.

Hasil validasi ulang Phase 6F-B-R1: `npm.cmd run test` lulus 15/15; `npm.cmd run lint` lulus; `npm.cmd run build` lulus. Tidak ada dependency, tombol ekspor, integrasi halaman, route, API, dataset, permission, atau decision gate yang berubah.
