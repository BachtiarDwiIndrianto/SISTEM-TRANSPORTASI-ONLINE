import 'package:flutter/foundation.dart';

import '../data/demo_ride_repository.dart';
import '../models/ride_models.dart';

/// App-level local state for the Phase 3D Ojek/Mobil demo flow.
///
/// All order, driver, and fare data is mocked. No backend, map, GPS, or
/// payment service is contacted.
class RideController extends ChangeNotifier {
  RideController({DemoRideRepository? repository})
    : _repository = repository ?? LocalDemoRideRepository();

  final DemoRideRepository _repository;
  final Map<String, RideOrder> _orders = <String, RideOrder>{};

  RideDraft _draft = const RideDraft();
  bool _isSubmitting = false;
  bool _isSearching = false;
  String? _error;
  int _searchToken = 0;
  int _resetGeneration = 0;

  RideDraft get draft => _draft;
  bool get isSubmitting => _isSubmitting;
  bool get isSearching => _isSearching;
  String? get error => _error;
  bool get hasOrders => _orders.isNotEmpty;

  List<RideOrder> get orders => List<RideOrder>.unmodifiable(_orders.values);

  List<RideOrder> get completedOrders => List<RideOrder>.unmodifiable(
    _orders.values.where((order) => order.status == RideOrderStatus.completed),
  );

  List<RideDestinationOption> get destinationOptions =>
      _repository.destinationOptions;

  Duration get searchDelay => _repository.searchDelay;

  RideOrder? get activeOrder {
    RideOrder? result;
    for (final order in _orders.values) {
      if (order.status.isActive) result = order;
    }
    return result;
  }

  RideOrder? get latestOrder {
    RideOrder? result;
    for (final order in _orders.values) {
      result = order;
    }
    return result;
  }

  RideOrder? getOrder(String orderId) => _orders[orderId];

  void setService(RideServiceType service) {
    if (_draft.service == service) return;
    _draft = _draft.copyWith(service: service);
    notifyListeners();
  }

  void setPickup(RideLocation pickup) {
    _draft = _draft.copyWith(pickup: pickup);
    notifyListeners();
  }

  void setDestination(RideLocation destination, {required double distanceKm}) {
    _draft = _draft.copyWith(destination: destination, distanceKm: distanceKm);
    notifyListeners();
  }

  RideFareEstimate previewFare([RideServiceType? service]) {
    return _repository.estimateFare(
      service: service ?? _draft.service,
      distanceKm: _draft.distanceKm,
    );
  }

  /// Creates one local demo order. Re-entrant calls are ignored so a double tap
  /// cannot create duplicate orders.
  Future<RideOrder?> createOrder({
    int promoDiscount = 0,
    String? promoCode,
  }) async {
    if (_isSubmitting) return null;

    if (!_draft.hasRoute) {
      _error = 'Lengkapi titik jemput dan tujuan sebelum memesan.';
      notifyListeners();
      return null;
    }

    if (activeOrder != null) {
      _error =
          'Masih ada pesanan aktif. Selesaikan atau batalkan pesanan tersebut '
          'sebelum membuat pesanan baru.';
      notifyListeners();
      return null;
    }

    _isSubmitting = true;
    _error = null;
    final generation = _resetGeneration;
    notifyListeners();

    try {
      await _repository.confirmDelay();
      if (generation != _resetGeneration) return null;

      final service = _draft.service;
      final fare = _repository.estimateFare(
        service: service,
        distanceKm: _draft.distanceKm,
      );
      if (promoDiscount < 0 ||
          promoDiscount > fare.totalFare ||
          (promoDiscount > 0 && (promoCode == null || promoCode.isEmpty))) {
        _error = 'Diskon demo tidak valid untuk pesanan ini.';
        return null;
      }
      final order = RideOrder(
        id: _repository.nextOrderId(service),
        service: service,
        pickup: _draft.pickup!,
        destination: _draft.destination!,
        fare: fare,
        status: RideOrderStatus.searchingDriver,
        paymentHandoffStatus: RidePaymentHandoffStatus.pending,
        createdAt: DateTime.now(),
        promoCode: promoCode,
        promoDiscount: promoDiscount,
      );
      _orders[order.id] = order;
      return order;
    } finally {
      if (generation == _resetGeneration) {
        _isSubmitting = false;
        notifyListeners();
      }
    }
  }

  /// Runs the simulated driver matching for one order.
  Future<void> searchDriver(
    String orderId, {
    DemoDriverSearchOutcome outcome = DemoDriverSearchOutcome.found,
  }) async {
    final order = _orders[orderId];
    if (order == null || _isSearching) return;

    _isSearching = true;
    _error = null;
    _searchToken += 1;
    final token = _searchToken;
    notifyListeners();

    try {
      final result = await _repository.searchDriver(
        service: order.service,
        outcome: outcome,
      );
      if (token != _searchToken) return;

      final current = _orders[orderId];
      if (current == null ||
          current.status != RideOrderStatus.searchingDriver) {
        return;
      }

      if (result.outcome == DemoDriverSearchOutcome.found) {
        _orders[orderId] = current.copyWith(
          status: RideOrderStatus.driverAssigned,
          driver: result.driver,
        );
      } else {
        _orders[orderId] = current.copyWith(
          status: RideOrderStatus.driverNotFound,
          isDriverSearchTimedOut:
              result.outcome == DemoDriverSearchOutcome.timedOut,
        );
      }
    } finally {
      if (token == _searchToken) {
        _isSearching = false;
      }
      notifyListeners();
    }
  }

  /// Re-runs the search after a not-found or timeout result.
  Future<void> retrySearch(
    String orderId, {
    DemoDriverSearchOutcome outcome = DemoDriverSearchOutcome.found,
  }) async {
    final order = _orders[orderId];
    if (order == null) return;
    _orders[orderId] = order.copyWith(
      status: RideOrderStatus.searchingDriver,
      isDriverSearchTimedOut: false,
    );
    notifyListeners();
    await searchDriver(orderId, outcome: outcome);
  }

  /// Forces a not-found or timeout outcome from the demo controls.
  void failSearch(String orderId, DemoDriverSearchOutcome outcome) {
    final order = _orders[orderId];
    if (order == null) return;
    _searchToken += 1;
    _isSearching = false;
    _orders[orderId] = order.copyWith(
      status: RideOrderStatus.driverNotFound,
      isDriverSearchTimedOut: outcome == DemoDriverSearchOutcome.timedOut,
    );
    notifyListeners();
  }

  bool startTrip(String orderId) {
    final order = _orders[orderId];
    if (order == null) return false;
    if (order.status != RideOrderStatus.driverAssigned &&
        order.status != RideOrderStatus.driverArriving) {
      return false;
    }
    _orders[orderId] = order.copyWith(status: RideOrderStatus.inTrip);
    notifyListeners();
    return true;
  }

  bool completeOrder(String orderId) {
    final order = _orders[orderId];
    if (order == null || order.status != RideOrderStatus.inTrip) return false;
    _orders[orderId] = order.copyWith(status: RideOrderStatus.completed);
    notifyListeners();
    return true;
  }

  /// Cancels a pre-trip order. In-trip cancellation stays NEEDS CLARIFICATION
  /// under D-09 and is intentionally unavailable in this demo.
  bool cancelOrder(String orderId, {String? reason}) {
    final order = _orders[orderId];
    if (order == null || !order.status.canCancelBeforeTrip) return false;
    _orders[orderId] = order.copyWith(
      status: RideOrderStatus.cancelled,
      cancelReason: reason ?? 'Dibatalkan oleh pelanggan (Demo)',
    );
    notifyListeners();
    return true;
  }

  /// Hands the completed order to the existing payment stage without marking
  /// it paid or settled. Payment implementation belongs to a later phase.
  bool markPaymentHandoff(String orderId) {
    final order = _orders[orderId];
    if (order == null || order.status != RideOrderStatus.completed) {
      return false;
    }
    if (order.paymentHandoffStatus ==
        RidePaymentHandoffStatus.handedOffToPaymentStage) {
      return true;
    }
    _orders[orderId] = order.copyWith(
      paymentHandoffStatus: RidePaymentHandoffStatus.handedOffToPaymentStage,
    );
    notifyListeners();
    return true;
  }

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  void resetDemoRide() {
    _resetGeneration++;
    _orders.clear();
    _draft = const RideDraft();
    _isSubmitting = false;
    _isSearching = false;
    _error = null;
    _searchToken += 1;
    notifyListeners();
  }
}
