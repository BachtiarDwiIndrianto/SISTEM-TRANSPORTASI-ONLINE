import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import 'package:file_picker/file_picker.dart';

import '../../../core/network/api_client.dart';
import '../../../core/router/driver_routes.dart';
import '../../../core/services/api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_states.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../common/driver_screen_shell.dart';
import '../../driver/models/driver_models.dart';
import '../../driver/state/driver_app_controller.dart';
import '../../driver/state/driver_scope.dart';
import 'driver_order_map.dart';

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
          message: driver.hasBackendSession
              ? 'Penawaran ini sudah tidak tersedia atau telah diambil driver lain.'
              : 'Order demo ini tidak ada pada sesi aktif.',
          onRetry: () => context.go(DriverRoutes.home),
        ),
      );
    }

    final isDemo = order.isDemo;
    final isLocalSimulation =
        driver.profile?.email.endsWith('@simulasi.test') == true;
    final isOperational =
        order.service.hasDriverFlow ||
        (!isDemo && order.service.isFoodDelivery);
    final isEligible =
        isOperational &&
        (!isDemo || order.service == driver.activeVehicle?.type);
    final canRespond =
        driver.isOnlineDemo &&
        isEligible &&
        order.status == DriverOrderStatus.offered &&
        !driver.isBusy;

    return DriverScreenShell(
      title: 'Permintaan Order',
      subtitle: isDemo
          ? 'Permintaan ini berasal dari fixture DEMO lokal, bukan pelanggan sungguhan.'
          : isLocalSimulation
          ? 'Tawaran dari backend simulasi lokal dengan data fiktif (${order.displayCode}).'
          : 'Tawaran pesanan melalui backend (${order.displayCode}).',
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
          if (isDemo) ...[
            const GatedNoticeBanner(
              gateId: 'TD-12',
              title: 'Matching sungguhan nonaktif',
              description: 'Penawaran ini hanya fixture lokal. Tidak ada assignment atau pencocokan Driver di server.',
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          DriverInfoCard(
            title: isDemo ? 'Pelanggan fiktif' : 'Pelanggan',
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
          if (order.note != null && order.note!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            DriverInfoCard(
              title: isDemo ? 'Catatan pesanan DEMO' : 'Catatan pelanggan',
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
              description:
                  'Pilih jenis kendaraan yang cocok saat memulai sesi Driver.',
            )
          else if (!driver.isOnlineDemo)
            GatedNoticeBanner(
              gateId: isDemo ? 'DEMO' : 'ONLINE',
              title: isDemo
                  ? 'Mode DEMO sedang Offline'
                  : 'Status sedang Offline',
              description: isDemo
                  ? 'Aktifkan mode Online DEMO dari Beranda untuk memproses penawaran lokal.'
                  : 'Aktifkan status ONLINE dari Beranda untuk merespons penawaran.',
            ),
          if (isOperational) ...[
            const SizedBox(height: AppSpacing.md),
            AppPrimaryButton(
              key: const Key('driver_offer_accept'),
              label: isDemo ? 'Terima Order DEMO' : 'Terima Pesanan',
              icon: Icons.check_circle_outline,
              isLoading: driver.isBusy,
              onPressed: canRespond
                  ? () => _confirmTransition(
                      context,
                      title: isDemo
                          ? 'Terima fixture DEMO?'
                          : 'Terima pesanan ${order.displayCode}?',
                      message: isDemo
                          ? 'Status hanya berubah pada data lokal. Penawaran bukan matching atau order sungguhan.'
                          : isLocalSimulation
                          ? 'Pesanan fiktif akan diklaim pada backend simulasi lokal.'
                          : 'Pesanan akan diklaim untuk akun Anda di backend.',
                      confirmLabel: isDemo ? 'Konfirmasi DEMO' : 'Terima',
                      onConfirm: () async {
                        final err = await driver.acceptOfferAsync(order.id);
                        if (!context.mounted) return;
                        if (err != null) {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text(err)));
                          return;
                        }
                        context.go(
                          DriverRoutes.tripPickupPattern.replaceFirst(
                            ':orderId',
                            Uri.encodeComponent(order.id),
                          ),
                        );
                      },
                    )
                  : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppSecondaryButton(
              key: const Key('driver_offer_decline'),
              label: isDemo ? 'Tolak penawaran DEMO' : 'Tolak penawaran',
              icon: Icons.close,
              onPressed: canRespond
                  ? () => _confirmTransition(
                      context,
                      title: isDemo
                          ? 'Tutup penawaran DEMO?'
                          : 'Tolak penawaran ${order.displayCode}?',
                      message: isDemo
                          ? 'Status hanya berubah pada fixture lokal. Ini bukan pembatalan order pelanggan.'
                          : 'Penawaran akan ditandai ditolak pada akun Anda.',
                      confirmLabel: isDemo ? 'Konfirmasi DEMO' : 'Tolak',
                      onConfirm: () async {
                        final err = await driver.declineOfferAsync(order.id);
                        if (!context.mounted) return;
                        if (err != null) {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text(err)));
                          return;
                        }
                        context.go(DriverRoutes.home);
                      },
                    )
                  : null,
            ),
          ],
          if (order.status != DriverOrderStatus.offered) ...[
            const SizedBox(height: AppSpacing.md),
            StatusBadge(
              label: order.status.labelFor(isDemo: isDemo),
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
    final isPickupStage =
        order != null &&
        (order.status == DriverOrderStatus.accepted ||
            order.status == DriverOrderStatus.enRoute ||
            order.status == DriverOrderStatus.arrived);

    if (!isPickupStage) {
      return DriverScreenShell(
        title: 'Menuju Penjemputan',
        child: EmptyStateView(
          title: order == null
              ? 'Order tidak ditemukan'
              : 'Order tidak berada pada status penjemputan',
          description: order == null
              ? 'Order ini tidak tersedia pada sesi aktif.'
              : 'Status order pada sesi ini sudah berubah. Buka status aktif dari Beranda.',
          actionLabel: 'Kembali ke Beranda',
          onAction: () => context.go(DriverRoutes.home),
        ),
      );
    }

    final isDemo = order.isDemo;
    final isLocalSimulation =
        driver.profile?.email.endsWith('@simulasi.test') == true;
    final isCr001 = !isDemo && order.service.isFoodDelivery;
    final needsStartPickup =
        !isDemo && order.status == DriverOrderStatus.accepted;
    final needsMarkArrived =
        !isDemo && order.status == DriverOrderStatus.enRoute;

    return DriverScreenShell(
      title: 'Menuju Penjemputan',
      subtitle: isDemo
          ? 'Menuju titik jemput pada simulasi lokal. Posisi perangkat tidak digunakan.'
          : isLocalSimulation
          ? 'Pesanan fiktif ${order.displayCode} · ${order.status.labelFor(isDemo: false)}.'
          : 'Pesanan ${order.displayCode} · status ${order.status.labelFor(isDemo: false)}.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _OrderSummary(order: order),
          const SizedBox(height: AppSpacing.md),
          if (!isDemo && !isLocalSimulation) ...[
            DriverOrderMap(order: order),
            const SizedBox(height: AppSpacing.md),
          ] else if (isLocalSimulation) ...[
            const AppCard(
              child: Text(
                'Rute fixture bergerak mengikuti tahap perjalanan. GPS perangkat dan peta jaringan tidak digunakan.',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          _RoutePanel(
            isDemo: isDemo,
            stage: isDemo
                ? 'Menuju penjemputan · DEMO'
                : (needsStartPickup
                      ? 'Pesanan diterima (ACCEPTED)'
                      : needsMarkArrived
                      ? 'Menuju penjemputan (DRIVER_EN_ROUTE)'
                      : isCr001
                      ? 'Tiba di titik jemput (DRIVER_ARRIVED)'
                      : 'Driver tiba di titik jemput (DRIVER_ARRIVED)'),
            detail: isDemo
                ? 'Diagram statis untuk simulasi. Tidak ada peta aktif atau tracking.'
                : isLocalSimulation
                ? 'Rute bergerak memakai replay koordinat fixture tanpa GPS perangkat.'
                : 'Peta menampilkan titik jemput, tujuan, dan rute yang dihitung backend.',
          ),
          const SizedBox(height: AppSpacing.lg),
          if (!isDemo && !isLocalSimulation) ...[
            _DriverOrderChatButton(order: order),
            const SizedBox(height: AppSpacing.md),
          ],
          if (isDemo) ...[
            const GatedNoticeBanner(
              gateId: 'DEMO',
              title: 'Status lokal tidak dikirim ke backend',
              description: 'Tahap Driver tiba tersedia pada sesi backend. Sesi DEMO hanya memperagakan perpindahan layar.',
            ),
            const SizedBox(height: AppSpacing.lg),
          ] else if (isLocalSimulation) ...[
            const GatedNoticeBanner(
              gateId: 'TD-37',
              title: 'Replay rute fixture aktif',
              description: 'Posisi pada layar pelanggan bergerak mengikuti tahap pesanan. GPS perangkat tidak digunakan.',
            ),
            const SizedBox(height: AppSpacing.sm),
          ] else ...[
            _DriverLocationPublisher(driver: driver, orderId: order.id),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (needsStartPickup)
            AppPrimaryButton(
              key: const Key('driver_start_pickup'),
              label: 'Mulai Menuju Penjemputan',
              icon: Icons.directions_bike,
              height: 56,
              isLoading: driver.isBusy,
              onPressed: () async {
                final err = await driver.startPickupAsync(order.id);
                if (!context.mounted) return;
                if (err != null) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(err)));
                }
              },
            )
          else if (needsMarkArrived)
            AppPrimaryButton(
              key: const Key('driver_mark_arrived'),
              label: 'Driver Tiba di Titik Jemput',
              icon: Icons.location_on_outlined,
              height: 56,
              isLoading: driver.isBusy,
              onPressed: () async {
                final err = await driver.markArrivedAsync(order.id);
                if (!context.mounted) return;
                if (err != null) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(err)));
                }
              },
            )
          else if (isCr001)
            AppPrimaryButton(
              key: const Key('driver_pickup_package'),
              label: order.service == DriverService.food
                  ? 'Tandai Makanan Dijemput'
                  : 'Tandai Paket Dijemput',
              icon: Icons.inventory_2_outlined,
              height: 56,
              isLoading: driver.isBusy,
              onPressed: () async {
                final err = await driver.pickUpPackageAsync(order.id);
                if (!context.mounted) return;
                if (err != null) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(err)));
                  return;
                }
                context.go(
                  DriverRoutes.tripInTripPattern.replaceFirst(
                    ':orderId',
                    Uri.encodeComponent(order.id),
                  ),
                );
              },
            )
          else
            AppPrimaryButton(
              key: const Key('driver_start_trip'),
              label: isDemo
                  ? 'Lanjut ke tampilan perjalanan DEMO'
                  : 'Mulai Perjalanan',
              icon: Icons.play_arrow,
              height: 56,
              isLoading: driver.isBusy,
              onPressed: () => _confirmTransition(
                context,
                title: isDemo ? 'Lanjutkan simulasi?' : 'Mulai perjalanan?',
                message: isDemo
                    ? 'Hanya state lokal yang berubah ke IN_TRIP DEMO. Ini tidak menandai Driver tiba atau pelanggan dijemput.'
                    : 'Status pesanan di Supabase akan berubah menjadi IN_TRIP.',
                confirmLabel: isDemo ? 'Konfirmasi DEMO' : 'Mulai',
                onConfirm: () async {
                  final err = await driver.startTripAsync(order.id);
                  if (!context.mounted) return;
                  if (err != null) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(err)));
                    return;
                  }
                  context.go(
                    DriverRoutes.tripInTripPattern.replaceFirst(
                      ':orderId',
                      Uri.encodeComponent(order.id),
                    ),
                  );
                },
              ),
            ),
          if (!isDemo && !isCr001) ...[
            const SizedBox(height: AppSpacing.sm),
            AppSecondaryButton(
              key: const Key('driver_cancel_order'),
              label: 'Batalkan Pesanan',
              icon: Icons.cancel_outlined,
              onPressed: driver.isBusy
                  ? null
                  : () => _confirmDriverCancellation(context, driver, order),
            ),
          ],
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
              ? 'Order tidak ditemukan'
              : 'Perjalanan belum dimulai',
          description: order == null
              ? 'Order ini tidak tersedia pada sesi aktif.'
              : 'Buka Menuju Penjemputan untuk memulai perjalanan.',
          actionLabel: 'Kembali ke Beranda',
          onAction: () => context.go(DriverRoutes.home),
        ),
      );
    }

    final isDemo = order.isDemo;
    final isLocalSimulation =
        driver.profile?.email.endsWith('@simulasi.test') == true;
    final isCr001 = !isDemo && order.service.isFoodDelivery;
    final isPackagePickedUp = order.backendStatus == 'PICKED_UP';
    final isPackageInTransit = order.backendStatus == 'IN_TRANSIT';

    return DriverScreenShell(
      title: 'Perjalanan Berlangsung',
      subtitle: isDemo
          ? 'Status perjalanan hanya tersimpan pada sesi DEMO lokal.'
          : 'Pesanan ${order.displayCode} · ${order.backendStatus ?? 'IN_TRIP'}.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _OrderSummary(order: order),
          const SizedBox(height: AppSpacing.md),
          if (!isDemo && !isLocalSimulation) ...[
            DriverOrderMap(order: order),
            const SizedBox(height: AppSpacing.md),
          ] else if (isLocalSimulation) ...[
            const AppCard(
              child: Text(
                'Peta ilustrasi lokal. GPS perangkat dan peta jaringan tidak digunakan.',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          _RoutePanel(
            isDemo: isDemo,
            stage: isDemo
                ? 'Perjalanan berlangsung · DEMO'
                : isCr001
                ? (isPackagePickedUp
                      ? 'Barang sudah dijemput'
                      : 'Dalam pengantaran')
                : 'Perjalanan berlangsung (IN_TRIP)',
            detail: isDemo
                ? 'Ilustrasi rute statis. Tidak ada navigasi, jarak, atau pelacakan.'
                : isLocalSimulation
                ? 'Rute memakai koordinat fiktif. Lokasi perangkat tidak dibaca atau dikirim.'
                : 'Lokasi Anda dibagikan kepada pelanggan selama perjalanan aktif.',
          ),
          const SizedBox(height: AppSpacing.lg),
          if (isDemo) ...[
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
          ] else if (isLocalSimulation) ...[
            const GatedNoticeBanner(
              gateId: 'TD-37',
              title: 'Replay rute fixture aktif',
              description: 'Posisi pada layar pelanggan bergerak mengikuti tahap pengantaran. GPS perangkat tidak digunakan.',
            ),
          ] else if (isLocalSimulation) ...[
            const GatedNoticeBanner(
              gateId: 'TD-37',
              title: 'Replay rute fixture aktif',
              description: 'Titik perjalanan dibagikan dari replay rute backend. GPS perangkat tidak digunakan.',
            ),
          ] else ...[
            _DriverLocationPublisher(driver: driver, orderId: order.id),
          ],
          const SizedBox(height: AppSpacing.lg),
          if (isCr001 && isPackagePickedUp)
            AppPrimaryButton(
              key: const Key('driver_start_service_delivery'),
              label: 'Mulai Pengantaran',
              icon: Icons.directions_bike,
              height: 56,
              isLoading: driver.isBusy,
              onPressed: () async {
                final err = await driver.startServiceDeliveryAsync(order.id);
                if (!context.mounted) return;
                if (err != null) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(err)));
                }
              },
            )
          else if (isCr001 &&
              order.service == DriverService.delivery &&
              isPackageInTransit) ...[
            AppSecondaryButton(
              key: const Key('driver_upload_delivery_proof'),
              label: 'Unggah Foto Bukti Serah-Terima',
              icon: Icons.photo_camera_outlined,
              onPressed: () async {
                final picked = await FilePicker.pickFiles(
                  type: FileType.custom,
                  allowedExtensions: const ['jpg', 'jpeg', 'png'],
                );
                if (!context.mounted || picked.isEmpty) return;
                final file = picked.first;
                final bytes = await file.readAsBytes();
                if (!context.mounted) return;
                if (bytes.isEmpty || bytes.length > 5 * 1024 * 1024) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Pilih foto JPG/PNG maksimal 5 MB.'),
                    ),
                  );
                  return;
                }
                try {
                  await ApiService.instance.driver.uploadDeliveryProof(
                    orderId: order.id,
                    fileBytes: bytes,
                    mimeType: file.extension?.toLowerCase() == 'png'
                        ? 'image/png'
                        : 'image/jpeg',
                  );
                  if (context.mounted)
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Foto bukti tersimpan privat.'),
                      ),
                    );
                } catch (_) {
                  if (context.mounted)
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Foto belum dapat diunggah. Coba lagi.'),
                      ),
                    );
                }
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            AppPrimaryButton(
              key: const Key('driver_complete_trip'),
              label: 'Tandai Pesanan Terkirim',
              icon: Icons.check_circle_outline,
              height: 56,
              isLoading: driver.isBusy,
              onPressed: () => _confirmTransition(
                context,
                title: 'Tandai pesanan ${order.displayCode} terkirim?',
                message: 'Pastikan foto bukti serah-terima sudah diunggah sebelum menutup pesanan.',
                confirmLabel: 'Selesaikan',
                onConfirm: () async {
                  final err = await driver.completeServiceDeliveryAsync(
                    order.id,
                  );
                  if (!context.mounted) return;
                  if (err != null) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(err)));
                    return;
                  }
                  context.go(
                    DriverRoutes.tripSummaryPattern.replaceFirst(
                      ':orderId',
                      Uri.encodeComponent(order.id),
                    ),
                  );
                },
              ),
            ),
          ] else if (!isCr001 || isPackageInTransit)
            AppPrimaryButton(
              key: const Key('driver_complete_trip'),
              label: isCr001
                  ? 'Tandai Pesanan Terkirim'
                  : isDemo
                  ? 'Selesaikan Perjalanan DEMO'
                  : 'Selesaikan Perjalanan',
              icon: Icons.check_circle_outline,
              height: 56,
              isLoading: driver.isBusy,
              onPressed: () => _confirmTransition(
                context,
                title: isCr001
                    ? 'Tandai pesanan ${order.displayCode} terkirim?'
                    : isDemo
                    ? 'Selesaikan perjalanan DEMO?'
                    : 'Selesaikan perjalanan ${order.displayCode}?',
                message: isCr001
                    ? order.service == DriverService.delivery
                          ? 'Status berubah menjadi DELIVERED. Simulasi memakai nama penerima dari pesanan dan placeholder foto; tidak ada foto nyata yang disimpan.'
                          : 'Status pesanan akan berubah menjadi DELIVERED.'
                    : isDemo
                    ? 'Hanya status perjalanan lokal yang berubah. Pembayaran tetap PENDING dan tidak ada uang yang dicatat.'
                    : 'Status pesanan di Supabase akan diubah menjadi COMPLETED.',
                confirmLabel: isDemo ? 'Konfirmasi DEMO' : 'Selesaikan',
                onConfirm: () async {
                  final err = isCr001
                      ? await driver.completeServiceDeliveryAsync(order.id)
                      : await driver.completeTripAsync(order.id);
                  if (!context.mounted) return;
                  if (err != null) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(err)));
                    return;
                  }
                  context.go(
                    DriverRoutes.tripSummaryPattern.replaceFirst(
                      ':orderId',
                      Uri.encodeComponent(order.id),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _DriverOrderChatButton extends StatelessWidget {
  const _DriverOrderChatButton({required this.order});

  final DriverOrder order;

  @override
  Widget build(BuildContext context) => AppSecondaryButton(
    key: const Key('driver_order_open_chat'),
    label: 'Chat ${order.customerName}',
    icon: Icons.chat_outlined,
    onPressed: () => showDialog<void>(
      context: context,
      builder: (_) => _DriverOrderChatDialog(order: order),
    ),
  );
}

class _DriverOrderChatDialog extends StatefulWidget {
  const _DriverOrderChatDialog({required this.order});

  final DriverOrder order;

  @override
  State<_DriverOrderChatDialog> createState() => _DriverOrderChatDialogState();
}

class _DriverOrderChatDialogState extends State<_DriverOrderChatDialog> {
  final _input = TextEditingController();
  List<Map<String, Object?>> _messages = const [];
  Timer? _pollTimer;
  bool _loading = true;
  bool _sending = false;
  bool _started = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _loadMessages();
    _pollTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _loadMessages(),
    );
  }

  Future<void> _loadMessages() async {
    try {
      final messages = await DriverScope.of(context)
          .loadOrderMessages(widget.order.id);
      if (mounted)
        setState(() {
          _messages = messages;
          _error = null;
          _loading = false;
        });
    } catch (error) {
      if (mounted)
        setState(() {
          _error = error.toString();
          _loading = false;
        });
    }
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    final error = await DriverScope.of(context)
        .sendOrderMessage(orderId: widget.order.id, body: text);
    if (!mounted) return;
    if (error == null) {
      _input.clear();
      await _loadMessages();
    } else {
      setState(() => _error = error);
    }
    if (mounted) setState(() => _sending = false);
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Chat ${widget.order.customerName}'),
    content: SizedBox(
      width: 420,
      height: 360,
      child: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _messages.isEmpty
                ? const Center(
                    child: Text(
                      'Belum ada pesan. Mulai percakapan untuk koordinasi penjemputan.',
                    ),
                  )
                : ListView.builder(
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final message = _messages[index];
                      final mine =
                          message['senderRole']?.toString().toLowerCase() ==
                          'driver';
                      return Align(
                        alignment: mine
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 300),
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: mine
                                ? AppColors.navySoft
                                : AppColors.warmWell,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: Text(message['body']?.toString() ?? ''),
                        ),
                      );
                    },
                  ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                _error!,
                style: const TextStyle(color: AppColors.error),
              ),
            ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  maxLength: 1000,
                  minLines: 1,
                  maxLines: 3,
                  decoration: const InputDecoration(hintText: 'Tulis pesan'),
                  onSubmitted: (_) => _send(),
                ),
              ),
              IconButton(
                tooltip: 'Kirim pesan',
                onPressed: _sending ? null : _send,
                icon: _sending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send),
              ),
            ],
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Tutup'),
      ),
    ],
  );
}

class DriverTripSummaryScreen extends StatelessWidget {
  const DriverTripSummaryScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final driver = DriverScope.of(context);
    final order = driver.orderById(orderId);
    if (order == null ||
        (order.status != DriverOrderStatus.completed &&
            order.status != DriverOrderStatus.delivered)) {
      return DriverScreenShell(
        title: 'Ringkasan Perjalanan',
        child: EmptyStateView(
          title: 'Ringkasan belum tersedia',
          description: 'Order belum selesai pada sesi ini.',
          actionLabel: 'Kembali ke Beranda',
          onAction: () => context.go(DriverRoutes.home),
        ),
      );
    }

    final isDemo = order.isDemo;

    return DriverScreenShell(
      title: 'Ringkasan & Tunai',
      subtitle:
          'Penyelesaian layanan dan status pembayaran adalah dua hal terpisah.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _OrderSummary(order: order),
          const SizedBox(height: AppSpacing.md),
          StatusBadge(
            label: isDemo ? 'LAYANAN SELESAI · DEMO' : 'LAYANAN SELESAI',
            icon: Icons.check_circle_outline,
            tone: StatusTone.success,
          ),
          if (!isDemo && driver.hasBackendSession) ...[
            const SizedBox(height: AppSpacing.md),
            _DriverCustomerRating(orderId: order.id),
          ],
          const SizedBox(height: AppSpacing.md),
          if (order.amount == null) ...[
            const GatedNoticeBanner(
              gateId: 'TD-11 / TD-14',
              title: 'Tarif dan konfirmasi Tunai belum tersedia',
              description: 'Tidak ada nominal yang dihitung lokal. Status pembayaran tetap PENDING dan tombol konfirmasi tidak diaktifkan.',
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          DriverInfoCard(
            title: 'Metode',
            value: isDemo
                ? 'Tunai (informasi DEMO)'
                : '${order.paymentMethod} (Tunai)',
          ),
          const SizedBox(height: AppSpacing.sm),
          DriverInfoCard(
            title: 'Status pembayaran',
            value: order.paymentStatus.label,
          ),
          if (!isDemo &&
              order.amount != null &&
              order.paymentStatus != DriverPaymentStatus.paid) ...[
            const SizedBox(height: AppSpacing.md),
            AppPrimaryButton(
              key: const Key('driver_confirm_cash_payment'),
              label: 'Konfirmasi uang Tunai diterima',
              icon: Icons.payments_outlined,
              isLoading: driver.isBusy,
              onPressed: driver.isBusy
                  ? null
                  : () async {
                      final error = await driver.confirmCashPaymentAsync(
                        order.id,
                      );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            error ?? 'Pembayaran tercatat dari backend.',
                          ),
                        ),
                      );
                    },
            ),
          ],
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
              DriverRoutes.historyDetailPattern.replaceFirst(
                ':orderId',
                Uri.encodeComponent(order.id),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DriverCustomerRating extends StatefulWidget {
  const _DriverCustomerRating({required this.orderId});

  final String orderId;

  @override
  State<_DriverCustomerRating> createState() => _DriverCustomerRatingState();
}

class _DriverCustomerRatingState extends State<_DriverCustomerRating> {
  DriverAppController? _controller;
  int? _rating;
  bool _loading = true;
  bool _saving = false;
  bool _canEdit = true;
  String? _error;
  int? _retryRating;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) return;
    _controller = DriverScope.of(context);
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await _controller!.getOrderRating(widget.orderId);
      if (!mounted) return;
      setState(() {
        _rating = int.tryParse(data['rating']?.toString() ?? '');
        _canEdit = data['canEdit'] == true;
        _loading = false;
        _error = null;
        _retryRating = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Rating belum dapat dimuat.';
        _loading = false;
      });
    }
  }

  Future<void> _save(int value) async {
    if (_saving || !_canEdit) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _controller!.submitOrderRating(
        orderId: widget.orderId,
        rating: value,
      );
      if (!mounted) return;
      setState(() {
        _rating = value;
        _retryRating = null;
        _error = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _retryRating = value;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _retryRating = value;
        _error = 'Rating gagal disimpan. Coba lagi.';
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Beri rating Pelanggan', style: AppTypography.titleSm),
        const SizedBox(height: AppSpacing.xs),
        Text(
          _loading
              ? 'Memuat rating…'
              : _canEdit
              ? 'Rating digunakan dalam perhitungan SPK. Bisa diubah selama 24 jam.'
              : 'Waktu perubahan rating sudah berakhir.',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.charcoalMuted,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (_loading)
          const LinearProgressIndicator()
        else
          Wrap(
            spacing: AppSpacing.xs,
            children: List.generate(5, (index) {
              final value = index + 1;
              return IconButton(
                tooltip: '$value dari 5 bintang',
                onPressed: _saving || !_canEdit ? null : () => _save(value),
                icon: Icon(
                  value <= (_rating ?? 0) ? Icons.star : Icons.star_border,
                  color: AppColors.navyPrimary,
                ),
              );
            }),
          ),
        if (_saving) const LinearProgressIndicator(),
        if (_error != null)
          TextButton(
            onPressed: _retryRating != null
                ? () => _save(_retryRating!)
                : _load,
            child: const Text('Coba lagi'),
          ),
        if (_error != null)
          Text(
            _error!,
            style: AppTypography.bodySmall.copyWith(color: AppColors.error),
          ),
      ],
    ),
  );
}

class _RoutePanel extends StatelessWidget {
  const _RoutePanel({
    required this.isDemo,
    required this.stage,
    required this.detail,
  });

  final bool isDemo;
  final String stage;
  final String detail;

  @override
  Widget build(BuildContext context) => AppCard(
    backgroundColor: AppColors.navySoft,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StatusBadge(
          label: isDemo ? 'PETA STATIS · DEMO' : 'RUTE KOORDINAT',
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
                  if (isDemo) ...[
                    const SizedBox(height: AppSpacing.sm),
                    const Text(
                      'Diagram statis · tidak menggunakan lokasi perangkat',
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _DriverLocationPublisher extends StatefulWidget {
  const _DriverLocationPublisher({required this.driver, required this.orderId});

  final DriverAppController driver;
  final String orderId;

  @override
  State<_DriverLocationPublisher> createState() =>
      _DriverLocationPublisherState();
}

class _DriverLocationPublisherState extends State<_DriverLocationPublisher>
    with WidgetsBindingObserver {
  StreamSubscription<Position>? _subscription;
  DateTime? _lastSentAt;
  String _message = 'Meminta izin lokasi...';
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_startLocationStream());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_subscription == null) {
        unawaited(_startLocationStream());
      } else {
        _subscription!.resume();
      }
    } else {
      _subscription?.pause();
    }
  }

  LocationSettings _locationSettings() {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return AndroidSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
        intervalDuration: const Duration(seconds: 5),
      );
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return AppleSettings(
        accuracy: LocationAccuracy.high,
        activityType: ActivityType.automotiveNavigation,
        distanceFilter: 10,
        pauseLocationUpdatesAutomatically: true,
      );
    }
    return const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
    );
  }

  Future<void> _startLocationStream() async {
    if (!widget.driver.hasBackendSession) {
      if (mounted)
        setState(() => _message = 'Pelacakan perlu akun driver backend.');
      return;
    }
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const _DriverLocationException(
          'Aktifkan GPS perangkat untuk membagikan posisi.',
        );
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw const _DriverLocationException(
          'Izin lokasi diperlukan selama pesanan aktif.',
        );
      }
      await _subscription?.cancel();
      _subscription =
          Geolocator.getPositionStream(locationSettings: _locationSettings())
              .listen(
                _publishPosition,
                onError: (Object _) {
                  if (mounted)
                    setState(
                      () => _message =
                          'GPS terputus. Periksa izin dan sinyal lokasi.',
                    );
                  _subscription = null;
                },
              );
      if (mounted)
        setState(
          () => _message = 'Lokasi aktif · dikirim saat posisi berubah.',
        );
    } on _DriverLocationException catch (error) {
      if (mounted) setState(() => _message = error.message);
    } catch (_) {
      if (mounted)
        setState(() => _message = 'Lokasi perangkat tidak dapat dibaca.');
    }
  }

  Future<void> _publishPosition(Position position) async {
    final now = DateTime.now();
    if (_sending ||
        (_lastSentAt != null && now.difference(_lastSentAt!).inSeconds < 5)) {
      return;
    }
    _sending = true;
    try {
      final error = await widget.driver.sendLocationAsync(
        lat: position.latitude,
        lng: position.longitude,
        accuracy: position.accuracy,
        heading: position.heading,
        orderId: widget.orderId,
      );
      if (!mounted) return;
      if (error == null) {
        _lastSentAt = now;
        setState(
          () => _message = 'Lokasi dibagikan ke pelanggan · ${_timeLabel(now)}',
        );
      } else {
        setState(() => _message = error);
      }
    } finally {
      _sending = false;
    }
  }

  String _timeLabel(DateTime value) =>
      '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          const Icon(Icons.my_location, color: AppColors.navyPrimary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(_message)),
          if (_subscription == null)
            IconButton(
              tooltip: 'Coba lagi',
              onPressed: _startLocationStream,
              icon: const Icon(Icons.refresh),
            ),
        ],
      ),
    ),
  );
}

class _DriverLocationException implements Exception {
  const _DriverLocationException(this.message);
  final String message;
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
              '${order.service.label} · ${order.displayCode}',
              style: AppTypography.titleLg,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              order.isDemo ? 'Pelanggan fiktif' : 'Pelanggan',
              style: AppTypography.labelMd,
            ),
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

Future<void> _confirmDriverCancellation(
  BuildContext context,
  DriverAppController driver,
  DriverOrder order,
) async {
  final reasonController = TextEditingController();
  String? reason;
  try {
    reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Batalkan Pesanan?'),
          content: TextField(
            controller: reasonController,
            minLines: 2,
            maxLines: 4,
            maxLength: 1000,
            decoration: const InputDecoration(
              labelText: 'Alasan pembatalan',
              hintText: 'Jelaskan alasan (5 sampai 1000 karakter)',
            ),
            onChanged: (_) => setDialogState(() {}),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Kembali'),
            ),
            FilledButton(
              onPressed: reasonController.text.trim().length < 5
                  ? null
                  : () => Navigator.pop(
                      dialogContext,
                      reasonController.text.trim(),
                    ),
              child: const Text('Konfirmasi'),
            ),
          ],
        ),
      ),
    );
  } finally {
    reasonController.dispose();
  }
  if (reason == null || !context.mounted) return;
  final error = await driver.cancelOrderAsync(order.id, reason);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(error ?? 'Pesanan dibatalkan.')));
  if (error == null) context.go(DriverRoutes.home);
}

Future<void> _confirmTransition(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  required Future<void> Function() onConfirm,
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
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  if (confirmed == true && context.mounted) {
    await onConfirm();
  }
}
