# Admin OJEK ONLINE

## Menjalankan aplikasi lokal

1. Siapkan backend dan database sesuai `BackEnd/.env.example`, lalu jalankan backend pada port `3000`.
2. Salin `.env.example` menjadi `.env` di folder ini. Atur `VITE_API_BASE_URL` bila backend berjalan di alamat lain.
3. Jalankan `npm ci` lalu `npm run dev` dari folder `FrontEnd/Admin` (Vite port `5173`).

Login Admin menggunakan `POST /api/v1/auth/sessions` dengan `clientType: ADMIN_WEB`. Sesi access/refresh token disimpan di `sessionStorage`; access token diperbarui saat backend mengembalikan 401. Tombol Keluar mencabut sesi lalu menghapus sesi browser. Backend tetap memeriksa role, client type, dan permission.

## Ketersediaan data

Halaman mengirim permintaan terautentikasi ke endpoint Admin dan menampilkan respons backend. Data contoh statis sudah dihapus. Endpoint dashboard, pengguna, driver, pesanan, pembayaran, dan laporan masih mengikuti gate TD/CR, sementara beberapa fitur belum memiliki endpoint baca. Halaman tersebut menampilkan status gate atau endpoint yang belum tersedia; koneksi frontend tidak membuka gate backend.

Kredensial Admin harus sudah dibuat dan aktif di database. Koneksi database runtime memerlukan pengaturan eksplisit backend (`DB_ENABLED=true` dan `ALLOW_DB_RUNTIME=true`); tanpa database, backend tidak dapat membuat sesi login.
