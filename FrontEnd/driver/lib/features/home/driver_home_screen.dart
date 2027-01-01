import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../core/router/driver_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_states.dart';
import '../../core/widgets/app_surfaces.dart';
import '../../core/widgets/driver_bottom_nav.dart';
import '../../core/widgets/service_status_card.dart';
import '../../features/common/driver_screen_shell.dart';
import '../../features/driver/models/driver_models.dart';
import '../../features/driver/state/driver_app_controller.dart';
import '../../features/driver/state/driver_scope.dart';

class DriverHomeScreen extends StatelessWidget {
  const DriverHomeScreen({super.key});

  Future<void> _toggleAvailability(
    BuildContext context,
    DriverAppController driver,
    bool nextOnline,
  ) async {
    final err = await driver.setAvailabilityAsync(nextOnline);
    if (err != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final driver = DriverScope.of(context);
    final isBackend = driver.hasBackendSession;
    final profile = driver.profile;
    final vehicle = driver.activeVehicle;
    final canSetOnline = driver.canSetOnlineDemo;
    final activeOrder = driver.activeOrder;
    final completedOrders = {
      for (final order in driver.history)
        if (order.status == DriverOrderStatus.completed) order.id: order,
    };
    final earningsToday = driver.earnings
        .where((entry) {
          final now = DateTime.now();
          final created = entry.createdAt.toLocal();
          return entry.status == 'CONFIRMED' &&
              entry.amount != null &&
              completedOrders.containsKey(entry.orderId) &&
              created.year == now.year &&
              created.month == now.month &&
              created.day == now.day;
        })
        .toList(growable: false);
    final grossToday =
        isBackend && earningsToday.every((entry) => entry.amount != null)
        ? earningsToday.fold<double>(
            0,
            (total, entry) => total + (entry.amount ?? 0),
          )
        : null;
    final eligibleOffers = driver.offers
        .where(
          (order) =>
              (order.service.hasDriverFlow || order.service.isFoodDelivery) &&
              (isBackend || order.service == vehicle?.type),
        )
        .toList(growable: false);

    final content = ListView(
      key: const Key('driver_home_content'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.lg,
        AppSpacing.pageMargin,
        AppSpacing.section,
      ),
      children: [
        _StitchDriverHeader(
          isBackend: isBackend,
          isApproved:
              driver.verificationStatus == DriverVerificationStatus.approved,
          verificationLabel: driver.verificationStatus.labelFor(
            isDemo: !isBackend,
          ),
          unreadCount: driver.unreadNotificationCount,
          onNotifications: () => context.push(DriverRoutes.notifications),
        ),
        const SizedBox(height: AppSpacing.lg),
        _StitchDriverGreeting(
          name: profile?.name ?? 'Mitra Driver',
          canSetOnline: canSetOnline,
        ),
        const SizedBox(height: AppSpacing.lg),
        const ServiceStatusCard(),
        const SizedBox(height: AppSpacing.md),
        if (isBackend && driver.isSyncing) ...[
          const LoadingStateView(message: 'Menyinkronkan data dari backend'),
          const SizedBox(height: AppSpacing.md),
        ],
        if (isBackend && driver.syncError != null) ...[
          ErrorStateView(
            title: 'Sinkronisasi bermasalah',
            message: driver.syncError!,
            onRetry: () => driver.refreshBackendDashboard(),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        _buildMapAndAvailabilityCard(
          context: context,
          driver: driver,
          isBackend: isBackend,
          vehicle: vehicle,
          canSetOnline: canSetOnline,
        ),
        const SizedBox(height: AppSpacing.lg),
        DriverSection(
          title: isBackend ? 'Pesanan & Tawaran' : 'Pesanan & Tawaran (DEMO)',
          child: Text(
            isBackend
                ? (driver.profile?.email.endsWith('@simulasi.test') == true
                      ? 'Tawaran order fiktif masuk melalui backend simulasi lokal.'
                      : 'Tawaran order masuk dari pelanggan sesuai jenis kendaraan Anda.')
                : 'Contoh Ojek/Mobil lokal; tidak ada matching atau order sungguhan.',
            style: AppTypography.bodySmall,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (activeOrder case final active?) ...[
          AppCard(
            elevated: true,
            radius: AppRadius.lg,
            borderWidth: 2,
            borderColor: AppColors.navyPrimary,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.accentTint,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: const Icon(
                        Icons.near_me,
                        color: AppColors.accentOnTint,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StatusBadge(
                            label: active.status.labelFor(isDemo: !isBackend),
                            icon: Icons.route_outlined,
                            tone: StatusTone.info,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${active.service.label} · ${active.displayCode}',
                            style: AppTypography.titleMd,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '${active.pickupAddress} -> ${active.destinationAddress}',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.charcoal,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppPrimaryButton(
                  key: const Key('driver_home_resume_trip'),
                  label: isBackend
                      ? (active.status == DriverOrderStatus.inTrip
                            ? 'Lanjutkan perjalanan'
                            : 'Lanjutkan penjemputan')
                      : 'Lanjutkan layar perjalanan DEMO',
                  icon: Icons.navigation_outlined,
                  onPressed: () => context.go(
                    (active.status == DriverOrderStatus.accepted ||
                            active.status == DriverOrderStatus.enRoute ||
                            active.status == DriverOrderStatus.arrived)
                        ? DriverRoutes.tripPickupPattern.replaceFirst(
                            ':orderId',
                            Uri.encodeComponent(active.id),
                          )
                        : DriverRoutes.tripInTripPattern.replaceFirst(
                            ':orderId',
                            Uri.encodeComponent(active.id),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ] else if (eligibleOffers.isNotEmpty) ...[
          for (final offer in eligibleOffers) ...[
            AppCard(
              elevated: true,
              radius: AppRadius.lg,
              borderWidth: 2,
              borderColor: AppColors.navyPrimary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.accentTint,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Icon(
                          offer.service == DriverService.mobil
                              ? Icons.directions_car
                              : Icons.two_wheeler,
                          color: AppColors.accentOnTint,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${offer.customerName} · ${offer.service.label}',
                              style: AppTypography.titleMd,
                            ),
                            Text(
                              '${offer.pickupAddress} -> ${offer.destinationAddress}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppSecondaryButton(
                    key: Key('driver_home_open_offer_${offer.id}'),
                    label: isBackend
                        ? 'Buka tawaran ${offer.service.label} (${offer.displayCode})'
                        : 'Buka permintaan contoh ${offer.service.label}',
                    icon: Icons.receipt_long_outlined,
                    onPressed: () => context.go(
                      DriverRoutes.offerDetailPattern.replaceFirst(
                        ':offerId',
                        Uri.encodeComponent(offer.id),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ] else
          EmptyStateView(
            key: const Key('driver_home_empty_orders'),
            title: 'Belum ada permintaan',
            description: isBackend
                ? (driver.isOnlineDemo
                      ? 'Belum ada order masuk dari pelanggan. Tarik ke bawah atau muat ulang untuk memeriksa.'
                      : 'Aktifkan status ONLINE untuk mulai menerima tawaran pesanan.')
                : 'Permintaan perjalanan belum tersedia di simulasi lokal.',
            icon: Icons.inbox_outlined,
            actionLabel: isBackend && driver.isOnlineDemo
                ? 'Muat ulang tawaran'
                : null,
            onAction: isBackend && driver.isOnlineDemo
                ? () => driver.refreshBackendOffers()
                : null,
          ),
        if (isBackend && driver.isOnlineDemo && activeOrder == null) ...[
          const SizedBox(height: AppSpacing.sm),
          AppSecondaryButton(
            key: const Key('driver_home_refresh_offers'),
            label: 'Periksa tawaran masuk',
            icon: Icons.refresh,
            onPressed: driver.isBusy
                ? null
                : () => driver.refreshBackendOffers(),
          ),
        ] else if (!isBackend &&
            driver.isOnlineDemo &&
            activeOrder == null) ...[
          const SizedBox(height: AppSpacing.md),
          const GatedNoticeBanner(
            gateId: 'TD-12',
            title: 'Matching sungguhan nonaktif',
            description: 'Tombol ini hanya menampilkan fixture Ojek/Mobil lokal. Tidak ada pelanggan atau matching sungguhan.',
          ),
          const SizedBox(height: AppSpacing.sm),
          AppPrimaryButton(
            key: const Key('driver_home_create_demo_offer'),
            label: 'Tampilkan permintaan contoh DEMO',
            icon: Icons.inbox_outlined,
            onPressed: driver.canSetOnlineDemo
                ? () {
                    final offerId = driver.publishDemoOfferForActiveVehicle();
                    if (offerId != null) {
                      context.go(
                        DriverRoutes.offerDetailPattern.replaceFirst(
                          ':offerId',
                          Uri.encodeComponent(offerId),
                        ),
                      );
                    }
                  }
                : null,
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        _buildEarningsSummaryCard(
          completedCount: isBackend
              ? earningsToday.length
              : driver.history
                    .where(
                      (order) => order.status == DriverOrderStatus.completed,
                    )
                    .length,
          grossToday: grossToday,
          isBackend: isBackend,
        ),
        const SizedBox(height: AppSpacing.md),
        _buildReadinessCard(
          context: context,
          driver: driver,
          isBackend: isBackend,
          profile: profile,
          vehicle: vehicle,
        ),
        const SizedBox(height: AppSpacing.md),
        _buildServicesCard(isBackend: isBackend),
      ],
    );

    return Scaffold(
      backgroundColor: AppColors.warmBg,
      bottomNavigationBar: DriverBottomNav(
        currentRoute: DriverRoutes.home,
        onSelectRoute: (route) => context.go(route),
      ),
      body: StitchCanvasBackground(
        child: SafeArea(
          child: isBackend
              ? RefreshIndicator(
                  color: AppColors.navyPrimary,
                  onRefresh: () => driver.refreshBackendDashboard(),
                  child: content,
                )
              : content,
        ),
      ),
    );
  }

  Widget _buildMapAndAvailabilityCard({
    required BuildContext context,
    required DriverAppController driver,
    required bool isBackend,
    required DriverVehicle? vehicle,
    required bool canSetOnline,
  }) {
    final isOnline = driver.isOnlineDemo;
    return AppCard(
      elevated: true,
      radius: AppRadius.lg,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.lg - 1),
            ),
            child: SizedBox(
              height: 156,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _DriverHomeMap(
                    isOnline: isOnline,
                    localSimulation: !isBackend,
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warmSurface,
                        borderRadius: AppRadius.pillBorder,
                        border: Border.all(color: AppColors.warmBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: isOnline
                                  ? AppColors.success
                                  : AppColors.outline,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isOnline ? 'Siaga di Area Kerja' : 'Area Offline',
                            style: AppTypography.labelMd.copyWith(
                              color: AppColors.charcoal,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (isBackend)
                    Positioned(
                      bottom: 12,
                      right: 12,
                      child: Material(
                        color: AppColors.warmSurface,
                        shape: const CircleBorder(
                          side: BorderSide(color: AppColors.warmBorder),
                        ),
                        child: IconButton(
                          tooltip: 'Muat ulang status driver',
                          onPressed: driver.isBusy
                              ? null
                              : () => driver.refreshBackendDashboard(),
                          icon: const Icon(
                            Icons.my_location,
                            size: 20,
                            color: AppColors.navyPrimary,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    bottom: 8,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warmSurface.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'Peta Operasional',
                        style: AppTypography.bodySmall,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isOnline
                                  ? AppColors.successBg
                                  : AppColors.warmWell,
                              borderRadius: AppRadius.pillBorder,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: isOnline
                                        ? AppColors.success
                                        : AppColors.outline,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  isOnline ? 'ONLINE' : 'OFFLINE',
                                  style: AppTypography.labelMd.copyWith(
                                    color: isOnline
                                        ? AppColors.success
                                        : AppColors.charcoal,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            isOnline
                                ? (isBackend
                                      ? 'ONLINE · siap menerima pesanan'
                                      : 'ONLINE · simulasi lokal')
                                : (isBackend
                                      ? 'OFFLINE · tidak menerima tawaran'
                                      : 'OFFLINE · simulasi lokal'),
                            style: AppTypography.labelMd.copyWith(
                              color: isOnline
                                  ? AppColors.success
                                  : AppColors.charcoalMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      key: const Key('driver_online_demo_switch'),
                      value: isOnline,
                      onChanged: (isOnline || canSetOnline) && !driver.isBusy
                          ? (value) =>
                                _toggleAvailability(context, driver, value)
                          : null,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.warmWell,
                    borderRadius: BorderRadius.circular(AppRadius.input),
                    border: Border.all(color: AppColors.warmBorder),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.navySoft,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Icon(
                          vehicle?.type == DriverService.mobil
                              ? Icons.directions_car_outlined
                              : Icons.two_wheeler,
                          size: 20,
                          color: AppColors.navyPrimary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: vehicle == null
                            ? const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Belum ada kendaraan aktif',
                                    style: AppTypography.titleSm,
                                  ),
                                  Text(
                                    'Daftarkan kendaraan untuk aktif bekerja',
                                    style: AppTypography.bodySmall,
                                  ),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${vehicle.type.label} · ${vehicle.brandModel}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.titleSm,
                                  ),
                                  Text(
                                    '${vehicle.plateNumber} · Aktif',
                                    style: AppTypography.monoTabular.copyWith(
                                      fontSize: 12,
                                      color: AppColors.charcoalMuted,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      OutlinedButton(
                        onPressed: () => context.push(DriverRoutes.vehicles),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.navyPrimary,
                          backgroundColor: AppColors.warmSurface,
                          side: const BorderSide(color: AppColors.warmBorder),
                          minimumSize: const Size(64, 44),
                          shape: const RoundedRectangleBorder(
                            borderRadius: AppRadius.pillBorder,
                          ),
                        ),
                        child: Text(vehicle == null ? 'Pilih' : 'Ganti'),
                      ),
                    ],
                  ),
                ),
                if (isBackend && driver.vehicles.length > 1) ...[
                  const SizedBox(height: AppSpacing.sm),
                  DropdownButtonFormField<String>(
                    key: const Key('driver_active_vehicle_selector'),
                    initialValue: vehicle?.id,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Kendaraan untuk menerima pesanan',
                      prefixIcon: Icon(Icons.commute_outlined),
                    ),
                    items: driver.vehicles
                        .map(
                          (item) => DropdownMenuItem<String>(
                            value: item.id,
                            child: Text(
                              '${item.type.label} · ${item.plateNumber}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: driver.isBusy
                        ? null
                        : (id) async {
                            if (id == null) return;
                            final error = await driver.selectVehicleAsync(id);
                            if (error != null && context.mounted) {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(SnackBar(content: Text(error)));
                            }
                          },
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: (isOnline || canSetOnline) && !driver.isBusy
                        ? () => _toggleAvailability(context, driver, !isOnline)
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isOnline
                          ? AppColors.navyPrimary
                          : AppColors.accent,
                      foregroundColor: AppColors.onPrimary,
                      disabledBackgroundColor: AppColors.warmWell,
                      disabledForegroundColor: AppColors.charcoalMuted,
                      elevation: 0,
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppRadius.pillBorder,
                      ),
                      textStyle: AppTypography.labelLg,
                    ),
                    icon: const Icon(Icons.power_settings_new, size: 20),
                    label: Text(
                      isOnline
                          ? 'Matikan Status Online'
                          : 'Aktifkan Status Online',
                    ),
                  ),
                ),
                if (!canSetOnline) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    isBackend
                        ? 'Akun harus berstatus APPROVED dan memiliki kendaraan terdaftar sebelum dapat ONLINE.'
                        : 'Selesaikan onboarding DEMO untuk membuka kontrol lokal.',
                    style: AppTypography.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEarningsSummaryCard({
    required int completedCount,
    required double? grossToday,
    required bool isBackend,
  }) {
    return AppCard(
      radius: AppRadius.lg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pendapatan Bruto Hari Ini',
                      style: AppTypography.labelMd,
                    ),
                    SizedBox(height: 2),
                    Text(
                      isBackend && grossToday != null
                          ? 'Rp ${_formatRupiah(grossToday)}'
                          : 'Belum tersedia',
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.navySoft,
                  borderRadius: AppRadius.pillBorder,
                ),
                child: Text(
                  '$completedCount Perjalanan',
                  style: AppTypography.labelMd.copyWith(
                    color: AppColors.navyPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: AppColors.warningBg,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline,
                  size: 16,
                  color: AppColors.warning,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    isBackend
                        ? 'Nilai bruto berasal dari tarif server untuk perjalanan selesai hari ini. Komisi dan pendapatan bersih menunggu aturan TD-15.'
                        : 'Nilai bruto hanya tersedia dari tarif server. Komisi dan pendapatan bersih menunggu aturan TD-15.',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.warning,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadinessCard({
    required BuildContext context,
    required DriverAppController driver,
    required bool isBackend,
    required DriverProfile? profile,
    required DriverVehicle? vehicle,
  }) {
    return AppCard(
      backgroundColor: AppColors.warmWell,
      radius: AppRadius.lg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isBackend ? 'Kesiapan akun mitra' : 'Kesiapan akun DEMO',
            style: AppTypography.titleLg,
          ),
          const SizedBox(height: AppSpacing.md),
          _ReadinessRow(
            label: isBackend ? 'Profil mitra' : 'Profil DEMO',
            complete: profile != null && profile.name.trim().length >= 2,
          ),
          _ReadinessRow(
            label: 'Status dokumen',
            complete: driver.documentsSubmitted,
          ),
          _ReadinessRow(
            label: isBackend ? 'Kendaraan terdaftar' : 'Kendaraan DEMO',
            complete: vehicle != null,
          ),
          _ReadinessRow(
            label: isBackend ? 'Verifikasi admin' : 'Status sesi',
            complete:
                driver.verificationStatus == DriverVerificationStatus.approved,
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton.icon(
            key: const Key('driver_home_onboarding_status'),
            onPressed: () => context.push(DriverRoutes.verificationStatus),
            icon: const Icon(Icons.fact_check_outlined),
            label: Text(
              isBackend
                  ? 'Lihat status verifikasi & dokumen'
                  : 'Lihat status onboarding DEMO',
            ),
            style: TextButton.styleFrom(
              alignment: Alignment.centerLeft,
              minimumSize: const Size(48, 48),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServicesCard({required bool isBackend}) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      radius: AppRadius.lg,
      child: Material(
        color: Colors.transparent,
        child: ExpansionTile(
          tilePadding: EdgeInsets.zero,
          childrenPadding: const EdgeInsets.only(bottom: AppSpacing.md),
          title: const Text('Layanan'),
          subtitle: Text(
            isBackend
                ? 'Cakupan layanan mitra saat ini'
                : 'Cakupan dan status simulasi',
          ),
          children: [
            Text(
              isBackend
                  ? 'Layanan Ojek dan Mobil mendukung penawaran dan perjalanan. Makanan dan Kirim belum diaktifkan.'
                  : 'Order yang tampil di aplikasi ini hanya contoh lokal. Tarif, pendapatan, dan pencocokan belum tersedia.',
              style: AppTypography.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            for (final service in DriverService.values) ...[
              _ServiceSummary(service: service),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
        ),
      ),
    );
  }
}

String _formatRupiah(double amount) {
  final value = amount.round().toString();
  final groups = <String>[];
  for (var end = value.length; end > 0; end -= 3) {
    final start = (end - 3).clamp(0, value.length);
    groups.insert(0, value.substring(start, end));
  }
  return groups.join('.');
}

class _DriverHomeMap extends StatefulWidget {
  const _DriverHomeMap({required this.isOnline, required this.localSimulation});

  final bool isOnline;
  final bool localSimulation;

  @override
  State<_DriverHomeMap> createState() => _DriverHomeMapState();
}

class _DriverHomeMapState extends State<_DriverHomeMap> {
  final _mapController = MapController();
  Position? _position;
  bool _loading = true;
  String? _message;

  @override
  void initState() {
    super.initState();
    if (!widget.localSimulation) _locate();
  }

  Future<void> _locate() async {
    setState(() {
      _loading = true;
      _message = null;
    });
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw StateError('Aktifkan GPS untuk menampilkan posisi Anda.');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw StateError('Izin lokasi diperlukan untuk menampilkan posisi.');
      }
      final position = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      setState(() => _position = position);
      _mapController.move(LatLng(position.latitude, position.longitude), 15);
    } catch (error) {
      if (mounted)
        setState(
          () => _message = error.toString().replaceFirst('Bad state: ', ''),
        );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.localSimulation) {
      return const ColoredBox(
        color: AppColors.warmWell,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.map_outlined, color: AppColors.navyPrimary, size: 30),
              SizedBox(height: AppSpacing.xs),
              Text('Peta ilustrasi lokal · tanpa GPS atau ubin jaringan'),
            ],
          ),
        ),
      );
    }
    final point = _position == null
        ? const LatLng(-6.2088, 106.8456)
        : LatLng(_position!.latitude, _position!.longitude);
    return Stack(
      fit: StackFit.expand,
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: point,
            initialZoom: _position == null ? 11 : 15,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'id.ojekonline.driver',
            ),
            if (_position != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: point,
                    width: 44,
                    height: 44,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.navyPrimary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: Icon(
                        Icons.navigation,
                        color: widget.isOnline
                            ? Colors.white
                            : AppColors.charcoalMuted,
                        size: 21,
                      ),
                    ),
                  ),
                ],
              ),
            const RichAttributionWidget(
              attributions: [
                TextSourceAttribution('© OpenStreetMap contributors'),
              ],
            ),
          ],
        ),
        if (_message != null)
          Positioned(
            left: 12,
            right: 60,
            bottom: 12,
            child: Material(
              color: AppColors.warmSurface,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Text(_message!, style: AppTypography.bodySmall),
              ),
            ),
          ),
        Positioned(
          right: 8,
          bottom: 8,
          child: Material(
            color: AppColors.warmSurface,
            shape: const CircleBorder(),
            child: IconButton(
              tooltip: _loading ? 'Mengambil posisi' : 'Perbarui posisi',
              onPressed: _loading ? null : _locate,
              icon: _loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location, color: AppColors.navyPrimary),
            ),
          ),
        ),
        const Positioned(
          left: 12,
          bottom: 12,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.warmSurface,
                borderRadius: BorderRadius.all(Radius.circular(6)),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                child: Text(
                  'Peta Operasional · OSM',
                  style: AppTypography.bodySmall,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StitchDriverHeader extends StatelessWidget {
  const _StitchDriverHeader({
    required this.isBackend,
    required this.isApproved,
    required this.verificationLabel,
    required this.unreadCount,
    required this.onNotifications,
  });

  final bool isBackend;
  final bool isApproved;
  final String verificationLabel;
  final int unreadCount;
  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const OjekBrandMark(size: 36),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'OJEK ONLINE',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.titleLg.copyWith(
                  color: AppColors.navyPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                isBackend ? 'Mitra Driver' : 'Mitra Driver · Simulasi Lokal',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: StatusBadge(
            label: isApproved ? 'Terverifikasi' : verificationLabel,
            icon: isApproved ? Icons.verified_outlined : Icons.hourglass_top,
            tone: isApproved ? StatusTone.success : StatusTone.warning,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Badge(
          isLabelVisible: unreadCount > 0,
          label: Text('$unreadCount'),
          child: AppIconButton(
            icon: Icons.notifications_outlined,
            semanticLabel: 'Notifikasi Driver',
            onPressed: onNotifications,
          ),
        ),
      ],
    );
  }
}

class _StitchDriverGreeting extends StatelessWidget {
  const _StitchDriverGreeting({required this.name, required this.canSetOnline});

  final String name;
  final bool canSetOnline;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Halo, $name',
          style: AppTypography.headlineMd,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          canSetOnline ? 'Siap menerima pesanan di sekitar Anda.' : 'Lengkapi kesiapan akun mitra sebelum mengaktifkan status Online.',
          style: AppTypography.bodySmall,
        ),
      ],
    );
  }
}

class _ReadinessRow extends StatelessWidget {
  const _ReadinessRow({required this.label, required this.complete});

  final String label;
  final bool complete;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Row(
      children: [
        Icon(
          complete ? Icons.check_circle_outline : Icons.radio_button_unchecked,
          size: 18,
          color: complete ? AppColors.success : AppColors.charcoalMuted,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(label, style: AppTypography.bodyMd)),
      ],
    ),
  );
}

class _ServiceSummary extends StatelessWidget {
  const _ServiceSummary({required this.service});

  final DriverService service;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(service.label, style: AppTypography.titleMd)),
      StatusBadge(
        label: service.isFoodDelivery
            ? 'Tahap pilot'
            : service.hasDriverFlow
            ? 'Aktif'
            : 'Belum tersedia',
        icon: service.hasDriverFlow || service.isFoodDelivery
            ? Icons.check_circle_outline
            : Icons.lock_outline,
        tone: service.isFoodDelivery
            ? StatusTone.warning
            : service.hasDriverFlow
            ? StatusTone.info
            : StatusTone.warning,
      ),
    ],
  );
}
