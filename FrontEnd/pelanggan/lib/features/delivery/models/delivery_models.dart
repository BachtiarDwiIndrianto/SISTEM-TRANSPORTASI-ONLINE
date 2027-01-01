import 'package:flutter/material.dart';

/// Local demo lifecycle for a Kirim Barang order. Every label is explicitly a
/// simulation and never claims that goods were truly delivered or received.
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
    this.weightKg = '',
    this.lengthCm = '',
    this.widthCm = '',
    this.heightCm = '',
    this.pickupLatitude,
    this.pickupLongitude,
    this.destinationLatitude,
    this.destinationLongitude,
  });

  final String pickupAddress;
  final String destinationAddress;
  final String recipientName;
  final String recipientPhone;
  final String packageDescription;
  final String weightKg;
  final String lengthCm;
  final String widthCm;
  final String heightCm;
  final double? pickupLatitude;
  final double? pickupLongitude;
  final double? destinationLatitude;
  final double? destinationLongitude;

  bool get isValid => DeliveryValidation.firstError(this) == null;

  DeliveryDraft copyWith({
    String? pickupAddress,
    String? destinationAddress,
    String? recipientName,
    String? recipientPhone,
    String? packageDescription,
    String? weightKg,
    String? lengthCm,
    String? widthCm,
    String? heightCm,
    double? pickupLatitude,
    double? pickupLongitude,
    double? destinationLatitude,
    double? destinationLongitude,
    bool clearPickupLocation = false,
    bool clearDestinationLocation = false,
  }) {
    return DeliveryDraft(
      pickupAddress: pickupAddress ?? this.pickupAddress,
      destinationAddress: destinationAddress ?? this.destinationAddress,
      recipientName: recipientName ?? this.recipientName,
      recipientPhone: recipientPhone ?? this.recipientPhone,
      packageDescription: packageDescription ?? this.packageDescription,
      weightKg: weightKg ?? this.weightKg,
      lengthCm: lengthCm ?? this.lengthCm,
      widthCm: widthCm ?? this.widthCm,
      heightCm: heightCm ?? this.heightCm,
      pickupLatitude: clearPickupLocation ? null : pickupLatitude ?? this.pickupLatitude,
      pickupLongitude: clearPickupLocation ? null : pickupLongitude ?? this.pickupLongitude,
      destinationLatitude: clearDestinationLocation ? null : destinationLatitude ?? this.destinationLatitude,
      destinationLongitude: clearDestinationLocation ? null : destinationLongitude ?? this.destinationLongitude,
    );
  }
}

class DeliveryRecipient {
  const DeliveryRecipient({required this.name, required this.phone});

  final String name;
  final String phone;
}

class DeliveryPackage {
  const DeliveryPackage({
    required this.description,
    this.weightKg = '',
    this.lengthCm = '',
    this.widthCm = '',
    this.heightCm = '',
  });

  final String description;
  final String weightKg;
  final String lengthCm;
  final String widthCm;
  final String heightCm;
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
    this.weightKg = '',
    this.lengthCm = '',
    this.widthCm = '',
    this.heightCm = '',
    this.handover,
    this.deliveryFee,
    this.isBackend = false,
    this.backendStatus = '',
    this.publicId,
    this.paymentStatus,
    this.paymentUrl,
  });

  final String id;
  final String pickupAddress;
  final String destinationAddress;
  final String recipientName;
  final String recipientPhone;
  final String packageDescription;
  final String weightKg;
  final String lengthCm;
  final String widthCm;
  final String heightCm;
  final DeliveryOrderStatus status;
  final DateTime createdAt;
  final DeliveryHandover? handover;
  final int? deliveryFee;
  final bool isBackend;
  final String backendStatus;
  final String? publicId;
  final String? paymentStatus;
  final String? paymentUrl;

  DeliveryRecipient get recipient =>
      DeliveryRecipient(name: recipientName, phone: recipientPhone);

  DeliveryPackage get package => DeliveryPackage(
    description: packageDescription,
    weightKg: weightKg,
    lengthCm: lengthCm,
    widthCm: widthCm,
    heightCm: heightCm,
  );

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
      weightKg: weightKg,
      lengthCm: lengthCm,
      widthCm: widthCm,
      heightCm: heightCm,
      handover: handover ?? this.handover,
      deliveryFee: deliveryFee,
      isBackend: isBackend,
      backendStatus: backendStatus,
      publicId: publicId,
      paymentStatus: paymentStatus,
      paymentUrl: paymentUrl,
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

  static String? packageWeight(String value) {
    final weight = double.tryParse(value.trim().replaceAll(',', '.'));
    if (weight == null || weight <= 0) {
      return 'Berat paket wajib lebih dari 0 kg.';
    }
    if (weight > 5) return 'Batas berat pilot 5 kg.';
    return null;
  }

  static String? packageDimensions(String length, String width, String height) {
    final values = [length, width, height]
        .map((value) => double.tryParse(value.trim().replaceAll(',', '.')))
        .toList();
    if (values.any((value) => value == null || value <= 0)) {
      return 'Panjang, lebar, dan tinggi paket wajib diisi.';
    }
    final sorted = values.cast<double>()..sort((a, b) => b.compareTo(a));
    if (sorted[0] > 40 || sorted[1] > 30 || sorted[2] > 30) {
      return 'Batas dimensi paket 40 × 30 × 30 cm.';
    }
    return null;
  }

  static String? firstError(DeliveryDraft draft) {
    return pickupAddress(draft.pickupAddress) ??
        destinationAddress(draft.destinationAddress) ??
        sameLocations(draft.pickupAddress, draft.destinationAddress) ??
        recipientName(draft.recipientName) ??
        recipientPhone(draft.recipientPhone) ??
        packageDescription(draft.packageDescription) ??
        packageWeight(draft.weightKg) ??
        packageDimensions(draft.lengthCm, draft.widthCm, draft.heightCm);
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
