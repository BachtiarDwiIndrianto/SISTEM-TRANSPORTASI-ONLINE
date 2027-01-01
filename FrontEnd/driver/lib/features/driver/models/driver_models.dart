enum DriverVerificationStatus { notSubmitted, pending, approved, rejected }

enum DriverDocumentStatus { incomplete, pending, approved, changesRequested }

extension DriverDocumentStatusX on DriverDocumentStatus {
  String get label => switch (this) {
    DriverDocumentStatus.incomplete => 'Belum dilengkapi (Demo)',
    DriverDocumentStatus.pending => 'Menunggu review (Demo)',
    DriverDocumentStatus.approved => 'Terverifikasi (Demo)',
    DriverDocumentStatus.changesRequested => 'Perlu perbaikan (Demo)',
  };

  String labelFor({required bool isDemo}) {
    if (isDemo) return label;
    return switch (this) {
      DriverDocumentStatus.incomplete => 'Belum diunggah',
      DriverDocumentStatus.pending => 'Menunggu review admin',
      DriverDocumentStatus.approved => 'Terverifikasi',
      DriverDocumentStatus.changesRequested => 'Perlu perbaikan',
    };
  }
}

extension DriverVerificationStatusX on DriverVerificationStatus {
  String get label => switch (this) {
    DriverVerificationStatus.notSubmitted => 'Belum dikirim (Demo)',
    DriverVerificationStatus.pending => 'Menunggu verifikasi (Demo)',
    DriverVerificationStatus.approved => 'Siap untuk DEMO (bukan verifikasi)',
    DriverVerificationStatus.rejected => 'Perlu perbaikan (Demo)',
  };

  String labelFor({required bool isDemo}) {
    if (isDemo) return label;
    return switch (this) {
      DriverVerificationStatus.notSubmitted => 'Belum diajukan',
      DriverVerificationStatus.pending => 'Menunggu verifikasi admin',
      DriverVerificationStatus.approved => 'Terverifikasi',
      DriverVerificationStatus.rejected => 'Ditolak / perlu perbaikan',
    };
  }
}

enum DriverService { ojek, mobil, food, delivery }

extension DriverServiceX on DriverService {
  String get label => switch (this) {
    DriverService.ojek => 'Ojek',
    DriverService.mobil => 'Mobil',
    DriverService.food => 'Makanan',
    DriverService.delivery => 'Kirim Barang',
  };

  String get code => switch (this) {
    DriverService.ojek => 'OJEK',
    DriverService.mobil => 'MOBIL',
    DriverService.food => 'FOOD',
    DriverService.delivery => 'DELIVERY',
  };

  String get vehicleTypeCode => switch (this) {
    DriverService.ojek => 'MOTOR',
    DriverService.mobil => 'MOBIL',
    DriverService.food => 'MOTOR',
    DriverService.delivery => 'MOTOR',
  };

  bool get hasDriverFlow =>
      this == DriverService.ojek || this == DriverService.mobil;

  bool get isFoodDelivery =>
      this == DriverService.food || this == DriverService.delivery;

  static DriverService fromCode(String? code) => switch (code?.toUpperCase()) {
    'MOBIL' => DriverService.mobil,
    'FOOD' => DriverService.food,
    'DELIVERY' => DriverService.delivery,
    _ => DriverService.ojek,
  };

  static DriverService fromVehicleType(String? vehicleType) =>
      switch (vehicleType?.toUpperCase()) {
        'MOBIL' => DriverService.mobil,
        _ => DriverService.ojek,
      };
}

enum DriverOrderStatus {
  offered,
  accepted,
  enRoute,
  arrived,
  inTrip,
  completed,
  delivered,
  declined,
  cancelled,
}

enum DriverPaymentStatus { pending, unpaid, paid, cancelled, voided }

extension DriverPaymentStatusX on DriverPaymentStatus {
  String get label => switch (this) {
    DriverPaymentStatus.pending => 'PENDING · belum dikonfirmasi',
    DriverPaymentStatus.unpaid => 'UNPAID · belum dibayar',
    DriverPaymentStatus.paid => 'PAID · lunas',
    DriverPaymentStatus.cancelled => 'CANCELLED · dibatalkan',
    DriverPaymentStatus.voided => 'VOID · dibatalkan',
  };

  static DriverPaymentStatus fromCode(String? code) =>
      switch (code?.toUpperCase()) {
        'UNPAID' => DriverPaymentStatus.unpaid,
        'PAID' => DriverPaymentStatus.paid,
        'CANCELLED' => DriverPaymentStatus.cancelled,
        'VOID' => DriverPaymentStatus.voided,
        _ => DriverPaymentStatus.pending,
      };
}

extension DriverOrderStatusX on DriverOrderStatus {
  String get label => switch (this) {
    DriverOrderStatus.offered => 'Penawaran masuk (Demo)',
    DriverOrderStatus.accepted => 'Pesanan diterima (Demo)',
    DriverOrderStatus.enRoute => 'Menuju penjemputan (Demo)',
    DriverOrderStatus.arrived => 'Tiba di titik jemput (Demo)',
    DriverOrderStatus.inTrip => 'Dalam perjalanan (Demo)',
    DriverOrderStatus.completed => 'Selesai (Demo)',
    DriverOrderStatus.delivered => 'Terkirim (Demo)',
    DriverOrderStatus.declined => 'Ditolak (Demo)',
    DriverOrderStatus.cancelled => 'Dibatalkan (Demo)',
  };

  String labelFor({required bool isDemo}) {
    if (isDemo) return label;
    return switch (this) {
      DriverOrderStatus.offered => 'Penawaran masuk',
      DriverOrderStatus.accepted => 'Diterima · siap jemput',
      DriverOrderStatus.enRoute => 'Menuju penjemputan',
      DriverOrderStatus.arrived => 'Tiba di titik jemput',
      DriverOrderStatus.inTrip => 'Dalam perjalanan',
      DriverOrderStatus.completed => 'Selesai',
      DriverOrderStatus.delivered => 'Terkirim',
      DriverOrderStatus.declined => 'Ditolak',
      DriverOrderStatus.cancelled => 'Dibatalkan',
    };
  }

  static DriverOrderStatus fromCode(String? code) =>
      switch (code?.toUpperCase()) {
        'CREATED' || 'SEARCHING' || 'OFFERED' => DriverOrderStatus.offered,
        'ACCEPTED' || 'DRIVER_ASSIGNED' => DriverOrderStatus.accepted,
        'DRIVER_EN_ROUTE' => DriverOrderStatus.enRoute,
        'DRIVER_ARRIVED' => DriverOrderStatus.arrived,
        'IN_TRIP' || 'PICKED_UP' || 'IN_TRANSIT' => DriverOrderStatus.inTrip,
        'COMPLETED' => DriverOrderStatus.completed,
        'DELIVERED' => DriverOrderStatus.delivered,
        'CANCELLED' || 'NO_DRIVER' => DriverOrderStatus.cancelled,
        'DECLINED' => DriverOrderStatus.declined,
        _ => DriverOrderStatus.offered,
      };
}

class DriverProfile {
  const DriverProfile({
    required this.id,
    required this.name,
    required this.phone,
    this.email = '',
    this.isDemo = true,
  });

  final String id;
  final String name;
  final String phone;
  final String email;
  final bool isDemo;

  DriverProfile copyWith({
    String? name,
    String? phone,
    String? email,
    bool? isDemo,
  }) => DriverProfile(
    id: id,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    isDemo: isDemo ?? this.isDemo,
  );
}

class DriverVehicle {
  const DriverVehicle({
    required this.id,
    required this.type,
    required this.brandModel,
    required this.plateNumber,
    this.stnkNumber = '',
    this.isPrimary = true,
  });

  final String id;
  final DriverService type;
  final String brandModel;
  final String plateNumber;
  final String stnkNumber;
  final bool isPrimary;
}

class DriverOrder {
  const DriverOrder({
    required this.id,
    required this.service,
    required this.pickupAddress,
    required this.destinationAddress,
    required this.createdAt,
    this.publicId,
    this.offerId,
    this.version = 1,
    this.pickupLat,
    this.pickupLng,
    this.dropoffLat,
    this.dropoffLng,
    this.encodedPolyline,
    this.status = DriverOrderStatus.offered,
    this.backendStatus,
    this.paymentStatus = DriverPaymentStatus.pending,
    this.paymentMethod = 'CASH',
    this.amount,
    this.customerName = 'Pelanggan Demo',
    this.note,
    this.merchantName,
    this.itemSummary,
    this.packageDescription,
    this.recipientName,
    this.isDemo = true,
  });

  final String id;
  final String? publicId;
  final String? offerId;
  final int version;
  final DriverService service;
  final String pickupAddress;
  final String destinationAddress;
  final double? pickupLat;
  final double? pickupLng;
  final double? dropoffLat;
  final double? dropoffLng;
  final String? encodedPolyline;
  final DateTime createdAt;
  final DriverOrderStatus status;
  final String? backendStatus;
  final DriverPaymentStatus paymentStatus;
  final String paymentMethod;
  final double? amount;
  final String customerName;
  final String? note;
  final String? merchantName;
  final String? itemSummary;
  final String? packageDescription;
  final String? recipientName;
  final bool isDemo;

  String get displayCode =>
      (publicId != null && publicId!.isNotEmpty) ? publicId! : id;

  DriverOrder copyWith({
    DriverOrderStatus? status,
    String? backendStatus,
    DriverPaymentStatus? paymentStatus,
    int? version,
    String? offerId,
    double? amount,
  }) => DriverOrder(
    id: id,
    publicId: publicId,
    offerId: offerId ?? this.offerId,
    version: version ?? this.version,
    service: service,
    pickupAddress: pickupAddress,
    destinationAddress: destinationAddress,
    pickupLat: pickupLat,
    pickupLng: pickupLng,
    dropoffLat: dropoffLat,
    dropoffLng: dropoffLng,
    encodedPolyline: encodedPolyline,
    createdAt: createdAt,
    status: status ?? this.status,
    backendStatus: backendStatus ?? this.backendStatus,
    paymentStatus: paymentStatus ?? this.paymentStatus,
    paymentMethod: paymentMethod,
    amount: amount ?? this.amount,
    customerName: customerName,
    note: note,
    merchantName: merchantName,
    itemSummary: itemSummary,
    packageDescription: packageDescription,
    recipientName: recipientName,
    isDemo: isDemo,
  );
}

class DriverEarningEntry {
  const DriverEarningEntry({
    required this.id,
    required this.orderId,
    required this.publicId,
    required this.service,
    required this.status,
    required this.createdAt,
    this.amount,
  });

  final String id;
  final String orderId;
  final String publicId;
  final DriverService service;
  final String status;
  final DateTime createdAt;
  final double? amount;
}

enum DriverDemoNotificationCategory { account, order, safety, system }

extension DriverDemoNotificationCategoryX on DriverDemoNotificationCategory {
  String get label => switch (this) {
    DriverDemoNotificationCategory.account => 'Akun',
    DriverDemoNotificationCategory.order => 'Pesanan',
    DriverDemoNotificationCategory.safety => 'Keselamatan',
    DriverDemoNotificationCategory.system => 'Sistem',
  };

  static DriverDemoNotificationCategory fromType(String? type) {
    final upper = type?.toUpperCase() ?? '';
    if (upper.contains('ORDER') || upper.contains('TRIP')) {
      return DriverDemoNotificationCategory.order;
    }
    if (upper.contains('SOS') || upper.contains('SAFETY')) {
      return DriverDemoNotificationCategory.safety;
    }
    if (upper.contains('DRIVER') || upper.contains('ACCOUNT')) {
      return DriverDemoNotificationCategory.account;
    }
    return DriverDemoNotificationCategory.system;
  }
}

class DriverDemoNotification {
  const DriverDemoNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
    this.category = DriverDemoNotificationCategory.system,
    this.orderId,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String message;
  final DateTime createdAt;
  final DriverDemoNotificationCategory category;
  final String? orderId;
  final bool isRead;

  DriverDemoNotification markRead() => DriverDemoNotification(
    id: id,
    title: title,
    message: message,
    createdAt: createdAt,
    category: category,
    orderId: orderId,
    isRead: true,
  );
}

enum DriverDemoHelpCategory { order, account, app, safety, other }

extension DriverDemoHelpCategoryX on DriverDemoHelpCategory {
  String get label => switch (this) {
    DriverDemoHelpCategory.order => 'Pesanan',
    DriverDemoHelpCategory.account => 'Akun',
    DriverDemoHelpCategory.app => 'Aplikasi',
    DriverDemoHelpCategory.safety => 'Keselamatan',
    DriverDemoHelpCategory.other => 'Lainnya',
  };
}

class DriverDemoHelpNote {
  const DriverDemoHelpNote({
    required this.id,
    required this.category,
    required this.message,
    required this.createdAt,
  });

  final String id;
  final DriverDemoHelpCategory category;
  final String message;
  final DateTime createdAt;
}
