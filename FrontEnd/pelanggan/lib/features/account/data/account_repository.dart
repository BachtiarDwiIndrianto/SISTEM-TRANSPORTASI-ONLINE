import '../../../core/network/api_client.dart';

class AccountRepository {
  const AccountRepository(this._client);

  final ApiClient _client;

  /// GET /customers/me
  Future<Map<String, Object?>> getProfile() async {
    return _client.get('/customers/me');
  }

  Future<Map<String, Object?>> getWallet() =>
      _client.get('/customers/me/wallet');

  Future<Map<String, Object?>> getAward() => _client.get('/awards/me');

  /// PATCH /customers/me
  Future<Map<String, Object?>> updateProfile({
    String? name,
    String? gender,
  }) async {
    return _client.patch(
      '/customers/me',
      body: {'name': name?.trim(), 'gender': gender}
        ..removeWhere((_, v) => v == null),
    );
  }

  /// GET /customers/me/addresses
  Future<Map<String, Object?>> listAddresses() async {
    return _client.get('/customers/me/addresses');
  }

  /// POST /customers/me/addresses
  Future<Map<String, Object?>> createAddress({
    required String label,
    required String addressLine,
    double? latitude,
    double? longitude,
    bool isFavorite = false,
  }) async {
    return _client.post(
      '/customers/me/addresses',
      body: {
        'label': label.trim(),
        'addressLine': addressLine.trim(),
        'latitude': latitude,
        'longitude': longitude,
        'isFavorite': isFavorite,
      }..removeWhere((_, v) => v == null),
    );
  }
}
