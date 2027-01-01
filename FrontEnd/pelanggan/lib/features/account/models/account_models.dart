import 'package:flutter/material.dart';

/// Data pengguna yang disimpan hanya di memori aplikasi DEMO.
class SavedAddress {
  const SavedAddress({
    required this.id,
    required this.label,
    required this.address,
    this.isFavorite = false,
    this.isDemo = true,
    this.latitude,
    this.longitude,
  });

  final String id;
  final String label;
  final String address;
  final bool isFavorite;
  final bool isDemo;
  final double? latitude;
  final double? longitude;

  SavedAddress copyWith({String? label, String? address, bool? isFavorite}) {
    return SavedAddress(
      id: id,
      label: label ?? this.label,
      address: address ?? this.address,
      isFavorite: isFavorite ?? this.isFavorite,
      isDemo: isDemo,
      latitude: latitude,
      longitude: longitude,
    );
  }
}

enum NotificationCategory { order, payment, promo, complaint, system }

extension NotificationCategoryX on NotificationCategory {
  String get label => switch (this) {
    NotificationCategory.order => 'Pesanan',
    NotificationCategory.payment => 'Pembayaran',
    NotificationCategory.promo => 'Promo',
    NotificationCategory.complaint => 'Pengaduan',
    NotificationCategory.system => 'Sistem',
  };

  IconData get icon => switch (this) {
    NotificationCategory.order => Icons.receipt_long_outlined,
    NotificationCategory.payment => Icons.payments_outlined,
    NotificationCategory.promo => Icons.local_offer_outlined,
    NotificationCategory.complaint => Icons.support_agent_outlined,
    NotificationCategory.system => Icons.info_outline,
  };
}

class CustomerNotification {
  const CustomerNotification({
    required this.id,
    required this.category,
    required this.title,
    required this.message,
    required this.createdAt,
    this.isRead = false,
    this.isDemo = true,
  });

  final String id;
  final NotificationCategory category;
  final String title;
  final String message;
  final DateTime createdAt;
  final bool isRead;
  final bool isDemo;

  CustomerNotification copyWith({bool? isRead}) {
    return CustomerNotification(
      id: id,
      category: category,
      title: title,
      message: message,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
      isDemo: isDemo,
    );
  }
}

enum ComplaintCategory { order, payment, driver, app, other }

extension ComplaintCategoryX on ComplaintCategory {
  String get label => switch (this) {
    ComplaintCategory.order => 'Pesanan',
    ComplaintCategory.payment => 'Pembayaran',
    ComplaintCategory.driver => 'Driver',
    ComplaintCategory.app => 'Aplikasi',
    ComplaintCategory.other => 'Lainnya',
  };

  String get id => switch (this) {
    ComplaintCategory.order => 'ORDER',
    ComplaintCategory.payment => 'PAYMENT',
    ComplaintCategory.driver => 'DRIVER',
    ComplaintCategory.app => 'APP',
    ComplaintCategory.other => 'OTHER',
  };

  static ComplaintCategory fromId(String? value) {
    for (final category in ComplaintCategory.values) {
      if (category.id == value?.toUpperCase()) return category;
    }
    return ComplaintCategory.other;
  }
}

enum ComplaintStatus { received, processing, resolved }

extension ComplaintStatusX on ComplaintStatus {
  String get label => switch (this) {
    ComplaintStatus.received => 'Diterima (Demo)',
    ComplaintStatus.processing => 'Diproses (Demo)',
    ComplaintStatus.resolved => 'Selesai (Demo)',
  };

  bool get isTerminal => this == ComplaintStatus.resolved;

  ComplaintStatus? get next => switch (this) {
    ComplaintStatus.received => ComplaintStatus.processing,
    ComplaintStatus.processing => ComplaintStatus.resolved,
    ComplaintStatus.resolved => null,
  };
}

class CustomerComplaint {
  const CustomerComplaint({
    required this.id,
    required this.category,
    required this.message,
    required this.status,
    required this.createdAt,
    this.orderId,
    this.isDemo = true,
  });

  final String id;
  final ComplaintCategory category;
  final String message;
  final ComplaintStatus status;
  final DateTime createdAt;
  final String? orderId;
  final bool isDemo;

  CustomerComplaint copyWith({ComplaintStatus? status}) {
    return CustomerComplaint(
      id: id,
      category: category,
      message: message,
      status: status ?? this.status,
      createdAt: createdAt,
      orderId: orderId,
      isDemo: isDemo,
    );
  }
}

class AccountPreferences {
  const AccountPreferences({
    this.orderUpdates = true,
    this.promoUpdates = false,
    this.complaintUpdates = true,
  });

  final bool orderUpdates;
  final bool promoUpdates;
  final bool complaintUpdates;

  AccountPreferences copyWith({
    bool? orderUpdates,
    bool? promoUpdates,
    bool? complaintUpdates,
  }) {
    return AccountPreferences(
      orderUpdates: orderUpdates ?? this.orderUpdates,
      promoUpdates: promoUpdates ?? this.promoUpdates,
      complaintUpdates: complaintUpdates ?? this.complaintUpdates,
    );
  }
}

class AccountValidation {
  const AccountValidation._();

  static String? addressLabel(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'Label alamat wajib diisi.';
    if (trimmed.length < 2) return 'Label alamat minimal 2 karakter.';
    return null;
  }

  static String? address(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'Alamat wajib diisi.';
    if (trimmed.length < 5) return 'Alamat minimal 5 karakter.';
    return null;
  }

  static String? complaintMessage(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'Isi pengaduan wajib diisi.';
    if (trimmed.length < 10) return 'Isi pengaduan minimal 10 karakter.';
    return null;
  }
}
