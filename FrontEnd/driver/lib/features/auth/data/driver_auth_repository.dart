import '../../../core/network/api_client.dart';

class DriverAuthRepository {
  const DriverAuthRepository(this._client);

  final ApiClient _client;

  Future<Map<String, Object?>> register({
    required String name,
    required String password,
    String? phone,
    String? email,
    String? gender,
  }) async {
    final body = <String, Object?>{
      'name': name.trim(),
      'password': password,
      'role': 'driver',
      if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
      if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
      if (gender != null && gender.trim().isNotEmpty) 'gender': gender.trim(),
    };
    return _client.post('/auth/registrations', body: body);
  }

  Future<Map<String, Object?>> verifyOtp({
    required String challengeId,
    required String code,
  }) {
    return _client.post(
      '/auth/otp/verify',
      body: {'challengeId': challengeId, 'code': code.trim()},
    );
  }

  Future<Map<String, Object?>> resendOtp({required String challengeId}) {
    return _client.post(
      '/auth/otp/resend',
      body: {'challengeId': challengeId},
    );
  }

  Future<Map<String, Object?>> login({
    required String identity,
    required String password,
  }) {
    return _client.post(
      '/auth/sessions',
      body: {
        'identity': identity.trim(),
        'password': password,
        'clientType': 'DRIVER_APP',
      },
    );
  }

  Future<Map<String, Object?>> refreshToken({required String refreshToken}) {
    return _client.post(
      '/auth/sessions/refresh',
      body: {'refreshToken': refreshToken},
    );
  }

  Future<Map<String, Object?>> requestPasswordReset({
    required String identity,
  }) {
    return _client.post(
      '/auth/password-reset/requests',
      body: {'identity': identity.trim()},
    );
  }

  Future<Map<String, Object?>> confirmPasswordReset({
    required String challengeId,
    required String code,
    required String newPassword,
  }) {
    return _client.post(
      '/auth/password-reset/confirmations',
      body: {
        'challengeId': challengeId,
        'code': code.trim(),
        'newPassword': newPassword,
      },
    );
  }

  Future<void> logout() async {
    try {
      await _client.delete('/auth/sessions/current');
    } catch (_) {
      // Token may already be expired or revoked.
    }
  }
}
