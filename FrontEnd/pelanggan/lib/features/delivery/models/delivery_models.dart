import 'package:flutter/material.dart';

/// Local demo lifecycle for a Kirim Barang order. Courier matching, pickup, and
/// handover rules are CR001-TBD, so every label is explicitly a simulation and
/// never claims that goods were truly delivered or received.
enum DeliveryOrderStatus {
  submitted,
  courierAssigned,
  pickedUp,
  onTheWay,
  arrived;

  String get label => switch (this) {
    DeliveryOrderStatus.submitted => 'Pesanan dibuat (Demo)',
    DeliveryOrderStatus.courierAssigned => 'Kurir demo ditugaskan',
    DeliveryOrderStatus.pickedUp => 'Paket dijemput (Demo)',
    DeliveryOrderStatus.onTheWay => 'Paket dalam perjalanan (Demo)',
    DeliveryOrderStatus.arrived => 'Tiba di tujuan (Demo)',
  };

  bool get isTerminal => this == DeliveryOrderStatus.arrived;

  DeliveryOrderStatus? get next => switch (this) {
    DeliveryOrderStatus.submitted => DeliveryOrderStatus.courierAssigned,
    DeliveryOrderStatus.courierAssigned => DeliveryOrderStatus.pickedUp,
    DeliveryOrderStatus.pickedUp => DeliveryOrderStatus.onTheWay,
    DeliveryOrderStatus.onTheWay => DeliveryOrderStatus.arrived,
    DeliveryOrderStatus.arrived => null,
  };
}

/// Handover evidence is a local demo artifact. It is not proof that the
/// package reached the recipient in the real world.
enum DeliveryHandoverStatus {
  notRecorded,
  recordedDemo;

  String get label => switch (this) {
    DeliveryHandoverStatus.notRecorded => 'Belum ada bukti demo',
    DeliveryHandoverStatus.recordedDemo => 'Bukti demo tercatat',
  };
}

class DeliveryDraft {
  const DeliveryDraft({
    this.pickupAddress = '',
    this.destinationAddress = '',
    this.recipientName = '',
    this.recipientPhone = '',
    this.packageDescription = '',
  });

  final String pickupAddress;
  final String destinationAddress;
  final String recipientName;
  final String recipientPhone;
  final String packageDescription;

  bool get isValid => DeliveryValidation.firstError(this) == null;

  DeliveryDraft copyWith({
    String? pickupAddress,
    String? destinationAddress,
    String? recipientName,
    String? recipientPhone,
    String? packageDescription,
  }) {
    return DeliveryDraft(
      pickupAddress: pickupAddress ?? this.pickupAddress,
      destinationAddress: destinationAddress ?? this.destinationAddress,
      recipientName: recipientName ?? this.recipientName,
      recipientPhone: recipientPhone ?? this.recipientPhone,
      packageDescription: packageDescription ?? this.packageDescription,
    );
  }
}

class DeliveryRecipient {
  const DeliveryRecipient({required this.name, required this.phone});

  final String name;
  final String phone;
}

class DeliveryPackage {
  const DeliveryPackage({required this.description});

  final String description;
}

/// Local demo proof of handover. The photo is a placeholder label only; no
/// camera, storage, upload, or third-party service is used.
class DeliveryHandover {
  const DeliveryHandover({
    required this.recipientName,
    required this.photoLabel,
    required this.status,
    required this.recordedAt,
  });

  final String recipientName;
  final String photoLabel;
  final DeliveryHandoverStatus status;
  final DateTime recordedAt;

  String get formattedRecordedAt {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(recordedAt.day)}/${two(recordedAt.month)}/'
        '${recordedAt.year} ${two(recordedAt.hour)}:'
        '${two(recordedAt.minute)}';
  }
}

typedef DeliveryProof = DeliveryHandover;

class DeliveryOrder {
  const DeliveryOrder({
    required this.id,
    required this.pickupAddress,
    required this.destinationAddress,
    required this.recipientName,
    required this.recipientPhone,
    required this.packageDescription,
    required this.status,
    required this.createdAt,
    this.handover,
  });

  final String id;
  final String pickupAddress;
  final String destinationAddress;
  final String recipientName;
  final String recipientPhone;
  final String packageDescription;
  final DeliveryOrderStatus status;
  final DateTime createdAt;
  final DeliveryHandover? handover;

  DeliveryRecipient get recipient =>
      DeliveryRecipient(name: recipientName, phone: recipientPhone);

  DeliveryPackage get package =>
      DeliveryPackage(description: packageDescription);

  DeliveryProof? get proof => handover;

  DeliveryHandoverStatus get handoverStatus =>
      handover?.status ?? DeliveryHandoverStatus.notRecorded;

  DeliveryOrder copyWith({
    DeliveryOrderStatus? status,
    DeliveryHandover? handover,
  }) {
    return DeliveryOrder(
      id: id,
      pickupAddress: pickupAddress,
      destinationAddress: destinationAddress,
      recipientName: recipientName,
      recipientPhone: recipientPhone,
      packageDescription: packageDescription,
      status: status ?? this.status,
      createdAt: createdAt,
      handover: handover ?? this.handover,
    );
  }
}

class DeliveryValidation {
  const DeliveryValidation._();

  static String? pickupAddress(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'Alamat jemput wajib diisi.';
    if (trimmed.length < 5) return 'Alamat jemput minimal 5 karakter.';
    return null;
  }

  static String? destinationAddress(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'Alamat tujuan wajib diisi.';
    if (trimmed.length < 5) return 'Alamat tujuan minimal 5 karakter.';
    return null;
  }

  static String? recipientName(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'Nama penerima wajib diisi.';
    if (trimmed.length < 2) return 'Nama penerima minimal 2 karakter.';
    return null;
  }

  static String? recipientPhone(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'Nomor kontak penerima wajib diisi.';
    final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 9 || digits.length > 15) {
      return 'Nomor kontak harus 9-15 digit angka.';
    }
    return null;
  }

  static String? packageDescription(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'Detail barang wajib diisi.';
    if (trimmed.length < 5) return 'Detail barang minimal 5 karakter.';
    return null;
  }

  static String? firstError(DeliveryDraft draft) {
    return pickupAddress(draft.pickupAddress) ??
        destinationAddress(draft.destinationAddress) ??
        sameLocations(draft.pickupAddress, draft.destinationAddress) ??
        recipientName(draft.recipientName) ??
        recipientPhone(draft.recipientPhone) ??
        packageDescription(draft.packageDescription);
  }

  static String? sameLocations(String pickup, String destination) {
    if (pickup.trim().toLowerCase() == destination.trim().toLowerCase() &&
        pickup.trim().isNotEmpty) {
      return 'Alamat jemput dan tujuan harus berbeda.';
    }
    return null;
  }
}

/// Placeholder icon for the mock handover photo slot.
const IconData deliveryPhotoPlaceholderIcon = Icons.photo_camera_outlined;
