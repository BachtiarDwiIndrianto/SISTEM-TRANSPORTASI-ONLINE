import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/customer_routes.dart';
import '../../../core/services/api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_states.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../common/flow_screen_shell.dart';
import '../../food/models/food_models.dart';
import '../../payment/models/payment_models.dart';
import '../../payment/presentation/backend_payment_card.dart';
import '../../payment/state/payment_scope.dart';
import '../../orders/presentation/order_presentation.dart';
import '../../orders/presentation/customer_order_rating_card.dart';
import '../models/delivery_models.dart';
import '../state/delivery_scope.dart';
import 'delivery_widgets.dart';

/// Screen 23: Pelanggan Kirim Status Antar (CUS-23).
class DeliveryOrderStatusScreen extends StatefulWidget {
  const DeliveryOrderStatusScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<DeliveryOrderStatusScreen> createState() =>
      _DeliveryOrderStatusScreenState();
}

class _DeliveryOrderStatusScreenState extends State<DeliveryOrderStatusScreen> {
  String? _requestedPaymentFor;
  Future<List<int>>? _handoverPhoto;
  Timer? _handoverPhotoRefresh;

  @override
  void dispose() {
    _handoverPhotoRefresh?.cancel();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final order = DeliveryScope.of(context).getOrder(widget.orderId);
    if (order == null || !order.isBackend) return;
    if (_requestedPaymentFor == widget.orderId) return;
    _handoverPhotoRefresh?.cancel();
    _requestedPaymentFor = widget.orderId;
    _handoverPhoto = ApiService.instance.checkout.getDeliveryProof(order.id);
    _handoverPhotoRefresh = Timer.periodic(const Duration(seconds: 10), (_) {
      if (!mounted || widget.orderId != order.id) return;
      setState(() {
        _handoverPhoto = ApiService.instance.checkout.getDeliveryProof(
          order.id,
        );
      });
    });
    PaymentScope.of(context).refreshBackendPayment(widget.orderId);
  }

  @override
  Widget build(BuildContext context) {
    final delivery = DeliveryScope.of(context);
    final order = delivery.getOrder(widget.orderId);

    if (order == null) {
      final isBackend = delivery.isBackendSession;
      return FlowScreenShell(
        spec: CustomerRoutes.inventory[22],
        headline: 'Status Antar',
        child: EmptyStateView(
          title: isBackend
              ? 'Pesanan kirim tidak ditemukan'
              : 'Pesanan kirim demo tidak ditemukan',
          description:
              'ID kiriman ini tidak ada di aplikasi. Pesanan tidak '
              'disimpan permanen setelah aplikasi dimuat ulang.',
          icon: Icons.local_shipping_outlined,
          actionLabel: 'Buat Kiriman',
          onAction: () => context.go(CustomerRoutes.deliveryCreate),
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
            amount: order.deliveryFee ?? 0,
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

  Widget _backendOrder(
    BuildContext context, {
    required DeliveryOrder order,
    required BackendPayment payment,
    required bool isLoading,
    required String? error,
    required VoidCallback onRefresh,
  }) {
    return FlowScreenShell(
      spec: CustomerRoutes.inventory[22],
      headline: 'Status Antar',
      subtitle: payment.method == 'CASH'
          ? 'Kiriman tersimpan di backend simulasi. Pembayaran Tunai menunggu konfirmasi Driver setelah serah-terima simulasi.'
          : 'Data kiriman berasal dari server. Pembayaran digital dilakukan setelah layanan selesai dan menunggu konfirmasi provider.',
      bottomBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSecondaryButton(
            key: const Key('delivery_refresh_payment'),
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
          DeliveryOrderReference(order: order),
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
          FutureBuilder<List<int>>(
            future: _handoverPhoto,
            builder: (context, snapshot) {
              if (snapshot.hasError) return const SizedBox.shrink();
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const SizedBox.shrink();
              }
              return AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Foto bukti serah-terima',
                      style: AppTypography.titleMd,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(
                        Uint8List.fromList(snapshot.data!),
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            const Text('Foto bukti tidak dapat ditampilkan.'),
                      ),
                    ),
                  ],
                ),
              );
            },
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
              payment.orderStatus == 'DELIVERED') ...[
            const SizedBox(height: AppSpacing.md),
            CustomerOrderRatingCard(orderId: order.id),
          ],
          const SizedBox(height: AppSpacing.md),
          DeliveryDetailsCard(order: order, isDemo: false),
          if (payment.orderStatus == 'DELIVERED') ...[
            const SizedBox(height: AppSpacing.md),
            const FlowNoticeCard(
              icon: Icons.info_outline,
              title: 'Serah-terima simulasi',
              message: 'Nama penerima berasal dari data pesanan. Foto bukti memakai placeholder dan tidak menunjukkan foto serah-terima nyata.',
              tone: StatusTone.info,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tarif kiriman', style: AppTypography.titleMd),
                const SizedBox(height: AppSpacing.sm),
                FlowValueRow(
                  label: 'Ongkir',
                  value: order.deliveryFee == null
                      ? 'Tidak tersedia'
                      : formatDemoRupiah(order.deliveryFee!),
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
