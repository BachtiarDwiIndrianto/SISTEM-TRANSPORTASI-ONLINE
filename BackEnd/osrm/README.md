# OSRM lokal untuk pilot Pulau Jawa

Setup ini menjalankan OSRM yang dikelola sendiri dengan data OpenStreetMap Pulau Jawa. Image dikunci ke OSRM v5.27.1. Data peta diunduh terpisah dan semua hasil ekstraksi tersimpan di `data/`, yang diabaikan Git.

## Persyaratan

- Docker Desktop aktif dengan Linux containers.
- Ruang disk kosong yang cukup untuk PBF 858 MB, image, dan graph hasil ekstraksi (sisakan setidaknya 20 GB).
- Koneksi internet untuk mengambil image dan data peta.

## Menyiapkan dan menjalankan

Dari PowerShell di folder proyek:

```powershell
.\BackEnd\osrm\setup-osrm.ps1
```

Script mengunduh data Pulau Jawa dari [Geofabrik](https://download.geofabrik.de/asia/indonesia/java/), membangun graph OSRM MLD, lalu memulai server hanya di `127.0.0.1:5000`.

Setelah server siap, isi konfigurasi backend:

```dotenv
MAP_PROVIDER=osrm
MAP_ROUTING_BASE_URL=http://127.0.0.1:5000
```

Uji endpoint lokal:

```text
http://127.0.0.1:5000/route/v1/driving/106.816666,-6.200000;106.827153,-6.175110?overview=false
```

Jalankan backend dari host Windows agar `127.0.0.1:5000` dapat dijangkau. Jika backend dijalankan di container lain, ganti URL dengan nama service Docker pada jaringan yang sama.

## Perbarui dan hentikan

Untuk memperbarui data peta, hentikan server, hapus file graph di `data/` (jangan hapus file PBF jika ingin menghemat unduhan), unduh PBF terbaru, lalu jalankan script lagi. Server dapat dihentikan dengan:

```powershell
docker compose -f BackEnd/osrm/docker-compose.yml down
```

Data OpenStreetMap tersedia di bawah lisensi ODbL dan memerlukan atribusi OpenStreetMap pada produk yang menggunakan datanya.
