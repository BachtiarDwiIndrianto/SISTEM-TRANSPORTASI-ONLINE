import 'package:flutter/foundation.dart';

import '../../payment/models/payment_models.dart';
import '../data/demo_promo_repository.dart';
import '../models/promo_models.dart';

class PromoController extends ChangeNotifier {
  PromoController({DemoPromoRepository? repository})
    : _repository = repository ?? LocalDemoPromoRepository();

  final DemoPromoRepository _repository;
  final Map<String, PromoQuote> _applied = {};
  String? lastError;

  List<DemoPromo> get promos => List.unmodifiable(_repository.promos);
  PromoQuote? quoteFor(String orderId) => _applied[orderId];

  PromoQuote? quote({
    required String code,
    required PaymentService service,
    required int subtotal,
    required DateTime at,
  }) {
    final validation = validate(
      code: code,
      service: service,
      subtotal: subtotal,
      at: at,
    );
    lastError = validation.error;
    final promo = validation.promo;
    if (promo == null) return null;
    final discount = (subtotal * promo.discountPercent ~/ 100)
        .clamp(0, promo.maximumDiscount)
        .clamp(0, subtotal)
        .toInt();
    return PromoQuote(promo: promo, subtotal: subtotal, discount: discount);
  }

  PromoValidationResult validate({
    required String code,
    required PaymentService service,
    required int subtotal,
    required DateTime at,
  }) {
    final normalized = code.trim().toUpperCase();
    DemoPromo? promo;
    for (final candidate in _repository.promos) {
      if (candidate.code == normalized) promo = candidate;
    }
    if (promo == null) {
      return const PromoValidationResult(
        error: 'Kode promo demo tidak ditemukan.',
      );
    }
    if (at.isBefore(promo.validFrom) || !at.isBefore(promo.validUntil)) {
      return const PromoValidationResult(
        error: 'Periode promo demo berakhir atau belum dimulai.',
      );
    }
    if (!promo.services.contains(service)) {
      return const PromoValidationResult(
        error: 'Promo demo tidak mencakup layanan ini.',
      );
    }
    if (promo.minimumSubtotal != null && subtotal < promo.minimumSubtotal!) {
      return const PromoValidationResult(
        error: 'Subtotal belum memenuhi minimum promo demo.',
      );
    }
    if (subtotal <= 0) {
      return const PromoValidationResult(
        error: 'Subtotal demo belum dapat dihitung.',
      );
    }
    return PromoValidationResult(promo: promo);
  }

  PromoQuote? apply({
    required String orderId,
    required String code,
    required PaymentService service,
    required int subtotal,
    required DateTime at,
  }) {
    if (_applied.containsKey(orderId)) return null;
    final result = validate(
      code: code,
      service: service,
      subtotal: subtotal,
      at: at,
    );
    final promo = result.promo;
    if (promo == null) return null;
    final quote = this.quote(
      code: code,
      service: service,
      subtotal: subtotal,
      at: at,
    );
    if (quote == null) return null;
    _applied[orderId] = quote;
    notifyListeners();
    return quote;
  }

  bool remove(String orderId) {
    final removed = _applied.remove(orderId) != null;
    if (removed) notifyListeners();
    return removed;
  }

  void resetDemoPromo() {
    _applied.clear();
    lastError = null;
    notifyListeners();
  }
}
