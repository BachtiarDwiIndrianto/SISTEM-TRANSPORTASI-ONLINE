# Penyimpanan Rating Pesanan

Rating yang dikirim pengguna tersimpan pada tabel `order_ratings`. Tabel hanya
menerima satu rating dari tiap peserta pada setiap pesanan; nilai harus 1–5.
Pesanan harus berstatus selesai dan rating hanya bisa dibuat atau diubah selama
24 jam setelah waktu selesai. Tidak ada nilai rating awal.

## Database yang sudah terpasang

Jalankan migration aditif berikut satu kali pada database yang digunakan backend:

```powershell
psql $env:DATABASE_URL -v ON_ERROR_STOP=1 -f src/db/order-ratings-migration.sql
```

Migration tidak mengubah atau menghapus pesanan dan rating yang sudah ada.
Sesudah tabel tersedia, aplikasi dapat memakai GET/POST `/orders/:orderId/ratings`.
SPK Admin membaca rata-rata rating nyata untuk pesanan dalam periode yang dipilih;
peringkat tetap ditahan bila ada kandidat tanpa rating.
