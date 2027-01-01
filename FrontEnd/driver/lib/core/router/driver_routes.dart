class DriverScreenSpec {
  const DriverScreenSpec({
    required this.index,
    required this.code,
    required this.name,
    required this.path,
    required this.gateStatus,
    this.isGated = false,
    this.nextRoute,
    this.nextLabel,
  });

  final int index;
  final String code;
  final String name;
  final String path;
  final String gateStatus;
  final bool isGated;
  final String? nextRoute;
  final String? nextLabel;
}

class DriverRoutes {
  const DriverRoutes._();

  static const String splash = '/splash';
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String otp = '/auth/otp';
  static const String profileDocuments = '/onboarding/profile-documents';
  static const String vehicles = '/vehicles';
  static const String verificationStatus = '/onboarding/verification-status';
  static const String home = '/home';
  static const String offerDetailPattern = '/offers/:offerId';
  static const String tripPickupPattern = '/trips/:orderId/pickup';
  static const String tripInTripPattern = '/trips/:orderId/in-trip';
  static const String tripSummaryPattern = '/trips/:orderId/summary';
  static const String history = '/history';
  static const String historyDetailPattern = '/history/:orderId';
  static const String earnings = '/earnings';
  static const String account = '/account';
  static const String help = '/help';
  static const String notifications = '/notifications';

  static String samplePath(String path) {
    return path
        .replaceAll(':offerId', 'offer-001')
        .replaceAll(':orderId', 'order-001');
  }

  // Exact 18-screen inventory from Stitch Design Freeze (IMPLEMENTATION_BLUEPRINT §4.2).
  static const List<DriverScreenSpec> inventory = [
    DriverScreenSpec(
      index: 1,
      code: 'SCR-DRV-001',
      name: 'Splash Screen Driver',
      path: splash,
      gateStatus: 'Aktif MVP',
      nextRoute: login,
      nextLabel: 'Lanjut ke Masuk Driver',
    ),
    DriverScreenSpec(
      index: 2,
      code: 'SCR-DRV-002',
      name: 'Masuk & Pemulihan Sandi',
      path: login,
      gateStatus: 'Aktif MVP (stub OTP TD-08)',
      nextRoute: register,
      nextLabel: 'Buka Registrasi Akun Driver',
    ),
    DriverScreenSpec(
      index: 3,
      code: 'SCR-DRV-003',
      name: 'Registrasi Akun Driver',
      path: register,
      gateStatus: 'Aktif MVP',
      nextRoute: otp,
      nextLabel: 'Lanjut ke Verifikasi OTP',
    ),
    DriverScreenSpec(
      index: 4,
      code: 'SCR-DRV-004',
      name: 'Verifikasi Kode OTP',
      path: otp,
      gateStatus: 'Aktif MVP (stub OTP TD-08)',
      nextRoute: profileDocuments,
      nextLabel: 'Lanjut ke Profil & Dokumen',
    ),
    DriverScreenSpec(
      index: 5,
      code: 'SCR-DRV-005',
      name: 'Lengkapi Profil & Dokumen',
      path: profileDocuments,
      gateStatus: 'Aktif (unggah privat JPG, PNG, PDF)',
      nextRoute: vehicles,
      nextLabel: 'Lanjut ke Data Kendaraan',
    ),
    DriverScreenSpec(
      index: 6,
      code: 'SCR-DRV-006',
      name: 'Data & Pilih Kendaraan',
      path: vehicles,
      gateStatus: 'Aktif MVP (multi-kendaraan gated TD-36)',
      nextRoute: verificationStatus,
      nextLabel: 'Lihat Status Verifikasi Mitra',
    ),
    DriverScreenSpec(
      index: 7,
      code: 'SCR-DRV-007',
      name: 'Status Verifikasi Mitra',
      path: verificationStatus,
      gateStatus: 'Aktif MVP',
      nextRoute: home,
      nextLabel: 'Buka Beranda Driver',
    ),
    DriverScreenSpec(
      index: 8,
      code: 'SCR-DRV-008',
      name: 'Beranda Driver - OJEK ONLINE',
      path: home,
      gateStatus: 'Aktif MVP (Online/matching gated TD-36, TD-37)',
    ),
    DriverScreenSpec(
      index: 9,
      code: 'SCR-DRV-009',
      name: 'Permintaan Pesanan Masuk',
      path: offerDetailPattern,
      gateStatus: 'Aktif MVP (matching gated TD-12)',
      nextRoute: '/trips/order-001/pickup',
      nextLabel: 'Lihat Menuju Penjemputan',
    ),
    DriverScreenSpec(
      index: 10,
      code: 'SCR-DRV-010',
      name: 'Menuju Penjemputan',
      path: tripPickupPattern,
      gateStatus:
          'Backend aktif: konfirmasi tiba dan pembatalan pra-perjalanan',
      nextRoute: '/trips/order-001/in-trip',
      nextLabel: 'Lihat Perjalanan Berlangsung',
    ),
    DriverScreenSpec(
      index: 11,
      code: 'SCR-DRV-011',
      name: 'Perjalanan Berlangsung',
      path: tripInTripPattern,
      gateStatus: 'Aktif MVP (tarif final gated TD-11)',
      nextRoute: '/trips/order-001/summary',
      nextLabel: 'Lihat Ringkasan & Tunai',
    ),
    DriverScreenSpec(
      index: 12,
      code: 'SCR-DRV-012',
      name: 'Ringkasan & Tunai',
      path: tripSummaryPattern,
      gateStatus: 'Aktif MVP (tombol cash-confirm Gated TD-14)',
      isGated: true,
    ),
    DriverScreenSpec(
      index: 13,
      code: 'SCR-DRV-013',
      name: 'Riwayat Pesanan Driver',
      path: history,
      gateStatus: 'Aktif MVP',
      nextRoute: '/history/order-001',
      nextLabel: 'Lihat Detail Riwayat',
    ),
    DriverScreenSpec(
      index: 14,
      code: 'SCR-DRV-014',
      name: 'Detail Riwayat Pesanan',
      path: historyDetailPattern,
      gateStatus: 'Aktif MVP',
    ),
    DriverScreenSpec(
      index: 15,
      code: 'SCR-DRV-015',
      name: 'Pendapatan Driver',
      path: earnings,
      gateStatus:
          'Settlement terkonfirmasi; pembayaran yang menunggu tetap pending',
      isGated: false,
    ),
    DriverScreenSpec(
      index: 16,
      code: 'SCR-DRV-016',
      name: 'Akun & Pengaturan Driver',
      path: account,
      gateStatus: 'Aktif MVP (profil read-only)',
      nextRoute: help,
      nextLabel: 'Buka Bantuan Driver',
    ),
    DriverScreenSpec(
      index: 17,
      code: 'SCR-DRV-017',
      name: 'Bantuan & Keluhan Driver',
      path: help,
      gateStatus: 'Bantuan aktif (TD-22); Keluhan Gated TD-21',
      isGated: true,
    ),
    DriverScreenSpec(
      index: 18,
      code: 'SCR-DRV-018',
      name: 'Notifikasi Driver',
      path: notifications,
      gateStatus: 'Aktif in-app (push stub TD-18)',
    ),
  ];
}
