import '../models/driver_models.dart';

class LocalDriverDemoRepository {
  const LocalDriverDemoRepository();

  DateTime now() => DateTime.now();

  List<DriverOrder> createOffers() {
    return [
      createOffer(id: 'demo-ojek-001', service: DriverService.ojek),
      createOffer(id: 'demo-mobil-001', service: DriverService.mobil),
      createOffer(id: 'demo-food-001', service: DriverService.food),
      createOffer(id: 'demo-delivery-001', service: DriverService.delivery),
    ];
  }

  DriverOrder createOffer({
    required String id,
    required DriverService service,
  }) {
    final isOjek = service == DriverService.ojek;
    final isMobil = service == DriverService.mobil;
    return DriverOrder(
      id: id,
      service: service,
      pickupAddress: isOjek
          ? 'Jl. Sudirman No. 10 (Alamat DEMO)'
          : isMobil
          ? 'Jl. Kuningan Persada No. 2 (Alamat DEMO)'
          : service == DriverService.food
          ? 'Merchant Demo, Jl. Wijaya No. 3'
          : 'Alamat penjemputan DEMO',
      destinationAddress: isOjek
          ? 'Jl. Kebayoran Baru No. 8 (Alamat DEMO)'
          : isMobil
          ? 'Jl. Gatot Subroto No. 40 (Alamat DEMO)'
          : service == DriverService.food
          ? 'Alamat antar DEMO tersedia pada assignment'
          : 'Alamat tujuan DEMO',
      createdAt: now(),
      customerName: service == DriverService.ojek
          ? 'Alya Demo'
          : service == DriverService.mobil
          ? 'Bima Demo'
          : 'Pelanggan Demo',
      note: isOjek || isMobil ? 'Titik jemput di lobi (catatan DEMO).' : null,
      merchantName: service == DriverService.food ? 'Merchant Demo' : null,
      itemSummary: service == DriverService.food ? 'Ringkasan item DEMO' : null,
      packageDescription: service == DriverService.delivery
          ? 'Deskripsi kiriman DEMO'
          : null,
      recipientName: service == DriverService.delivery ? 'Penerima DEMO' : null,
    );
  }
}
