import 'package:flutter/material.dart';

import '../models/food_models.dart';

/// Contract for the local Makanan demo catalog. No merchant API, backend, or
/// payment provider is contacted.
abstract class DemoFoodRepository {
  List<FoodMerchant> get merchants;

  List<String> get categories;

  Duration get delay;

  List<FoodMenuItem> menuFor(String merchantId);

  Future<List<FoodMerchant>> fetchMerchants({bool simulateError = false});

  String nextOrderId();
}

/// Mock merchant/menu catalog for Phase 3E. Names, prices, and availability are
/// demo data because merchant operations and food pricing are CR001-TBD-01/02.
class LocalDemoFoodRepository implements DemoFoodRepository {
  LocalDemoFoodRepository({
    this.simulatedDelay = const Duration(milliseconds: 180),
  });

  final Duration simulatedDelay;

  int _orderCounter = 0;

  @override
  Duration get delay => simulatedDelay;

  @override
  List<String> get categories => const ['Nusantara', 'Kopi', 'Cepat Saji'];

  @override
  List<FoodMerchant> get merchants => const [
    FoodMerchant(
      id: 'merchant-001',
      name: 'Warung Nusantara (Demo)',
      category: 'Nusantara',
      description: 'Masakan rumahan demo untuk uji alur pesan antar.',
      icon: Icons.rice_bowl_outlined,
    ),
    FoodMerchant(
      id: 'merchant-002',
      name: 'Kopi Senja (Demo)',
      category: 'Kopi',
      description: 'Kedai kopi demo dengan menu minuman dan camilan.',
      icon: Icons.local_cafe_outlined,
    ),
    FoodMerchant(
      id: 'merchant-003',
      name: 'Ayam Cepat (Demo)',
      category: 'Cepat Saji',
      description: 'Paket cepat saji demo tanpa klaim merchant nyata.',
      icon: Icons.lunch_dining_outlined,
    ),
    FoodMerchant(
      id: 'merchant-004',
      name: 'Sego Bakar (Demo)',
      category: 'Nusantara',
      description: 'Menu bakar demo dengan harga simulasi.',
      icon: Icons.outdoor_grill_outlined,
    ),
    FoodMerchant(
      id: 'merchant-005',
      name: 'Mie Malam (Demo)',
      category: 'Nusantara',
      description: 'Mie dan pangsit demo untuk alur keranjang.',
      icon: Icons.ramen_dining_outlined,
    ),
  ];

  @override
  List<FoodMenuItem> menuFor(String merchantId) {
    return switch (merchantId) {
      'merchant-001' => const [
        FoodMenuItem(
          id: 'item-101',
          merchantId: 'merchant-001',
          name: 'Nasi Goreng Kampung (Demo)',
          description: 'Nasi goreng dengan telur dan sayur.',
          price: 28000,
          icon: Icons.rice_bowl_outlined,
        ),
        FoodMenuItem(
          id: 'item-102',
          merchantId: 'merchant-001',
          name: 'Ayam Penyet (Demo)',
          description: 'Ayam penyet dengan sambal dan lalapan.',
          price: 32000,
          icon: Icons.set_meal_outlined,
        ),
        FoodMenuItem(
          id: 'item-103',
          merchantId: 'merchant-001',
          name: 'Es Teh Manis (Demo)',
          description: 'Minuman teh manis dingin.',
          price: 8000,
          icon: Icons.local_drink_outlined,
        ),
      ],
      'merchant-002' => const [
        FoodMenuItem(
          id: 'item-201',
          merchantId: 'merchant-002',
          name: 'Kopi Susu Senja (Demo)',
          description: 'Kopi susu dingin khas demo.',
          price: 22000,
          icon: Icons.local_cafe_outlined,
        ),
        FoodMenuItem(
          id: 'item-202',
          merchantId: 'merchant-002',
          name: 'Americano (Demo)',
          description: 'Kopi hitam tanpa gula.',
          price: 20000,
          icon: Icons.coffee_outlined,
        ),
        FoodMenuItem(
          id: 'item-203',
          merchantId: 'merchant-002',
          name: 'Croissant (Demo)',
          description: 'Roti lapis mentega.',
          price: 25000,
          icon: Icons.bakery_dining_outlined,
        ),
      ],
      'merchant-003' => const [
        FoodMenuItem(
          id: 'item-301',
          merchantId: 'merchant-003',
          name: 'Paket Ayam Crispy (Demo)',
          description: 'Ayam crispy dengan nasi dan saus.',
          price: 35000,
          icon: Icons.fastfood_outlined,
        ),
        FoodMenuItem(
          id: 'item-302',
          merchantId: 'merchant-003',
          name: 'Burger Demo',
          description: 'Burger dengan patty dan sayur.',
          price: 30000,
          icon: Icons.lunch_dining_outlined,
        ),
        FoodMenuItem(
          id: 'item-303',
          merchantId: 'merchant-003',
          name: 'Kentang Goreng (Demo)',
          description: 'Kentang goreng porsi kecil.',
          price: 18000,
          icon: Icons.tapas_outlined,
        ),
      ],
      'merchant-004' => const [
        FoodMenuItem(
          id: 'item-401',
          merchantId: 'merchant-004',
          name: 'Sego Bakar Ayam (Demo)',
          description: 'Nasi bakar dengan ayam bumbu.',
          price: 30000,
          icon: Icons.outdoor_grill_outlined,
        ),
        FoodMenuItem(
          id: 'item-402',
          merchantId: 'merchant-004',
          name: 'Sate Demo',
          description: 'Tusuk sate dengan bumbu kacang.',
          price: 27000,
          icon: Icons.kebab_dining_outlined,
        ),
        FoodMenuItem(
          id: 'item-403',
          merchantId: 'merchant-004',
          name: 'Teh Jeruk (Demo)',
          description: 'Teh dengan perasan jeruk.',
          price: 10000,
          icon: Icons.emoji_food_beverage_outlined,
        ),
      ],
      'merchant-005' => const [
        FoodMenuItem(
          id: 'item-501',
          merchantId: 'merchant-005',
          name: 'Mie Goreng Jawa (Demo)',
          description: 'Mie goreng dengan sayur dan telur.',
          price: 26000,
          icon: Icons.ramen_dining_outlined,
        ),
        FoodMenuItem(
          id: 'item-502',
          merchantId: 'merchant-005',
          name: 'Mie Kuah Demo',
          description: 'Mie kuah hangat dengan ayam.',
          price: 25000,
          icon: Icons.soup_kitchen_outlined,
        ),
        FoodMenuItem(
          id: 'item-503',
          merchantId: 'merchant-005',
          name: 'Pangsit (Demo)',
          description: 'Pangsit goreng isi ayam.',
          price: 12000,
          icon: Icons.lunch_dining_outlined,
        ),
      ],
      _ => const [],
    };
  }

  @override
  Future<List<FoodMerchant>> fetchMerchants({
    bool simulateError = false,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (simulateError) {
      throw Exception(
        'Simulasi gagal memuat merchant demo. Silakan coba lagi.',
      );
    }
    return merchants;
  }

  @override
  String nextOrderId() {
    _orderCounter += 1;
    final stamp = DateTime.now().millisecondsSinceEpoch;
    return 'FD-DEMO-$stamp-$_orderCounter';
  }
}
