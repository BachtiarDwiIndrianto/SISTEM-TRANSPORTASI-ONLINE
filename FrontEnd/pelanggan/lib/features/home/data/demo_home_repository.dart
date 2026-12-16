import 'package:flutter/material.dart';

import '../../../core/router/customer_routes.dart';
import '../../auth/models/customer_profile.dart';
import '../../auth/models/demo_auth_models.dart';
import '../models/home_models.dart';

/// Contract for Customer Home demo data.
abstract class DemoHomeRepository {
  Future<DemoHomeSnapshot> fetchHomeSnapshot({
    required CustomerProfile profile,
    required DemoLocationStatus locationStatus,
    bool simulateError = false,
  });
}

/// Local static/simulated repository for Customer Home (no API/DB connection).
class LocalDemoHomeRepository implements DemoHomeRepository {
  const LocalDemoHomeRepository({
    this.simulatedDelay = const Duration(milliseconds: 120),
  });

  final Duration simulatedDelay;

  @override
  Future<DemoHomeSnapshot> fetchHomeSnapshot({
    required CustomerProfile profile,
    required DemoLocationStatus locationStatus,
    bool simulateError = false,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    if (simulateError) {
      throw Exception(
        'Simulasi gagal memuat ringkasan beranda. Silakan coba lagi.',
      );
    }

    final isLocationAllowed = locationStatus == DemoLocationStatus.allowedDemo;

    return DemoHomeSnapshot(
      areaLabel: isLocationAllowed ? 'Senayan (Demo)' : 'Manual (Demo)',
      pickupAddress: isLocationAllowed
          ? 'Jl. Jend. Sudirman Kav. 52-53 (Simulasi)'
          : 'Titik jemput belum dipilih (isi manual)',
      paymentSummaryLabel: 'Tunai (Aktif) · QRIS/E-Wallet (Mockup)',
      services: const [
        DemoServiceItem(
          id: 'OJEK',
          title: 'Ojek',
          subtitle: 'Antar jemput motor cepat',
          icon: Icons.two_wheeler,
          targetRoute: '/ride/destination?service=OJEK',
          isMvpPrimary: true,
          statusNote: 'Demo',
        ),
        DemoServiceItem(
          id: 'MOBIL',
          title: 'Mobil',
          subtitle: 'Perjalanan nyaman hingga 4 orang',
          icon: Icons.directions_car_outlined,
          targetRoute: '/ride/destination?service=MOBIL',
          isMvpPrimary: true,
          statusNote: 'Demo',
        ),
        DemoServiceItem(
          id: 'FOOD',
          title: 'Makanan',
          subtitle: 'Pesan antar kuliner mitra',
          icon: Icons.restaurant_outlined,
          targetRoute: CustomerRoutes.foodMerchants,
          isMvpPrimary: true,
          statusNote: 'Demo',
        ),
        DemoServiceItem(
          id: 'DELIVERY',
          title: 'Kirim',
          subtitle: 'Kirim Barang, paket dalam kota',
          icon: Icons.local_shipping_outlined,
          targetRoute: CustomerRoutes.deliveryCreate,
          isMvpPrimary: true,
          statusNote: 'Demo',
        ),
      ],
      promo: const DemoPromoItem(
        id: 'promo-demo-01',
        badgeLabel: 'Promo Demo',
        title: 'Simulasi potongan hingga Rp10.000',
        description: 'Ilustrasi promo empat layanan; aturan resmi masih TBD.',
        actionLabel: 'Lihat Promo',
        targetRoute: CustomerRoutes.promos,
      ),
      serviceInfoTitle: 'Ojek Area Senayan (Demo)',
      serviceInfoSubtitle: 'Estimasi 3-5 mnt (simulasi) · Tunai aktif',
      serviceInfoStatus: 'Simulasi',
    );
  }
}
