import '../models/ride_models.dart';

/// Destination entries used by the local destination search demo.
class RideDestinationOption {
  const RideDestinationOption({
    required this.label,
    required this.detail,
    required this.distanceKm,
  });

  final String label;
  final String detail;
  final double distanceKm;

  RideLocation get location => RideLocation(label: label, detail: detail);

  bool matches(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return true;
    return label.toLowerCase().contains(normalized) ||
        detail.toLowerCase().contains(normalized);
  }
}

/// Simulated outcome of the local driver matching process.
enum DemoDriverSearchOutcome { found, notFound, timedOut }

class DemoDriverSearchResult {
  const DemoDriverSearchResult({required this.outcome, this.driver});

  final DemoDriverSearchOutcome outcome;
  final RideDriver? driver;
}

/// Contract for local Phase 3D ride data. No network, map, GPS, or payment
/// provider is contacted.
abstract class DemoRideRepository {
  List<RideDestinationOption> get destinationOptions;

  Duration get searchDelay;

  RideFareEstimate estimateFare({
    required RideServiceType service,
    required double distanceKm,
  });

  RideDriver driverFor(RideServiceType service);

  String nextOrderId(RideServiceType service);

  Future<void> confirmDelay();

  Future<DemoDriverSearchResult> searchDriver({
    required RideServiceType service,
    required DemoDriverSearchOutcome outcome,
  });
}

/// Local mock implementation for the Ojek/Mobil demo flow.
class LocalDemoRideRepository implements DemoRideRepository {
  LocalDemoRideRepository({
    this.simulatedDelay = const Duration(milliseconds: 420),
    this.simulatedSearchDelay = const Duration(milliseconds: 1400),
  });

  final Duration simulatedDelay;
  final Duration simulatedSearchDelay;

  int _orderCounter = 0;

  @override
  Duration get searchDelay => simulatedSearchDelay;

  @override
  List<RideDestinationOption> get destinationOptions => const [
    RideDestinationOption(
      label: 'Rumah',
      detail: 'Jl. Kemang Timur No. 18 (Demo)',
      distanceKm: 7.4,
    ),
    RideDestinationOption(
      label: 'Kantor',
      detail: 'Menara Sudirman Lt. 12 (Demo)',
      distanceKm: 3.2,
    ),
    RideDestinationOption(
      label: 'Stasiun MRT Senayan',
      detail: 'Jl. Sisingamangaraja (Demo)',
      distanceKm: 1.8,
    ),
    RideDestinationOption(
      label: 'Plaza Senayan',
      detail: 'Jl. Asia Afrika No. 8 (Demo)',
      distanceKm: 2.6,
    ),
    RideDestinationOption(
      label: 'Gelora Bung Karno',
      detail: 'Pintu 7 Senayan (Demo)',
      distanceKm: 2.1,
    ),
  ];

  @override
  RideFareEstimate estimateFare({
    required RideServiceType service,
    required double distanceKm,
  }) {
    // Demo-only estimator. The official Ojek/Mobil fare formula, components,
    // and rounding rules are still NEEDS CLARIFICATION under D-25.
    final baseFare = service == RideServiceType.ojek ? 8000 : 12000;
    final perKm = service == RideServiceType.ojek ? 2500 : 4000;
    final platformFee = service == RideServiceType.ojek ? 1000 : 1500;
    final distanceFare = (distanceKm * perKm).round();

    return RideFareEstimate(
      service: service,
      distanceKm: distanceKm,
      baseFare: baseFare,
      distanceFare: distanceFare,
      platformFee: platformFee,
      totalFare: baseFare + distanceFare + platformFee,
      ruleLabel:
          'Estimasi demo, bukan tarif resmi. Formula Ojek/Mobil masih '
          'NEEDS CLARIFICATION (D-25).',
    );
  }

  @override
  RideDriver driverFor(RideServiceType service) {
    if (service == RideServiceType.ojek) {
      return const RideDriver(
        name: 'Budi Santoso',
        vehicle: 'Honda Vario 160 (Demo)',
        plateNumber: 'B 4821 XYZ',
        ratingLabel: '4,9 (Demo)',
        isDemo: true,
      );
    }
    return const RideDriver(
      name: 'Agus Pratama',
      vehicle: 'Toyota Avanza (Demo)',
      plateNumber: 'B 1290 KJU',
      ratingLabel: '4,8 (Demo)',
      isDemo: true,
    );
  }

  @override
  String nextOrderId(RideServiceType service) {
    _orderCounter += 1;
    final prefix = service == RideServiceType.ojek ? 'OJK' : 'MBL';
    final stamp = DateTime.now().millisecondsSinceEpoch;
    return '$prefix-DEMO-$stamp-$_orderCounter';
  }

  @override
  Future<void> confirmDelay() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }

  @override
  Future<DemoDriverSearchResult> searchDriver({
    required RideServiceType service,
    required DemoDriverSearchOutcome outcome,
  }) async {
    if (simulatedSearchDelay > Duration.zero) {
      await Future<void>.delayed(simulatedSearchDelay);
    }
    if (outcome == DemoDriverSearchOutcome.found) {
      return DemoDriverSearchResult(
        outcome: outcome,
        driver: driverFor(service),
      );
    }
    return DemoDriverSearchResult(outcome: outcome);
  }
}
