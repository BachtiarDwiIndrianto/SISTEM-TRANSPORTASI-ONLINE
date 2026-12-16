# CUSTOMER PHASE 3C RESPONSIVE FIX REPORT

**Proyek:** OJEK ONLINE (Customer App)
**Target:** `FrontEnd/pelanggan`
**Platform uji:** Flutter Web (Chrome viewport) + Flutter widget test
**Tanggal:** 9 Desember 2026
**Lingkup:** Perbaikan overflow responsif Tahap 3C, tanpa fitur Tahap 3D dan tanpa perubahan jumlah 27 screen atau route

---

## 1. Ringkasan Eksekutif

Console Chrome melaporkan tiga kelompok masalah: overflow horizontal 5.9 px pada `Row` di `transport_primitives.dart` baris 35, overflow vertikal sekitar 50 px pada satu layout, dan exception overflow berulang. Semua sumber berhasil ditelusuri dengan mereproduksi overflow di widget test, bukan menebak dari pesan konsol.

Empat sumber overflow ditemukan dan diperbaiki:

1. `ServiceCard` header row (horizontal) pada kartu grid 2 kolom.
2. `AppMapStubView` (vertikal) pada seluruh layar placeholder `/ride/*`.
3. `PriceSummary` (horizontal) pada seluruh layar placeholder `/ride/*`.
4. Tinggi tetap `SizedBox(height: 420)` pada bottom sheet "Daftar 27 Layar" (vertikal pada viewport pendek).

Setelah perbaikan, seluruh 27 route bersih dari RenderFlex overflow pada 5 ukuran viewport, termasuk 320×640, 400×689, dan 412×915. `dart format .`, `flutter analyze`, `flutter test`, dan `flutter build web` lulus.

---

## 2. Metodologi Pemeriksaan

Penyebab tidak ditentukan dari tebakan. Langkah yang dilakukan:

1. Membaca kode aktual seluruh screen Customer (`home`, `login/OTP`, `location permission`, dan seluruh route fondasi).
2. Membuat probe test sementara yang memasang `FlutterError.onError` untuk menangkap setiap `RenderFlex overflowed` beserta rantai widget `debugCreator`, lalu membuka dan menggulir setiap layar sampai bawah.
3. Probe menjalankan seluruh 27 route pada 10 ukuran viewport: 320×640, 400×689, 412×915, 320×568, 360×640, 360×800, 390×844, 412×892, 320×480, dan 800×600.
4. Probe terpisah menguji bottom sheet pada tinggi 640, 600, 560, 520, 480, dan 460 untuk mengonfirmasi batas tinggi layout.
5. Probe sementara dihapus setelah diagnosis, lalu diganti regression test permanen `test/phase_3c_responsive_layout_test.dart`.

Catatan angka: widget test memakai font fallback pengujian yang glyph-nya jauh lebih lebar dari font tampilan di Chrome, sehingga besar overflow di test lebih besar dari 5.9 px yang terlihat di console. Rantai widget, file, dan baris penyebab tetap identik.

---

## 3. Penyebab Setiap Overflow

### 3.1 Overflow horizontal 5.9 px, `transport_primitives.dart` baris 35

**Widget:** `ServiceCard` > `AppCard` > `Column` > `Row` (ikon 44 px + `Spacer` + `StatusBadge`).

**Penyebab:** `Row` memakai lebar maksimum yang tersedia dari kartu grid 2 kolom. Pada viewport 400 px, konten kartu hanya 144 px. Ikon 44 px, `Spacer`, dan badge status "Placeholder" tidak dapat mengecil karena `StatusBadge` dibiarkan selebar natural. `Spacer` tidak boleh bernilai negatif, sehingga sisa 5.9 px terpotong ke luar batas.

**Bukti sebelum perbaikan (widget test):**

| Viewport | Overflow `ServiceCard` |
|---|---|
| 320×640 | 0 (grid 1 kolom, karena lebar section < 320 px) |
| 400×689 | 75 px kanan (font test), 144 px maxWidth |
| 412×915 | 69 px kanan |
| 360×640 | 95 px kanan |

### 3.2 Overflow vertikal pada `AppMapStubView`

**Widget:** `transport_primitives.dart` > `AppMapStubView` > `Column` dengan `mainAxisAlignment: spaceBetween` di dalam `Container` bertinggi tetap (`height: 150` dari `foundation_screen.dart`).

**Penyebab:** Tinggi container dipatok tetap, sedangkan tiga anak `Column` (badge, paragraf penjelasan, label atribusi) bertambah tinggi ketika teks membungkus lebih banyak baris pada layar sempit. Konten yang dibutuhkan 158 sampai 222 px dipaksa masuk ke 118 px ruang dalam, sehingga terjadi overflow vertikal.

**Bukti sebelum perbaikan (widget test), seluruh 7 layar `/ride/*`:**

| Viewport | Overflow vertikal |
|---|---|
| 320×640 | 72 px |
| 360×640 | 40 px |
| 390×844 | 40 px |
| 400×689 | 8 px |
| 412×915 | 8 px |

Ini adalah sumber overflow vertikal yang berulang pada layar placeholder perjalanan, yang di console tampil berkali-kali karena 7 route memakai widget yang sama.

### 3.3 Overflow horizontal pada `PriceSummary`

**Widget:** `transport_primitives.dart` > `PriceSummary` > `Row` "Metode pembayaran" dan `Row` "Tarif server".

**Penyebab:** Kedua `Row` memakai `mainAxisAlignment: spaceBetween` dengan `Text` pertama yang tidak fleksibel dan `Text` kedua yang tidak dibatasi pada baris pertama. Label pembayaran ("Tunai (Aktif MVP)") lebih panjang dari sisa lebar kartu, sehingga meluber ke kanan. Baris kedua hanya setengah aman karena nilainya sudah memakai `Flexible`, tetapi labelnya belum.

**Bukti sebelum perbaikan (widget test), seluruh 7 layar `/ride/*`:**

| Viewport | Overflow horizontal `PriceSummary` |
|---|---|
| 320×640 | 222 px |
| 360×640 | 182 px |
| 390×844 | 152 px |
| 400×689 | 142 px |
| 412×915 | 130 px |

### 3.4 Overflow vertikal bottom sheet "Daftar 27 Layar"

**Widget:** `customer_home_screen.dart` > `_showRouteDirectory` > `AppBottomSheet` > `SizedBox(height: 420)`.

**Penyebab:** Tinggi isi sheet dipatok 420 px. Total tinggi sheet sebelum perbaikan adalah 420 + 12 (padding atas) + 4 (handle) + 16 (jarak) + 24 (padding bawah) = 476 px. Ketika viewport lebih pendek dari 476 px, `Column` di dalam sheet tidak dapat mengecil dan overflow ke bawah.

**Bukti sebelum perbaikan:** probe mengukur overflow 16 px pada tinggi viewport 460 px, dan bersih pada 480 px. Dengan rumus total 476 px, viewport 426 px menghasilkan overflow 50 px. Angka 50 px ini adalah rekonstruksi aritmetis dari total tinggi terukur, bukan pembacaan langsung console Chrome, dan konsisten dengan laporan overflow vertikal 50 px.

Temuan 3.4 bukan hasil tebakan: batasnya direproduksi langsung pada beberapa tinggi viewport sebelum diperbaiki.

---

## 4. File dan Widget yang Diperbaiki

| File | Widget | Perbaikan |
|---|---|---|
| `FrontEnd/pelanggan/lib/core/widgets/transport_primitives.dart` | `ServiceCard` header | `Row` + `Spacer` diganti `Wrap` dengan `spaceBetween` |
| `FrontEnd/pelanggan/lib/core/widgets/transport_primitives.dart` | `AppMapStubView` | `height` tetap diganti `BoxConstraints(minHeight: height)` |
| `FrontEnd/pelanggan/lib/core/widgets/transport_primitives.dart` | `PriceSummary` dua baris | Label dan nilai memakai `Flexible` dengan faktor 3:2 dan `spaceBetween` |
| `FrontEnd/pelanggan/lib/features/home/customer_home_screen.dart` | `_showRouteDirectory` | Tinggi sheet dibatasi dari tinggi viewport (`72%`, clamp 240 sampai 420 px) |
| `FrontEnd/pelanggan/test/phase_3c_responsive_layout_test.dart` | Regression test baru | Menguji seluruh 27 route, state Beranda, sheet, dan alur login/OTP pada 5 viewport |

Tidak ada route baru, tidak ada screen baru, tidak ada perubahan jumlah 27 screen, dan tidak ada fitur Tahap 3D. Tidak ada file di luar Customer App yang diubah selain laporan ini.

---

## 5. Perubahan yang Dilakukan

### 5.1 `ServiceCard` header

```dart
Wrap(
  spacing: AppSpacing.sm,
  runSpacing: AppSpacing.sm,
  alignment: WrapAlignment.spaceBetween,
  crossAxisAlignment: WrapCrossAlignment.start,
  children: [
    Container(width: 44, height: 44, ...),
    StatusBadge(label: ..., icon: ..., tone: ...),
  ],
)
```

Saat ikon dan badge muat dalam satu baris, `WrapAlignment.spaceBetween` mempertahankan desain lama: ikon di kiri dan badge di kanan. Saat kartu terlalu sempit, badge turun ke baris berikutnya. Tidak ada `ClipRect`, tidak ada ellipsis, dan tidak ada konten yang dihapus. Tinggi kartu mengikuti konten dan tetap disamakan oleh `IntrinsicHeight` pada grid Beranda.

### 5.2 `AppMapStubView`

```dart
Container(
  width: double.infinity,
  constraints: BoxConstraints(minHeight: height),
  padding: const EdgeInsets.all(AppSpacing.lg),
  ...
)
```

Tinggi 150/180 px kini menjadi tinggi minimum, bukan tinggi tetap. Tampilan stub peta tetap sama pada layar lebar, dan bertambah tinggi hanya ketika teks benar-benar membutuhkan ruang tambahan.

### 5.3 `PriceSummary`

```dart
Row(
  crossAxisAlignment: CrossAxisAlignment.start,
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: [
    const Flexible(flex: 3, child: Text('Metode pembayaran', ...)),
    const SizedBox(width: AppSpacing.md),
    Flexible(flex: 2, child: Text(paymentMethodLabel, textAlign: TextAlign.end, ...)),
  ],
)
```

Pola yang sama diterapkan pada baris "Tarif server". Label berada di kiri, nilai tetap rata kanan, dan keduanya membungkus teks alih-alih meluber.

### 5.4 Bottom sheet "Daftar 27 Layar"

```dart
final sheetHeight = (MediaQuery.sizeOf(context).height * 0.72).clamp(240.0, 420.0);

return AppBottomSheet.show<void>(
  context: context,
  child: SizedBox(
    height: sheetHeight,
    child: Column(
      children: [
        ...,
        Expanded(child: ListView.separated(...)),
      ],
    ),
  ),
);
```

Pada layar tinggi, sheet tetap 420 px seperti desain awal. Pada viewport pendek, sheet mengecil dan daftar 27 layar tetap dapat digulir. Tidak ada konten yang dipotong.

---

## 6. Hasil Validasi

Semua perintah dijalankan pada direktori `FrontEnd/pelanggan`.

| Perintah | Hasil |
|---|---|
| `dart format .` | `Formatted 33 files (0 changed)`, exit code 0 |
| `flutter analyze` | `No issues found!`, exit code 0 |
| `flutter test` | `17/17` test lulus (`All tests passed!`), exit code 0 |
| `flutter build web` | `√ Built build\web`, exit code 0 (kompilasi 157.7 detik) |

Test yang dijalankan mencakup 12 test lama (inventaris 27 layar, tema, navigasi, auth/OTP, izin lokasi, beranda, dan route pembayaran) ditambah 5 test responsif baru, satu per viewport.

### Matriks viewport setelah perbaikan

Regression test baru membuka dan menggulir seluruh 27 route, membuka bottom sheet "Daftar 27 Layar", serta menguji state Beranda (pesanan aktif, tanpa pesanan, offline, loading, error) dan alur login/OTP (error validasi, error OTP).

| Viewport | Status | RenderFlex overflow |
|---|---|---|
| 320×640 | PASS | 0 |
| 400×689 | PASS | 0 |
| 412×915 | PASS | 0 |
| 360×640 (tambahan) | PASS | 0 |
| 320×480 (tambahan) | PASS | 0 |

Probe diagnosis juga memastikan seluruh route bersih pada 320×568, 360×800, 390×844, 412×892, dan 800×600. Bottom sheet diverifikasi bersih pada tinggi 640, 600, 560, 520, 480, dan 460.

---

## 7. Status Akhir

**PASS untuk lingkup perbaikan overflow responsif.**

Seluruh overflow yang dilaporkan di console telah ditelusuri ke widget sumber, diperbaiki dengan primitif layout Flutter yang tepat (`Wrap`, `Flexible`, constraints minimum, dan tinggi adaptif), dan diverifikasi ulang pada 27 route serta ukuran viewport yang diminta. Tidak ada overflow yang disembunyikan dengan `ClipRect` dan tidak ada konten, fungsi, atau navigasi yang dihapus.

---

## 8. Masalah yang Masih Tersisa

1. **Pengujian Chrome langsung:** sesi ini tidak menjalankan `flutter run -d chrome` dan tidak membaca console browser secara langsung. Validasi viewport dilakukan lewat widget test pada ukuran logis yang sama (320×640, 400×689, 412×915), yang menangkap `RenderFlex overflow` dari render tree. Verifikasi visual manual di Chrome tetap disarankan.
2. **Font aset lokal:** `Outfit`, `Plus Jakarta Sans`, dan `JetBrains Mono` masih berupa fallback sistem. Ini kondisi lama di luar lingkup perbaikan dan dapat sedikit mengubah lebar teks dibanding desain final.
3. **Skala teks aksesibilitas besar:** matriks uji memakai skala teks normal. Layout sekarang membungkus konten, bukan memotongnya, tetapi skala teks ekstrem (misalnya 200%) belum masuk matriks uji.
4. **Route placeholder:** layar `/ride/*`, `/food/*`, `/delivery/*`, `/payment/*`, dan lainnya tetap memakai `CustomerFoundationScreen` sesuai batas Tahap 3C. Fitur operasionalnya belum diimplementasikan dan tidak dikerjakan pada perbaikan ini.
