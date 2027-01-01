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
import '../../payment/models/payment_models.dart';
import '../../payment/presentation/backend_payment_card.dart';
import '../../payment/state/payment_scope.dart';
import '../../orders/presentation/order_presentation.dart';
import '../../orders/presentation/customer_order_rating_card.dart';
import '../models/food_models.dart';
import '../state/food_scope.dart';
import 'food_widgets.dart';

/// Screen 20: Pelanggan Makanan Status Pesanan (CUS-20).
class FoodOrderStatusScreen extends StatefulWidget {
  const FoodOrderStatusScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<FoodOrderStatusScreen> createState() => _FoodOrderStatusScreenState();
}

class _FoodOrderStatusScreenState extends State<FoodOrderStatusScreen> {
  String? _requestedPaymentFor;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final order = FoodScope.of(context).getOrder(widget.orderId);
    if (order == null || !order.isBackend) return;
    if (_requestedPaymentFor == widget.orderId) return;
    _requestedPaymentFor = widget.orderId;
    PaymentScope.of(context).refreshBackendPayment(widget.orderId);
  }

  @override
  Widget build(BuildContext context) {
    final food = FoodScope.of(context);
    final order = food.getOrder(widget.orderId);

    if (order == null) {
      final isBackend = food.isBackendCatalog;
      return FlowScreenShell(
        spec: CustomerRoutes.inventory[19],
        headline: 'Status Pesanan',
        child: EmptyStateView(
          title: isBackend
              ? 'Pesanan tidak ditemukan'
              : 'Pesanan demo tidak ditemukan',
          description:
              'ID pesanan ini tidak ada di aplikasi. Pesanan yang dibuat '
              'sebelum aplikasi dimuat ulang tidak disimpan permanen.',
          icon: Icons.receipt_long_outlined,
          actionLabel: 'Daftar Merchant',
          onAction: () => context.go(CustomerRoutes.foodMerchants),
        ),
      );
    }

    if (order.isBackend) {
      final payment = PaymentScope.of(context);
      final backendPayment =
          payment.backendPaymentFor(order.id) ??
          BackendPayment(
            orderId: order.id,
            method: '',
            status: order.paymentStatus ?? 'PENDING',
            amount: order.total,
            paymentUrl: order.paymentUrl,
          );
      return _backendOrder(
        context,
        order: order,
        payment: backendPayment,
        isLoading: payment.isBackendPaymentLoading(order.id),
        error: payment.backendPaymentError(order.id),
        onRefresh: () => payment.refreshBackendPayment(order.id),
      );
    }

    final payment = PaymentScope.of(context);
    final canAdvance = order.status.next != null;
    final paid = payment.statusFor(order.id) == PaymentStatus.paid;

    return FlowScreenShell(
      spec: CustomerRoutes.inventory[19],
      headline: 'Status Pesanan',
      subtitle:
          'Simulasi status lokal. Tidak ada merchant, dapur, atau Driver nyata '
          'yang mengubah status ini.',
      bottomBar: AppPrimaryButton(
        key: const Key('food_status_advance'),
        label: canAdvance
            ? 'Simulasikan Status Berikutnya'
            : paid
            ? 'Pembayaran Berhasil (Demo)'
            : 'Lanjut ke Pembayaran (Demo)',
        icon: canAdvance
            ? Icons.skip_next
            : paid
            ? Icons.check_circle_outline
            : Icons.payments_outlined,
        onPressed: canAdvance
            ? () => food.advanceOrder(order.id)
            : paid
            ? null
            : () => context.push(
                '/payment/status/${order.id}?service=FOOD'
                '&amount=${order.total}&ready=true',
              ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FoodOrderReference(order: order),
          const SizedBox(height: AppSpacing.md),
          FoodOrderTimeline(status: order.status),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Rincian pesanan demo', style: AppTypography.titleMd),
                const SizedBox(height: AppSpacing.sm),
                FlowValueRow(label: 'Merchant', value: order.merchantName),
                const SizedBox(height: AppSpacing.sm),
                FlowValueRow(label: 'Alamat', value: order.address),
                if (order.note.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  FlowValueRow(label: 'Catatan', value: order.note),
                ],
                const SizedBox(height: AppSpacing.md),
                const Divider(height: 1, color: AppColors.warmBorder),
                const SizedBox(height: AppSpacing.sm),
                for (final line in order.lines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: FlowValueRow(
                      label: '${line.quantity}x ${line.name}',
                      value: formatDemoRupiah(line.lineTotal),
                    ),
                  ),
                const SizedBox(height: AppSpacing.sm),
                FlowValueRow(
                  label: 'Subtotal demo (${order.itemCount} item)',
                  value: order.formattedSubtotal,
                  emphasize: true,
                ),
                if (order.discount > 0) ...[
                  const SizedBox(height: AppSpacing.xs),
                  FlowValueRow(
                    label: 'Promo demo ${order.promoCode}',
                    value: '-${formatDemoRupiah(order.discount)}',
                  ),
                  FlowValueRow(
                    label: 'Total demo setelah diskon',
                    value: formatDemoRupiah(order.total),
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
                Text('Pembayaran', style: AppTypography.titleMd),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Status pembayaran tetap terpisah dari status pesanan. '
                  'Hasil simulasi tidak melunasi uang sungguhan; ongkos '
                  'kirim dan aturan pembayaran Makanan masih NEEDS '
                  'CLARIFICATION (CR001-TBD-02/08).',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.charcoalMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                StatusBadge(
                  label: payment.statusFor(order.id).label,
                  icon: Icons.schedule,
                  tone: StatusTone.warning,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const FlowNoticeCard(
            icon: Icons.science_outlined,
            title: 'Status demo lokal',
            message:
                'Pesanan tidak benar-benar dikirim ke merchant. Menekan tombol '
                'status hanya mengubah data di memori aplikasi.',
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppSecondaryButton(
                label: 'Pesan Lagi',
                isFullWidth: false,
                onPressed: () => context.go(CustomerRoutes.foodMerchants),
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

  Widget _backendOrder(
    BuildContext context, {
    required FoodOrder order,
    required BackendPayment payment,
    required bool isLoading,
    required String? error,
    required VoidCallback onRefresh,
  }) {
    return FlowScreenShell(
      spec: CustomerRoutes.inventory[19],
      headline: 'Status Pesanan',
      subtitle: payment.isLocalMock
          ? 'Status pesanan diperbarui dari server. Pembayaran QRIS/E-Wallet simulasi dimulai setelah layanan selesai.'
          : payment.method == 'CASH'
          ? 'Pesanan tersimpan. Pembayaran Tunai menunggu konfirmasi Driver setelah layanan selesai.'
          : 'Data pesanan berasal dari server. Pembayaran digital dilakukan setelah layanan selesai dan menunggu konfirmasi provider.',
      bottomBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSecondaryButton(
            key: const Key('food_refresh_payment'),
            label: isLoading ? 'Memuat status...' : 'Perbarui status pesanan',
            icon: Icons.refresh,
            onPressed: isLoading ? null : onRefresh,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextButton(
            label: 'Ke Beranda',
            onPressed: () => context.go(CustomerRoutes.home),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FoodOrderReference(order: order),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Status dari server', style: AppTypography.titleMd),
                const SizedBox(height: AppSpacing.md),
                FlowValueRow(label: 'ID pesanan', value: order.id),
                if (order.publicId != null && order.publicId!.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  FlowValueRow(label: 'Kode publik', value: order.publicId!),
                ],
                const SizedBox(height: AppSpacing.sm),
                FlowValueRow(
                  label: 'Status order',
                  value: orderStatusLabel(
                    payment.orderStatus.isEmpty
                        ? order.backendStatus
                        : payment.orderStatus,
                  ),
                  emphasize: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          BackendPaymentCard(
            payment: payment,
            isLoading: isLoading,
            error: error,
            onRefresh: onRefresh,
            onStartPayment: () =>
                PaymentScope.of(context).startBackendPayment(order.id),
            onStartLocalPayment: (method) =>
                PaymentScope.of(context)
                    .startBackendPayment(order.id, method: method),
            onLocalMockResult: (status) =>
                PaymentScope.of(context)
                    .setLocalMockPaymentResult(order.id, status),
            onCashFallback: () =>
                PaymentScope.of(context).chooseCashFallback(order.id),
          ),
          if (customerCanRate(context) &&
              (payment.orderStatus == 'COMPLETED' ||
                  payment.orderStatus == 'DELIVERED')) ...[
            const SizedBox(height: AppSpacing.md),
            CustomerOrderRatingCard(orderId: order.id),
          ],
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Rincian pesanan', style: AppTypography.titleMd),
                const SizedBox(height: AppSpacing.sm),
                FlowValueRow(label: 'Merchant', value: order.merchantName),
                const SizedBox(height: AppSpacing.sm),
                FlowValueRow(label: 'Alamat', value: order.address),
                if (order.note.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  FlowValueRow(label: 'Catatan', value: order.note),
                ],
                const SizedBox(height: AppSpacing.md),
                const Divider(height: 1, color: AppColors.warmBorder),
                const SizedBox(height: AppSpacing.sm),
                for (final line in order.lines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: FlowValueRow(
                      label: '${line.quantity}x ${line.name}',
                      value: formatDemoRupiah(line.lineTotal),
                    ),
                  ),
                const SizedBox(height: AppSpacing.sm),
                FlowValueRow(
                  label: 'Subtotal menu (${order.itemCount} item)',
                  value: order.formattedSubtotal,
                ),
                if (order.deliveryFee != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  FlowValueRow(
                    label: 'Ongkos kirim',
                    value: formatDemoRupiah(order.deliveryFee!),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                const Divider(height: 1, color: AppColors.warmBorder),
                const SizedBox(height: AppSpacing.sm),
                FlowValueRow(
                  label: 'Total',
                  value: formatDemoRupiah(order.total),
                  emphasize: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
