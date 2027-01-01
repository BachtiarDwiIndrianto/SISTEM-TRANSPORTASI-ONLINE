# Aplikasi Driver

Aplikasi Flutter untuk alur mitra driver pada sistem transportasi online. Kode aplikasi berada di `lib/`, dikelompokkan berdasarkan fondasi bersama dan fitur.

## Struktur

- `lib/core/` : konfigurasi, jaringan, navigasi, tema, dan widget bersama.
- `lib/features/` : autentikasi, onboarding, beranda, penawaran dan perjalanan, riwayat, pendapatan, akun, dan notifikasi.
- `test/` : pengujian widget dan alur fitur driver.

## Menjalankan

1. Pastikan server `BackEnd` sudah berjalan dan terhubung ke Supabase (`DB_ENABLED=true`, `ALLOW_DB_RUNTIME=true`, `DATABASE_URL` terisi).
2. Salin `dart_defines.example.json` menjadi `dart_defines.json`, sesuaikan `API_BASE_URL` (`http://localhost:3000/api/v1` untuk web/desktop atau `http://10.0.2.2:3000/api/v1` untuk emulator Android).
3. Jalankan:

```sh
flutter pub get
flutter run --dart-define-from-file=dart_defines.json
```

Nilai konfigurasi juga dapat diberikan lewat `--dart-define`. Kunci yang dibaca aplikasi saat ini adalah `API_BASE_URL` dan `APP_ENV`.

## Peta dan lokasi perjalanan

Peta driver memakai OpenStreetMap dan menampilkan pin jemput/tujuan serta garis rute dari backend. GPS dikirim ke backend selama layar pesanan aktif. Tidak diperlukan Google Maps API key; atribusi OpenStreetMap dan cache tile lokal disediakan oleh `flutter_map`.
