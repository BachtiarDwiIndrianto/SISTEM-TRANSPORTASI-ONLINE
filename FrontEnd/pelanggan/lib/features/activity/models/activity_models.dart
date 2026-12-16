import 'package:flutter/material.dart';

import '../../../core/router/customer_routes.dart';
import '../../payment/models/payment_models.dart';

/// Four official Customer services that can appear in Aktivitas.
enum ActivityService { ojek, mobil, food, delivery }

extension ActivityServiceX on ActivityService {
  String get id => switch (this) {
    ActivityService.ojek => 'OJEK',
    ActivityService.mobil => 'MOBIL',
    ActivityService.food => 'FOOD',
    ActivityService.delivery => 'DELIVERY',
  };

  String get label => switch (this) {
    ActivityService.ojek => 'Ojek',
    ActivityService.mobil => 'Mobil',
    ActivityService.food => 'Makanan',
    ActivityService.delivery => 'Kirim Barang',
  };

  String get shortLabel => switch (this) {
    ActivityService.ojek => 'Ojek',
    ActivityService.mobil => 'Mobil',
    ActivityService.food => 'Makanan',
    ActivityService.delivery => 'Kirim',
  };

  IconData get icon => switch (this) {
    ActivityService.ojek => Icons.two_wheeler,
    ActivityService.mobil => Icons.directions_car_outlined,
    ActivityService.food => Icons.restaurant_outlined,
    ActivityService.delivery => Icons.local_shipping_outlined,
  };
}

/// Coarse grouping used by the Pesanan and Transaksi tabs. Detailed labels keep
/// the service-specific demo text from the owning controller.
enum ActivityStateGroup { active, completed, cancelled, failed }

extension ActivityStateGroupX on ActivityStateGroup {
  String get label => switch (this) {
    ActivityStateGroup.active => 'Aktif',
    ActivityStateGroup.completed => 'Selesai',
    ActivityStateGroup.cancelled => 'Dibatalkan',
    ActivityStateGroup.failed => 'Gagal',
  };
}

enum ActivityStatusFilter { all, active, completed, cancelled }

extension ActivityStatusFilterX on ActivityStatusFilter {
  String get label => switch (this) {
    ActivityStatusFilter.all => 'Semua',
    ActivityStatusFilter.active => 'Aktif',
    ActivityStatusFilter.completed => 'Selesai',
    ActivityStatusFilter.cancelled => 'Dibatalkan',
  };
}

/// Read-only projection of an existing demo order. The owning controller stays
/// the source of truth; Aktivitas never mutates an order.
class ActivityEntry {
  const ActivityEntry({
    required this.orderId,
    required this.service,
    required this.title,
    required this.subtitle,
    required this.statusLabel,
    required this.stateGroup,
    required this.createdAt,
    this.amount,
    this.paymentLabel,
    this.paymentStatus,
    this.trackingRoute,
  });

  final String orderId;
  final ActivityService service;
  final String title;
  final String subtitle;
  final String statusLabel;
  final ActivityStateGroup stateGroup;
  final DateTime createdAt;

  /// Demo amount only. Null means the service has no agreed tariff yet (Kirim).
  final int? amount;
  final String? paymentLabel;
  final PaymentStatus? paymentStatus;
  final String? trackingRoute;

  bool get isTransaction =>
      stateGroup == ActivityStateGroup.completed &&
      amount != null &&
      paymentStatus == PaymentStatus.paid;

  String get detailRoute => '${CustomerRoutes.activity}/$orderId';

  String get formattedDate => formatActivityDate(createdAt);

  String get displayTitle => '${service.shortLabel} · $formattedDate';
}

List<ActivityEntry> filterActivityEntries(
  List<ActivityEntry> entries, {
  ActivityService? service,
  ActivityStatusFilter status = ActivityStatusFilter.all,
}) {
  return entries
      .where((entry) {
        if (service != null && entry.service != service) return false;
        return switch (status) {
          ActivityStatusFilter.all => true,
          ActivityStatusFilter.active =>
            entry.stateGroup == ActivityStateGroup.active,
          ActivityStatusFilter.completed =>
            entry.stateGroup == ActivityStateGroup.completed,
          ActivityStatusFilter.cancelled =>
            entry.stateGroup == ActivityStateGroup.cancelled ||
                entry.stateGroup == ActivityStateGroup.failed,
        };
      })
      .toList(growable: false);
}

class ActivityDetailRow {
  const ActivityDetailRow({required this.label, required this.value});

  final String label;
  final String value;
}

class ActivityAmountRow {
  const ActivityAmountRow({
    required this.label,
    required this.amount,
    this.isDiscount = false,
    this.isTotal = false,
  });

  final String label;
  final int amount;
  final bool isDiscount;
  final bool isTotal;

  String get formattedAmount {
    if (isDiscount) return '-${formatActivityRupiah(amount)}';
    return formatActivityRupiah(amount);
  }
}

/// Service-neutral detail model so one screen can render any of the four
/// existing demo order types.
class ActivityDetail {
  const ActivityDetail({
    required this.entry,
    required this.infoRows,
    this.amountRows = const [],
    this.totalLabel,
    this.totalAmount,
    this.note,
    this.paymentMethodLabel,
    this.paymentStatusLabel,
    this.canOpenPayment = false,
  });

  final ActivityEntry entry;
  final List<ActivityDetailRow> infoRows;
  final List<ActivityAmountRow> amountRows;
  final String? totalLabel;
  final int? totalAmount;
  final String? note;
  final String? paymentMethodLabel;
  final String? paymentStatusLabel;
  final bool canOpenPayment;
}

const List<String> _indonesianMonths = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

String formatActivityDate(DateTime value) {
  return '${value.day} ${_indonesianMonths[value.month - 1]} ${value.year}';
}

String formatActivityDateTime(DateTime value) {
  String two(int number) => number.toString().padLeft(2, '0');
  return '${formatActivityDate(value)} · ${two(value.hour)}:'
      '${two(value.minute)}';
}

String formatActivityRupiah(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var index = 0; index < digits.length; index++) {
    final remaining = digits.length - index;
    if (index > 0 && remaining % 3 == 0) buffer.write('.');
    buffer.write(digits[index]);
  }
  return 'Rp${value < 0 ? '-' : ''}$buffer';
}
