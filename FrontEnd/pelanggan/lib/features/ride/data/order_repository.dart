import 'dart:math';

import '../../../core/network/api_client.dart';

class OrderRepository {
  const OrderRepository(this._client);

  final ApiClient _client;

  /// GET /services
  Future<Map<String, Object?>> listServices() async {
    return _client.get('/services');
  }

  /// GET /places/search
  Future<Map<String, Object?>> searchPlaces(
    String query, {
    double? latitude,
    double? longitude,
  }) {
    final parameters = <String, String>{'q': query};
    if (latitude != null && longitude != null) {
      parameters['lat'] = latitude.toString();
      parameters['lon'] = longitude.toString();
    }
    return _client.get(
      '/places/search?${Uri(queryParameters: parameters).query}',
    );
  }

  /// POST /pricing/estimates
  Future<Map<String, Object?>> createEstimate({
    required String serviceId,
    required String pickupAddress,
    required double pickupLat,
    required double pickupLng,
    required String dropoffAddress,
    required double dropoffLat,
    required double dropoffLng,
    String? promoCode,
  }) async {
    return _client.post(
      '/pricing/estimates',
      body: {
        'serviceId': serviceId,
        'pickup': {
          'address': pickupAddress,
          'lat': pickupLat,
          'lng': pickupLng,
        },
        'dropoff': {
          'address': dropoffAddress,
          'lat': dropoffLat,
          'lng': dropoffLng,
        },
        if (promoCode != null && promoCode.trim().isNotEmpty)
          'promoCode': promoCode.trim().toUpperCase(),
      },
    );
  }

  /// POST /orders
  Future<Map<String, Object?>> createOrder({
    required String serviceId,
    required String estimateRef,
    required String pickupAddress,
    required double pickupLat,
    required double pickupLng,
    required String dropoffAddress,
    required double dropoffLat,
    required double dropoffLng,
    String? note,
    String paymentMethod = 'CASH',
    required String idempotencyKey,
  }) async {
    return _client.post(
      '/orders',
      body: {
        'serviceId': serviceId,
        'estimateRef': estimateRef,
        'paymentMethod': paymentMethod,
        'pickup': {
          'address': pickupAddress,
          'lat': pickupLat,
          'lng': pickupLng,
        },
        'dropoff': {
          'address': dropoffAddress,
          'lat': dropoffLat,
          'lng': dropoffLng,
        },
        if (note != null && note.isNotEmpty) 'note': note.trim(),
      },
      idempotencyKey: idempotencyKey,
    );
  }

  /// GET /orders  (list pesanan pelanggan)
  Future<Map<String, Object?>> listOrders({
    int page = 1,
    int limit = 50,
    String? status,
    String? statusGroup,
    String? serviceCode,
    String? search,
    String? from,
    String? to,
  }) async {
    final query = <String, String>{'page': '$page', 'limit': '$limit'};
    if (status != null) query['status'] = status;
    if (statusGroup != null) query['statusGroup'] = statusGroup;
    if (serviceCode != null) query['serviceCode'] = serviceCode;
    if (search != null && search.isNotEmpty) query['search'] = search;
    if (from != null) query['from'] = from;
    if (to != null) query['to'] = to;
    return _client.get('/orders?${Uri(queryParameters: query).query}');
  }

  /// GET /orders/:id
  Future<Map<String, Object?>> getOrder(String orderId) async {
    return _client.get('/orders/$orderId');
  }

  /// POST /orders/:id/cancellations
  Future<Map<String, Object?>> cancelOrder({
    required String orderId,
    required String reason,
    int version = 1,
    String action = 'confirm',
  }) async {
    return _client.post(
      '/orders/$orderId/cancellations',
      body: {'action': action, 'version': version, 'reason': reason},
      idempotencyKey: _makeKey('cancel-$orderId'),
    );
  }

  /// GET /orders/:id/tracking
  Future<Map<String, Object?>> getTracking(String orderId) async {
    return _client.get('/orders/$orderId/tracking');
  }

  /// GET /orders/:id/ratings
  Future<Map<String, Object?>> getRating(String orderId) =>
      _client.get('/orders/$orderId/ratings');

  /// POST /orders/:id/ratings
  Future<Map<String, Object?>> submitRating({
    required String orderId,
    required int rating,
  }) => _client.post('/orders/$orderId/ratings', body: {'rating': rating});

  /// GET /orders/:id/messages
  Future<Map<String, Object?>> listMessages(String orderId) async {
    return _client.get('/orders/$orderId/messages');
  }

  /// POST /orders/:id/messages
  Future<Map<String, Object?>> sendMessage({
    required String orderId,
    required String body,
  }) async {
    return _client.post(
      '/orders/$orderId/messages',
      body: {'body': body.trim()},
    );
  }

  Future<Map<String, Object?>> createSosEvent({
    String? orderId,
    double? latitude,
    double? longitude,
  }) => _client.post(
    '/sos/events',
    body: {
      if (orderId != null && orderId.isNotEmpty) 'orderId': orderId,
      if (latitude != null && longitude != null) ...{
        'latitude': latitude,
        'longitude': longitude,
      },
    },
  );

  String _makeKey(String seed) {
    final rand = Random.secure().nextInt(0xFFFFFF).toRadixString(16);
    return '$seed-$rand';
  }
}
