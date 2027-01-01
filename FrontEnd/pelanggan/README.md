# Aplikasi Pelanggan

Aplikasi Flutter untuk alur pelanggan pada sistem transportasi online. Kode aplikasi berada di `lib/`, dikelompokkan berdasarkan fondasi bersama dan fitur.

## Struktur

- `lib/core/` — konfigurasi, jaringan, navigasi, state sesi, tema, dan widget bersama.
- `lib/features/` — autentikasi, beranda, perjalanan, pesan antar, pembayaran, promo, aktivitas, akun, bantuan, dan notifikasi.
- `test/` — pengujian widget dan alur fitur pelanggan.
- `android/`, `ios/`, `web/`, `windows/`, `linux/`, `macos/` — proyek runner Flutter tiap platform.

## Menjalankan

Salin `dart_defines.example.json` menjadi `dart_defines.json`, sesuaikan alamat API, lalu jalankan:

```sh
flutter pub get
flutter run --dart-define-from-file=dart_defines.json
```

Contoh konfigurasi memakai `http://localhost:3000/api/v1`, sesuai untuk Chrome/web/desktop di komputer yang sama. Android Emulator perlu `http://10.0.2.2:3000/api/v1`, sedangkan ponsel fisik perlu `http://<IP-LAN-komputer>:3000/api/v1` saat berada di Wi-Fi yang sama. Backend harus sedang berjalan dan menerima koneksi dari perangkat. Jika URL diubah, hentikan proses Flutter yang lama lalu jalankan ulang agar nilai `--dart-define` ikut dikompilasi. Kunci konfigurasi adalah `API_BASE_URL` dan `APP_ENV`.

## Status integrasi

Peta pemesanan memakai OpenStreetMap. Backend menghitung jarak dan geometri rute dengan OSRM; detail pesanan menampilkan posisi driver terbaru saat pesanan aktif. Tidak diperlukan Google Maps API key. Peta menyertakan atribusi OpenStreetMap dan cache tile lokal bawaan `flutter_map`.
