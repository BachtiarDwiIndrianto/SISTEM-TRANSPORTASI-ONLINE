// This module is the sole source for Admin's sample data and demo labels.
// It contains no personal or operational records and performs no I/O.
export const ADMIN_DEMO_LABEL = 'DEMO';

export const ADMIN_DEMO_NOTICE =
  'DEMO · Pratinjau lokal dengan fixture statis. Tidak ada autentikasi, data operasional, atau koneksi jaringan.';

export const ADMIN_DEMO_SUMMARY = [
  {
    label: 'Antrean verifikasi',
    value: 'Tidak tersedia',
    statusLabel: 'DEMO · tanpa data operasional',
  },
  {
    label: 'Pesanan berjalan',
    value: 'Tidak tersedia',
    statusLabel: 'DEMO · tanpa data operasional',
  },
  {
    label: 'Status pembayaran',
    value: 'Tidak tersedia',
    statusLabel: 'DEMO · tidak dapat diubah',
  },
];

export const ADMIN_DEMO_NOTIFICATIONS = [
  {
    id: 'DEMO-NOTICE-001',
    category: 'Sistem',
    title: 'Pemeriksaan tampilan sistem',
    message: 'Contoh notifikasi sistem untuk pratinjau Admin. Tidak mewakili kejadian operasional.',
    relativeTime: 'DEMO · beberapa saat lalu',
    read: false,
  },
  {
    id: 'DEMO-NOTICE-002',
    category: 'Akun',
    title: 'Informasi akun demonstrasi',
    message: 'Bagian ini memperlihatkan format pemberitahuan akun tanpa mengubah akun sungguhan.',
    relativeTime: 'DEMO · hari ini',
    read: false,
  },
  {
    id: 'DEMO-NOTICE-003',
    category: 'Layanan',
    title: 'Contoh pembaruan layanan',
    message: 'Konten lokal untuk menunjukkan kategori dan status baca notifikasi.',
    relativeTime: 'DEMO · kemarin',
    read: true,
  },
];

export const ADMIN_DEMO_PROFILE = {
  displayName: 'Admin DEMO',
  email: 'Tidak ditetapkan',
  role: 'Admin · demonstrasi UI',
  accountStatus: 'Informasi contoh',
  sessionStatus: 'Tidak ada sesi autentikasi',
};

// Synthetic monitoring rows are isolated from personal and operational records.
export const ADMIN_DEMO_CUSTOMERS = [
  { id: 'DEMO-CUSTOMER-001', name: 'Pelanggan DEMO A', status: 'Aktif · contoh', scope: 'Profil sintetis' },
  { id: 'DEMO-CUSTOMER-002', name: 'Pelanggan DEMO B', status: 'Perlu tinjauan · contoh', scope: 'Profil sintetis' },
  { id: 'DEMO-CUSTOMER-003', name: 'Pelanggan DEMO C', status: 'Tidak ditetapkan · contoh', scope: 'Profil sintetis' },
];

export const ADMIN_DEMO_DRIVERS = [
  { id: 'DEMO-DRIVER-001', name: 'Pengemudi DEMO A', queue: 'Antrean · contoh', documentState: 'Placeholder · tanpa berkas' },
  { id: 'DEMO-DRIVER-002', name: 'Pengemudi DEMO B', queue: 'Tinjauan · contoh', documentState: 'Placeholder · tanpa berkas' },
  { id: 'DEMO-DRIVER-003', name: 'Pengemudi DEMO C', queue: 'Belum ditetapkan · contoh', documentState: 'Placeholder · tanpa berkas' },
];

export const ADMIN_DEMO_ORDERS = [
  { id: 'DEMO-ORDER-001', service: 'Ojek · DEMO', status: 'Diterima · contoh', stages: ['Tahap 1 · contoh', 'Tahap 2 · contoh', 'Tahap 3 · contoh'] },
  { id: 'DEMO-ORDER-002', service: 'Kirim · DEMO', status: 'Berlangsung · contoh', stages: ['Tahap 1 · contoh', 'Tahap 2 · contoh', 'Tahap 3 · contoh'] },
  { id: 'DEMO-ORDER-003', service: 'Makanan · DEMO', status: 'Selesai · contoh', stages: ['Tahap 1 · contoh', 'Tahap 2 · contoh', 'Tahap 3 · contoh'] },
];

export const ADMIN_DEMO_CASH_PAYMENTS = [
  { id: 'DEMO-CASH-001', orderId: 'DEMO-ORDER-001', status: 'Tunai · contoh', amount: 'Tidak ditetapkan' },
  { id: 'DEMO-CASH-002', orderId: 'DEMO-ORDER-002', status: 'Menunggu · contoh', amount: 'Tidak ditetapkan' },
  { id: 'DEMO-CASH-003', orderId: 'DEMO-ORDER-003', status: 'Selesai · contoh', amount: 'Tidak ditetapkan' },
];

export const ADMIN_DEMO_SERVICES = [
  { id: 'DEMO-SERVICE-OJEK', name: 'Ojek', tariff: 'BELUM DITETAPKAN', formula: 'BELUM DITETAPKAN', commission: 'BELUM DITETAPKAN' },
  { id: 'DEMO-SERVICE-MOBIL', name: 'Mobil', tariff: 'BELUM DITETAPKAN', formula: 'BELUM DITETAPKAN', commission: 'BELUM DITETAPKAN' },
  { id: 'DEMO-SERVICE-MAKANAN', name: 'Makanan', tariff: 'BELUM DITETAPKAN', formula: 'BELUM DITETAPKAN', commission: 'BELUM DITETAPKAN' },
  { id: 'DEMO-SERVICE-KIRIM', name: 'Kirim Barang', tariff: 'BELUM DITETAPKAN', formula: 'BELUM DITETAPKAN', commission: 'BELUM DITETAPKAN' },
];

export const ADMIN_DEMO_COMPLAINTS = [
  { id: 'DEMO-COMPLAINT-001', category: 'Layanan · kategori contoh', status: 'Status contoh A', summary: 'Ringkasan ilustratif tanpa rincian kejadian nyata.' },
  { id: 'DEMO-COMPLAINT-002', category: 'Pembayaran · kategori contoh', status: 'Status contoh B', summary: 'Contoh isi antrean; tidak mewakili keluhan atau transaksi.' },
  { id: 'DEMO-COMPLAINT-003', category: 'Akun · kategori contoh', status: 'BELUM DITETAPKAN', summary: 'Teks demonstrasi generik tanpa identitas atau kontak.' },
];

export const ADMIN_DEMO_MERCHANTS = [
  { id: 'DEMO-MERCHANT-001', name: 'Kedai Fiksi DEMO A', category: 'Kategori contoh A · Makanan', status: 'BELUM DITETAPKAN', description: 'Profil rekaan untuk demonstrasi relasi menu.' },
  { id: 'DEMO-MERCHANT-002', name: 'Dapur Fiksi DEMO B', category: 'Kategori contoh B · Makanan', status: 'BELUM DITETAPKAN', description: 'Profil rekaan untuk demonstrasi daftar merchant.' },
];

export const ADMIN_DEMO_MENUS = [
  { id: 'DEMO-MENU-001', merchantId: 'DEMO-MERCHANT-001', name: 'Roti Sore DEMO', category: 'Roti · kategori contoh', description: 'Deskripsi menu ilustratif, bukan katalog sebenarnya.', examplePrice: 'Rp 18.000 · ILUSTRASI' },
  { id: 'DEMO-MENU-002', merchantId: 'DEMO-MERCHANT-001', name: 'Nasi Rempah DEMO', category: 'Hidangan · kategori contoh', description: 'Teks rekaan untuk memperlihatkan kolom deskripsi.', examplePrice: 'Rp 24.000 · ILUSTRASI' },
  { id: 'DEMO-MENU-003', merchantId: 'DEMO-MERCHANT-002', name: 'Sup Sayur DEMO', category: 'Sup · kategori contoh', description: 'Contoh lokal tanpa ketersediaan atau harga resmi.', examplePrice: 'Rp 16.000 · ILUSTRASI' },
];

export const ADMIN_DEMO_PROMOTIONS = [
  {
    id: 'DEMO-PROMO-001',
    name: 'Promo Layanan DEMO A',
    serviceId: 'DEMO-SERVICE-OJEK',
    merchantId: null,
    operationalStatus: 'BELUM DITETAPKAN',
    rules: { eligibility: 'BELUM DITETAPKAN', benefit: 'BELUM DITETAPKAN', period: 'BELUM DITETAPKAN', quota: 'BELUM DITETAPKAN', stacking: 'BELUM DITETAPKAN', redemption: 'BELUM DITETAPKAN' },
  },
  {
    id: 'DEMO-PROMO-002',
    name: 'Promo Merchant DEMO A',
    serviceId: 'DEMO-SERVICE-MAKANAN',
    merchantId: 'DEMO-MERCHANT-001',
    operationalStatus: 'BELUM DITETAPKAN',
    rules: { eligibility: 'BELUM DITETAPKAN', benefit: 'BELUM DITETAPKAN', period: 'BELUM DITETAPKAN', quota: 'BELUM DITETAPKAN', stacking: 'BELUM DITETAPKAN', redemption: 'BELUM DITETAPKAN' },
  },
];
