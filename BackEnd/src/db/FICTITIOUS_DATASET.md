# Dataset Operasional

Seed `seed-fictitious-ecosystem.mjs` menyiapkan data operasional sistem
transportasi dengan cakupan wilayah Jakarta.

## Isi dataset

- 12 pelanggan dan 8 driver dengan akun aktif dan kendaraan.
- 6 merchant dengan 18 menu dan jam operasional.
- 3 promo untuk layanan perjalanan, makanan, dan pengiriman.
- 40 pesanan: masing-masing 10 untuk OJEK, MOBIL, FOOD, dan DELIVERY.
- Riwayat status, pembayaran, detail makanan/paket, dompet, dan
  redemption promo yang terkait ke pesanan.
- Waktu pesanan tersebar dalam 42 hari terakhir untuk mendukung ringkasan BI.

Alamat surel memakai `example.com` dan nomor telepon memakai rentang `+62800000...`.
Kata sandi akun seed adalah `OjekKota!2026`.

## Menjalankan

Pastikan skema operasional sudah diterapkan dan `BackEnd/.env` berisi
`DATABASE_URL` menuju database yang digunakan. Dari direktori `BackEnd`, jalankan:

```sh
node src/db/seed-fictitious-ecosystem.mjs
```

Seed menggunakan batch `operational-dataset-v2` dan kunci idempotensi, jadi
menjalankannya kembali akan memperbarui atau melewati data batch tersebut tanpa
menggandakan pesanan.
