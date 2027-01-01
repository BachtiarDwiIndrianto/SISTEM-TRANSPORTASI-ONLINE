/// Contract for the local Kirim Barang demo flow. No courier API, map, or
/// backend is contacted.
abstract class DemoDeliveryRepository {
  Duration get delay;

  String nextOrderId();

  String nextPhotoLabel();
}

/// Local mock IDs for Phase 3E. Real delivery rules are CR001-TBD.
class LocalDemoDeliveryRepository implements DemoDeliveryRepository {
  LocalDemoDeliveryRepository({
    this.simulatedDelay = const Duration(milliseconds: 180),
  });

  final Duration simulatedDelay;

  int _orderCounter = 0;
  int _photoCounter = 0;

  @override
  Duration get delay => simulatedDelay;

  @override
  String nextOrderId() {
    _orderCounter += 1;
    final stamp = DateTime.now().millisecondsSinceEpoch;
    return 'KR-DEMO-$stamp-$_orderCounter';
  }

  @override
  String nextPhotoLabel() {
    _photoCounter += 1;
    return 'bukti-serah-demo-$_photoCounter.jpg (placeholder lokal)';
  }
}
