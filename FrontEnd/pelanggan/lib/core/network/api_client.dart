import 'dart:convert';

import 'package:http/http.dart' as http;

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

/// Cross-platform JSON client (mobile, web, desktop).
/// Tokens are held in memory and are never persisted by this client.
class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  String? _accessToken;

  void setAccessToken(String? value) => _accessToken = value;

  Future<Map<String, Object?>> get(String path) => _send('GET', path);

  Future<Map<String, Object?>> getStatus(String path) =>
      _send('GET', path, allowHttpError: true);

  Future<List<int>> getBytes(String path) async {
    final response = await _client
        .get(
          _buildUri(path),
          headers: {..._headers(), 'Accept': 'image/jpeg,image/png'},
        )
        .timeout(const Duration(seconds: 12));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        statusCode: response.statusCode,
        code: 'FILE_REQUEST_FAILED',
        message: 'Berkas tidak dapat dimuat.',
      );
    }
    return response.bodyBytes;
  }

  Future<Map<String, Object?>> post(
    String path, {
    Map<String, Object?> body = const {},
    String? idempotencyKey,
  }) => _send('POST', path, body: body, idempotencyKey: idempotencyKey);

  Future<Map<String, Object?>> patch(
    String path, {
    required Map<String, Object?> body,
  }) => _send('PATCH', path, body: body);

  Future<Map<String, Object?>> put(
    String path, {
    required Map<String, Object?> body,
  }) => _send('PUT', path, body: body);

  Future<Map<String, Object?>> delete(
    String path, {
    Map<String, Object?> body = const {},
  }) => _send('DELETE', path, body: body);

  Future<void> close() async => _client.close();

  // -------------------------------------------------------------------------

  Uri _buildUri(String path) {
    final base = Uri.parse(AppConfig.apiBaseUrl);
    final basePath = base.path.endsWith('/') ? base.path : '${base.path}/';
    final segment = path.startsWith('/') ? path.substring(1) : path;

    final queryIndex = segment.indexOf('?');
    final fragmentIndex = segment.indexOf('#');
    final hasQuery = queryIndex >= 0;
    final pathEnd = hasQuery
        ? queryIndex
        : (fragmentIndex >= 0 ? fragmentIndex : segment.length);
    final pathPart = segment.substring(0, pathEnd);
    final rawQuery = hasQuery
        ? segment.substring(
            queryIndex + 1,
            fragmentIndex > queryIndex ? fragmentIndex : segment.length,
          )
        : '';

    final queryParameters = rawQuery.isEmpty
        ? <String, String>{}
        : Uri.splitQueryString(rawQuery);

    return base.replace(
      path: '$basePath$pathPart',
      queryParameters: queryParameters.isEmpty ? null : queryParameters,
      fragment: fragmentIndex >= 0
          ? segment.substring(fragmentIndex + 1)
          : null,
    );
  }

  Map<String, String> _headers({String? idempotencyKey}) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'X-Client-Type': AppConfig.clientType,
      if (_accessToken != null && _accessToken!.isNotEmpty)
        'Authorization': 'Bearer $_accessToken',
      if (idempotencyKey != null && idempotencyKey.isNotEmpty)
        'Idempotency-Key': idempotencyKey,
    };
  }

  Future<Map<String, Object?>> _send(
    String method,
    String path, {
    Map<String, Object?>? body,
    String? idempotencyKey,
    bool allowHttpError = false,
  }) async {
    final uri = _buildUri(path);
    final headers = _headers(idempotencyKey: idempotencyKey);
    final encodedBody = body != null ? jsonEncode(body) : null;

    late http.Response response;
    try {
      switch (method) {
        case 'GET':
          response = await _client
              .get(uri, headers: headers)
              .timeout(const Duration(seconds: 12));
        case 'POST':
          response = await _client
              .post(uri, headers: headers, body: encodedBody)
              .timeout(const Duration(seconds: 12));
        case 'PATCH':
          response = await _client
              .patch(uri, headers: headers, body: encodedBody)
              .timeout(const Duration(seconds: 12));
        case 'DELETE':
          response = await _client
              .delete(uri, headers: headers, body: encodedBody)
              .timeout(const Duration(seconds: 12));
        default:
          throw ApiException(
            statusCode: 0,
            code: 'UNSUPPORTED_METHOD',
            message: 'HTTP method $method tidak didukung.',
          );
      }
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        statusCode: 0,
        code: 'NETWORK_ERROR',
        message: 'Backend tidak dapat dijangkau. Periksa koneksi server.',
      );
    }

    Object? decoded;
    if (response.body.isNotEmpty) {
      try {
        decoded = jsonDecode(response.body);
      } on FormatException {
        throw const ApiException(
          statusCode: 502,
          code: 'INVALID_API_RESPONSE',
          message: 'Respons server tidak dapat dibaca.',
        );
      }
    }

    final envelope = decoded is Map<String, Object?>
        ? decoded
        : const <String, Object?>{};

    if (!allowHttpError &&
        (response.statusCode < 200 || response.statusCode >= 300)) {
      final error = envelope['error'];
      final errorMap = error is Map<String, Object?>
          ? error
          : const <String, Object?>{};
      final details = errorMap['details'];
      throw ApiException(
        statusCode: response.statusCode,
        code: errorMap['code']?.toString() ?? 'API_REQUEST_FAILED',
        message:
            errorMap['message']?.toString() ??
            'Permintaan belum dapat diproses oleh server.',
        details: details is List<Object?> ? details : const [],
      );
    }

    final data = envelope['data'];
    return data is Map<String, Object?> ? data : envelope;
  }
}
