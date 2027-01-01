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

/// Payment state returned by the server for a CR001 order. Labels describe the
/// confirmed server state only; no status is inferred before confirmation.
class BackendPayment {
  const BackendPayment({
    required this.orderId,
    required this.method,
    required this.status,
    required this.amount,
    this.paymentUrl,
    this.confirmedAt,
    this.orderStatus = '',
    this.canStartPayment = false,
    this.canFallbackToCash = false,
    this.attemptCount = 0,
    this.maxAttempts,
    this.expiresAt,
    this.digitalRetryConfigured = false,
    this.paymentType,
    this.isLocalMock = false,
    this.latestAttemptStatus,
  });

  factory BackendPayment.fromResponse(Map<String, Object?> response) {
    final rawAmount = response['amount'];
    final rawConfirmed = response['confirmedAt'];
    return BackendPayment(
      orderId: response['orderId']?.toString() ?? '',
      method: response['method']?.toString() ?? '',
      status: response['status']?.toString() ?? 'PENDING',
      amount: rawAmount is num
          ? rawAmount.round()
          : int.tryParse(rawAmount?.toString() ?? '') ?? 0,
      paymentUrl: response['paymentUrl']?.toString(),
      confirmedAt: rawConfirmed == null
          ? null
          : DateTime.tryParse(rawConfirmed.toString()),
      orderStatus: response['orderStatus']?.toString() ?? '',
      canStartPayment: response['canStartPayment'] == true,
      canFallbackToCash: response['canFallbackToCash'] == true,
      attemptCount: response['attemptCount'] is num
          ? (response['attemptCount'] as num).toInt()
          : int.tryParse(response['attemptCount']?.toString() ?? '') ?? 0,
      maxAttempts: response['maxAttempts'] is num
          ? (response['maxAttempts'] as num).toInt()
          : int.tryParse(response['maxAttempts']?.toString() ?? ''),
      expiresAt: response['expiresAt'] == null
          ? null
          : DateTime.tryParse(response['expiresAt'].toString()),
      digitalRetryConfigured: response['digitalRetryConfigured'] == true,
      paymentType: response['paymentType']?.toString(),
      isLocalMock: response['isLocalMock'] == true,
      latestAttemptStatus: response['latestAttemptStatus']?.toString(),
    );
  }

  final String orderId;
  final String method;
  final String status;
  final int amount;
  final String? paymentUrl;
  final DateTime? confirmedAt;
  final String orderStatus;
  final bool canStartPayment;
  final bool canFallbackToCash;
  final int attemptCount;
  final int? maxAttempts;
  final DateTime? expiresAt;
  final bool digitalRetryConfigured;
  final String? paymentType;
  final bool isLocalMock;
  final String? latestAttemptStatus;

  bool get hasPaymentLink =>
      paymentUrl != null && paymentUrl!.trim().isNotEmpty;

  String get statusLabel => switch (status.toUpperCase()) {
    'PAID' => 'Lunas',
    'PENDING' => 'Menunggu pembayaran',
    'PROCESSING' => 'Pembayaran diproses',
    'FAILED' => 'Pembayaran gagal',
    'EXPIRED' => 'Kedaluwarsa',
    'CANCELLED' => 'Dibatalkan',
    'REFUNDED' => 'Dana dikembalikan',
    _ => 'Status dari server: $status',
  };
}
