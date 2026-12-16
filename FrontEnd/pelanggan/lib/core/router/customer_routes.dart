class CustomerScreenSpec {
  const CustomerScreenSpec({
    required this.index,
    required this.name,
    required this.path,
    required this.gateStatus,
    this.nodeId,
    this.isGated = false,
    this.nextRoute,
    this.nextLabel,
  });

  final int index;
  final String name;
  final String? nodeId;
  final String path;
  final String gateStatus;
  final bool isGated;
  final String? nextRoute;
  final String? nextLabel;

  String get routeName => 'customerScreen$index';
}

class CustomerRoutes {
  const CustomerRoutes._();

  static const String home = '/home';
  static const String splash = '/splash';
  static const String login = '/auth/login';
  static const String locationPermission = '/onboarding/location-permission';
  static const String rideDestination = '/ride/destination';
  static const String rideConfirm = '/ride/confirm';
  static const String rideSearchingPattern = '/ride/searching/:orderId';
  static const String ridePickupPattern = '/ride/pickup/:orderId';
  static const String rideInTripPattern = '/ride/in-trip/:orderId';
  static const String rideCancelPattern = '/ride/cancel/:orderId';
  static const String rideCompletedPattern = '/ride/completed/:orderId';
  static const String activity = '/activity';
  static const String activityDetailPattern = '/activity/:orderId';
  static const String account = '/account';
  static const String help = '/help';
  static const String notifications = '/notifications';
  static const String foodMerchants = '/food/merchants';
  static const String foodMerchantDetailPattern = '/food/merchants/:merchantId';
  static const String foodCheckout = '/food/checkout';
  static const String foodOrderStatusPattern = '/food/orders/:orderId';
  static const String deliveryCreate = '/delivery/create';
  static const String deliveryConfirm = '/delivery/confirm';
  static const String deliveryOrderStatusPattern = '/delivery/orders/:orderId';
  static const String promos = '/promos';
  static const String paymentQrisPattern = '/payment/qris/:orderId';
  static const String paymentEWalletPattern = '/payment/e-wallet/:orderId';
  static const String paymentStatusPattern = '/payment/status/:orderId';

  static bool isPublicPath(String path) => path == splash || path == login;

  static bool isProtectedLocation(String location) {
    final uri = Uri.tryParse(location);
    if (uri == null ||
        uri.hasScheme ||
        uri.hasAuthority ||
        !uri.path.startsWith('/') ||
        uri.path.startsWith('//')) {
      return false;
    }

    final actualSegments = uri.path.split('/');
    for (final spec in inventory) {
      if (isPublicPath(spec.path)) continue;
      final routeSegments = spec.path.split('/');
      if (routeSegments.length != actualSegments.length) continue;
      var matches = true;
      for (var index = 0; index < routeSegments.length; index++) {
        final routeSegment = routeSegments[index];
        final actualSegment = actualSegments[index];
        if (routeSegment.startsWith(':')) {
          if (actualSegment.isEmpty) matches = false;
        } else if (routeSegment != actualSegment) {
          matches = false;
        }
        if (!matches) break;
      }
      if (matches) return true;
    }
    return false;
  }

  static String samplePath(String path) {
    return path
        .replaceAll(':orderId', 'draft-001')
        .replaceAll(':merchantId', 'merchant-001');
  }

  // Inventory order and labels follow FEATURE_TO_SCREEN_MATRIX_FINAL.md.
  static const List<CustomerScreenSpec> inventory = [
    CustomerScreenSpec(
      index: 1,
      name: 'Beranda Pelanggan - OJEK ONLINE',
      nodeId: 'node_7446019736350627634',
      path: home,
      gateStatus: 'Fondasi aplikasi Customer',
    ),
    CustomerScreenSpec(
      index: 2,
      name: 'Pelanggan: Masuk & Verifikasi OTP - OJEK ONLINE',
      nodeId: 'node_1008366056605979630',
      path: login,
      gateStatus: 'OTP belum terhubung',
      nextRoute: locationPermission,
      nextLabel: 'Lanjut ke Izin Lokasi',
    ),
    CustomerScreenSpec(
      index: 3,
      name: 'Pelanggan: Tentukan Tujuan - OJEK ONLINE',
      nodeId: 'node_12692392554666081993',
      path: rideDestination,
      gateStatus: 'Peta dan pencarian lokasi belum terhubung',
      nextRoute: rideConfirm,
      nextLabel: 'Lanjut ke Pilih Layanan',
    ),
    CustomerScreenSpec(
      index: 4,
      name: 'Pelanggan: Pilih Layanan & Konfirmasi - OJEK ONLINE',
      nodeId: 'node_15389598177785451072',
      path: rideConfirm,
      gateStatus: 'Pemesanan dan tarif belum terhubung',
      nextRoute: '/ride/searching/draft-001',
      nextLabel: 'Lihat Mencari Driver',
    ),
    CustomerScreenSpec(
      index: 5,
      name: 'Pelanggan: Mencari Driver - OJEK ONLINE',
      nodeId: 'node_523850432160861542',
      path: rideSearchingPattern,
      gateStatus: 'Matching Driver belum terhubung',
      nextRoute: '/ride/pickup/draft-001',
      nextLabel: 'Lihat Pelacakan Perjalanan',
    ),
    CustomerScreenSpec(
      index: 6,
      name: 'Pelanggan: Pelacakan Perjalanan - OJEK ONLINE',
      nodeId: 'node_5051996019737945249',
      path: ridePickupPattern,
      gateStatus: 'Peta dan lokasi Driver belum terhubung',
      nextRoute: '/ride/in-trip/draft-001',
      nextLabel: 'Lihat Perjalanan Berlangsung',
    ),
    CustomerScreenSpec(
      index: 7,
      name: 'Pelanggan: Perjalanan Selesai - OJEK ONLINE',
      nodeId: 'node_17927066051889345678',
      path: rideCompletedPattern,
      gateStatus: 'Status penyelesaian belum terhubung ke layanan',
      nextRoute: '/activity/draft-001',
      nextLabel: 'Lihat Detail Pesanan',
    ),
    CustomerScreenSpec(
      index: 8,
      name: 'Pelanggan: Aktivitas - OJEK ONLINE',
      nodeId: 'node_400818403848062252',
      path: activity,
      gateStatus: 'Riwayat pesanan belum terhubung',
      nextRoute: '/activity/draft-001',
      nextLabel: 'Buka Detail Pesanan',
    ),
    CustomerScreenSpec(
      index: 9,
      name: 'Pelanggan: Akun - OJEK ONLINE',
      nodeId: 'node_14677875940848767137',
      path: account,
      gateStatus: 'Profil belum terhubung',
      nextRoute: help,
      nextLabel: 'Buka Bantuan',
    ),
    CustomerScreenSpec(
      index: 10,
      name: 'Pelanggan: Splash Screen - OJEK ONLINE',
      nodeId: 'node_13157774482060949371',
      path: splash,
      gateStatus: 'Fondasi aplikasi Customer',
      nextRoute: login,
      nextLabel: 'Lanjut ke Masuk & OTP',
    ),
    CustomerScreenSpec(
      index: 11,
      name: 'Pelanggan: Izin Lokasi - OJEK ONLINE',
      nodeId: 'node_15533144984818885777',
      path: locationPermission,
      gateStatus: 'Izin lokasi belum terhubung',
      nextRoute: home,
      nextLabel: 'Buka Beranda',
    ),
    CustomerScreenSpec(
      index: 12,
      name: 'Pelanggan: Detail Pesanan & Transaksi - OJEK ONLINE',
      nodeId: 'node_3780551749316005809',
      path: activityDetailPattern,
      gateStatus: 'Detail pesanan belum terhubung',
    ),
    CustomerScreenSpec(
      index: 13,
      name: 'Pelanggan: Bantuan & Keluhan - OJEK ONLINE',
      nodeId: 'node_10742241605669135900',
      path: help,
      gateStatus: 'Akses bantuan; pengaduan belum terhubung',
      isGated: true,
    ),
    CustomerScreenSpec(
      index: 14,
      name: 'Pelanggan: Konfirmasi Pembatalan - OJEK ONLINE',
      nodeId: 'node_15047142978727370663',
      path: rideCancelPattern,
      gateStatus: 'Aturan pembatalan belum diimplementasikan',
      isGated: true,
      nextRoute: home,
      nextLabel: 'Kembali ke Beranda',
    ),
    CustomerScreenSpec(
      index: 15,
      name: 'Pelanggan: Notifikasi - OJEK ONLINE',
      nodeId: 'node_15255851391428952888',
      path: notifications,
      gateStatus: 'Notifikasi belum terhubung',
      isGated: true,
    ),
    CustomerScreenSpec(
      index: 16,
      name: 'Pelanggan: Perjalanan Berlangsung - OJEK ONLINE',
      nodeId: 'node_2435738082499398056',
      path: rideInTripPattern,
      gateStatus: 'Perjalanan aktif belum terhubung',
      isGated: true,
    ),
    CustomerScreenSpec(
      index: 17,
      name: 'Pelanggan: Makanan Daftar Merchant - OJEK ONLINE',
      nodeId: 'node_10608378334824463676',
      path: foodMerchants,
      gateStatus: 'Katalog merchant belum terhubung',
      isGated: true,
      nextRoute: '/food/merchants/merchant-001',
      nextLabel: 'Pratinjau Rute Menu Merchant',
    ),
    CustomerScreenSpec(
      index: 18,
      name: 'Pelanggan: Makanan Menu & Keranjang - OJEK ONLINE',
      nodeId: 'node_8214600420807987491',
      path: foodMerchantDetailPattern,
      gateStatus: 'Menu dan keranjang belum terhubung',
      isGated: true,
      nextRoute: foodCheckout,
      nextLabel: 'Pratinjau Rute Konfirmasi',
    ),
    CustomerScreenSpec(
      index: 19,
      name: 'Pelanggan: Makanan Konfirmasi - OJEK ONLINE',
      nodeId: 'node_1438689612673739377',
      path: foodCheckout,
      gateStatus: 'Pemesanan makanan belum terhubung',
      isGated: true,
      nextRoute: '/food/orders/draft-001',
      nextLabel: 'Pratinjau Rute Status Pesanan',
    ),
    CustomerScreenSpec(
      index: 20,
      name: 'Pelanggan: Makanan Status Pesanan - OJEK ONLINE',
      nodeId: 'node_4717720716454413013',
      path: foodOrderStatusPattern,
      gateStatus: 'Status pesanan makanan belum terhubung',
      isGated: true,
    ),
    CustomerScreenSpec(
      index: 21,
      name: 'Pelanggan: Kirim Detail Barang - OJEK ONLINE',
      nodeId: 'node_416637247309850854',
      path: deliveryCreate,
      gateStatus: 'Aturan kiriman belum ditetapkan',
      isGated: true,
      nextRoute: deliveryConfirm,
      nextLabel: 'Pratinjau Rute Konfirmasi Kirim',
    ),
    CustomerScreenSpec(
      index: 22,
      name: 'Pelanggan: Kirim Konfirmasi - OJEK ONLINE',
      nodeId: 'node_6094179990492118695',
      path: deliveryConfirm,
      gateStatus: 'Pemesanan kiriman belum terhubung',
      isGated: true,
      nextRoute: '/delivery/orders/draft-001',
      nextLabel: 'Pratinjau Rute Status Antar',
    ),
    CustomerScreenSpec(
      index: 23,
      name: 'Pelanggan: Kirim Status Antar - OJEK ONLINE',
      nodeId: 'node_14668609855652593620',
      path: deliveryOrderStatusPattern,
      gateStatus: 'Status kiriman belum terhubung',
      isGated: true,
    ),
    CustomerScreenSpec(
      index: 24,
      name: 'Pelanggan: Daftar & Ketentuan Promo - OJEK ONLINE',
      nodeId: 'node_9346370717143853786',
      path: promos,
      gateStatus: 'Aturan promo demo; aturan bisnis resmi NEEDS CLARIFICATION',
    ),
    CustomerScreenSpec(
      index: 25,
      name: 'Pelanggan: Pembayaran QRIS - OJEK ONLINE',
      path: paymentQrisPattern,
      gateStatus: 'QR simulasi lokal; bukan QRIS valid dan tanpa gateway',
    ),
    CustomerScreenSpec(
      index: 26,
      name: 'Pelanggan: Pilih & Otorisasi E-Wallet - OJEK ONLINE',
      path: paymentEWalletPattern,
      gateStatus: 'Simulasi generik; provider eksternal belum ditetapkan',
    ),
    CustomerScreenSpec(
      index: 27,
      name: 'Pelanggan: Status Pembayaran - OJEK ONLINE',
      path: paymentStatusPattern,
      gateStatus: 'Status pembayaran demo; hanya state lokal',
    ),
  ];
}
