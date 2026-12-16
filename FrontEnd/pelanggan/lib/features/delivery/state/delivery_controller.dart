import 'package:flutter/foundation.dart';

import '../data/demo_delivery_repository.dart';
import '../models/delivery_models.dart';

/// App-level local state for the Phase 3E Kirim Barang demo flow.
///
/// Only in-memory data is used. No courier, backend, map, camera, upload, or
/// payment service is contacted.
class DeliveryController extends ChangeNotifier {
  DeliveryController({DemoDeliveryRepository? repository})
    : _repository = repository ?? LocalDemoDeliveryRepository();

  final DemoDeliveryRepository _repository;
  final Map<String, DeliveryOrder> _orders = <String, DeliveryOrder>{};

  DeliveryDraft _draft = const DeliveryDraft();
  bool _isSubmitting = false;
  String? _actionError;
  int _resetGeneration = 0;

  DeliveryDraft get draft => _draft;
  bool get isSubmitting => _isSubmitting;
  String? get actionError => _actionError;
  bool get hasOrders => _orders.isNotEmpty;
  bool get hasValidDraft => _draft.isValid;

  List<DeliveryOrder> get orders =>
      List<DeliveryOrder>.unmodifiable(_orders.values);

  DeliveryOrder? get latestOrder {
    DeliveryOrder? result;
    for (final order in _orders.values) {
      result = order;
    }
    return result;
  }

  void setPickupAddress(String value) {
    _draft = _draft.copyWith(pickupAddress: value);
    notifyListeners();
  }

  void setDestinationAddress(String value) {
    _draft = _draft.copyWith(destinationAddress: value);
    notifyListeners();
  }

  void setRecipientName(String value) {
    _draft = _draft.copyWith(recipientName: value);
    notifyListeners();
  }

  void setRecipientPhone(String value) {
    _draft = _draft.copyWith(recipientPhone: value);
    notifyListeners();
  }

  void setPackageDescription(String value) {
    _draft = _draft.copyWith(packageDescription: value);
    notifyListeners();
  }

  void clearActionError() {
    if (_actionError == null) return;
    _actionError = null;
    notifyListeners();
  }

  /// Creates exactly one local demo order. A re-entrant call is ignored so a
  /// double tap cannot create duplicate delivery orders.
  Future<DeliveryOrder?> createOrder() async {
    if (_isSubmitting) return null;

    final validationError = DeliveryValidation.firstError(_draft);
    if (validationError != null) {
      _actionError = validationError;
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

      final order = DeliveryOrder(
        id: _repository.nextOrderId(),
        pickupAddress: _draft.pickupAddress.trim(),
        destinationAddress: _draft.destinationAddress.trim(),
        recipientName: _draft.recipientName.trim(),
        recipientPhone: _draft.recipientPhone.trim(),
        packageDescription: _draft.packageDescription.trim(),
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
    _actionError = null;
    notifyListeners();
  }
}
