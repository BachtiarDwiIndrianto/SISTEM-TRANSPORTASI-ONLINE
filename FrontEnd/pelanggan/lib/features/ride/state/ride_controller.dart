import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/services/api_service.dart';
import '../data/demo_ride_repository.dart';
import '../models/ride_models.dart';

/// App-level local state for the Phase 3D Ojek/Mobil demo flow.
///
/// All order, driver, and fare data is mocked. No backend, map, GPS, or
/// payment service is contacted.
class RideController extends ChangeNotifier {
  RideController({
    DemoRideRepository? repository,
    bool Function()? isBackendSession,
  }) : _repository = repository ?? LocalDemoRideRepository(),
       _isBackendSession = isBackendSession ?? (() => false);

  final DemoRideRepository _repository;
  final bool Function() _isBackendSession;
  final ApiService _apiService = ApiService.instance;
  final Map<String, RideOrder> _orders = <String, RideOrder>{};
  final Map<String, int> _backendVersions = <String, int>{};
  final Map<String, RideFareEstimate> _backendFareQuotes = {};
  List<Map<String, Object?>>? _backendServices;

  RideDraft _draft = const RideDraft();
  bool _isSubmitting = false;
  bool _isSearching = false;
  String? _error;
  int _searchToken = 0;
  int _resetGeneration = 0;
  Timer? _backendPollTimer;

  RideDraft get draft => _draft;
  bool get isSubmitting => _isSubmitting;
  bool get isSearching => _isSearching;
  String? get error => _error;
  bool get hasOrders => _orders.isNotEmpty;
  bool get isBackendSession => _isBackendSession();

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
    final selected = service ?? _draft.service;
    final backendQuote = _backendFareQuotes[selected.id];
    if (isBackendSession && backendQuote != null) return backendQuote;
    return _repository.estimateFare(
      service: selected,
      distanceKm: _draft.distanceKm,
    );
  }

  Future<RideFareEstimate> refreshFareQuote(RideServiceType service) async {
    final pickup = _draft.pickup;
    final destination = _draft.destination;
    if (pickup?.latitude == null ||
        pickup?.longitude == null ||
        destination?.latitude == null ||
        destination?.longitude == null) {
      throw const ApiException(
        statusCode: 422,
        code: 'RIDE_LOCATION_COORDINATES_REQUIRED',
        message: 'Pilih titik jemput dan tujuan dari hasil pencarian alamat.',
      );
    }
    final services = _backendServices ??= _readServices(
      await _apiService.orders.listServices(),
    );
    final serviceRow = services.cast<Map<String, Object?>?>().firstWhere(
      (row) => row?['code']?.toString().toUpperCase() == service.id,
      orElse: () => null,
    );
    final serviceId = serviceRow?['serviceId']?.toString();
    if (serviceId == null || serviceId.isEmpty) {
      throw const ApiException(
        statusCode: 503,
        code: 'RIDE_SERVICE_UNAVAILABLE',
        message: 'Layanan ini belum tersedia untuk pesanan baru.',
      );
    }
    final response = await _apiService.orders.createEstimate(
      serviceId: serviceId,
      pickupAddress: pickup!.fullLabel,
      pickupLat: pickup.latitude!,
      pickupLng: pickup.longitude!,
      dropoffAddress: destination!.fullLabel,
      dropoffLat: destination.latitude!,
      dropoffLng: destination.longitude!,
    );
    final breakdown = response['breakdown'] is Map
        ? Map<String, Object?>.from(response['breakdown'] as Map)
        : const <String, Object?>{};
    final fare = RideFareEstimate(
      service: service,
      distanceKm: ((_asInt(response['distanceMeters']) ?? 0) / 1000).toDouble(),
      baseFare: _asInt(breakdown['baseFare']) ?? 0,
      distanceFare: _asInt(breakdown['distanceFare']) ?? 0,
      platformFee: 0,
      totalFare:
          _asInt(response['payableTotal']) ?? _asInt(response['fare']) ?? 0,
      ruleLabel: 'Tarif dihitung dari jarak rute',
    );
    _backendFareQuotes[service.id] = fare;
    notifyListeners();
    return fare;
  }

  List<Map<String, Object?>> _readServices(Map<String, Object?> response) {
    final raw = response['data'];
    return raw is List
        ? raw
              .whereType<Map>()
              .map((row) => Map<String, Object?>.from(row))
              .toList()
        : const [];
  }

  /// Creates an order through the backend for signed-in customers.
  Future<RideOrder?> createOrder({
    int promoDiscount = 0,
    String? promoCode,
    String paymentMethod = 'CASH',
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
    var orderStage = 'menyiapkan pesanan';
    notifyListeners();

    try {
      if (isBackendSession) {
        final pickup = _draft.pickup!;
        final destination = _draft.destination!;
        final pickupLat = pickup.latitude;
        final pickupLng = pickup.longitude;
        final dropoffLat = destination.latitude;
        final dropoffLng = destination.longitude;
        if (pickupLat == null ||
            pickupLng == null ||
            dropoffLat == null ||
            dropoffLng == null) {
          throw const ApiException(
            statusCode: 422,
            code: 'RIDE_LOCATION_COORDINATES_REQUIRED',
            message:
                'Pilih titik jemput dan tujuan dari hasil pencarian alamat.',
          );
        }
        orderStage = 'memuat daftar layanan';
        final services = _backendServices ??= _readServices(
          await _apiService.orders.listServices(),
        );
        final serviceRow = services.cast<Map<String, Object?>?>().firstWhere(
          (row) => row?['code']?.toString().toUpperCase() == _draft.service.id,
          orElse: () => null,
        );
        final serviceId = serviceRow?['serviceId']?.toString();
        if (serviceId == null || serviceId.isEmpty) {
          throw const ApiException(
            statusCode: 503,
            code: 'RIDE_SERVICE_UNAVAILABLE',
            message: 'Layanan ini belum tersedia untuk pesanan baru.',
          );
        }
        orderStage = 'menghitung estimasi rute';
        final quote = await _apiService.orders.createEstimate(
          serviceId: serviceId,
          pickupAddress: pickup.fullLabel,
          pickupLat: pickupLat,
          pickupLng: pickupLng,
          dropoffAddress: destination.fullLabel,
          dropoffLat: dropoffLat,
          dropoffLng: dropoffLng,
          promoCode: promoCode,
        );
        final estimateRef = quote['estimateRef']?.toString();
        if (estimateRef == null || estimateRef.isEmpty) {
          throw const ApiException(
            statusCode: 502,
            code: 'ESTIMATE_MISSING',
            message: 'Backend tidak mengirim estimasi perjalanan.',
          );
        }
        orderStage = 'menyimpan pesanan ke backend';
        final created = await _apiService.orders.createOrder(
          serviceId: serviceId,
          estimateRef: estimateRef,
          pickupAddress: pickup.fullLabel,
          pickupLat: pickupLat,
          pickupLng: pickupLng,
          dropoffAddress: destination.fullLabel,
          dropoffLat: dropoffLat,
          dropoffLng: dropoffLng,
          paymentMethod: paymentMethod,
          idempotencyKey: 'ride-${DateTime.now().microsecondsSinceEpoch}',
        );
        if (generation != _resetGeneration) return null;
        final breakdown = created['fareSnapshot'] is Map
            ? Map<String, Object?>.from(created['fareSnapshot'] as Map)
            : quote['breakdown'] is Map
            ? Map<String, Object?>.from(quote['breakdown'] as Map)
            : const <String, Object?>{};
        final distanceKm =
            ((_asInt(breakdown['routeDistanceMeters']) ??
                        _asInt(quote['distanceMeters']) ??
                        (_draft.distanceKm * 1000)) /
                    1000)
                .toDouble();
        final totalFare =
            _asInt(breakdown['totalFare']) ?? _asInt(quote['fare']) ?? 0;
        final fare = RideFareEstimate(
          service: _draft.service,
          distanceKm: distanceKm,
          baseFare: _asInt(breakdown['baseFare']) ?? totalFare,
          distanceFare: _asInt(breakdown['distanceFare']) ?? 0,
          platformFee: 0,
          totalFare: totalFare,
          ruleLabel: 'Tarif dari backend',
        );
        final order = RideOrder(
          id: created['id']?.toString() ?? '',
          service: _draft.service,
          pickup: pickup,
          destination: destination,
          fare: fare,
          status: _rideStatus(created['status']?.toString()),
          paymentHandoffStatus: RidePaymentHandoffStatus.pending,
          createdAt: DateTime.now(),
          promoCode: breakdown['promoCode']?.toString(),
          promoDiscount: _asInt(breakdown['promoDiscount']) ?? 0,
        );
        if (order.id.isEmpty) {
          throw const ApiException(
            statusCode: 502,
            code: 'ORDER_ID_MISSING',
            message: 'Backend tidak mengirim ID pesanan.',
          );
        }
        _orders[order.id] = order;
        _backendVersions[order.id] = _asInt(created['version']) ?? 1;
        _startBackendPolling(order.id);
        return order;
      }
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
    } on ApiException catch (error) {
      _error = error.message;
      return null;
    } catch (error) {
      debugPrint('Ride order failed during $orderStage: $error');
      _error = 'Pesanan gagal saat $orderStage (${error.runtimeType}).';
      return null;
    } finally {
      if (generation == _resetGeneration) {
        _isSubmitting = false;
        notifyListeners();
      }
    }
  }

  /// Refreshes real order status from the backend for signed-in customers.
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
      if (isBackendSession) {
        final response = await _apiService.orders.getOrder(orderId);
        final current = _orders[orderId];
        if (current != null) {
          _orders[orderId] = _mergeBackendOrder(current, response);
          _backendVersions[orderId] =
              _asInt(response['version']) ?? _backendVersions[orderId] ?? 1;
        }
        final status = _rideStatus(response['status']?.toString());
        if (status == RideOrderStatus.completed ||
            status == RideOrderStatus.cancelled ||
            status == RideOrderStatus.driverNotFound) {
          _backendPollTimer?.cancel();
          _backendPollTimer = null;
        }
        return;
      }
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
    } on ApiException catch (error) {
      _error = error.message;
    } catch (_) {
      _error = 'Status pesanan belum dapat dimuat dari backend.';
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
    if (isBackendSession) return false;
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
    if (isBackendSession) return false;
    final order = _orders[orderId];
    if (order == null || order.status != RideOrderStatus.inTrip) return false;
    _orders[orderId] = order.copyWith(status: RideOrderStatus.completed);
    notifyListeners();
    return true;
  }

  /// Cancels a pre-trip order. In-trip cancellation stays NEEDS CLARIFICATION
  /// under D-09 and is intentionally unavailable in this demo.
  Future<bool> cancelOrder(String orderId, {String? reason}) async {
    final order = _orders[orderId];
    if (order == null || !order.status.canCancelBeforeTrip) return false;
    if (isBackendSession) {
      try {
        final response = await _apiService.orders.cancelOrder(
          orderId: orderId,
          version: _backendVersions[orderId] ?? 1,
          reason: reason ?? 'Dibatalkan oleh pelanggan dalam simulasi lokal.',
        );
        _backendVersions[orderId] =
            _asInt(response['version']) ?? (_backendVersions[orderId] ?? 1) + 1;
        _orders[orderId] = order.copyWith(status: RideOrderStatus.cancelled);
        notifyListeners();
        return true;
      } on ApiException catch (error) {
        _error = error.message;
        notifyListeners();
        return false;
      } catch (_) {
        _error = 'Pembatalan simulasi gagal. Periksa koneksi backend.';
        notifyListeners();
        return false;
      }
    }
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
    _backendPollTimer?.cancel();
    _backendPollTimer = null;
    _resetGeneration++;
    _orders.clear();
    _backendVersions.clear();
    _draft = const RideDraft();
    _isSubmitting = false;
    _isSearching = false;
    _error = null;
    _searchToken += 1;
    notifyListeners();
  }

  void _startBackendPolling(String orderId) {
    _backendPollTimer?.cancel();
    _backendPollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (isBackendSession && _orders.containsKey(orderId)) {
        searchDriver(orderId);
      }
    });
  }

  RideOrder _mergeBackendOrder(RideOrder previous, Map<String, Object?> row) {
    final status = _rideStatus(row['status']?.toString());
    final fareSnapshot = row['fareSnapshot'] is Map
        ? Map<String, Object?>.from(row['fareSnapshot'] as Map)
        : const <String, Object?>{};
    final driver = previous.driver;
    return previous.copyWith(
      status: status,
      driver: driver,
      fare: RideFareEstimate(
        service: previous.service,
        distanceKm:
            ((_asInt(fareSnapshot['routeDistanceMeters']) ??
                        (previous.fare.distanceKm * 1000)) /
                    1000)
                .toDouble(),
        baseFare: _asInt(fareSnapshot['baseFare']) ?? previous.fare.baseFare,
        distanceFare:
            _asInt(fareSnapshot['distanceFare']) ?? previous.fare.distanceFare,
        platformFee: 0,
        totalFare:
            _asInt(fareSnapshot['payableTotal']) ??
            _asInt(fareSnapshot['totalFare']) ??
            previous.fare.totalFare,
        ruleLabel: 'Tarif dari backend',
      ),
    );
  }

  RideOrderStatus _rideStatus(String? status) =>
      switch (status?.toUpperCase()) {
        'ACCEPTED' || 'DRIVER_ASSIGNED' => RideOrderStatus.driverAssigned,
        'DRIVER_EN_ROUTE' => RideOrderStatus.driverArriving,
        'DRIVER_ARRIVED' => RideOrderStatus.driverArriving,
        'IN_TRIP' => RideOrderStatus.inTrip,
        'COMPLETED' || 'DELIVERED' => RideOrderStatus.completed,
        'CANCELLED' => RideOrderStatus.cancelled,
        'NO_DRIVER' => RideOrderStatus.driverNotFound,
        _ => RideOrderStatus.searchingDriver,
      };

  int? _asInt(Object? value) =>
      value is num ? value.round() : int.tryParse(value?.toString() ?? '');

  @override
  void dispose() {
    _backendPollTimer?.cancel();
    super.dispose();
  }
}
