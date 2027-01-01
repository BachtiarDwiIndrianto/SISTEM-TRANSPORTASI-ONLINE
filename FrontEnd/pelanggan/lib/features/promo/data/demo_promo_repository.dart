import '../../payment/models/payment_models.dart';
import '../models/promo_models.dart';

abstract class DemoPromoRepository {
  List<DemoPromo> get promos;
}

class LocalDemoPromoRepository implements DemoPromoRepository {
  LocalDemoPromoRepository();

  @override
  List<DemoPromo> get promos => [
    DemoPromo(
      id: 'promo-demo-01',
      code: 'HEMAT10',
      title: 'Potongan simulasi hingga Rp10.000',
      description:
          'Aturan ini hanya contoh perhitungan lokal, bukan ketentuan promo '
          'resmi. Minimum transaksi dan aturan redemption belum ditetapkan.',
      services: PaymentService.values.toSet(),
      discountPercent: 10,
      maximumDiscount: 10000,
      validFrom: DateTime(2026, 12, 1),
      validUntil: DateTime(2027, 1, 1),
    ),
  ];
}
