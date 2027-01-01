import 'package:flutter/material.dart';

import '../../../core/widgets/app_surfaces.dart';

String orderStatusLabel(Object? status) => switch (status?.toString()) {
  'CREATED' => 'Pesanan dibuat',
  'SEARCHING' => 'Mencari Driver',
  'ACCEPTED' || 'DRIVER_ASSIGNED' => 'Driver ditemukan',
  'MERCHANT_ACCEPTED' => 'Merchant menerima pesanan',
  'PREPARING' => 'Merchant sedang menyiapkan pesanan',
  'READY_FOR_PICKUP' => 'Pesanan siap dijemput',
  'DRIVER_EN_ROUTE' => 'Driver menuju lokasi jemput',
  'DRIVER_ARRIVED' => 'Driver tiba di titik jemput',
  'PICKED_UP' => 'Pesanan sudah dijemput',
  'IN_TRANSIT' => 'Pesanan sedang diantar',
  'DELIVERED' => 'Pesanan sudah diterima',
  'IN_TRIP' => 'Perjalanan berlangsung',
  'COMPLETED' => 'Perjalanan selesai',
  'CANCELLED' => 'Pesanan dibatalkan',
  'FAILED' => 'Pesanan tidak dapat dilanjutkan',
  _ => 'Status belum tersedia',
};

StatusTone orderStatusTone(Object? status) => switch (status?.toString()) {
  'COMPLETED' || 'DELIVERED' => StatusTone.success,
  'CANCELLED' || 'FAILED' => StatusTone.error,
  'CREATED' || 'SEARCHING' => StatusTone.warning,
  _ => StatusTone.info,
};

IconData orderServiceIcon(Object? code) => switch (code?.toString()) {
  'OJEK' => Icons.two_wheeler,
  'MOBIL' => Icons.directions_car_outlined,
  'FOOD' => Icons.restaurant_outlined,
  'DELIVERY' => Icons.local_shipping_outlined,
  _ => Icons.local_taxi_outlined,
};

String orderServiceLabel(Object? code) => switch (code?.toString()) {
  'OJEK' => 'Ojek',
  'MOBIL' => 'Mobil',
  'FOOD' => 'Makanan',
  'DELIVERY' => 'Kirim Barang',
  _ => code?.toString() ?? 'Layanan',
};

String formatOrderRupiah(Object? value, {String fallback = '-'}) {
  final amount = num.tryParse(value?.toString() ?? '')?.round();
  if (amount == null) return fallback;
  final digits = amount.toString();
  final groups = <String>[];
  for (var end = digits.length; end > 0; end -= 3) {
    final start = (end - 3).clamp(0, end);
    groups.insert(0, digits.substring(start, end));
  }
  return 'Rp ${groups.join('.')}';
}
