import '../../../core/network/api_client.dart';

class DriverNotificationRepository {
  const DriverNotificationRepository(this._client);

  final ApiClient _client;

  Future<List<Map<String, Object?>>> listNotifications({
    int page = 1,
    int limit = 50,
    bool? isRead,
  }) async {
    final params = StringBuffer('/notifications?page=$page&limit=$limit');
    if (isRead != null) params.write('&isRead=$isRead');
    final response = await _client.get(params.toString());
    final raw = response['data'];
    if (raw is! List) return const [];
    return raw.whereType<Map<String, Object?>>().toList(growable: false);
  }

  Future<Map<String, Object?>> markRead(String notificationId) {
    return _client.patch(
      '/notifications/$notificationId',
      body: {'isRead': true},
    );
  }

  Future<Map<String, Object?>> registerDeviceToken({
    required String token,
    required String deviceId,
    required String platform,
  }) => _client.put(
    '/notifications/device-token',
    body: {'token': token, 'deviceId': deviceId, 'platform': platform},
  );

  Future<Map<String, Object?>> unregisterDeviceToken(String deviceId) => _client
      .delete('/notifications/device-token', body: {'deviceId': deviceId});
}
