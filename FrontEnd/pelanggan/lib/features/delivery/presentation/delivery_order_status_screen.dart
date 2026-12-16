import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/customer_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_states.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../common/flow_screen_shell.dart';
import '../models/delivery_models.dart';
import '../state/delivery_scope.dart';
import 'delivery_widgets.dart';

/// Screen 23: Pelanggan Kirim Status Antar (CUS-23).
class DeliveryOrderStatusScreen extends StatelessWidget {
  const DeliveryOrderStatusScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final delivery = DeliveryScope.of(context);
    final order = delivery.getOrder(orderId);

    if (order == null) {
      return FlowScreenShell(
        spec: CustomerRoutes.inventory[22],
        headline: 'Status Antar',
        child: EmptyStateView(
          title: 'Pesanan kirim demo tidak ditemukan',
          description:
              'ID kiriman ini tidak ada di memori demo. Pesanan tidak '
              'disimpan permanen setelah aplikasi dimuat ulang.',
          icon: Icons.local_shipping_outlined,
          actionLabel: 'Buat Kiriman Demo',
          onAction: () => context.go(CustomerRoutes.deliveryCreate),
        ),
      );
    }

    final canAdvance = order.status.next != null;
    final canRecord =
        order.status == DeliveryOrderStatus.arrived && order.handover == null;
    final hasHandover = order.handover != null;

    return FlowScreenShell(
      spec: CustomerRoutes.inventory[22],
      headline: 'Status Antar',
      subtitle:
          'Simulasi status kurir dan bukti serah terima lokal. Tidak ada '
          'pelacakan GPS, kurir, atau penerima nyata.',
      bottomBar: AppPrimaryButton(
        key: const Key('delivery_status_action'),
        label: canAdvance
            ? 'Simulasikan Status Berikutnya'
            : canRecord
            ? 'Catat Bukti Serah Terima (Demo)'
            : 'Bukti Demo Tercatat',
        icon: canAdvance
            ? Icons.skip_next
            : canRecord
            ? Icons.add_a_photo_outlined
            : Icons.check_circle_outline,
        onPressed: canAdvance
            ? () => delivery.advanceOrder(order.id)
            : canRecord
            ? () => delivery.recordHandover(order.id)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DeliveryOrderReference(order: order),
          const SizedBox(height: AppSpacing.md),
          DeliveryOrderTimeline(status: order.status),
          const SizedBox(height: AppSpacing.md),
          DeliveryDetailsCard(order: order),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pembayaran', style: AppTypography.titleMd),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Tarif dan metode pembayaran Kirim Barang belum ditetapkan '
                  '(NEEDS CLARIFICATION CR001-TBD-02/08). Demo tidak '
                  'menagih atau menandai pembayaran lunas.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.charcoalMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                const StatusBadge(
                  label: 'Belum ada tagihan',
                  icon: Icons.schedule,
                  tone: StatusTone.warning,
                ),
                if (hasHandover) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Pembayaran belum tersedia. Tarif Kirim belum ditetapkan.',
                    key: const Key('delivery_payment_unavailable'),
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.charcoalMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          DeliveryHandoverCard(
            order: order,
            isRecording: false,
            onRecord: canRecord
                ? () => delivery.recordHandover(order.id)
                : null,
          ),
          const SizedBox(height: AppSpacing.md),
          const FlowNoticeCard(
            icon: Icons.science_outlined,
            title: 'Batas simulasi Kirim Barang',
            message:
                'Status dan bukti hanya tersimpan di memori aplikasi. Aplikasi '
                'tidak mengklaim barang sudah benar-benar dijemput, diantar, '
                'atau diterima.',
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppSecondaryButton(
                label: 'Kirim Lagi',
                isFullWidth: false,
                onPressed: () => context.go(CustomerRoutes.deliveryCreate),
              ),
              AppTextButton(
                label: 'Ke Beranda',
                onPressed: () => context.go(CustomerRoutes.home),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
