import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/services/api_service.dart';
import '../data/demo_payment_repository.dart';
import '../models/payment_models.dart';

class PaymentController extends ChangeNotifier {
  PaymentController({DemoPaymentRepository? repository})
    : _repository = repository ?? LocalDemoPaymentRepository();

  final DemoPaymentRepository _repository;
  final Map<String, DemoPaymentOrder> _orders = {};
  final Map<String, List<PaymentAttempt>> _attempts = {};
  final Map<String, Timer> _timers = {};
  final Map<String, BackendPayment> _backendPayments = {};
  final Set<String> _loadingBackendPayments = {};
  final Map<String, String> _backendPaymentErrors = {};

  BackendPayment? backendPaymentFor(String orderId) =>
      _backendPayments[orderId];

  bool isBackendPaymentLoading(String orderId) =>
      _loadingBackendPayments.contains(orderId);

  String? backendPaymentError(String orderId) => _backendPaymentErrors[orderId];

  Future<void> refreshBackendPayment(String orderId) async {
    if (orderId.isEmpty || _loadingBackendPayments.contains(orderId)) return;
    _loadingBackendPayments.add(orderId);
    _backendPaymentErrors.remove(orderId);
    notifyListeners();
    try {
      final response = await ApiService.instance.checkout.getPayment(orderId);
      _backendPayments[orderId] = BackendPayment.fromResponse(response);
    } catch (error) {
      _backendPaymentErrors[orderId] = error.toString().replaceFirst(
        'Exception: ',
        '',
      );
    } finally {
      _loadingBackendPayments.remove(orderId);
      notifyListeners();
    }
  }

  Future<void> startBackendPayment(String orderId, {String method = 'QRIS'}) =>
      _runBackendPaymentAction(
        orderId,
        () => _backendPayments[orderId]?.isLocalMock == true
            ? ApiService.instance.checkout.startLocalMockPayment(
                orderId,
                method,
              )
            : ApiService.instance.checkout.startMidtransPayment(orderId),
      );

  Future<void> setLocalMockPaymentResult(String orderId, String status) =>
      _runBackendPaymentAction(
        orderId,
        () => ApiService.instance.checkout.setLocalMockPaymentResult(
          orderId,
          status,
        ),
      );

  Future<void> chooseCashFallback(String orderId) => _runBackendPaymentAction(
    orderId,
    () => ApiService.instance.checkout.chooseCashFallback(orderId),
  );

  Future<void> _runBackendPaymentAction(
    String orderId,
    Future<Map<String, Object?>> Function() action,
  ) async {
    if (orderId.isEmpty || _loadingBackendPayments.contains(orderId)) return;
    _loadingBackendPayments.add(orderId);
    _backendPaymentErrors.remove(orderId);
    notifyListeners();
    try {
      await action();
      final response = await ApiService.instance.checkout.getPayment(orderId);
      _backendPayments[orderId] = BackendPayment.fromResponse(response);
    } catch (error) {
      _backendPaymentErrors[orderId] = error.toString().replaceFirst(
        'Exception: ',
        '',
      );
    } finally {
      _loadingBackendPayments.remove(orderId);
      notifyListeners();
    }
  }

  List<PaymentAttempt> attemptsFor(String orderId) =>
      List<PaymentAttempt>.unmodifiable(_attempts[orderId] ?? const []);

  PaymentAttempt? latestAttemptFor(String orderId) {
    final attempts = _attempts[orderId];
    return attempts == null || attempts.isEmpty ? null : attempts.last;
  }

  PaymentStatus statusFor(String orderId) =>
      latestAttemptFor(orderId)?.status ?? PaymentStatus.pending;

  DemoPaymentOrder? orderFor(String orderId) => _orders[orderId];

  void registerOrder(DemoPaymentOrder order) {
    final existing = _orders[order.id];
    if (existing == null) {
      _orders[order.id] = order;
      return;
    }
    final upgraded = DemoPaymentOrder(
      id: existing.id,
      service: existing.service,
      serviceCompleted: existing.serviceCompleted || order.serviceCompleted,
      amount: existing.amount != null && existing.amount! > 0
          ? existing.amount
          : (order.amount != null && order.amount! > 0 ? order.amount : null),
    );
    if (upgraded.serviceCompleted != existing.serviceCompleted ||
        upgraded.amount != existing.amount) {
      _orders[order.id] = upgraded;
    }
  }

  PaymentAttempt? beginAttempt(String orderId, PaymentMethod method) {
    final order = _orders[orderId];
    if (order == null || !order.canPay) return null;
    final latest = latestAttemptFor(orderId);
    if (latest?.status == PaymentStatus.paid ||
        latest?.status == PaymentStatus.processing ||
        latest?.status == PaymentStatus.pending) {
      return null;
    }

    _timers.remove(orderId)?.cancel();
    final now = _repository.now();
    final digital = method != PaymentMethod.cash;
    final attempt = PaymentAttempt(
      id: _repository.nextAttemptId(orderId),
      orderId: orderId,
      method: method,
      status: digital ? PaymentStatus.processing : PaymentStatus.pending,
      startedAt: now,
      expiresAt: digital ? now.add(_repository.digitalTimeout) : now,
    );
    (_attempts[orderId] ??= []).add(attempt);
    if (digital) {
      _timers[orderId] = Timer(_repository.digitalTimeout, () {
        _finishAttempt(orderId, attempt.id, PaymentStatus.expired);
      });
    }
    notifyListeners();
    return attempt;
  }

  bool simulateResult(String orderId, {required bool succeeded}) {
    final attempt = latestAttemptFor(orderId);
    if (attempt == null ||
        (attempt.status != PaymentStatus.processing &&
            attempt.status != PaymentStatus.pending)) {
      return false;
    }
    return _finishAttempt(
      orderId,
      attempt.id,
      succeeded ? PaymentStatus.paid : PaymentStatus.failed,
    );
  }

  bool cancelAttempt(String orderId) {
    final attempt = latestAttemptFor(orderId);
    if (attempt == null ||
        (attempt.status != PaymentStatus.processing &&
            attempt.status != PaymentStatus.pending)) {
      return false;
    }
    return _finishAttempt(orderId, attempt.id, PaymentStatus.cancelled);
  }

  bool expireAttemptNow(String orderId) {
    final attempt = latestAttemptFor(orderId);
    if (attempt == null || attempt.status != PaymentStatus.processing) {
      return false;
    }
    return _finishAttempt(orderId, attempt.id, PaymentStatus.expired);
  }

  void resetDemoPayment() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
    _orders.clear();
    _attempts.clear();
    notifyListeners();
  }

  bool _finishAttempt(String orderId, String attemptId, PaymentStatus status) {
    final attempts = _attempts[orderId];
    if (attempts == null || attempts.isEmpty || attempts.last.id != attemptId) {
      return false;
    }
    final current = attempts.last;
    if (current.status != PaymentStatus.processing &&
        current.status != PaymentStatus.pending) {
      return false;
    }
    attempts[attempts.length - 1] = current.copyWith(status: status);
    _timers.remove(orderId)?.cancel();
    notifyListeners();
    return true;
  }

  @override
  void dispose() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    super.dispose();
  }
}
