import '../../../core/network/api_client.dart';
import '../models/customer_promo.dart';

class PromoRepository {
  const PromoRepository(this._client);

  final ApiClient _client;

  Future<List<CustomerPromo>> listPromos({String? serviceCode}) async {
    final query = serviceCode == null
        ? ''
        : '?serviceCode=${Uri.encodeQueryComponent(serviceCode)}';
    final response = await _client.get('/promos$query');
    final rows = response['data'];
    if (rows is! List) return const [];
    return rows
        .whereType<Map<String, Object?>>()
        .map(CustomerPromo.fromJson)
        .toList(growable: false);
  }

  Future<Map<String, Object?>> validatePromo({
    required String code,
    required String estimateRef,
  }) => _client.post(
    '/promos/validate',
    body: {'promoCode': code.trim().toUpperCase(), 'estimateRef': estimateRef},
  );
}
