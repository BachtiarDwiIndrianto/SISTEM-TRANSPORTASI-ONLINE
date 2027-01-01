import '../../../core/network/api_client.dart';

class NotificationRepository {
  const NotificationRepository(this._client);

  final ApiClient _client;

  /// GET /notifications
  Future<Map<String, Object?>> listNotifications({
    int page = 1,
    int limit = 20,
    bool? isRead,
  }) async {
    final params = StringBuffer('/notifications?page=$page&limit=$limit');
    if (isRead != null) params.write('&isRead=$isRead');
    return _client.get(params.toString());
  }

  /// PATCH /notifications/:id/read
  Future<Map<String, Object?>> markRead(String notificationId) async {
    return _client.patch('/notifications/$notificationId/read', body: {});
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
