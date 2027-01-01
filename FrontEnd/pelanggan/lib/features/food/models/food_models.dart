import 'package:flutter/material.dart';

/// Local demo lifecycle for a Makanan order. The real merchant/order state
/// machine is still CR001-TBD-10/11, so every label is marked Demo.
enum FoodOrderStatus {
  received,
  preparing,
  onTheWay,
  completed;

  String get label => switch (this) {
    FoodOrderStatus.received => 'Pesanan diterima (Demo)',
    FoodOrderStatus.preparing => 'Sedang disiapkan (Demo)',
    FoodOrderStatus.onTheWay => 'Menuju alamat (Demo)',
    FoodOrderStatus.completed => 'Pesanan selesai (Demo)',
  };

  bool get isTerminal => this == FoodOrderStatus.completed;

  FoodOrderStatus? get next => switch (this) {
    FoodOrderStatus.received => FoodOrderStatus.preparing,
    FoodOrderStatus.preparing => FoodOrderStatus.onTheWay,
    FoodOrderStatus.onTheWay => FoodOrderStatus.completed,
    FoodOrderStatus.completed => null,
  };
}

class FoodMerchant {
  const FoodMerchant({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.icon,
    this.isFromBackend = false,
  });

  final String id;
  final String name;
  final String category;
  final String description;
  final IconData icon;
  final bool isFromBackend;

  static const IconData defaultIcon = Icons.restaurant_outlined;

  bool matches(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return true;
    return name.toLowerCase().contains(normalized) ||
        category.toLowerCase().contains(normalized) ||
        description.toLowerCase().contains(normalized);
  }
}

class FoodMenuItem {
  const FoodMenuItem({
    required this.id,
    required this.merchantId,
    required this.name,
    required this.description,
    required this.price,
    required this.icon,
    this.isFromBackend = false,
  });

  final String id;
  final String merchantId;
  final String name;
  final String description;

  /// Demo nominal only. Food pricing rules are CR001-TBD-02.
  final int price;
  final IconData icon;
  final bool isFromBackend;

  String get formattedPrice => formatDemoRupiah(price);
}

class FoodCartItem {
  const FoodCartItem({required this.item, required this.quantity});

  final FoodMenuItem item;
  final int quantity;

  int get lineTotal => item.price * quantity;

  FoodCartItem copyWith({int? quantity}) {
    return FoodCartItem(item: item, quantity: quantity ?? this.quantity);
  }
}

class FoodCart {
  const FoodCart({this.merchantId, this.items = const []});

  final String? merchantId;
  final List<FoodCartItem> items;

  bool get isEmpty => items.isEmpty;
  int get itemCount => items.fold(0, (sum, line) => sum + line.quantity);
  int get subtotal => items.fold(0, (sum, line) => sum + line.lineTotal);

  int quantityFor(String itemId) {
    for (final line in items) {
      if (line.item.id == itemId) return line.quantity;
    }
    return 0;
  }
}

class FoodOrderLine {
  const FoodOrderLine({
    required this.name,
    required this.quantity,
    required this.unitPrice,
  });

  final String name;
  final int quantity;
  final int unitPrice;

  int get lineTotal => quantity * unitPrice;
}

class FoodCheckoutDraft {
  const FoodCheckoutDraft({
    this.address = '',
    this.note = '',
    this.latitude,
    this.longitude,
  });

  final String address;
  final String note;
  final double? latitude;
  final double? longitude;

  bool get isValid => FoodValidation.address(address) == null;

  FoodCheckoutDraft copyWith({
    String? address,
    String? note,
    double? latitude,
    double? longitude,
    bool clearLocation = false,
  }) {
    return FoodCheckoutDraft(
      address: address ?? this.address,
      note: note ?? this.note,
      latitude: clearLocation ? null : latitude ?? this.latitude,
      longitude: clearLocation ? null : longitude ?? this.longitude,
    );
  }
}

/// Snapshot of a local demo order. The cart is copied at creation so the
/// status screen never depends on later cart edits.
class FoodOrder {
  const FoodOrder({
    required this.id,
    required this.merchantId,
    required this.merchantName,
    required this.lines,
    required this.address,
    required this.subtotal,
    required this.status,
    required this.createdAt,
    this.note = '',
    this.promoCode,
    this.discount = 0,
    this.deliveryFee,
    this.totalAmount,
    this.isBackend = false,
    this.backendStatus = '',
    this.publicId,
    this.paymentStatus,
    this.paymentUrl,
  });

  final String id;
  final String merchantId;
  final String merchantName;
  final List<FoodOrderLine> lines;
  final String address;
  final String note;
  final int subtotal;
  final FoodOrderStatus status;
  final DateTime createdAt;
  final String? promoCode;
  final int discount;
  final int? deliveryFee;
  final int? totalAmount;
  final bool isBackend;
  final String backendStatus;
  final String? publicId;
  final String? paymentStatus;
  final String? paymentUrl;

  int get itemCount => lines.fold(0, (sum, line) => sum + line.quantity);
  String get formattedSubtotal => formatDemoRupiah(subtotal);
  int get total => totalAmount ?? subtotal - discount;

  FoodOrder copyWith({
    FoodOrderStatus? status,
    String? promoCode,
    int? discount,
  }) {
    return FoodOrder(
      id: id,
      merchantId: merchantId,
      merchantName: merchantName,
      lines: lines,
      address: address,
      note: note,
      subtotal: subtotal,
      status: status ?? this.status,
      createdAt: createdAt,
      promoCode: promoCode ?? this.promoCode,
      discount: discount ?? this.discount,
      deliveryFee: deliveryFee,
      totalAmount: totalAmount,
      isBackend: isBackend,
      backendStatus: backendStatus,
      publicId: publicId,
      paymentStatus: paymentStatus,
      paymentUrl: paymentUrl,
    );
  }
}

class FoodValidation {
  const FoodValidation._();

  static String? address(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'Alamat penerima wajib diisi.';
    if (trimmed.length < 5) return 'Alamat penerima minimal 5 karakter.';
    return null;
  }

  static String? quantity(int value) {
    if (value < 1) return 'Jumlah minimal 1 item.';
    if (value > 99) return 'Jumlah maksimal 99 item pada demo ini.';
    return null;
  }
}

String formatDemoRupiah(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    if (i > 0 && remaining % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return 'Rp${value < 0 ? '-' : ''}$buffer';
}

/// Result of adding an item while another merchant already owns the cart.
enum FoodCartAddResult { added, otherMerchant }
