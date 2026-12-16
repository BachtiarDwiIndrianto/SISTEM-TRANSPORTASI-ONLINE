# Laporan Akhir CR-001 — Revisi Dokumentasi OJEK ONLINE

**Tanggal revisi:** 6 Desember 2026  
**Cakupan:** dokumentasi proyek; tidak ada source code, database aktif, credential, atau konfigurasi rahasia yang diubah.

## 1. Ringkasan

Dokumentasi diselaraskan dengan keputusan CR-001: Ojek, Mobil, Makanan, dan Kirim adalah empat layanan resmi; Promo merupakan fitur resmi yang dikelola Admin dan ditampilkan kepada Pelanggan. Rincian operasional yang belum diputuskan tetap ditandai TBD. Identitas Pelanggan Playful & Expressive — Bold Colorful Mobility diberlakukan sebagai arahan global. Manajer tetap read-only dan SPK SAW tetap modul tersendiri.

Sebelum perubahan, salinan seluruh dokumen Markdown aktif yang direvisi disimpan pada `documentation/backups/CR-001-pre-2026-12-06/`. Tidak ada dokumen lama yang dihapus.

## 2. File direvisi

| Dokumen | Versi sebelum | Versi sesudah | Ringkasan |
|---|---:|---:|---|
| `PRD_SistemTransportasiOnline.md` (PRD kanonis; tidak ada `PRD.md`) | 1.1.4 | 1.1.0 sesuai keputusan CR-001 | Empat layanan, Promo, requirement/aturan/acceptance baru FR-25–31 dan CR001-TBD-01–11; tautan desain diperbarui ke 3.4.0. |
| `DESIGN_PELANGGAN.md` | 3.3.0 | 3.4.0 | Identitas global, empat layanan, Promo, halaman/state Makanan/Kirim/Promo, arahan visual dan navigasi. |
| `DESIGN_DRIVER.md` | 0.2 | 0.3 | Penerimaan/penyelesaian pekerjaan Makanan dan Kirim; assignment, kendaraan dan operasi tetap TBD. |
| `DESIGN_ADMIN.md` | 0.1 | 0.2 | Pengelolaan Promo, operasional layanan baru, RBAC dan audit perubahan. |
| `DESIGN_MANAGER.md` | 0.1 | 0.2 | Analisis empat layanan dan redemption bila data tersedia; prinsip read-only dipertahankan. |
| `DATABASE.md` | 0.1 | 0.2 | Proposal entitas merchant/menu, pesanan makanan, detail pengiriman, Promo/redemption, relasi/constraint/indeks; SPK SAW dipisahkan tanpa mengarang skema. |
| `API_SPECIFICATION.md` | 0.1 | 0.2 | Kontrak katalog empat layanan, katalog/pesanan Makanan, Kirim, Promo Admin/Pelanggan/Manajer, validasi, akses dan error. |
| `TECHNICAL_PLAN.md` | 0.8 | 0.9 | Arsitektur, matching, tarif/Promo, transaksi, keamanan, integrasi, fase dan dependensi diselaraskan. |
| `IMPLEMENTATION_PLAN.md` | 0.1 | 0.2 | Urutan kerja backend, Flutter, React, DB/API dan acceptance lintas modul. |

## 3. File baru atau dipulihkan

- `documentation/USE_CASE_DIAGRAM.md` — use case empat aktor utama, Promo, empat layanan, peran merchant berstatus TBD, dan SPK SAW terpisah.
- `documentation/Flowchart.md` — alur Ojek, Mobil, Makanan, Kirim, Promo, Admin, dan Driver. Sebelum pekerjaan, file tidak tersedia di working tree (tercatat sebagai penghapusan lokal dan kontennya kosong pada baseline Git); dibuat kembali berdasarkan dokumen yang ditemukan. Tidak ada konten historis yang tersedia untuk dipulihkan.
- `documentation/CHANGE_REQUEST_CR-001_FINAL_REPORT.md` — laporan ini.

## 4. Inventaris dokumen dan yang tidak ditemukan

Dokumen aktif relevan ditemukan di direktori `documentation/`: PRD kanonis bernama `PRD_SistemTransportasiOnline.md`, empat dokumen desain per peran, DATABASE, API_SPECIFICATION, TECHNICAL_PLAN, IMPLEMENTATION_PLAN, dan Flowchart. `Laporan Project.docx` diperiksa sebagai sumber historis yang relevan. Tidak ditemukan file `PRD.md` maupun Use Case Diagram terdahulu. Diagram use case dibuat sebagai file baru. README kerangka frontend tidak diperlakukan sebagai spesifikasi produk.

## 5. Daftar keputusan TBD

TBD yang dipertahankan/ditambahkan: siklus hidup dan operasi merchant/menu; tarif Makanan/Kirim; kendaraan dan matching Kirim; batas/jenis barang; komisi; pembatalan/refund/sengketa; eligibility, stacking, kuota, limit dan redemption Promo; pembayaran layanan baru; integrasi pihak ketiga; fase rilis/kriteria aktivasi. Status merchant sebagai aktor operasional juga TBD. Rincian terdapat di `PRD_SistemTransportasiOnline.md` register CR001-TBD-01–11 dan register TBD tiap dokumen.

Keputusan lama yang tidak diubah antara lain Tunai untuk Ojek/Mobil dan pembayaran non-tunai yang belum aktif, status order selesai terpisah dari status lunas, serta gate lama untuk fitur lain. SPK SAW tetap modul terpisah untuk pemilihan Driver/Pelanggan terbaik.

## 6. Verifikasi dokumentasi

- Seluruh 11 dokumen aktif/baru di atas dibaca ulang dari disk setelah revisi; UTF-8 dapat dibaca dan tidak ada file kosong pada daftar tersebut.
- Versi dan tanggal revisi diperiksa: PRD 1.1.0, desain Pelanggan 3.4.0, dan dokumen lain dinaikkan menurut konvensi yang ditemukan.
- Palet Pelanggan diperiksa: `#008A10`, `#00AA13`, `#C7F36B`, `#FFD166`, `#FF786B`, `#69C9F0`, `#FFF8E9`, `#FFFFFF`, `#1F1F1F`, serta Rubik dan arahan Playful & Expressive terdapat dalam dokumen desain global.
- Requirement baru FR-25–31 dan acceptance AC-P16–19, AC-D12/13, AC-A12/14, AC-M09/10, AC-I08 tercantum. ID FR lama dipertahankan pada matriks traceability.
- Nama/kode layanan OJEK, MOBIL, FOOD, DELIVERY selaras pada tambahan CR-001 PRD, database, API, desain dan diagram. Entitas usulan DB dirujuk kontrak API; status proposal/TBD dinyatakan.
- Flowchart dan Use Case memuat empat layanan serta Promo dan peran Admin/Driver/Manajer. Manajer tetap read-only. SPK SAW dipisahkan dari proses order.
- Source code dan database aktif tidak disentuh. Tidak ada migrasi atau operasi tulis eksternal yang dilakukan.

## 7. Temuan yang belum terselesaikan

1. Beberapa bagian historis/matriks baseline dalam dokumen panjang (terutama kontrak API lama dan matriks rekonsiliasi `TECHNICAL_PLAN.md`) masih memuat asumsi MVP lama Ojek/Mobil. Addendum CR-001 menambahkan kontrak dan mengoreksi sebagian pernyataan; bagian-bagian tersebut perlu rekonsiliasi baris demi baris sebelum dokumen menjadi baseline implementasi. Karena itu dokumen belum boleh diperlakukan sebagai spesifikasi implementasi final yang telah disahkan.
2. Fase rilis, aturan operasional Makanan/Kirim, payment, Promo, merchant dan kebijakan terkait tetap TBD sebagaimana daftar di atas; desain kontrak yang mengandalkan keputusan tersebut belum merupakan keputusan bisnis.
3. Tidak ditemukan skema historis yang memadai untuk input, bobot, periode, hasil, serta hak akses SPK SAW. Tabel maupun endpoint SAW tidak diada-adakan.
4. File Flowchart historis tidak tersedia untuk perbandingan; diagram baru disusun berdasarkan sumber yang ditemukan.
5. Tidak ada `PRD.md`; dokumen kanonis yang ditemukan adalah `PRD_SistemTransportasiOnline.md`.

**Status:** revisi dokumentasi CR-001 telah diterapkan pada file di atas dan diverifikasi dibaca ulang. Konsistensi menyeluruh telah ditingkatkan, tetapi temuan pada bagian 7 masih memerlukan keputusan/rekonsiliasi lanjutan; laporan ini tidak menyatakan spesifikasi produk telah final atau siap implementasi tanpa gate tersebut.
