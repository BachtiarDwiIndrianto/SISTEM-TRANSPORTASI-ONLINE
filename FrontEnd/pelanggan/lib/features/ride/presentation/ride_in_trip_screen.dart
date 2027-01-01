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

/// Screen 16: Pelanggan Perjalanan Berlangsung (CUS-16).
class RideInTripScreen extends StatelessWidget {
  const RideInTripScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final ride = RideScope.of(context);
    final order = ride.getOrder(orderId);

    if (order == null) {
      return RideScreenShell(
        spec: CustomerRoutes.inventory[15],
        headline: 'Perjalanan Berlangsung',
        child: EmptyStateView(
          title: 'Pesanan tidak ditemukan',
          description:
              'Pesanan demo ini tidak ada di state lokal. Mulai pesanan baru '
              'dari Tentukan Tujuan.',
          icon: Icons.route_outlined,
          actionLabel: 'Tentukan Tujuan',
          onAction: () => context.go(CustomerRoutes.rideDestination),
        ),
      );
    }

    if (order.status == RideOrderStatus.completed) {
      return RideScreenShell(
        spec: CustomerRoutes.inventory[15],
        headline: 'Perjalanan Berlangsung',
        child: EmptyStateView(
          title: 'Perjalanan sudah selesai',
          description:
              'Perjalanan demo ini sudah diselesaikan. Buka ringkasan untuk '
              'melihat total biaya demo.',
          icon: Icons.check_circle_outline,
          actionLabel: 'Lihat Perjalanan Selesai',
          onAction: () => context.push('/ride/completed/${order.id}'),
        ),
      );
    }

    if (order.status == RideOrderStatus.cancelled) {
      return RideScreenShell(
        spec: CustomerRoutes.inventory[15],
        headline: 'Perjalanan Berlangsung',
        child: EmptyStateView(
          title: 'Pesanan dibatalkan',
          description:
              'Perjalanan tidak berlangsung karena pesanan dibatalkan.',
          icon: Icons.cancel_outlined,
          actionLabel: 'Pesan lagi',
          onAction: () => context.go(CustomerRoutes.rideDestination),
        ),
      );
    }

    if (order.status == RideOrderStatus.searchingDriver ||
        order.status == RideOrderStatus.driverNotFound) {
      return RideScreenShell(
        spec: CustomerRoutes.inventory[15],
        headline: 'Perjalanan Berlangsung',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RideNoticeCard(
              icon: Icons.search,
              title: 'Perjalanan belum dimulai',
              message:
                  'Driver demo belum ditemukan. Kembali ke layar pencarian '
                  'untuk melihat status.',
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

    if (order.status == RideOrderStatus.driverAssigned ||
        order.status == RideOrderStatus.driverArriving) {
      return RideScreenShell(
        spec: CustomerRoutes.inventory[15],
        headline: 'Perjalanan Berlangsung',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RideNoticeCard(
              icon: Icons.directions_bike,
              title: 'Driver belum memulai perjalanan',
              message:
                  'Selesaikan tahap penjemputan terlebih dahulu untuk masuk ke '
                  'perjalanan berlangsung.',
              tone: StatusTone.info,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppPrimaryButton(
              label: 'Buka Pelacakan Perjalanan',
              onPressed: () => context.push('/ride/pickup/${order.id}'),
            ),
          ],
        ),
      );
    }

    final driver = order.driver;

    return RideScreenShell(
      spec: CustomerRoutes.inventory[15],
      headline: 'Perjalanan Berlangsung',
      subtitle:
          'Status perjalanan aktif. Posisi Driver dan ETA adalah simulasi '
          'lokal tanpa GPS asli.',
      actions: [
        IconButton(
          icon: const Icon(Icons.help_outline),
          tooltip: 'Bantuan',
          onPressed: () => context.push(CustomerRoutes.help),
        ),
      ],
      bottomBar: AppPrimaryButton(
        key: const Key('ride_in_trip_complete'),
        label: ride.isBackendSession
            ? 'Menunggu Driver menyelesaikan perjalanan'
            : 'Selesaikan Perjalanan (Demo)',
        icon: Icons.flag_outlined,
        onPressed: ride.isBackendSession
            ? null
            : () {
                final completed = ride.completeOrder(order.id);
                if (completed) {
                  context.push('/ride/completed/${order.id}');
                }
              },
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
            icon: Icons.navigation_outlined,
            title: 'Menuju tujuan',
            message:
                'ETA simulasi 12 menit. Penyelesaian perjalanan dilakukan '
                'secara eksplisit melalui tombol demo.',
            tone: StatusTone.info,
          ),
          const SizedBox(height: AppSpacing.md),
          RideRouteSummary(
            pickup: order.pickup,
            destination: order.destination,
          ),
          const SizedBox(height: AppSpacing.md),
          const RideNoticeCard(
            icon: Icons.gavel_outlined,
            title: 'Pembatalan saat perjalanan',
            message:
                'Aturan pembatalan saat perjalanan berlangsung masih '
                'NEEDS CLARIFICATION (D-09), sehingga tidak ditawarkan di demo '
                'ini.',
            tone: StatusTone.warning,
          ),
          const SizedBox(height: AppSpacing.md),
          RideOrderReference(order: order),
        ],
      ),
    );
  }
}
