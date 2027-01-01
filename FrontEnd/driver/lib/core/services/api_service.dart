import '../network/api_client.dart';
import '../../features/auth/data/driver_auth_repository.dart';
import '../../features/driver/data/driver_backend_repository.dart';
import '../../features/notifications/data/driver_notification_repository.dart';
import '../../features/orders/data/driver_order_repository.dart';

/// Holds a single ApiClient and typed backend repositories for DriverApp.
class ApiService {
  ApiService({ApiClient? client}) : _client = client ?? ApiClient() {
    auth = DriverAuthRepository(_client);
    driver = DriverBackendRepository(_client);
    orders = DriverOrderRepository(_client);
    notifications = DriverNotificationRepository(_client);
  }

  static final ApiService instance = ApiService();

  final ApiClient _client;
  late final DriverAuthRepository auth;
  late final DriverBackendRepository driver;
  late final DriverOrderRepository orders;
  late final DriverNotificationRepository notifications;

  void setAccessToken(String? token) => _client.setAccessToken(token);

  String? get accessToken => _client.accessToken;

  Future<void> dispose() => _client.close();
}
