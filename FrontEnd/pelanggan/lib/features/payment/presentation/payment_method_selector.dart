import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

/// Metode pembayaran digital dan Tunai yang dipakai bersama oleh Ojek, Mobil,
/// Makanan, dan Kirim. QRIS Midtrans memakai sandbox; QRIS dan E-Wallet lain
/// memakai adapter mock lokal yang aktif lewat flag server.
class PaymentMethodSelector extends StatelessWidget {
  const PaymentMethodSelector({
    super.key,
    required this.value,
    required this.onChanged,
    this.keyPrefix = 'payment_method',
    this.enabled = true,
  });

  static const List<String> options = ['MIDTRANS', 'QRIS', 'EWALLET', 'CASH'];

  final String value;
  final ValueChanged<String> onChanged;
  final String keyPrefix;
  final bool enabled;

  String _optionKey(String method) => switch (method) {
    'MIDTRANS' => '${keyPrefix}_qris',
    'QRIS' => '${keyPrefix}_qris_local',
    'EWALLET' => '${keyPrefix}_ewallet',
    _ => '${keyPrefix}_cash',
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Metode pembayaran', style: AppTypography.titleSm),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'QRIS Midtrans memakai sandbox. QRIS dan E-Wallet simulasi memakai '
          'mock lokal. Pembayaran dimulai setelah layanan selesai; setiap '
          'percobaan berlaku 5 menit, maksimal 3 kali.',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.charcoalMuted,
          ),
        ),
        RadioGroup<String>(
          groupValue: value,
          onChanged: (selected) {
            if (enabled && selected != null) onChanged(selected);
          },
          child: Column(
            children: [
              RadioListTile<String>(
                key: Key(_optionKey('MIDTRANS')),
                contentPadding: EdgeInsets.zero,
                value: 'MIDTRANS',
                title: const Text('QRIS melalui Midtrans (sandbox)'),
                subtitle: const Text('Mulai setelah layanan selesai'),
              ),
              RadioListTile<String>(
                key: Key(_optionKey('QRIS')),
                contentPadding: EdgeInsets.zero,
                value: 'QRIS',
                title: const Text('QRIS simulasi (mock lokal)'),
                subtitle: const Text('Mulai setelah layanan selesai'),
              ),
              RadioListTile<String>(
                key: Key(_optionKey('EWALLET')),
                contentPadding: EdgeInsets.zero,
                value: 'EWALLET',
                title: const Text('E-Wallet simulasi'),
                subtitle: const Text('Mulai setelah layanan selesai'),
              ),
              RadioListTile<String>(
                key: Key(_optionKey('CASH')),
                contentPadding: EdgeInsets.zero,
                value: 'CASH',
                title: const Text('Tunai'),
                subtitle: const Text('Dibayar setelah layanan selesai'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
