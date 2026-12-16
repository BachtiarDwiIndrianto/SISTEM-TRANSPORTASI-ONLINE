import '../../payment/models/payment_models.dart';

class DemoPromo {
  const DemoPromo({
    required this.id,
    required this.code,
    required this.title,
    required this.description,
    required this.services,
    required this.discountPercent,
    required this.maximumDiscount,
    required this.validFrom,
    required this.validUntil,
    this.minimumSubtotal,
  });

  final String id;
  final String code;
  final String title;
  final String description;
  final Set<PaymentService> services;
  final int discountPercent;
  final int maximumDiscount;
  final int? minimumSubtotal;
  final DateTime validFrom;
  final DateTime validUntil;

  String get formattedMaximum => _rupiah(maximumDiscount);
}

class PromoQuote {
  const PromoQuote({
    required this.promo,
    required this.subtotal,
    required this.discount,
  });

  final DemoPromo promo;
  final int subtotal;
  final int discount;
  int get total => subtotal - discount;
}

class PromoValidationResult {
  const PromoValidationResult({this.promo, this.error});

  final DemoPromo? promo;
  final String? error;
  bool get isValid => promo != null && error == null;
}

String _rupiah(int amount) {
  final digits = amount.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return 'Rp$buffer';
}
