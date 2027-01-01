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
import '../../payment/presentation/payment_method_selector.dart';
import '../../food/models/food_models.dart';
import '../state/delivery_scope.dart';

/// Screen 22: Pelanggan Kirim Konfirmasi (CUS-22).
class DeliveryConfirmScreen extends StatefulWidget {
  const DeliveryConfirmScreen({super.key});

  @override
  State<DeliveryConfirmScreen> createState() => _DeliveryConfirmScreenState();
}

class _DeliveryConfirmScreenState extends State<DeliveryConfirmScreen> {
  bool _acknowledged = false;
  String _selectedPaymentMethod = 'QRIS';

  bool get _canSubmitBackend {
    final delivery = DeliveryScope.of(context);
    return _acknowledged &&
        delivery.backendQuote != null &&
        !delivery.isQuoting &&
        !delivery.isSubmitting;
  }

  int? _quoteAmount(String key) {
    final value = DeliveryScope.of(context).backendQuote?[key];
    return value is num
        ? value.round()
        : int.tryParse(value?.toString() ?? '');
  }

  Future<void> _submit() async {
    final delivery = DeliveryScope.of(context);
    if (!_acknowledged || delivery.isSubmitting) return;
    if (delivery.isBackendSession && !_canSubmitBackend) return;

    final order = await delivery.createOrder(
      paymentMethod: _selectedPaymentMethod,
    );
    if (!mounted || order == null) return;
    context.push('/delivery/orders/${order.id}');
  }

  @override
  Widget build(BuildContext context) {
    final delivery = DeliveryScope.of(context);
    final draft = delivery.draft;
    final checkoutHeld = delivery.checkoutHeld;
    final isBackend = delivery.isBackendSession;
    final isLocalSimulation = delivery.backendQuote?['simulationMode'] == true;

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

    final canSubmit = _acknowledged && !delivery.isSubmitting && !checkoutHeld;

    return FlowScreenShell(
      spec: CustomerRoutes.inventory[21],
      headline: 'Konfirmasi Kirim',
      subtitle: isBackend
          ? 'Periksa data kiriman, lalu hitung ongkir sebelum checkout.'
          : checkoutHeld
          ? 'Periksa draft kiriman. Checkout menunggu konfigurasi rute dan pembayaran.'
          : 'Periksa kembali data demo sebelum membuat simulasi lokal.',
      bottomBar: isBackend
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppSecondaryButton(
                  key: const Key('delivery_quote_button'),
                  label: delivery.isQuoting
                      ? 'Menghitung ongkir...'
                      : delivery.backendQuote == null
                      ? 'Hitung ongkir'
                      : 'Hitung ulang ongkir',
                  icon: Icons.calculate_outlined,
                  onPressed:
                      delivery.isQuoting ? null : delivery.loadCheckoutEstimate,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppPrimaryButton(
                  key: const Key('delivery_confirm_submit'),
                  label: 'Buat Pesanan Kirim',
                  icon: Icons.payments_outlined,
                  isLoading: delivery.isSubmitting,
                  onPressed: _canSubmitBackend ? _submit : null,
                ),
              ],
            )
          : AppPrimaryButton(
              key: const Key('delivery_confirm_submit'),
              label: checkoutHeld
                  ? 'Checkout menunggu tarif'
                  : 'Buat Pesanan Kirim (Demo)',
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
                Text(
                  isBackend
                      ? 'Ringkasan kiriman'
                      : checkoutHeld
                      ? 'Draft Kiriman'
                      : 'Ringkasan kiriman demo',
                  style: AppTypography.titleMd,
                ),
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
                const SizedBox(height: AppSpacing.sm),
                FlowValueRow(label: 'Berat', value: '${draft.weightKg} kg'),
                const SizedBox(height: AppSpacing.sm),
                FlowValueRow(
                  label: 'Dimensi',
                  value:
                      '${draft.lengthCm} × ${draft.widthCm} × ${draft.heightCm} cm',
                ),
                if (isBackend) ...[
                  const SizedBox(height: AppSpacing.sm),
                  const Divider(height: 1, color: AppColors.warmBorder),
                  const SizedBox(height: AppSpacing.sm),
                  FlowValueRow(
                    label: 'Ongkir',
                    value: _quoteAmount('deliveryFee') == null
                        ? 'Belum dihitung'
                        : formatDemoRupiah(_quoteAmount('deliveryFee')!),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  FlowValueRow(
                    label: 'Total',
                    value: _quoteAmount('total') == null
                        ? 'Belum dapat dihitung'
                        : formatDemoRupiah(_quoteAmount('total')!),
                    emphasize: true,
                  ),
                ],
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
                  isBackend
                      ? isLocalSimulation
                          ? 'Ongkir memakai rute simulasi bila OSRM lokal tidak tersedia. Pilih QRIS, E-Wallet simulasi, atau Tunai; tagihan dimulai setelah kiriman selesai tanpa uang nyata.'
                          : 'Ongkir dihitung dari rute jemput ke tujuan. Pilih QRIS, E-Wallet simulasi, atau Tunai; pembayaran digital baru dilakukan setelah layanan selesai.'
                      : checkoutHeld
                      ? 'Tarif pilot disetujui, tetapi ongkir perlu jarak rute dari provider yang belum aktif. Pembayaran juga belum dikonfigurasi. Draft ini belum dikirim ke Driver.'
                      : 'Tarif pilot Kirim Barang disetujui. Demo tidak menghitung atau menagih biaya.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.charcoalMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                if (isBackend)
                  PaymentMethodSelector(
                    keyPrefix: 'delivery_payment',
                    enabled: !delivery.isSubmitting,
                    value: _selectedPaymentMethod,
                    onChanged: (value) =>
                        setState(() => _selectedPaymentMethod = value),
                  )
                else
                  StatusBadge(
                    label: isLocalSimulation
                        ? 'Tunai setelah layanan'
                        : 'Belum ada tagihan',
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
                      isBackend
                          ? isLocalSimulation
                              ? 'Saya memahami bahwa pesanan diproses sebagai simulasi lokal dengan data fiktif dan pembayaran mengikuti metode yang dipilih.'
                              : 'Saya memahami bahwa pesanan dikirim ke server dan pembayaran digital dilakukan setelah layanan selesai.'
                          : checkoutHeld
                          ? 'Saya memahami bahwa draft ini belum dikirim dan belum ada kurir atau pembayaran yang diproses.'
                          : 'Saya memahami bahwa ini hanya simulasi lokal dan tidak ada kurir, barang, atau pembayaran nyata yang diproses.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.charcoal,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isBackend && delivery.quoteError != null) ...[
            const SizedBox(height: AppSpacing.md),
            ErrorStateView(
              title: 'Ongkir belum tersedia',
              message: delivery.quoteError!,
              onRetry: delivery.loadCheckoutEstimate,
            ),
          ],
          if (delivery.actionError != null) ...[
            const SizedBox(height: AppSpacing.md),
            ErrorStateView(
              title: isBackend
                  ? 'Checkout gagal'
                  : checkoutHeld
                  ? 'Checkout ditahan'
                  : 'Pesanan demo belum dibuat',
              message: delivery.actionError!,
              onRetry: delivery.clearActionError,
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          if (isBackend)
            const FlowNoticeCard(
              icon: Icons.cloud_upload_outlined,
              title: 'Pesanan dikirim ke server',
              message:
                  'Server menghitung ongkir dan membuat tagihan sesuai metode yang dipilih. Jika gagal, layar ini menampilkan kesalahan sebelum pesanan dibuat. Pembayaran dimulai setelah layanan selesai.',
              tone: StatusTone.info,
            )
          else
            FlowNoticeCard(
              icon: Icons.science_outlined,
              title: checkoutHeld ? 'Draft Kirim' : 'Konfirmasi demo',
              message: checkoutHeld
                  ? 'Nama penerima, nomor kontak, dan rincian barang telah dikumpulkan untuk rancangan alur; belum disimpan ke server.'
                  : 'ID pesanan dibuat lokal. Tidak ada API kurir atau merchant yang dipanggil.',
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
