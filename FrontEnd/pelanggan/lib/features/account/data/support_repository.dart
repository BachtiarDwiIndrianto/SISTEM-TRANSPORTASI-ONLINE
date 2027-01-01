import '../../../core/network/api_client.dart';

class SupportRepository {
  const SupportRepository(this._client);

  final ApiClient _client;

  Future<List<Map<String, Object?>>> listComplaints({String? orderId}) async {
    final query = <String, String>{'limit': '50'};
    if (orderId != null && orderId.isNotEmpty) query['orderId'] = orderId;
    final response = await _client.get(
      '/support/complaints?${Uri(queryParameters: query).query}',
    );
    final rows = response['data'];
    if (rows is! List) return const [];
    return rows
        .whereType<Map>()
        .map((row) => Map<String, Object?>.from(row))
        .toList();
  }

  Future<Map<String, Object?>> submitComplaint({
    required String category,
    required String description,
    String? orderId,
  }) => _client.post(
    '/support/complaints',
    body: {
      'category': category,
      'description': description,
      if (orderId != null && orderId.isNotEmpty) 'orderId': orderId,
    },
  );
}
