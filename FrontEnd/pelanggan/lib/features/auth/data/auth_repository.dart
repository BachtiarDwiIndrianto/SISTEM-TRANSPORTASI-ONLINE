import '../../../core/network/api_client.dart';
import '../models/customer_profile.dart';

class AuthRepository {
  const AuthRepository(this._client);

  final ApiClient _client;

  String _normalizeIdentity(String value) {
    final trimmed = value.trim();
    if (trimmed.contains('@')) return trimmed;

    final compact = trimmed.replaceAll(RegExp(r'[\s().-]'), '');
    if (compact.startsWith('0')) return '+62${compact.substring(1)}';
    if (compact.startsWith('62')) return '+$compact';
    return compact;
  }

  /// POST /auth/registrations
  Future<Map<String, Object?>> register({
    required String name,
    String? phone,
    required String password,
    String? email,
    String? gender,
  }) async {
    return _client.post(
      '/auth/registrations',
      body: {
        'name': name.trim(),
        'phone': phone != null && phone.trim().isNotEmpty
            ? _normalizeIdentity(phone)
            : null,
        'email': email != null && email.trim().isNotEmpty ? email.trim() : null,
        'gender': gender,
        'password': password,
        'role': 'customer',
      }..removeWhere((_, v) => v == null),
    );
  }

  /// POST /auth/otp/verify
  Future<Map<String, Object?>> verifyOtp({
    required String challengeId,
    required String code,
  }) async {
    return _client.post(
      '/auth/otp/verify',
      body: {'challengeId': challengeId, 'code': code.trim()},
    );
  }

  /// POST /auth/otp/resend
  Future<Map<String, Object?>> resendOtp({required String challengeId}) async {
    return _client.post('/auth/otp/resend', body: {'challengeId': challengeId});
  }

  /// POST /auth/sessions  (login)
  Future<Map<String, Object?>> login({
    required String identity,
    required String password,
  }) async {
    return _client.post(
      '/auth/sessions',
      body: {
        'identity': _normalizeIdentity(identity),
        'password': password,
        'clientType': 'CUSTOMER_APP',
      },
    );
  }

  /// POST /auth/sessions/refresh
  Future<Map<String, Object?>> refreshToken({
    required String refreshToken,
  }) async {
    return _client.post(
      '/auth/sessions/refresh',
      body: {'refreshToken': refreshToken},
    );
  }

  /// POST /auth/password-reset/requests
  Future<Map<String, Object?>> requestPasswordReset({
    required String identity,
  }) async {
    return _client.post(
      '/auth/password-reset/requests',
      body: {'identity': _normalizeIdentity(identity)},
    );
  }

  /// POST /auth/password-reset/confirmations
  Future<Map<String, Object?>> confirmPasswordReset({
    required String challengeId,
    required String code,
    required String newPassword,
  }) async {
    return _client.post(
      '/auth/password-reset/confirmations',
      body: {
        'challengeId': challengeId,
        'code': code.trim(),
        'newPassword': newPassword,
      },
    );
  }

  /// DELETE /auth/sessions/current  (logout)
  Future<void> logout() async {
    try {
      await _client.delete('/auth/sessions/current');
    } catch (_) {
      // token sudah tidak valid — abaikan error
    }
  }

  /// Parse respons login/register menjadi CustomerProfile.
  CustomerProfile profileFromLoginResponse(Map<String, Object?> response) {
    final user = response['user'];
    final userMap = user is Map<String, Object?> ? user : <String, Object?>{};
    return CustomerProfile(
      id: userMap['id']?.toString() ?? '',
      name: userMap['name']?.toString() ?? 'Pelanggan',
      phone: userMap['phone']?.toString() ?? '',
      email: userMap['email']?.toString() ?? '',
      isDemo: false,
    );
  }
}
