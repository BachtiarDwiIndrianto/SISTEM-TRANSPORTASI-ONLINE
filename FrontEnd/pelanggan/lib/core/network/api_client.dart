import 'dart:convert';
import 'dart:io';

import '../config/app_config.dart';

class ApiException implements Exception {
  const ApiException({
    required this.statusCode,
    required this.code,
    required this.message,
    this.details = const [],
  });

  final int statusCode;
  final String code;
  final String message;
  final List<Object?> details;

  bool get isGated => statusCode == 501 || code.contains('GATED');

  @override
  String toString() => message;
}

/// Minimal JSON client for the versioned OJEK ONLINE API.
/// Tokens are held in memory and are never persisted by this client.
class ApiClient {
  ApiClient({HttpClient? httpClient}) : _httpClient = httpClient ?? HttpClient();

  final HttpClient _httpClient;
  String? _accessToken;

  void setAccessToken(String? value) => _accessToken = value;

  Future<Map<String, Object?>> get(String path) => _send('GET', path);

  Future<Map<String, Object?>> post(
    String path, {
    Map<String, Object?> body = const {},
    String? idempotencyKey,
  }) => _send('POST', path, body: body, idempotencyKey: idempotencyKey);

  Future<Map<String, Object?>> patch(
    String path, {
    required Map<String, Object?> body,
  }) =>
      _send('PATCH', path, body: body);

  Future<void> close() async => _httpClient.close(force: true);

  Future<Map<String, Object?>> _send(
    String method,
    String path, {
    Map<String, Object?>? body,
    String? idempotencyKey,
  }) async {
    final configuredBase = Uri.parse(AppConfig.apiBaseUrl);
    final base = configuredBase.replace(
      path: configuredBase.path.endsWith('/')
          ? configuredBase.path
          : '${configuredBase.path}/',
    );
    final uri = base.resolve(path.startsWith('/') ? path.substring(1) : path);
    final request = await _httpClient.openUrl(method, uri).timeout(
      const Duration(seconds: 12),
    );
    request.headers.accept.add(ContentType.json.mimeType);
    request.headers.contentType = ContentType.json;
    request.headers.set('X-Client-Type', AppConfig.clientType);
    final token = _accessToken;
    if (token != null && token.isNotEmpty) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    }
    if (idempotencyKey != null && idempotencyKey.isNotEmpty) {
      request.headers.set('Idempotency-Key', idempotencyKey);
    }
    if (body != null) request.write(jsonEncode(body));

    final response = await request.close().timeout(
      const Duration(seconds: 12),
    );
    final responseText = await utf8.decoder
        .bind(response)
        .join()
        .timeout(const Duration(seconds: 12));
    Object? decoded;
    if (responseText.isNotEmpty) {
      try {
        decoded = jsonDecode(responseText);
      } on FormatException {
        throw const ApiException(
          statusCode: 502,
          code: 'INVALID_API_RESPONSE',
          message: 'Respons server tidak dapat dibaca.',
        );
      }
    }

    final envelope = decoded is Map<String, Object?> ? decoded : const {};
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final error = envelope['error'];
      final errorMap = error is Map<String, Object?> ? error : const {};
      final details = errorMap['details'];
      throw ApiException(
        statusCode: response.statusCode,
        code: errorMap['code']?.toString() ?? 'API_REQUEST_FAILED',
        message: errorMap['message']?.toString() ??
            'Permintaan belum dapat diproses oleh server.',
        details: details is List<Object?> ? details : const [],
      );
    }

    final data = envelope['data'];
    return data is Map<String, Object?> ? data : envelope;
  }
}
