import 'package:flutter/foundation.dart';

import '../data/demo_food_repository.dart';
import '../models/food_models.dart';

/// App-level local state for the Phase 3E Makanan demo flow.
///
/// Merchant, menu, price, cart, and order data stay in memory. No merchant API,
/// backend, map, or payment service is contacted.
class FoodController extends ChangeNotifier {
  FoodController({DemoFoodRepository? repository})
    : _repository = repository ?? LocalDemoFoodRepository();

  final DemoFoodRepository _repository;
  final Map<String, FoodCartItem> _cart = <String, FoodCartItem>{};
  final Map<String, FoodOrder> _orders = <String, FoodOrder>{};

  List<FoodMerchant> _merchants = const [];
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _loadError;
  String? _actionError;
  bool _isSubmitting = false;
  String _searchQuery = '';
  String? _selectedCategory;
  String? _cartMerchantId;
  FoodCheckoutDraft _checkoutDraft = const FoodCheckoutDraft();
  int _resetGeneration = 0;

  List<FoodMerchant> get merchants =>
      List<FoodMerchant>.unmodifiable(_merchants);
  List<String> get categories => _repository.categories;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get loadError => _loadError;
  String? get actionError => _actionError;
  bool get isSubmitting => _isSubmitting;
  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;
  String? get cartMerchantId => _cartMerchantId;
  FoodCheckoutDraft get checkoutDraft => _checkoutDraft;
  bool get hasOrders => _orders.isNotEmpty;

  FoodCart get cart {
    final lines = _cart.values.toList(growable: false);
    return FoodCart(
      merchantId: _cartMerchantId,
      items: List<FoodCartItem>.unmodifiable(lines),
    );
  }

  List<FoodOrder> get orders => List<FoodOrder>.unmodifiable(_orders.values);

  FoodOrder? get latestOrder {
    FoodOrder? result;
    for (final order in _orders.values) {
      result = order;
    }
    return result;
  }

  List<FoodMerchant> get filteredMerchants {
    return _merchants
        .where((merchant) {
          final categoryMatches =
              _selectedCategory == null ||
              merchant.category == _selectedCategory;
          return categoryMatches && merchant.matches(_searchQuery);
        })
        .toList(growable: false);
  }

  FoodMerchant? findMerchant(String merchantId) {
    for (final merchant in _repository.merchants) {
      if (merchant.id == merchantId) return merchant;
    }
    // The loaded list may hold a future backend snapshot; check it too.
    for (final merchant in _merchants) {
      if (merchant.id == merchantId) return merchant;
    }
    return null;
  }

  List<FoodMenuItem> menuFor(String merchantId) {
    return _repository.menuFor(merchantId);
  }

  Future<void> loadMerchants({bool simulateError = false}) async {
    if (_isLoading) return;
    final generation = _resetGeneration;
    _isLoading = true;
    _loadError = null;
    notifyListeners();

    try {
      final merchants = await _repository.fetchMerchants(
        simulateError: simulateError,
      );
      if (generation == _resetGeneration) {
        _merchants = merchants;
        _hasLoaded = true;
      }
    } catch (error) {
      if (generation == _resetGeneration) {
        _loadError = error.toString().replaceFirst('Exception: ', '');
      }
    } finally {
      if (generation == _resetGeneration) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  void setSearchQuery(String value) {
    if (_searchQuery == value) return;
    _searchQuery = value;
    notifyListeners();
  }

  void setCategory(String? category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  /// Adds one item. A cart can only hold one merchant at a time in this demo,
  /// so mixing merchants is rejected instead of silently replacing the cart.
  FoodCartAddResult addToCart(FoodMenuItem item) {
    if (_cartMerchantId != null && _cartMerchantId != item.merchantId) {
      _actionError =
          'Keranjang demo hanya boleh berisi item dari satu merchant. '
          'Kosongkan keranjang terlebih dahulu.';
      notifyListeners();
      return FoodCartAddResult.otherMerchant;
    }

    _cartMerchantId = item.merchantId;
    _actionError = null;
    final current = _cart[item.id];
    if (current == null) {
      _cart[item.id] = FoodCartItem(item: item, quantity: 1);
    } else if (current.quantity < 99) {
      _cart[item.id] = current.copyWith(quantity: current.quantity + 1);
    }
    notifyListeners();
    return FoodCartAddResult.added;
  }

  bool increment(String itemId) {
    final current = _cart[itemId];
    if (current == null || current.quantity >= 99) return false;
    _cart[itemId] = current.copyWith(quantity: current.quantity + 1);
    notifyListeners();
    return true;
  }

  /// Decrementing the last unit removes the line, matching the visible
  /// QuantityControl behaviour.
  bool decrement(String itemId) {
    final current = _cart[itemId];
    if (current == null) return false;
    if (current.quantity <= 1) {
      return removeItem(itemId);
    }
    _cart[itemId] = current.copyWith(quantity: current.quantity - 1);
    notifyListeners();
    return true;
  }

  bool setQuantity(String itemId, int quantity) {
    final current = _cart[itemId];
    if (current == null || FoodValidation.quantity(quantity) != null) {
      return false;
    }
    _cart[itemId] = current.copyWith(quantity: quantity);
    notifyListeners();
    return true;
  }

  bool removeItem(String itemId) {
    if (_cart.remove(itemId) == null) return false;
    if (_cart.isEmpty) _cartMerchantId = null;
    notifyListeners();
    return true;
  }

  void clearCart() {
    if (_cart.isEmpty && _cartMerchantId == null) return;
    _cart.clear();
    _cartMerchantId = null;
    _actionError = null;
    notifyListeners();
  }

  void setCheckoutAddress(String value) {
    _checkoutDraft = _checkoutDraft.copyWith(address: value);
    notifyListeners();
  }

  void setCheckoutNote(String value) {
    _checkoutDraft = _checkoutDraft.copyWith(note: value);
    notifyListeners();
  }

  /// Creates one local demo order. Re-entrant calls are ignored so a double tap
  /// cannot create duplicate food orders.
  Future<FoodOrder?> createOrder({int discount = 0, String? promoCode}) async {
    if (_isSubmitting) return null;

    final cart = this.cart;
    if (cart.isEmpty) {
      _actionError = 'Keranjang demo masih kosong.';
      notifyListeners();
      return null;
    }
    if (discount < 0 ||
        discount > cart.subtotal ||
        (discount > 0 && (promoCode == null || promoCode.isEmpty))) {
      _actionError = 'Diskon demo tidak valid untuk keranjang ini.';
      notifyListeners();
      return null;
    }

    final addressError = FoodValidation.address(_checkoutDraft.address);
    if (addressError != null) {
      _actionError = addressError;
      notifyListeners();
      return null;
    }

    _isSubmitting = true;
    _actionError = null;
    final generation = _resetGeneration;
    notifyListeners();

    try {
      if (_repository.delay > Duration.zero) {
        await Future<void>.delayed(_repository.delay);
      }
      if (generation != _resetGeneration) return null;

      final merchant = findMerchant(cart.merchantId ?? '');
      final lines = cart.items
          .map(
            (line) => FoodOrderLine(
              name: line.item.name,
              quantity: line.quantity,
              unitPrice: line.item.price,
            ),
          )
          .toList(growable: false);

      final order = FoodOrder(
        id: _repository.nextOrderId(),
        merchantId: cart.merchantId ?? 'unknown',
        merchantName: merchant?.name ?? 'Merchant demo',
        lines: List<FoodOrderLine>.unmodifiable(lines),
        address: _checkoutDraft.address.trim(),
        note: _checkoutDraft.note.trim(),
        subtotal: cart.subtotal,
        status: FoodOrderStatus.received,
        createdAt: DateTime.now(),
        promoCode: promoCode,
        discount: discount,
      );

      _orders[order.id] = order;
      _cart.clear();
      _cartMerchantId = null;
      _checkoutDraft = const FoodCheckoutDraft();
      return order;
    } finally {
      if (generation == _resetGeneration) {
        _isSubmitting = false;
        notifyListeners();
      }
    }
  }

  FoodOrder? getOrder(String orderId) => _orders[orderId];

  /// Advances exactly one step in the demo status sequence.
  bool advanceOrder(String orderId) {
    final order = _orders[orderId];
    if (order == null) return false;
    final next = order.status.next;
    if (next == null) return false;
    _orders[orderId] = order.copyWith(status: next);
    notifyListeners();
    return true;
  }

  void clearActionError() {
    if (_actionError == null) return;
    _actionError = null;
    notifyListeners();
  }

  void resetDemoFood() {
    _resetGeneration++;
    _merchants = const [];
    _isLoading = false;
    _hasLoaded = false;
    _loadError = null;
    _actionError = null;
    _isSubmitting = false;
    _searchQuery = '';
    _selectedCategory = null;
    _cart.clear();
    _cartMerchantId = null;
    _checkoutDraft = const FoodCheckoutDraft();
    _orders.clear();
    notifyListeners();
  }
}
