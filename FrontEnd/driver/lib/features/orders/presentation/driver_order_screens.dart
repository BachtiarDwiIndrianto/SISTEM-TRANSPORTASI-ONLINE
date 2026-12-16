import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/driver_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_states.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../common/driver_screen_shell.dart';
import '../../driver/models/driver_models.dart';
import '../../driver/state/driver_scope.dart';

class DriverOfferScreen extends StatelessWidget {
  const DriverOfferScreen({super.key, required this.offerId});

  final String offerId;

  @override
  Widget build(BuildContext context) {
    final driver = DriverScope.of(context);
    final order = driver.orderById(offerId);
    if (order == null) {
      return DriverScreenShell(
        title: 'Penawaran Order',
        child: ErrorStateView(
          title: 'Penawaran tidak ditemukan',
          message: 'Order demo ini tidak ada pada sesi aktif.',
          onRetry: () => context.go(DriverRoutes.home),
        ),
      );
    }

    final isOperational = order.service.hasDriverFlow;
    final isEligible =
        isOperational && order.service == driver.activeVehicle?.type;
    final canRespond =
        driver.isOnlineDemo &&
        isEligible &&
        order.status == DriverOrderStatus.offered;
    return DriverScreenShell(
      title: 'Permintaan Order',
      subtitle: 'Permintaan ini berasal dari fixture DEMO lokal, bukan pelanggan sungguhan.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  order.service.label,
                  style: AppTypography.headlineSm,
                ),
              ),
              StatusBadge(
                label: order.service.code,
                icon: Icons.route_outlined,
                tone: isOperational ? StatusTone.info : StatusTone.warning,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const GatedNoticeBanner(
            gateId: 'TD-12',
            title: 'Matching sungguhan nonaktif',
            description: 'Penawaran ini hanya fixture lokal. Tidak ada assignment atau pencocokan Driver di server.',
          ),
          const SizedBox(height: AppSpacing.md),
          DriverInfoCard(
            title: 'Pelanggan fiktif',
            value: order.customerName,
            icon: Icons.person_outline,
          ),
          const SizedBox(height: AppSpacing.sm),
          DriverInfoCard(
            title: 'Titik jemput',
            value: order.pickupAddress,
            icon: Icons.my_location,
          ),
          const SizedBox(height: AppSpacing.sm),
          DriverInfoCard(
            title: order.service == DriverService.food
                ? 'Merchant / informasi antar'
                : 'Tujuan',
            value: order.service == DriverService.food
                ? '${order.merchantName ?? 'Belum tersedia'} · ${order.destinationAddress}'
                : order.destinationAddress,
            icon: Icons.place_outlined,
          ),
          if (order.itemSummary != null ||
              order.packageDescription != null) ...[
            const SizedBox(height: AppSpacing.sm),
            DriverInfoCard(
              title: order.service == DriverService.food
                  ? 'Ringkasan item'
                  : 'Ringkasan barang',
              value:
                  order.itemSummary ??
                  order.packageDescription ??
                  'Belum tersedia',
              icon: Icons.inventory_2_outlined,
            ),
          ],
          if (order.note != null) ...[
            const SizedBox(height: AppSpacing.sm),
            DriverInfoCard(
              title: 'Catatan pesanan DEMO',
              value: order.note!,
              icon: Icons.notes_outlined,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          if (!isOperational)
            const GatedNoticeBanner(
              gateId: 'CR-001 / TD-12',
              title: 'Transisi layanan belum ditetapkan',
              description: 'Informasi Makanan/Kirim hanya ditampilkan. Terima, tolak, dan proses layanan tetap nonaktif sampai state dan kapabilitas layanan disahkan.',
            )
          else if (!isEligible)
            const GatedNoticeBanner(
              gateId: 'TD-36',
              title: 'Kendaraan aktif tidak cocok',
              description: 'Pilih jenis kendaraan yang cocok saat memulai sesi Driver DEMO.',
            )
          else if (!driver.isOnlineDemo)
            const GatedNoticeBanner(
              gateId: 'DEMO',
              title: 'Mode DEMO sedang Offline',
              description: 'Aktifkan mode Online DEMO dari Beranda untuk memproses penawaran lokal.',
            ),
          if (isOperational) ...[
            const SizedBox(height: AppSpacing.md),
            AppPrimaryButton(
              key: const Key('driver_offer_accept'),
              label: 'Terima Order DEMO',
              icon: Icons.check_circle_outline,
              onPressed: canRespond
                  ? () => _confirmTransition(
                      context,
                      title: 'Terima fixture DEMO?',
                      message: 'Status hanya berubah pada data lokal. Penawaran bukan matching atau order sungguhan.',
                      onConfirm: () {
                        if (driver.acceptOffer(order.id)) {
                          context.go(
                            DriverRoutes.tripPickupPattern.replaceFirst(
                              ':orderId',
                              Uri.encodeComponent(order.id),
                            ),
                          );
                        }
                      },
                    )
                  : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppSecondaryButton(
              key: const Key('driver_offer_decline'),
              label: 'Tolak penawaran DEMO',
              icon: Icons.close,
              onPressed: canRespond
                  ? () => _confirmTransition(
                      context,
                      title: 'Tutup penawaran DEMO?',
                      message: 'Status hanya berubah pada fixture lokal. Ini bukan pembatalan order pelanggan.',
                      onConfirm: () {
                        if (driver.declineOffer(order.id)) {
                          context.go(DriverRoutes.home);
                        }
                      },
                    )
                  : null,
            ),
          ],
          if (order.status != DriverOrderStatus.offered) ...[
            const SizedBox(height: AppSpacing.md),
            StatusBadge(
              label: order.status.label,
              icon: Icons.info_outline,
              tone: StatusTone.neutral,
            ),
          ],
        ],
      ),
    );
  }
}

class DriverPickupScreen extends StatelessWidget {
  const DriverPickupScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final driver = DriverScope.of(context);
    final order = driver.orderById(orderId);
    if (order == null || order.status != DriverOrderStatus.enRoute) {
      return DriverScreenShell(
        title: 'Menuju Penjemputan',
        child: EmptyStateView(
          title: order == null
              ? 'Order DEMO tidak ditemukan'
              : 'Order tidak berada pada status penjemputan',
          description: order == null
              ? 'Order ini tidak tersedia pada sesi aktif. Fixture tidak dibuat otomatis.'
              : 'Status order pada sesi ini sudah berubah. Buka status aktif dari Beranda DEMO.',
          actionLabel: 'Kembali ke Beranda',
          onAction: () => context.go(DriverRoutes.home),
        ),
      );
    }

    return DriverScreenShell(
      title: 'Menuju Penjemputan',
      subtitle: 'Menuju titik jemput pada simulasi lokal. Posisi perangkat tidak digunakan.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _OrderSummary(order: order),
          const SizedBox(height: AppSpacing.md),
          const _DemoRoutePanel(
            stage: 'Menuju penjemputan · DEMO',
            detail: 'Diagram statis untuk simulasi. Tidak ada peta aktif atau tracking.',
          ),
          const SizedBox(height: AppSpacing.lg),
          const GatedNoticeBanner(
            gateId: 'TD-13',
            title: 'Status tiba dan pembatalan tetap nonaktif',
            description: 'Tidak ada aksi Driver tiba atau pelanggan dijemput. Kontrol di bawah hanya mengganti tampilan state simulasi; TD-13 tetap gated.',
          ),
          const SizedBox(height: AppSpacing.lg),
          AppPrimaryButton(
            key: const Key('driver_start_trip'),
            label: 'Lanjut ke tampilan perjalanan DEMO',
            icon: Icons.play_arrow,
            height: 56,
            onPressed: () => _confirmTransition(
              context,
              title: 'Lanjutkan simulasi?',
              message: 'Hanya state lokal yang berubah ke IN_TRIP DEMO. Ini tidak menandai Driver tiba atau pelanggan dijemput.',
              onConfirm: () {
                if (driver.startTrip(order.id)) {
                  context.go(
                    DriverRoutes.samplePath(DriverRoutes.tripInTripPattern)
                        .replaceFirst('order-001', order.id),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class DriverInTripScreen extends StatelessWidget {
  const DriverInTripScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final driver = DriverScope.of(context);
    final order = driver.orderById(orderId);
    if (order == null || order.status != DriverOrderStatus.inTrip) {
      return DriverScreenShell(
        title: 'Perjalanan Berlangsung',
        child: EmptyStateView(
          title: order == null
              ? 'Order DEMO tidak ditemukan'
              : 'Perjalanan DEMO belum dimulai',
          description: order == null
              ? 'Order ini tidak tersedia pada sesi aktif. Fixture tidak dibuat otomatis.'
              : 'Buka Menuju Penjemputan untuk melihat alur simulasi.',
          actionLabel: 'Kembali ke Beranda',
          onAction: () => context.go(DriverRoutes.home),
        ),
      );
    }

    return DriverScreenShell(
      title: 'Perjalanan Berlangsung',
      subtitle: 'Status perjalanan hanya tersimpan pada sesi DEMO lokal.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _OrderSummary(order: order),
          const SizedBox(height: AppSpacing.md),
          const _DemoRoutePanel(
            stage: 'Perjalanan berlangsung · DEMO',
            detail: 'Ilustrasi rute statis. Tidak ada navigasi, jarak, atau pelacakan.',
          ),
          const SizedBox(height: AppSpacing.lg),
          const GatedNoticeBanner(
            gateId: 'TD-37',
            title: 'Lokasi tidak dilacak',
            description: 'Status ini bukan tracking perjalanan sungguhan. GPS, navigasi, dan foreground service tidak berjalan.',
          ),
          const SizedBox(height: AppSpacing.md),
          const AppCard(
            backgroundColor: AppColors.navySoft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.health_and_safety_outlined,
                  color: AppColors.navyPrimary,
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Info keselamatan DEMO: aplikasi ini tidak menghubungi layanan darurat. Gunakan saluran resmi setempat bila diperlukan.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppPrimaryButton(
            key: const Key('driver_complete_trip'),
            label: 'Selesaikan Perjalanan DEMO',
            icon: Icons.check_circle_outline,
            height: 56,
            onPressed: () => _confirmTransition(
              context,
              title: 'Selesaikan perjalanan DEMO?',
              message: 'Hanya status perjalanan lokal yang berubah. Pembayaran tetap PENDING dan tidak ada uang yang dicatat.',
              onConfirm: () {
                if (driver.completeTrip(order.id)) {
                  context.go(
                    DriverRoutes.tripSummaryPattern.replaceFirst(
                      ':orderId',
                      Uri.encodeComponent(order.id),
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class DriverTripSummaryScreen extends StatelessWidget {
  const DriverTripSummaryScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final driver = DriverScope.of(context);
    final order = driver.orderById(orderId);
    if (order == null || order.status != DriverOrderStatus.completed) {
      return DriverScreenShell(
        title: 'Ringkasan Perjalanan',
        child: EmptyStateView(
          title: 'Ringkasan belum tersedia',
          description: 'Order belum selesai pada sesi DEMO.',
          actionLabel: 'Kembali ke Beranda',
          onAction: () => context.go(DriverRoutes.home),
        ),
      );
    }

    return DriverScreenShell(
      title: 'Ringkasan & Tunai',
      subtitle:
          'Penyelesaian layanan dan status pembayaran adalah dua hal terpisah.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _OrderSummary(order: order),
          const SizedBox(height: AppSpacing.md),
          const StatusBadge(
            label: 'LAYANAN SELESAI · DEMO',
            icon: Icons.check_circle_outline,
            tone: StatusTone.success,
          ),
          const SizedBox(height: AppSpacing.md),
          const GatedNoticeBanner(
            gateId: 'TD-11 / TD-14',
            title: 'Tarif dan konfirmasi Tunai belum tersedia',
            description: 'Tidak ada nominal yang dihitung lokal. Status pembayaran tetap PENDING dan tombol konfirmasi tidak diaktifkan.',
          ),
          const SizedBox(height: AppSpacing.md),
          const DriverInfoCard(
            title: 'Metode',
            value: 'Tunai (informasi DEMO)',
          ),
          const SizedBox(height: AppSpacing.sm),
          DriverInfoCard(
            title: 'Status pembayaran',
            value: order.paymentStatus.label,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppPrimaryButton(
            label: 'Kembali ke Beranda',
            icon: Icons.home_outlined,
            onPressed: () => context.go(DriverRoutes.home),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppSecondaryButton(
            key: const Key('driver_summary_history_button'),
            label: 'Lihat Detail Riwayat',
            onPressed: () => context.push(
              DriverRoutes.samplePath(DriverRoutes.historyDetailPattern)
                  .replaceFirst('order-001', order.id),
            ),
          ),
        ],
      ),
    );
  }
}

class _DemoRoutePanel extends StatelessWidget {
  const _DemoRoutePanel({required this.stage, required this.detail});

  final String stage;
  final String detail;

  @override
  Widget build(BuildContext context) => AppCard(
    backgroundColor: AppColors.navySoft,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const StatusBadge(
          label: 'PETA STATIS · DEMO',
          icon: Icons.map_outlined,
          tone: StatusTone.info,
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                const Icon(
                  Icons.radio_button_checked,
                  color: AppColors.navyPrimary,
                ),
                Container(width: 2, height: 28, color: AppColors.accent),
                const Icon(Icons.location_on_outlined, color: AppColors.accent),
              ],
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(stage, style: AppTypography.titleMd),
                  const SizedBox(height: AppSpacing.sm),
                  Text(detail, style: AppTypography.bodySmall),
                  const SizedBox(height: AppSpacing.sm),
                  const Text(
                    'Diagram statis · tidak menggunakan lokasi perangkat',
                    style: AppTypography.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _OrderSummary extends StatelessWidget {
  const _OrderSummary({required this.order});

  final DriverOrder order;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${order.service.label} · ${order.id}',
              style: AppTypography.titleLg,
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Pelanggan fiktif', style: AppTypography.labelMd),
            const SizedBox(height: AppSpacing.xs),
            Text(order.customerName),
            const SizedBox(height: AppSpacing.md),
            Text('Penjemputan', style: AppTypography.labelMd),
            const SizedBox(height: AppSpacing.xs),
            Text(order.pickupAddress),
            const SizedBox(height: AppSpacing.md),
            Text('Tujuan', style: AppTypography.labelMd),
            const SizedBox(height: AppSpacing.xs),
            Text(order.destinationAddress),
          ],
        ),
      ),
    ],
  );
}

Future<void> _confirmTransition(
  BuildContext context, {
  required String title,
  required String message,
  required VoidCallback onConfirm,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Kembali'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Konfirmasi DEMO'),
        ),
      ],
    ),
  );
  if (confirmed == true && context.mounted) onConfirm();
}
