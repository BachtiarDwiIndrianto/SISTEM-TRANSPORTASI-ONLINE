# Admin OJEK ONLINE

## Menjalankan aplikasi lokal

Di folder `FrontEnd/Admin`, gunakan Node.js yang sesuai dengan Vite 8 dan jalankan:

```powershell
npm ci
npm run dev
```

Buka URL lokal yang dicetak Vite. Untuk pemeriksaan statis, jalankan `npm run lint` dan `npm run build`.

## Status aplikasi

Aplikasi ini berada dalam **mode DEMO lokal**. Login hanya halaman informasi dan tidak memiliki form kredensial, autentikasi, sesi, atau pemeriksaan role. Jangan memasukkan kredensial nyata.

Tidak ada integrasi API, backend, database, payment provider, peta/GPS, OTP, atau notifikasi eksternal. Source DEMO tidak melakukan request jaringan. Fixture yang tersedia hanya metadata route dan teks status; tidak ada data pribadi atau transaksi operasional.

Seluruh aksi operasional tidak tersedia. Create, update, delete, approve, publish, mark-paid, refund, dan mutasi lainnya tetap dinonaktifkan/gated. Navigasi dan route hanya mengatur tampilan, bukan authorization. Manager tetap aplikasi terpisah dan read-only sesuai keputusan proyek.

## Cakupan screen

Inventaris mengikuti `documentation/FEATURE_TO_SCREEN_MATRIX_FINAL.md`: **17 screen produksi Admin**, termasuk Dashboard, Login, dan 15 screen lainnya. Alias `ADM-01` sampai `ADM-17` menunjukkan nomor baris matrix; ID Stitch literal ditampilkan terpisah dan tidak dibuat untuk Dashboard karena matrix tidak mencantumkannya. Login tersedia di `/login` dan berada di luar Admin shell.

Tiga route stub yang ditambahkan pada fondasi ini adalah `/merchants`, `/menus`, dan `/promotions`. Screen selain Dashboard/Login memakai halaman kerangka DEMO, bukan implementasi domain.
