import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/customer_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_states.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../core/widgets/transport_primitives.dart';
import '../models/ride_models.dart';
import '../state/ride_scope.dart';
import 'ride_widgets.dart';

/// Screen 6: Pelanggan Pelacakan Perjalanan (CUS-06).
class RidePickupScreen extends StatelessWidget {
  const RidePickupScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final ride = RideScope.of(context);
    final order = ride.getOrder(orderId);

    if (order == null) {
      return RideScreenShell(
        spec: CustomerRoutes.inventory[5],
        headline: 'Pelacakan Perjalanan',
        child: EmptyStateView(
          title: 'Pesanan tidak ditemukan',
          description:
              'Pesanan demo ini tidak ada di state lokal. Mulai pesanan baru '
              'dari Tentukan Tujuan.',
          icon: Icons.location_off_outlined,
          actionLabel: 'Tentukan Tujuan',
          onAction: () => context.go(CustomerRoutes.rideDestination),
        ),
      );
    }

    if (order.status == RideOrderStatus.searchingDriver ||
        order.status == RideOrderStatus.driverNotFound) {
      return RideScreenShell(
        spec: CustomerRoutes.inventory[5],
        headline: 'Pelacakan Perjalanan',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RideNoticeCard(
              icon: Icons.search,
              title: 'Driver belum ditemukan',
              message:
                  'Pelacakan aktif setelah Driver demo menerima pesanan. '
                  'Kembali ke layar pencarian untuk melihat status.',
              tone: StatusTone.warning,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppPrimaryButton(
              label: 'Buka Mencari Driver',
              onPressed: () => context.push('/ride/searching/${order.id}'),
            ),
          ],
        ),
      );
    }

    if (order.status == RideOrderStatus.cancelled) {
      return RideScreenShell(
        spec: CustomerRoutes.inventory[5],
        headline: 'Pelacakan Perjalanan',
        child: EmptyStateView(
          title: 'Pesanan dibatalkan',
          description:
              'Pelacakan tidak tersedia karena pesanan sudah dibatalkan.',
          icon: Icons.cancel_outlined,
          actionLabel: 'Pesan lagi',
          onAction: () => context.go(CustomerRoutes.rideDestination),
        ),
      );
    }

    if (order.status == RideOrderStatus.completed) {
      return RideScreenShell(
        spec: CustomerRoutes.inventory[5],
        headline: 'Pelacakan Perjalanan',
        child: EmptyStateView(
          title: 'Perjalanan sudah selesai',
          description:
              'Pelacakan berakhir setelah perjalanan diselesaikan. Buka '
              'ringkasan perjalanan untuk melihat total demo.',
          icon: Icons.check_circle_outline,
          actionLabel: 'Lihat Perjalanan Selesai',
          onAction: () => context.push('/ride/completed/${order.id}'),
        ),
      );
    }

    final driver = order.driver;

    return RideScreenShell(
      spec: CustomerRoutes.inventory[5],
      headline: 'Pelacakan Perjalanan',
      subtitle:
          'Posisi dan ETA Driver disimulasikan. Peta serta GPS asli belum '
          'terhubung (TD-07).',
      actions: [
        IconButton(
          icon: const Icon(Icons.help_outline),
          tooltip: 'Bantuan',
          onPressed: () => context.push(CustomerRoutes.help),
        ),
      ],
      bottomBar: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppPrimaryButton(
            key: const Key('ride_pickup_start_trip'),
            label: order.status == RideOrderStatus.inTrip
                ? 'Lanjut ke Perjalanan Berlangsung'
                : ride.isBackendSession
                ? 'Menunggu Driver memulai perjalanan'
                : 'Driver Tiba. Mulai Perjalanan (Demo)',
            icon: Icons.play_circle_outline,
            onPressed:
                ride.isBackendSession && order.status != RideOrderStatus.inTrip
                ? null
                : () {
                    if (order.status == RideOrderStatus.inTrip) {
                      context.push('/ride/in-trip/${order.id}');
                      return;
                    }
                    final started = ride.startTrip(order.id);
                    if (started) {
                      context.push('/ride/in-trip/${order.id}');
                    }
                  },
          ),
          const SizedBox(height: AppSpacing.sm),
          AppSecondaryButton(
            key: const Key('ride_pickup_cancel'),
            label: 'Batalkan pesanan',
            onPressed: () => context.push('/ride/cancel/${order.id}'),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RideStatusStepper(status: order.status),
          const SizedBox(height: AppSpacing.lg),
          if (driver != null) RideDriverCard(driver: driver),
          const SizedBox(height: AppSpacing.md),
          const AppMapStubView(height: 180),
          const SizedBox(height: AppSpacing.md),
          RideNoticeCard(
            icon: Icons.directions_bike,
            title: 'Driver menuju titik jemput',
            message:
                'ETA simulasi 4 menit. Pelacakan lokasi Driver asli '
                'memerlukan integrasi peta dan GPS (D-20/TD-07).',
            tone: StatusTone.info,
          ),
          const SizedBox(height: AppSpacing.md),
          RideRouteSummary(
            pickup: order.pickup,
            destination: order.destination,
          ),
          const SizedBox(height: AppSpacing.md),
          RideOrderReference(order: order),
        ],
      ),
    );
  }
}
