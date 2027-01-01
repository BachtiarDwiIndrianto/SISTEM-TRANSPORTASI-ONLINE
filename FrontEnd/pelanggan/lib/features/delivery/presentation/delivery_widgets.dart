import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../models/delivery_models.dart';

class DeliveryOrderTimeline extends StatelessWidget {
  const DeliveryOrderTimeline({super.key, required this.status});

  final DeliveryOrderStatus status;

  static const _steps = [
    'Pesanan dibuat (Demo)',
    'Kurir demo ditugaskan',
    'Paket dijemput (Demo)',
    'Paket dalam perjalanan (Demo)',
    'Tiba di tujuan (Demo)',
  ];

  @override
  Widget build(BuildContext context) {
    final current = status.index;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Progres Kiriman', style: AppTypography.titleMd),
              StatusBadge(
                label: status.label,
                icon: Icons.timeline,
                tone: status.isTerminal ? StatusTone.success : StatusTone.info,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < _steps.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i == _steps.length - 1 ? 0 : AppSpacing.sm,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i < current
                          ? AppColors.success
                          : i == current
                          ? AppColors.navyPrimary
                          : AppColors.warmWell,
                      shape: BoxShape.circle,
                    ),
                    child: i < current
                        ? const Icon(
                            Icons.check,
                            size: 13,
                            color: AppColors.onPrimary,
                          )
                        : Text(
                            '${i + 1}',
                            style: AppTypography.labelMd.copyWith(
                              color: i == current
                                  ? AppColors.onPrimary
                                  : AppColors.charcoalMuted,
                              fontSize: 11,
                            ),
                          ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Text(
                        _steps[i],
                        style: AppTypography.bodySmall.copyWith(
                          color: i <= current
                              ? AppColors.charcoal
                              : AppColors.charcoalMuted,
                          fontWeight: i == current
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Status kurir dan waktu nyata masih NEEDS CLARIFICATION. Urutan '
            'ini hanya simulasi lokal dan bukan bukti pengiriman nyata.',
            style: AppTypography.bodySmall.copyWith(color: AppColors.warning),
          ),
        ],
      ),
    );
  }
}

class DeliveryOrderReference extends StatelessWidget {
  const DeliveryOrderReference({super.key, required this.order});

  final DeliveryOrder order;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: [
        const StatusBadge(
          label: 'Kirim Barang',
          icon: Icons.local_shipping_outlined,
          tone: StatusTone.info,
        ),
        StatusBadge(
          label: 'ID ${order.id}',
          icon: Icons.tag,
          tone: StatusTone.neutral,
        ),
      ],
    );
  }
}

class DeliveryDetailsCard extends StatelessWidget {
  const DeliveryDetailsCard({
    super.key,
    required this.order,
    this.isDemo = true,
  });

  final DeliveryOrder order;
  final bool isDemo;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isDemo ? 'Detail kiriman demo' : 'Detail kiriman',
            style: AppTypography.titleMd,
          ),
          const SizedBox(height: AppSpacing.md),
          _DeliveryValue(
            icon: Icons.my_location,
            label: isDemo ? 'Titik jemput (Demo)' : 'Titik jemput',
            value: order.pickupAddress,
          ),
          const SizedBox(height: AppSpacing.md),
          _DeliveryValue(
            icon: Icons.place_outlined,
            label: isDemo ? 'Tujuan (Demo)' : 'Tujuan',
            value: order.destinationAddress,
          ),
          const SizedBox(height: AppSpacing.md),
          _DeliveryValue(
            icon: Icons.person_outline,
            label: isDemo ? 'Penerima (Demo)' : 'Penerima',
            value: order.recipientName,
          ),
          const SizedBox(height: AppSpacing.md),
          _DeliveryValue(
            icon: Icons.call_outlined,
            label: 'Kontak penerima',
            value: order.recipientPhone,
          ),
          const SizedBox(height: AppSpacing.md),
          _DeliveryValue(
            icon: Icons.inventory_2_outlined,
            label: 'Detail barang',
            value: order.packageDescription,
          ),
        ],
      ),
    );
  }
}

class _DeliveryValue extends StatelessWidget {
  const _DeliveryValue({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.navyPrimary),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTypography.labelMd.copyWith(
                  color: AppColors.charcoalMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(value, style: AppTypography.titleSm),
            ],
          ),
        ),
      ],
    );
  }
}

/// Demo handover evidence card. It shows a recipient name, a mock photo slot,
/// a handover status, and a local timestamp. Nothing here proves a real
/// handover.
class DeliveryHandoverCard extends StatelessWidget {
  const DeliveryHandoverCard({
    super.key,
    required this.order,
    required this.isRecording,
    required this.onRecord,
  });

  final DeliveryOrder order;
  final bool isRecording;
  final VoidCallback? onRecord;

  @override
  Widget build(BuildContext context) {
    final handover = order.handover;
    final canRecord =
        order.status == DeliveryOrderStatus.arrived && handover == null;

    return AppCard(
      backgroundColor: AppColors.warmWell,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Bukti Serah Terima (Demo)', style: AppTypography.titleMd),
              StatusBadge(
                label: order.handoverStatus.label,
                icon: handover == null
                    ? Icons.hourglass_empty
                    : Icons.verified_outlined,
                tone: handover == null
                    ? StatusTone.warning
                    : StatusTone.success,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _DeliveryValue(
            icon: Icons.person_outline,
            label: 'Nama penerima (Demo)',
            value: handover?.recipientName ?? order.recipientName,
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xl,
            ),
            decoration: BoxDecoration(
              color: AppColors.warmSurface,
              borderRadius: AppRadius.inputBorder,
              border: Border.all(color: AppColors.warmBorder),
            ),
            child: Column(
              children: [
                const Icon(
                  deliveryPhotoPlaceholderIcon,
                  size: 32,
                  color: AppColors.charcoalMuted,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  handover?.photoLabel ??
                      'Belum ada foto. Slot ini hanya placeholder lokal.',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.charcoalMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Tidak ada kamera, unggah, atau penyimpanan berkas.',
                  textAlign: TextAlign.center,
                  style: AppTypography.labelMd.copyWith(
                    color: AppColors.warning,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _DeliveryValue(
            icon: Icons.schedule,
            label: 'Waktu bukti (Demo)',
            value: handover?.formattedRecordedAt ?? 'Belum dicatat',
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Bukti ini hanya artefak simulasi. Aplikasi tidak mengklaim barang '
            'sudah benar-benar diterima oleh penerima.',
            style: AppTypography.bodySmall.copyWith(color: AppColors.warning),
          ),
          if (canRecord) ...[
            const SizedBox(height: AppSpacing.md),
            AppSecondaryButton(
              key: const Key('delivery_record_handover'),
              label: 'Catat Bukti Serah Terima (Demo)',
              icon: Icons.add_a_photo_outlined,
              onPressed: isRecording ? null : onRecord,
            ),
          ] else if (order.status != DeliveryOrderStatus.arrived) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              'Bukti demo hanya dapat dicatat setelah status tiba di tujuan.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.charcoalMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
