# Portal Manager OJEK ONLINE

## Menjalankan aplikasi lokal

1. Siapkan backend dan database sesuai `BackEnd/.env.example`, lalu jalankan backend pada port `3000`.
2. Salin `.env.example` menjadi `.env` di folder ini. Atur `VITE_API_BASE_URL` bila backend berjalan di alamat lain.
3. Jalankan `npm ci` lalu `npm run dev` dari folder `FrontEnd/Manager` (Vite port `5174`).

Login menggunakan `POST /api/v1/auth/sessions` dengan `clientType: MANAGER_WEB`. Access/refresh token disimpan pada `sessionStorage` dan access token diperbarui bila kedaluwarsa. Portal membatasi sesi ke role `manager` serta tetap read-only. Tombol Keluar mencabut sesi pada backend.

## Ketersediaan data

Dashboard dan halaman laporan memanggil endpoint `/api/v1/manager`. Data contoh statis sudah dihapus. Endpoint metrik masih mengikuti gate TD/CR backend; halaman menampilkan status gate atau respons data langsung dari server. Beberapa halaman tanpa endpoint baca menampilkan status endpoint yang belum tersedia. Koneksi frontend tidak membuka gate backend.

SPK Prioritas Wilayah tersedia pada menu Analisis dan memakai metode SAW pada agregat pesanan berdasarkan grid 0,05 derajat dari koordinat titik jemput. Skor memakai jumlah pesanan (25%), tingkat selesai (25%), tingkat batal/tanpa Driver (20%), waktu sampai Driver menerima (15%), dan jumlah Driver unik yang melayani (15%). Hasil adalah rekomendasi baca-saja; zona bukan batas kecamatan dan waktu tunggu hanya memakai pesanan dengan status penerimaan Driver.

Akun Manager harus sudah dibuat dan aktif di database. Koneksi database runtime memerlukan pengaturan eksplisit backend (`DB_ENABLED=true` dan `ALLOW_DB_RUNTIME=true`); tanpa database, backend tidak dapat membuat sesi login.
