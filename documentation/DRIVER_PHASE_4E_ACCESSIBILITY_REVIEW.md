# Driver Phase 4E - Accessibility Review

**Target:** `FrontEnd/driver`  
**Screens:** SCR-DRV-012 through SCR-DRV-015  
**Review date:** 11 December 2026  
**Design:** Urban Prestige - Burnished Amber  
**Status:** Review complete; Phase 4F not started

## Ringkasan

Review memeriksa warna teks/background, badge/status, tombol, semantic tree, focusability, ukuran target, konsistensi visual, empty/error states, navigasi, lifecycle payment, gate, dan inventory route. Satu temuan diperbaiki secara minimal: tab bottom navigation sebelumnya tidak mengekspos status selected, label, aksi button, dan fokus secara eksplisit pada semantic node. Sekarang tiap tab memiliki semantics button berlabel, state selected, action tap, dan focusable; InkWell tetap menangani input keyboard/touch tanpa duplikasi semantik anak.

Tidak ada perubahan fitur bisnis, lifecycle order, model/status payment, route, atau metadata gate.

## Hasil per pemeriksaan

| Pemeriksaan | Hasil | Bukti |
|---|---|---|
| Kontras teks normal dan besar | **PASS** | Rasio dihitung dari nilai sRGB token dengan formula relative luminance WCAG. Seluruh pasangan teks terpakai di bawah ini mencapai sekurangnya 4.5:1; jadi juga memenuhi teks besar 3:1. |
| Badge dan status | **PASS** | Rasio warna foreground/background badge success 6.49:1, info 6.59:1, warning 5.41:1, error 6.80:1, neutral charcoal/warm-well 13.75:1. Label badge berukuran 12sp diperlakukan sebagai teks normal. |
| Tombol dan navigasi | **PASS** | Teks putih di atas navy 14.12:1; navy di atas putih 14.12:1; muted nav di atas putih 7.43:1; amber #B45309 di atas putih 5.02:1. Warna bright amber #D97706 tidak dipakai sebagai teks pada empat screen ini, hanya aksen/border. |
| Gated banner dan error surface | **PASS** | Accent-on-tint #78350F/#FEF3C7 8.15:1; error #991B1B/#FEE2E2 6.80:1. |
| Semantic label/screen reader | **PASS** | Test Flutter semantics tree memeriksa tab Riwayat sebagai button dengan label Riwayat, aksi tap, dan state selected. Button dan card aksi lain memakai label teks/semantics bawaan Material. |
| Focusability | **PASS** | Bottom navigation ditandai focusable secara eksplisit dan InkWell `canRequestFocus` diuji true. Button, ChoiceChip/ActionChip, dan AppCard tappable memakai kontrol Material/InkWell yang focusable. |
| Ukuran target interaktif | **PASS** | Tab Riwayat diukur minimal 48×48 dp oleh widget test; bottom navigation memiliki minHeight 60 dp. Tombol utama 52/56 dp dan sekunder 48 dp. Chip mengikuti padded Material tap target. |
| Konsistensi Urban Prestige Burnished Amber | **PASS** | Screens menggunakan token navy #162B4D, warm surfaces #FAF8F5/#FFFFFF, charcoal #1E242B, amber #B45309; visual hierarchy dan motion kecil yang sudah ada dipertahankan. Tidak ada warna hard-coded atau dekorasi visual baru. |
| Empty state | **PASS** | Earnings tanpa completed orders menampilkan empty/gated state. Riwayat kosong memberi aksi kembali ke Beranda. |
| Error state dan navigasi | **PASS** | Test memeriksa summary order invalid -> Beranda, detail riwayat invalid -> retry ke daftar riwayat kosong -> Beranda. Test alur completion -> detail riwayat tetap lulus. |
| Payment tetap PENDING | **PASS** | Widget/controller test memastikan `DriverPaymentStatus.pending`, label PENDING; tidak ada `driver_cash_confirm` atau label Lunas. Model tetap hanya memiliki status `pending`. |
| TD-11, TD-14, TD-15 | **PASS** | Route metadata dan UI copy menyebut gate; test inventory memeriksa TD-14 SCR-012 dan TD-15 SCR-015, sementara TD-11 diperiksa pada SCR-DRV-011. Tidak ada tarif, transaksi, komisi, atau pendapatan numerik. Metadata tidak diubah. |
| Inventory 18 route | **PASS** | Test memastikan 18 code/path unik dan merender semua route tanpa router exception. |
| `flutter analyze` | **PASS** | Tidak ada issue. |
| `flutter test --reporter=expanded` | **PASS** | 28 test lulus. Termasuk test existing Phase 4A-4E dan review accessibility. |
| TalkBack pada perangkat Android | **FAIL** | Belum diuji pada emulator/perangkat dengan TalkBack aktif. Semantic tree Flutter teruji, tetapi pembacaan lisan aktual dan urutan fokus pada perangkat perlu verifikasi sebelum release. |

## Bukti rasio kontras

| Teks/foreground | Background | Rasio | Kriteria normal 4.5:1 |
|---|---|---:|---|
| Charcoal #1E242B | Warm Off-White #FAF8F5 | 14.76:1 | PASS |
| Charcoal muted #4E5661 | White #FFFFFF | 7.43:1 | PASS |
| Navy #162B4D | White #FFFFFF | 14.12:1 | PASS |
| Amber #B45309 | White #FFFFFF | 5.02:1 | PASS |
| Accent-on-tint #78350F | #FEF3C7 | 8.15:1 | PASS |
| Success #166534 | #DCFCE7 | 6.49:1 | PASS |
| Info #075985 | #E0F2FE | 6.59:1 | PASS |
| Warning #8A5A00 | #FFF4D6 | 5.41:1 | PASS |
| Error #991B1B | #FEE2E2 | 6.80:1 | PASS |
| Disabled text #4E5661 | #F3F0EA | 6.53:1 | PASS |

Accent bright #D97706 terhadap white adalah 3.19:1 dan terhadap amber tint #FEF3C7 adalah 2.86:1. Dalam scope ini ia hanya digunakan sebagai aksen/border non-text; tidak dipakai untuk label, copy status, atau teks tombol. Warm border #E5E1D8 juga merupakan pemisah visual dekoratif, bukan satu-satunya penanda status/aksi. Rasio non-text dekoratif tersebut tidak dipakai untuk menyimpulkan kontras teks.

## Temuan dan perubahan minimal

- **Temuan:** bottom navigation sebelumnya hanya menunjukkan tab aktif lewat garis amber/icon, tetapi tidak memberikan state selected eksplisit pada semantic node.
- **Perbaikan:** `DriverBottomNav` kini memberikan label, role button, aksi tap, status selected, dan focusable pada semantics wrapper, dengan subtree visual dikecualikan dari duplikasi screen reader. InkWell tetap menerima tap/keyboard focus.
- **Validasi:** widget test memeriksa semantic label, button role, aksi tap, selected state, canRequestFocus, serta ukuran tab 48×48 dp.
- Tidak ditemukan perubahan status payment, lifecycle, atau gate.
- Pemeriksaan kontras dilakukan dengan kalkulasi token yang dipakai dan inspeksi pemakaian warna; tidak ada screenshot/golden audit.
- Test layout Phase 4E yang tersedia juga meliputi 320×480, 320×640, 360×640, 400×689, dan 412×915; test navigasi/error state tambahan tidak menangkap exception.

## File yang diubah

- `FrontEnd/driver/lib/core/widgets/driver_bottom_nav.dart`: semantik selected/button/label/focus pada tab navigasi.
- `FrontEnd/driver/test/widget_test.dart`: test semantics dan ukuran target, serta empty/error state navigation.
- `documentation/DRIVER_PHASE_4E_ACCESSIBILITY_REVIEW.md`: laporan ini.

Tidak ada dependency, fitur bisnis, pembayaran, gate, route, atau konfigurasi Android yang diubah.

## Batas fase

Phase 4F belum dimulai. Tunggu review berikutnya.
