import '../../../core/network/api_client.dart';

class CheckoutRepository {
  const CheckoutRepository(this._client);

  final ApiClient _client;

  Future<List<int>> getDeliveryProof(String orderId) =>
      _client.getBytes('/orders/$orderId/shipment-proof');

  Future<Map<String, Object?>> quoteFood({
    required String merchantId,
    required List<Map<String, Object?>> items,
    required String dropoffAddress,
    required double dropoffLatitude,
    required double dropoffLongitude,
    String? note,
    String? promoCode,
  }) => _client.post(
    '/pricing/checkout-estimates',
    body: {
      'serviceCode': 'FOOD',
      'merchantId': merchantId,
      'items': items,
      'dropoff': {
        'address': dropoffAddress,
        'lat': dropoffLatitude,
        'lng': dropoffLongitude,
      },
      if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
      if (promoCode != null && promoCode.trim().isNotEmpty)
        'promoCode': promoCode.trim().toUpperCase(),
    },
  );

  Future<Map<String, Object?>> createFoodOrder({
    required String estimateRef,
    required String idempotencyKey,
    String? paymentMethod,
  }) => _client.post(
    '/orders/food',
    body: {
      'estimateRef': estimateRef,
      'paymentMethod?': paymentMethod,
    },
    idempotencyKey: idempotencyKey,
  );

  Future<Map<String, Object?>> quoteDelivery({
    required String pickupAddress,
    required double pickupLatitude,
    required double pickupLongitude,
    required String dropoffAddress,
    required double dropoffLatitude,
    required double dropoffLongitude,
    required String recipientName,
    required String recipientPhone,
    required String itemDescription,
    required double weightKg,
    required double lengthCm,
    required double widthCm,
    required double heightCm,
  }) => _client.post(
    '/pricing/checkout-estimates',
    body: {
      'serviceCode': 'DELIVERY',
      'pickup': {
        'address': pickupAddress,
        'lat': pickupLatitude,
        'lng': pickupLongitude,
      },
      'dropoff': {
        'address': dropoffAddress,
        'lat': dropoffLatitude,
        'lng': dropoffLongitude,
      },
      'recipientName': recipientName.trim(),
      'recipientPhone': recipientPhone.trim(),
      'itemDescription': itemDescription.trim(),
      'weightKg': weightKg,
      'lengthCm': lengthCm,
      'widthCm': widthCm,
      'heightCm': heightCm,
    },
  );

  Future<Map<String, Object?>> createDeliveryOrder({
    required String estimateRef,
    required String idempotencyKey,
    String? paymentMethod,
  }) => _client.post(
    '/orders/deliveries',
    body: {
      'estimateRef': estimateRef,
      'paymentMethod?': paymentMethod,
    },
    idempotencyKey: idempotencyKey,
  );

  Future<Map<String, Object?>> getPayment(String orderId) =>
      _client.get('/orders/$orderId/payment');

  Future<Map<String, Object?>> startMidtransPayment(String orderId) =>
      _client.post('/orders/$orderId/payment/midtrans');

  Future<Map<String, Object?>> startLocalMockPayment(
    String orderId,
    String method,
  ) => _client.post('/orders/$orderId/payment/local', body: {'method': method});

  Future<Map<String, Object?>> setLocalMockPaymentResult(
    String orderId,
    String status,
  ) => _client.post(
    '/orders/$orderId/payment/local/result',
    body: {'status': status},
  );

  Future<Map<String, Object?>> chooseCashFallback(String orderId) =>
      _client.post('/orders/$orderId/payment/cash-fallback');

  Future<Map<String, Object?>> getOrder(String orderId) =>
      _client.get('/orders/$orderId');
}
