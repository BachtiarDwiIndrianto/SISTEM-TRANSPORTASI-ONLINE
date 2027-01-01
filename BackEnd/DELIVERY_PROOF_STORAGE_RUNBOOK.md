# Runbook storage bukti Kirim

## Konfigurasi

`STORAGE_PROVIDER=local_private` menyimpan dokumen Driver dan bukti serah-terima di `LOCAL_STORAGE_DIR`. Di produksi path wajib absolut. Arahkan path tersebut ke volume privat persisten; jangan ke direktori container yang hilang saat container diganti.

`compose.yaml` memasang named volume `private-storage` ke `/var/lib/ojek-private`. Container API berjalan sebagai user non-root dan root filesystem read-only. Jangan mengganti volume ini dengan bind mount ke folder publik. Variabel password PostgreSQL dan JWT wajib diberikan melalui secret environment deployment.

Untuk beberapa instance backend, semua instance harus memasang volume privat yang sama dengan izin baca/tulis hanya untuk akun proses backend. Storage lokal pada disk masing-masing instance tidak mendukung perpindahan request antar-instance. Jangan membuka folder sebagai static/public web root.

## Backup dan pemulihan

- Sertakan volume storage pada backup terenkripsi dan batasi akses backup ke petugas yang berwenang.
- Backup database dan storage harus memiliki jadwal serta retensi yang sama. Database menyimpan `photo_ref`; file tanpa referensi DB atau referensi tanpa file harus masuk audit.
- Sebelum pemulihan, hentikan penulisan aplikasi. Pulihkan DB dan volume ke titik waktu konsisten, lalu uji pembacaan file melalui endpoint terautentikasi.
- Dengan Compose, hentikan layanan API sebelum membuat snapshot konsisten. Backup volume dapat dibuat menggunakan container sementara yang memasang `private-storage` read-only; simpan arsip terenkripsi di luar host. Pulihkan arsip ke volume bernama yang sama sebelum API dinyalakan.
- Pantau kapasitas volume, kegagalan tulis, dan umur backup. Hentikan penerimaan upload jika volume penuh atau backup melewati target yang disetujui.

## Akses dan insiden

- Endpoint bukti hanya untuk Pelanggan pemilik order, Driver yang ditugaskan, dan Admin dengan `admin.orders.read`.
- Jangan menaruh file di log, URL publik, atau ekspor laporan. Semua response file menggunakan cache privat/no-store.
- Untuk permintaan penghapusan atau sengketa, petugas mencatat order, alasan, pemohon, keputusan, waktu, dan identitas petugas. Hapus file dan referensi DB dalam prosedur terkontrol setelah kewajiban sengketa/retensi selesai; verifikasi salinan backup ikut kedaluwarsa.
- Jika foto tidak dapat dibuka, jangan menyatakan bukti lengkap. Eskalasi ke pemilik operasi, periksa keberadaan file dan referensi, pulihkan dari backup jika sah, dan catat hasilnya.

## Retensi bukti

Retensi foto adalah 90 hari. Jalankan `node src/db/cleanup-delivery-proof-retention.mjs` untuk dry-run. Job hanya menghitung foto Kirim yang melewati 90 hari dan tidak memiliki keluhan terkait. Setelah hasil diperiksa petugas, `node src/db/cleanup-delivery-proof-retention.mjs --apply` menghapus referensi DB secara transaksional, menulis audit, lalu menghapus file privat. Order dengan keluhan tetap dikecualikan.

Job belum dijadwalkan otomatis; pasang jadwal operasional setelah diuji dan tetapkan pemilik eksekusi. Penghapusan backup mengikuti siklus retensi backup yang disetujui.

## Gate sebelum pilot

Owner menetapkan retensi foto 90 hari. Jangka tahan backup, penanggung jawab sengketa/penghapusan, target pemulihan, wilayah deployment, dan storage bersama tetap perlu diputuskan. Penghapusan otomatis terjadwal belum aktif.
