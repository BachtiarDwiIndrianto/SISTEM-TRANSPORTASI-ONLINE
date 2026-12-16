# Laporan Rekonsiliasi CR-001 — Tahap 2

**Tanggal:** 6 Desember 2026  
**Status:** Rekonsiliasi dokumentasi selesai; dokumen tetap berstatus draft dan keputusan bisnis TBD belum disahkan.  
**Backup pra-edit:** `documentation/backups/CR-001-tahap2-pre-20261206_181815/` (11 dokumen yang diaudit dan laporan CR-001 sebelum rekonsiliasi).

## 1. Temuan yang diselesaikan

- Kontrak API lama yang membatasi katalog, order Admin, dan laporan Manajer ke OJEK/MOBIL telah diselaraskan dengan scope resmi OJEK, MOBIL, FOOD, DELIVERY dan Promo.
- Perbedaan kontrak lama dan CR-001 kini dibatasi per layanan: endpoint ride lama tetap kompatibel untuk Ojek/Mobil; alur FOOD/DELIVERY/Promo merujuk rancangan CR-001 yang Proposed/gated. Aturan Tunai Ojek/Mobil, penolakan non-tunai yang telah ditetapkan, `COMPLETED` terpisah dari `PAID`, autentikasi, ownership, authorization, error envelope dan idempotensi tetap dipertahankan sesuai kontrak lama.
- Technical Plan membedakan keputusan yang sudah ditetapkan, rancangan teknis Proposed, dan keputusan bisnis TBD; matching, merchant, quote/tarif, Promo, pembayaran, pembatalan/refund, notifikasi, pelaporan dan integrasi tidak diberi aturan operasional baru.
- Ketentuan lama pada PRD dan dokumen desain yang membatasi katalog/penggunaan ke Ojek/Mobil atau menyatakan Makanan/Kirim/Promo di luar scope telah diperbaiki. Kontrak spesifik Ojek/Mobil yang masih kompatibel tetap dipertahankan.
- PRD dinaikkan dari 1.1.4 ke **1.2.0**. Ini kenaikan minor karena CR-001 menambah fitur/scope dan requirement; 1.1.4 tetap dicatat sebagai baseline historis. Alasan dan riwayat dicatat pada changelog PRD.
- Traceability FR-25…31 terhadap use case, flowchart, desain, database, API, acceptance criteria dan rencana implementasi ditambahkan/diselaraskan. ID lama dipertahankan.
- SPK SAW tetap modul terpisah. Tidak dibuat skema, endpoint, bobot, kriteria, atau mekanisme penilaian baru; informasi yang belum ditemukan tetap TBD.

## 2. Bagian dokumen yang diubah

- `API_SPECIFICATION.md`: inventaris endpoint lama ditandai baseline 19 modul/54 endpoint; indeks kontrak terpadu empat layanan; scope, request/response, validasi, error dan hak akses diperjelas per layanan; katalog dan query filter empat kode; order legacy dipisahkan dari rancangan Makanan/Kirim/Promo; ringkasan Manajer dan traceability diperbarui.
- `TECHNICAL_PLAN.md`: referensi PRD aktif, matriks kebutuhan/fase, section CR-001, arsitektur domain, matching, transaksi/harga/Promo, payment, notifikasi, pembatalan/refund, database/integrasi, status keputusan dan register TBD diperbarui.
- `PRD_SistemTransportasiOnline.md`: versi 1.2.0 dan changelog; katalog, ringkasan laporan, alur lama, requirement/AC CR-001 dan TBD diselaraskan.
- `IMPLEMENTATION_PLAN.md`: baseline dan versi referensi diperbarui; status gate dan matriks traceability FR-25…31 ditambahkan.
- `DATABASE.md`: batas katalog empat layanan dan penggunaan Promo diluruskan; proposal/tabel baru tetap Proposed/TBD; traceability CR-001 dan batas SPK SAW ditegaskan.
- `DESIGN_PELANGGAN.md`, `DESIGN_DRIVER.md`, `DESIGN_ADMIN.md`, `DESIGN_MANAGER.md`: batasan scope/availability, kontrak lama vs usulan, filter layanan, izin, dan versi referensi lintas dokumen diselaraskan.
- `Flowchart.md` dan `USE_CASE_DIAGRAM.md`: versi sumber PRD dan traceability FR-25…31 diperbarui; layanan baru tetap memakai gate dan SPK SAW terpisah.

## 3. Versi final dokumen yang diaudit

| Dokumen | Versi/status setelah rekonsiliasi |
|---|---|
| `PRD_SistemTransportasiOnline.md` | **1.2.0**, Draft untuk validasi produk |
| `DESIGN_PELANGGAN.md` | **3.4.0**, Draft desain |
| `DESIGN_DRIVER.md` | **0.3**, Draft CR-001 |
| `DESIGN_ADMIN.md` | **0.2**, Draft CR-001 |
| `DESIGN_MANAGER.md` | **0.2**, Draft CR-001 |
| `DATABASE.md` | **0.2**, rancangan; belum disahkan/diterapkan |
| `API_SPECIFICATION.md` | **0.2**, spesifikasi draft; endpoint Proposed tidak aktif |
| `TECHNICAL_PLAN.md` | **0.9**, rencana teknis |
| `IMPLEMENTATION_PLAN.md` | **0.2**, rencana implementasi; tidak ada status pekerjaan yang dianggap selesai |
| `Flowchart.md` | **1.0.0**, artefak flow CR-001 |
| `USE_CASE_DIAGRAM.md` | **1.0.0**, artefak use case CR-001 |

## 4. Hasil traceability

Requirement `PRD_S:FR-25…31` dan AC terkait dipetakan dalam Implementation Plan dan direferensikan silang pada Flowchart, Use Case, PRD, desain, DB, API, serta Technical Plan. Ringkasannya:

| Requirement | Use Case / Flow | UI/UX | Database / API | Acceptance / Implementasi |
|---|---|---|---|---|
| FR-25 katalog | UC1/12/15; katalog | Pelanggan dan area layanan aktor lain | `services`; `EP-PRC-001` | AC-P16; Implementation Plan §9.5 |
| FR-26 Makanan | UC3/7/13/17; flow Makanan | Pelanggan, Driver gated, Admin/Manajer sesuai izin | entitas merchant/menu/order Proposed; endpoint CAT/FOD Proposed | AC-P17/D12; TBD bisnis dan implementasi tercatat |
| FR-27 Kirim | UC4/7–9/17; flow Kirim | Pelanggan/Driver gated, Admin/Manajer sesuai izin | `shipment_details` Proposed; endpoint DEL Proposed | AC-P18/D13; TBD bisnis dan implementasi tercatat |
| FR-28 Promo | UC5/11/17; flow kelola/gunakan Promo | Pelanggan, Admin; Manajer read-only | `promos`, ledger redemption Proposed; kontrak Bagian P | AC-A12/P19/I08; TBD-07/08/10 |
| FR-29 laporan layanan | UC14–16; flow laporan | Manajer read-only | data order/payment/services; `EP-MGR-001/002` | AC-M09; bergantung KPI/sumber yang disetujui |
| FR-30 laporan redemption | UC16/17; flow Promo/laporan | Manajer read-only | ledger redemption Proposed; API agregat Proposed | AC-M10; gated sampai data/definisi tersedia |
| FR-31 SPK SAW | UC18; flow/modul tersendiri | Role mengikuti sumber SAW yang disetujui | Tidak menambahkan skema | AC-A14; kriteria, bobot, periode dan akses mengikuti sumber lama atau TBD |

Requirement FR-01…24 dan acceptance lama tidak dihapus. FR baru memakai nomor lanjutan dan namespace `PRD_S:`; ID dari sumber `LP:`, `PRD1:` dan `DP:` tetap bernamespace agar tidak terjadi tabrakan.

## 5. Konflik yang masih tersisa

**Tidak ditemukan konflik normatif yang diketahui** antara 11 dokumen pada scope empat layanan, Promo, hak akses Manajer read-only, atau pemisahan status order/payment setelah pemeriksaan silang pascarevisi.

Catatan historis pada kontrak khusus Ojek/Mobil tetap ada, tetapi kini dinyatakan sebagai aturan legacy yang hanya berlaku pada layanan/alur tersebut. Itu tidak membatasi scope katalog empat layanan. `PRD.md` v1.0 disebut pada beberapa crosswalk sebagai referensi sekunder; file tersebut tidak ditemukan pada workspace saat audit, sehingga bukan sumber aktif dan tidak menjadi blocker rekonsiliasi.

## 6. Daftar TBD

- Fase rilis, availability dan kriteria aktivasi masing-masing layanan/Promo.
- Siklus hidup merchant, onboarding, tanggung jawab merchant, ketersediaan katalog/menu dan interaksi order.
- Harga/quote Makanan dan tarif/quote Kirim; biaya, snapshot dan masa berlaku quote.
- Kendaraan/capability Driver untuk FOOD/DELIVERY, matching Kirim, radius, serta jenis/ukuran/berat/nilai dan barang terlarang.
- Komisi/pembagian hasil per layanan.
- State khusus order/merchant, pembatalan, biaya, refund, sengketa dan reversal per layanan.
- Eligibility, stacking, kuota, limit, periode, reservasi, expiry serta interaksi Promo dengan order/payment/refund.
- Metode dan lifecycle pembayaran FOOD/DELIVERY serta integrasi pembayaran.
- Integrasi merchant, peta/routing/geocoding, notifikasi eksternal dan penyedia pihak ketiga.
- Permission granular dan kontrak CRUD Admin untuk layanan/tarif/merchant; kontrak endpoint/schema baru berstatus Proposed sampai disetujui.
- KPI/periode/zona waktu dan definisi data laporan yang masih terkait `TD-23`.
- SPK SAW: spesifikasi historis terperinci, kriteria, bobot, sumber data, periode, hak akses, persetujuan dan retensi. Tidak ada endpoint atau skema yang diasumsikan.

TBD di atas adalah keputusan bisnis/teknis yang belum tersedia, bukan konflik yang disamarkan. Detail desain yang bergantung padanya tetap gated.

## 7. Pemeriksaan ulang

- Seluruh 11 dokumen dalam tabel versi dibaca ulang atau diperiksa silang kembali setelah edit; referensi versi aktif dan traceability diperiksa dengan pencarian lintas dokumen.
- Pemeriksaan istilah larangan lama untuk Makanan/Kirim/Promo dilakukan di PRD, desain empat aktor, DB, API, Technical/Implementation Plan, Flowchart dan Use Case. Tidak ditemukan larangan normatif aktif; referensi yang tersisa merupakan aturan khusus kontrak Ojek/Mobil atau catatan sejarah.
- Nomor versi PRD, changelog, referensi aktif dan status baseline 1.1.4 historis diperiksa.
- SPK SAW diperiksa pada PRD, Use Case, Flowchart, desain Admin/Manajer, DB, API, Technical Plan dan Implementation Plan; tidak ditemukan endpoint/schema/bobot baru yang dibuat.
- Backup dibuat sebelum perubahan pada path di atas. Tidak ada source code, database aktif, credential, konfigurasi rahasia atau dokumen historis yang diubah/dihapus. Tidak ada migrasi dijalankan.
- Tidak menjalankan test/build karena perubahan hanya dokumentasi.

## 8. Kelayakan sebagai sumber Google Stitch

Dokumentasi **layak menjadi sumber acuan untuk desain konseptual Google Stitch** dengan status availability, empty/error/loading state dan alur gated yang dijelaskan. Untuk Makanan, Kirim, Promo, merchant, quote, payment dan refund, Stitch harus memakai placeholder/state yang mengungkap TBD dan tidak boleh menciptakan harga, aturan operasional, merchant, kendaraan, endpoint, permission atau transisi status yang belum disahkan. Dokumen tetap draft dan belum menjadi spesifikasi implementasi/operasi final.
