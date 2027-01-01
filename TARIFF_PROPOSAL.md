# Tarif pilot Ojek, Mobil, Makanan, dan Kirim

Status: **disetujui sebagai tarif awal pilot**. Tarif sudah tercatat di backend; pemesanan tetap menunggu penyedia rute aktif, konfigurasi runtime, dan kesiapan pembayaran.

## Ojek — Jabodetabek (Zona II)

| Komponen | Tarif pilot |
|---|---:|
| 4 km pertama | Rp10.800 |
| Setiap km setelah 4 km | Rp2.700/km |
| Minimum | Rp10.800 |
| Pembulatan | Ke atas per Rp500 |

Rumus: `ceil(max(Rp10.800, Rp10.800 + max(0, jarak_km - 4) × Rp2.700) / Rp500) × Rp500`.

Contoh: 2 km → Rp11.000; 5 km → Rp13.500. Nilai per km dan biaya minimum berada dalam rentang Zona II pada KP 667/2022 sebagaimana diubah KP 1001/2022. Zona II mencakup Jakarta, Bogor, Depok, Tangerang, dan Bekasi. Ketentuan itu menetapkan biaya minimum untuk 4 km pertama; pembulatan Rp500 adalah keputusan produk.

## Mobil

| Komponen | Tarif pilot |
|---|---:|
| 3 km pertama | Rp15.000 |
| Setiap km setelah 3 km | Rp5.000/km |
| Minimum | Rp15.000 |
| Pembulatan | Ke atas per Rp500 |

Contoh: 2 km → Rp15.000; 4 km → Rp20.000. Ini usulan harga bisnis pilot; tarif perlu ditinjau terhadap aturan lokal dan biaya operasi tiap wilayah.

## Makanan dan Kirim

- Makanan: harga item ditetapkan merchant. Ongkir dihitung memakai rumus jarak Ojek di atas. Tidak ada biaya layanan pelanggan atau potongan merchant selama pilot.
- Kirim: ongkir memakai rumus jarak Ojek untuk satu paket motor standar. Tidak ada biaya layanan tambahan selama pilot.
- Tarif jarak barang/makanan ini adalah harga pilot internal. Kemenhub menyebut pengaturan pengangkutan barang dan makanan berada dalam ranah Komdigi; verifikasi aturan turunannya diperlukan sebelum checkout dibuka.
- Tol/parkir hanya ditambahkan sesuai biaya aktual setelah persetujuan pelanggan. Biaya tunggu dan pembatalan Rp0 selama pilot.
- Batas kiriman pilot: berat maksimal 5 kg dan dimensi maksimal 40 × 30 × 30 cm. Barang ilegal, senjata, bahan berbahaya/mudah terbakar, narkotika, uang tunai, hewan hidup, serta barang rapuh/bernilai tinggi tidak diterima.

## Biaya platform dan Driver

- Biaya layanan tambahan kepada pelanggan adalah 0% selama simulasi. Ini terpisah dari pembagian hasil Driver.
- Baseline komisi simulasi: perusahaan 15% dan Driver 85% dari ongkir yang memenuhi syarat, sesuai `BUSINESS_RULES_COURSEWORK.md`. Harga menu tidak menjadi dasar komisi Driver.
- Rumus tersebut hanya untuk laporan akademik. Settlement dan payout nyata tetap nonaktif; gateway fee, pajak, kontrak Driver, dan kesiapan operasi nyata belum ditetapkan.
- Biaya payment gateway belum dimasukkan karena penyedia pembayaran digital belum dipilih. Biaya tersebut tidak boleh ditambahkan diam-diam ke tarif.

## Syarat aktivasi

Backend memakai adapter OSRM dengan `MAP_ROUTING_BASE_URL`. Arahkan ke instance OSRM yang dikelola sendiri sebelum runtime diaktifkan. Server demo publik OSRM hanya cocok untuk uji terbatas, tidak menjamin ketersediaan, dan tidak boleh dijadikan dependensi layanan produksi. Estimasi final baru tersedia setelah endpoint rute dan runtime dikonfigurasi. Checkout Makanan/Kirim juga memerlukan kesiapan alur pembayaran dan aturan Komdigi yang berlaku.

## Referensi

- [KP 667/2022 — JDIH Kementerian Perhubungan](https://jdih.dephub.go.id/api/media?data=Fho1967SU50KeVb6NRIJpK8Qie73hn1RX48Y95k6CcAp4p8JxYbTboQ48ZQxOhCLbC8W8rf5AHrkr4DsAcFFrTvw4uQoJe6rlGT8LTX0WiFEI9KwVh1owc3TJ95BkyO3sfI2BDS1bJu3pqd4lueqZfY74pKXlawH36Zsj73SV3tYveB83xCR3FYS4PFHPCgIwWnEs7BRh8iY4MWBnK5Mr9nlOB8S)
- [KP 1001/2022 — perubahan pedoman biaya jasa](https://jdih.dephub.go.id/peraturan/detail?data=EnUUAwj5fOs9ium7YhAKlt8W6K3JcfTsq4q9Hw34l1Nu8lwtPpgEiGM4qBqHiJ4Jwy4fWjw2I3DXw8LWNSqx1TL18Wzka8SnDqn8bURev8f7IX7AC8OA8cmUx5i52nkQsfqO6qLy6TaIsnXJGCELssy2iq)
- [Kemenhub — Perpres 27/2026 dan batas biaya platform](https://www.kemenhub.go.id/post/read/pemerintah-terbitkan-perpres-no.-27-tahun-2026%2C-menhub-dudy--berikan-kepastian-hukum-pengemudi-ojek-online)
