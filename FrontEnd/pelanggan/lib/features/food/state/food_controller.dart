import 'package:flutter/foundation.dart';

import 'dart:math';

import '../../../core/services/api_service.dart';
import '../data/demo_food_repository.dart';
import '../models/food_models.dart';

/// Holds the active merchant catalog and an in-memory preview cart.
class FoodController extends ChangeNotifier {
  FoodController({
    DemoFoodRepository? repository,
    bool Function()? hasBackendSession,
  }) : _repository = repository ?? LocalDemoFoodRepository(),
       _hasBackendSession = hasBackendSession ?? _noBackendSession;

  static bool _noBackendSession() => false;

  final DemoFoodRepository _repository;
  final bool Function() _hasBackendSession;
  final Map<String, FoodCartItem> _cart = <String, FoodCartItem>{};
  final Map<String, FoodOrder> _orders = <String, FoodOrder>{};
  final Map<String, List<FoodMenuItem>> _backendMenus = {};
  final Set<String> _loadingMenus = {};
  final Map<String, String> _menuErrors = {};

  List<FoodMerchant> _merchants = const [];
  bool _isLoading = false;
  bool _hasLoaded = false;
  bool? _loadedBackendCatalog;
  String? _loadError;
  String? _actionError;
  bool _isSubmitting = false;
  bool _isQuoting = false;
  Map<String, Object?>? _backendQuote;
  String? _quoteError;
  String? _submissionKey;
  String? _checkoutPromoCode;
  String _searchQuery = '';
  String? _selectedCategory;
  String? _cartMerchantId;
  FoodCheckoutDraft _checkoutDraft = const FoodCheckoutDraft();
  int _resetGeneration = 0;

  List<FoodMerchant> get merchants =>
      List<FoodMerchant>.unmodifiable(_merchants);
  List<String> get categories => isBackendCatalog
      ? (_merchants.map((merchant) => merchant.category).toSet().toList()
          ..sort())
      : _repository.categories;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded && _loadedBackendCatalog == isBackendCatalog;
  String? get loadError => _loadError;
  String? get actionError => _actionError;
  bool get isSubmitting => _isSubmitting;
  bool get isQuoting => _isQuoting;
  Map<String, Object?>? get backendQuote => _backendQuote;
  String? get quoteError => _quoteError;
  String? get checkoutPromoCode => _checkoutPromoCode;
  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;
  String? get cartMerchantId => _cartMerchantId;
  FoodCheckoutDraft get checkoutDraft => _checkoutDraft;
  bool get hasOrders => _orders.isNotEmpty;
  bool get isBackendCatalog => _hasBackendSession();
  bool isMenuLoading(String merchantId) => _loadingMenus.contains(merchantId);
  String? menuError(String merchantId) => _menuErrors[merchantId];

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
    for (final merchant in _merchants) {
      if (merchant.id == merchantId) return merchant;
    }
    if (!isBackendCatalog) {
      for (final merchant in _repository.merchants) {
        if (merchant.id == merchantId) return merchant;
      }
    }
    return null;
  }

  List<FoodMenuItem> menuFor(String merchantId) {
    return isBackendCatalog
        ? _backendMenus[merchantId] ?? const []
        : _repository.menuFor(merchantId);
  }

  Future<void> loadMenu(String merchantId) async {
    if (!isBackendCatalog ||
        _backendMenus.containsKey(merchantId) ||
        !_loadingMenus.add(merchantId)) {
      return;
    }
    _menuErrors.remove(merchantId);
    notifyListeners();
    try {
      _backendMenus[merchantId] = await ApiService.instance.foodCatalog
          .listMenu(merchantId);
    } catch (error) {
      _menuErrors[merchantId] = error.toString().replaceFirst(
        'Exception: ',
        '',
      );
    } finally {
      _loadingMenus.remove(merchantId);
      notifyListeners();
    }
  }

  Future<void> loadMerchants({bool simulateError = false}) async {
    if (_isLoading) return;
    final generation = _resetGeneration;
    final backendCatalog = isBackendCatalog;
    _isLoading = true;
    _loadError = null;
    notifyListeners();

    try {
      final merchants = backendCatalog
          ? await ApiService.instance.foodCatalog.listMerchants()
          : await _repository.fetchMerchants(simulateError: simulateError);
      if (generation == _resetGeneration) {
        _merchants = merchants;
        _hasLoaded = true;
        _loadedBackendCatalog = backendCatalog;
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
    _clearCheckoutQuote();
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
    _clearCheckoutQuote();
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
    _clearCheckoutQuote();
    notifyListeners();
    return true;
  }

  bool setQuantity(String itemId, int quantity) {
    final current = _cart[itemId];
    if (current == null || FoodValidation.quantity(quantity) != null) {
      return false;
    }
    _cart[itemId] = current.copyWith(quantity: quantity);
    _clearCheckoutQuote();
    notifyListeners();
    return true;
  }

  bool removeItem(String itemId) {
    if (_cart.remove(itemId) == null) return false;
    _clearCheckoutQuote();
    if (_cart.isEmpty) _cartMerchantId = null;
    notifyListeners();
    return true;
  }

  void clearCart() {
    if (_cart.isEmpty && _cartMerchantId == null) return;
    _resetGeneration++;
    _cart.clear();
    _cartMerchantId = null;
    _checkoutPromoCode = null;
    _clearCheckoutQuote();
    _actionError = null;
    notifyListeners();
  }

  void setCheckoutAddress(String value, {double? latitude, double? longitude}) {
    _clearCheckoutQuote();
    _checkoutDraft = _checkoutDraft.copyWith(
      address: value,
      latitude: latitude,
      longitude: longitude,
      clearLocation: latitude == null || longitude == null,
    );
    notifyListeners();
  }

  void setCheckoutNote(String value) {
    _clearCheckoutQuote();
    _checkoutDraft = _checkoutDraft.copyWith(note: value);
    notifyListeners();
  }

  void _clearCheckoutQuote() {
    _backendQuote = null;
    _quoteError = null;
    _submissionKey = null;
  }

  String _newSubmissionKey(String service) =>
      '$service-${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 32)}';

  Future<void> loadCheckoutEstimate({String? promoCode}) async {
    if (!isBackendCatalog || _isQuoting) return;
    if (promoCode != null) {
      final normalized = promoCode.trim().toUpperCase();
      _checkoutPromoCode = normalized.isEmpty ? null : normalized;
    }
    final cart = this.cart;
    if (cart.isEmpty) {
      _quoteError = 'Keranjang masih kosong.';
      notifyListeners();
      return;
    }
    if (_checkoutDraft.address.trim().length < 5 ||
        _checkoutDraft.latitude == null ||
        _checkoutDraft.longitude == null) {
      _quoteError = 'Pilih alamat tersimpan yang memiliki koordinat.';
      notifyListeners();
      return;
    }
    _isQuoting = true;
    _quoteError = null;
    notifyListeners();
    final generation = _resetGeneration;
    try {
      final quote = await ApiService.instance.checkout.quoteFood(
        merchantId: cart.merchantId ?? '',
        items: cart.items
            .map(
              (line) => <String, Object?>{
                'menuItemId': line.item.id,
                'quantity': line.quantity,
              },
            )
            .toList(growable: false),
        dropoffAddress: _checkoutDraft.address.trim(),
        dropoffLatitude: _checkoutDraft.latitude!,
        dropoffLongitude: _checkoutDraft.longitude!,
        note: _checkoutDraft.note,
        promoCode: _checkoutPromoCode,
      );
      if (generation == _resetGeneration) {
        _backendQuote = quote;
        _submissionKey = _newSubmissionKey('food');
      }
    } catch (error) {
      if (generation == _resetGeneration) {
        _quoteError = error.toString().replaceFirst('Exception: ', '');
      }
    } finally {
      if (generation == _resetGeneration) {
        _isQuoting = false;
        notifyListeners();
      }
    }
  }

  Future<bool> applyCheckoutPromo(String code) async {
    final estimateRef = _backendQuote?['estimateRef']?.toString();
    if (estimateRef == null || estimateRef.isEmpty) {
      _quoteError = 'Hitung estimasi terlebih dahulu sebelum memeriksa Promo.';
      notifyListeners();
      return false;
    }
    try {
      await ApiService.instance.promos.validatePromo(
        code: code,
        estimateRef: estimateRef,
      );
    } catch (error) {
      _quoteError = error.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
    await loadCheckoutEstimate(promoCode: code);
    final promo = _backendQuote?['promo'];
    return promo is Map &&
        promo['code']?.toString() == code.trim().toUpperCase();
  }

  Future<void> removeCheckoutPromo() async {
    _checkoutPromoCode = null;
    _clearCheckoutQuote();
    notifyListeners();
    await loadCheckoutEstimate();
  }

  /// Creates one local demo order. Re-entrant calls are ignored so a double tap
  /// cannot create duplicate food orders.
  Future<FoodOrder?> createOrder({
    int discount = 0,
    String? promoCode,
    String paymentMethod = 'QRIS',
  }) async {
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
    if (isBackendCatalog &&
        (_checkoutDraft.latitude == null || _checkoutDraft.longitude == null)) {
      _actionError = 'Pilih alamat tersimpan yang memiliki koordinat.';
      notifyListeners();
      return null;
    }
    if (isBackendCatalog && _backendQuote == null) {
      _actionError = 'Hitung ongkir dan total sebelum membuat pesanan.';
      notifyListeners();
      return null;
    }

    _isSubmitting = true;
    _actionError = null;
    final generation = _resetGeneration;
    notifyListeners();

    try {
      if (isBackendCatalog) {
        final estimateRef = _backendQuote?['estimateRef']?.toString();
        if (estimateRef == null || estimateRef.isEmpty) {
          _actionError = 'Estimasi sudah tidak tersedia. Hitung ulang ongkir.';
          return null;
        }
        final submissionKey = _submissionKey ??= _newSubmissionKey('food');
        final response = await ApiService.instance.checkout.createFoodOrder(
          estimateRef: estimateRef,
          idempotencyKey: submissionKey,
          paymentMethod: paymentMethod,
        );
        if (generation != _resetGeneration) return null;
        final snapshot = response['fareSnapshot'];
        final fare = snapshot is Map
            ? Map<String, Object?>.from(snapshot)
            : const <String, Object?>{};
        final merchant = findMerchant(cart.merchantId ?? '');
        final order = FoodOrder(
          id: response['id']?.toString() ?? '',
          merchantId: cart.merchantId ?? '',
          merchantName: merchant?.name ?? 'Merchant',
          lines: List.unmodifiable(
            cart.items.map(
              (line) => FoodOrderLine(
                name: line.item.name,
                quantity: line.quantity,
                unitPrice: line.item.price,
              ),
            ),
          ),
          address: _checkoutDraft.address.trim(),
          note: _checkoutDraft.note.trim(),
          subtotal:
              _asInt(fare['subtotal']) ??
              _asInt(_backendQuote?['subtotal']) ??
              0,
          status: FoodOrderStatus.received,
          createdAt: DateTime.now(),
          deliveryFee:
              _asInt(fare['deliveryFare']) ??
              _asInt(_backendQuote?['deliveryFee']),
          totalAmount:
              _asInt(fare['payableTotal']) ?? _asInt(_backendQuote?['total']),
          promoCode: fare['promoCode']?.toString(),
          discount: _asInt(fare['promoDiscount']) ?? 0,
          isBackend: true,
          backendStatus: response['status']?.toString() ?? 'CREATED',
          publicId: response['publicId']?.toString(),
          paymentStatus: response['paymentStatus']?.toString(),
          paymentUrl: response['paymentUrl']?.toString(),
        );
        _orders[order.id] = order;
        _cart.clear();
        _cartMerchantId = null;
        _checkoutPromoCode = null;
        _checkoutDraft = const FoodCheckoutDraft();
        _clearCheckoutQuote();
        return order;
      }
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
    _loadedBackendCatalog = null;
    _loadError = null;
    _actionError = null;
    _isSubmitting = false;
    _isQuoting = false;
    _backendQuote = null;
    _quoteError = null;
    _submissionKey = null;
    _searchQuery = '';
    _selectedCategory = null;
    _cart.clear();
    _cartMerchantId = null;
    _checkoutDraft = const FoodCheckoutDraft();
    _orders.clear();
    _backendMenus.clear();
    _loadingMenus.clear();
    _menuErrors.clear();
    notifyListeners();
  }

  int? _asInt(Object? value) =>
      value is num ? value.round() : int.tryParse(value?.toString() ?? '');
}
