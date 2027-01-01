import 'dotenv/config';
import pg from 'pg';
import argon2 from 'argon2';
import { randomUUID } from 'node:crypto';
import { readFile } from 'node:fs/promises';
import { calculateFare } from '../config/tariff.js';
import { eligibleDriverFare } from '../services/earningsService.js';

const pool = new pg.Pool({
  connectionString: (process.env.DATABASE_URL ?? '').replace(/^"|"$/g, ''),
  ssl: { rejectUnauthorized: false },
});

const customers = [
  {
    name: 'Rina Kusumawati',
    gender: 'P',
    email: 'rina.kusuma94@gmail.com',
    phone: '+6281284739201',
    addresses: [
      ['Rumah', 'Jl. Tebet Timur Dalam Raya No. 42, Jakarta Selatan', -6.2314, 106.8542, true],
      ['Kantor', 'Jl. Prof. DR. Satrio Kav. 18, Kuningan, Jakarta Selatan', -6.2241, 106.8276, false],
    ],
    topUp: 300000,
  },
  {
    name: 'Hendro Wijaya',
    gender: 'L',
    email: 'hendro.wijaya@yahoo.co.id',
    phone: '+6281398214450',
    addresses: [
      ['Kantor', 'Menara Karya Lt. 12, Jl. HR Rasuna Said, Kuningan', -6.2249, 106.8328, true],
      ['Rumah', 'Jl. Kemang Selatan VIII No. 15, Jakarta Selatan', -6.2652, 106.8141, false],
    ],
    topUp: 450000,
  },
  {
    name: 'Tania Pratiwi',
    gender: 'P',
    email: 'tania.pratiwi@gmail.com',
    phone: '+6285719043382',
    addresses: [
      ['Apartemen', 'Kalibata City Tower Jasmine, Jakarta Selatan', -6.2558, 106.8519, true],
      ['Kampus', 'Jl. Salemba Raya No. 4, Jakarta Pusat', -6.1944, 106.8492, false],
    ],
    topUp: 200000,
  },
  {
    name: 'Faisal Rahman',
    gender: 'L',
    email: 'faisal.rahman88@outlook.com',
    phone: '+6287865120944',
    addresses: [
      ['Rumah', 'Jl. Rawamangun Muka Barat No. 18, Jakarta Timur', -6.1972, 106.8814, true],
      ['Kantor', 'Gedung Wisma 46, Jl. Jenderal Sudirman Kav. 1', -6.2035, 106.8225, false],
    ],
    topUp: 350000,
  },
  {
    name: 'Dinda Permata',
    gender: 'P',
    email: 'dindapermata@icloud.com',
    phone: '+6282114509876',
    addresses: [
      ['Kantor', 'Jl. Jenderal Sudirman Kav. 52-53, SCBD, Jakarta Selatan', -6.2253, 106.8096, true],
      ['Rumah', 'Jl. Radio Dalam Raya No. 9B, Kebayoran Baru', -6.2569, 106.7905, false],
    ],
    topUp: 550000,
  },
  {
    name: 'Kevin Hartanto',
    gender: 'L',
    email: 'kevin.hartanto@gmail.com',
    phone: '+6281192045512',
    addresses: [
      ['Rumah', 'Jl. Boulevard Raya Blok QA3 No. 9, Kelapa Gading', -6.1586, 106.9044, true],
      ['Studio', 'Jl. Cikini Raya No. 45, Menteng, Jakarta Pusat', -6.1931, 106.8396, false],
    ],
    topUp: 250000,
  },
];

const drivers = [
  {
    name: 'Agus Santoso',
    gender: 'L',
    email: 'agus.santoso79@gmail.com',
    phone: '+6281294018823',
    availability: 'ONLINE',
    vehicleType: 'MOTOR',
    brandModel: 'Honda Vario 160',
    plateNumber: 'B 4821 KJT',
    stnkNumber: '14289503/PMJ/2025',
  },
  {
    name: 'Wahyu Hidayat',
    gender: 'L',
    email: 'wahyuhidayat.jkt@gmail.com',
    phone: '+6285218390041',
    availability: 'ONLINE',
    vehicleType: 'MOTOR',
    brandModel: 'Yamaha NMAX',
    plateNumber: 'B 3512 SZF',
    stnkNumber: '15092341/PMJ/2024',
  },
  {
    name: 'Eko Prasetyo',
    gender: 'L',
    email: 'eko.prasetyo85@gmail.com',
    phone: '+6281311472905',
    availability: 'ONLINE',
    vehicleType: 'MOBIL',
    brandModel: 'Toyota Avanza G',
    plateNumber: 'B 1934 TPK',
    stnkNumber: '11940284/PMJ/2025',
  },
  {
    name: 'Sri Mulyani',
    gender: 'P',
    email: 'srimulyani.drv@gmail.com',
    phone: '+6285690317720',
    availability: 'OFFLINE',
    vehicleType: 'MOTOR',
    brandModel: 'Honda Beat Street',
    plateNumber: 'B 6209 PQR',
    stnkNumber: '13847291/PMJ/2024',
  },
  {
    name: 'Bambang Hermawan',
    gender: 'L',
    email: 'bambang.hrm@yahoo.com',
    phone: '+6281280994312',
    availability: 'ONLINE',
    vehicleType: 'MOBIL',
    brandModel: 'Daihatsu Xenia R',
    plateNumber: 'B 2648 UYL',
    stnkNumber: '16204918/PMJ/2025',
  },
  {
    name: 'Ilham Maulana',
    gender: 'L',
    email: 'ilham.maulana96@gmail.com',
    phone: '+6287784120093',
    availability: 'OFFLINE',
    vehicleType: 'MOTOR',
    brandModel: 'Yamaha Gear 125',
    plateNumber: 'B 5190 BND',
    stnkNumber: '14920117/PMJ/2025',
  },
];

const merchants = [
  {
    name: 'Warung Nasi Uduk Ibu Tini',
    category: 'Masakan Betawi',
    address: 'Jl. Tebet Barat Dalam IX No. 14, Jakarta Selatan',
    lat: -6.2331,
    lng: 106.8498,
    opens: '06:00',
    closes: '20:00',
    menus: [
      ['Nasi Uduk Ayam Goreng', 28000],
      ['Semur Jengkol', 15000],
      ['Es Teh Manis', 6000],
    ],
  },
  {
    name: 'Bakmi Ayam Bangka Ko Acung',
    category: 'Bakmi & Chinese Food',
    address: 'Jl. Cikini Raya No. 71, Menteng, Jakarta Pusat',
    lat: -6.1952,
    lng: 106.8391,
    opens: '07:30',
    closes: '21:00',
    menus: [
      ['Bakmi Ayam Komplit Pangsit', 34000],
      ['Bakso Kuah Sapi', 24000],
      ['Liang Teh', 10000],
    ],
  },
  {
    name: 'Kedai Kopi Kalibrata',
    category: 'Kopi & Camilan',
    address: 'Jl. Kemang Timur No. 28, Jakarta Selatan',
    lat: -6.2634,
    lng: 106.8205,
    opens: '08:00',
    closes: '22:00',
    menus: [
      ['Es Kopi Susu Gula Aren', 23000],
      ['Matcha Latte', 28000],
      ['Croissant Cokelat', 22000],
    ],
  },
  {
    name: 'Ayam Geprek Sambal Matah 88',
    category: 'Ayam & Penyetan',
    address: 'Jl. Setiabudi Tengah No. 11, Jakarta Selatan',
    lat: -6.2137,
    lng: 106.8304,
    opens: '10:00',
    closes: '21:30',
    menus: [
      ['Paket Geprek Sambal Matah', 29000],
      ['Kulit Crispy', 16000],
      ['Es Jeruk Peras', 10000],
    ],
  },
  {
    name: 'Sate Padang Uda Zal',
    category: 'Masakan Padang',
    address: 'Jl. Bendungan Hilir Raya No. 54, Jakarta Pusat',
    lat: -6.2116,
    lng: 106.8139,
    opens: '11:00',
    closes: '22:00',
    menus: [
      ['Sate Padang Daging + Ketupat', 36000],
      ['Keripik Balado', 12000],
      ['Teh Talua', 16000],
    ],
  },
];

const promos = [
  {
    code: 'BERANGKAT',
    title: 'Potongan Ongkos Perjalanan Pagi',
    terms: 'Berlaku untuk perjalanan minimal Rp 18.000, kuota harian terbatas.',
    discountType: 'DISCOUNT',
    discountValue: 4000,
    minimumOrder: 18000,
    usageLimit: 200,
    serviceCodes: ['OJEK', 'MOBIL'],
  },
  {
    code: 'MAKANHEMAT',
    title: 'Diskon Pesan Antar Kuliner',
    terms: 'Diskon 15% untuk pemesanan makanan dengan minimal transaksi Rp 35.000.',
    discountType: 'PERCENT',
    discountValue: 15,
    minimumOrder: 35000,
    usageLimit: 150,
    serviceCodes: ['FOOD'],
  },
  {
    code: 'ANTARKILAT',
    title: 'Potongan Ongkir Kirim Paket',
    terms: 'Berlaku untuk pengiriman paket instan di area layanan aktif.',
    discountType: 'DISCOUNT',
    discountValue: 6000,
    minimumOrder: 20000,
    usageLimit: 150,
    serviceCodes: ['DELIVERY'],
  },
];

const orderSpecs = [
  // OJEK
  {
    publicId: 'ORD-2026-001041',
    serviceCode: 'OJEK',
    customerIdx: 0,
    driverIdx: 0,
    pickup: [-6.2314, 106.8542],
    dropoff: [-6.2249, 106.8328],
    distanceKm: 6.2,
    status: 'COMPLETED',
    paymentMethod: 'WALLET',
    promoCode: 'BERANGKAT',
    rating: 5,
    daysAgo: 2,
    hourOffset: 7,
  },
  {
    publicId: 'ORD-2026-001042',
    serviceCode: 'OJEK',
    customerIdx: 2,
    driverIdx: 1,
    pickup: [-6.2558, 106.8519],
    dropoff: [-6.1944, 106.8492],
    distanceKm: 8.4,
    status: 'COMPLETED',
    paymentMethod: 'MIDTRANS',
    paymentType: 'QRIS',
    rating: 5,
    daysAgo: 5,
    hourOffset: 9,
  },
  {
    publicId: 'ORD-2026-001043',
    serviceCode: 'OJEK',
    customerIdx: 3,
    driverIdx: 3,
    pickup: [-6.1972, 106.8814],
    dropoff: [-6.2035, 106.8225],
    distanceKm: 7.5,
    status: 'COMPLETED',
    paymentMethod: 'CASH',
    rating: 4,
    daysAgo: 9,
    hourOffset: 8,
  },
  {
    publicId: 'ORD-2026-001044',
    serviceCode: 'OJEK',
    customerIdx: 5,
    driverIdx: null,
    pickup: [-6.1586, 106.9044],
    dropoff: [-6.1751, 106.8650],
    distanceKm: 5.8,
    status: 'CANCELLED',
    paymentMethod: 'CASH',
    note: 'Dibatalkan pelanggan karena salah titik jemput.',
    daysAgo: 1,
    hourOffset: 7,
  },
  {
    publicId: 'ORD-2026-001045',
    serviceCode: 'OJEK',
    customerIdx: 4,
    driverIdx: 5,
    pickup: [-6.2253, 106.8096],
    dropoff: [-6.2569, 106.7905],
    distanceKm: 4.8,
    status: 'COMPLETED',
    paymentMethod: 'WALLET',
    rating: 5,
    daysAgo: 12,
    hourOffset: 17,
  },

  // MOBIL
  {
    publicId: 'ORD-2026-001046',
    serviceCode: 'MOBIL',
    customerIdx: 1,
    driverIdx: 2,
    pickup: [-6.2249, 106.8328],
    dropoff: [-6.2253, 106.8096],
    distanceKm: 4.9,
    status: 'COMPLETED',
    paymentMethod: 'MIDTRANS',
    paymentType: 'QRIS',
    rating: 5,
    daysAgo: 2,
    hourOffset: 12,
  },
  {
    publicId: 'ORD-2026-001047',
    serviceCode: 'MOBIL',
    customerIdx: 4,
    driverIdx: 4,
    pickup: [-6.2569, 106.7905],
    dropoff: [-6.2253, 106.8096],
    distanceKm: 5.4,
    status: 'COMPLETED',
    paymentMethod: 'WALLET',
    promoCode: 'BERANGKAT',
    rating: 5,
    daysAgo: 6,
    hourOffset: 8,
  },
  {
    publicId: 'ORD-2026-001048',
    serviceCode: 'MOBIL',
    customerIdx: 0,
    driverIdx: 2,
    pickup: [-6.2314, 106.8542],
    dropoff: [-6.2652, 106.8141],
    distanceKm: 6.7,
    status: 'COMPLETED',
    paymentMethod: 'MIDTRANS',
    paymentType: 'GOPAY',
    rating: 4,
    daysAgo: 14,
    hourOffset: 19,
  },
  {
    publicId: 'ORD-2026-001049',
    serviceCode: 'MOBIL',
    customerIdx: 3,
    driverIdx: null,
    pickup: [-6.1972, 106.8814],
    dropoff: [-6.1586, 106.9044],
    distanceKm: 6.1,
    status: 'NO_DRIVER',
    paymentMethod: 'CASH',
    note: 'Tidak ada mitra pengemudi tersedia di sekitar lokasi.',
    daysAgo: 4,
    hourOffset: 21,
  },
  {
    publicId: 'ORD-2026-001050',
    serviceCode: 'MOBIL',
    customerIdx: 5,
    driverIdx: 4,
    pickup: [-6.1931, 106.8396],
    dropoff: [-6.1586, 106.9044],
    distanceKm: 9.2,
    status: 'COMPLETED',
    paymentMethod: 'CASH',
    rating: 5,
    daysAgo: 18,
    hourOffset: 16,
  },

  // FOOD
  {
    publicId: 'ORD-2026-001051',
    serviceCode: 'FOOD',
    customerIdx: 2,
    driverIdx: 1,
    merchantIdx: 1,
    menuIdx: 0,
    qty: 2,
    deliveryFare: 16000,
    dropoff: [-6.2558, 106.8519],
    status: 'DELIVERED',
    paymentMethod: 'MIDTRANS',
    paymentType: 'GOPAY',
    promoCode: 'MAKANHEMAT',
    rating: 5,
    daysAgo: 1,
    hourOffset: 12,
  },
  {
    publicId: 'ORD-2026-001052',
    serviceCode: 'FOOD',
    customerIdx: 0,
    driverIdx: 0,
    merchantIdx: 0,
    menuIdx: 0,
    qty: 2,
    deliveryFare: 12000,
    dropoff: [-6.2314, 106.8542],
    status: 'DELIVERED',
    paymentMethod: 'WALLET',
    rating: 5,
    daysAgo: 3,
    hourOffset: 7,
  },
  {
    publicId: 'ORD-2026-001053',
    serviceCode: 'FOOD',
    customerIdx: 1,
    driverIdx: 3,
    merchantIdx: 3,
    menuIdx: 0,
    qty: 1,
    deliveryFare: 14000,
    dropoff: [-6.2249, 106.8328],
    status: 'DELIVERED',
    paymentMethod: 'MIDTRANS',
    paymentType: 'QRIS',
    rating: 4,
    daysAgo: 8,
    hourOffset: 13,
  },
  {
    publicId: 'ORD-2026-001054',
    serviceCode: 'FOOD',
    customerIdx: 4,
    driverIdx: 5,
    merchantIdx: 2,
    menuIdx: 0,
    qty: 2,
    deliveryFare: 15000,
    dropoff: [-6.2253, 106.8096],
    status: 'IN_TRANSIT',
    paymentMethod: 'MIDTRANS',
    paymentType: 'GOPAY',
    daysAgo: 0,
    hourOffset: 2,
  },
  {
    publicId: 'ORD-2026-001055',
    serviceCode: 'FOOD',
    customerIdx: 3,
    driverIdx: 1,
    merchantIdx: 4,
    menuIdx: 0,
    qty: 2,
    deliveryFare: 18000,
    dropoff: [-6.2035, 106.8225],
    status: 'DELIVERED',
    paymentMethod: 'CASH',
    rating: 5,
    daysAgo: 15,
    hourOffset: 18,
  },

  // DELIVERY
  {
    publicId: 'ORD-2026-001056',
    serviceCode: 'DELIVERY',
    customerIdx: 4,
    driverIdx: 0,
    pickup: [-6.2253, 106.8096],
    dropoff: [-6.1972, 106.8814],
    deliveryFare: 28000,
    status: 'DELIVERED',
    paymentMethod: 'CASH',
    promoCode: 'ANTARKILAT',
    rating: 5,
    shipment: {
      recipientName: 'Faisal Rahman',
      recipientPhone: '+6287865120944',
      itemDescription: 'Dokumen perjanjian kerja (map cokelat tersegel)',
      weightKg: 0.4,
      lengthCm: 34,
      widthCm: 24,
      heightCm: 3,
      handoverName: 'Faisal Rahman',
    },
    daysAgo: 1,
    hourOffset: 15,
  },
  {
    publicId: 'ORD-2026-001057',
    serviceCode: 'DELIVERY',
    customerIdx: 1,
    driverIdx: 1,
    pickup: [-6.2249, 106.8328],
    dropoff: [-6.2314, 106.8542],
    deliveryFare: 20000,
    status: 'DELIVERED',
    paymentMethod: 'WALLET',
    rating: 5,
    shipment: {
      recipientName: 'Rina Kusumawati',
      recipientPhone: '+6281284739201',
      itemDescription: 'Kunci cadangan apartemen dalam kotak kecil',
      weightKg: 0.25,
      lengthCm: 15,
      widthCm: 10,
      heightCm: 5,
      handoverName: 'Rina Kusumawati',
    },
    daysAgo: 7,
    hourOffset: 14,
  },
  {
    publicId: 'ORD-2026-001058',
    serviceCode: 'DELIVERY',
    customerIdx: 5,
    driverIdx: 3,
    pickup: [-6.1931, 106.8396],
    dropoff: [-6.1586, 106.9044],
    deliveryFare: 26000,
    status: 'PICKED_UP',
    paymentMethod: 'MIDTRANS',
    paymentType: 'QRIS',
    shipment: {
      recipientName: 'Melissa Wijaya',
      recipientPhone: '+6281290884421',
      itemDescription: 'Contoh bahan kain dan katalog cetak',
      weightKg: 1.8,
      lengthCm: 35,
      widthCm: 25,
      heightCm: 12,
      handoverName: null,
    },
    daysAgo: 0,
    hourOffset: 1,
  },
  {
    publicId: 'ORD-2026-001059',
    serviceCode: 'DELIVERY',
    customerIdx: 0,
    driverIdx: 5,
    pickup: [-6.2314, 106.8542],
    dropoff: [-6.2558, 106.8519],
    deliveryFare: 18000,
    status: 'DELIVERED',
    paymentMethod: 'CASH',
    rating: 4,
    shipment: {
      recipientName: 'Tania Pratiwi',
      recipientPhone: '+6285719043382',
      itemDescription: 'Kue ulang tahun ukuran 20cm (harap hati-hati)',
      weightKg: 1.2,
      lengthCm: 26,
      widthCm: 26,
      heightCm: 16,
      handoverName: 'Tania Pratiwi',
    },
    daysAgo: 11,
    hourOffset: 16,
  },
  {
    publicId: 'ORD-2026-001060',
    serviceCode: 'DELIVERY',
    customerIdx: 2,
    driverIdx: 0,
    pickup: [-6.2558, 106.8519],
    dropoff: [-6.2253, 106.8096],
    deliveryFare: 24000,
    status: 'DELIVERED',
    paymentMethod: 'MIDTRANS',
    paymentType: 'GOPAY',
    rating: 5,
    shipment: {
      recipientName: 'Dinda Permata',
      recipientPhone: '+6282114509876',
      itemDescription: 'Paket buku referensi dan alat tulis kantor',
      weightKg: 2.1,
      lengthCm: 32,
      widthCm: 22,
      heightCm: 14,
      handoverName: 'Resepsionis Lobby',
    },
    daysAgo: 20,
    hourOffset: 11,
  },
  {
    publicId: 'ORD-2026-001061',
    serviceCode: 'OJEK',
    customerIdx: 1,
    driverIdx: 0,
    pickup: [-6.2249, 106.8328],
    dropoff: [-6.2035, 106.8225],
    distanceKm: 3.6,
    status: 'COMPLETED',
    paymentMethod: 'WALLET',
    rating: 5,
    daysAgo: 10,
    hourOffset: 17,
  },
  {
    publicId: 'ORD-2026-001062',
    serviceCode: 'OJEK',
    customerIdx: 4,
    driverIdx: 1,
    pickup: [-6.2253, 106.8096],
    dropoff: [-6.2652, 106.8141],
    distanceKm: 5.1,
    status: 'COMPLETED',
    paymentMethod: 'MIDTRANS',
    paymentType: 'QRIS',
    rating: 5,
    daysAgo: 16,
    hourOffset: 18,
  },
  {
    publicId: 'ORD-2026-001063',
    serviceCode: 'MOBIL',
    customerIdx: 2,
    driverIdx: 2,
    pickup: [-6.2558, 106.8519],
    dropoff: [-6.2249, 106.8328],
    distanceKm: 5.8,
    status: 'COMPLETED',
    paymentMethod: 'MIDTRANS',
    paymentType: 'GOPAY',
    rating: 4,
    daysAgo: 22,
    hourOffset: 9,
  },
  {
    publicId: 'ORD-2026-001064',
    serviceCode: 'MOBIL',
    customerIdx: 0,
    driverIdx: 4,
    pickup: [-6.2314, 106.8542],
    dropoff: [-6.1931, 106.8396],
    distanceKm: 6.4,
    status: 'CANCELLED',
    paymentMethod: 'CASH',
    note: 'Pelanggan menjadwal ulang keberangkatan.',
    daysAgo: 13,
    hourOffset: 10,
  },
  {
    publicId: 'ORD-2026-001065',
    serviceCode: 'FOOD',
    customerIdx: 5,
    driverIdx: 3,
    merchantIdx: 1,
    menuIdx: 1,
    qty: 2,
    deliveryFare: 17000,
    dropoff: [-6.1586, 106.9044],
    status: 'DELIVERED',
    paymentMethod: 'WALLET',
    rating: 5,
    daysAgo: 19,
    hourOffset: 12,
  },
  {
    publicId: 'ORD-2026-001066',
    serviceCode: 'FOOD',
    customerIdx: 1,
    driverIdx: 5,
    merchantIdx: 3,
    menuIdx: 1,
    qty: 2,
    deliveryFare: 13000,
    dropoff: [-6.2249, 106.8328],
    status: 'DELIVERED',
    paymentMethod: 'CASH',
    rating: 4,
    daysAgo: 25,
    hourOffset: 13,
  },
  {
    publicId: 'ORD-2026-001067',
    serviceCode: 'DELIVERY',
    customerIdx: 3,
    driverIdx: 1,
    pickup: [-6.1972, 106.8814],
    dropoff: [-6.2249, 106.8328],
    deliveryFare: 25000,
    status: 'DELIVERED',
    paymentMethod: 'MIDTRANS',
    paymentType: 'QRIS',
    rating: 5,
    shipment: {
      recipientName: 'Hendro Wijaya',
      recipientPhone: '+6281398214450',
      itemDescription: 'Berkas pengajuan vendor dalam map plastik',
      weightKg: 0.65,
      lengthCm: 33,
      widthCm: 23,
      heightCm: 4,
      handoverName: 'Hendro Wijaya',
    },
    daysAgo: 24,
    hourOffset: 10,
  },
  {
    publicId: 'ORD-2026-001068',
    serviceCode: 'OJEK',
    customerIdx: 3,
    driverIdx: 0,
    pickup: [-6.2035, 106.8225],
    dropoff: [-6.1944, 106.8492],
    distanceKm: 4.1,
    status: 'COMPLETED',
    paymentMethod: 'CASH',
    rating: 5,
    daysAgo: 27,
    hourOffset: 16,
  },
  {
    publicId: 'ORD-2026-001069',
    serviceCode: 'OJEK',
    customerIdx: 4,
    driverIdx: 0,
    pickup: [-6.2253, 106.8096],
    dropoff: [-6.2569, 106.7905],
    distanceKm: 4.8,
    status: 'CANCELLED',
    paymentMethod: 'CASH',
    note: 'Dibatalkan pelanggan karena perubahan jadwal.',
    daysAgo: 4,
    hourOffset: 11,
  },
  {
    publicId: 'ORD-2026-001070',
    serviceCode: 'DELIVERY',
    customerIdx: 3,
    driverIdx: 1,
    pickup: [-6.1972, 106.8814],
    dropoff: [-6.2035, 106.8225],
    deliveryFare: 22000,
    status: 'CANCELLED',
    paymentMethod: 'CASH',
    note: 'Dibatalkan pelanggan karena pengirim belum siap.',
    shipment: {
      recipientName: 'Hendro Wijaya',
      recipientPhone: '+6281398214450',
      itemDescription: 'Dokumen penawaran proyek',
      weightKg: 0.5,
      lengthCm: 32,
      widthCm: 22,
      heightCm: 3,
      handoverName: null,
    },
    daysAgo: 6,
    hourOffset: 15,
  },
];

const complaintSpecs = [
  {
    orderPublicId: 'ORD-2026-001043',
    customerIdx: 3,
    subject: 'Rute memutar cukup jauh dari estimasi awal',
    body: 'Driver mengambil jalan alternatif lewat Jl. Pramuka sehingga waktu tempuh lebih lama sekitar 12 menit.',
    status: 'RESOLVED',
    resolutionNote: 'Sudah dikonfirmasi adanya rekayasa lalu lintas di Jl. Matraman saat jam berangkat kerja.',
    daysAgo: 8,
  },
  {
    orderPublicId: 'ORD-2026-001053',
    customerIdx: 1,
    subject: 'Kemasan saus terpisah kurang rapat',
    body: 'Pesanan makanan tiba lengkap, namun plastik sambal sedikit bocor di dalam kantong.',
    status: 'RESOLVED',
    resolutionNote: 'Catatan kebersihan pengemasan sudah diteruskan ke pihak merchant terkait.',
    daysAgo: 7,
  },
  {
    orderPublicId: 'ORD-2026-001059',
    customerIdx: 0,
    subject: 'Konfirmasi foto serah terima paket',
    body: 'Mohon bantu kirim ulang bukti serah terima karena penerima di rumah belum mengabarkan.',
    status: 'OPEN',
    resolutionNote: null,
    daysAgo: 1,
  },
];

const sosSpecs = [
  {
    orderPublicId: 'ORD-2026-001048',
    customerIdx: 0,
    lat: -6.2485,
    lng: 106.8291,
    status: 'RESOLVED',
    resolutionNote: 'Ban kendaraan bocor di kawasan Mampang; pelanggan dialihkan ke pengemudi pengganti dengan aman.',
    daysAgo: 14,
  },
  {
    orderPublicId: 'ORD-2026-001054',
    customerIdx: 4,
    lat: -6.2382,
    lng: 106.8174,
    status: 'OPEN',
    resolutionNote: null,
    daysAgo: 0,
  },
];

async function seed() {
  const counts = {
    customers: 0,
    drivers: 0,
    merchants: 0,
    menus: 0,
    promos: 0,
    orders: 0,
    payments: 0,
    earnings: 0,
    ratings: 0,
    complaints: 0,
    sosEvents: 0,
    walletTransactions: 0,
  };

  await pool.query(await readFile(new URL('./fictitious-seed-schema.sql', import.meta.url), 'utf8'));
  await pool.query('BEGIN');

  try {
    const passwordHash = await argon2.hash('Jakarta#2026');

    const ensureUser = async ({ name, gender, email, phone, role }) => {
      const existing = await pool.query(
        'SELECT id FROM users WHERE email = $1 OR phone = $2 LIMIT 1',
        [email, phone]
      );
      if (existing.rows[0]) {
        return existing.rows[0].id;
      }
      const { rows } = await pool.query(
        `INSERT INTO users
          (public_id, name, phone, email, gender, password_hash, role, account_status, phone_verified_at, email_verified_at)
         VALUES ($1, $2, $3, $4, $5, $6, $7, 'ACTIVE', NOW(), NOW())
         RETURNING id`,
        [randomUUID(), name, phone, email, gender, passwordHash, role]
      );
      return rows[0].id;
    };

    const customerUserIds = [];
    const walletIds = [];

    for (const c of customers) {
      const userId = await ensureUser({ ...c, role: 'customer' });
      customerUserIds.push(userId);
      counts.customers++;

      for (const [label, addressLine, lat, lng, isFavorite] of c.addresses) {
        await pool.query(
          `INSERT INTO saved_addresses (user_id, label, address_line, latitude, longitude, is_favorite)
           SELECT $1::bigint, $2::varchar(80), $3::varchar(255), $4::numeric, $5::numeric, $6::boolean
           WHERE NOT EXISTS (
             SELECT 1 FROM saved_addresses WHERE user_id = $1::bigint AND label = $2::varchar(80) AND address_line = $3::varchar(255)
           )`,
          [userId, label, addressLine, lat, lng, isFavorite]
        );
      }

      const { rows: walletRows } = await pool.query(
        `INSERT INTO customer_wallets (user_id, balance)
         VALUES ($1, 0)
         ON CONFLICT (user_id) DO UPDATE SET user_id = EXCLUDED.user_id
         RETURNING id`,
        [userId]
      );
      const walletId = walletRows[0].id;
      walletIds.push(walletId);

      const topUpRef = `TOPUP-INIT-${userId}`;
      const existingTopUp = await pool.query('SELECT 1 FROM wallet_transactions WHERE reference = $1', [topUpRef]);
      if (!existingTopUp.rowCount) {
        await pool.query(
          `INSERT INTO wallet_transactions (wallet_id, reference, transaction_type, amount, balance_after)
           VALUES ($1, $2, 'TOP_UP', $3, $3)`,
          [walletId, topUpRef, c.topUp]
        );
        await pool.query('UPDATE customer_wallets SET balance = $1, updated_at = NOW() WHERE id = $2', [c.topUp, walletId]);
        counts.walletTransactions++;
      }
    }

    const driverRecords = [];
    for (const d of drivers) {
      const userId = await ensureUser({ ...d, role: 'driver' });
      const { rows: dRows } = await pool.query(
        `INSERT INTO drivers (user_id, verification_status, availability_status)
         VALUES ($1, 'APPROVED', $2)
         ON CONFLICT (user_id) DO UPDATE SET availability_status = EXCLUDED.availability_status
         RETURNING id`,
        [userId, d.availability]
      );
      const driverId = dRows[0].id;
      driverRecords.push({ driverId, userId });
      counts.drivers++;

      await pool.query(
        `INSERT INTO vehicles (driver_id, vehicle_type, brand_model, plate_number, stnk_number, is_primary)
         SELECT $1, $2, $3, $4, $5, TRUE
         WHERE NOT EXISTS (SELECT 1 FROM vehicles WHERE driver_id = $1 AND is_primary = TRUE)`,
        [driverId, d.vehicleType, d.brandModel, d.plateNumber, d.stnkNumber]
      );
    }

    const merchantRecords = [];
    for (const m of merchants) {
      let { rows: mRows } = await pool.query(
        'SELECT id FROM merchants WHERE name = $1 AND address = $2 LIMIT 1',
        [m.name, m.address]
      );
      if (!mRows[0]) {
        ({ rows: mRows } = await pool.query(
          `INSERT INTO merchants (name, latitude, longitude, is_active_for_new_orders, category, address, opens_at, closes_at)
           VALUES ($1, $2, $3, TRUE, $4, $5, $6, $7)
           RETURNING id`,
          [m.name, m.lat, m.lng, m.category, m.address, m.opens, m.closes]
        ));
        counts.merchants++;
      }
      const merchantId = mRows[0].id;
      const menuList = [];
      for (const [menuName, price] of m.menus) {
        let { rows: itemRows } = await pool.query(
          'SELECT id FROM menu_items WHERE merchant_id = $1 AND name = $2 LIMIT 1',
          [merchantId, menuName]
        );
        if (!itemRows[0]) {
          ({ rows: itemRows } = await pool.query(
            'INSERT INTO menu_items (merchant_id, name, price, is_available) VALUES ($1, $2, $3, TRUE) RETURNING id',
            [merchantId, menuName, price]
          ));
          counts.menus++;
        }
        menuList.push({ id: itemRows[0].id, name: menuName, price });
      }
      merchantRecords.push({ id: merchantId, ...m, menuList });
    }

    const promoByCode = new Map();
    for (const p of promos) {
      const { rows: pRows } = await pool.query(
        `INSERT INTO promos (code, title, terms, starts_at, ends_at, is_active, discount_type, discount_value, minimum_order, usage_limit, service_codes)
         VALUES ($1, $2, $3, NOW() - INTERVAL '30 days', NOW() + INTERVAL '60 days', TRUE, $4, $5, $6, $7, $8)
         ON CONFLICT (code) DO UPDATE SET
           title = EXCLUDED.title,
           terms = EXCLUDED.terms,
           discount_type = EXCLUDED.discount_type,
           discount_value = EXCLUDED.discount_value,
           minimum_order = EXCLUDED.minimum_order,
           service_codes = EXCLUDED.service_codes
         RETURNING id, discount_type, discount_value, minimum_order`,
        [p.code, p.title, p.terms, p.discountType, p.discountValue, p.minimumOrder, p.usageLimit, p.serviceCodes]
      );
      promoByCode.set(p.code, pRows[0]);
      counts.promos++;
    }

    const orderIdByPublicId = new Map();

    for (const spec of orderSpecs) {
      const customerId = customerUserIds[spec.customerIdx];
      const driver = spec.driverIdx !== null ? driverRecords[spec.driverIdx] : null;
      const createdAt = new Date(Date.now() - spec.daysAgo * 86400000 - spec.hourOffset * 3600000);
      const completed = ['COMPLETED', 'DELIVERED'].includes(spec.status);

      let pickup = spec.pickup;
      let dropoff = spec.dropoff;
      let subtotal = 0;
      let deliveryFare = spec.deliveryFare ?? 0;
      let serviceDetails = null;
      let fareSnapshot;
      let grossTotal = 0;

      if (spec.serviceCode === 'OJEK' || spec.serviceCode === 'MOBIL') {
        const calc = calculateFare(spec.serviceCode, spec.distanceKm);
        grossTotal = calc.totalFare;
        fareSnapshot = { ...calc };
      } else if (spec.serviceCode === 'FOOD') {
        const merchant = merchantRecords[spec.merchantIdx];
        const menuItem = merchant.menuList[spec.menuIdx];
        pickup = [merchant.lat, merchant.lng];
        subtotal = menuItem.price * spec.qty;
        grossTotal = subtotal + deliveryFare;
        serviceDetails = {
          merchantId: merchant.id,
          merchantName: merchant.name,
          subtotal,
          items: [
            {
              menuItemId: menuItem.id,
              name: menuItem.name,
              quantity: spec.qty,
              unitPrice: menuItem.price,
            },
          ],
        };
        fareSnapshot = {
          currency: 'IDR',
          serviceCode: 'FOOD',
          subtotal,
          deliveryFare,
        };
      } else {
        grossTotal = deliveryFare;
        serviceDetails = {
          recipientName: spec.shipment.recipientName,
          recipientPhone: spec.shipment.recipientPhone,
          itemDescription: spec.shipment.itemDescription,
          weightKg: spec.shipment.weightKg,
        };
        fareSnapshot = {
          currency: 'IDR',
          serviceCode: 'DELIVERY',
          deliveryFare,
        };
      }

      let discount = 0;
      const promo = spec.promoCode ? promoByCode.get(spec.promoCode) : null;
      if (promo && grossTotal >= Number(promo.minimum_order)) {
        if (promo.discount_type === 'PERCENT') {
          discount = Math.round((grossTotal * Number(promo.discount_value)) / 100);
        } else {
          discount = Number(promo.discount_value);
        }
      }

      const totalFare = Math.max(0, grossTotal - discount);
      fareSnapshot.grossTotal = grossTotal;
      fareSnapshot.discount = discount;
      fareSnapshot.totalFare = totalFare;

      const paymentStatus = completed ? 'PAID' : 'PENDING';
      const idempotencyKey = `order-${spec.publicId.toLowerCase()}`;

      const { rows: orderRows } = await pool.query(
        `INSERT INTO orders
          (public_id, customer_id, driver_id, service_code, pickup_lat, pickup_lng, dropoff_lat, dropoff_lng,
           status, version, payment_status, fare_snapshot, service_details, note, idempotency_key, created_at)
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, 1, $10, $11::jsonb, $12::jsonb, $13, $14, $15)
         ON CONFLICT (idempotency_key) DO UPDATE SET
           status = EXCLUDED.status,
           payment_status = EXCLUDED.payment_status,
           fare_snapshot = EXCLUDED.fare_snapshot,
           service_details = EXCLUDED.service_details,
           note = EXCLUDED.note
         RETURNING id`,
        [
          spec.publicId,
          customerId,
          driver ? driver.driverId : null,
          spec.serviceCode,
          pickup[0],
          pickup[1],
          dropoff[0],
          dropoff[1],
          spec.status,
          paymentStatus,
          JSON.stringify(fareSnapshot),
          serviceDetails ? JSON.stringify(serviceDetails) : null,
          spec.note ?? null,
          idempotencyKey,
          createdAt,
        ]
      );
      const orderId = orderRows[0].id;
      orderIdByPublicId.set(spec.publicId, orderId);
      counts.orders++;

      await pool.query(
        `INSERT INTO payments (order_id, method, payment_type, status, amount, confirmed_at, is_simulated)
         VALUES ($1, $2, $3, $4, $5, $6, FALSE)
         ON CONFLICT (order_id) DO UPDATE SET
           method = EXCLUDED.method,
           payment_type = EXCLUDED.payment_type,
           status = EXCLUDED.status,
           amount = EXCLUDED.amount,
           confirmed_at = EXCLUDED.confirmed_at`,
        [orderId, spec.paymentMethod, spec.paymentType ?? null, paymentStatus, totalFare, completed ? createdAt : null]
      );
      counts.payments++;

      const historyNote = spec.note ?? (completed ? 'Pesanan selesai diantar ke tujuan.' : 'Pesanan sedang diproses.');
      const historyActorRole = spec.status === 'CANCELLED' ? 'customer' : 'system';
      if (driver && spec.status !== 'NO_DRIVER') {
        const acceptedAt = new Date(createdAt.getTime() + (((orderId % 9) + 1) * 25000));
        await pool.query(
          `INSERT INTO order_status_history (order_id, from_status, to_status, actor_role, note, created_at)
           SELECT $1, 'CREATED', 'ACCEPTED', 'driver', 'Mitra pengemudi menerima pesanan.', $2
           WHERE NOT EXISTS (
             SELECT 1 FROM order_status_history WHERE order_id = $1 AND to_status IN ('ACCEPTED', 'DRIVER_ASSIGNED')
           )`,
          [orderId, acceptedAt]
        );
      }
      await pool.query(
        `INSERT INTO order_status_history (order_id, from_status, to_status, actor_role, note, created_at)
         SELECT $1, NULL, $2, $3, $4, $5
         WHERE NOT EXISTS (SELECT 1 FROM order_status_history WHERE order_id = $1 AND from_status IS NULL)`,
        [orderId, spec.status, historyActorRole, historyNote, createdAt]
      );
      if (spec.status === 'CANCELLED') {
        await pool.query(
          `UPDATE order_status_history SET actor_role = 'customer'
           WHERE order_id = $1 AND to_status = 'CANCELLED' AND actor_role = 'system'`,
          [orderId]
        );
      }

      if (spec.serviceCode === 'FOOD') {
        const merchant = merchantRecords[spec.merchantIdx];
        const menuItem = merchant.menuList[spec.menuIdx];
        const hasFood = await pool.query('SELECT 1 FROM food_order_items WHERE order_id = $1 LIMIT 1', [orderId]);
        if (!hasFood.rowCount) {
          await pool.query(
            'INSERT INTO food_order_items (order_id, menu_item_id, quantity) VALUES ($1, $2, $3)',
            [orderId, menuItem.id, spec.qty]
          );
        }
      }

      if (spec.serviceCode === 'DELIVERY' && spec.shipment) {
        await pool.query(
          `INSERT INTO shipment_details
            (order_id, recipient_name, recipient_phone, item_description, weight_kg, length_cm, width_cm, height_cm, handover_name, handover_at)
           VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)
           ON CONFLICT (order_id) DO UPDATE SET
             recipient_name = EXCLUDED.recipient_name,
             recipient_phone = EXCLUDED.recipient_phone,
             item_description = EXCLUDED.item_description`,
          [
            orderId,
            spec.shipment.recipientName,
            spec.shipment.recipientPhone,
            spec.shipment.itemDescription,
            spec.shipment.weightKg,
            spec.shipment.lengthCm,
            spec.shipment.widthCm,
            spec.shipment.heightCm,
            spec.shipment.handoverName,
            completed ? createdAt : null,
          ]
        );
      }

      if (promo && discount > 0) {
        await pool.query(
          `INSERT INTO promo_redemptions (promo_id, order_id, user_id, amount)
           VALUES ($1, $2, $3, $4)
           ON CONFLICT (order_id) DO NOTHING`,
          [promo.id, orderId, customerId, discount]
        );
      }

      if (spec.paymentMethod === 'WALLET' && completed) {
        const walletId = walletIds[spec.customerIdx];
        const payRef = `PAY-${spec.publicId}`;
        const existingPay = await pool.query('SELECT 1 FROM wallet_transactions WHERE reference = $1', [payRef]);
        if (!existingPay.rowCount) {
          const balRes = await pool.query('SELECT balance FROM customer_wallets WHERE id = $1 FOR UPDATE', [walletId]);
          const nextBal = Number(balRes.rows[0].balance) - totalFare;
          if (nextBal >= 0) {
            await pool.query(
              `INSERT INTO wallet_transactions (wallet_id, order_id, reference, transaction_type, amount, balance_after)
               VALUES ($1, $2, $3, 'PAYMENT', $4, $5)`,
              [walletId, orderId, payRef, totalFare, nextBal]
            );
            await pool.query('UPDATE customer_wallets SET balance = $1, updated_at = NOW() WHERE id = $2', [nextBal, walletId]);
            counts.walletTransactions++;
          }
        }
      }

      if (completed && driver && spec.rating) {
        await pool.query(
          `INSERT INTO order_ratings (order_id, rater_user_id, rated_user_id, rating, created_at)
           VALUES ($1, $2, $3, $4, $5)
           ON CONFLICT (order_id, rater_user_id) DO NOTHING`,
          [orderId, customerId, driver.userId, spec.rating, createdAt]
        );
        await pool.query(
          `INSERT INTO order_ratings (order_id, rater_user_id, rated_user_id, rating, created_at)
           VALUES ($1, $2, $3, $4, $5)
           ON CONFLICT (order_id, rater_user_id) DO NOTHING`,
          [orderId, driver.userId, customerId, spec.rating, createdAt]
        );
        counts.ratings += 2;
      }

      if (completed && driver) {
        const eligibleFare = eligibleDriverFare(spec.serviceCode, fareSnapshot);
        const companyCommission = Math.round(eligibleFare * 0.15);
        const driverNet = Math.max(0, eligibleFare - companyCommission);
        if (driverNet > 0) {
          const earningRes = await pool.query(
            `INSERT INTO driver_earnings (driver_id, order_id, amount, status, created_at)
             VALUES ($1, $2, $3, 'CONFIRMED', $4)
             ON CONFLICT (order_id) DO NOTHING`,
            [driver.driverId, orderId, driverNet, createdAt]
          );
          if (earningRes.rowCount) {
            counts.earnings++;
          }
        }
      }
    }

    for (const comp of complaintSpecs) {
      const orderId = orderIdByPublicId.get(comp.orderPublicId);
      const complainantId = customerUserIds[comp.customerIdx];
      const createdAt = new Date(Date.now() - comp.daysAgo * 86400000 - 3 * 3600000);
      const existing = await pool.query(
        'SELECT 1 FROM complaints WHERE order_id = $1 AND complainant_id = $2 AND subject = $3 LIMIT 1',
        [orderId, complainantId, comp.subject]
      );
      if (!existing.rowCount) {
        await pool.query(
          `INSERT INTO complaints (order_id, complainant_id, subject, body, status, resolution_note, created_at)
           VALUES ($1, $2, $3, $4, $5, $6, $7)`,
          [orderId, complainantId, comp.subject, comp.body, comp.status, comp.resolutionNote, createdAt]
        );
        counts.complaints++;
      }
    }

    for (const sos of sosSpecs) {
      const orderId = orderIdByPublicId.get(sos.orderPublicId);
      const userId = customerUserIds[sos.customerIdx];
      const createdAt = new Date(Date.now() - sos.daysAgo * 86400000 - 2 * 3600000);
      const existing = await pool.query(
        'SELECT 1 FROM sos_events WHERE order_id = $1 AND user_id = $2 LIMIT 1',
        [orderId, userId]
      );
      if (!existing.rowCount) {
        await pool.query(
          `INSERT INTO sos_events (order_id, user_id, latitude, longitude, status, resolution_note, created_at)
           VALUES ($1, $2, $3, $4, $5, $6, $7)`,
          [orderId, userId, sos.lat, sos.lng, sos.status, sos.resolutionNote, createdAt]
        );
        counts.sosEvents++;
      }
    }

    // Reconcile wallet balances only for the customers seeded in this script.
    for (const walletId of walletIds) {
      await pool.query(
        `UPDATE customer_wallets w
         SET balance = COALESCE((
           SELECT SUM(CASE WHEN transaction_type IN ('TOP_UP', 'REFUND') THEN amount ELSE -amount END)
           FROM wallet_transactions t
           WHERE t.wallet_id = w.id
         ), 0),
         updated_at = NOW()
         WHERE w.id = $1`,
        [walletId]
      );
    }

    // Ensure existing completed orders also have driver -> customer ratings and cancelled orders have customer actor_role.
    await pool.query(
      `INSERT INTO order_ratings (order_id, rater_user_id, rated_user_id, rating, created_at)
       SELECT o.id, d.user_id, o.customer_id,
              CASE WHEN (o.id % 5) = 0 THEN 4 ELSE 5 END,
              o.created_at
         FROM orders o
         JOIN drivers d ON d.id = o.driver_id
        WHERE o.status IN ('COMPLETED', 'DELIVERED')
          AND o.driver_id IS NOT NULL
          AND d.user_id <> o.customer_id
          AND NOT EXISTS (
            SELECT 1 FROM order_ratings r
            WHERE r.order_id = o.id AND r.rated_user_id = o.customer_id
          )
       ON CONFLICT (order_id, rater_user_id) DO NOTHING`
    );

    await pool.query(
      `UPDATE order_status_history
       SET actor_role = 'customer'
       WHERE to_status = 'CANCELLED' AND actor_role = 'system'`
    );

    const { rows: procCheck } = await pool.query(
      "SELECT to_regprocedure('analytics.refresh_order_daily(date,date)') AS proc"
    );
    if (procCheck[0]?.proc) {
      await pool.query('CALL analytics.refresh_order_daily(CURRENT_DATE - 42, CURRENT_DATE)');
    }

    await pool.query('COMMIT');
    console.log(JSON.stringify({ status: 'ok', processed: counts }, null, 2));
  } catch (error) {
    await pool.query('ROLLBACK');
    throw error;
  }
}

try {
  await seed();
} catch (error) {
  console.error('Seed failed:', error.stack ?? error.message);
  process.exitCode = 1;
} finally {
  await pool.end();
}
