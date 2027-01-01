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
import '../../payment/state/payment_scope.dart';
import '../../payment/models/payment_models.dart';
import '../../orders/presentation/customer_order_rating_card.dart';
import '../models/ride_models.dart';
import '../state/ride_scope.dart';
import 'ride_widgets.dart';

/// Screen 7: Pelanggan Perjalanan Selesai (CUS-07).
class RideCompletedScreen extends StatelessWidget {
  const RideCompletedScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final ride = RideScope.of(context);
    final order = ride.getOrder(orderId);

    if (order == null) {
      return RideScreenShell(
        spec: CustomerRoutes.inventory[6],
        headline: 'Perjalanan Selesai',
        child: EmptyStateView(
          title: 'Pesanan tidak ditemukan',
          description:
              'Pesanan demo ini tidak ada di state lokal. Mulai pesanan baru '
              'dari Tentukan Tujuan.',
          icon: Icons.receipt_long_outlined,
          actionLabel: 'Tentukan Tujuan',
          onAction: () => context.go(CustomerRoutes.rideDestination),
        ),
      );
    }

    if (order.status != RideOrderStatus.completed) {
      return RideScreenShell(
        spec: CustomerRoutes.inventory[6],
        headline: 'Perjalanan Selesai',
        child: _buildPendingSummary(context, order),
      );
    }

    final driver = order.driver;
    final paymentLabel = PaymentScope.of(context).statusFor(order.id).label;

    return RideScreenShell(
      spec: CustomerRoutes.inventory[6],
      headline: 'Perjalanan Selesai',
      subtitle:
          'Penyelesaian perjalanan dan status pembayaran adalah dua konsep '
          'terpisah. Demo ini tidak menandai pembayaran sebagai lunas.',
      bottomBar: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppPrimaryButton(
            key: const Key('ride_completed_payment'),
            label: 'Lanjut ke Pembayaran (Demo)',
            icon: Icons.payments_outlined,
            onPressed: () {
              ride.markPaymentHandoff(order.id);
              context.push(
                '/payment/status/${order.id}?service=${order.service.id}'
                '&amount=${order.fare.totalFare - order.promoDiscount}&ready=true',
              );
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          AppSecondaryButton(
            label: 'Kembali ke Beranda',
            onPressed: () => context.go(CustomerRoutes.home),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const RideNoticeCard(
            icon: Icons.check_circle_outline,
            title: 'Perjalanan selesai (Demo)',
            message:
                'Perjalanan Ojek/Mobil telah diselesaikan di state lokal. '
                'Tidak ada klaim pembayaran atau penyelesaian backend.',
            tone: StatusTone.success,
          ),
          const SizedBox(height: AppSpacing.lg),
          RideStatusStepper(status: order.status),
          const SizedBox(height: AppSpacing.lg),
          if (driver != null) ...[
            RideDriverCard(driver: driver),
            const SizedBox(height: AppSpacing.md),
          ],
          RideRouteSummary(
            pickup: order.pickup,
            destination: order.destination,
          ),
          const SizedBox(height: AppSpacing.md),
          RideFareCard(fare: order.fare, totalLabel: 'Total biaya'),
          if (customerCanRate(context)) ...[
            const SizedBox(height: AppSpacing.md),
            CustomerOrderRatingCard(orderId: order.id),
          ],
          if (order.promoDiscount > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            FlowValueRow(
              label: 'Promo demo ${order.promoCode}',
              value: '-${formatRupiah(order.promoDiscount)}',
            ),
            FlowValueRow(
              label: 'Tagihan demo setelah diskon',
              value: formatRupiah(order.fare.totalFare - order.promoDiscount),
              emphasize: true,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 20,
                      color: AppColors.navyPrimary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    const Expanded(
                      child: Text(
                        'Status pembayaran',
                        style: AppTypography.titleSm,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Metode Tunai, QRIS, dan E-Wallet tersedia untuk simulasi '
                  'lokal setelah perjalanan selesai. Tidak ada uang yang '
                  'dipindahkan.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.charcoalMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                StatusBadge(
                  label: paymentLabel,
                  icon: Icons.schedule,
                  tone: StatusTone.warning,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          RideOrderReference(order: order),
        ],
      ),
    );
  }

  Widget _buildPendingSummary(BuildContext context, RideOrder order) {
    final (label, message, route) = switch (order.status) {
      RideOrderStatus.inTrip => (
        'Perjalanan masih berlangsung',
        'Selesaikan perjalanan demo terlebih dahulu untuk membuka ringkasan.',
        '/ride/in-trip/${order.id}',
      ),
      RideOrderStatus.driverAssigned || RideOrderStatus.driverArriving => (
        'Driver belum memulai perjalanan',
        'Buka pelacakan perjalanan untuk menyelesaikan tahap penjemputan.',
        '/ride/pickup/${order.id}',
      ),
      RideOrderStatus.searchingDriver || RideOrderStatus.driverNotFound => (
        'Driver belum ditemukan',
        'Buka layar pencarian Driver untuk melihat status demo.',
        '/ride/searching/${order.id}',
      ),
      RideOrderStatus.cancelled => (
        'Pesanan dibatalkan',
        'Perjalanan tidak selesai karena pesanan dibatalkan.',
        CustomerRoutes.rideDestination,
      ),
      _ => (
        'Perjalanan belum selesai',
        'Ringkasan biaya tersedia setelah perjalanan diselesaikan.',
        CustomerRoutes.rideDestination,
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RideNoticeCard(
          icon: Icons.schedule,
          title: label,
          message: message,
          tone: StatusTone.warning,
        ),
        const SizedBox(height: AppSpacing.lg),
        AppPrimaryButton(
          label: 'Buka Status Perjalanan',
          onPressed: () => context.push(route),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppSecondaryButton(
          label: 'Kembali ke Beranda',
          onPressed: () => context.go(CustomerRoutes.home),
        ),
      ],
    );
  }
}
