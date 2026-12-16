# Use Case Diagram ? Sistem Transportasi Online

> **Addendum Design Freeze Final (9 Desember 2026):** cakupan dan pemetaan screen resmi mengikuti [Design Freeze Final](DESIGN_FREEZE_FINAL.md), [Master Feature List Final](MASTER_FEATURE_LIST_FINAL.md), dan [Feature-to-Screen Matrix Final](FEATURE_TO_SCREEN_MATRIX_FINAL.md). Pernyataan cakupan lama yang bertentangan telah superseded; keputusan TD/API/database tidak berubah.

**Versi:** 1.0.0 (CR-001)  
**Tanggal revisi:** 6 Desember 2026  
**Status:** Rancangan sinkron dengan PRD v1.2.0. Merchant dan beberapa operasi baru masih TBD.

Aktor aplikasi: Pelanggan (Flutter), Driver (Flutter), Admin (React), Manajer (React), serta Backend/System. Merchant dicatat sebagai aktor konseptual TBD; CR-001 tidak menetapkan aplikasi Merchant.

## Diagram

```plantuml
@startuml
left to right direction
actor Pelanggan
actor Driver
actor Admin
actor Manajer
actor Backend
actor "Merchant (TBD; no app decided)" as Merchant
rectangle "Aplikasi Pelanggan" {
  usecase "Browse four services" as UC1
  usecase "Order Ojek/Mobil" as UC2
  usecase "Browse food catalog/menu" as UC3
  usecase "Create Kirim order" as UC4
  usecase "View and apply Promo" as UC5
  usecase "Track order and view history" as UC6
}
rectangle "Aplikasi Driver" {
  usecase "Receive eligible assignment" as UC7
  usecase "Accept or reject offer" as UC8
  usecase "Update assigned order status" as UC9
  usecase "View own history/earnings" as UC10
}
rectangle "Website Admin" {
  usecase "Manage Promo" as UC11
  usecase "Monitor four service orders" as UC12
  usecase "Manage merchant/menu operations" as UC13
  usecase "Verify Driver and review audit" as UC14
}
rectangle "Website Manajer (read-only)" {
  usecase "Analyze four service transactions" as UC15
  usecase "Analyze Promo redemptions if data exists" as UC16
}
rectangle "Backend and SPK SAW separate module" {
  usecase "Validate quote, order, assignment and redemption" as UC17
  usecase "Rank best Driver and Customer (SPK SAW)" as UC18
}
Pelanggan -- UC1
Pelanggan -- UC2
Pelanggan -- UC3
Pelanggan -- UC4
Pelanggan -- UC5
Pelanggan -- UC6
Driver -- UC7
Driver -- UC8
Driver -- UC9
Driver -- UC10
Admin -- UC11
Admin -- UC12
Admin -- UC13
Admin -- UC14
Manajer -- UC15
Manajer -- UC16
Backend -- UC17
Backend -- UC18
Merchant .. UC13 : actor/operation TBD
UC1 ..> UC17 : availability
UC2 ..> UC17 : server quote/order
UC3 ..> UC17 : catalog
UC4 ..> UC17 : quote/order
UC5 ..> UC17 : validation/redemption
UC7 ..> UC17 : capability check
UC8 ..> UC17 : assignment transition
UC9 ..> UC17 : state transition
UC11 ..> UC17 : permission/audit
UC15 ..> UC17 : aggregate reads
UC16 ..> UC17 : redemption reads
note bottom of UC18
Separate analytical module.
No dependency from order matching.
Criteria, weights, access and period follow approved SAW specification;
if unavailable, they remain TBD.
end note
@enduml
```

## Aktor dan batas akses

| Aktor | Hak use case |
|---|---|
| Pelanggan | Melihat Ojek, Mobil, Makanan, Kirim; membuat order; melihat/menerapkan Promo yang memenuhi aturan; melihat order/transaksi miliknya. |
| Driver | Melihat/menindaklanjuti offer yang ditugaskan sesuai capability; memperbarui state yang diizinkan; melihat data sendiri. |
| Admin | Mengelola Promo dan operasi yang diberikan permission; memantau order; verifikasi Driver; perubahan diaudit. |
| Manajer | Membaca agregat empat layanan dan Promo bila data tersedia; tidak memiliki mutasi operasional. |
| Backend | Validasi, harga, eligibility Promo, assignment, state, pembayaran, audit dan pemisahan akses. |
| Merchant | Aktor konseptual untuk data/operasi Makanan; onboarding, app, hak dan interaksi order TBD. |

SPK SAW merupakan use case/modul terpisah untuk memilih Driver dan Pelanggan terbaik. Aktor yang mengelola parameter dan melihat hasil tidak ditetapkan di CR-001; tetap mengikuti spesifikasi SAW yang ada atau TBD.

## Traceability CR-001

| Requirement PRD | Use case diagram |
|---|---|
| FR-25 / AC-P16 | UC1 (katalog), UC12 (monitor layanan) |
| FR-26 / AC-P17, AC-D12 | UC3 (katalog Makanan), UC7â€“UC9 (tugas Driver), UC13 (merchant/menu TBD) |
| FR-27 / AC-P18, AC-D13 | UC4 (order Kirim), UC7â€“UC9 (matching/status sesuai policy) |
| FR-28 / AC-P19, AC-A12, AC-I08 | UC5 (Promo), UC11 (kelola Promo), UC17 (validasi/redemption) |
| FR-29 / AC-M09 | UC15 (analisis transaksi) |
| FR-30 / AC-M10 | UC16 (analisis redemption) |
| FR-31 / AC-A14 | UC18 (SPK SAW terpisah) |

## Riwayat revisi

| Versi | Tanggal | Perubahan |
|---|---|---|
| 1.0.0 | 6 Desember 2026 | Membuat diagram baru karena inventaris tidak menemukan Use Case Diagram aktif; mencakup empat layanan, Promo, aktor dan SPK SAW terpisah. |

