import 'package:flutter/foundation.dart';

import 'dart:math';

import '../../../core/services/api_service.dart';
import '../data/demo_delivery_repository.dart';
import '../models/delivery_models.dart';

/// App-level local state for the Phase 3E Kirim Barang demo flow.
///
/// Only in-memory data is used. No courier, backend, map, camera, upload, or
/// payment service is contacted.
class DeliveryController extends ChangeNotifier {
  DeliveryController({
    DemoDeliveryRepository? repository,
    bool Function()? hasBackendSession,
  }) : _repository = repository ?? LocalDemoDeliveryRepository(),
       _hasBackendSession = hasBackendSession ?? _noBackendSession;

  static bool _noBackendSession() => false;

  final DemoDeliveryRepository _repository;
  final bool Function() _hasBackendSession;
  final Map<String, DeliveryOrder> _orders = <String, DeliveryOrder>{};

  DeliveryDraft _draft = const DeliveryDraft();
  bool _isSubmitting = false;
  bool _isQuoting = false;
  Map<String, Object?>? _backendQuote;
  String? _quoteError;
  String? _submissionKey;
  String? _actionError;
  int _resetGeneration = 0;

  DeliveryDraft get draft => _draft;
  bool get isSubmitting => _isSubmitting;
  bool get isQuoting => _isQuoting;
  bool get isBackendSession => _hasBackendSession();
  Map<String, Object?>? get backendQuote => _backendQuote;
  String? get quoteError => _quoteError;
  String? get actionError => _actionError;
  bool get hasOrders => _orders.isNotEmpty;
  bool get hasValidDraft => _draft.isValid;
  bool get checkoutHeld => false;

  List<DeliveryOrder> get orders =>
      List<DeliveryOrder>.unmodifiable(_orders.values);

  DeliveryOrder? get latestOrder {
    DeliveryOrder? result;
    for (final order in _orders.values) {
      result = order;
    }
    return result;
  }

  void setPickupAddress(String value, {double? latitude, double? longitude}) {
    _backendQuote = null;
    _quoteError = null;
    _submissionKey = null;
    _draft = _draft.copyWith(
      pickupAddress: value,
      pickupLatitude: latitude,
      pickupLongitude: longitude,
      clearPickupLocation: latitude == null || longitude == null,
    );
    notifyListeners();
  }

  void setDestinationAddress(
    String value, {
    double? latitude,
    double? longitude,
  }) {
    _backendQuote = null;
    _quoteError = null;
    _submissionKey = null;
    _draft = _draft.copyWith(
      destinationAddress: value,
      destinationLatitude: latitude,
      destinationLongitude: longitude,
      clearDestinationLocation: latitude == null || longitude == null,
    );
    notifyListeners();
  }

  void setRecipientName(String value) {
    _backendQuote = null;
    _quoteError = null;
    _submissionKey = null;
    _draft = _draft.copyWith(recipientName: value);
    notifyListeners();
  }

  void setRecipientPhone(String value) {
    _backendQuote = null;
    _quoteError = null;
    _submissionKey = null;
    _draft = _draft.copyWith(recipientPhone: value);
    notifyListeners();
  }

  void setPackageDescription(String value) {
    _backendQuote = null;
    _quoteError = null;
    _submissionKey = null;
    _draft = _draft.copyWith(packageDescription: value);
    notifyListeners();
  }

  void setPackageMeasurements({
    String? weightKg,
    String? lengthCm,
    String? widthCm,
    String? heightCm,
  }) {
    _backendQuote = null;
    _quoteError = null;
    _submissionKey = null;
    _draft = _draft.copyWith(
      weightKg: weightKg,
      lengthCm: lengthCm,
      widthCm: widthCm,
      heightCm: heightCm,
    );
    notifyListeners();
  }

  Future<void> loadCheckoutEstimate() async {
    if (!isBackendSession || _isQuoting) return;
    final validationError = DeliveryValidation.firstError(_draft);
    if (validationError != null) {
      _quoteError = validationError;
      notifyListeners();
      return;
    }
    if (_draft.pickupLatitude == null ||
        _draft.pickupLongitude == null ||
        _draft.destinationLatitude == null ||
        _draft.destinationLongitude == null) {
      _quoteError =
          'Pilih alamat jemput dan tujuan tersimpan yang memiliki koordinat.';
      notifyListeners();
      return;
    }
    _isQuoting = true;
    _quoteError = null;
    notifyListeners();
    final generation = _resetGeneration;
    try {
      final quote = await ApiService.instance.checkout.quoteDelivery(
        pickupAddress: _draft.pickupAddress.trim(),
        pickupLatitude: _draft.pickupLatitude!,
        pickupLongitude: _draft.pickupLongitude!,
        dropoffAddress: _draft.destinationAddress.trim(),
        dropoffLatitude: _draft.destinationLatitude!,
        dropoffLongitude: _draft.destinationLongitude!,
        recipientName: _draft.recipientName.trim(),
        recipientPhone: _draft.recipientPhone.trim(),
        itemDescription: _draft.packageDescription.trim(),
        weightKg: _asDouble(_draft.weightKg)!,
        lengthCm: _asDouble(_draft.lengthCm)!,
        widthCm: _asDouble(_draft.widthCm)!,
        heightCm: _asDouble(_draft.heightCm)!,
      );
      if (generation == _resetGeneration) {
        _backendQuote = quote;
        _submissionKey = _newSubmissionKey('delivery');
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

  double? _asDouble(String value) =>
      double.tryParse(value.trim().replaceAll(',', '.'));
  int? _asInt(Object? value) =>
      value is num ? value.round() : int.tryParse(value?.toString() ?? '');
  String _newSubmissionKey(String service) =>
      '$service-${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 32)}';

  void clearActionError() {
    if (_actionError == null) return;
    _actionError = null;
    notifyListeners();
  }

  /// Creates exactly one local demo order. A re-entrant call is ignored so a
  /// double tap cannot create duplicate delivery orders.
  Future<DeliveryOrder?> createOrder({String paymentMethod = 'QRIS'}) async {
    if (_isSubmitting) return null;
    final validationError = DeliveryValidation.firstError(_draft);
    if (validationError != null) {
      _actionError = validationError;
      notifyListeners();
      return null;
    }
    if (isBackendSession &&
        (_draft.pickupLatitude == null ||
            _draft.pickupLongitude == null ||
            _draft.destinationLatitude == null ||
            _draft.destinationLongitude == null)) {
      _actionError = 'Pilih alamat tersimpan yang memiliki koordinat.';
      notifyListeners();
      return null;
    }
    if (isBackendSession && _backendQuote == null) {
      _actionError = 'Hitung ongkir sebelum membuat pesanan.';
      notifyListeners();
      return null;
    }

    _isSubmitting = true;
    _actionError = null;
    final generation = _resetGeneration;
    notifyListeners();

    try {
      if (isBackendSession) {
        final estimateRef = _backendQuote?['estimateRef']?.toString();
        if (estimateRef == null || estimateRef.isEmpty) {
          _actionError = 'Estimasi sudah tidak tersedia. Hitung ulang ongkir.';
          return null;
        }
        final submissionKey = _submissionKey ??= _newSubmissionKey('delivery');
        final response = await ApiService.instance.checkout.createDeliveryOrder(
          estimateRef: estimateRef,
          idempotencyKey: submissionKey,
          paymentMethod: paymentMethod,
        );
        if (generation != _resetGeneration) return null;
        final fare = response['fareSnapshot'] is Map
            ? Map<String, Object?>.from(response['fareSnapshot'] as Map)
            : const <String, Object?>{};
        final order = DeliveryOrder(
          id: response['id']?.toString() ?? '',
          pickupAddress: _draft.pickupAddress.trim(),
          destinationAddress: _draft.destinationAddress.trim(),
          recipientName: _draft.recipientName.trim(),
          recipientPhone: _draft.recipientPhone.trim(),
          packageDescription: _draft.packageDescription.trim(),
          weightKg: _draft.weightKg.trim(),
          lengthCm: _draft.lengthCm.trim(),
          widthCm: _draft.widthCm.trim(),
          heightCm: _draft.heightCm.trim(),
          status: DeliveryOrderStatus.submitted,
          createdAt: DateTime.now(),
          deliveryFee:
              _asInt(fare['deliveryFare']) ??
              _asInt(_backendQuote?['deliveryFee']),
          isBackend: true,
          backendStatus: response['status']?.toString() ?? 'CREATED',
          publicId: response['publicId']?.toString(),
          paymentStatus: response['paymentStatus']?.toString(),
          paymentUrl: response['paymentUrl']?.toString(),
        );
        _orders[order.id] = order;
        _draft = const DeliveryDraft();
        _backendQuote = null;
        _quoteError = null;
        _submissionKey = null;
        return order;
      }
      if (_repository.delay > Duration.zero) {
        await Future<void>.delayed(_repository.delay);
      }
      if (generation != _resetGeneration) return null;

      final order = DeliveryOrder(
        id: _repository.nextOrderId(),
        pickupAddress: _draft.pickupAddress.trim(),
        destinationAddress: _draft.destinationAddress.trim(),
        recipientName: _draft.recipientName.trim(),
        recipientPhone: _draft.recipientPhone.trim(),
        packageDescription: _draft.packageDescription.trim(),
        weightKg: _draft.weightKg.trim(),
        lengthCm: _draft.lengthCm.trim(),
        widthCm: _draft.widthCm.trim(),
        heightCm: _draft.heightCm.trim(),
        status: DeliveryOrderStatus.submitted,
        createdAt: DateTime.now(),
      );

      _orders[order.id] = order;
      _draft = const DeliveryDraft();
      return order;
    } finally {
      if (generation == _resetGeneration) {
        _isSubmitting = false;
        notifyListeners();
      }
    }
  }

  DeliveryOrder? getOrder(String orderId) => _orders[orderId];

  /// Advances exactly one demo status step.
  bool advanceOrder(String orderId) {
    final order = _orders[orderId];
    if (order == null) return false;
    final next = order.status.next;
    if (next == null) return false;
    _orders[orderId] = order.copyWith(status: next);
    notifyListeners();
    return true;
  }

  /// Records one local handover artifact. It never marks goods as truly
  /// delivered and cannot be recorded twice for the same order.
  bool recordHandover(String orderId) {
    final order = _orders[orderId];
    if (order == null || order.handover != null) return false;
    if (order.status != DeliveryOrderStatus.arrived) return false;

    final handover = DeliveryHandover(
      recipientName: order.recipientName,
      photoLabel: _repository.nextPhotoLabel(),
      status: DeliveryHandoverStatus.recordedDemo,
      recordedAt: DateTime.now(),
    );
    _orders[orderId] = order.copyWith(handover: handover);
    notifyListeners();
    return true;
  }

  void resetDemoDelivery() {
    _resetGeneration++;
    _orders.clear();
    _draft = const DeliveryDraft();
    _isSubmitting = false;
    _isQuoting = false;
    _backendQuote = null;
    _quoteError = null;
    _submissionKey = null;
    _actionError = null;
    notifyListeners();
  }
}
