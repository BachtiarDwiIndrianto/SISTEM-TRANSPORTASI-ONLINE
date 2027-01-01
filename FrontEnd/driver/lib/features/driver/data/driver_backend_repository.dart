import 'dart:convert';

import '../../../core/network/api_client.dart';

class DriverBackendRepository {
  const DriverBackendRepository(this._client);

  final ApiClient _client;

  Future<Map<String, Object?>> checkHealth() => _client.get('/health');

  Future<Map<String, Object?>> getProfile() => _client.get('/drivers/me');

  Future<Map<String, Object?>> updateProfile({required String name}) =>
      _client.patch('/drivers/me', body: {'name': name.trim()});

  Future<Map<String, Object?>> getVerification() =>
      _client.get('/drivers/me/verification');

  Future<Map<String, Object?>> getAward() => _client.get('/awards/me');

  Future<Map<String, Object?>> submitDocument({
    required String documentType,
    required List<int> fileBytes,
    required String mimeType,
  }) {
    return _client.post(
      '/drivers/me/documents',
      body: {
        'documentType': documentType,
        'mimeType': mimeType,
        'fileSizeBytes': fileBytes.length,
        'fileBase64': base64Encode(fileBytes),
      },
    );
  }

  Future<Map<String, Object?>> submitFixtureDocument({
    required String documentType,
  }) => _client.post(
    '/drivers/me/documents',
    body: {'documentType': documentType, 'fixture': true},
  );

  Future<Map<String, Object?>> uploadDeliveryProof({
    required String orderId,
    required List<int> fileBytes,
    required String mimeType,
  }) => _client.post(
    '/orders/$orderId/shipment-proof',
    body: {'fileBase64': base64Encode(fileBytes), 'mimeType': mimeType},
  );

  Future<List<Map<String, Object?>>> listVehicles() async {
    final response = await _client.get('/drivers/me/vehicles');
    final raw = response['data'];
    if (raw is! List) return const [];
    return raw.whereType<Map<String, Object?>>().toList(growable: false);
  }

  Future<Map<String, Object?>> createVehicle({
    required String serviceCode,
    required String vehicleType,
    required String brandModel,
    required String plateNumber,
    required String stnkNumber,
  }) {
    return _client.post(
      '/drivers/me/vehicles',
      body: {
        'serviceCode': serviceCode,
        'vehicleType': vehicleType,
        'brandModel': brandModel.trim(),
        'plateNumber': plateNumber.trim().toUpperCase(),
        'stnkNumber': stnkNumber.trim().toUpperCase(),
      },
    );
  }

  Future<Map<String, Object?>> updateAvailability({
    required String availabilityStatus,
    String? vehicleId,
  }) {
    return _client.patch(
      '/drivers/me/availability',
      body: {
        'availabilityStatus': availabilityStatus,
        if (vehicleId != null && vehicleId.isNotEmpty) 'vehicleId': vehicleId,
      },
    );
  }

  Future<Map<String, Object?>> updateLocation({
    required double lat,
    required double lng,
    double? accuracy,
    double? heading,
    String? orderId,
  }) {
    final nowIso = DateTime.now().toUtc().toIso8601String();
    return _client.put(
      '/drivers/me/location',
      body: {
        'lat': lat,
        'lng': lng,
        'accuracy': ?accuracy,
        'heading': ?heading,
        'recordedAt': nowIso,
        if (orderId != null && orderId.isNotEmpty) 'orderId': orderId,
      },
    );
  }

  Future<Map<String, Object?>> submitComplaint({
    required String category,
    required String description,
    String? orderId,
  }) => _client.post(
    '/support/complaints',
    body: {
      'category': category,
      'description': description.trim(),
      if (orderId != null && orderId.isNotEmpty) 'orderId': orderId,
    },
  );

  Future<Map<String, Object?>> createSosEvent({String? orderId}) =>
      _client.post(
        '/sos/events',
        body: {if (orderId != null && orderId.isNotEmpty) 'orderId': orderId},
      );

  Future<List<Map<String, Object?>>> listComplaints() async {
    final response = await _client.get('/support/complaints?limit=50');
    final rows = response['data'];
    if (rows is! List) return const [];
    return rows
        .whereType<Map>()
        .map((row) => Map<String, Object?>.from(row))
        .toList(growable: false);
  }
}
