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
import '../state/delivery_scope.dart';

/// Screen 22: Pelanggan Kirim Konfirmasi (CUS-22).
class DeliveryConfirmScreen extends StatefulWidget {
  const DeliveryConfirmScreen({super.key});

  @override
  State<DeliveryConfirmScreen> createState() => _DeliveryConfirmScreenState();
}

class _DeliveryConfirmScreenState extends State<DeliveryConfirmScreen> {
  bool _acknowledged = false;

  Future<void> _submit() async {
    final delivery = DeliveryScope.of(context);
    if (!_acknowledged || delivery.isSubmitting) return;

    final order = await delivery.createOrder();
    if (!mounted || order == null) return;
    context.push('/delivery/orders/${order.id}');
  }

  @override
  Widget build(BuildContext context) {
    final delivery = DeliveryScope.of(context);
    final draft = delivery.draft;

    if (!draft.isValid) {
      return FlowScreenShell(
        spec: CustomerRoutes.inventory[21],
        headline: 'Konfirmasi Kirim',
        child: EmptyStateView(
          title: 'Data kiriman belum lengkap',
          description:
              'Lengkapi detail barang terlebih dahulu. Konfirmasi demo tidak '
              'membuat pesanan dari data kosong.',
          icon: Icons.inventory_2_outlined,
          actionLabel: 'Isi Detail Barang',
          onAction: () => context.go(CustomerRoutes.deliveryCreate),
        ),
      );
    }

    final canSubmit = _acknowledged && !delivery.isSubmitting;

    return FlowScreenShell(
      spec: CustomerRoutes.inventory[21],
      headline: 'Konfirmasi Kirim',
      subtitle:
          'Periksa kembali data demo. Pesanan baru dibuat setelah konfirmasi '
          'eksplisit di layar ini.',
      bottomBar: AppPrimaryButton(
        key: const Key('delivery_confirm_submit'),
        label: 'Buat Pesanan Kirim (Demo)',
        icon: Icons.check_circle_outline,
        isLoading: delivery.isSubmitting,
        onPressed: canSubmit ? _submit : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ringkasan kiriman demo', style: AppTypography.titleMd),
                const SizedBox(height: AppSpacing.md),
                FlowValueRow(label: 'Jemput', value: draft.pickupAddress),
                const SizedBox(height: AppSpacing.sm),
                FlowValueRow(label: 'Tujuan', value: draft.destinationAddress),
                const SizedBox(height: AppSpacing.sm),
                FlowValueRow(label: 'Penerima', value: draft.recipientName),
                const SizedBox(height: AppSpacing.sm),
                FlowValueRow(label: 'Kontak', value: draft.recipientPhone),
                const SizedBox(height: AppSpacing.sm),
                FlowValueRow(label: 'Barang', value: draft.packageDescription),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Biaya & pembayaran', style: AppTypography.titleMd),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Tarif Kirim Barang, biaya layanan, dan metode pembayaran '
                  'belum ditetapkan (NEEDS CLARIFICATION CR001-TBD-02/08). '
                  'Demo tidak menghitung atau menagih biaya apa pun.',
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
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            backgroundColor: AppColors.warmWell,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  key: const Key('delivery_confirm_ack'),
                  value: _acknowledged,
                  onChanged: (value) =>
                      setState(() => _acknowledged = value ?? false),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.md),
                    child: Text(
                      'Saya memahami bahwa ini hanya simulasi lokal dan tidak '
                      'ada kurir, barang, atau pembayaran nyata yang '
                      'diproses.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.charcoal,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (delivery.actionError != null) ...[
            const SizedBox(height: AppSpacing.md),
            ErrorStateView(
              title: 'Pesanan demo belum dibuat',
              message: delivery.actionError!,
              onRetry: delivery.clearActionError,
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          const FlowNoticeCard(
            icon: Icons.science_outlined,
            title: 'Konfirmasi demo',
            message:
                'ID pesanan dibuat unik secara lokal. Tidak ada API kurir '
                'atau Merchant yang dipanggil.',
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextButton(
            label: 'Ubah Detail Barang',
            onPressed: () => context.go(CustomerRoutes.deliveryCreate),
          ),
        ],
      ),
    );
  }
}
