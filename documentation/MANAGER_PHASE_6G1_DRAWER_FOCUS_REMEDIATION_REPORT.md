# Manager Phase 6G-1 — Drawer Focus Remediation Report

**Project:** OJEK ONLINE
**Target:** `FrontEnd/Manager`
**Mode:** DEMO / read-only
**Status:** Remediation implemented; ready for Phase 6G re-audit. This report does not close Phase 6.

## 1. Ringkasan temuan awal

Audit ulang source membuktikan temuan Phase 6G: sidebar mobile tertutup hanya digeser keluar viewport lewat `transform: translateX(-100%)`. Sidebar tetap berada dalam accessibility tree dan tautan di dalamnya tetap berpotensi menjadi tab stop. Handler Escape dan tombol close juga memanggil `.focus()` sebelum React menerapkan state tertutup, sehingga pemulihan fokus tidak tersinkron dengan perubahan modal.

## 2. Akar masalah

- CSS transform hanya mengubah posisi visual; tidak mengeluarkan elemen dari tab order atau accessibility tree.
- Drawer tidak memiliki state `inert`/`aria-hidden` yang bergantung pada breakpoint dan state terbuka.
- Pemindahan fokus dilakukan pada event handler sebelum commit React.
- Perubahan breakpoint dapat membuat kontrol yang sedang fokus tersembunyi lebih dahulu. Dalam kasus drawer terbuka, browser memindahkan fokus ke `body` sebelum media query listener berjalan, sehingga fokus asal perlu diingat.

## 3. File yang diperiksa dan diubah

- Diperiksa: `src/components/WebShell.jsx`, `src/styles/base.css`, `package.json`, test yang tersedia, dan dependency test/browser yang terpasang.
- Diubah: `src/components/WebShell.jsx`.
- CSS drawer tidak perlu diubah; transform dan backdrop yang sudah ada tetap digunakan.
- Dibuat: `documentation/MANAGER_PHASE_6G1_DRAWER_FOCUS_REMEDIATION_REPORT.md`.
- Tidak ada route, halaman analitik, API, permission, atau serializer CSV yang diubah.

Environment test hanya menjalankan `node --test src/utils/*.test.js`. `jsdom`, `happy-dom`, Testing Library, Playwright, dan Puppeteer tidak tersedia, sehingga tidak ditambahkan unit test fokus yang hanya menegaskan atribut atau DOM sintetis. Perilaku fokus diuji pada Edge headless menggunakan browser runtime dan input keyboard DevTools Protocol.

## 4. Mekanisme perbaikan

- `matchMedia('(max-width: 1023px)')` menentukan apakah sidebar berada pada mode mobile dan mendeteksi perubahan breakpoint.
- Drawer tertutup pada mobile diberi native `inert` dan `aria-hidden="true"`. Saat drawer terbuka, keduanya dilepas.
- Hanya drawer mobile terbuka yang memakai `role="dialog"` dan `aria-modal="true"`; sidebar desktop tetap navigasi biasa.
- Fokus awal diarahkan ke tombol close melalui `useLayoutEffect`, setelah React menerapkan state terbuka dan melepas `inert`.
- Penutupan menyimpan target fokus pada trigger. `useLayoutEffect` mengembalikan fokus setelah state tertutup diterapkan, jadi fokus tidak diarahkan ke kontrol yang masih inert.
- `Tab` dan `Shift+Tab` dibatasi di drawer, dan `focusin` mengembalikan fokus yang dipindahkan keluar modal.
- Escape, tombol close, backdrop, dan navigasi link menutup drawer.
- Target fokus terakhir yang relevan (drawer, trigger mobile, atau kontrol collapse desktop) dicatat agar perubahan breakpoint tetap dapat memulihkan fokus bila browser lebih dahulu memindahkannya ke `body`.

## 5. Perilaku drawer tertutup

**PASS —** Pada mobile, drawer inert dan disembunyikan dari accessibility tree. Percobaan fokus langsung ke link drawer tidak memindahkan `document.activeElement` ke link. Urutan Tab browser dapat mencapai trigger dan tidak memasuki link sidebar tertutup.

## 6. Perilaku drawer terbuka

**PASS —** Aktivasi keyboard pada trigger membuka drawer, mengaktifkan `role="dialog"`/`aria-modal="true"`, melepas `inert`, dan memfokuskan tombol close. Tab masuk ke navigasi; Shift+Tab kembali ke close; Tab dari kontrol terakhir kembali ke kontrol pertama. Fokus yang dipindahkan ke luar modal dikembalikan ke drawer. Escape menutup drawer.

Tombol close yang diaktifkan dengan keyboard menutup drawer dan mengembalikan fokus ke trigger. Klik backdrop juga menutup drawer dan mengembalikan fokus ke trigger. Aktivasi link menutup drawer; ketika route berubah, pengelola fokus route yang sudah ada memindahkan fokus ke heading halaman tujuan.

## 7. Focus restoration

**PASS —** Penutupan Escape, tombol close, dan backdrop memulihkan fokus pada tombol Menu yang terlihat. Navigasi route menggunakan pola fokus heading yang sudah ada. Saat perubahan breakpoint menghilangkan kontrol yang sedang fokus, fokus dipindahkan ke trigger mobile atau kontrol collapse desktop yang terlihat.

## 8. Perilaku desktop dan breakpoint

**PASS —** Pada desktop, sidebar tetap non-inert, bukan dialog, dan link navigasinya dapat difokuskan. Trigger mobile disembunyikan. Collapse sidebar desktop tetap berfungsi.

**PASS —** Perpindahan desktop ke mobile membuat drawer tertutup/inert dan memulihkan fokus ke trigger mobile. Perpindahan mobile-ke-desktop saat drawer terbuka menutup modal, melepas inert, dan memindahkan fokus ke tombol collapse desktop yang terlihat. Fokus yang berada pada trigger mobile sebelum resize desktop juga dipindahkan ke kontrol desktop. Kontrol collapse tetap mengubah kondisi sidebar.

## 9. Automated test

- `npm.cmd run test`: **PASS**, 15 test yang tersedia lulus, 0 gagal. Test suite hanya berisi serializer/nama file CSV; test tersebut tidak menguji drawer.
- Tidak ada test otomatis fokus drawer yang ditambahkan karena runner proyek tidak menyediakan React DOM/browser test harness, dan menambah dependency dilarang.
- Uji browser runtime dilakukan terpisah dan dicatat pada bagian berikutnya; bukan klaim bahwa unit test menguji fokus browser.

## 10. Browser/runtime QA

Microsoft Edge headless `159.0.4402.55` dipakai pada aplikasi Manager melalui Vite lokal. Input Tab, Shift+Tab, Enter, Escape, klik, dan perubahan viewport dikirim ke browser melalui DevTools Protocol; ini menguji fokus browser aktual, bukan hanya dispatch `KeyboardEvent` pada DOM.

- **PASS:** link drawer tertutup tidak menerima fokus; navigasi drawer tidak muncul pada accessibility tree.
- **PASS:** urutan Tab dari halaman tidak masuk drawer tertutup.
- **PASS:** buka drawer, fokus awal close, Tab/Shift+Tab, wrap fokus, focus containment, Escape, close button, backdrop, dan navigasi link.
- **PASS:** fokus pemulihan setelah penutupan; route tujuan menerima fokus heading sesuai pengelola route yang sudah ada.
- **PASS:** desktop sidebar tetap dapat digunakan; breakpoint saat drawer terbuka memindahkan fokus ke kontrol desktop; collapse desktop berfungsi; perubahan breakpoint dengan trigger atau link drawer terfokus memulihkan fokus ke kontrol yang terlihat.
- **PASS:** tidak ada horizontal overflow pada viewport 390px (scroll width 390px) maupun 1280px (scroll width 1265px).
- **PASS:** tidak ada exception atau error console yang tercatat; tidak ada request di luar origin `http://127.0.0.1:5173/` pada sesi halaman yang diperiksa.
- **NOT VERIFIED:** screen reader dan input keyboard fisik belum diuji. Pemeriksaan accessibility tree berasal dari browser CDP, bukan pembacaan screen reader.

## 11. Lint, build, dan diff check

- `npm.cmd run lint`: **PASS**, selesai tanpa error atau warning.
- `npm.cmd run build`: **PASS**, Vite mentransformasi 39 modul dan menyelesaikan production build.
- `git diff --check` untuk path source terkait: selesai tanpa output. Source Manager yang diperiksa saat fase ini tampil sebagai untracked di Git, sehingga `git diff` tidak memiliki baseline tracked untuk isi file tersebut. Pemeriksaan whitespace manual untuk source dan laporan juga dilakukan; tidak ditemukan trailing whitespace.

## 12. Risiko yang tersisa

- Verifikasi screen reader dan keyboard fisik masih tertunda.
- `inert` dan `matchMedia` mengandalkan dukungan browser modern yang menjadi target aplikasi.
- Unit test fokus drawer belum terintegrasi ke test suite otomatis; coverage perilaku saat ini berasal dari QA browser runtime.
- Status file Manager yang untracked membatasi pemeriksaan diff Git terhadap baseline source.

## 13. Keputusan kesiapan untuk audit ulang Phase 6G

**READY FOR RE-AUDIT —** Temuan fokus drawer mobile diperbaiki dan perilaku kunci telah lulus QA browser runtime serta lint/build. Risiko screen reader, keyboard fisik, dan unit-test harness tetap tercatat sebagai **NOT VERIFIED**. Phase 6G perlu mengaudit ulang hasil ini; Phase 6 tidak dinyatakan ditutup dan tidak ada fase berikutnya yang dimulai.
