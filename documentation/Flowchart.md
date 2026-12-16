# Flowchart ? Sistem Transportasi Online

> **Addendum Design Freeze Final (9 Desember 2026):** catatan lima walkthrough lintas aplikasi dan batas validasinya tercantum pada [Design Freeze Final](DESIGN_FREEZE_FINAL.md). Cakupan fitur dan screen mengikuti [Master Feature List Final](MASTER_FEATURE_LIST_FINAL.md) dan [Feature-to-Screen Matrix Final](FEATURE_TO_SCREEN_MATRIX_FINAL.md). Flow ini tidak mengesahkan aturan yang masih TBD atau integrasi pembayaran.

**Versi:** 1.0.0 (CR-001)  
**Tanggal revisi:** 6 Desember 2026  
**Status:** Diagram proses rancangan; fase rilis, aturan operasi yang belum disepakati, dan integrasi ditandai TBD.

Sumber normatif: PRD_SistemTransportasiOnline.md v1.2.0, TECHNICAL_PLAN.md v0.9, DATABASE.md v0.2, API_SPECIFICATION.md v0.2. Empat layanan resmi adalah Ojek, Mobil, Makanan, dan Kirim. Promo resmi. Diagram tidak mengunci fase rilis.

## Alur Ojek dan Mobil

```mermaid
flowchart TD
  A[Pelanggan masuk] --> B[Tentukan pickup dan tujuan]
  B --> C[Pilih Ojek atau Mobil]
  C --> D[Backend validasi lokasi dan quote]
  D --> E{Quote tersedia dan valid?}
  E -- Tidak --> E1[Tampilkan unavailable/error; jangan buat order]
  E -- Ya --> F[Tampilkan rincian dan Tunai sesuai keputusan lama]
  F --> G[Pelanggan konfirmasi]
  G --> H[Backend buat order idempoten]
  H --> I[Matching Driver sesuai service dan kendaraan]
  I --> J{Driver menerima?}
  J -- Tidak/timeout --> K[Backend lanjutkan aturan pencarian yang disetujui]
  K --> L{Kandidat tersedia?}
  L -- Tidak --> M[Status no-driver dan pemulihan]
  L -- Ya --> I
  J -- Ya --> N[Driver menuju pickup]
  N --> O[Pickup dan perjalanan sesuai state machine]
  O --> P[Backend menetapkan total dari aturan yang disetujui]
  P --> Q[Status perjalanan selesai]
  Q --> R[Status pembayaran dicatat terpisah]
  R --> S[Riwayat dan transaksi]
```

Keputusan payment tunai Ojek/Mobil dipertahankan; konfirmasi lunas tetap tunduk pada TD-14. Tarif/matching/status mengikuti gate yang masih berlaku.

## Alur Makanan

```mermaid
flowchart TD
  A[Pelanggan membuka Makanan] --> B[Backend memuat merchant/menu yang tersedia]
  B --> C{Katalog dan harga siap?}
  C -- Tidak --> C1[Tampilkan data belum tersedia; order tidak dibuat]
  C -- Ya --> D[Pelanggan memilih item dan jumlah]
  D --> E[Masukkan/konfirmasi alamat antar]
  E --> F[Backend menghitung quote dan memvalidasi Promo]
  F --> G{Rule merchant, harga, Promo dan pembayaran siap?}
  G -- Tidak --> G1[Blok konfirmasi; tampilkan alasan yang tersedia]
  G -- Ya --> H[Pelanggan meninjau total server]
  H --> I[Pelanggan konfirmasi dengan idempotency key]
  I --> J[Backend membuat order Makanan]
  J --> K[Proses penerimaan/penyiapan merchant ? TBD]
  K --> L[Matching dan assignment Driver ? aturan TBD]
  L --> M[Penjemputan, pengantaran dan status dari backend]
  M --> N[Order selesai dan transaksi dicatat]
  N --> O[Promo redemption dicatat bila valid]
```

Aktivitas merchant, split order, tarif, biaya, metode pembayaran, assignment, status, pembatalan/refund dan fase rilis TBD. Diagram menunjukkan gerbang keputusan, bukan menyetujui satu kebijakan merchant.

## Alur Kirim

```mermaid
flowchart TD
  A[Pelanggan membuka Kirim] --> B[Masukkan pickup dan dropoff]
  B --> C[Masukkan detail barang sesuai field yang disahkan]
  C --> D[Backend validasi jenis barang, area, quote dan vehicle policy]
  D --> E{Semua policy dan quote tersedia?}
  E -- Tidak --> E1[Tolak aman; jelaskan policy/data belum tersedia]
  E -- Ya --> F[Tampilkan quote server dan Promo yang valid]
  F --> G[Pelanggan konfirmasi dengan idempotency key]
  G --> H[Backend membuat order DELIVERY]
  H --> I[Matching hanya dengan capability yang disetujui]
  I --> J{Driver ditugaskan?}
  J -- Tidak --> K[Backend menerapkan aturan no-driver yang disetujui]
  J -- Ya --> L[Pickup dan status kiriman dari backend]
  L --> M[Dropoff/bukti serah terima mengikuti kebijakan ? TBD]
  M --> N[Order selesai; transaksi dan redemption dicatat]
```

Jenis kendaraan, batas barang, tarif, kontak, proof-of-delivery, pembatalan/refund, metode pembayaran, matching dan fase rilis TBD.

## Alur pengelolaan dan penggunaan Promo

```mermaid
flowchart TD
  A[Admin berizin membuka Promo] --> B[Isi periode dan ketentuan penggunaan]
  B --> C[Isi rule Promo yang telah disetujui]
  C --> D{Rule, permission dan periode valid?}
  D -- Tidak --> E[Simpan sebagai draft hanya jika model draft disetujui]
  D -- Ya --> F[Publikasi/aktivasi sesuai permission]
  F --> G[Tulis audit log sebelum/sesudah]
  G --> H[Promo tampil kepada Pelanggan]
  H --> I[Pelanggan memilih Promo pada transaksi]
  I --> J[Backend validasi service, quote, periode, rule dan kuota]
  J --> K{Layak?}
  K -- Tidak --> L[Kembalikan reasonCode; order mengikuti pilihan Pelanggan]
  K -- Ya --> M[Order, diskon dan redemption dicatat atomik]
  M --> N[Manager membaca agregat bila data tersedia]
```

Jenis diskon, kuota, stacking, batas penggunaan, periode spesifik, eligibility, expiry, reservasi, refund/reversal dan fase aktivasi Promo TBD. Admin mengelola; Manajer read-only.

## Alur Admin dan Driver

```mermaid
flowchart LR
  subgraph ADMIN[Website Admin ? React]
    A1[Verifikasi Driver]
    A2[Monitor order Ojek/Mobil/Makanan/Kirim]
    A3[Kelola Promo dan audit perubahan]
    A4[Lihat merchant/menu; operasi tulis sesuai keputusan]
  end
  subgraph DRIVER[Aplikasi Driver ? Flutter]
    D1[Atur availability]
    D2[Terima offer berdasarkan capability server]
    D3[Terima/tolak offer]
    D4[Perbarui status yang diizinkan]
    D5[Riwayat dan pendapatan dari server]
  end
  API[Backend: RBAC, matching, pricing, orders, payments, audit]
  D1 --> API
  API --> D2
  D2 --> D3
  D3 --> API
  API --> D4
  D4 --> API
  API --> A2
  A1 --> API
  A3 --> API
  A4 --> API
  API --> D5
```

Admin tidak mengelola order tanpa permission. Driver hanya melihat assignment miliknya dan detail sesuai role. Merchant app tidak diasumsikan. Status merchant/operasi Makanan/Kirim TBD.

## SPK SAW

SPK SAW merupakan modul tersendiri untuk pemilihan Driver dan Pelanggan terbaik. Modul ini tidak menjadi bagian dari order matching atau Promo. Kriteria, bobot, sumber data, periode, akses dan hasil tetap mengikuti spesifikasi SAW yang telah disetujui; bila belum ditemukan/ditetapkan, tandai TBD.

## Traceability CR-001

| Requirement PRD | Alur pada dokumen |
|---|---|
| FR-25 / AC-P16 | Katalog empat layanan dan semua alur layanan |
| FR-26 / AC-P17, AC-D12 | Alur Makanan; Alur Admin dan Driver |
| FR-27 / AC-P18, AC-D13 | Alur Kirim; Alur Admin dan Driver |
| FR-28 / AC-P19, AC-A12, AC-I08 | Alur pengelolaan/penggunaan Promo |
| FR-29 / AC-M09 | Alur Admin/Driver dan laporan Manajer |
| FR-30 / AC-M10 | Alur Promo, agregat redemption Manajer |
| FR-31 / AC-A14 | Bagian SPK SAW; tidak digabung dengan order |

## Riwayat revisi

| Versi | Tanggal | Perubahan |
|---|---|---|
| 1.0.0 | 6 Desember 2026 | Memulihkan Flowchart.md yang tidak tersedia di working tree dan menambahkan alur empat layanan, Promo, Admin, Driver, serta batas TBD. |

