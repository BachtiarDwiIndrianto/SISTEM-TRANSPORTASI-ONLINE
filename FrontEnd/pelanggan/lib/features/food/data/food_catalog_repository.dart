import '../../../core/network/api_client.dart';
import '../models/food_models.dart';

class FoodCatalogRepository {
  const FoodCatalogRepository(this._client);

  final ApiClient _client;

  Future<List<FoodMerchant>> listMerchants() async {
    final response = await _client.get('/catalog/food/merchants?limit=100');
    final raw = response['data'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((row) {
          final item = Map<String, Object?>.from(row);
          return FoodMerchant(
            id: item['id']?.toString() ?? '',
            name: item['name']?.toString() ?? 'Merchant',
            category: item['category']?.toString() ?? 'Restoran',
            description: item['description']?.toString() ?? '',
            icon: FoodMerchant.defaultIcon,
            isFromBackend: true,
          );
        })
        .where((merchant) => merchant.id.isNotEmpty)
        .toList(growable: false);
  }

  Future<List<FoodMenuItem>> listMenu(String merchantId) async {
    final response = await _client.get(
      '/catalog/food/merchants/$merchantId/menu?limit=100',
    );
    final raw = response['data'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((row) {
          final item = Map<String, Object?>.from(row);
          final value = item['price'];
          final price = value is num
              ? value.round()
              : int.tryParse(value?.toString() ?? '') ?? 0;
          return FoodMenuItem(
            id: item['id']?.toString() ?? '',
            merchantId: item['merchantId']?.toString() ?? merchantId,
            name: item['name']?.toString() ?? 'Menu',
            description: item['description']?.toString() ?? '',
            price: price,
            icon: FoodMerchant.defaultIcon,
            isFromBackend: true,
          );
        })
        .where((item) => item.id.isNotEmpty && item.price > 0)
        .toList(growable: false);
  }
}
