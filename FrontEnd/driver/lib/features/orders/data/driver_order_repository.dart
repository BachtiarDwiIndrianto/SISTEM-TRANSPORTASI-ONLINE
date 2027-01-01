import '../../../core/network/api_client.dart';

class DriverOrderRepository {
  const DriverOrderRepository(this._client);

  final ApiClient _client;

  Future<List<Map<String, Object?>>> listOffers() async {
    final response = await _client.get('/drivers/me/offers');
    final raw = response['data'];
    if (raw is! List) return const [];
    return raw.whereType<Map<String, Object?>>().toList(growable: false);
  }

  Future<Map<String, Object?>> acceptOffer({
    required String orderId,
    required String offerId,
  }) {
    return _client.post('/orders/$orderId/accept', body: {'offerId': offerId});
  }

  Future<Map<String, Object?>> rejectOffer({
    required String orderId,
    required String offerId,
    String? reason,
  }) {
    return _client.post(
      '/orders/$orderId/reject',
      body: {
        'offerId': offerId,
        if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
      },
    );
  }

  Future<Map<String, Object?>> recordTripEvent({
    required String orderId,
    required String event,
    required int version,
  }) {
    return _client.post(
      '/orders/$orderId/events',
      body: {'event': event, 'version': version},
    );
  }

  Future<Map<String, Object?>> cancelOrder({
    required String orderId,
    required String reason,
    required int version,
  }) => _client.post(
    '/orders/$orderId/cancellations',
    body: {'action': 'confirm', 'reason': reason.trim(), 'version': version},
  );

  Future<List<Map<String, Object?>>> listOrders({
    int page = 1,
    int limit = 20,
    String? status,
  }) async {
    final buffer = StringBuffer('/orders?page=$page&limit=$limit');
    if (status != null && status.isNotEmpty) {
      buffer.write('&status=$status');
    }
    final response = await _client.get(buffer.toString());
    final raw = response['data'];
    if (raw is! List) return const [];
    return raw.whereType<Map<String, Object?>>().toList(growable: false);
  }

  Future<Map<String, Object?>> getOrderDetail(String orderId) {
    return _client.get('/orders/$orderId');
  }

  Future<Map<String, Object?>> getRating(String orderId) =>
      _client.get('/orders/$orderId/ratings');

  Future<Map<String, Object?>> submitRating({
    required String orderId,
    required int rating,
  }) => _client.post('/orders/$orderId/ratings', body: {'rating': rating});

  Future<Map<String, Object?>> confirmCashPayment(String orderId) {
    return _client.post('/orders/$orderId/payment/cash-confirm');
  }

  Future<List<Map<String, Object?>>> listEarnings({
    int page = 1,
    int limit = 50,
  }) async {
    final response = await _client.get(
      '/drivers/me/earnings?page=$page&limit=$limit',
    );
    final raw = response['data'];
    if (raw is! List) return const [];
    return raw.whereType<Map<String, Object?>>().toList(growable: false);
  }

  Future<List<Map<String, Object?>>> listMessages(String orderId) async {
    final response = await _client.get('/orders/$orderId/messages');
    final raw = response['data'];
    if (raw is! List) return const [];
    return raw.whereType<Map<String, Object?>>().toList(growable: false);
  }

  Future<Map<String, Object?>> sendMessage({
    required String orderId,
    required String body,
  }) {
    return _client.post(
      '/orders/$orderId/messages',
      body: {'body': body.trim()},
    );
  }
}
