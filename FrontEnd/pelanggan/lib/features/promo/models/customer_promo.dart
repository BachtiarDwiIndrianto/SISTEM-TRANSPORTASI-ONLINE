class CustomerPromo {
  const CustomerPromo({
    required this.id,
    required this.code,
    required this.title,
    required this.terms,
    required this.discountType,
    required this.discountValue,
    required this.minimumOrder,
    required this.serviceCodes,
    required this.startsAt,
    required this.endsAt,
    required this.remainingUses,
  });

  final String id;
  final String code;
  final String title;
  final String terms;
  final String discountType;
  final int discountValue;
  final int minimumOrder;
  final List<String> serviceCodes;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final int? remainingUses;

  factory CustomerPromo.fromJson(Map<String, Object?> json) {
    final services = json['serviceCodes'];
    return CustomerPromo(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      terms: json['terms']?.toString() ?? '',
      discountType: json['discountType']?.toString() ?? 'DISCOUNT',
      discountValue: (json['discountValue'] as num?)?.round() ?? 0,
      minimumOrder: (json['minimumOrder'] as num?)?.round() ?? 0,
      serviceCodes: services is List
          ? services
                .map((service) => service.toString())
                .toList(growable: false)
          : const [],
      startsAt: DateTime.tryParse(json['startsAt']?.toString() ?? ''),
      endsAt: DateTime.tryParse(json['endsAt']?.toString() ?? ''),
      remainingUses: (json['remainingUses'] as num?)?.toInt(),
    );
  }
}
