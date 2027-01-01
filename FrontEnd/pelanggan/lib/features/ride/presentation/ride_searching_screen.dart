import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/customer_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../core/widgets/app_states.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../data/demo_ride_repository.dart';
import '../models/ride_models.dart';
import '../state/ride_scope.dart';
import 'ride_widgets.dart';

/// Screen 5: Pelanggan Mencari Driver (CUS-05).
class RideSearchingScreen extends StatefulWidget {
  const RideSearchingScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<RideSearchingScreen> createState() => _RideSearchingScreenState();
}

class _RideSearchingScreenState extends State<RideSearchingScreen> {
  bool _autoSearchRequested = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_autoSearchRequested) return;
    _autoSearchRequested = true;

    final ride = RideScope.of(context);
    final order = ride.getOrder(widget.orderId);
    if (order != null &&
        order.status == RideOrderStatus.searchingDriver &&
        !ride.isSearching) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ride.searchDriver(widget.orderId);
      });
    }
  }

  void _openCancel() {
    context.push('/ride/cancel/${widget.orderId}');
  }

  @override
  Widget build(BuildContext context) {
    final ride = RideScope.of(context);
    final order = ride.getOrder(widget.orderId);

    if (order == null) {
      return RideScreenShell(
        spec: CustomerRoutes.inventory[4],
        headline: 'Mencari Driver',
        child: EmptyStateView(
          title: 'Pesanan tidak ditemukan',
          description:
              'Pesanan demo ini tidak ada di state lokal. Mulai pesanan baru '
              'dari Tentukan Tujuan.',
          icon: Icons.search_off,
          actionLabel: 'Tentukan Tujuan',
          onAction: () => context.go(CustomerRoutes.rideDestination),
        ),
      );
    }

    if (order.status == RideOrderStatus.driverNotFound) {
      return _buildNotFound(context);
    }

    if (order.status == RideOrderStatus.driverAssigned ||
        order.status == RideOrderStatus.driverArriving ||
        order.status == RideOrderStatus.inTrip ||
        order.status == RideOrderStatus.completed) {
      return _buildDriverFound(context, order);
    }

    if (order.status == RideOrderStatus.cancelled) {
      return RideScreenShell(
        spec: CustomerRoutes.inventory[4],
        headline: 'Mencari Driver',
        child: EmptyStateView(
          title: 'Pesanan dibatalkan',
          description:
              'Pencarian Driver dihentikan karena pesanan sudah dibatalkan.',
          icon: Icons.cancel_outlined,
          actionLabel: 'Pesan lagi',
          onAction: () => context.go(CustomerRoutes.rideDestination),
        ),
      );
    }

    return _buildSearching(context, order);
  }

  Widget _buildSearching(BuildContext context, RideOrder order) {
    final ride = RideScope.of(context);
    return RideScreenShell(
      spec: CustomerRoutes.inventory[4],
      headline: 'Mencari Driver',
      subtitle: ride.isBackendSession
          ? 'Matching memakai Driver fiktif pada backend simulasi lokal.'
          : 'Matching Driver disimulasikan secara lokal. Tidak ada Driver atau backend bersama yang dihubungi.',
      actions: [
        IconButton(
          icon: const Icon(Icons.help_outline),
          tooltip: 'Bantuan',
          onPressed: () => context.push(CustomerRoutes.help),
        ),
      ],
      bottomBar: AppSecondaryButton(
        key: const Key('ride_searching_cancel'),
        label: 'Batalkan pesanan',
        onPressed: _openCancel,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RideStatusStepper(status: order.status),
          const SizedBox(height: AppSpacing.lg),
          LoadingStateView(
            message: ride.isBackendSession
                ? 'Menunggu Driver fiktif yang berstatus Online...'
                : 'Mencari Driver terdekat (simulasi)...',
          ),
          const SizedBox(height: AppSpacing.lg),
          RideRouteSummary(
            pickup: order.pickup,
            destination: order.destination,
          ),
          const SizedBox(height: AppSpacing.lg),
          if (!ride.isBackendSession) ...[
            RideNoticeCard(
              icon: Icons.science_outlined,
              title: 'Kontrol simulasi',
              message: 'Pilih salah satu hasil simulasi untuk menguji pemulihan pencarian tanpa Driver.',
              tone: StatusTone.info,
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                AppChip(
                  label: 'Simulasi tidak ditemukan',
                  selected: false,
                  onTap: () => ride.failSearch(
                    order.id,
                    DemoDriverSearchOutcome.notFound,
                  ),
                ),
                AppChip(
                  label: 'Simulasi timeout',
                  selected: false,
                  onTap: () => ride.failSearch(
                    order.id,
                    DemoDriverSearchOutcome.timedOut,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDriverFound(BuildContext context, RideOrder order) {
    final ride = RideScope.of(context);
    final isAssigned = order.status == RideOrderStatus.driverAssigned;
    final driver = order.driver;

    return RideScreenShell(
      spec: CustomerRoutes.inventory[4],
      headline: 'Mencari Driver',
      subtitle: ride.isBackendSession
          ? 'Driver simulasi telah menerima pesanan.'
          : 'Driver demo ditemukan. Lanjutkan ke pelacakan perjalanan.',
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
            key: const Key('ride_searching_track'),
            label: 'Lihat Pelacakan Perjalanan',
            icon: Icons.navigation_outlined,
            onPressed: () => context.push('/ride/pickup/${order.id}'),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppSecondaryButton(label: 'Batalkan pesanan', onPressed: _openCancel),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RideStatusStepper(status: order.status),
          const SizedBox(height: AppSpacing.lg),
          RideNoticeCard(
            icon: Icons.check_circle_outline,
            title: ride.isBackendSession
                ? 'Driver simulasi ditemukan'
                : 'Driver ditemukan (Demo)',
            message: isAssigned
                ? 'Driver demo menerima pesanan dan bersiap menuju titik '
                      'jemput.'
                : 'Status perjalanan sudah berlanjut.',
            tone: StatusTone.success,
          ),
          if (driver != null) ...[
            const SizedBox(height: AppSpacing.md),
            RideDriverCard(driver: driver),
          ],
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

  Widget _buildNotFound(BuildContext context) {
    final ride = RideScope.of(context);
    final order = ride.getOrder(widget.orderId);
    final timedOut = order?.isDriverSearchTimedOut ?? false;

    return RideScreenShell(
      spec: CustomerRoutes.inventory[4],
      headline: 'Mencari Driver',
      subtitle: ride.isBackendSession
          ? 'Pencarian simulasi selesai setelah batas waktu tanpa Driver fiktif.'
          : 'Pencarian berakhir tanpa Driver. Pemulihan mengikuti alur demo lokal.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RideNoticeCard(
            icon: Icons.search_off,
            title: timedOut
                ? 'Batas waktu pencarian'
                : 'Driver tidak ditemukan',
            message: ride.isBackendSession
                ? 'Tidak ada Driver simulasi Online yang menerima pesanan dalam 10 menit.'
                : timedOut
                ? 'Pencarian demo berakhir karena batas waktu simulasi. Batas waktu nyata mengikuti keputusan D-13/D-23.'
                : 'Tidak ada Driver demo yang menerima pesanan ini.',
            tone: StatusTone.warning,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppPrimaryButton(
            key: const Key('ride_searching_retry'),
            label: ride.isBackendSession
                ? 'Buat Pesanan Baru'
                : 'Cari Driver Lagi',
            icon: Icons.refresh,
            onPressed: ride.isBackendSession
                ? () => context.go(CustomerRoutes.rideDestination)
                : () => ride.retrySearch(widget.orderId),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppSecondaryButton(
            label: 'Ganti Layanan',
            onPressed: () => context.push(CustomerRoutes.rideConfirm),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppSecondaryButton(
            label: 'Kembali ke Beranda',
            onPressed: () => context.go(CustomerRoutes.home),
          ),
          const SizedBox(height: AppSpacing.lg),
          const RideNoticeCard(
            icon: Icons.info_outline,
            title: 'Tanpa aksi batal',
            message:
                'Status ini sudah terminal, sehingga tidak ada tombol '
                '"Batalkan pesanan" sesuai alur pemulihan.',
          ),
        ],
      ),
    );
  }
}
