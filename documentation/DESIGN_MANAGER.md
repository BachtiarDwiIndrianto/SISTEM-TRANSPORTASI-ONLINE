# Design Manager

**Status:** pedoman desain aktif untuk fondasi Manager DEMO, diselaraskan dengan Design Freeze Urban Prestige — Burnished Amber. Dokumen ini tidak mengesahkan integrasi, KPI, rumus bisnis, autentikasi, atau hak operasi.

## Sumber dan prioritas

Gunakan `DESIGN_FREEZE_FINAL.md` untuk identitas visual dan `FEATURE_TO_SCREEN_MATRIX_FINAL.md` untuk inventaris serta nama resmi screen. Matrix menjadi acuan inventaris; status source di bawah hanya melaporkan implementasi aktual. `DESIGN_ADMIN.md` menjadi referensi konsistensi sistem visual lintas aplikasi, bukan sumber fungsi Manager. ID Stitch hanya dicantumkan jika dapat diverifikasi dari dokumen atau source; nilai yang tidak tercantum ditandai belum terverifikasi.

## Identitas visual

Nama desain: **Urban Prestige — Burnished Amber**. Implementasi token berada di `FrontEnd/Manager/src/styles/tokens.css`.

| Peran | Token aktual | Nilai |
|---|---|---|
| Anchor visual Deep Navy | `--color-primary` | `#162b4d` |
| Warm Amber | `--color-accent`, `--color-accent-bright`, `--color-accent-tint`, `--color-accent-on-tint` | `#b45309`, `#d97706`, `#fef3c7`, `#78350f` |
| Warm Off-White | `--color-background` | `#faf8f5` |
| Surface | `--color-surface`, `--color-surface-well` | `#ffffff`, `#f3f0ea` |
| Charcoal | `--color-text-primary` | `#1e242b` |
| Teks sekunder | `--color-text-secondary` | `#4e5661` |
| Display | `--font-display` | Outfit, dengan fallback sistem |
| Teks UI | `--font-sans` | Plus Jakarta Sans, dengan fallback sistem |
| Data/tabular | `--font-mono` | JetBrains Mono, dengan fallback monospace |

Dokumentasi ini menyalin nilai dari source token. Ketersediaan font lokal/font runtime tidak diverifikasi di sini. Token Stitch atau ID proyek Stitch belum diverifikasi dan tidak direka.

## Shell dan komponen

Implementasi saat ini memakai sidebar Manager berkelompok, topbar, main landmark, badge read-only/DEMO, `PageHeader`, `Breadcrumbs`, `SectionHeader`, `SummaryCard` status, `DataTable`, `SearchField`, `FilterBar`, `StatusBadge`, serta state loading, empty, error, offline, not-found, read-only, dan gated. Keberadaan komponen reusable tidak berarti screen analitik telah diimplementasikan atau datanya tersedia. Login berada di luar shell. Drawer layar kecil menggunakan dialog modal, kontrol tutup, perangkap Tab, Escape, dan pengembalian fokus ke pemicu. Route yang tidak dikenal menampilkan halaman tidak ditemukan. Semua halaman memakai heading utama; route change memindahkan fokus ke heading yang ditandai.

Breakpoint drawer diimplementasikan pada lebar maksimum 1023 px. Pada layar lebih sempit konten halaman harus tetap dapat dibaca; tabel dapat menggulir di dalam pembungkusnya. Tidak boleh terjadi overflow horizontal pada halaman. Perilaku lintas viewport tetap perlu diuji runtime sebelum dinyatakan terverifikasi.

## Inventaris resmi

Matrix adalah sumber kebenaran untuk nama dan jumlah. Source registry memuat 10 entri; MGR-010 dicatat untuk perencanaan, tetapi belum memiliki path karena route belum ditetapkan oleh sumber yang diperiksa. Screen MGR-010 belum diimplementasikan.

| ID | Screen resmi | Route source saat ini | Status implementasi |
|---|---|---|---|
| MGR-002 | Dashboard Manajer (Read-Only) | `/dashboard` | Fondasi/dashboard placeholder; tidak ada data bisnis live |
| MGR-001 | Login Manajer | `/login` | Placeholder informasi; autentikasi tidak tersedia, tidak membuat sesi |
| MGR-003 | Analisis Operasional & Perjalanan | `/analytics/operations` | Struktur kesiapan data; metrik dan sumber agregat belum tersedia (TD-23) |
| MGR-004 | Analisis Driver | `/analytics/drivers` | Struktur kesiapan data agregat; metrik Driver belum tersedia (TD-23) |
| MGR-005 | Analisis Pelanggan | `/analytics/customers` | Struktur kesiapan data; analisis yang diizinkan dan sumbernya belum ditetapkan (TD-23) |
| MGR-006 | Laporan Pendapatan | `/reports/revenue` | Struktur kesiapan laporan read-only; data finansial tidak dimuat (TD-14/TD-15/TD-23) |
| MGR-007 | Laporan Perusahaan & Ekspor | `/reports/company` | Halaman status DEMO read-only; data belum tersedia. CSV bersyarat mengikuti kebijakan Phase 6F-A dan belum diimplementasikan |
| MGR-008 | Notifikasi Manajer | `/notifications` | Placeholder fondasi; tidak terhubung push |
| MGR-009 | Profil & Sesi Manajer | `/profile` | Placeholder; autentikasi/sesi belum tersedia |
| MGR-010 | Performa Merchant & Operasional Makanan | Belum ditetapkan | Rencana saja; screen belum diimplementasikan |

ID MGR-002 untuk dashboard berasal dari dokumentasi/source Manager; Matrix menetapkan nama screen resmi. ID Stitch untuk baris yang tidak menyediakannya secara eksplisit tetap belum terverifikasi.

## Read-only, privasi, dan DEMO

Manager hanya untuk pemantauan dan analisis baca-saja. Filter, pencarian, navigasi, tab, dan pengaturan tampilan boleh bersifat lokal. Tidak disediakan mutasi data pelanggan/driver, persetujuan verifikasi, perubahan tarif/komisi/promo/layanan, perubahan order/pembayaran, pemrosesan keluhan, pengelolaan merchant/menu, refund, pelunasan, atau konfigurasi operasional.

Jangan tampilkan dokumen identitas, kontak atau alamat pribadi lengkap, koordinat GPS individu, kredensial, atau data pembayaran sensitif. Gunakan hanya fixture sintetis bila kelak disetujui untuk tampilan. Dalam fondasi saat ini tidak ada fixture analitik yang dianggap data produksi.

Mode berjalan adalah DEMO lokal. Backend, API, database, autentikasi, GPS/live tracking, payment gateway, notifikasi eksternal, dan layanan pihak ketiga tidak tersedia. Login menjelaskan keterbatasan ini; tautan dashboard hanya navigasi pratinjau lokal, bukan login atau sesi terverifikasi. Source DEMO tidak boleh mengirim request jaringan.

## Decision gate terkunci

Decision gate tetap mengikuti dokumen keputusan proyek dan tidak diubah oleh pedoman visual ini. Antara lain, definisi KPI/periode/agregasi `TD-23`, aturan pendapatan/komisi `TD-14` dan `TD-15`, tarif `TD-11`, permission akses/ekspor `TD-10` dan `TD-29`, serta autentikasi/sesi dan keputusan terkait `TD-09`/`TD-26` tetap mengikuti status sumber. Manager tetap tidak melakukan mutasi data operasional. Ekspor CSV hanya dapat tersedia bila sumber dan data valid, permission mengizinkan, dan gate relevan terpenuhi; lihat `MANAGER_CSV_EXPORT_POLICY.md`. Jangan menurunkan rumus, data, atau izin dari rancangan API lama.

## Referensi historis/obsolete

> Spesifikasi palet hijau, identitas visual lama, Rubik sebagai font Manager, inventaris sembilan screen, endpoint `/api/v1/manager/*` dan klaim integrasi/auth lama merupakan materi historis dari draf sebelumnya. Materi tersebut bukan kontrak implementasi aktif dan tidak boleh dijadikan dasar untuk mengaktifkan layanan. Endpoint yang ada dalam dokumen API tetap rancangan dokumentasi sampai keputusan dan implementasi terpisah disetujui.

Nilai dial, token Stitch, endpoint aktif, KPI, rumus komisi/tarif, maupun keputusan produk lain yang tidak dapat diverifikasi dari Design Freeze, Matrix, dan source aktif ditandai belum terverifikasi atau `BELUM DITETAPKAN`, bukan diasumsikan.
