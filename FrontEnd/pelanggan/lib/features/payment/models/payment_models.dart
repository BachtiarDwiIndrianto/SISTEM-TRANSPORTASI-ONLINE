enum PaymentService { ojek, mobil, food, delivery }

extension PaymentServiceX on PaymentService {
  String get id => switch (this) {
    PaymentService.ojek => 'OJEK',
    PaymentService.mobil => 'MOBIL',
    PaymentService.food => 'FOOD',
    PaymentService.delivery => 'DELIVERY',
  };

  String get label => switch (this) {
    PaymentService.ojek => 'Ojek',
    PaymentService.mobil => 'Mobil',
    PaymentService.food => 'Makanan',
    PaymentService.delivery => 'Kirim Barang',
  };

  static PaymentService? tryParse(String? value) {
    for (final service in PaymentService.values) {
      if (service.id == value?.toUpperCase()) return service;
    }
    return null;
  }
}

enum PaymentMethod { cash, qrisDemo, externalWalletDemo }

extension PaymentMethodX on PaymentMethod {
  String get label => switch (this) {
    PaymentMethod.cash => 'Tunai (Demo)',
    PaymentMethod.qrisDemo => 'QRIS simulasi (Demo)',
    PaymentMethod.externalWalletDemo => 'E-Wallet eksternal (Demo)',
  };
}

enum PaymentStatus { pending, processing, paid, failed, expired, cancelled }

extension PaymentStatusX on PaymentStatus {
  String get label => switch (this) {
    PaymentStatus.pending => 'Belum dibayar (Demo)',
    PaymentStatus.processing => 'Menunggu simulasi (Demo)',
    PaymentStatus.paid => 'Berhasil (Simulasi)',
    PaymentStatus.failed => 'Gagal (Simulasi)',
    PaymentStatus.expired => 'Kedaluwarsa (Demo)',
    PaymentStatus.cancelled => 'Dibatalkan (Demo)',
  };
}

class PaymentAttempt {
  const PaymentAttempt({
    required this.id,
    required this.orderId,
    required this.method,
    required this.status,
    required this.startedAt,
    required this.expiresAt,
  });

  final String id;
  final String orderId;
  final PaymentMethod method;
  final PaymentStatus status;
  final DateTime startedAt;
  final DateTime expiresAt;

  PaymentAttempt copyWith({PaymentStatus? status}) => PaymentAttempt(
    id: id,
    orderId: orderId,
    method: method,
    status: status ?? this.status,
    startedAt: startedAt,
    expiresAt: expiresAt,
  );
}

class DemoPaymentOrder {
  const DemoPaymentOrder({
    required this.id,
    required this.service,
    required this.serviceCompleted,
    this.amount,
  });

  final String id;
  final PaymentService service;
  final bool serviceCompleted;
  final int? amount;

  bool get canPay => serviceCompleted && amount != null && amount! > 0;
}
