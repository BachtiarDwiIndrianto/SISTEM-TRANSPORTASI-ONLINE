enum DriverVerificationStatus { notSubmitted, pending, approved, rejected }

enum DriverDocumentStatus { incomplete, pending, changesRequested }

extension DriverDocumentStatusX on DriverDocumentStatus {
  String get label => switch (this) {
    DriverDocumentStatus.incomplete => 'Belum dilengkapi (Demo)',
    DriverDocumentStatus.pending => 'Menunggu review (Demo)',
    DriverDocumentStatus.changesRequested => 'Perlu perbaikan (Demo)',
  };
}

extension DriverVerificationStatusX on DriverVerificationStatus {
  String get label => switch (this) {
    DriverVerificationStatus.notSubmitted => 'Belum dikirim (Demo)',
    DriverVerificationStatus.pending => 'Menunggu verifikasi (Demo)',
    DriverVerificationStatus.approved => 'Siap untuk DEMO (bukan verifikasi)',
    DriverVerificationStatus.rejected => 'Perlu perbaikan (Demo)',
  };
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

  bool get hasDriverFlow =>
      this == DriverService.ojek || this == DriverService.mobil;
}

enum DriverOrderStatus { offered, enRoute, inTrip, completed, declined }

enum DriverPaymentStatus { pending }

extension DriverPaymentStatusX on DriverPaymentStatus {
  String get label => switch (this) {
    DriverPaymentStatus.pending => 'PENDING · belum dikonfirmasi',
  };
}

extension DriverOrderStatusX on DriverOrderStatus {
  String get label => switch (this) {
    DriverOrderStatus.offered => 'Penawaran masuk (Demo)',
    DriverOrderStatus.enRoute => 'Menuju penjemputan (Demo)',
    DriverOrderStatus.inTrip => 'Dalam perjalanan (Demo)',
    DriverOrderStatus.completed => 'Selesai (Demo)',
    DriverOrderStatus.declined => 'Ditolak (Demo)',
  };
}

class DriverProfile {
  const DriverProfile({
    required this.id,
    required this.name,
    required this.phone,
    this.email = '',
  });

  final String id;
  final String name;
  final String phone;
  final String email;

  DriverProfile copyWith({String? name, String? email}) => DriverProfile(
    id: id,
    name: name ?? this.name,
    phone: phone,
    email: email ?? this.email,
  );
}

class DriverVehicle {
  const DriverVehicle({
    required this.id,
    required this.type,
    required this.brandModel,
    required this.plateNumber,
  });

  final String id;
  final DriverService type;
  final String brandModel;
  final String plateNumber;
}

class DriverOrder {
  const DriverOrder({
    required this.id,
    required this.service,
    required this.pickupAddress,
    required this.destinationAddress,
    required this.createdAt,
    this.status = DriverOrderStatus.offered,
    this.paymentStatus = DriverPaymentStatus.pending,
    this.customerName = 'Pelanggan Demo',
    this.note,
    this.merchantName,
    this.itemSummary,
    this.packageDescription,
    this.recipientName,
  });

  final String id;
  final DriverService service;
  final String pickupAddress;
  final String destinationAddress;
  final DateTime createdAt;
  final DriverOrderStatus status;
  final DriverPaymentStatus paymentStatus;
  final String customerName;
  final String? note;
  final String? merchantName;
  final String? itemSummary;
  final String? packageDescription;
  final String? recipientName;

  DriverOrder copyWith({
    DriverOrderStatus? status,
    DriverPaymentStatus? paymentStatus,
  }) => DriverOrder(
    id: id,
    service: service,
    pickupAddress: pickupAddress,
    destinationAddress: destinationAddress,
    createdAt: createdAt,
    status: status ?? this.status,
    paymentStatus: paymentStatus ?? this.paymentStatus,
    customerName: customerName,
    note: note,
    merchantName: merchantName,
    itemSummary: itemSummary,
    packageDescription: packageDescription,
    recipientName: recipientName,
  );
}

enum DriverDemoNotificationCategory { account, order, safety, system }

extension DriverDemoNotificationCategoryX on DriverDemoNotificationCategory {
  String get label => switch (this) {
    DriverDemoNotificationCategory.account => 'Akun',
    DriverDemoNotificationCategory.order => 'Pesanan',
    DriverDemoNotificationCategory.safety => 'Keselamatan',
    DriverDemoNotificationCategory.system => 'Sistem',
  };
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
