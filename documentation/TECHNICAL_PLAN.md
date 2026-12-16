# TECHNICAL_PLAN.md — Sistem Transportasi Online

## 1. Informasi Dokumen

| Atribut | Nilai |
|---|---|
| Nama proyek | Sistem Transportasi Online |
| Versi dokumen | 0.9 (CR-001) |
| Tanggal revisi | 6 Desember 2026 |
| Status | Draft revisi v0.9 untuk ditinjau; baseline acceptance kerja dipilih, sementara keputusan bisnis/operasional lain tetap menjadi gate sebelum fitur terkait dirilis. |
| Tujuan | Menerjemahkan keputusan pemilik proyek, `Laporan Project.docx` sebagai sumber utama kebutuhan, kedua dokumen PRD turunan, dan `DESIGN_PELANGGAN.md` menjadi pedoman teknis yang akurat tanpa mengubah atau mengarang keputusan bisnis |

Dokumen ini bukan persetujuan implementasi produksi dan bukan izin untuk mengaktifkan keputusan berstatus `Proposed` atau `TBD`. Backend Node.js + Express + MySQL menjadi sumber kebenaran tunggal untuk validasi, tarif, status pesanan, status pembayaran, hak akses, dan pencatatan transaksi. Implementasi aplikasi belum berjalan dan belum diuji.

File kanonis untuk revisi berikutnya adalah `documentation/TECHNICAL_PLAN.md`; audit workspace hanya menemukan satu salinan file ini di luar folder dependensi.

### Riwayat revisi

| Versi | Tanggal | Perubahan |
|---|---|---|
| 0.1 | 3 Desember 2026 | Draft awal berdasarkan sumber proyek yang tersedia. |
| 0.2 | 3 Desember 2026 | Audit hierarki sumber; perjelas relasi data, state machine dan permission endpoint, keamanan sesi/data, traceability FR/NFR, kriteria selesai fase, konflik antar-PRD, dan daftar keputusan yang menunggu persetujuan. |
| 0.3 | 3 Desember 2026 | Koreksi traceability FR/NFR agar mengikuti isi literal `Laporan Project.docx`; pisahkan konflik ID PRD, tegaskan alias nama dokumen, lengkapi urutan registrasi Driver, validasi estimasi order, event kedatangan, dan batas rancangan FR-22. |
| 0.4 | 3 Desember 2026 | Audit menyeluruh v0.3 terhadap seluruh dokumen sumber: hilangkan pencampuran D-ID antar-dokumen dengan namespace eksplisit (`PRD_S:D-xx`, `DP:D-xx`, `PRD1:TBD-xxx`), tambahkan matriks rekonsiliasi lengkap FR & NFR (termasuk `LP:FR-17`, `LP:FR-05` vs `PRD_S`, `PRD_S:FR-20` vs `AC-P11`, `PRD1:FR-001..029`), lengkapi atribut/indeks 12 tabel laporan (termasuk `dropoff_lat` pada `orders`) & tabel `Proposed` (`order_offers`, `otp_challenges`, `user_sessions`, `notifications`, `support_configs`), lengkapi celah REST API (`GET /support/config`, akses dokumen privat Admin, placeholder `TBD` konfirmasi Tunai), perjelas status terpisah `TD-34` (MVP nonaktif `Confirmed`, Fase 2 `TBD`), tegaskan gate keputusan `TD-14`, `TD-21`, & `TD-31`, serta tambahkan crosswalk penuh D-ID/TBD-ID dan daftar keputusan. |
| 0.5 | 4 Desember 2026 | Audit konsistensi v0.4: verifikasi `dropoff_lat` dan status TD-34, cocokkan crosswalk keputusan terhadap sumber PRD/desain, tetapkan satu file kanonis, serta koreksi nama paket Manager dan lockfile. |
| 0.6 | 4 Desember 2026 | Tambahkan matriks permission awal per endpoint/aksi dengan semua izin belum disetujui tetap deny/TBD; lengkapi matriks pembatalan per status, perilaku lokasi Driver latar/offline/izin ditolak, pemilihan/verifikasi kendaraan aktif, dan checklist definisi KPI; tegaskan TD-31 tetap gate pemilik dan tidak diputuskan lewat asumsi. |
| 0.7 | 4 Desember 2026 | Catat pilihan pemilik atas `PRD_SistemTransportasiOnline.md` v1.1.4 sebagai baseline acceptance; pertahankan ID literal `LP:` untuk traceability dan `PRD.md` v1.0 sebagai referensi sekunder; tutup gate pemilihan TD-31 tanpa menutup keputusan TBD lain. |
| 0.8 | 4 Desember 2026 | Tambahkan crosswalk endpoint ke FR/AC/fase/status rilis `PRD_S`; pisahkan uji keluhan dari Bantuan; bedakan selesai prototipe/pengembangan dari kesiapan rilis operasional; tegaskan TD-14/TD-15 sebagai release gate finansial; dan ubah crosswalk keputusan menjadi pemetaan kerja yang masih perlu diverifikasi. |

---

## 2. Referensi dan Prioritas Dokumentasi

| Referensi | Versi/status aktual di repository | Fungsi, konvensi namespace, dan batas penggunaan |
|---|---|---|
| `AGENTS.md` | Aturan repository; antislop | Aturan kerja agent. Tidak menetapkan kebutuhan bisnis. |
| Arahan CR-001 | 6 Desember 2026 | Empat layanan Ojek/Mobil/Makanan/Kirim; Promo resmi; identitas Pelanggan Playful & Expressive; empat aplikasi; Manajer read-only. Fase layanan TBD. Tunai Ojek/Mobil dipertahankan. |
| `documentation/Laporan Project.docx` | Laporan akademik bertanggal 12 November 2026 (`1.309.430` bytes) | **Sumber utama kebutuhan sistem** (`LP:FR-01`…`LP:FR-24`, `LP:NFR-01`…`LP:NFR-13`, proses bisnis, 11 skenario alternatif, 5 aktor, arsitektur 3-tier, dan 12 tabel konseptual). Pemilik mengonfirmasi isinya sama dengan nama berkas `REVISI_SISTEM_INFORMASI_v2(10).docx`. |
| `REVISI_SISTEM_INFORMASI_v2(10).docx` | **Tidak ditemukan** sebagai file fisik di repository | **Keterbatasan audit:** karena berkas fisik tidak tersedia di workspace, isi file tersebut tidak dapat diverifikasi langsung terhadap `documentation/Laporan Project.docx`; dokumen ini mengikuti konfirmasi pemilik bahwa keduanya merujuk dokumen yang sama. |
| `PRD.md` | `v1.0`, Draft untuk validasi produk, 3 Desember 2026 (`80.118` bytes) | PRD turunan berstruktur `PRD1:FR-001`…`FR-029`, `PRD1:NFR-001`…`NFR-016`, `PRD1:BR-001`…`BR-020`, `PRD1:TBD-001`…`TBD-020`, serta pembagian `Fase 0–4`. Referensi sekunder; bukan baseline acceptance dan makna ID tidak boleh disamakan dengan namespace `LP:` atau `PRD_S:`. |
| `documentation/PRD_SistemTransportasiOnline.md` (`PRD_S`) | `v1.2.0`, Draft untuk validasi produk, 6 Desember 2026 | PRD kanonis dengan requirement lama dipertahankan dan `FR-25..31`/AC CR-001 ditambahkan; empat layanan dan Promo resmi, fase rilis tetap TBD. Rentang ID sumber yang bertabrakan tetap dibedakan dengan namespace. |
| `documentation/DESIGN_PELANGGAN.md` (`DP`) | `v3.4.0` | Otoritatif untuk identitas visual bersama dan UI/UX Pelanggan, termasuk Register Keputusan `DP:D-01`…`DP:D-21`. Penomoran DP berbeda makna dari `PRD_S:D-*`; tidak boleh dicampur. |
| `DESIGN_DRIVER.md` (v0.3), `DESIGN_ADMIN.md` (v0.2), `DESIGN_MANAGER.md` (v0.2), `DATABASE.md` (v0.2), `API_SPECIFICATION.md` (v0.2) | Tersedia di `documentation/` | Dokumen tersedia sebagai rancangan; Proposed/TBD dan status persetujuan tetap berlaku. |
| `BackEnd/package.json` | Ada; hanya dependency `"express": "^5.3.0"` | Menunjukkan kondisi awal kerangka backend; belum ada source code modul, migrasi, atau pengujian. |
| `FrontEnd/pelanggan/pubspec.yaml`, `FrontEnd/driver/pubspec.yaml` | Ada; template Flutter, Dart SDK `^3.13.7` | Kerangka aplikasi Flutter awal; dependency peta, HTTP, dan state management belum ditetapkan. |
| `FrontEnd/Admin/package.json`, `FrontEnd/Manager/package.json` | React `^19.3.1`, Vite `^8.3.6` | Dua proyek web terpisah. Nama paket Manager adalah `transportasi-manager` dan harus tetap tersinkron dengan `package-lock.json`. |

### Konvensi Namespace ID Sumber (Wajib di Seluruh Dokumen)

Untuk mencegah pencampuran ID dari dokumen yang memiliki penomoran bertabrakan, seluruh referensi wajib memakai prefiks sumber berikut:
- `LP:FR-01…24`, `LP:NFR-01…13` → `documentation/Laporan Project.docx`.
- `PRD_S:FR-01…31`, `PRD_S:NFR-01…13`, `PRD_S:D-01…25`, `PRD_S:AC-*` → `documentation/PRD_SistemTransportasiOnline.md` v1.2.0.
- `PRD1:FR-001…029`, `PRD1:NFR-001…016`, `PRD1:BR-001…020`, `PRD1:TBD-001…020` → `PRD.md` v1.0.
- `DP:D-01…21` → `documentation/DESIGN_PELANGGAN.md` v3.4.0.
- `TD-01…37` → Technical Decision Register pada §22 dokumen ini.

### Prioritas Bila Terjadi Konflik Antar-Sumber

1. **Arahan eksplisit pemilik proyek** menetapkan empat aplikasi, satu backend, empat layanan resmi, Tunai/QRIS/E-Wallet eksternal pascalayanan, timeout digital lima menit, retry/fallback Tunai, dan Admin ≠ Manager. Catatan lama non-tunai tidak aktif adalah pra-Final Lock dan superseded untuk scope produk; status TD-34 tercatat terpisah.
2. **`documentation/Laporan Project.docx`** adalah acuan kebutuhan sumber, proses bisnis, dan 12 entitas data konseptual; literal `LP:FR-01…24` dan `LP:NFR-01…13` dipertahankan untuk traceability. Batas MVP lama yang mengecualikan layanan Makanan/Kirim/Promo disupersesi CR-001 untuk scope produk; fase rilis dan aturan operasi tetap TBD.
3. **Baseline acceptance:** working baseline awal PRD v1.1.4 (4 Desember 2026, `TD-31`) diperbarui CR-001 menjadi v1.2.0. Status draft/TBD tidak berubah. `PRD.md` v1.0 hanya referensi sekunder jika artefaknya tersedia.
4. **`documentation/DESIGN_PELANGGAN.md` v3.4.0** mengikat identitas visual bersama dan UI/UX Pelanggan; bukan otoritas kebijakan backend atau aplikasi lain.
5. **`TECHNICAL_PLAN.md` v0.9** ini adalah rancangan teknis turunan; seluruh bagian berstatus `Proposed` atau `TBD` tetap menunggu persetujuan pihak berwenang.

### Konflik dan Ketidakjelasan Sumber yang Teridentifikasi

1. **Crosswalk ID antar-PRD:** PRD aktif v1.2.0 (`FR-01…31`) meneruskan PRD v1.1.4 pra-CR-001 (`FR-01…24`, fase historis `0, 1A–1E, 2`); `PRD.md` v1.0 (`FR-001…029`, `Fase 0–4`) hanya referensi sekunder. Perbedaan semantik ID terhadap `Laporan Project.docx` tetap dicatat; traceability mempertahankan ID literal `LP:` dan namespace pada crosswalk §17.
2. **Tabrakan penomoran `D-xx` antara `PRD_S` dan `DESIGN_PELANGGAN.md`:** `DP:D-01…21` dan `PRD_S:D-01…25` memiliki arti berbeda untuk hampir semua nomor mulai `D-03` ke atas (mis. Peta adalah `PRD_S:D-03` vs `DP:D-05`; Identitas/OTP adalah `PRD_S:D-07` vs `DP:D-16`; Bantuan adalah `PRD_S:D-06/D-10` vs `DP:D-14/D-19`; Pembatalan adalah `PRD_S:D-09` vs `DP:D-17`). Pada v0.3, kedua rangkaian ID ini tercampur; v0.4 memisahkannya secara eksplisit.
3. **Cakupan layanan (`LP:FR-06`):** `Laporan Project.docx` mencantumkan ojek, mobil, pengantaran makanan, dan pengiriman barang (Bab I–V), meski Bab VI menyarankan MVP angkutan penumpang dulu. Arahan pemilik, `PRD_S`, `PRD1`, dan `DP` mencatat batas awal yang kini disupersesi CR-001: empat layanan resmi, fase rilis TBD.
4. **Pembayaran (`LP:FR-16/17`):** Final Lock menetapkan Tunai, QRIS dan E-Wallet eksternal pascalayanan, timeout digital lima menit, retry dan fallback Tunai. Provider, webhook, max retry, idempotensi dan konfirmasi Tunai tetap teknis terbuka; mockup bukan integrasi. TD-34 masih tercatat konflik dan tidak mengubah keputusan produk.
5. **Keluhan (`LP:FR-20`) vs Bantuan (`PRD_S:AC-P11`):** Definisi `LP:FR-20` adalah pengajuan keluhan Pelanggan dan tindak lanjut Admin. `PRD_S:FR-20` menyatakan pencatatan keluhan, tetapi baris pemetaannya mencantumkan `AC-P11`, yang secara literal menguji akses Bantuan selama pesanan aktif, serta `AC-A07` untuk penanganan keluhan Admin. `DESIGN_PELANGGAN.md` mencakup HelpSheet, bukan formulir keluhan. Jangan anggap `AC-P11` sebagai bukti penerimaan keluhan; pemetaan penerimaan pengajuan keluhan memerlukan validasi pemilik (`TD-21`). Cakupan Driver tetap keputusan terpisah (`PRD_S:D-24`). |
6. **Kewenangan Manajer:** Manager tidak melakukan mutasi/approval operasional. Kebijakan Phase 6F-A memperbolehkan unduhan salinan CSV bersyarat jika data tersedia, sumber sah, permission mengizinkan, dan gate terpenuhi. TD-23/29 tetap mengatur definisi data dan permission teknis; tidak ada ekspor aktif tanpa implementasi/validasi.
7. **Target NFR yang berbeda antar-sumber:** `LP:NFR-02` = update lokasi `3–5 detik` (diikuti `PRD1:NFR-002`); `PRD_S:NFR-02` = kapasitas `1.000 pengguna` (`PRD_S:D-22` TBD). `LP:NFR-10` dan `PRD1:NFR-010` = backup terjadwal tanpa frekuensi; `PRD_S:NFR-10` = backup otomatis harian. `LP:NFR-09` menyebut Android & iOS; arahan pemilik dan `DP` menetapkan Android untuk Fase 1 (`iOS` TBD).
8. **Skenario alternatif Laporan Bab III:** Skenario #7 (penggantian Driver di tengah perjalanan) dan #10 (perubahan tujuan di tengah perjalanan) tercantum di Laporan, tetapi belum disetujui pada aturan status/API (`DP:D-21` default tidak ada UI perubahan tujuan; `PRD1:TBD-015`). Catatan editorial: Bab III `Laporan Project.docx` memiliki pengulangan paragraf pemantauan/penyelesaian/pembayaran, yang tidak memengaruhi makna kebutuhan.
9. **Integrasi & parameter bisnis yang masih terbuka:** provider OTP, biaya/kontrak, legal/privacy dan konfigurasi produksi (policy konseptual identitas/OTP serta sesi/recovery disetujui Revision 9; gate TD-08/09 tetap BLOCKED); rumus tarif (`PRD_S:D-25`), komisi/pendapatan (`PRD_S:D-17`), notifikasi (`PRD_S:D-19`), aturan matching/timeout/kedatangan (`PRD_S:D-13/D-23`), pembatalan (`PRD_S:D-09`/`DP:D-17`), retensi dan siklus lokasi Driver (`PRD_S:D-20`, `TD-28`, `TD-37`), pemilihan/verifikasi kendaraan aktif (`TD-36`), cakupan FR-22 (`PRD_S:D-21`).

---

## 3. Gambaran Arsitektur Sistem

Sistem memakai arsitektur klien-server tiga lapis (`Laporan Project.docx` Bab V) yang terdiri dari empat aplikasi klien terpisah, satu backend REST API bersama, satu basis data MySQL, serta adapter ke layanan eksternal. Tidak ada koneksi langsung dari klien mana pun ke MySQL.

```mermaid
flowchart LR
  C["Aplikasi Pelanggan (Flutter / Android)"] -->|HTTPS + REST/JSON| API["Backend Bersama (Node.js + Express - Modular Monolith: Proposed)"]
  D["Aplikasi Driver (Flutter / Android)"] -->|HTTPS + REST/JSON| API
  A["Website Admin (React Web)"] -->|HTTPS + REST/JSON| API
  M["Website Manajer (React Web - Laporan)"] -->|HTTPS + REST/JSON| API
  API --> DB[("MySQL - Data Operasional & Laporan")]
  API --> MAP["Provider Peta / Rute / ETA (TBD: PRD_S:D-03 / DP:D-05)"]
  API --> OTP["OTP provider belum dipilih (policy kanal di Revision 9)"]
  API --> NOTIF["Provider Notifikasi (TBD: PRD_S:D-19)"]
  API -. "Fase 2 jika disetujui (PRD_S:D-01)" .-> PAY["Payment Gateway (Non-aktif di MVP)"]
```

- **Satu backend, empat klien:** Keempat aplikasi memanggil `/api/v1` (prefix `Proposed`) pada backend yang sama agar aturan domain, validasi, tarif, status pesanan, dan pencatatan transaksi konsisten (`TD-02`, `PRD_S:AC-I01`).
- **Pemisahan Admin dan Manajer:** Berbagi backend tidak berarti berbagi otorisasi atau aplikasi. Admin dan Manajer memiliki aplikasi web terpisah (`FrontEnd/Admin` dan `FrontEnd/Manager`), namespace endpoint terpisah, dan permission matrix terpisah (`TD-10`, `TD-29`).
- **Protokol komunikasi:** REST/JSON melalui HTTPS adalah kontrak utama. Pembaruan lokasi dan status real-time dapat memakai polling REST terkontrol sebagai fallback awal atau WebSocket/SSE setelah evaluasi teknis (`TD-06`, masih `TBD`).

---

## 4. Teknologi yang Digunakan

| Area | Teknologi / Pendekatan | Status dan Batasan |
|---|---|---|
| Aplikasi Pelanggan | Flutter (Android Fase 1; Material 3, Bahasa Indonesia) | Ditetapkan arahan pemilik & `DESIGN_PELANGGAN.md`. Template awal ada di `FrontEnd/pelanggan/` (Dart SDK `^3.13.7`). Dukungan iOS tetap `TBD` (`TD-20`). |
| Aplikasi Driver | Flutter (Android Fase 1) | Ditetapkan arahan pemilik. Template awal ada di `FrontEnd/driver/` (Dart SDK `^3.13.7`). `DESIGN_DRIVER.md` v0.3 tersedia sebagai draft; paket `design_system` bersama (`DP:D-11`) berstatus `Proposed/TBD`. |
| Website Admin | React Web (Vite) | Proyek ada di `FrontEnd/Admin/` (`react ^19.3.1`, `vite ^8.3.6`). `DESIGN_ADMIN.md` v0.2 tersedia sebagai draft; pustaka komponen UI belum ditetapkan (`TBD`). |
| Website Manajer | React Web (Vite), terpisah dari Admin | Proyek ada di `FrontEnd/Manager/` (`react ^19.3.1`, `vite ^8.3.6`). Metadata paket `transportasi-manager` tersinkron dengan lockfile. Read-only secara default; `DESIGN_MANAGER.md` v0.2 tersedia sebagai draft. |
| Backend | Node.js + Express | `BackEnd/package.json` mencantumkan `express ^5.3.0`. Versi Node.js LTS, ORM/query builder, validator, dan logger belum dikunci (`TD-17`). |
| Database | MySQL | Ditetapkan `Laporan Project.docx` & arahan pemilik. Versi MySQL, engine InnoDB, charset `utf8mb4`, dan tool migrasi belum dikunci (`TD-17`). |
| Protokol API | REST/JSON melalui HTTPS | Ditetapkan sumber; prefix `/api/v1` dan konvensi envelope berstatus `Proposed` (`TD-05`). |
| Peta & Routing | Adapter internal backend + `AppMapView` / `MapMarker` di mobile | Provider final `TBD` (`PRD_S:D-03`, `DP:D-05`, `TD-07`). API key server disimpan di backend; atribusi peta wajib terlihat (`PRD1:NFR-016`, `DP §24.8`). |
| OTP | Adapter `OtpProvider` (rekomendasi pola) | Policy identitas, kanal konseptual dan batas OTP disetujui Revision 9. Provider aktual, legal/privacy, biaya/kontrak, kredensial, dan konfigurasi produksi masih OPEN/TBD; integrasi tidak aktif (`TD-08`). |
| Notifikasi | Abstraksi layanan notifikasi (in-app vs push/SMS) | Provider (mis. FCM) dan pemetaan kanal per peristiwa `TBD` (`PRD_S:D-19`, `TD-18`). |
| Pembayaran | Tunai aktif di MVP | Payment gateway / Midtrans tidak aktif di MVP dan ditunda ke Fase 2 (`PRD_S:D-01`, `DP:D-01`, `TD-03`, `TD-34`). |
| Lokasi | GPS perangkat + API backend | Izin kontekstual, fallback input manual; interval, retensi, dan background service Driver `TBD` (`PRD_S:D-20`, `TD-28`). |

---

## 5. Struktur Direktori Proyek

Struktur tingkat atas berikut mencerminkan direktori aktual yang sudah ada di repository. Penamaan dan kapitalisasi folder aktual **tidak diubah**. Struktur internal di dalam `BackEnd/src/` berstatus **Proposed**.

```text
C:\SISTEM TRANSPORTASI ONLINE\
├── BackEnd/                          # Satu REST API server bersama (Express + MySQL)
│   ├── package.json                  # Aktual: baru berisi dependency express ^5.3.0
│   └── src/                          # [Proposed] Struktur modul internal backend
│       ├── config/                   # [Proposed] Env validation & konfigurasi
│       ├── middlewares/              # [Proposed] Request ID, auth, RBAC, validasi, rate limit, error
│       ├── modules/                  # [Proposed] Modul domain (auth, drivers, orders, dll.)
│       ├── integrations/             # [Proposed] Adapter Map, OTP, Notifikasi, (Future) Payment
│       ├── db/                       # [Proposed] Koneksi MySQL, transaksi, migrasi
│       └── tests/                    # [Proposed] Unit, integration, contract tests
├── FrontEnd/
│   ├── pelanggan/                    # Aplikasi Flutter Pelanggan (path aktual)
│   ├── driver/                       # Aplikasi Flutter Driver (path aktual)
│   ├── Admin/                        # Website React Admin (path aktual)
│   └── Manager/                      # Website React Manajer (path aktual)
└── documentation/                    # Dokumen analisis, PRD, desain, dan rencana teknis
    ├── Laporan Project.docx
    ├── DESIGN_PELANGGAN.md
    ├── PRD_SistemTransportasiOnline.md
    └── TECHNICAL_PLAN.md
```

*(Catatan: di root repository juga terdapat `PRD.md` v1.0 serta file aturan repository `AGENTS.md`/`GEMINI.md`.)*

---

## 6. Arsitektur Backend

**Pendekatan yang diusulkan (`TD-04`, Proposed):** *Modular monolith* pada satu aplikasi Express. Pilihan ini selaras dengan saran `Laporan Project.docx` Bab V untuk tahap awal agar transaksi basis data dan aturan domain tetap konsisten tanpa kompleksitas jaringan antar-layanan mikro. Pemisahan modul seperti *location tracking* atau *payment* hanya dipertimbangkan bila skala beban membuktikan kebutuhan tersebut.

### Pembagian Modul Internal (Proposed)

| Modul | Tanggung Jawab Utama | Sumber Kebutuhan |
|---|---|---|
| `auth` | Registrasi dasar, challenge OTP, login, sesi/token, reset kredensial, logout | `LP:FR-01, 02, 05`; `PRD_S:D-07, D-08` |
| `customers` | Profil Pelanggan & manajemen data diri dasar | `LP:FR-01`; `PRD_S:§6.1.E` |
| `drivers` | Profil Driver, kendaraan, unggah dokumen privat, status verifikasi, ketersediaan Online/Offline | `LP:FR-03, 04`; `PRD_S:§6.2` |
| LP:FR-06 | Pilih Ojek, Mobil, Makanan, Kirim sesuai laporan; CR-001 menetapkan empat layanan resmi. | Katalog empat code; fase rilis TBD. | Scope selaras; rilis TBD. |
| `orders-matching` | Pembuatan order idempoten, matching driver terdekat (`Haversine`/ranking `TBD`), penawaran atomik, timer/timeout kandidat, transisi status & pembatalan | `LP:FR-09..12, 14, 15`; `PRD_S:D-09, D-13, D-23` |
| `tracking` | Penerimaan update GPS Driver, validasi freshness/assignment, distribusi posisi order aktif | `LP:FR-13`; `LP:NFR-02`; `PRD_S:D-20` |
| `payments` | Catatan Tunai/QRIS/E-Wallet eksternal pascalayanan, state terpisah dari order; attempt/webhook belum dirancang final | `LP:FR-16, 17`; Final Lock; `TD-14/16/17/34` |
| `earnings` | Perhitungan komisi & pendapatan Driver setelah formula disahkan | `LP:FR-18`; `PRD_S:D-17` |
| `support-config` | Konfigurasi saluran Bantuan & nomor darurat (`PRD1:FR-010`, `PRD_S:AC-P11`, `DP:D-19`); Bantuan bukan pengajuan keluhan | `PRD1:FR-010`; `PRD_S:AC-P11`; `PRD_S:D-06, D-10`; `DP:D-19` |
| `complaints` | Intake pengaduan Customer/Driver dan tindak lanjut Admin (scope final); Bantuan terpisah | `LP:FR-20`; `PRD_S:AC-A07`; `TD-16/21/22/29` |
| `admin-ops` | Verifikasi dokumen, monitoring order/transaksi, master data berizin, antrean tinjauan FR-22 (bila disetujui `PRD_S:D-21`), audit log | `LP:FR-04, 20..23`; `PRD_S:D-16, D-21` |
| `manager-reports` | Query/agregasi laporan terotorisasi; tidak ada mutasi Manager. Ekspor CSV bersyarat sesuai kebijakan Phase 6F-A dan `TD-23/29`. | `LP:FR-23`; `MANAGER_CSV_EXPORT_POLICY.md`; `TD-23/29` untuk KPI/permission data |
| `notifications` | Dispatcher notifikasi in-app dan adapter push/SMS | `LP:FR-24`; `PRD_S:D-19` |

### Alur Pemrosesan Request & Konkurensi

- **Pipeline middleware:** `Request/Correlation ID` → `Security headers & CORS allowlist` → `Body parser + payload limit` → `Rate limiter` → `Authentication (JWT/Session)` → `RBAC & Ownership/Assignment Guard` → `Schema Validation` → `Controller (thin HTTP adapter)` → `Service (aturan bisnis & transaksi)` → `Repository (SQL parameterized)` → `Centralized Error Mapper & Structured Logger`.
- **Integritas transaksional & antrean (`LP:NFR-07`, `LP:FR-10..12`):**
  - Klaim tawaran Driver (`accept`) dan pembuatan order idempoten wajib berjalan dalam transaksi MySQL dengan constraint unik atau conditional update (`WHERE status = ... AND version = ...`).
  - Mekanisme timeout tawaran Driver (`FR-12`) dan beban jam sibuk (`LP:NFR-07`) memerlukan pekerja latar/penjadwal (*in-process worker/queue* ringan pada tahap awal, atau queue terpisah bila skala membutuhkan — keputusan implementasi menunggu parameter timeout `PRD_S:D-13/D-23`).

---

## 7. Rancangan Database

Rancangan basis data bertumpu pada **12 tabel konseptual** di `Laporan Project.docx` Tabel 5.3 (dinormalisasi hingga 3NF). Tabel tambahan yang berasal dari kebutuhan PRD atau kebutuhan teknis diberi label **`Proposed`** dan **tidak** dianggap sudah disahkan sebelum artefak `DATABASE.md` disetujui.

- **Aturan tipe data umum (Proposed/TBD sebelum DDL final):** Gunakan `BIGINT UNSIGNED` atau `CHAR(36)` (UUID) secara konsisten untuk seluruh PK/FK; simpan nilai uang (`tarif`, `jumlah`, `komisi_perusahaan`, `pendapatan_driver`, `cancellation_fee`) dengan `DECIMAL(12,2)` atau unit minor `BIGINT` (Rupiah) — **dilarang** memakai `FLOAT`/`DOUBLE`; gunakan `DECIMAL(10,7)` untuk `latitude`/`longitude` dan `DATETIME(3)` UTC untuk seluruh timestamp.

### 7.1 Tabel Inti dari `Laporan Project.docx` (12 Entitas Wajib)

| Tabel (Laporan) | Atribut Utama pada Laporan Project | Relasi & Kardinalitas | Catatan Audit, Indeks, & Penyesuaian `Proposed` / `TBD` |
|---|---|---|---|
| `users` | `id (PK)`, `nama`, `no_hp`, `email`, `password_hash`, `jenis_kelamin`, `role`, `status_akun`, `created_at` | `1 : 0..1` ke `drivers`; `1 : N` ke `orders` (customer); `1 : N` ke `complaints` (pelapor & penangan); `1 : N` ke `driver_documents` (pemeriksa) | Policy konseptual Revision 9 mewajibkan nomor HP, email dan password; OTP untuk empat role. Registrasi publik hanya customer/driver. Nullability fisik tetap TD-16/17 gated; model role tetap `TBD` (`TD-26`). |
| `drivers` | Atribut identitas/status/lokasi; candidate rating summary tidak final | Relasi konseptual ke users, vehicles, locations, orders | Rating dua arah opsional final; agregat summary/field hanya kandidat. **Proposed:** last_location_updated_at dan mekanisme kendaraan aktif tetap TD-36. |
| `vehicles` | `id (PK)`, `driver_id (FK)`, `jenis_kendaraan`, `merek_model`, `plat_nomor`, `no_stnk` | `N : 1` ke `drivers` | **Celah laporan:** 1 Driver dapat memiliki banyak kendaraan, tetapi laporan belum mencatat bagaimana kendaraan dipilih/diaktifkan atau diverifikasi. Kolom `service_id`, `is_active`, dan `verification_status` hanyalah kandidat `Proposed`/`TBD`; `DATABASE.md` harus memilih model dan invariant (tepat satu kendaraan aktif bila diperlukan, milik Driver tersebut, cocok layanan, dan status verifikasi yang disetujui) setelah `TD-36`. |
| `driver_documents` | `id (PK)`, `driver_id (FK)`, `jenis_dokumen`, `nomor_dokumen (terenkripsi)`, `file_url`, `status_verifikasi`, `catatan_admin`, `diverifikasi_oleh (FK -> users)` | `N : 1` ke `drivers`; `N : 1` ke `users` (Admin) | `nomor_dokumen` wajib terenkripsi (`LP:NFR-04`). **Keamanan kritis:** kolom `file_url` dari laporan **tidak boleh** menyimpan URL publik; perlakukan sebagai *private object key* / referensi storage internal (`TD-27`). **Proposed:** tambah `verified_at` dan `document_version` (untuk unggah ulang saat ditolak). |
| `services` | `id (PK)`, `nama_layanan`, `tarif_dasar`, `tarif_per_km`, `tarif_per_menit`, `status_aktif` | `1 : N` ke `orders` | Empat layanan resmi tersedia pada katalog; fase aktif dan parameter tarif di tabel ini menunggu formula final `PRD_S:D-25`. |
| promos | Satu entitas Promo dengan periode/ketentuan; redemption dan eligibility TBD | orders/redemptions menurut stacking yang belum diputuskan | Resmi CR-001; tidak dinonaktifkan sebagai scope. |
| `orders` | `id (PK)`, `customer_id (FK)`, `driver_id (FK, nullable)`, `service_id (FK)`, `promo_id (FK, nullable)`, alamat & koordinat jemput (`pickup_address`, `pickup_lat`, `pickup_lng`), alamat & koordinat tujuan (`dropoff_address`, `dropoff_lat`, `dropoff_lng`), `jarak_km`, `estimasi_menit`, `tarif`, `status_pesanan`, `waktu_pesan`, `waktu_selesai` | `N : 1` ke `users` (Pelanggan), `drivers` (opsional), `services`, `promos` (opsional); `1 : 1` ke `payments`; `1 : 0..1` ke `driver_earnings`, `ratings`; `1 : N` ke `driver_locations`, `complaints` | **Indeks wajib Laporan Project:** `(status_pesanan, waktu_pesan)`. Backend wajib memvalidasi `users.role = customer`. **Proposed:** `idempotency_key (UNIQUE per customer)` untuk `PRD1:NFR-015`/`BR-008`, `vehicle_id (FK, nullable)`, `version` (optimistic lock), `cancelled_by`, `cancellation_reason`, `cancellation_fee` (`DP:D-17`/`PRD_S:D-09`), `estimate_ref`/`pricing_snapshot_json`. |
| `driver_locations` | `id (PK)`, `driver_id (FK)`, `order_id (FK, nullable)`, `latitude`, `longitude`, `waktu_catat` | `N : 1` ke `drivers`; `N : 0..1` ke `orders` | **Indeks wajib Laporan Project:** `(driver_id, waktu_catat)` dan `(order_id, waktu_catat)`. **Proposed:** `accuracy_m`, `heading_deg` (diperlukan `DP §24.1` untuk rotasi ikon kendaraan). Kebijakan retensi/arsip berkala `TBD` (`PRD_S:D-20`, `TD-28`). |
| `payments` | `id (PK)`, `order_id (FK, UNIQUE)`, `metode_pembayaran`, `jumlah`, `status_pembayaran`, `id_transaksi_gateway`, `waktu_bayar` | `1 : 1` dengan `orders` (sesuai laporan) | Untuk MVP Tunai, `metode_pembayaran = 'CASH'` dan `id_transaksi_gateway = NULL`. Status pembayaran terpisah dari `orders.status_pesanan`. Jika kelak non-tunai memerlukan retry/multi-attempt (`LP:FR-17`), perlu keputusan apakah `payments` tetap `1:1` atau ditambah tabel log transaksi gateway (`TBD`). |
| `driver_earnings` | `id (PK)`, `order_id (FK, UNIQUE)`, `driver_id (FK)`, `komisi_perusahaan`, `pendapatan_driver` | `0..1 : 1` ke `orders`; `N : 1` ke `drivers` | Tidak diisi angka final/simulasi sebelum formula, pembulatan, dan waktu pengakuan disahkan lewat `PRD_S:D-17` (`TD-15`). |
| `ratings` | Candidate dua arah: order, rater, ratee, role/direction, score, optional note dan timestamp (field belum disahkan) | Cardinality dan visibility belum diputuskan | Opsional; tidak completion gate. Model lama satu rating/order superseded; schema gate TD-16/21. |
| `complaints` | Candidate categories: order, reporter (Customer/Driver), category, description, status, Admin handler, resolution, timestamps; field list not schema final | Order/reporter/reviewer relationships conceptual | Reporter scope final; acceptance, retention and permissions remain TD-16/21/22/29. |

### 7.2 Tabel Pendukung yang Diusulkan (`Proposed` — Belum Disahkan Laporan)

| Tabel Usulan | Alasan Kebutuhan Sumber | Status & Ketergantungan |
|---|---|---|
| `order_offers` (`Proposed`) | Diperlukan oleh `LP:FR-11`, `LP:FR-12`, `PRD_S:§12.3` untuk mencatat tawaran per Driver (`PENDING`, `ACCEPTED`, `REJECTED`, `EXPIRED`), mencegah tawaran ulang ke Driver yang sudah menolak, dan menangani timeout/race condition. | `Proposed`; bergantung `PRD_S:D-13, D-23` (`TD-12`). |
| `order_status_history` (`Proposed`) | Diperlukan untuk jejak audit transisi status (`old_status`, `new_status`, `actor_id`, `actor_role`, `source`, `created_at`) sesuai `PRD1:§9.3` & `PRD_S:§10`. Tidak menggantikan `orders.status_pesanan`. | `Proposed` (`TD-16`). |
| `audit_logs` (`Proposed`) | Tercantum di `PRD1:§10.2` dan `PRD_S:§10` untuk memenuhi `LP:NFR-12` (verifikasi Driver, perubahan tarif/izin, tindak lanjut keluhan, akses sensitif). Harus dilindungi agar append-only. | `Proposed` (`TD-16`). |
| `otp_challenges` & `user_sessions` (`Proposed`) | Diperlukan oleh `LP:FR-02, 05` dan `PRD_S:D-07, D-08` untuk expiry OTP, batas percobaan salah, resend throttle, refresh token rotation, dan session revocation (dapat berupa tabel MySQL atau store in-memory/Redis). | `Proposed` (`TD-08`, `TD-09`). |
| `notifications` (`Proposed`) | Menyimpan daftar notifikasi in-app (`GET /notifications`) sesuai `LP:FR-24` dan `PRD_S:D-19` (pemisahan in-app vs push/SMS). | `Proposed`; bergantung `PRD_S:D-19` (`TD-18`). |
| `support_configs` (`Proposed`) | Menyimpan saluran dukungan dan nomor darurat tanpa hardcode sesuai `PRD1:FR-010`, `DP:§24.5`, dan `DP:D-19`. | `Proposed`; bergantung `PRD_S:D-06, D-10` (`TD-22`). |
| `service_pricing_versions` / `manager_reports` (`Proposed`) | Opsional: histori perubahan tarif bila `audit_logs` + snapshot `orders` tidak cukup, dan materialisasi agregasi laporan Manajer hanya jika query/view langsung terbukti lambat. | `Proposed` (`TD-11`, `TD-23`). |

### 7.3 ERD Konseptual (12 Entitas Laporan Project)

```mermaid
erDiagram
  USERS ||--o| DRIVERS : memiliki
  DRIVERS ||--o{ VEHICLES : menggunakan
  DRIVERS ||--o{ DRIVER_DOCUMENTS : mengunggah
  USERS ||--o{ DRIVER_DOCUMENTS : memverifikasi
  USERS ||--o{ ORDERS : memesan
  DRIVERS o|--o{ ORDERS : melayani
  SERVICES ||--o{ ORDERS : dipilih
  PROMOS o|--o{ ORDERS : opsional
  ORDERS ||--o{ DRIVER_LOCATIONS : memiliki_titik
  DRIVERS ||--o{ DRIVER_LOCATIONS : mengirim
  ORDERS ||--|| PAYMENTS : memiliki_konseptual
  ORDERS ||--o| DRIVER_EARNINGS : menghasilkan_kondisional
  ORDERS ||--o| RATINGS : dinilai_kondisional
  ORDERS ||--o{ COMPLAINTS : terkait
  USERS ||--o{ COMPLAINTS : melapor
```

---

## 8. Rancangan REST API

Seluruh URL di bawah adalah rancangan teknis berbasis kebutuhan sistem (`prefix /api/v1` berstatus `Proposed`) dan **bukan kontrak final** hingga `API_SPECIFICATION.md` disahkan.

### 8.1 Konvensi Umum, Validasi, dan Error Handling API

- **Transport & Format:** HTTPS wajib; `Content-Type: application/json` (kecuali upload dokumen multipart/presigned).
- **Amplop Respons Konsisten (Proposed):**
  - Sukses tunggal: `{ "data": { ... }, "meta": { "requestId": "..." } }`
  - Sukses daftar (pagination): `{ "data": [ ... ], "meta": { "page": 1, "limit": 20, "total": 100, "requestId": "..." } }`
  - Error: `{ "error": { "code": "ERROR_CODE", "message": "Pesan aman Bahasa Indonesia", "details": [...] }, "requestId": "..." }` (tanpa stack trace / PII).
- **Idempotensi & Concurrency:** Mutasi pembuatan order (`POST /orders`) wajib menyertakan header `Idempotency-Key`; mutasi status perjalanan/verifikasi memakai version check atau transisi bersyarat agar race menghasilkan `409 Conflict`.
- **Mapping HTTP Status Standar:** `200 OK`, `201 Created`, `400 Bad Request` (format/JSON rusak), `401 Unauthorized` (sesi tidak valid/expired), `403 Forbidden` (role/permission/ownership/Driver belum terverifikasi), `404 Not Found`, `409 Conflict` (duplikat, tawaran sudah diambil, transisi state tidak valid), `422 Unprocessable Entity` (validasi domain seperti jemput=tujuan atau di luar area), `429 Too Many Requests` (rate limit OTP/login/estimasi), `500 Internal Server Error`, `503 Service Unavailable` (provider peta/OTP gagal sementara).

### 8.2 Daftar Endpoint per Domain (Membedakan Kebutuhan vs Usulan Teknis)

Label `Kebutuhan MVP` pada kolom klasifikasi menandai keterlacakan kebutuhan sumber, bukan bukti bahwa fase, prioritas, acceptance, atau kesiapan operasional sudah lulus. Pemetaan endpoint ke FR/AC, fase, dan status rilis baseline `PRD_S` diringkas pada §8.3. Jika `PRD_S` tidak memberi pemetaan langsung, fase/prioritas tidak disimpulkan dari label di tabel ini.

| Domain | Method & URL (`/api/v1/...`) | Keterlacakan sumber / jenis kebutuhan (bukan gate rilis) | Aktor & Hak Akses | Ringkasan Request, Response, & Validasi |
|---|---|---|---|---|
| Auth | `POST /auth/registrations` | Kebutuhan MVP (`LP:FR-01`) | Publik tanpa sesi; hanya `customer` atau `driver` | Req: identitas + data minimum. Tolak eksplisit bila mengirim `role=admin`/`manager`. Memicu challenge OTP (`PRD_S:D-07`). |
| Auth | `POST /auth/otp/verify` | Kebutuhan MVP (`LP:FR-02`) | Pemilik challenge; pre-auth/sesi sesuai `PRD_S:D-07` | Req: `challengeId`, `code`. Validasi expiry & batas percobaan (`422`/`429`). Pesan generik tanpa membocorkan status terdaftar. |
| Auth | `POST /auth/otp/resend` | Kebutuhan MVP (`LP:FR-02`) | Pemilik challenge | Req: `challengeId`. Rate limit & cooldown resend (`429` + `retryAfterSeconds`). |
| Auth | `POST /auth/sessions` | Kebutuhan MVP (`LP:FR-05`) | Publik; akun aktif semua role yang sah | Req: kredensial sesuai `PRD_S:D-07`. Lockout sementara bila gagal berulang (`429`). Tidak ada registrasi Admin/Manajer. |
| Auth | `POST /auth/sessions/refresh` | Usulan Teknis (`Proposed`, `TD-09`) | Pemilik refresh token valid | Rotasi refresh token; aktif hanya jika strategi JWT refresh disetujui (`PRD_S:D-08`). |
| Auth | `POST /auth/password-reset/requests` | Kebutuhan MVP (`LP:FR-05`, Alt #3) | Publik; rate-limited | Req: identitas terdaftar. Respons selalu generik (`200`) agar tidak memicu enumerasi akun. |
| Auth | `POST /auth/password-reset/confirmations` | Kebutuhan MVP (`LP:FR-05`, Alt #3) | Pemilik challenge pemulihan valid | Req: `challengeId`, kredensial baru. Revoke sesi lama sesuai kebijakan `PRD_S:D-08`. |
| Auth | `DELETE /auth/sessions/current` | Kebutuhan MVP (`LP:FR-05`) | Semua role terautentikasi | Revoke sesi pemanggil (`204`/`200`). |
| Pelanggan | `GET /customers/me` | Kebutuhan MVP (`LP:FR-01`) | Pelanggan (`ownership = me`) | Res: profil aman Pelanggan (`nama`, `no_hp`/`email`, `jenis_kelamin`). |
| Pelanggan | `PATCH /customers/me` | Kebutuhan Kondisional (`PRD_S:D-11`) | Pelanggan (`ownership = me`) | Allowlist field editable (`DP:D-20`/`PRD_S:D-11`); blokir mutasi `role`/`status_akun`. |
| Driver | `POST /drivers/registrations` | Kebutuhan MVP (`LP:FR-01, 03`) | Akun bertipe `driver` | Melengkapi profil `drivers` setelah akun dasar; 1 akun = 1 profil `drivers`. |
| Driver | `GET /drivers/me` | Kebutuhan MVP (`LP:FR-03`) | Driver (`ownership = me`) | Res: profil, `status_verifikasi`, `status_ketersediaan`, kendaraan. Boleh diakses walau belum `APPROVED`. |
| Driver | `PATCH /drivers/me/availability` | Kebutuhan MVP (`PRD_S:AC-D04`) | Driver terverifikasi (`APPROVED`) | Req: `ONLINE`/`OFFLINE` + `vehicleId` (bila >1 kendaraan; mekanisme pemilihan masih `Proposed`). Server memeriksa kepemilikan dan kecocokan layanan; syarat verifikasi kendaraan dan penyimpanan pilihan menunggu `TD-36`. Tolak (`403`/`409`) jika Driver belum disetujui atau sedang dalam order aktif. |
| Kendaraan | `POST /drivers/me/vehicles` | Kebutuhan MVP (`LP:FR-03`) | Driver (`ownership = me`) | Req: `jenis_kendaraan` (Ojek/Mobil), `merek_model`, `plat_nomor`, `no_stnk`. Pendaftaran tidak otomatis membuat kendaraan terverifikasi/aktif; kriteria tersebut `TBD` (`TD-36`). |
| Kendaraan | `GET /drivers/me/vehicles` | Kebutuhan MVP (`LP:FR-03`) | Driver (`ownership = me`) | Daftar kendaraan milik Driver sendiri. |
| Verifikasi | `POST /drivers/me/documents` | Kebutuhan MVP (`LP:FR-03`) | Driver (`ownership = me`) | Unggah atau unggah ulang dokumen (`KTP`, `SIM`, `STNK`) setelah ditolak (`LP` Alt #2). Validasi MIME/ukuran; simpan privat tanpa URL publik. |
| Verifikasi | `GET /drivers/me/verification` | Kebutuhan MVP (`LP:FR-04`) | Driver (`ownership = me`) | Res: `status_verifikasi` + `catatan_admin` bila ditolak. |
| Verifikasi | `GET /admin/driver-verifications` | Kebutuhan MVP (`LP:FR-04`) | Admin berizin (`admin.driver_verification.read`: Proposed) | Daftar antrean Driver/dokumen menunggu pemeriksaan; filter status & pagination. |
| Verifikasi | `GET /admin/driver-verifications/{id}/documents/{docId}/file` | Usulan Teknis (`Proposed`, celah v0.3) | Admin berizin verifikasi | Mengirim stream file privat atau signed URL berumur sangat pendek; setiap akses dicatat ke audit log (`LP:NFR-12`). |
| Verifikasi | `POST /admin/driver-verifications/{id}/decision` | Kebutuhan MVP (`LP:FR-04`) | Admin berizin (`admin.driver_verification.decide`: Proposed); **bukan Manajer** | Req: `decision` (`APPROVED`/`REJECTED`), `reason` (wajib saat `REJECTED`). Concurrency check & audit log. |
| Layanan | `GET /services` | Kebutuhan MVP (`LP:FR-06`) | Pelanggan/Driver terautentikasi | Mengembalikan empat kode resmi dengan status ketersediaan backend; fase rilis tiap layanan TBD. |
| Tarif | `POST /pricing/estimates` | Kebutuhan MVP (`LP:FR-08`) | Pelanggan terautentikasi | Req: `serviceId`, `pickup`, `dropoff`. Validasi pickup ≠ dropoff & area (`TBD`). Res: jarak, ETA, `estimateRef`, rincian biaya & total "Perkiraan biaya" dari server (`PRD_S:D-25`). |
| Pesanan | `POST /orders` | Kebutuhan MVP (`LP:FR-09`) | Pelanggan (`ownership = me`) | Header wajib: `Idempotency-Key`. Req: `serviceId`, `pickup`, `dropoff`, `paymentMethod='CASH'`, `estimateRef`. Server **mengabaikan harga klien**, menghitung/validasi ulang tarif, membuat order + payment atomik, lalu memulai matching. |
| Pesanan | `GET /orders` | Kebutuhan MVP (`LP:FR-15`) | Pelanggan/Driver (milik sendiri); Admin berizin baca | Filter status/periode & pagination. Tanpa parameter owner arbitrer untuk Pelanggan/Driver. Untuk tab Transaksi Pelanggan, hanya tampilkan yang memiliki entitas pembayaran relevan (bukan `NO_DRIVER` atau batal gratis per `DP §24.7`). |
| Pesanan | `GET /orders/{id}` | Kebutuhan MVP (`LP:FR-15`) | Pelanggan pemilik, Driver assigned, Admin berizin | Data diminimalkan per role (Driver tidak melihat data Pelanggan di luar kebutuhan jemput/antar). |
| Pesanan | `POST /orders/{id}/cancellations` | Kebutuhan Kondisional (`LP:FR-09`, `PRD_S:D-09`) | Pelanggan pemilik atau Driver assigned | Req: `reason` (opsional `TBD`), `preview` vs `confirm`. Server menentukan izin status & `cancellation_fee` (`DP:D-17`); klien tidak mengirim nominal. |
| Matching | `GET /drivers/me/offers` | Kebutuhan MVP (`LP:FR-11`) | Driver terverifikasi & `ONLINE` | Mengambil daftar tawaran `PENDING` aktif milik Driver pemanggil (termasuk timeout countdown). |
| Matching | `POST /orders/{id}/accept` | Kebutuhan MVP (`LP:FR-11, 12`) | Hanya Driver penerima offer aktif | Req: `offerId`. Transaksi atomik: pastikan offer `PENDING` belum kedaluwarsa & order masih `SEARCHING`; klaim Driver (`409` bila terlambat/sudah diambil). |
| Matching | `POST /orders/{id}/reject` | Kebutuhan MVP (`LP:FR-11, 12`) | Hanya Driver penerima offer aktif | Req: `offerId`, `reason` (opsional). Menandai offer `REJECTED` dan memicu pencarian kandidat berikutnya. |
| Lokasi | `PUT /drivers/me/location` | Kebutuhan MVP (`LP:FR-13`) | Driver sendiri (`ONLINE` atau `assigned`) | Req: `lat`, `lng`, `accuracy`, `heading`, `recordedAt`, `orderId` (opsional). Validasi rentang koordinat, freshness, dan kepemilikan order; batas stale, perilaku latar/offline, dan izin perangkat menunggu `TD-37`. |
| Lokasi | `GET /orders/{id}/tracking` | Kebutuhan MVP (`LP:FR-13`) | Pelanggan pemilik, Driver assigned, Admin monitoring | Res: `lat`, `lng`, `heading`, `updatedAt`, `eta`, `status` selama pesanan aktif; sertakan timestamp agar UI bisa menandai data basi saat offline. |
| Perjalanan | `POST /orders/{id}/events` | Kebutuhan MVP (`LP:FR-14`) | Driver assigned | Req: `event` (`START_PICKUP`, optional `DRIVER_ARRIVED` [TBD `PRD_S:D-23`], `START_TRIP`, `COMPLETE_TRIP`), `version`. Tolak urutan salah (`409`); klien tidak mengirim `status` bebas. |
| Pembayaran | `GET /orders/{id}/payment` | Kebutuhan MVP (`LP:FR-16, 17`) | Pelanggan pemilik, Driver assigned, Admin berizin | Res: `metode_pembayaran`, `jumlah`, `status_pembayaran`, `waktu_bayar`. Tidak otomatis `PAID` saat trip selesai (`PRD_S:D-18`). |
| Pembayaran | `POST /orders/{id}/payment/cash-confirm` | **Placeholder TBD (`PRD_S:D-18`) — JANGAN AKTIFKAN** | Aktor belum diputuskan (`PRD_S:D-18`) | Disediakan sebagai batas kontrak agar tidak dikarang. Tidak boleh diimplementasikan sebelum aktor, bukti, waktu lunas, dan alur sengketa Tunai disetujui. |
| Pendapatan | `GET /drivers/me/earnings` | Kebutuhan Kondisional (`LP:FR-18`, `PRD_S:D-17`) | Driver (`ownership = me`) | Res: riwayat & ringkasan pendapatan. Nilai komisi/pendapatan bersih final tidak dihitung sebelum `PRD_S:D-17` disahkan. |
| Bantuan | `GET /support/config` | Kebutuhan MVP (`PRD1:FR-010`, `DP:§24.5`, celah v0.3) | Pengguna terautentikasi | Res: `supportChannel` (tipe & nilai kontak) dan `emergencyNumber` dari konfigurasi backend (`DP:D-19`, `PRD_S:D-10`). Jika belum dikonfigurasi, kembalikan kosong/null terstruktur tanpa nomor fiktif. |
| Keluhan | `POST /orders/{id}/complaints` | Requirement final (`LP:FR-20`, Final Lock) | Customer/Driver pemilik order | Intake terpisah dari Bantuan; route GATED sampai handler/schema/permission tersedia. |
| Keluhan | `GET /admin/complaints` & `PATCH /admin/complaints/{id}` | Requirement final (`LP:FR-20`) | Admin dengan izin khusus | GATED; implementasi audit/status/permission mengikuti TD-16/21/29. |
| LP:FR-21 | Admin mengelola katalog dan Promo resmi; komisi mengikuti keputusan lama. | Permission dan audit per aksi; Promo rules TBD. | Sinkron dengan FR-28/AC-A12 dan CR001-TBD-07. |
| Admin | `GET /admin/activity-flags` | Usulan / `TBD` (`LP:FR-22`, `PRD_S:D-21`) | Admin berizin khusus | Antrean tinjauan manual aktivitas mencurigakan; **non-aktif** sampai katalog sinyal, peran peninjau, dan mekanisme banding `PRD_S:D-21` disetujui. |
| Admin | Mutasi lewat endpoint Admin dengan permission | Admin berizin spesifik | Katalog empat service code; Promo resmi; perubahan sesuai gate dan audit |
| Manajer | `GET /manager/dashboard`, `GET /manager/reports/{type}` | Kebutuhan MVP (`LP:FR-23`, `PRD1:FR-025..029`) | **Hanya Manajer** berizin baca | Read-only atas data operasional. Setiap KPI wajib memiliki definisi, formula, sumber data, zona waktu/periode, filter, dan agregasi yang disetujui (`TD-23`); nilai komisi final menunggu `TD-15`. CSV boleh diimplementasikan hanya bila sumber/data tersedia dan permission ekspor disahkan (`MANAGER_CSV_EXPORT_POLICY.md`, TD-10/29). Edit kebijakan tetap gated. |
| Notifikasi | `GET /notifications` & `PATCH /notifications/{id}` | Kebutuhan MVP (`LP:FR-24`) | Pengguna terautentikasi (`recipient = me`) | Membaca & menandai sudah dibaca notifikasi in-app milik sendiri. |

### 8.3 Crosswalk Endpoint ke Acceptance Baseline `PRD_S`

Fase/status historis yang sudah ditetapkan pada PRD v1.1.4 tetap dicatat sebagai konteks; CR-001 requirement FR-25…31 menggunakan gate/TBD dan tidak menerima fase rilis secara implisit. AC dicantumkan untuk traceability; usulan teknis dan item tanpa keputusan tidak dianggap otomatis sebagai penerimaan MVP.

| Endpoint / grup | Requirement dan AC `PRD_S` | Fase / status rilis pada `PRD_S` | Batas pemetaan / gate |
|---|---|---|---|
| `POST /auth/registrations` | `FR-01`, `AC-P01` | 1A / MVP | Mencakup registrasi Pelanggan; login adalah kebutuhan turunan menurut catatan `PRD_S`. |
| `POST /auth/otp/verify`, `POST /auth/otp/resend` | `FR-03`, `AC-P02` | 1A-1B / MVP | Policy identitas, timing dan limit OTP konseptual ditetapkan Revision 9; provider, desain teknis, dan implementasi tetap OPEN/TBD (`TD-08`). |
| `POST /drivers/registrations` | `FR-02`, `AC-D01` | 1B / MVP | Untuk `GET /drivers/me`, kriteria profil terpisah tidak dirinci; jangan menyamakan turunan profil dengan AC registrasi. |
| `POST /auth/sessions`, `POST /auth/password-reset/*`, `POST /auth/sessions/refresh`, `DELETE /auth/sessions/current` | `AC-P01` dan `AC-D11` mencatat login sebagai kebutuhan turunan; sesi mengacu `PRD_S:D-08` | Tidak ada fase/status rilis tersendiri pada matriks FR untuk sesi, reset, refresh, atau logout | Policy konseptual identitas/sesi ditetapkan Revision 9; token, storage dan kontrak API tetap terbuka. Endpoint tidak aktif dan implementation gate TD-08/09 tetap BLOCKED. Jangan klaim fase/prioritas dari label endpoint. |
| `GET/PATCH /customers/me` | `AC-P01` hanya mencakup registrasi/login turunan; profil/menu mengacu `PRD_S:D-11` | Tidak ada fase/status rilis tersendiri untuk endpoint profil | Perubahan profil tetap kondisional pada keputusan menu/profil dan allowlist; kebutuhan teknis bukan AC baru. |
| `GET /drivers/me`, `/drivers/me/vehicles`, `/drivers/me/availability` | `AC-D01` (registrasi), `AC-D04` (Online/Offline), `AC-P09` (identitas/kendaraan terlihat setelah order diterima) | `FR-02` menetapkan 1B / MVP untuk registrasi; AC kendaraan/availability tidak memiliki baris fase/status rilis tersendiri | Seleksi kendaraan aktif, verifikasi, kecocokan layanan, dan penyimpanan pilihan tetap TBD (`TD-36`); jangan perluas AC yang ada menjadi persetujuan aturan kendaraan. |
| `POST /drivers/me/documents`, `GET /drivers/me/verification`, endpoint Admin verifikasi dokumen | `FR-04` / `AC-D02`; `FR-05` / `AC-D03`, `AC-A03`, `AC-A04` | `FR-04`: 1B / MVP; `FR-05`: 1B–1C / MVP | Endpoint stream/signed URL dokumen privat adalah usulan teknis tanpa AC khusus; kebijakan akses tetap harus disetujui dan diuji. |
| `GET /services` | `FR-06`, `AC-P04` | 1A / MVP | Katalog empat layanan resmi; fase rilis TBD. |
| `POST /pricing/estimates` | `FR-08`, `AC-P05` | 1A / MVP | Formula tarif bersumber dari backend tetapi tetap menunggu `PRD_S:D-25` (`TD-11`); estimasi/nominal final tidak boleh difabrikasi. |
| `POST /orders`, `POST /orders/{id}/cancellations` | `FR-09`, `AC-P06`, `AC-P07`, `AC-P12` | 1A / MVP | Aturan aktor/status/biaya pembatalan masih menunggu `PRD_S:D-09` (`TD-13`); AC pembatalan tidak mengesahkan biaya tertentu. |
| `GET /orders`, `GET /orders/{id}` | `FR-15`, `AC-P14`, `AC-D08` | 1A–1B / MVP | Riwayat dan detail harus tetap dibatasi menurut role/ownership. |
| `/drivers/me/offers`, `/orders/{id}/accept`, `/orders/{id}/reject` | `FR-11` / `AC-I07`; `FR-12` / `AC-D05`, `AC-D06`, `AC-P09` | `FR-11` dan `FR-12`: 1B / MVP | Matching, timeout, pengganti Driver, dan kondisi no-driver tetap mengikuti keputusan terkait (`TD-12`, `TD-13`). |
| `PUT /drivers/me/location`, `GET /orders/{id}/tracking`, `POST /orders/{id}/events` | `FR-13` / `AC-P15`, `AC-P09`, `AC-P10`, `AC-I02`; `FR-14` / `AC-D07`, `AC-P10`, `AC-I02` | Keduanya 1B / MVP | Siklus lokasi tetap terkait `D-20`/`TD-37`; `DRIVER_ARRIVED` dan urutan status belum final (`D-23`, `TD-13`). |
| `GET /orders/{id}/payment`, `POST /orders/{id}/payment/cash-confirm` | `FR-16`, `AC-P13`, `AC-D10`, `AC-A06`, `AC-I03` | `FR-16`: 1B–1D / MVP | `cash-confirm` hanya placeholder; tidak diaktifkan sebelum mekanisme Tunai disetujui (`PRD_S:D-18`, `TD-14`). `COMPLETED` bukan bukti `PAID`. |
| `GET /drivers/me/earnings` | `FR-18`, `AC-D09`, `AC-M03` | 1B–1D / MVP | Formula komisi dan pendapatan bersih tetap TBD (`PRD_S:D-17`, `TD-15`); tidak ada angka final sebelum disahkan. |
| `GET /support/config` | `AC-P11` adalah Bantuan; `PRD1:FR-010` dan `DP:§24.5` menjadi referensi pelengkap | `AC-P11` tercantum pada baris `FR-20` yang ambigu; fase/prioritas Bantuan tersendiri tidak ditetapkan dengan jelas | Bantuan tidak sama dengan keluhan. Jangan gunakan `AC-P11` sebagai acceptance pengajuan keluhan; konfigurasi nomor/kontak tetap gate (`D-06`, `D-10`, `TD-22`). |
| `POST /orders/{id}/complaints`, `GET/PATCH /admin/complaints` | FR-20 dan aktor Customer/Driver/Admin final; pisahkan dari Bantuan (`AC-P11`). | MVP scope final; acceptance intake dan detail operasi harus dilengkapi. | GATED routes menunggu handler/permission, bukan persetujuan ulang scope. | Susun acceptance intake terpisah dari AC-P11 dan lanjutkan melalui TD-16/21/22/29 tanpa mengubah keputusan aktor. |
| Admin: `GET /admin/users`, `/admin/drivers` | `AC-A02` (melihat data Pelanggan/Driver sesuai izin); tidak ada FR khusus yang dipetakan di matriks | Tidak ada fase/status rilis tersendiri pada matriks FR `PRD_S` | Hak baca tetap tunduk pada `D-16`/`TD-29`; endpoint tidak mendapat prioritas MVP hanya dari label sumber LP. |
| Admin: `GET /admin/dashboard`, `/admin/orders`, `/admin/reports/{type}` | `FR-23`, `AC-A05`, `AC-A06` (pemantauan order/transaksi dan laporan Admin) | 1C–1D / MVP | Hak baca per endpoint tetap tunduk pada `D-16`/`TD-29`; KPI/ekspor tidak dianggap disetujui hanya dari keberadaan route. |
| Admin: `GET /admin/payments` | `FR-16`, `AC-A06` (melihat transaksi dan status pembayaran) | 1B–1D / MVP | Tampilan status tidak boleh menyatakan lunas sebelum mekanisme Tunai disetujui (`D-18`, `TD-14`). |
| Admin: `PATCH /admin/users/{id}` | `AC-A11` (ubah status akun sesuai matriks kewenangan); tidak ada fase/status rilis tersendiri pada matriks FR | Belum ditetapkan | Jangan aktifkan perubahan akun sebelum `D-16`/`TD-29` menetapkan izin granular dan audit. |
| Admin: `PATCH /admin/services/{id}`, `/admin/pricing/{id}` | `FR-21`, `AC-A08`, `AC-A09`, `AC-A10` | 1C / MVP sebagian; Promo resmi, aturan dan fase aktivasi TBD | Izin Admin menunggu `D-16`/`TD-29`; formula tarif menunggu `D-25`/`TD-11`, komisi `D-17`/`TD-15`. |
| `GET /admin/activity-flags` | `FR-22`; AC belum ditetapkan | Fase dan status rilis TBD pada `PRD_S` | Tetap usulan/nonaktif sampai `D-21`/`TD-32` menentukan cakupan dan sinyal. |
| Manajer: `GET /manager/dashboard`, `/manager/reports/{type}` | `FR-23`, `AC-M01`–`AC-M08`; pendapatan juga terkait `FR-18`/`AC-M03` | `FR-23`: 1C–1D / MVP | KPI, komisi, dan ekspor tetap tunduk pada `D-14`, `D-15`, `D-17` (`TD-15`, `TD-23`, `TD-29`); read-only default tetap berlaku. |
| `GET /notifications`, `PATCH /notifications/{id}` | `FR-24`, `AC-I07`, `AC-I02` | 1A–1D / MVP | Kanal dan provider notifikasi tetap TBD (`PRD_S:D-19`, `TD-18`). |

---

## 9. Authentication dan Authorization

> **Owner Decision Record TD-08/TD-09 Revision 9:** policy konseptual identitas, registrasi, OTP, password, sesi/perangkat, pemulihan, penghapusan akun, keamanan Admin, dan batas Read-Only Manager telah disetujui. Ketentuan ini bukan keputusan implementasi. Provider, biaya/kontrak, legal/privacy/consent, credentials/config produksi, desain token dan storage, implementasi rate limit/password history, keamanan produksi, serta skema fisik tetap OPEN/TBD. TD-08/09 dan gate terkait tetap BLOCKED.

- **Registrasi & OTP (`LP:FR-01, 02`, `PRD_S:D-07`, `DP:D-16`):**
  - Aplikasi Pelanggan mewajibkan login sebelum masuk beranda (`DP §24.6` Opsi A).
  - OTP berbentuk challenge sekali pakai yang terikat identitas, memiliki masa berlaku, batas percobaan salah, cooldown kirim ulang, dan rate limit per IP/identitas.
  - Policy identitas/OTP konseptual ditetapkan Owner pada Revision 9: nomor HP dan email wajib saat registrasi; verifikasi salah satu menyelesaikan registrasi; login memakai identitas terverifikasi; OTP + password berlaku bagi empat role. Provider dan detail operasional/produksi masih `OPEN/TBD` (`TD-08`).
  - Respons endpoint auth/OTP/reset **tidak boleh** mengungkap apakah akun sudah terdaftar atau belum.
- **Kredensial & Sesi (`LP:FR-05`, `PRD_S:D-08`, `TD-09`):**
  - Policy Owner memilih Argon2id secara konseptual; password tidak pernah plaintext atau dicatat di log. Parameter Argon2id dan mekanisme produksi belum ditetapkan. Password + OTP berlaku bagi Customer, Driver, Admin, dan Manager.
  - Policy sesi konseptual: idle timeout 30 menit, umur maksimum 7 hari, batas perangkat Customer 3 dan Driver/Admin/Manager masing-masing 1; pengguna memilih sesi lama untuk dicabut dan sistem tidak mengeluarkan perangkat lama otomatis. Detail token/session store, device identifier, lockout implementation dan password history tetap OPEN/TBD.
  - Perubahan/reset password memerlukan OTP dan mencabut seluruh sesi; pemulihan perlu pemeriksaan identitas tambahan; penghapusan akun memiliki masa peninjauan 30 hari dengan pembatalan password+OTP. Retensi/hukum, permission, audit reader, dan proses provisioning tetap gate terkait.
  - Strategi token sebelumnya adalah `Proposed`, bukan keputusan Owner: sketsa mengusulkan access JWT + refresh token yang dapat dirotasi/dicabut. Format, lifetime token, storage, dan rotasi tetap OPEN/TBD. Batas sesi konseptual adalah idle 30 menit dan maksimum 7 hari; angka ini bukan lifetime access token. Mobile/web storage dan perlindungan CSRF tetap rekomendasi teknis, bukan implementasi yang disetujui.
  - Ketika sesi berakhir saat ada pesanan aktif, order tetap berjalan di backend dan muncul kembali sebagai `ActiveOrderBanner` setelah pengguna login ulang (`DP §24.6`, Skenario #12).
- **Default-Deny RBAC & Isolasi Akun:**
  - Setiap route (kecuali endpoint publik auth/OTP) memeriksa token valid, status akun aktif, peran, permission granular, serta kepemilikan (`customer_id = me`) atau penugasan (`driver_id = me`).
  - **Aturan khusus status akun Driver:** Akun Driver yang berstatus `PENDING` atau `REJECTED` pada verifikasi dokumen **boleh** login untuk melihat status verifikasi dan mengunggah ulang dokumen, tetapi **ditolak (`403`)** untuk mengubah status menjadi `ONLINE`, mengambil tawaran pesanan, atau mengakses endpoint order aktif (`PRD1:BR-003`).
  - **Pemisahan mutlak Admin vs Manajer (`PRD1:BR-018`):** Admin dan Manajer dibuat melalui proses provisioning internal yang aman (tidak ada signup publik). Manajer bersifat *read-only* secara default dan **tidak** mewarisi hak verifikasi Driver, penanganan keluhan, mutasi akun, atau pengelolaan transaksi Admin. Matriks izin final menunggu `PRD_S:D-15`, `PRD_S:D-16`, dan `PRD1:TBD-011`.

### 9.1 Matriks Permission Awal per Endpoint dan Aksi (`Proposed`)

Matriks ini mengoperasionalkan prinsip default-deny, **bukan** persetujuan hak final. `TBD` berarti aksi harus tetap ditolak sampai permission granular, pemilik, dan cakupannya disetujui (`TD-29`). `owner` berarti hanya record milik akun sendiri; `assigned` berarti hanya order yang ditugaskan ke Driver tersebut.

| Menu / aksi | Endpoint | Pelanggan | Driver | Admin | Manajer |
|---|---|---|---|---|---|
| Registrasi akun publik | `POST /auth/registrations` | Buat akun `customer` sendiri | Buat akun `driver` sendiri | Deny; provisioning internal saja | Deny; provisioning internal saja |
| Profil pribadi | `GET/PATCH /customers/me`; `GET /drivers/me` | Baca/ubah allowlist sendiri | Baca profil/status sendiri | Akses profil lain: `TBD` (default deny) | Deny akses profil mentah secara default |
| Pemilihan kendaraan & ketersediaan | `GET /drivers/me/vehicles`; `POST /drivers/me/vehicles`; `PATCH /drivers/me/availability` | Deny | Kendaraan sendiri; dapat mengirim `vehicleId` saat memilih `ONLINE`, tunduk verifikasi `TD-36` | Perubahan/verifikasi kendaraan: `TBD` (default deny) | Deny |
| Verifikasi dokumen Driver | `POST /drivers/me/documents`; `GET /drivers/me/verification`; `GET /admin/driver-verifications`; `GET /admin/driver-verifications/{id}/documents/{docId}/file`; `POST /admin/driver-verifications/{id}/decision` | Deny | Unggah dokumen dan baca status milik sendiri | Hanya permission `admin.driver_verification.read/decide`; audit wajib; belum disetujui = deny | Deny |
| Pemesanan & transisi perjalanan | `POST /orders`; `GET /orders`; `GET /orders/{id}`; `POST /orders/{id}/cancellations`; `GET /drivers/me/offers`; `POST /orders/{id}/accept`; `POST /orders/{id}/reject`; `POST /orders/{id}/events` | Buat/baca order sendiri; membatalkan hanya sesuai matriks §13 | Baca/aksi hanya offer atau order `assigned`; pembatalan sesuai §13 | Mutasi status manual: deny kecuali keputusan/audit terpisah | Deny akses order mentah; laporan agregat saja bila disetujui |
| Pelacakan lokasi | `PUT /drivers/me/location`; `GET /orders/{id}/tracking` | Baca tracking hanya untuk order sendiri | Kirim lokasi sendiri saat `ONLINE`/assigned; baca tracking order assigned | Baca tracking hanya permission spesifik (`TBD`, default deny) | Deny lokasi mentah; agregat hanya jika disetujui |
| Pembayaran & pendapatan | `GET /orders/{id}/payment`; `POST /orders/{id}/payment/cash-confirm`; `GET /drivers/me/earnings` | Baca pembayaran order sendiri | Baca pembayaran order assigned; konfirmasi Tunai tetap deny sampai `TD-14` | Baca sesuai permission `TBD`; tidak ada aksi mark-paid | Hanya agregat yang diizinkan; ekspor/komisi mengikuti `TD-15`, `TD-23`, `TD-29` |
| Keluhan | `POST /orders/{id}/complaints`; `GET /admin/complaints`; `PATCH /admin/complaints/{id}` | Kirim keluhan sendiri hanya jika cakupan MVP disetujui (`TD-21`) | `TBD` sampai cakupan disetujui | Baca/tindak lanjut hanya jika cakupan dan permission disetujui; audit wajib | Deny akses keluhan mentah |
| Master data & tarif | `GET /services`; `PATCH /admin/services/{id}`, `/admin/pricing/{id}` | Baca layanan aktif | Baca layanan yang sesuai | Mutasi hanya permission spesifik; tarif tetap nonaktif sampai `TD-11`/`TD-29` | Read-only bila secara eksplisit diizinkan; mutasi deny |
| Pemantauan operasional Admin | `GET /admin/dashboard`; `GET /admin/users`; `GET /admin/drivers`; `GET /admin/orders`; `GET /admin/payments` | Deny | Deny | Hanya permission baca per menu/field (`TBD`); data sensitif diminimalkan | Deny akses data operasional mentah |
| Laporan & ekspor | `GET /admin/reports/{type}`; `GET /manager/dashboard`; `GET /manager/reports/{type}`; rancangan `GET /manager/reports/{type}/export` | Deny | Deny | Laporan operasional per permission (`TBD`) | Hanya KPI/data berdefinisi dan berizin; ekspor CSV bersyarat menurut `MANAGER_CSV_EXPORT_POLICY.md`. Default-deny berlaku sampai permission, sumber, dan gate terkait terpenuhi. |
| Aktivitas mencurigakan | `GET /admin/activity-flags` | Deny | Deny | Baca antrean hanya setelah ruang lingkup `FR-22` dan permission disetujui (`TD-32`) | Deny |

Nama permission, cakupan field, pembatasan data sensitif, dan pemetaan akhir per menu/endpoint/tindakan harus dicatat di `API_SPECIFICATION.md` sebelum endpoint diaktifkan. Kebijakan CSV tidak memberi hak tulis dan tidak menggantikan permission eksplisit.

---

## 10. Alur Pemesanan

Alur end-to-end mencakup 17 proses bisnis utama dan skenario alternatif (pembatalan, tidak ada Driver, penolakan/timeout, putus koneksi):

1. Pelanggan login (`Opsi A`, `DP §24.6`) dan membuka Beranda; memilih salah satu dari empat layanan resmi yang availability-nya diberikan backend (`LP:FR-06`, CR-001).
2. Aplikasi menentukan titik jemput default dari GPS bila izin diberikan, atau menyediakan input manual bila izin ditolak / GPS mati (`LP:FR-07`, `DP §24.9`). Pelanggan mengisi tujuan; sistem memastikan jemput ≠ tujuan.
3. Klien memanggil `POST /pricing/estimates`. Backend memvalidasi area layanan (`TBD`) dan mengambil jarak/rute/ETA dari adapter peta (`PRD_S:D-03`), lalu menghitung estimasi biaya berlabel **"Perkiraan biaya"** (`PRD_S:D-25`, `TD-11`). Jika gagal, CTA konfirmasi tetap nonaktif dan harga tidak dikarang.
4. Pelanggan meninjau metode **Tunai** (`DP:§25.2`) dan menekan `"Pesan Ojek"` / `"Pesan Mobil"`. Klien mengirim `POST /orders` dengan `Idempotency-Key` dan `estimateRef`.
5. Backend memvalidasi ulang estimasi dan layanan, membuat record `orders` dan `payments` (`status = belum lunas/pending`) secara atomik dalam satu transaksi DB, lalu memulai pencarian Driver (`SEARCHING`).
6. Sistem mencocokkan Driver terverifikasi yang `ONLINE`, memiliki kendaraan yang eligible untuk layanan, dan lokasi fresh sesuai aturan yang kelak disetujui (`TD-12`, `TD-36`, `TD-37`), lalu mengirim tawaran ke kandidat Driver (`order_offers`).
7. Driver menerima (`POST /orders/{id}/accept` secara atomik) atau menolak (`reject`) atau melewati timeout (`LP:FR-11, 12`). Jika ditolak/timeout, sistem menawarkan ke kandidat berikutnya; jika habis, backend mengubah status ke `NO_DRIVER` (`Belum ada driver yang tersedia`) dan klien menawarkan *"Cari driver lagi"* atau *"Ganti layanan"*.
8. Setelah `ACCEPTED`, Pelanggan melihat nama Driver, jenis kendaraan, plat nomor, rute, dan ETA (`DriverCard`) serta akses chip **Bantuan** (`GET /support/config`).
9. Driver mengirim koordinat GPS berkala (`PUT /drivers/me/location`) dan memicu event transisi `START_PICKUP` → (`DRIVER_ARRIVED` opsional `TBD`) → `START_TRIP` → `COMPLETE_TRIP` (`POST /orders/{id}/events`).
10. Setelah formula tarif `TD-11` disetujui, Backend mengesahkan `COMPLETED` (Pelanggan **tidak** memiliki tombol selesai) dan hanya lalu menetapkan **"Total biaya"** final dari perhitungan server; sebelum itu tidak ada nominal final yang ditampilkan. Status pembayaran Tunai tetap terpisah hingga mekanisme konfirmasi `PRD_S:D-18` disetujui.
11. Riwayat tercatat di `GET /orders`. Sesuai `DP §24.7`, pesanan `NO_DRIVER` dan `CANCELLED` tanpa biaya hanya tampil di daftar **Pesanan** dan **tidak** masuk daftar **Transaksi**.
12. Perhitungan komisi/pendapatan (`driver_earnings`) dan pelaporan Admin/Manajer membaca sumber transaksi yang sama setelah aturan `PRD_S:D-17` dan `PRD_S:D-14` disetujui.

```mermaid
sequenceDiagram
  actor P as Pelanggan
  participant C as Aplikasi Pelanggan
  participant B as Backend API
  participant M as Modul Matching
  participant D as Aplikasi Driver
  participant DB as MySQL

  P->>C: Pilih Ojek atau Mobil + lokasi
  C->>B: POST /pricing/estimates
  B->>DB: Baca konfigurasi layanan dan tarif
  B-->>C: Perkiraan biaya + ETA + estimateRef
  P->>C: Tekan Pesan (Metode Tunai)
  C->>B: POST /orders (Idempotency-Key + estimateRef)
  B->>DB: Transaksi atomik buat order + payment
  B->>M: Mulai pencarian (SEARCHING)
  M->>D: Kirim tawaran order
  D->>B: POST /orders/{id}/accept (offerId)
  B->>DB: Klaim Driver atomik (ACCEPTED)
  B-->>C: Status + info Driver dan kendaraan
  loop Selama perjalanan aktif
    D->>B: PUT /drivers/me/location + POST /orders/{id}/events
    B->>DB: Simpan status dan histori lokasi
    B-->>C: Pembaruan posisi, rute, dan status
  end
  D->>B: POST /orders/{id}/events (COMPLETE_TRIP)
  B->>DB: Tetapkan COMPLETED + biaya server setelah TD-11 (payment tetap terpisah)
  B-->>C: Layar Selesai (Total biaya + status Bayar tunai)
```

---

## 11. Mekanisme Driver Matching

- **Syarat kelayakan kandidat Driver (`Proposed`):** akun aktif, `status_verifikasi = APPROVED`, `status_ketersediaan = ONLINE`, tidak sedang menangani order aktif lain, kendaraan terpilih milik Driver dan cocok dengan layanan (`Ojek` atau `Mobil`), lokasi terakhir valid/fresh, serta berada dalam batas area layanan (`TBD`). Mekanisme pemilihan dan verifikasi kendaraan menunggu `TD-36`; ambang freshness serta respons terhadap izin/koneksi menunggu `TD-37`.
- **Perhitungan jarak & ranking:** `Laporan Project.docx` menyebutkan algoritma **Haversine** untuk jarak antar-koordinat dan perluasan radius bertahap (Skenario #4). Apakah Haversine menjadi penyaring kandidat atau penentu urutan ranking final, beserta angka radius awal, langkah perluasan radius, batas timeout per tawaran, jumlah percobaan ulang Driver, dan batas tombol *"Cari driver lagi"* untuk Pelanggan, seluruhnya **TBD** (`PRD_S:D-13`, `PRD_S:D-23`, `TD-12`).
- **Penanganan skenario khusus:**
  - *Accept bersamaan (race condition):* `POST /orders/{id}/accept` menggunakan transaksi DB + kondisi `status_pesanan = 'SEARCHING'` dan `offer.status = 'PENDING'` agar tidak pernah terjadi penugasan ganda.
  - *Tolak / Timeout:* Penolakan dan timeout dicatat pada `order_offers` sehingga kandidat tersebut tidak langsung ditawari order yang sama lagi.
  - *Tidak ada Driver:* Backend mengakhiri pencarian (`NO_DRIVER`). Klien yang terputus koneksi **dilarang** menyimpulkan `NO_DRIVER` secara lokal (`DP §24.3`, `PRD1:BR-006`).
  - *Driver pengganti di tengah perjalanan (`LP` Skenario #7):* State machine MVP **belum** mendukung reassignment setelah `IN_TRIP`/`ACCEPTED` karena berdampak pada keselamatan dan pembagian tarif; tetap `TBD` (`TD-30`).

---

## 12. Pelacakan Lokasi

- **Pengiriman lokasi Driver:** Aplikasi Driver mengirim `latitude`, `longitude`, `accuracy`, `heading`, timestamp perangkat, dan `orderId` (jika aktif). Kebutuhan *foreground service* dan izin lokasi latar belakang Android akan dirinci pada `DESIGN_DRIVER.md` (`DP Lampiran E`).
- **Validasi backend:** Tolak koordinat di luar rentang geografis valid, timestamp kedaluwarsa (*stale*), atau `orderId` yang bukan penugasan Driver tersebut. Simpan posisi terbaru di `drivers` (untuk matching cepat) dan histori di `driver_locations` (untuk pelacakan/audit/keluhan).
- **Frekuensi & selisih target antar-sumber:**
  - `LP:NFR-02` dan `PRD1:NFR-002` menetapkan target awal pembaruan lokasi setiap **3–5 detik** selama perjalanan aktif.
  - `PRD_S:NFR-02` memakai nomor NFR-02 untuk **kapasitas 1.000 pengguna**, bukan interval lokasi.
  - `DP §19.9` menyebut pembatasan *UI rebuild* sekitar `1 Hz` pada render layar mobile, bukan interval upload ke server.
  - Transport real-time (`Polling REST` vs `WebSocket/SSE`) serta retensi/pengarsipan `driver_locations` tetap `TBD` (`TD-06`, `TD-28`, `PRD_S:D-20`).
- **Offline & izin ditolak:** Pelanggan tetap dapat memilih titik jemput manual bila izin ditolak/GPS mati. Saat offline pada pelacakan, klien menampilkan posisi terakhir disertai keterangan waktu pembaruan (mis. *"Diperbarui X dtk lalu"* sesuai `DP §24.8`) dan strip offline, lalu melakukan sinkronisasi saat koneksi pulih.

### Siklus Lokasi Driver: Latar Belakang, Izin, dan Koneksi (`Proposed`; `TD-37`)

Perilaku berikut adalah aturan fail-safe yang diusulkan untuk merancang sistem, bukan keputusan operasional final. Izin OS tidak boleh diasumsikan selalu tersedia; lokasi basi tidak boleh ditampilkan seolah-olah live.

| Kondisi | Perilaku aplikasi yang diusulkan | Perilaku backend yang diusulkan | Keputusan yang masih diperlukan |
|---|---|---|---|
| Aplikasi di latar belakang saat `ONLINE` atau ada order aktif | Kirim lokasi hanya jika izin OS dan mekanisme eksekusi latar yang sah tersedia; tampilkan disclosure/notifikasi OS yang diwajibkan platform. Jangan menjanjikan pembaruan bila OS menghentikan proses. | Simpan `updatedAt`/`last_location_updated_at`; tandai data stale setelah ambang yang disetujui, tanpa mengubah status order secara otomatis. | Jenis izin, masa aktif pembaruan, dan fallback operasi (`TD-37`, `DESIGN_DRIVER.md`). |
| Izin lokasi ditolak/dicabut | Usulan: jangan izinkan Driver beralih ke `ONLINE` bila lokasi wajib; bila order sudah aktif, beri peringatan dan jalankan alur bantuan operasional yang disepakati—jangan diam-diam membatalkan perjalanan. | Tolak koordinat tanpa izin/validasi; tandai lokasi terakhir stale, hentikan kelayakan matching bila freshness gagal. | Perilaku saat order aktif, threshold freshness, dan prosedur operasional (`TD-37`). |
| Koneksi terputus | Tampilkan status offline dan waktu lokasi terakhir; jangan menyebut posisi lama sebagai live. Kirim ulang setelah koneksi pulih hanya bila timestamp/urutan masih dapat divalidasi. | Jangan menetapkan `NO_DRIVER` hanya karena koneksi satu klien putus; jangan gunakan posisi stale untuk matching. Sinkronisasi tertunda tidak boleh menimpa posisi lebih baru. | Ambang stale, masa simpan buffer lokal, aturan replay dan pemulihan (`TD-37`, `TD-28`). |

Tidak ada target freshness, durasi background, atau kebijakan replay yang ditetapkan di sini. Semua angka dan prosedur harus disetujui dan ditulis dalam `DESIGN_DRIVER.md` serta `API_SPECIFICATION.md` sebelum UI/lifecycle lokasi diimplementasikan.

---

## 13. Status Pesanan dan Pembayaran

### 13.1 State Machine Status Pesanan (`Proposed`)

Kode enum berikut adalah usulan teknis (`TD-13`, `Proposed`) yang memetakan status konseptual `PRD_S §12.1` & `PRD1 §9.2`. Penamaan final dan seluruh aturan pembatalan/kedatangan menunggu persetujuan `PRD_S:D-09` dan `PRD_S:D-23`.

| Dari Status | Ke Status | Aktor / Pemicu | Validasi Server & Catatan |
|---|---|---|---|
| `(awal)` | `CREATED` | Backend (`POST /orders`) | Validasi layanan, lokasi, `estimateRef`, `Idempotency-Key`. Klien tidak menetapkan status awal. |
| `CREATED` | `SEARCHING` | Backend / Matching | Dimulai segera setelah order persisten dibuat; retry matching tidak membuat order baru. |
| `SEARCHING` | `ACCEPTED` | Driver penerima offer aktif (`POST /orders/{id}/accept`) | Klaim atomik dalam transaksi DB; hanya satu Driver berhasil. |
| `SEARCHING` | `NO_DRIVER` | Backend / Matching | Hanya bila kandidat habis atau batas pencarian tercapai; gangguan jaringan klien tidak memicu status ini. |
| `SEARCHING` | `CANCELLED` | Backend atas command pembatalan (`POST /orders/{id}/cancellations`) | Pelanggan diizinkan membatalkan; aturan biaya/alasan final menunggu `PRD_S:D-09` / `DP:D-17`. |
| `ACCEPTED` | `DRIVER_EN_ROUTE` | Driver assigned (`START_PICKUP`) | Validasi kepemilikan & `version`. |
| `ACCEPTED` | `CANCELLED` | Backend atas command pembatalan | Kelayakan aktor (Pelanggan/Driver) dan biaya pembatalan `TBD` (`PRD_S:D-09`). |
| `DRIVER_EN_ROUTE` | `IN_TRIP` | Driver assigned (`START_TRIP`) | Event kedatangan di titik jemput (`DRIVER_ARRIVED`, `PRD_S:D-23`) berstatus `Proposed/TBD`: apakah menjadi status tersendiri atau event prasyarat sebelum `START_TRIP` harus diputuskan sebelum fase Driver dikunci. |
| `DRIVER_EN_ROUTE` | `CANCELLED` | Backend atas command pembatalan | Kelayakan aktor, batas waktu gratis, dan biaya `TBD` (`PRD_S:D-09`). |
| `IN_TRIP` | `COMPLETED` | Backend atas command Driver (`COMPLETE_TRIP`) | Validasi order aktif; menetapkan Total biaya final hanya memakai formula server yang disetujui (`TD-11`); sebelum `TD-11` ditutup, nominal final tidak ditampilkan dan alur riil tetap gate/stub. Pelanggan tidak dapat memicu `COMPLETED`. |
| `IN_TRIP` | `CANCELLED` | Belum diaktifkan (`TBD`) | Hanya diaktifkan bila kebijakan kondisi khusus/darurat, aktor, keselamatan, dan tarif parsial disetujui (`PRD_S:D-09`). |
| `COMPLETED`, `CANCELLED`, `NO_DRIVER` | `(terminal)` | — | Tidak ada transisi normal. Koreksi administratif hanya lewat permission khusus & audit terpisah. |

### Matriks Pembatalan per Status (`Proposed`; kebijakan belum disetujui)

Matriks ini memperjelas titik keputusan, bukan menetapkan biaya atau hak baru. `POST /orders/{id}/cancellations` hanya menerima permintaan; backend harus menolak transisi/aktor yang belum diizinkan. Biaya, jendela bebas biaya, alasan wajib, serta alur sengketa tetap `TBD` (`PRD_S:D-09`, `DP:D-17`, `TD-13`).

| Status saat permintaan | Aktor yang dapat mengajukan | Perilaku backend yang diusulkan | Biaya / keputusan tersisa |
|---|---|---|---|
| `CREATED` | Pelanggan pemilik; apakah status ini terlihat klien belum diputuskan | Jika status hanya transien di antara pembuatan order dan `SEARCHING`, pembatalan dievaluasi setelah commit; jangan menjanjikan jendela cancel terpisah | Kebijakan status awal, biaya, dan batas waktunya `TBD` |
| `SEARCHING` | Pelanggan pemilik dapat meminta pembatalan | Backend memverifikasi kepemilikan dan status; hasilkan `CANCELLED` hanya jika aturan yang disetujui mengizinkan | Apakah gratis, jendela waktu, alasan, dan nominal `TBD` |
| `ACCEPTED` | Pelanggan pemilik atau Driver assigned: kelayakan masing-masing `TBD` | Tolak aktor lain; validasi status dan versi secara atomik | Aktor, batas gratis, biaya menurut aktor, dan bukti `TBD` |
| `DRIVER_EN_ROUTE` | Pelanggan pemilik atau Driver assigned: kelayakan masing-masing `TBD` | Sama seperti `ACCEPTED`; jangan izinkan mutasi status langsung dari klien | Aktor, waktu, biaya, dan penanganan Driver yang sudah bergerak `TBD` |
| `IN_TRIP` | Tidak ada pembatalan rutin; pengecualian darurat belum diaktifkan | Tetap aktif sampai keputusan keadaan darurat, keselamatan, dan tarif parsial disetujui | Aktor, tarif parsial, biaya, dan proses bantuan `TBD` |
| `COMPLETED`, `CANCELLED`, `NO_DRIVER` | Tidak ada untuk pembatalan normal | Status terminal; permintaan ulang tidak boleh membuat mutasi/biaya kedua. Koreksi administratif harus melalui alur audit terpisah | Tidak ada biaya pembatalan baru; koreksi/pengecualian perlu permission dan audit tersendiri |

Nominal pembatalan tidak pernah berasal dari klien. Jika kelak biaya berlaku, server wajib menghitung dan mengembalikan preview yang dapat ditinjau sebelum konfirmasi, sesuai aturan yang disetujui; jangan aktifkan preview/confirm sebagai kontrak final sebelum `TD-13` ditutup.

- **Pemetaan tampilan UI untuk `CANCELLED` (`DP §24.3`, `PRD1 §9.2`):** Backend cukup menyimpan status `CANCELLED` disertai atribut `cancelled_by` dan `cancellation_fee` (nullable/0), lalu klien merender label *"Dibatalkan"*, *"Dibatalkan, dikenakan biaya"* (hanya jika `cancellation_fee > 0` dari backend), atau *"Dibatalkan oleh driver"* tanpa memaksa klien menebak biaya.
- **Perubahan tujuan di tengah perjalanan (`LP` Skenario #10):** Tidak aktif pada MVP (`DP:D-21`, `PRD1:TBD-015`, `TD-30`).

```mermaid
stateDiagram-v2
  [*] --> CREATED: Backend membuat order
  CREATED --> SEARCHING: Mulai matching
  SEARCHING --> ACCEPTED: Driver klaim atomik
  SEARCHING --> NO_DRIVER: Pencarian berakhir
  SEARCHING --> CANCELLED: Pembatalan (aturan TBD)
  ACCEPTED --> DRIVER_EN_ROUTE: Driver menuju jemput
  ACCEPTED --> CANCELLED: Pembatalan (aturan TBD)
  DRIVER_EN_ROUTE --> IN_TRIP: Perjalanan dimulai
  DRIVER_EN_ROUTE --> CANCELLED: Pembatalan (aturan TBD)
  IN_TRIP --> COMPLETED: Driver selesai, disahkan backend
  IN_TRIP --> CANCELLED: Kondisi khusus TBD
  COMPLETED --> [*]
  CANCELLED --> [*]
  NO_DRIVER --> [*]
```

### 13.2 Status Pembayaran & Pendapatan (Terpisah dari Perjalanan)

- **Tarif final (`TD-11`):** Nilai **"Total biaya"** hanya dihitung dan ditampilkan sebagai nominal final setelah formula tarif per layanan (Ojek/Mobil dipertahankan; Makanan/Kirim TBD), pembulatan, komponen, dan masa berlaku estimasi disahkan. Sebelum itu, estimasi tidak diperlakukan sebagai harga yang bisa ditagihkan; CTA/flow transaksi riil tetap diblokir atau hanya berjalan sebagai stub berlabel.
- **Pemisahan mutlak (`PRD_S:AC-I03`, `PRD_S:§7.6`):** Status `COMPLETED` pada `orders` **tidak** otomatis mengubah `payments.status_pembayaran` menjadi lunas (`PAID`).
- **Pembayaran Tunai (`PRD_S:D-18`, `TD-14`):** Tunai adalah metode aktif MVP (**Confirmed**), tetapi mekanisme konfirmasi pelunasannya masih **`TBD` (Release Gate)**. Sebelum transaksi dapat dinyatakan `PAID`/`Lunas` dan sebelum MVP/Fase 1B dinyatakan selesai, pemilik proyek dan operasional wajib memutuskan: (1) aktor pengonfirmasi penerimaan uang tunai (mis. Driver melalui Aplikasi Driver atau mekanisme lain), (2) waktu pencatatan lunas, (3) bukti konfirmasi yang dibutuhkan, dan (4) penanganan bila konfirmasi tertunda atau terjadi sengketa. Endpoint konfirmasi Tunai dilarang diaktifkan sebelum keputusan ini disahkan.
- **Pembayaran digital (`PRD_S:D-01`, `TD-34`):** Requirement QRIS/E-Wallet eksternal pascalayanan, timeout lima menit, retry dan fallback Tunai sudah final. Integrasi nyata belum tersedia; provider/webhook/max retry/idempotensi masih terbuka. Status TD-34 lama tetap tercatat dan konflik scope dirinci pada Addendum Final Requirement Lock.
- **Komisi & Pendapatan Driver (`PRD_S:D-17`, `TD-15`):** Tidak ada nilai komisi/pendapatan bersih yang boleh dihitung atau ditampilkan sebagai data final sebelum formula, pembulatan, waktu pengakuan, dan perlakuan pada kasus pembatalan disetujui.

---

## 14. Integrasi Eksternal

| Integrasi | Pendekatan Teknis | Status & Hal yang Belum Diputuskan |
|---|---|---|
| **Peta, Geocoding, Rute, ETA** | Pola adapter backend (`MapProvider`) + pembungkus UI `AppMapView` / `MapMarker` di Flutter (`DP §24.8`). API key server disimpan di secret store backend; key SDK mobile dibatasi package/SHA-1. | `TBD` (`PRD_S:D-03`, `DP:D-05`, `TD-07`). `Laporan Project` menyebut Google Maps Platform, namun belum disahkan. Wajib memastikan ruang atribusi peta selalu terlihat (`PRD1:NFR-016`). |
| **OTP** | Adapter `OtpProvider` adalah rekomendasi teknis; metadata boleh dicatat tanpa kode OTP. | Policy SMS/WhatsApp/email, batas OTP, verifikasi identitas dan simulasi lokal disetujui secara konseptual Revision 9. Provider aktual, biaya/kontrak, legal/privacy, credentials, callback validation, dan integrasi produksi tetap `OPEN/TBD`; tidak aktif (`TD-08`). |
| **Notifikasi** | Dispatcher memisahkan notifikasi in-app (`notifications`) dan kanal push/SMS (`NotificationProvider`). | `TBD` (`PRD_S:D-19`, `TD-18`). Penyedia push (mis. FCM) dan pemetaan kanal per event belum ditetapkan. |
| **Payment Gateway** | QRIS/E-Wallet eksternal pascalayanan, timeout 5 menit, retry dan fallback Tunai telah final sebagai requirement. Kontrak provider, webhook, signature, idempotensi replay dan settlement perlu keputusan teknis sebelum aktivasi. | Integrasi **belum tersedia** menurut audit. TD-34 tetap tercatat konflik; statusnya tidak diubah oleh sync ini. |

---

## 15. Keamanan Sistem

Seluruh kontrol di bawah memetakan `LP:NFR-04, 05, 06, 12` dan `PRD1:NFR-004, 005, 006, 012`:

- **Transport & Akses API:** Wajib HTTPS/TLS, CORS allowlist ketat per aplikasi web, rate limiting ketat pada auth/OTP/reset/estimasi/order, validasi skema input di backend, serta query SQL terparameterisasi (*prepared statements*) untuk mencegah SQL injection.
- **Enkripsi & Privasi Data (`LP:NFR-04, 06`, UU No. 27 Tahun 2022 tentang Pelindungan Data Pribadi):**
  - `Laporan Project` menyebut AES-256 untuk data sensitif (seperti `nomor_dokumen` KTP/SIM/STNK). Implementasi wajib menentukan mode *authenticated encryption* (mis. AES-256-GCM), manajemen kunci/rotasi, serta enkripsi backup pada threat model sebelum produksi.
  - Terapkan minimisasi data antar-aktor (Driver hanya melihat data Pelanggan minimum yang relevan dengan order aktif; Manajer menerima dataset agregat/terbatas tanpa dokumen KTP/SIM atau koordinat mentah yang tidak diperlukan).
  - Pengumpulan data dan lokasi disertai penjelasan dan persetujuan pengguna (`privacy notice`), dengan kebijakan retensi dan penghapusan data masih `TBD` (`PRD_S:D-20`, `PRD1:TBD-018`). Data kartu pembayaran tidak disimpan sistem (Tunai MVP).
- **Keamanan Dokumen Driver (`TD-27`):** File KTP/SIM/STNK disimpan di private storage (bukan folder statis publik), divalidasi tipe MIME & batas ukuran file, dan hanya dapat diakses oleh pemilik atau Admin berizin verifikasi melalui endpoint proxy/signed URL berumur singkat dengan pencatatan audit.
- **Audit Trail (`LP:NFR-12`):** Perubahan status verifikasi Driver, perubahan hak akses, perubahan layanan/tarif, penutupan keluhan, dan aksi sensitif Admin/Manajer wajib mencatat `actor_id`, `role`, `action`, `target_id`, `timestamp`, dan ringkasan perubahan tanpa mencatat token/password/OTP. Mekanisme penyimpanan (`audit_logs` tabel terpisah atau mekanisme lain) ditetapkan pada `TD-16` (`Proposed`).
- **Keamanan Web & Secret:** Tidak menaruh secret/API key server di kode Flutter atau bundle React. MFA untuk Admin dan Manajer diusulkan (`Proposed`, `TD-29`). Jika web memakai cookie sesi, perlindungan CSRF wajib diterapkan.
- **Threat Model Pra-Rilis:** Sebelum implementasi produksi, susun dan tinjau threat model mencakup pengambilalihan akun/OTP brute-force, IDOR antar-order, kebocoran lokasi real-time/dokumen Driver, file upload berbahaya, race/duplikasi order, dan eskalasi hak Manajer ↔ Admin.

---

## 16. Error Handling dan Reliability

- **Envelope Error Konsisten:** Gunakan struktur JSON tunggal (`error.code`, `error.message`, `error.details`, `requestId`) agar keempat klien dapat memetakan pesan error Bahasa Indonesia secara rapi tanpa membocorkan informasi internal server.
- **Idempotensi & Anti-Duplikasi (`PRD1:NFR-015`, `BR-008`):** `POST /orders` memakai `Idempotency-Key` yang disimpan unik bersama payload hash/hasil order sehingga retry akibat jaringan putus mengembalikan order yang sama (`200`/`201`) tanpa membuat order ganda.
- **Retry Terkontrol & Fallback Provider:** Retry hanya untuk kegagalan jaringan sementara pada operasi idempoten dengan *exponential backoff + jitter* berbatas. Jika provider peta atau OTP gagal, kembalikan status terklasifikasi (`503`) dan **jangan** mengarang estimasi tarif, ETA, atau status `NO_DRIVER`.
- **Ketahanan Klien:** Klien mempertahankan state terakhir yang valid dengan indikator offline (`DP §21.4`) dan melakukan sinkronisasi ulang dari server saat koneksi pulih.

---

## 17. Strategi Pengujian dan Matriks Rekonsiliasi

### 17.1 Matriks Rekonsiliasi Kebutuhan Fungsional (FR)

Matriks ini merekonsiliasi kebutuhan fungsional dari `Laporan Project.docx` (`LP`), PRD aktif `PRD_SistemTransportasiOnline.md` v1.2.0 (`PRD_S`), dan `PRD.md` v1.0 (`PRD1`) terhadap Technical Plan v0.9. Rujukan v1.1.4 hanya menandai baseline pra-CR-001.

PRD aktif v1.2.0 adalah working acceptance baseline (`TD-31`); v1.1.4 ditampilkan hanya untuk sejarah pra-CR-001. Untuk menjaga traceability, ID dan makna kebutuhan sumber tetap memakai ID literal `LP:`; ID `PRD_S:` dan `PRD1:` hanya ditampilkan sebagai crosswalk bernamespace. Keputusan bisnis yang belum terselesaikan tetap `TBD` di register.

| ID | Requirement pada Sumber (Laporan Project / PRD Turunan) | Requirement pada Technical Plan v0.9 | Status | Tindakan |
|---|---|---|---|---|
| `LP:FR-01` | Pendaftaran akun Pelanggan dan Driver dengan data diri (`LP`). `PRD_S:FR-01` membatasi hanya Registrasi Pelanggan; `PRD1:FR-001` selaras dengan `LP`. | §8 `POST /auth/registrations` + `POST /drivers/registrations`; §9 memisahkan akun dasar dan profil Driver. | **Berbeda antar-PRD** | Pertahankan `LP:FR-01` sebagai ID traceability; catat pemisahan `PRD_S:FR-01/02` di crosswalk §17.3. |
| `LP:FR-02` | Sistem mengirim & memvalidasi OTP; Owner Decision Record Revision 9 menetapkan policy kanal konseptual SMS/WhatsApp/email, identitas dan limit OTP. | Bagian 8: `POST /auth/otp/verify`, `/otp/resend`; Bagian 14: adapter OTP. | **Policy konseptual disetujui; implementasi belum disetujui** | Pertahankan ID `LP:FR-02`; provider aktual, legal/privacy, kontrak dan integrasi tetap TBD (`TD-08`). |
| `LP:FR-03` | Driver mengunggah KTP, SIM, STNK, dan data kendaraan (`LP`). `PRD_S` menggeser ke `PRD_S:FR-04`; `PRD1` menggabung ke `FR-004`. | §7 `vehicles`, `driver_documents`; §8 `POST /drivers/me/vehicles`, `POST /drivers/me/documents`. | **Berbeda antar-PRD** | Pertahankan ID `LP:FR-03`; lengkapi aturan unggah ulang bila ditolak dan storage privat (`TD-27`). |
| `LP:FR-04` | Admin memeriksa dokumen Driver, menyetujui/menolak disertai alasan (`LP`). `PRD_S` menggeser ke `PRD_S:FR-05`; `PRD1` menggabung ke `FR-004`/`FR-024`. | §8 `/admin/driver-verifications/*` + akses file dokumen privat + wajib alasan tolak. | **Berbeda antar-PRD** | Pertahankan ID `LP:FR-04`; selesaikan desain UI di `DESIGN_ADMIN.md` & `DESIGN_DRIVER.md`. |
| `LP:FR-05` | Login, pengaturan hak akses sesuai peran, dan reset kata sandi (`LP`, `PRD1:FR-003`). **Temuan audit:** `PRD_S` tidak memberi nomor FR khusus untuk fitur ini (hanya catatan turunan `AC-P01`, `AC-D11`, `§6.3.F`, `§6.4.D`). | §8 `/auth/sessions*`, `/auth/password-reset/*`; §9 RBAC default-deny. | **Berbeda (hilang nomor FR di PRD_S)** | Pertahankan `LP:FR-05` sebagai kebutuhan wajib MVP; rekomendasikan pemilik memvalidasi celah ini di `PRD_S`. |
| `LP:FR-06` | Pilih layanan resmi Ojek, Mobil, Makanan, Kirim; rilis tiap layanan TBD. | Katalog empat kode pada API; availability dari backend, operasi baru menunggu keputusan. | Sinkron CR-001; keputusan Fase MVP lama yang membatasi layanan superseded. |
| `LP:FR-07` | Menentukan titik jemput & tujuan lewat peta/GPS (`LP`, `PRD_S:FR-07`, `PRD1:FR-005`, `DP §24.9`). | §10, §12, §14 mendukung GPS default & input manual bila izin ditolak/GPS mati. | **Sesuai (Sebagian TBD)** | Kunci provider peta (`PRD_S:D-03`/`DP:D-05`) & aturan area layanan (`PRD_S:D-13`). |
| `LP:FR-08` | Hitung rute, jarak, ETA, & tarif (jarak, waktu, layanan, promo, permintaan) (`LP`). `PRD_S:FR-08` & `PRD1:FR-006` menunda promo di Pelanggan MVP. | §8 `POST /pricing/estimates`; backend hitung estimasi; Promo resmi; eligibility, diskon dan perhitungan tetap gated oleh rule TBD. | **Berbeda / Belum diputuskan** | Formula final, pembulatan, & masa berlaku estimasi tetap `TBD` (`PRD_S:D-25`, `TD-11`). |
| `LP:FR-09` | Pelanggan mengonfirmasi atau membatalkan pesanan (`LP`). `PRD_S:FR-09` fokus konfirmasi; `PRD1` memecah `FR-008` (konfirmasi) & `FR-011` (batal). | §8 `POST /orders` (idempoten) & `POST /orders/{id}/cancellations`; §13 state machine. | **Sesuai (Sebagian TBD)** | Putuskan aktor/batas/biaya pembatalan (`PRD_S:D-09`, `DP:D-17`, `TD-13`). |
| `LP:FR-10` | Cari Driver terdekat sesuai layanan dengan Haversine (`LP`, `PRD_S:FR-10`, `PRD1:BR-004`). | §11 matching Driver `ONLINE` + terverifikasi; Haversine sebagai kandidat/filter menunggu `PRD_S:D-13`. | **Sesuai (Sebagian TBD)** | Putuskan radius, perluasan, ranking, & timeout di `PRD_S:D-13/D-23` (`TD-12`). |
| `LP:FR-11` | Kirim notifikasi pesanan ke Driver & Driver menerima/menolak (`LP`, `PRD1:FR-018`). `PRD_S` memecah menjadi `FR-11` (notifikasi) dan `FR-12` (terima/tolak). | §8 `GET /drivers/me/offers`, `POST /orders/{id}/accept`, `POST /orders/{id}/reject`. | **Berbeda antar-PRD** | Pertahankan `LP:FR-11`; lengkapi kanal push notifikasi di `PRD_S:D-19` (`TD-18`). |
| `LP:FR-12` | Teruskan order ke Driver lain saat tolak/timeout & beri tahu bila tidak ada Driver (`LP`, `PRD1:FR-012/018`). `PRD_S` memakai `FR-12` untuk terima/tolak dan menaruh no-driver di `D-23`. | §11 & §13 (`order_offers`, `NO_DRIVER`, tanpa false `NO_DRIVER` saat klien offline). | **Berbeda antar-PRD** | Pertahankan `LP:FR-12`; tetapkan parameter timeout & retry di `PRD_S:D-13/D-23` (`TD-12`). |
| `LP:FR-13` | Driver kirim GPS berkala & Pelanggan lihat posisi real-time (`LP`, `PRD_S:FR-13`, `PRD1:FR-009/019`). | §8 `PUT /drivers/me/location`, `GET /orders/{id}/tracking`; §12 real-time tracking. | **Sesuai (Sebagian TBD)** | Putuskan transport (`TD-06`) & kebijakan retensi/privasi (`PRD_S:D-20`, `TD-28`). |
| `LP:FR-14` | Driver perbarui status pesanan: menuju penjemputan, dalam perjalanan, selesai (`LP`, `PRD_S:FR-14`, `PRD1:FR-019`). | §8 `POST /orders/{id}/events`; §13 state machine (`DRIVER_EN_ROUTE`, `IN_TRIP`, `COMPLETED`). | **Sesuai (Sebagian TBD)** | Putuskan apakah kedatangan Driver (`DRIVER_ARRIVED`) menjadi state/event wajib (`PRD_S:D-23`). |
| `LP:FR-15` | Sistem catat detail pesanan & tampilkan riwayat perjalanan (`LP` menyebut Pelanggan; `PRD_S:FR-15` & `PRD1:FR-014/020` menambah Driver). | §8 `GET /orders`, `GET /orders/{id}` untuk Pelanggan, Driver, Admin sesuai ownership/izin. | **Sesuai (Diperluas ke Driver di PRD)** | Terapkan aturan `DP §24.7` bahwa `NO_DRIVER` & batal gratis tidak masuk tab Transaksi. |
| `LP:FR-16` | Final Lock menetapkan Tunai, QRIS dan E-Wallet eksternal setelah layanan selesai; order/payment state terpisah. | Kontrak digital belum aktif; attempt/webhook masih GATED/PROPOSED. | Scope produk terselesaikan; integrasi teknis TBD | Rancang kontrak berdasarkan Final Lock; konfirmasi Tunai tetap mengikuti detail TD-14. |
| `LP:FR-17` | Status pembayaran, retry, dan bukti transaksi; Final Lock juga menetapkan QRIS/E-Wallet pascalayanan, timeout 5 menit, retry dan fallback Tunai. | API digital belum tersedia; implementasi payment attempt/webhook GATED/PROPOSED sampai detail provider dan transaksi disahkan. | **Diselaraskan pada scope produk; teknis terbuka** | Jangan menafsirkan TD-34 lama sebagai penundaan scope; pertahankan statusnya sambil minta revisi register eksplisit. |
| `LP:FR-18` | Hitung komisi perusahaan & pendapatan Driver untuk setiap pesanan selesai (`LP`, `PRD_S:FR-18`, `PRD1:FR-020/026`). | §7 `driver_earnings`, §8 `GET /drivers/me/earnings`, §13.2 diblokir sampai aturan disahkan. | **Belum diputuskan** | Sahkan formula komisi, pembulatan, & aturan batal di `PRD_S:D-17` (`TD-15`). |
| `LP:FR-19` | Final Lock menetapkan rating Customer–Driver dua arah opsional. | Endpoint masih PROPOSED; model satu rating/order lama belum memodelkan dua arah. | **Diselaraskan pada scope produk; schema terbuka** | Pertahankan sifat opsional, bukan completion gate; selaraskan model dan gate TD-16/21 sebelum schema. |
| `LP:FR-20` | Pengajuan pengaduan Customer/Driver dan tindak lanjut Admin; scope aktor telah disetujui Final Requirement Lock. `AC-P11` adalah Bantuan, bukan intake. | EP-SUP-002/003/004 masih GATED pada TD-21/29; handler belum aktif. | Scope produk final; detail teknis/acceptance terbuka | Buat acceptance intake terpisah dan desain fields/permissions tanpa meminta ulang keputusan aktor. |
| `LP:FR-21` | Admin kelola data master: pengguna, layanan, tarif, promo, komisi (`LP`, `PRD1:FR-022`). `PRD_S:FR-21` menunda promo & menggantung komisi pada `D-16`/`D-17`. | §8 `/admin/users/{id}`, `/admin/services/{id}`, `/admin/pricing/{id}`; Promo dikelola Admin dengan rule TBD; komisi tetap menunggu izin dan aturan final. | **Sesuai (Sebagian ditunda/TBD)** | Tetapkan matriks izin Admin (`PRD_S:D-16`) & aturan tarif (`PRD_S:D-25`). |
| `LP:FR-22` | Admin pantau transaksi & periksa aktivitas mencurigakan/fraud (`LP`, `PRD1:FR-023`). `PRD_S:FR-22` memisahkan monitoring transaksi (`AC-A05/06`) dan menandai fraud `TBD` (`PRD_S:D-21`). | §8 `GET /admin/orders`, `GET /admin/payments` aktif; `GET /admin/activity-flags` berstatus `TBD` (opsi tinjauan manual MVP, tanpa sanksi otomatis). | **Belum diputuskan** | Putuskan ruang lingkup FR-22 melalui `PRD_S:D-21` (`TD-32`). |
| `LP:FR-23` | Dasbor & laporan transaksi, pendapatan, komisi, jam sibuk, rasio pembatalan (`LP`, `PRD_S:FR-23`). `PRD1` memecahnya ke `FR-021`, `FR-025..029`. | §8 `/admin/dashboard`, `/admin/reports/{type}`, `/manager/dashboard`, `/manager/reports/{type}` dengan RBAC terpisah. | **Sesuai (Sebagian TBD)** | Tetapkan definisi KPI/periode (`TD-23`) dan komisi (`TD-15`); CSV Manager mengikuti kebijakan Phase 6F-A dan permission/gate. Mutasi kebijakan tetap terlarang kecuali diputuskan terpisah. |
| `LP:FR-24` | Kirim notifikasi perubahan status & info penting (`LP`, `PRD_S:FR-24`). `PRD1` tidak memakai FR khusus (tersebar di AC). | §8 `/notifications`, §14 dispatcher notifikasi in-app vs push/SMS. | **Sesuai (Sebagian TBD)** | Tetapkan kanal per event & penyedia melalui `PRD_S:D-19` (`TD-18`). |
| `PRD1:FR-010` *(Tambahan)* | Pelanggan akses Bantuan (dukungan & nomor darurat) selama pesanan aktif (`PRD1:FR-010`, `DP §24.5`, `PRD_S:AC-P11`). Tidak ada nomor FR tersendiri di `LP`. | §8 `GET /support/config` (ditambahkan pada v0.4) + §7 `support_configs` (`Proposed`). | **Sesuai (Ditambahkan v0.4)** | Tetapkan saluran dukungan & nomor darurat melalui `PRD_S:D-06/D-10` & `DP:D-19` (`TD-22`). |
| `PRD1:FR-028` *(Tambahan)* | Manajer melihat kebijakan tarif, promo, komisi, insentif; hak ubah menunggu keputusan (`PRD1:FR-028`, turunan `LP` Bab IV). | §9 & §8 menetapkan Manajer **read-only** secara default; endpoint edit kebijakan tidak diaktifkan. | **Belum diputuskan** | Tetapkan apakah Manajer hanya membaca atau boleh mengubah kebijakan melalui `PRD_S:D-15` (`TD-10`, `TD-29`). |

### 17.2 Matriks Rekonsiliasi Kebutuhan Nonfungsional (NFR)

| ID | Requirement pada Sumber (`LP` / `PRD1` / `PRD_S`) | Requirement pada Technical Plan v0.9 | Status | Tindakan |
|---|---|---|---|---|
| `LP:NFR-01` | Kinerja: cari Driver ≤10 dtk & estimasi tarif ≤3 dtk (`LP`, `PRD1:NFR-001`). `PRD_S:NFR-01` hanya menyebut respons ≤3 dtk. | §17 target awal pengujian performa API & matching (bukan klaim tercapai). | **Berbeda antar-PRD** | Gunakan target `LP:NFR-01`; kunci persentil & workload uji sebelum release gate (`TD-24`). |
| `LP:NFR-02` | Real-time: update lokasi 3–5 dtk selama perjalanan (`LP`, `PRD1:NFR-002`). **Konflik:** `PRD_S:NFR-02` memakainya untuk skalabilitas 1.000 pengguna (`PRD_S:D-22`). | §12 (3–5 dtk sebagai interval target awal tracking) & §17 (1.000 pengguna dicatat terpisah di `TD-33`). | **Konflik antar-sumber** | Pisahkan pengujian interval lokasi vs load test 1.000 pengguna; sahkan definisi `PRD_S:D-22` (`TD-33`). |
| `LP:NFR-03` | Ketersediaan: minimal 99% per bulan (`LP`, `PRD1:NFR-003`, `PRD_S:NFR-03`). | §18, §19 monitoring availability & uptime (threshold SLO produksi final `TBD`). | **Sesuai (Target awal)** | Konfirmasi target SLO & pemantauan produksi (`TD-24`). |
| `LP:NFR-04` | Keamanan data: HTTPS, hash password, AES-256 data sensitif (`LP`, `PRD1:NFR-004`). `PRD_S:NFR-04` menambah JWT. | §9, §15 TLS, hash adaptif, autentikasi JWT/sesi (`Proposed`), AES-256 + mode/key management. | **Sesuai (Dengan rincian teknis)** | Lengkapi threat model mode AES-256-GCM & key rotation sebelum produksi (`TD-09`). |
| `LP:NFR-05` | Keamanan akses: RBAC, OTP, batas login, log aktivitas akun (`LP`, `PRD1:NFR-005`). (`PRD_S:NFR-05` = Usability). | §9 default-deny RBAC, OTP challenge, lockout, audit log (`TD-16`, `TD-29`). | **Berbeda nomor di PRD_S** | Pertahankan `LP:NFR-05`; tetapkan matriks RBAC final (`PRD_S:D-15, D-16`). |
| `LP:NFR-06` | Privasi: minimisasi data, persetujuan, UU No. 27/2022 PDP, tidak simpan data kartu (`LP`, `PRD1:NFR-006`). (`PRD_S:NFR-06` = Kompatibilitas). | §15 minimisasi data, privacy notice, penyimpanan dokumen privat, retensi `TBD`. | **Berbeda nomor di PRD_S** | Tetapkan kebijakan retensi & penghapusan data (`PRD_S:D-20`, `PRD1:TBD-018`). |
| `LP:NFR-07` | Skalabilitas: antrean, monitoring, arsitektur dapat ditingkatkan (`LP`, `PRD1:NFR-007`). (`PRD_S:NFR-07` = Keandalan; kapasitas 1.000 ada di `PRD_S:NFR-02`). | §6 modular monolith + antrean/worker matching; §17 load testing. | **Berbeda nomor di PRD_S** | Tetapkan profil beban uji melalui `PRD_S:D-22` (`TD-33`). |
| `LP:NFR-08` | Kegunaan: Bahasa Indonesia, langkah singkat, panduan & pesan error jelas (`LP`, `PRD1:NFR-008`). (`PRD_S:NFR-08` = Maintainability; `NFR-05` = Usability; `NFR-11` = Bahasa Indonesia). | §4, §16 pesan error terklasifikasi Bahasa Indonesia; §17 usability test. | **Berbeda nomor di PRD_S** | Uji usabilitas pada keempat aplikasi setelah desain Driver/Admin/Manajer tersedia. |
| `LP:NFR-09` | Kompatibilitas: Android & iOS + browser modern (`LP`, `PRD1:NFR-009`). Arahan pemilik, `DP`, & `PRD_S:NFR-06` membatasi Fase 1 pada **Android & Web**. | §4 & §17 matriks perangkat Android & browser; iOS ditandai `TBD` (`TD-20`). | **Berbeda (Pembatasan MVP)** | Konfirmasi versi minimum Android (`DP:D-18`), browser, dan jadwal iOS (`TD-20`). |
| `LP:NFR-10` | Keandalan & pemulihan: backup terjadwal, retry gagal, pemulihan (`LP`, `PRD1:NFR-010`). `PRD_S:NFR-10` menyebut **backup otomatis harian**. | §19 backup terjadwal & restore drill; frekuensi harian `PRD_S` dicatat belum disahkan sebagai baseline tunggal. | **Berbeda detail frekuensi** | Putuskan frekuensi backup, retensi, dan RPO/RTO (`TD-19`). |
| `LP:NFR-11` | Akurasi data: validasi input, konsistensi estimasi-transaksi, komisi otomatis (`LP`, `PRD1:NFR-011`). (`PRD_S:NFR-09` = Integritas data). | §7 fixed-precision, §8 validasi server, §10/13 snapshot tarif; formula komisi `TBD`. | **Berbeda nomor di PRD_S** | Uji akurasi terhadap oracle setelah formula tarif (`PRD_S:D-25`) & komisi (`PRD_S:D-17`) disahkan. |
| `LP:NFR-12` | Keterlacakan/audit: log transaksi & perubahan penting tidak dapat diubah pengguna biasa (`LP`, `PRD1:NFR-012`). (`PRD_S:§9` menyebut audit sensitif). | §15 & §19 audit log append-only (`audit_logs` masih `Proposed`, `TD-16`). | **Sesuai (Mekanisme Proposed)** | Pilih dan sahkan penyimpanan audit log sebelum implementasi Fase 0/1 (`TD-16`). |
| `LP:NFR-13` | Pemeliharaan: kode modular, dokumentasi REST API, version control (`LP`, `PRD1:NFR-013`). (`PRD_S:NFR-08` = Maintainability; `NFR-13` = Kepatuhan hukum). | §5, §6 modular monolith, §17 clean-checkout build & kontrak API. | **Berbeda nomor di PRD_S** | Susun `API_SPECIFICATION.md` dan `DATABASE.md` sebelum implementasi Fase 1A. |
| `PRD1:NFR-014` *(Tambahan)* | Aksesibilitas mobile: target sentuh ≥48×48 dp, text scale 200%, kontras, semantics, non-color status, TalkBack, 320/360/412 dp (`PRD1:NFR-014`, `DP §18`, `PRD_S:§9`). | §17 widget/a11y/golden test untuk Flutter Pelanggan; aturan Driver menunggu `DESIGN_DRIVER.md`. | **Sesuai** | Jalankan checklist `DP §28.3` pada pengembangan Flutter Pelanggan. |
| `PRD1:NFR-015` *(Tambahan)* | Resiliensi koneksi: offline strip, retry aman, idempotensi order (`PRD1:NFR-015`, `DP §28.2`, `PRD_S:§9`). | §8 `Idempotency-Key`, §16 state offline & sinkronisasi server. | **Sesuai** | Wajib diuji pada integration test backend dan Flutter. |
| `PRD1:NFR-016` *(Tambahan)* | Peta: bungkus `AppMapView`, atribusi penyedia selalu terlihat (`PRD1:NFR-016`, `DP §24.8`). | §4, §14 `AppMapView` & aturan atribusi tidak tertutup bottom sheet. | **Sesuai** | Verifikasi pada seluruh titik berhenti bottom sheet setelah provider peta dipilih. |

### 17.3 Crosswalk Ringkas PRD Aktif v1.2.0 dan Baseline Historis v1.1.4

Tabel ini hanya peta referensi lintas dokumen agar tidak terjadi salah rujuk nomor ID saat pengujian:

| ID `PRD_S` v1.1.4 | Makna pada `PRD_S` v1.1.4 | Padanan pada `Laporan Project.docx` | Padanan pada `PRD.md` v1.0 |
|---|---|---|---|
| `PRD_S:FR-01` | Registrasi Pelanggan | Sebagian `LP:FR-01` | Sebagian `PRD1:FR-001` |
| `PRD_S:FR-02` | Registrasi Driver | Sebagian `LP:FR-01` | Sebagian `PRD1:FR-001` |
| `PRD_S:FR-03` | Verifikasi kode OTP | `LP:FR-02` | `PRD1:FR-002` |
| `PRD_S:FR-04` | Unggah dokumen Driver | `LP:FR-03` | Sebagian `PRD1:FR-004` |
| `PRD_S:FR-05` | Verifikasi dokumen Driver oleh Admin | `LP:FR-04` | Sebagian `PRD1:FR-004`, `FR-024` |
| *(Tidak bernomor di `PRD_S`)* | Login, RBAC, reset kredensial | `LP:FR-05` | `PRD1:FR-003` |
| `PRD_S:FR-11` | Notifikasi pesanan kepada Driver | Sebagian `LP:FR-11` | Sebagian `PRD1:FR-018` |
| `PRD_S:FR-12` | Penerimaan atau penolakan pesanan | Sebagian `LP:FR-11` & `LP:FR-12` | `PRD1:FR-018`, `FR-012` |
| `PRD_S:FR-17` | QRIS/E-Wallet eksternal pascalayanan; timeout 5 menit, retry/fallback Tunai final | Provider/protokol dan attempt tetap teknis terbuka; berbeda dari mockup integrasi | `PRD_S` FR-32; TD-34/CR001-TBD-08 |
| `PRD_S:NFR-02` | Skalabilitas 1.000 pengguna (`PRD_S:D-22`) | **Bergeser:** `LP:NFR-07` (skalabilitas tanpa angka); `LP:NFR-02` = GPS 3–5 dtk | `PRD1:NFR-007` (dan `NFR-002` = GPS 3–5 dtk) |
| `PRD_S:NFR-05..09, 11..13` | Usability, Kompatibilitas, Keandalan, Maintainability, Integritas, Bahasa, Interoperabilitas, Hukum | Berturut-turut sepadan dengan `LP:NFR-08, 09, 10, 13, 11, 08, Integrasi, 06` | `PRD1:NFR-008, 009, 010, 013, 011, 008, §11, 006` |
| `PRD_S:NFR-10` | Backup otomatis harian | `LP:NFR-10` (backup terjadwal tanpa frekuensi) | `PRD1:NFR-010` |

### 17.4 Matriks Cakupan Pengujian & Bukti Minimum (ID sumber literal `LP`; acceptance baseline `PRD_S`)

| ID Laporan | Cakupan Uji dan Bukti Minimum |
|---|---|
| `LP:FR-01` | Registrasi Pelanggan/Driver: input valid/invalid, duplikasi identitas, hanya role `customer`/`driver`, blokir signup Admin/Manajer. |
| `LP:FR-02` | OTP: sukses, salah, expired, resend throttle, kegagalan provider (diuji dengan test double/sandbox); tidak ada kode di log. |
| `LP:FR-03` | Unggah & unggah ulang dokumen Driver: tipe/ukuran invalid, jaringan gagal, file tersimpan privat tanpa URL publik. |
| `LP:FR-04` | Verifikasi Admin: approve/reject, wajib alasan saat reject, akses file dokumen berizin, race dua Admin, audit aktor/waktu. |
| `LP:FR-05` | Login, RBAC, sesi, reset: lockout gagal berulang, revoke sesi, uji negatif akses lintas role (`403`), akses Driver belum `APPROVED` ditolak saat `ONLINE`. |
| `LP:FR-06` | Pilih layanan resmi Ojek, Mobil, Makanan, Kirim; rilis tiap layanan TBD. | Katalog empat kode pada API; availability dari backend, operasi baru menunggu keputusan. | Sinkron CR-001; keputusan Fase MVP lama yang membatasi layanan superseded. |
| `LP:FR-07` | Lokasi jemput/tujuan: izin diberikan/ditolak/GPS mati/akurasi rendah, input manual, penolakan jemput = tujuan. |
| `LP:FR-08` | Estimasi & rute: kegagalan adapter peta (`503`, tidak mengarang harga/ETA), CTA nonaktif saat biaya belum tersedia, benchmark `LP:NFR-01`. |
| `LP:FR-09` | Order & batal: `Idempotency-Key` pada retry, validasi ulang tarif di server, race batal vs Driver accept, serta matriks uji aktor/status/biaya/preview pembatalan; biaya batal hanya dari server dan tetap tidak aktif sebelum `TD-13`. |
| `LP:FR-10` | Matching Driver: eligibility (`APPROVED` + `ONLINE` + kendaraan milik Driver yang dipilih, terverifikasi dan cocok layanan setelah `TD-36` + lokasi segar setelah `TD-37`), multi-kendaraan/no-selection, klaim atomik anti order ganda. |
| `LP:FR-11` | Tawaran & respons Driver: penerima sah, notifikasi terkirim, duplicate ack, reject/accept konsisten. |
| `LP:FR-12` | Fallback & no-driver: penerusan setelah reject/timeout, status `NO_DRIVER`, offline klien tidak memicu `NO_DRIVER`. |
| `LP:FR-13` | GPS & tracking: koordinat invalid/stale ditolak, isolasi order, data basi & strip offline tampil saat koneksi putus, serta pengujian izin ditolak/dicabut, background, koneksi pulih dan replay; interval `LP:NFR-02` terpisah dari threshold freshness `TD-37`. |
| `LP:FR-14` | Transisi perjalanan: seluruh urutan sah/tidak sah, role salah, `version` conflict, event kedatangan bila disetujui `PRD_S:D-23`. |
| `LP:FR-15` | Riwayat: order & status tampil per role berizin; `NO_DRIVER` dan batal tanpa biaya tidak muncul pada daftar Transaksi Pelanggan. |
| `LP:FR-16` | Final Lock menetapkan Tunai, QRIS dan E-Wallet eksternal setelah layanan selesai; order/payment state terpisah. Data simulasi bukan transaksi produksi. Konfirmasi Tunai tetap mengikuti TD-14. |
| `LP:FR-17` | Status & bukti pembayaran: status `Bayar tunai` tidak otomatis `Lunas` sebelum aturan `PRD_S:D-18` (`TD-14`) ditetapkan; retry/gateway diuji hanya di Fase 2. Bukti uji/simulasi bukan bukti pelunasan operasional. |
| `LP:FR-18` | Pendapatan & komisi: uji rumus matematis terhadap oracle hanya setelah `PRD_S:D-17` (`TD-15`) disahkan. Fixture/simulasi harus berlabel dan tidak ditampilkan sebagai pendapatan aktual/final. |
| `LP:FR-19` | Rating & ulasan: nonaktif di MVP; uji hanya jika diaktifkan. |
| `LP:FR-20` | Pengajuan pengaduan Customer/Driver dan tindak lanjut Admin; scope aktor telah disetujui Final Requirement Lock. `AC-P11` adalah Bantuan, bukan intake. | EP-SUP-002/003/004 masih GATED pada TD-21/29; handler belum aktif. | Scope produk final; detail teknis/acceptance terbuka | Buat acceptance intake terpisah dan desain fields/permissions tanpa meminta ulang keputusan aktor. |
| `PRD1:FR-010` / `PRD_S:AC-P11` | Bantuan: uji `GET /support/config` untuk konfigurasi kontak dukungan/darurat, empty state tanpa nomor fiktif, dan pemanggilan dialer. Ini bukan uji pengajuan keluhan atau pembuatan tiket. |
| `LP:FR-21` | Master data Admin dan Promo resmi; permission/audit per mutasi, detail aturan Promo dan komisi gated/TBD. |
| `LP:FR-22` | Pengujian FR-22 baru dijalankan setelah `PRD_S:D-21` menetapkan cakupan manual vs otomatis dan sinyal aktivitas mencurigakan. |
| `LP:FR-23` & `PRD1:FR-028` | Laporan Admin & Manajer: cocok dengan fixture DB, isolasi RBAC Admin vs Manajer, read-only default Manajer, uji definisi/formula/sumber/periode KPI dan hak ekspor setelah `TD-23`/`TD-29`, empty state jujur tanpa angka simulasi. |
| `LP:FR-24` | Notifikasi: pengiriman event per role, tandai dibaca milik sendiri, privasi payload, fallback kanal sesuai `PRD_S:D-19`. |
| `LP:NFR-01…13` & `PRD1:NFR-014…016` | Pengujian unit, integrasi DB/transaksi, kontrak API, Flutter widget/golden/a11y (`320/360/412 dp`, scale `200%`), Web lint/build/a11y, security/IDOR/upload scan, **performa latensi API/matching (`LP:NFR-01`)**, **frekuensi update GPS 3–5 dtk (`LP:NFR-02`)**, **uji beban skalabilitas 1.000 pengguna (`LP:NFR-07`, `PRD_S:NFR-02`, definisi `PRD_S:D-22`)**, dan backup restore drill (`LP:NFR-10`). Setiap target hanya dinyatakan lulus setelah hasil uji aktual terekam. |

---

## 18. Environment dan Deployment

- Pisahkan penuh environment `development`, `staging/testing`, dan `production` (database MySQL, domain, kredensial provider, dan secret).
- Validasi environment variables saat startup backend; jangan pernah menyimpan secret/signing key Android/JWT secret di git atau di bundle React/Flutter.
- Rilis backend harus *reproducible* dengan migrasi DB terkontrol, backup sebelum migrasi berisiko, health/readiness check, graceful shutdown, dan prosedur rollback.
- Infrastruktur cloud, containerization, pipeline CI/CD, dan target SLO/zero-downtime masih `TBD` (`TD-24`).

---

## 19. Logging, Monitoring, dan Backup

- **Logging terstruktur:** Catat `timestamp`, `level`, `requestId`, `module`, `actorRole`, `durationMs`, `statusCode`, dan `errorCode`. **Dilarang** mencatat password, OTP, token sesi, isi dokumen KTP/SIM/STNK, atau koordinat rinci ke log teks biasa.
- **Monitoring:** Pantau latensi API, tingkat error 4xx/5xx, antrean matching, keterlambatan pengiriman lokasi, slow query/koneksi MySQL, tingkat kegagalan adapter peta/OTP/notifikasi, dan kapasitas disk storage dokumen.
- **Backup & Pemulihan (`LP:NFR-10`, `PRD_S:NFR-10`):** Backup basis data terjadwal, terenkripsi, dan diuji melalui *restore drill* berkala. Frekuensi final (harian usulan `PRD_S` vs jadwal lain), retensi salinan, serta target RPO/RTO menunggu keputusan (`TD-19`).

---

## 20. Tahapan Implementasi

Dokumen ini mempertahankan urutan fase kerja `0, 1A–1E, 2` sebagai kerangka ketergantungan teknis, bukan komitmen jadwal kalender. PRD aktif adalah v1.2.0; rujukan v1.1.4 bersifat historis. Pemetaan terhadap pembagian `PRD.md` v1.0 (`Fase 0–4`) dicatat di kolom keterangan (`TD-25`).

**Gate baseline (`TD-31`):** working baseline yang ditetapkan telah diperbarui menjadi PRD aktif v1.2.0; versi 1.1.4 adalah baseline pra-CR-001. Gunakan `LP:` untuk ID/makna traceability dan `PRD.md` v1.0 hanya sebagai referensi sekunder. Status PRD aktif tetap *Draft untuk validasi produk*; keputusan bisnis `TBD` tetap menjadi gate per fitur. Penyelesaian fase bukan kesiapan rilis operasional; rujuk §20.1.

| Fase | Tujuan dan Modul | Gate Masuk / Ketergantungan | Kriteria Selesai Pengembangan Fase (Bukan Gate Rilis) |
|---|---|---|---|
| **0 — Persiapan & Fondasi Teknis** *(setara `PRD1` Fase 0)* | Rekonsiliasi sumber, penguncian kontrak `DATABASE.md` & `API_SPECIFICATION.md`, permission matrix, state machine, threat model, environment/CI, serta review desain aktor. | Pemilik produk, operasional, keuangan, dan keamanan untuk keputusan `TBD` pemblokir. | (1) PRD aktif v1.2.0 dan aturan traceability `LP:` dicatat; (2) Gate `1A`/`1B` disahkan atau diberi stub/mock eksplisit; (3) desain DB/API/RBAC/threat model ditinjau; (4) bukti build/test clean-checkout terdokumentasi. |
| **1A - Backend Dasar & Aplikasi Pelanggan** *(setara `PRD1` Fase 1 bagian Pelanggan)* | Auth/OTP, profil Pelanggan, katalog empat layanan, estimasi bertipe layanan, order idempoten, `GET /support/config`, riwayat, serta UI Flutter Pelanggan sesuai `DESIGN_PELANGGAN.md`. | Fase 0 selesai; `PRD_S:D-03` (peta), policy OTP konseptual disetujui Revision 9 tetapi provider/integrasi tetap gated (`TD-08`), `PRD_S:D-25` (tarif), dan `PRD_S:D-10` (Bantuan) diputuskan atau distub sementara. | (1) Tes unit/API/Flutter (`320/360/412 dp`, scale `200%`, skenario `DESIGN_PELANGGAN.md bagian 28.2`) lulus; (2) validasi/tarif/status dikontrol server; (3) retry order tidak menduplikasi; (4) availability empat layanan mengikuti backend; Tunai Ojek/Mobil dipertahankan dan metode baru tetap TBD; (5) stub ditandai jelas, tidak diklaim siap produksi. |
| **1B — Aplikasi Driver & Integrasi Perjalanan** *(setara `PRD1` Fase 1 bagian Driver)* | Profil/kendaraan/dokumen privat Driver, status verifikasi, `ONLINE/OFFLINE`, matching & klaim atomik, tracking GPS, transisi perjalanan, notifikasi, serta fondasi pencatatan Tunai & earnings. | `DESIGN_DRIVER.md` disetujui; keputusan `PRD_S:D-13` (matching), `PRD_S:D-23` (`DRIVER_ARRIVED`/timeout), `PRD_S:D-18` (Tunai), `PRD_S:D-19` (notifikasi), `TD-36` (pemilihan/verifikasi kendaraan), dan `TD-37` (izin/lokasi latar/offline) ditutup atau dikecualikan dengan scope stub yang disetujui. | (1) Tes concurrency accept/reject/no-driver lulus; (2) Driver belum `APPROVED` diblokir `403` saat `ONLINE`; (3) Kendaraan milik Driver, terpilih, sesuai layanan, dan lolos status verifikasi yang disetujui; (4) Uji background/izin dicabut/koneksi putus dan pemulihan lokasi lulus; (5) Alur E2E Pelanggan → Driver → `COMPLETED` konsisten; (6) Status `COMPLETED` tidak otomatis menandai pembayaran `Lunas` tanpa aturan `PRD_S:D-18`. |
| **1C — Website Admin** *(setara `PRD1` Fase 2)* | Aplikasi React Admin (fix metadata proyek terpisah), login & RBAC Admin, antrean & keputusan verifikasi dokumen privat, monitoring order/transaksi, master layanan/tarif berizin, modul keluhan (cakupan sesuai keputusan `TD-21`), audit log, dan opsi tinjauan `LP:FR-22` bila disetujui (`PRD_S:D-21`). | `DESIGN_ADMIN.md`, `PRD_S:D-16` (permission matrix Admin), `TD-21` (`PRD_S:D-24`, cakupan keluhan MVP), dan `PRD_S:D-21` disetujui. | (1) Alur Admin lulus web & API integration test; (2) Uji negatif membuktikan default-deny & larangan privilege escalation Admin ↔ Manajer; (3) Audit log mutasi sensitif terekam dan tidak bisa diubah user biasa. |
| **1D - Website Manajer** | Implementasi Website React Manajer, login terpisah, dashboard dan laporan read-only, sumber/periode jelas, serta nilai finansial tetap gated bila keputusan belum disetujui. | Tahap 0-1C dan data yang diperlukan; `TD-23` untuk KPI, `TD-10`/`TD-29` untuk izin, `TD-14`/`TD-15` untuk data finansial. | (1) Route Manajer tidak mengakses endpoint Admin; (2) laporan hanya memakai data tervalidasi; (3) komisi/pendapatan bersih tetap gated sampai `TD-15`; (4) CSV hanya tersedia dengan data sah dan permission yang terpenuhi. Ini bukan bukti integrasi sudah aktif. |
| **1E - Integrasi, Pengujian & Penerimaan MVP** | Integrasi empat aplikasi, backend bersama dan MySQL; uji integrasi API/database, E2E, security/RBAC/PII, performa sesuai profil yang disetujui, backup/restore, regression dan UAT. | Tahap 1A-1D menyelesaikan uji per modul; kontrak API dan migrasi kompatibel; keputusan bisnis untuk skenario kandidat rilis disetujui atau fitur terkait dikecualikan secara eksplisit. | AC-I01..I07 dan AC MVP yang berlaku memiliki bukti; hasil integrasi, regression, E2E, keamanan, performa, restore dan UAT dicatat; release gate yang berlaku lulus. Uji unit/API/DB/UI per modul tetap dilakukan pada tahap pengembangan. |
| **2 — Pengembangan Lanjutan** | Non-tunai/Midtrans (`PRD_S:D-01`), rating/ulasan (`LP:FR-19`), chat, bagikan perjalanan & SOS (`DP §24.5`), iOS, dark mode, dan deteksi fraud otomatis (`PRD_S:D-21`). Promo adalah fitur resmi dengan aturan TBD; layanan Makanan/Kirim juga resmi dengan fase rilis TBD. | Evaluasi operasional MVP, prioritas produk, dan persetujuan bisnis/hukum/keamanan per fitur. | Setiap fitur memiliki spesifikasi desain, DB, API, RBAC, kontrak provider, dan uji penerimaan sendiri sebelum rilis. |

### 20.1 Selesai Pengembangan vs Siap Rilis MVP

Penyelesaian prototipe/pengembangan dan kesiapan operasional adalah dua gate yang berbeda:

| Gate | Kriteria minimum | Yang tidak dapat disimpulkan |
|---|---|---|
| **Selesai prototipe/pengembangan** | Stub/mock, sandbox, fixture, dan simulasi boleh dipakai untuk pengembangan atau pengujian jika scope dan labelnya jelas serta data uji dipisahkan dari transaksi/laporan produksi. Catat hasil tes dan seluruh batasan yang belum ditutup. | Lulus tes dengan stub atau data simulasi **tidak** berarti fitur diterima pada acceptance `PRD_S`, siap untuk operasional, atau boleh menampilkan data sebagai transaksi/pendapatan nyata. |
| **Siap rilis operasional MVP** | Acceptance `PRD_S` yang berlaku lulus dengan bukti uji; integrasi OTP, peta, dan alur pembayaran yang dipakai operasional tidak lagi berupa stub; keputusan relevan disetujui atau dikecualikan secara eksplisit dari scope rilis; uji keamanan, E2E, dan target performa dilaporkan berdasarkan hasil aktual. Tarif final memerlukan `TD-11`. `TD-14` dan `TD-15` adalah release gate finansial wajib. | Selama `TD-14` terbuka, pembayaran Tunai tidak boleh ditandai `PAID`/`Lunas`; selama `TD-15` terbuka, komisi dan pendapatan bersih Driver tidak boleh dianggap final. `COMPLETED` tetap berbeda dari pelunasan. Test/sandbox tidak mengesahkan transaksi keuangan operasional. |

Pengembangan boleh berlanjut dengan data uji/simulasi berlabel jelas, tetapi jangan memasukkannya ke ledger produksi, angka pendapatan resmi, atau laporan Manajer sebagai data aktual. Stub OTP, peta, maupun alur pembayaran tidak memenuhi kriteria siap rilis operasional.

---

## 21. Risiko Teknis

| Risiko | Dampak | Mitigasi |
|---|---|---|
| Pencampuran ID `D-xx` atau FR/NFR antar-PRD/Desain | Salah implementasi kontrak dan acceptance criteria | Gunakan PRD aktif v1.2.0, pertahankan namespace sumber `LP:`, `PRD_S:`, `PRD1:`, `DP:` pada crosswalk (§2 & §17.3), dan jangan menganggap keputusan `TBD` ikut disahkan (`TD-31`). |
| Provider peta & OTP terlambat ditetapkan | Alur lokasi, estimasi tarif, dan registrasi tertunda | Gunakan adapter backend + `AppMapView`; lakukan spike teknis pada Fase 0 sebelum kontrak API dikunci. |
| Aturan tarif, pembatalan, Tunai, dan komisi belum final | Risiko hardcode, sengketa uang, dan laporan tidak akurat | Kunci seluruh angka/rumus di server dan blokir aktivasi fitur keuangan terkait hingga `PRD_S:D-09, D-17, D-18, D-25` disahkan. |
| Race condition klaim order atau duplikasi order saat retry | Dua Driver menerima satu order atau tagihan ganda | Terapkan `Idempotency-Key`, unique constraint, `order_offers`, dan transaksi DB + version lock. |
| Kebocoran dokumen Driver atau data lokasi sensitif | Pelanggaran privasi & kepatuhan UU PDP | Simpan dokumen privat tanpa URL publik, enkripsi `nomor_dokumen`, terapkan RBAC ketat & audit akses, dan tetapkan retensi (`PRD_S:D-20`). |
| Eskalasi hak Manajer ↔ Admin atau `Manager/package.json` tertukar | Pelanggaran pemisahan tugas operasional vs manajerial | Pisahkan role, permission, dan route namespace di backend (`/admin/*` vs `/manager/*`), default read-only untuk Manajer, dan uji akses negatif. |
| Volume `driver_locations` membebani MySQL | Penurunan performa query tracking & laporan | Terapkan indeks `(driver_id, waktu_catat)`, pisahkan posisi terakhir di `drivers`, dan jalankan kebijakan arsip berkala (`TD-28`). |
| Pilihan kendaraan aktif atau lokasi Driver stale tidak tervalidasi | Salah layanan saat matching, risiko keselamatan, atau Pelanggan melihat posisi lama sebagai live | Jangan menerima kendaraan lintas pemilik/layanan; default-deny kendaraan belum disetujui; tandai lokasi stale, hentikan eligibility matching sesuai threshold yang disetujui, dan uji background/izin/koneksi (`TD-36`, `TD-37`). |
| Status draft desain Driver/Admin/Manajer | Ketiga dokumen tersedia sebagai draft; belum disetujui/final. | Gunakan sebagai bahan implementasi hanya setelah direview; `TD-35` tetap mencatat pengesahan desain. |

---

## 22. Technical Decision Register & Daftar Keputusan

### 22.1 Technical Decision Register (`TD-01`…`TD-37`)

Setiap `TD` di bawah merujuk sumber keputusan menggunakan namespace eksplisit agar tidak terjadi tabrakan ID antar-dokumen.

| ID | Keputusan Teknis | Status | Referensi Sumber & Catatan |
|---|---|---|---|
| `TD-01` | Stack utama: Flutter (Pelanggan & Driver), React (Admin & Manajer), Node.js + Express, MySQL, 3-tier | **Confirmed** | Brief pemilik & `LP` Bab IV–V. Versi runtime & library tambahan dikunci pada Fase 0. |
| `TD-02` | Satu backend bersama untuk keempat aplikasi | **Confirmed** | Brief pemilik & `PRD_S §1`. Hak akses dan aplikasi web tetap dipisah. |
| `TD-03` | Pembayaran Tunai aktif pada MVP | **Confirmed** | Brief pemilik, `DP:D-01`, `PRD_S:§7.6`. Proses konfirmasi lunas Tunai di `TD-14`. |
| `TD-04` | Arsitektur backend *modular monolith* | **Proposed** | Selaras opsi `LP` Bab V; disahkan pada Fase 0. |
| `TD-05` | REST/JSON melalui HTTPS; prefix `/api/v1` & envelope respons | REST/JSON: **Confirmed**; Prefix/envelope: **Proposed** | Ditetapkan final di `API_SPECIFICATION.md`. |
| `TD-06` | Mekanisme real-time tracking & offer (Polling REST vs WebSocket/SSE) | **TBD** | `LP` Bab V menyebut WebSocket sebagai opsi pengembangan; tentukan lewat spike teknis & `LP:NFR-02`. |
| `TD-07` | Provider peta, geocoding, rute, ETA, dan syarat atribusi | **TBD** | `PRD_S:D-03`, `DP:D-05`, `PRD1:TBD-004`. `LP` menyebut Google Maps Platform, namun belum final. |
| `TD-08` | Policy konseptual identitas, kanal, timing dan limit OTP disetujui Revision 9; provider, legal/privacy, keamanan dan integrasi produksi masih terbuka | **Owner-approved conceptual policy; implementation gate BLOCKED** | Provider/kontrak/credentials/callback, desain teknis dan konfigurasi produksi tetap OPEN/TBD; policy approval bukan izin implementasi. |
| `TD-09` | Policy konseptual password, autentikasi empat role, sesi/perangkat, reset/recovery dan penghapusan akun disetujui Revision 9; detail token/session/security tetap terbuka | **Owner-approved conceptual policy; implementation gate BLOCKED** | Lifetime access/refresh token, storage, device identifiers, rate-limit, password history, threat model dan produksi tetap OPEN/TBD. TD-10/26/29 dan TD-19/28 tetap independen. |
| `TD-10` | Pemisahan permission Admin vs Manajer, default read-only Manajer, dan permission granular edit/ekspor | Read-only default: **Confirmed**; matriks permission granular tetap **TBD** | Brief pemilik, `PRD_S:D-15`, `PRD_S:D-16`, `PRD1:FR-028`, `PRD1:TBD-008`, `PRD1:TBD-010`, `PRD1:TBD-011`; kebijakan CSV bersyarat `MANAGER_CSV_EXPORT_POLICY.md`. |
| `TD-11` | Formula tarif Ojek & Mobil, komponen rincian, pembulatan, surge, masa berlaku estimasi | **TBD** | `PRD_S:D-25`, `DP:D-13`, `PRD1:TBD-007`, `LP:FR-08`. |
| `TD-12` | Aturan matching Driver (peran Haversine, radius awal, perluasan, timeout tawaran, retry, batas area) | **TBD** | `PRD_S:D-13`, `PRD_S:D-23`, `DP:D-21`, `PRD1:TBD-013`, `PRD1:TBD-019`. |
| `TD-13` | Enum status final, tabel transisi, aktor/biaya pembatalan, & event kedatangan `DRIVER_ARRIVED` | **Proposed / TBD** | `PRD_S:D-09`, `PRD_S:D-23`, `DP:D-17`, `PRD1:TBD-014`. |
| `TD-14` | Aktor, waktu, bukti, dan penanganan sengketa konfirmasi lunas pembayaran Tunai | **TBD (Release Gate)** | `PRD_S:D-18`, `PRD_S:§7.6`. Terpisah dari `COMPLETED`. Wajib diputuskan sebelum transaksi dapat ditandai `PAID`/`Lunas` dan sebelum Fase 1B/MVP ditutup. |
| `TD-15` | Formula komisi perusahaan, pendapatan bersih Driver, pembulatan, & aturan pada pembatalan | **TBD (Release Gate)** | `PRD_S:D-17`, `PRD1:TBD-007`, `LP:FR-18`. |
| `TD-16` | Skema & penyimpanan tabel tambahan (`order_offers`, `order_status_history`, `audit_logs`, `otp_challenges`, `user_sessions`, `notifications`, `support_configs`) | **Proposed** | Bukan bagian dari 12 tabel literal `LP` Tabel 5.3; harus disetujui dalam `DATABASE.md`. |
| `TD-17` | Versi MySQL, ORM/query builder, tool migrasi, dan test DB | **TBD** | Ditetapkan pada Fase 0 sebelum pengkodean backend. |
| `TD-18` | Penyedia notifikasi & pemetaan kanal (in-app vs push vs SMS) per peristiwa | **TBD** | `PRD_S:D-19`, `LP:FR-24`. |
| `TD-19` | Frekuensi backup (harian usulan `PRD_S` vs jadwal lain), retensi data, lokasi salinan, dan RPO/RTO | **TBD** | `LP:NFR-10`, `PRD_S:NFR-10`, `PRD_S:D-20`, `PRD1:TBD-018`, `PRD1:TBD-020`. |
| `TD-20` | Android Fase 1 (`minSdk`/`targetSdk`), versi minimum browser, & jadwal dukungan iOS | Android F1: **Confirmed**; Versi/iOS: **TBD** | Brief pemilik, `DP:D-18`, `PRD1:TBD-003`, `LP:NFR-09`. |
| TD-21 | Scope produk rating Customer–Driver opsional dan pengaduan Customer/Driver telah final; Promo empat layanan juga final. TD ini tidak mengubah scope tersebut. | Schema/acceptance, rule Promo dan fase aktivasi tetap terbuka; lihat CR001-TBD-07/10. |
| `TD-22` | Saluran Bantuan, nomor darurat, pemilik tindak lanjut, SLA, komunikasi telepon, isi menu Akun, & batas area | **TBD** | `PRD_S:D-06`, `PRD_S:D-10`, `PRD_S:D-11`, `PRD_S:D-12`, `DP:D-04`, `DP:D-14`, `DP:D-19`, `DP:D-20`, `DP:D-21`, `PRD1:TBD-015`, `PRD1:TBD-016`, `PRD1:TBD-019`. |
| `TD-23` | Definisi rumus KPI, sumber data, periode default, & strategi agregasi laporan Manajer | **TBD** | `PRD_S:D-14`, `PRD_S:D-15`, `PRD1:TBD-009`, `PRD1:TBD-010`. |
| `TD-24` | Strategi deployment, cloud/hosting, CI/CD, observability threshold, & target SLO produksi | **TBD** | `PRD1:TBD-020`, `LP:NFR-03`. |
| `TD-25` | Pemetaan roadmap delivery (`0, 1A–1E, 2` vs `PRD1` `0–4`), fase rilis tiap layanan, & jadwal rilis | Label `0,1A–1E,2`: **Confirmed**; Jadwal/urutan F2: **TBD** | Brief pemilik, `PRD_S:D-04`, `DP:D-06`. |
| `TD-26` | Model peran per akun (`1 role` vs `multi-role`) & prosedur provisioning akun Admin/Manajer | **TBD** | `LP` Tabel 5.3 (`users.role`), `PRD_S:D-16`. |
| `TD-27` | Penyedia storage privat dokumen Driver, mekanisme akses Admin berizin, & masa retensi | **TBD** | `LP:FR-03`, `LP:NFR-04`, `PRD_S:D-20`, `PRD1:TBD-018`. |
| `TD-28` | Kebijakan retensi, arsip `driver_locations`, presisi, privasi, dan penghapusan data | **TBD** | `PRD_S:D-20`, `PRD1:TBD-018`, `LP:NFR-06`; lifecycle izin/background/koneksi dan threshold freshness dipisah ke `TD-37`. |
| `TD-29` | Matriks permission granular per route/aksi Admin & Manajer serta kebijakan MFA | Matriks: **TBD**; MFA: **Proposed** | `PRD_S:D-15`, `PRD_S:D-16`, `PRD1:TBD-011`. |
| `TD-30` | Penggantian Driver setelah perjalanan dimulai (`LP` Alt #7) & perubahan tujuan aktif (`LP` Alt #10) | **TBD (Nonaktif di MVP)** | `PRD_S:D-12`, `PRD_S:D-23`, `DP:D-21`, `PRD1:TBD-015`. |
| `TD-31` | Pemilihan baseline acceptance dan aturan crosswalk FR/NFR | **Confirmed — working baseline, dokumen draft** | Working baseline awal v1.1.4 dipilih 4 Desember 2026 dan diperbarui oleh CR-001 menjadi PRD active v1.2.0; nama/jabatan pengesah tidak tercatat. `Laporan Project.docx` tetap sumber ID/makna literal `LP:`; `PRD.md` v1.0 referensi sekunder. Keputusan `TBD` tetap terpisah. |
| `TD-32` | Cakupan teknis `LP:FR-22` (tinjauan manual MVP vs deteksi otomatis Fase 2, katalog sinyal, & sanksi) | **TBD** | `PRD_S:D-21`, `LP:FR-22`, `PRD1:FR-023`. |
| `TD-33` | Adopsi target skalabilitas `1.000 pengguna` & definisi metrik beban | **TBD** | `PRD_S:D-22`, `PRD_S:NFR-02` vs `LP:NFR-02/07`. |
| `TD-34` | Nonaktifnya pembayaran non-tunai pada MVP & keputusan aktivasi Payment Gateway (Midtrans) pada Fase 2 | Nonaktif di MVP: **Confirmed**; Aktivasi Fase 2: **TBD** | Brief pemilik & `DP:D-01` mengonfirmasi non-tunai tidak aktif di MVP; aktivasi dan penyedia gateway pada Fase 2 menunggu persetujuan (`PRD_S:D-01`, `PRD1:TBD-005`, `PRD1:TBD-006`, `LP:FR-16, 17`). |
| `TD-35` | Penyusunan & persetujuan dokumen desain turunan (`DESIGN_DRIVER.md`, `DESIGN_ADMIN.md`, `DESIGN_MANAGER.md`) serta penentuan nama/logo aplikasi & paket `design_system` | **TBD** | `DP:D-02, D-05..12, D-18`, `PRD_S:D-02, D-05`, `PRD1:TBD-001`. |
| `TD-36` | Mekanisme pemilihan kendaraan aktif untuk Driver multi-kendaraan, kriteria verifikasi kendaraan, kecocokan layanan, dan invariant penyimpanan | **TBD** | `LP:FR-03/10`, `PRD_S:AC-D04` (eligibility Online), usulan `drivers.active_vehicle_id` vs penanda kendaraan aktif; sumber belum menetapkan verifikasi kendaraan per kendaraan. Putuskan melalui `DATABASE.md`/`API_SPECIFICATION.md` sebelum matching dan UI Driver dikunci. |
| `TD-37` | Perilaku lokasi Driver saat app background, izin ditolak/dicabut, koneksi putus/pulih, threshold stale, dan sinkronisasi/replay | **TBD** | `LP:FR-13`, `LP:NFR-02`, `PRD_S:D-20`, `DP` Lampiran E; finalkan operasi & lifecycle di `DESIGN_DRIVER.md`/`API_SPECIFICATION.md` tanpa mengarang angka target. |

### 22.2 Crosswalk Kerja D-ID (`PRD_S` & `DP`) dan `TBD-ID` (`PRD.md`)

Pemetaan berikut disusun dari dokumen sumber yang tersedia dan merupakan crosswalk kerja, bukan klaim bahwa seluruh ID telah diverifikasi lengkap atau tidak ada yang terlewat. Verifikasi silang terhadap semua dokumen sumber dan pemilik keputusan tetap diperlukan sebelum crosswalk atau dokumen ini dinyatakan final.

- **Pemetaan `PRD_S:D-01`…`D-25` → `TD-ID`:**
  - `PRD_S:D-01` (Non-tunai/gateway) → `TD-34` | `PRD_S:D-02` (Tab Pelanggan) → `TD-35` | `PRD_S:D-03` (Penyedia peta) → `TD-07` | `PRD_S:D-04` (Layanan F2) → `TD-25` | `PRD_S:D-05` (Nama/logo) → `TD-35` | `PRD_S:D-06` (Keselamatan/Bantuan) → `TD-22` | `PRD_S:D-07` (Identitas/OTP) → `TD-08` | `PRD_S:D-08` (Sesi/pemulihan) → `TD-08, TD-09` | `PRD_S:D-09` (Pembatalan) → `TD-13` | `PRD_S:D-10` (Nomor dukungan/darurat) → `TD-22` | `PRD_S:D-11` (Menu Akun/profil) → `TD-22` | `PRD_S:D-12` (Ubah lokasi pasca-order) → `TD-30` | `PRD_S:D-13` (Area & matching) → `TD-12` | `PRD_S:D-14` (KPI Manajer) → `TD-23` | `PRD_S:D-15` (Hak unduh/ubah Manajer) → `TD-10, TD-23, TD-29` | `PRD_S:D-16` (Matriks izin Admin) → `TD-10, TD-26, TD-29` | `PRD_S:D-17` (Komisi & pendapatan Driver) → `TD-15` | `PRD_S:D-18` (Alur & konfirmasi Tunai) → `TD-03, TD-14` | `PRD_S:D-19` (Kanal notifikasi) → `TD-18` | `PRD_S:D-20` (Retensi/privasi lokasi) → `TD-19, TD-27, TD-28` | `PRD_S:D-21` (Cakupan FR-22) → `TD-32` | `PRD_S:D-22` (Metrik 1.000 pengguna) → `TD-33` | `PRD_S:D-23` (Kedatangan `DRIVER_ARRIVED`/timeout/pengganti/offline) → `TD-12, TD-13, TD-30` | `PRD_S:D-24` (Keluhan oleh Driver FR-20) → `TD-21` | `PRD_S:D-25` (Formula tarif Ojek/Mobil) → `TD-11`.
- **Pemetaan `DP:D-01`…`D-21` → `TD-ID`:**
  - `DP:D-01` → `TD-03, TD-34` | `DP:D-02` → `TD-35` | `DP:D-03` (Promo F1) → `TD-21` | `DP:D-04` (Chat vs telepon) → `TD-22` | `DP:D-05` (Penyedia peta) → `TD-07` | `DP:D-06` (Layanan F2) → `TD-25` | `DP:D-07` (Nama/logo) → `TD-35` | `DP:D-08` (Font Rubik) → `TD-35` | `DP:D-09` (Primary `#008A10`) → `TD-35` | `DP:D-10` (Dark mode F2) → `TD-35` | `DP:D-11` (Paket `design_system`) → `TD-35` | `DP:D-12` (Lokalisasi) → `TD-35` | `DP:D-13` (Baris rincian biaya) → `TD-11` | `DP:D-14` (Keselamatan tingkat 1–3) → `TD-22` | `DP:D-15` (Rating F1) → `TD-21` | `DP:D-16` (Login wajib & kanal OTP) → `TD-08, TD-09` | `DP:D-17` (Aturan & biaya pembatalan) → `TD-13` | `DP:D-18` (`minSdk`/`targetSdk`) → `TD-20` | `DP:D-19` (Saluran Bantuan & nomor darurat) → `TD-22` | `DP:D-20` (Isi menu Akun) → `TD-22` | `DP:D-21` (Ubah titik pasca-order & batas area) → `TD-12, TD-22, TD-30`.
- **Pemetaan `PRD1:TBD-001`…`TBD-020` → `TD-ID`:**
  - `TBD-001` → `TD-35` | `TBD-002` → `TD-08, TD-09` | `TBD-003` → `TD-20` | `TBD-004` → `TD-07` | `TBD-005, TBD-006` → `TD-34` | `TBD-007` → `TD-11, TD-15, TD-21` | `TBD-008` → `TD-10, TD-29` | `TBD-009` → `TD-23` | `TBD-010` → `TD-10, TD-23` | `TBD-011` → `TD-10, TD-29` | `TBD-012` → `TD-08` | `TBD-013` → `TD-12` | `TBD-014` → `TD-13` | `TBD-015` → `TD-30` | `TBD-016` → `TD-22` | `TBD-017` → `TD-21` | `TBD-018` → `TD-19, TD-27, TD-28` | `TBD-019` → `TD-12, TD-22` | `TBD-020` → `TD-19, TD-24, TD-33`.

> **Catatan pembaruan Revision 9:** pemetaan `PRD1:TBD-002`/`TBD-012` ke TD-08/09 dipertahankan sebagai traceability atas detail teknis dan implementasi yang masih terbuka. Bagian policy konseptual identitas, OTP, password, sesi dan pemulihan telah disetujui; status TBD pada crosswalk tidak membatalkan keputusan tersebut atau membuka gate TD-08/09.

### 22.3 Daftar Keputusan Pemilik yang Masih Diperlukan (Release & Phase Blockers)

| ID | Keputusan | Alasan | Pihak yang Perlu Menyetujui | Dampak Jika Belum Diputuskan |
|---|---|---|---|---|
| `TD-07` | Penyedia peta, geocoding, rute, dan ETA (`PRD_S:D-03`, `DP:D-05`) | Memengaruhi biaya operasional, akurasi jarak/tarif, SDK mobile, dan syarat atribusi | Pemilik Proyek, Teknis/Backend, Keuangan | Estimasi tarif, rute peta, dan `AppMapView` hanya dapat berjalan dengan stub/mock. |
| `TD-08`, `TD-09` | Policy konseptual identitas, OTP, password, sesi/perangkat dan recovery disetujui Revision 9; provider, token, schema, storage dan security production tetap TBD | Menentukan desain `users`/`otp_challenges`/session dan implementasi auth setelah gate | Produk, Backend, Keamanan | Policy produk tercatat; autentikasi, schema dan proteksi sesi runtime tetap BLOCKED oleh gate terkait. |
| `TD-11` | Formula tarif Ojek & Mobil, komponen biaya, pembulatan, & expiry estimasi (`PRD_S:D-25`, `DP:D-13`) | Menentukan kalkulasi harga server dan rincian `PriceSummary` | Manajemen, Bisnis, Keuangan, Backend | `POST /pricing/estimates` dan `POST /orders` tidak boleh menampilkan harga nyata. |
| `TD-14` | Aktor, waktu, bukti, & sengketa konfirmasi pembayaran Tunai (`PRD_S:D-18`) | Release gate MVP; `COMPLETED` tidak otomatis menandai uang sudah diterima | Operasional, Keuangan, Backend | Pembayaran Tunai selalu menggantung pada status belum dikonfirmasi; transaksi tidak dapat ditutup lunas. |
| `TD-15` | Formula komisi perusahaan, pendapatan bersih Driver, & dampak pembatalan (`PRD_S:D-17`) | Release gate MVP; dibutuhkan modul Driver dan laporan Manajer | Manajemen, Keuangan, Backend | `driver_earnings` dan laporan pendapatan/komisi Manajer tidak boleh menampilkan angka final. |
| `TD-12`, `TD-13`, `TD-30` | Parameter matching (radius, Haversine, timeout), aturan/biaya pembatalan, `DRIVER_ARRIVED`, & kebijakan ganti Driver/ubah tujuan (`PRD_S:D-09, D-13, D-23`, `DP:D-17`) | Mengatur perilaku inti matching dan transisi state machine order | Produk, Operasional, Bisnis, Backend | State machine dan worker timeout berisiko memicu sengketa tarif atau status order menggantung. |
| `TD-10`, `TD-29` | Matriks permission granular Admin/Manager, provisioning, dan permission ekspor Manager (`PRD_S:D-15/D-16`) | Menjaga pemisahan kewenangan dan akses data | Manajemen, Operasional, Keamanan | Tetapkan permission teknis; mutasi operasional Manager tetap tidak tersedia. CSV mengikuti kebijakan Phase 6F-A hanya setelah izin eksplisit. |
| `TD-18`, `TD-22` | Kanal/penyedia notifikasi (`PRD_S:D-19`), saluran Bantuan & nomor darurat (`PRD_S:D-06, D-10`, `DP:D-19`), & batas area layanan | Wajib agar notifikasi dan `HelpSheet` berfungsi tanpa data fiktif | Produk, Dukungan, Hukum, Backend | Notifikasi push/SMS tertunda dan tombol Bantuan/darurat tidak memiliki target terkonfigurasi. |
| `TD-21`, `TD-32` | Rating opsional dua arah dan pengaduan Customer/Driver sudah final; TD-21 menata acceptance/schema/permission. TD-32 tetap ruang lingkup fraud manual vs otomatis (`PRD_S:D-21`). | Pisahkan intake dari Bantuan (`AC-P11`) dan tindak lanjut Admin (`AC-A07`); jangan mengubah TD-32. | Produk, Operasional, Keamanan | Lengkapi detail teknis pengaduan; antrean aktivitas mencurigakan tetap sesuai TD-32. |
| `TD-16`, `TD-17`, `TD-27`, `TD-28`, `TD-19` | Pengesahan tabel `Proposed`, ORM/migrasi, storage dokumen privat, retensi data lokasi/dokumen (`PRD_S:D-20`), & frekuensi backup/RPO/RTO | Diperlukan sebelum penyusunan DDL `DATABASE.md` dan kepatuhan UU PDP | Backend, Keamanan, Hukum, Infrastruktur | Risiko skema DB berubah di tengah jalan, pembengkakan tabel lokasi, dan non-compliance privasi. |
| `TD-23`, `TD-33`, `TD-24`, `TD-20`, `TD-35` | KPI Manajer (`PRD_S:D-14`), definisi beban `1.000 pengguna` (`PRD_S:D-22`), target SLO/deployment, dukungan iOS/OS min, & penyusunan draft `DESIGN_DRIVER.md`, `DESIGN_ADMIN.md`, `DESIGN_MANAGER.md` yang tersedia | Diperlukan untuk acceptance Manajer di Fase 1D dan UAT/integrasi sistem di Fase 1E | Manajemen, Produk, Teknis, QA | Kriteria penerimaan laporan, load test/UAT dan dukungan perangkat tidak dapat ditetapkan sepenuhnya. |
| `TD-36`, `TD-37` | Pilihan/verifikasi kendaraan aktif serta lifecycle lokasi Driver (background, izin, offline, stale/replay) | Menentukan eligibility matching dan pengalaman perjalanan; persetujuan teknis/operasional diperlukan sebelum Fase 1B | Produk, Operasional Driver, Backend, Keamanan/Privasi | Driver multi-kendaraan dapat dipasangkan ke layanan salah atau lokasi usang disalahartikan sebagai live; Fase 1B tidak boleh menutup tanpa keputusan atau scope pengecualian. |

Dokumen ini hanya menjadi pedoman teknis. Implementasi kode aplikasi belum dilakukan.

## 23. CR-001 - Arsitektur Produk Empat Layanan

Versi Technical Plan 0.9, 6 Desember 2026. CR-001 merekonsiliasi scope tanpa mengubah implementasi aktif atau menjalankan migrasi. PRD_SistemTransportasiOnline.md v1.2.0 adalah PRD kanonis aktif; v1.1.4 adalah baseline historis pra-CR-001. PRD.md yang dirujuk dokumen lama tidak ditemukan di workspace.

### 23.1 Batas sistem dan modul backend

Satu backend Node.js/Express dan MySQL tetap menjadi sumber kebenaran. Empat klien tetap: Pelanggan Flutter, Driver Flutter, Admin React, Manajer React. Modul backend terpisah secara domain:

- service-catalog: OJEK, MOBIL, FOOD, DELIVERY, status ketersediaan dan metadata layanan.
- ride-orders/pricing: alur Ojek/Mobil dan formula ride yang mengikuti keputusan lama.
- food-catalog/orders: merchants, menu_items, food_orders/items; lifecycle merchant/order TBD.
- delivery-orders: shipment_details, quote, eligibility kendaraan/barang TBD.
- promotions: pengelolaan Admin, penayangan, validasi, redemption dan audit.
- payments, matching, tracking, notifications, support, admin-ops, manager-reports tetap terpisah menurut domain.
- SPK SAW tetap modul tersendiri untuk memilih Driver dan Pelanggan terbaik. Jangan campurkan skor SAW ke algoritma matching pesanan atau laporan Promo. Kriteria, bobot, periode, sumber data, peran dan mekanisme persetujuan mengikuti keputusan terdahulu; jika belum ada, tandai TBD.

#### Status keputusan CR-001

| Jenis | Keputusan/isi |
|---|---|
| **Ditetapkan** | Satu backend Node.js/Express + MySQL dan empat klien yang sudah ada; kode resmi OJEK, MOBIL, FOOD, DELIVERY; Promo untuk empat layanan; payment Tunai/QRIS/E-Wallet eksternal sesudah layanan dengan timeout lima menit, retry dan fallback Tunai; Manager 100% read-only; pemisahan status order/payment; SPK SAW modul tersendiri. |
| **Rancangan teknis** | Pemisahan domain layanan, reuse resource order/payment bersama bila kompatibel, validasi server, quote dan transaksi idempoten, pencatatan redemption serta RBAC default-deny dan audit mutasi. Rancangan ini Proposed sampai direview. |
| **TBD** | Fase aktivasi, aturan operasi Makanan/Kirim, merchant, tarif/quote, capability Driver, state khusus, payment baru, Promo rules, refund, integrasi eksternal serta kriteria/akses SAW yang belum ditemukan. Tidak ada nilai atau aturan baru yang diputuskan di sini. |

### 23.2 Matching Driver

Matching tetap server-side, atomik dan tercatat. Ojek/Mobil mempertahankan syarat kendaraan yang telah ada. FOOD memakai detail merchant/order yang disahkan; merchant acceptance dan urutan operasional TBD. DELIVERY hanya ditawarkan kepada Driver dengan capability/kendaraan yang disahkan; jenis kendaraan, radius dan aturan barang TBD. Jangan menganggap semua Driver/kendaraan layak untuk semua serviceCode. Timeout, retry dan status mengikuti backend; state transition baru tidak boleh diasumsikan.

### 23.3 Harga, Promo, dan transaksi

Ojek/Mobil mempertahankan keputusan tarif yang ada dan TD-11/D-25. Tarif menu Makanan dan tarif Kirim TBD; backend menolak order nyata tanpa quote sah. Promo melewati modul promotions dengan validasi serviceCode, quote/order reference, periode/terms, rule yang disetujui dan pencatatan redemption idempoten. Reservation/kuota hanya bila disahkan; aturan penggunaan tetap TBD. Klien tidak mengirim total tepercaya. Stacking, limit, expiry, pembatalan/refund/reversal TBD. Tunai, QRIS dan E-Wallet eksternal pascalayanan adalah requirement lintas layanan; integrasi payment FOOD/DELIVERY, provider, attempt dan webhook tetap gated oleh TBD-08/09. Order `COMPLETED` terpisah dari payment `PAID`.

### 23.4 Notifikasi, pembatalan, dan keamanan

Event notifikasi memakai event/order serviceCode dari server. Pembatalan dan refund memakai kebijakan per layanan yang belum ditetapkan; tidak menyamaratakan refund makanan dengan pembatalan ride. API memvalidasi role, ownership, assignment, idempotency, concurrency, permission Admin, minimisasi data dan audit log. Manajer read-only dan menerima agregat. Perubahan Promo/merchant/menu dan status sensitif diaudit; kanal, template, retry dan delivery guarantee eksternal TBD.

### 23.5 Database dan integrasi

DATABASE.md v0.2 mengusulkan merchants, menu_items, food_orders, food_order_items, shipment_details dan promo_redemptions dengan reuse services/orders/promos. Tidak ada migrasi dijalankan. Endpoint API v0.2 Proposed/Blocked sampai rule, permission, field dan transisi disetujui. Integrasi merchant, peta/routing, pembayaran dan notifikasi eksternal TBD. Endpoint lama tetap menjadi acuan untuk Ojek/Mobil dan proses bersama yang kompatibel.

### 23.6 Register TBD CR-001

CR001-TBD-01 merchant/menu dan operating model; 02 tarif Makanan/Kirim; 03 kendaraan/matching Kirim; 04 batas barang; 05 komisi; 06 pembatalan/refund; 07 aturan/kuota/limit/periode Promo; 08 pembayaran layanan baru/interaksi Promo; 09 integrasi pihak ketiga; 10 fase rilis; 11 state order/peran merchant. Tunai Ojek/Mobil dan keputusan lama lainnya tidak diubah.

## Riwayat Revisi

| Versi | Tanggal | Perubahan |
|---|---|---|
| 0.9 | 6 Desember 2026 | Menetapkan scope empat layanan dan Promo, arsitektur domain, matching/harga/Promo gated, keamanan, dan SPK SAW terpisah. |


## Addendum Sinkronisasi Final Requirement Lock (9 Desember 2026)

Addendum ini adalah pembacaan normatif terbaru untuk scope produk. TD Register §22.1 mempertahankan seluruh status TD persis sebagaimana tercatat; tidak ada status yang diputus ulang oleh addendum ini. Bila uraian lama konflik dengan Final Requirement Lock, uraian lama adalah catatan historis/teknis yang superseded untuk keputusan produk, tetapi tetap menjadi bukti status TD dan kebutuhan revisi register yang eksplisit.

### Keputusan produk final dan konsekuensi teknis

Empat layanan resmi dan Promo untuk empat layanan adalah scope final. QRIS/E-Wallet eksternal, pembayaran pascalayanan, timeout digital lima menit, retry, fallback Tunai, rating opsional dua arah, bukti Kirim foto/nama penerima, chat teks/location sharing, SOS dasar, Bantuan, pengaduan, alamat tersimpan/favorit, Audit Log, dan larangan mutasi operasional Manager juga final. Unduhan CSV Manager bersyarat mengikuti kebijakan Phase 6F-A. Tidak satu pun keputusan produk dengan sendirinya menyetujui schema, endpoint, provider, permission granular, atau rilis operasional.

### Rekonsiliasi TD-21 dan TD-34 tanpa perubahan status

- **TD-21:** baris register yang memuat “rating/keluhan mengikuti keputusan lama” tidak lagi menjadi sumber scope produk. Rating dua arah opsional dan pengaduan Customer/Driver adalah requirement final. TD-21 tetap terbuka sebagai keputusan teknis/penerimaan: acceptance, data, lifecycle, permission dan interaksi dengan scope lama `LP:FR-22` harus dipisahkan. TD-32 untuk aktivitas mencurigakan tidak berubah dan bukan persetujuan otomatis dari pengaduan.
- **TD-34:** status tercatatnya “nonaktif MVP Confirmed / aktivasi Fase 2 TBD” dipertahankan apa adanya di register sebagai konflik teknis yang belum diperbarui. Itu tidak membatalkan metode QRIS/E-Wallet dan lifecycle yang disetujui. Perlu keputusan teknis yang eksplisit untuk provider, callback/webhook, attempt, status provider, batas retry, idempotensi dan urutan aktivasi. Sampai kontrak dan persyaratan operasional lengkap, endpoint digital tetap GATED/BLOCKED; ini bukan pengembalian scope produk ke Fase 2.

### CR001-TBD yang diselaraskan

| ID | Interpretasi setelah Final Requirement Lock | Yang masih TBD |
|---|---|---|
| CR001-TBD-07 | Promo adalah fitur resmi untuk OJEK, MOBIL, FOOD, DELIVERY; bukan pilihan apakah Promo masuk produk. | Eligibility, stacking, kuota/limit, masa/periode, reservasi/expiry, perhitungan dan reversal. |
| CR001-TBD-08 | Alur digital pascalayanan termasuk requirement; berlaku pada keputusan pembayaran lintas layanan. Untuk FOOD/DELIVERY, metode dan hubungannya dengan Promo juga harus dirancang. | Provider, protokol, payment attempts, maksimum retry, idempotensi, callback/webhook, settlement dan interaksi refund/void/sengketa. Timeout digital 5 menit, retry dan fallback Tunai telah disetujui dan tidak TBD. |
| CR001-TBD-10 | Empat layanan dan Promo sudah final di katalog produk; TBD-10 hanya menyangkut fase rilis/operasi dan kriteria aktivasi. | Urutan tanggal/fase operasi, kriteria kesiapan dan rollout tiap layanan/Promo. Tidak menurunkan scope final. |

Rincian merchant, harga, matching, kendaraan/barang, komisi, cancellation dan service lifecycle tetap CR001-TBD-01…06/11. Pengaduan tidak lagi menunggu keputusan apakah aktor Customer/Driver termasuk; detail penerimaan, SLA, alur tindak lanjut dan acceptance masih harus dirancang. Kebijakan refund, void, dan sengketa atas payment digital terverifikasi tetap **NEEDS OWNER APPROVAL**.

### Status kerja endpoint dan database

Gunakan status API ACTIVE/PROPOSED/GATED/BLOCKED sesuai bukti implementasi (API addendum). Di DB, “CONFIRMED” hanya untuk kebutuhan produk, bukan persetujuan tabel/schema. Kandidat entitas dan field baru pada `DATABASE.md` berstatus konseptual, Proposed, TBD atau Gated; bukan schema final dan tidak mengubah manifest/migration.

### CR-001 traceability tambahan

Requirement FR-32…41 (PRD addendum) memperluas crosswalk CR-001 tanpa mengubah FR-25…31. TBD-07/08/10 dipakai hanya untuk aturan Promo, desain teknis pembayaran, dan fase aktivasi. Status setiap TD dan CR tetap harus diubah manual oleh pemilik berwenang bila mereka menyetujui keputusan tersebut.
