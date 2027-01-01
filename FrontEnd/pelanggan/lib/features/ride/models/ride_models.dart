import 'package:flutter/material.dart';

/// Official ride services supported by the Phase 3D demo flow.
enum RideServiceType {
  ojek,
  mobil;

  String get id => this == RideServiceType.ojek ? 'OJEK' : 'MOBIL';

  String get label => this == RideServiceType.ojek ? 'Ojek' : 'Mobil';

  String get shortDescription => this == RideServiceType.ojek
      ? 'Motor cepat untuk 1 penumpang'
      : 'Mobil nyaman hingga 4 penumpang';

  IconData get icon => this == RideServiceType.ojek
      ? Icons.two_wheeler
      : Icons.directions_car_outlined;

  static RideServiceType fromId(String? value) {
    final normalized = (value ?? '').toUpperCase();
    return normalized == 'MOBIL' ? RideServiceType.mobil : RideServiceType.ojek;
  }

  /// Returns null when no explicit service is present so callers can keep the
  /// draft selection instead of silently resetting it to Ojek.
  static RideServiceType? tryParse(String? value) {
    final normalized = (value ?? '').trim().toUpperCase();
    if (normalized == 'OJEK') return RideServiceType.ojek;
    if (normalized == 'MOBIL') return RideServiceType.mobil;
    return null;
  }
}

/// Lifecycle of the demo order, kept separate from payment state.
enum RideOrderStatus {
  draft,
  searchingDriver,
  driverAssigned,
  driverArriving,
  inTrip,
  completed,
  cancelled,
  driverNotFound,
}

extension RideOrderStatusX on RideOrderStatus {
  String get label => switch (this) {
    RideOrderStatus.draft => 'Draft pesanan',
    RideOrderStatus.searchingDriver => 'Mencari Driver',
    RideOrderStatus.driverAssigned => 'Driver ditemukan',
    RideOrderStatus.driverArriving => 'Driver menuju titik jemput',
    RideOrderStatus.inTrip => 'Dalam perjalanan',
    RideOrderStatus.completed => 'Perjalanan selesai',
    RideOrderStatus.cancelled => 'Pesanan dibatalkan',
    RideOrderStatus.driverNotFound => 'Driver tidak ditemukan',
  };

  bool get isActive => switch (this) {
    RideOrderStatus.searchingDriver ||
    RideOrderStatus.driverAssigned ||
    RideOrderStatus.driverArriving ||
    RideOrderStatus.inTrip => true,
    _ => false,
  };

  bool get isTerminal => switch (this) {
    RideOrderStatus.completed ||
    RideOrderStatus.cancelled ||
    RideOrderStatus.driverNotFound => true,
    _ => false,
  };

  /// Cancellation is only modelled for pre-trip states. In-trip cancellation
  /// still depends on decision D-09 and is intentionally not offered.
  bool get canCancelBeforeTrip => switch (this) {
    RideOrderStatus.searchingDriver ||
    RideOrderStatus.driverAssigned ||
    RideOrderStatus.driverArriving => true,
    _ => false,
  };
}

/// Tracks whether the order reached the payment screen; actual payment status
/// is owned by PaymentController.
enum RidePaymentHandoffStatus {
  pending,
  handedOffToPaymentStage;

  String get label => switch (this) {
    RidePaymentHandoffStatus.pending => 'Belum dibuka',
    RidePaymentHandoffStatus.handedOffToPaymentStage =>
      'Tahap pembayaran dibuka',
  };
}

class RideLocation {
  const RideLocation({
    required this.label,
    required this.detail,
    this.latitude,
    this.longitude,
  });

  final String label;
  final String detail;
  final double? latitude;
  final double? longitude;

  String get fullLabel => detail.isEmpty ? label : '$label - $detail';
}

class RideDriver {
  const RideDriver({
    required this.name,
    required this.vehicle,
    required this.plateNumber,
    required this.isDemo,
  });

  final String name;
  final String vehicle;
  final String plateNumber;
  final bool isDemo;
}

/// Breakdown shown to the customer. The fare is a demo estimate because the
/// official Ojek/Mobil fare formula is still an open business decision (D-25).
class RideFareEstimate {
  const RideFareEstimate({
    required this.service,
    required this.distanceKm,
    required this.baseFare,
    required this.distanceFare,
    required this.platformFee,
    required this.totalFare,
    required this.ruleLabel,
  });

  final RideServiceType service;
  final double distanceKm;
  final int baseFare;
  final int distanceFare;
  final int platformFee;
  final int totalFare;
  final String ruleLabel;

  String get formattedTotal => formatRupiah(totalFare);
  String get formattedBase => formatRupiah(baseFare);
  String get formattedDistance => formatRupiah(distanceFare);
  String get formattedPlatformFee => formatRupiah(platformFee);
  String get formattedDistanceKm =>
      distanceKm.toStringAsFixed(1).replaceAll('.', ',');
}

String formatRupiah(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    if (i > 0 && remaining % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return 'Rp${value < 0 ? '-' : ''}$buffer';
}

/// Local demo order. All data is mocked; no backend, GPS, or payment gateway.
class RideOrder {
  const RideOrder({
    required this.id,
    required this.service,
    required this.pickup,
    required this.destination,
    required this.fare,
    required this.status,
    required this.paymentHandoffStatus,
    required this.createdAt,
    this.promoCode,
    this.promoDiscount = 0,
    this.driver,
    this.cancelReason,
    this.isDriverSearchTimedOut = false,
  });

  final String id;
  final RideServiceType service;
  final RideLocation pickup;
  final RideLocation destination;
  final RideFareEstimate fare;
  final RideOrderStatus status;
  final RidePaymentHandoffStatus paymentHandoffStatus;
  final DateTime createdAt;
  final String? promoCode;
  final int promoDiscount;
  final RideDriver? driver;
  final String? cancelReason;
  final bool isDriverSearchTimedOut;

  RideOrder copyWith({
    String? id,
    RideServiceType? service,
    RideLocation? pickup,
    RideLocation? destination,
    RideFareEstimate? fare,
    RideOrderStatus? status,
    RidePaymentHandoffStatus? paymentHandoffStatus,
    DateTime? createdAt,
    RideDriver? driver,
    String? cancelReason,
    bool? isDriverSearchTimedOut,
    String? promoCode,
    int? promoDiscount,
  }) {
    return RideOrder(
      id: id ?? this.id,
      service: service ?? this.service,
      pickup: pickup ?? this.pickup,
      destination: destination ?? this.destination,
      fare: fare ?? this.fare,
      status: status ?? this.status,
      paymentHandoffStatus: paymentHandoffStatus ?? this.paymentHandoffStatus,
      createdAt: createdAt ?? this.createdAt,
      driver: driver ?? this.driver,
      cancelReason: cancelReason ?? this.cancelReason,
      isDriverSearchTimedOut:
          isDriverSearchTimedOut ?? this.isDriverSearchTimedOut,
      promoCode: promoCode ?? this.promoCode,
      promoDiscount: promoDiscount ?? this.promoDiscount,
    );
  }
}

/// Draft location data before an order exists.
class RideDraft {
  const RideDraft({
    this.service = RideServiceType.ojek,
    this.pickup,
    this.destination,
    this.distanceKm = 5.0,
  });

  final RideServiceType service;
  final RideLocation? pickup;
  final RideLocation? destination;
  final double distanceKm;

  bool get hasRoute => pickup != null && destination != null;

  RideDraft copyWith({
    RideServiceType? service,
    RideLocation? pickup,
    RideLocation? destination,
    double? distanceKm,
  }) {
    return RideDraft(
      service: service ?? this.service,
      pickup: pickup ?? this.pickup,
      destination: destination ?? this.destination,
      distanceKm: distanceKm ?? this.distanceKm,
    );
  }
}

class RideLocationValidation {
  const RideLocationValidation._();

  static const String _manualPlaceholder =
      'titik jemput belum dipilih (isi manual)';

  static String? pickup(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == _manualPlaceholder) {
      return 'Titik jemput wajib diisi.';
    }
    if (trimmed.length < 3) return 'Titik jemput minimal 3 karakter.';
    return null;
  }

  static String? destination(String value, {required String pickup}) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'Tujuan wajib diisi.';
    if (trimmed.length < 3) return 'Tujuan minimal 3 karakter.';
    if (trimmed.toLowerCase() == pickup.trim().toLowerCase()) {
      return 'Tujuan tidak boleh sama dengan titik jemput.';
    }
    return null;
  }
}
