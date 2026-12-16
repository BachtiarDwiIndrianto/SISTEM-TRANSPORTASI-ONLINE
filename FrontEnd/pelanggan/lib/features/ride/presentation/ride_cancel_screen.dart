import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/customer_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_states.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../models/ride_models.dart';
import '../state/ride_scope.dart';
import 'ride_widgets.dart';

/// Screen 14: Pelanggan Konfirmasi Pembatalan (CUS-14).
class RideCancelScreen extends StatelessWidget {
  const RideCancelScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final ride = RideScope.of(context);
    final order = ride.getOrder(orderId);

    if (order == null) {
      return RideScreenShell(
        spec: CustomerRoutes.inventory[13],
        headline: 'Konfirmasi Pembatalan',
        child: EmptyStateView(
          title: 'Pesanan tidak ditemukan',
          description:
              'Pesanan demo ini tidak ada di state lokal, sehingga tidak ada '
              'yang dapat dibatalkan.',
          icon: Icons.cancel_outlined,
          actionLabel: 'Kembali ke Beranda',
          onAction: () => context.go(CustomerRoutes.home),
        ),
      );
    }

    if (order.status == RideOrderStatus.cancelled) {
      return _buildCancelledResult(context, order);
    }

    if (order.status == RideOrderStatus.completed) {
      return RideScreenShell(
        spec: CustomerRoutes.inventory[13],
        headline: 'Konfirmasi Pembatalan',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const RideNoticeCard(
              icon: Icons.check_circle_outline,
              title: 'Pesanan sudah selesai',
              message:
                  'Pesanan yang sudah selesai tidak dapat dibatalkan. Buka '
                  'ringkasan perjalanan untuk melihat total demo.',
              tone: StatusTone.success,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppPrimaryButton(
              label: 'Lihat Perjalanan Selesai',
              onPressed: () => context.push('/ride/completed/${order.id}'),
            ),
          ],
        ),
      );
    }

    if (order.status == RideOrderStatus.inTrip) {
      return RideScreenShell(
        spec: CustomerRoutes.inventory[13],
        headline: 'Konfirmasi Pembatalan',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const RideNoticeCard(
              icon: Icons.gavel_outlined,
              title: 'Pembatalan saat perjalanan belum ditetapkan',
              message:
                  'Aturan pembatalan saat perjalanan berlangsung masih '
                  'NEEDS CLARIFICATION (D-09). Demo ini tidak menawarkan '
                  'pembatalan selama perjalanan aktif.',
              tone: StatusTone.warning,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppPrimaryButton(
              label: 'Kembali ke Perjalanan Berlangsung',
              onPressed: () => context.push('/ride/in-trip/${order.id}'),
            ),
          ],
        ),
      );
    }

    return _buildConfirmation(context, order);
  }

  Widget _buildConfirmation(BuildContext context, RideOrder order) {
    return RideScreenShell(
      spec: CustomerRoutes.inventory[13],
      headline: 'Konfirmasi Pembatalan',
      subtitle:
          'Pembatalan hanya terjadi setelah konfirmasi eksplisit. Kembali '
          'tidak pernah membatalkan pesanan.',
      bottomBar: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              key: const Key('ride_cancel_confirm'),
              onPressed: () => RideScope.of(context).cancelOrder(order.id),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: AppColors.onErrorBg,
                elevation: 0,
                minimumSize: const Size(double.infinity, 52),
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadius.pillBorder,
                ),
                textStyle: AppTypography.labelLg.copyWith(
                  color: AppColors.onPrimary,
                ),
              ),
              child: const Text('Ya, Batalkan (Demo)'),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppSecondaryButton(
            key: const Key('ride_cancel_back'),
            label: 'Kembali',
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(CustomerRoutes.home);
              }
            },
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const RideNoticeCard(
            icon: Icons.warning_amber_outlined,
            title: 'Batalkan pesanan?',
            message:
                'Pesanan demo akan dibatalkan dan pencarian Driver dihentikan. '
                'Tindakan ini tidak dapat dilanjutkan kembali.',
            tone: StatusTone.warning,
          ),
          const SizedBox(height: AppSpacing.lg),
          RideRouteSummary(
            pickup: order.pickup,
            destination: order.destination,
          ),
          const SizedBox(height: AppSpacing.md),
          RideOrderReference(order: order),
          const SizedBox(height: AppSpacing.md),
          const RideNoticeCard(
            icon: Icons.receipt_long_outlined,
            title: 'Biaya pembatalan',
            message:
                'Aturan biaya pembatalan belum ditetapkan (D-09). Demo ini '
                'tidak menampilkan atau mengenakan nominal biaya.',
          ),
        ],
      ),
    );
  }

  Widget _buildCancelledResult(BuildContext context, RideOrder order) {
    return RideScreenShell(
      spec: CustomerRoutes.inventory[13],
      headline: 'Konfirmasi Pembatalan',
      subtitle: 'Pesanan demo sudah dibatalkan di state lokal.',
      bottomBar: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppPrimaryButton(
            label: 'Pesan Lagi',
            icon: Icons.refresh,
            onPressed: () => context.go(CustomerRoutes.rideDestination),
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
            icon: Icons.cancel_outlined,
            title: 'Pesanan dibatalkan',
            message:
                'Pesanan demo telah dibatalkan. Tidak ada biaya pembatalan '
                'yang dikenakan pada demo ini.',
            tone: StatusTone.warning,
          ),
          const SizedBox(height: AppSpacing.lg),
          RideRouteSummary(
            pickup: order.pickup,
            destination: order.destination,
          ),
          const SizedBox(height: AppSpacing.md),
          RideOrderReference(order: order),
          const SizedBox(height: AppSpacing.md),
          RideNoticeCard(
            icon: Icons.schedule,
            title: 'Pembayaran',
            message: 'Pesanan dibatalkan sebelum tahap pembayaran dibuka.',
          ),
        ],
      ),
    );
  }
}
