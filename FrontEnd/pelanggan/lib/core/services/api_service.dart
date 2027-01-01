import '../network/api_client.dart';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../features/account/data/account_repository.dart';
import '../../features/account/data/support_repository.dart';
import '../../features/auth/models/customer_profile.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/notifications/data/notification_repository.dart';
import '../../features/ride/data/order_repository.dart';
import '../../features/food/data/food_catalog_repository.dart';
import '../../features/checkout/data/checkout_repository.dart';
import '../../features/promo/data/promo_repository.dart';

/// Singleton yang menyimpan satu ApiClient dan menyediakan semua repository.
/// Gunakan ApiService.instance di seluruh app.
class ApiService {
  ApiService._() {
    _client = ApiClient();
    auth = AuthRepository(_client);
    account = AccountRepository(_client);
    support = SupportRepository(_client);
    orders = OrderRepository(_client);
    notifications = NotificationRepository(_client);
    foodCatalog = FoodCatalogRepository(_client);
    checkout = CheckoutRepository(_client);
    promos = PromoRepository(_client);
  }

  static final ApiService instance = ApiService._();
  static const _refreshTokenKey = 'customer_refresh_token';
  static const _secureStorage = FlutterSecureStorage();

  late final ApiClient _client;
  late final AuthRepository auth;
  late final AccountRepository account;
  late final SupportRepository support;
  late final OrderRepository orders;
  late final NotificationRepository notifications;
  late final FoodCatalogRepository foodCatalog;
  late final CheckoutRepository checkout;
  late final PromoRepository promos;

  /// Dipanggil setelah login berhasil.
  void setAccessToken(String token) => _client.setAccessToken(token);

  Future<void> persistSession(Map<String, Object?> response) async {
    final accessToken = response['accessToken']?.toString();
    final refreshToken = response['refreshToken']?.toString();
    if (accessToken == null ||
        accessToken.isEmpty ||
        refreshToken == null ||
        refreshToken.isEmpty) {
      throw const ApiException(
        statusCode: 502,
        code: 'SESSION_TOKENS_MISSING',
        message: 'Server tidak mengirim token sesi yang lengkap.',
      );
    }
    await _secureStorage.write(key: _refreshTokenKey, value: refreshToken);
    _client.setAccessToken(accessToken);
  }

  Future<CustomerProfile?> restoreCustomerSession() async {
    try {
      final refreshToken = await _secureStorage.read(key: _refreshTokenKey);
      if (refreshToken == null || refreshToken.isEmpty) return null;
      final response = await auth.refreshToken(refreshToken: refreshToken);
      final user = response['user'];
      if (user is! Map<String, Object?> || user['role'] != 'customer') {
        await _discardSavedSession();
        return null;
      }
      await persistSession(response);
      return auth.profileFromLoginResponse(response);
    } on ApiException catch (error) {
      if (error.statusCode == 401 || error.statusCode == 403) {
        await _discardSavedSession();
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> clearSession() async {
    try {
      await auth.logout();
    } finally {
      await _discardSavedSession();
    }
  }

  Future<void> _discardSavedSession() async {
    _client.setAccessToken(null);
    try {
      await _secureStorage.delete(key: _refreshTokenKey);
    } catch (_) {
      return;
    }
  }

  /// Dipanggil saat logout.
  void clearAccessToken() => _client.setAccessToken(null);

  Future<void> dispose() => _client.close();
}
