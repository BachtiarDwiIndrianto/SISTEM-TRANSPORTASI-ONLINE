import '../models/driver_models.dart';

class LocalDriverDemoRepository {
  const LocalDriverDemoRepository();

  DateTime now() => DateTime.now();

  List<DriverOrder> createOffers() => [
    createOffer(id: 'demo-ojek-001', service: DriverService.ojek),
    createOffer(id: 'demo-mobil-001', service: DriverService.mobil),
    createOffer(id: 'demo-food-001', service: DriverService.food),
    createOffer(id: 'demo-delivery-001', service: DriverService.delivery),
  ];

  DriverOrder createOffer({
    required String id,
    required DriverService service,
  }) {
    final customerName = switch (service) {
      DriverService.ojek => 'Alya Demo',
      DriverService.mobil => 'Bima Demo',
      DriverService.food => 'Citra Demo',
      DriverService.delivery => 'Danu Demo',
    };

    return DriverOrder(
      id: id,
      service: service,
      customerName: customerName,
      pickupAddress: 'Alamat DEMO jemput, Jakarta',
      destinationAddress: 'Alamat DEMO tujuan, Jakarta',
      createdAt: now(),
      note: 'fixture DEMO lokal',
      merchantName: service == DriverService.food ? 'Warung Demo' : null,
      itemSummary: service == DriverService.food ? 'Pesanan fiktif' : null,
      packageDescription: service == DriverService.delivery
          ? 'Paket fiktif'
          : null,
      recipientName: service == DriverService.delivery ? 'Penerima Demo' : null,
    );
  }
}
