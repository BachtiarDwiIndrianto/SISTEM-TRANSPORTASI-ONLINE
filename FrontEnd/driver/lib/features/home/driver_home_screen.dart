import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/driver_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_states.dart';
import '../../core/widgets/app_surfaces.dart';
import '../../core/widgets/driver_bottom_nav.dart';
import '../../features/common/driver_screen_shell.dart';
import '../../features/driver/models/driver_models.dart';
import '../../features/driver/state/driver_scope.dart';

class DriverHomeScreen extends StatelessWidget {
  const DriverHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final driver = DriverScope.of(context);
    final profile = driver.profile;
    final vehicle = driver.activeVehicle;
    final canSetOnline = driver.canSetOnlineDemo;
    final activeOrder = driver.activeOrder;
    final eligibleOffers = driver.offers
        .where(
          (order) =>
              order.service.hasDriverFlow && order.service == vehicle?.type,
        )
        .toList(growable: false);

    return Scaffold(
      bottomNavigationBar: DriverBottomNav(
        currentRoute: DriverRoutes.home,
        onSelectRoute: (route) => context.go(route),
      ),
      body: SafeArea(
        child: ListView(
          key: const Key('driver_home_content'),
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          children: [
            _HomeHeader(
              name: profile?.name ?? 'Profil DEMO belum diisi',
              onNotifications: () => context.push(DriverRoutes.notifications),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              backgroundColor: AppColors.warmWell,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Kesiapan akun DEMO', style: AppTypography.titleLg),
                  const SizedBox(height: AppSpacing.md),
                  _ReadinessRow(
                    label: 'Profil DEMO',
                    complete:
                        profile != null && profile.name.trim().length >= 2,
                  ),
                  _ReadinessRow(
                    label: 'Status dokumen',
                    complete: driver.documentsSubmitted,
                  ),
                  _ReadinessRow(
                    label: 'Kendaraan DEMO',
                    complete: vehicle != null,
                  ),
                  _ReadinessRow(
                    label: 'Status sesi',
                    complete:
                        driver.verificationStatus ==
                        DriverVerificationStatus.approved,
                  ),
                  if (vehicle != null) ...[
                    const Divider(height: AppSpacing.lg),
                    Text(
                      'Kendaraan aktif DEMO: ${vehicle.type.label} · ${vehicle.brandModel}',
                      style: AppTypography.bodyMd,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  TextButton.icon(
                    key: const Key('driver_home_onboarding_status'),
                    onPressed: () =>
                        context.push(DriverRoutes.verificationStatus),
                    icon: const Icon(Icons.fact_check_outlined),
                    label: const Text('Lihat status onboarding DEMO'),
                    style: TextButton.styleFrom(
                      alignment: Alignment.centerLeft,
                      minimumSize: const Size(48, 48),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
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
                              'Ketersediaan DEMO',
                              style: AppTypography.titleLg,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              driver.isOnlineDemo
                                  ? 'ONLINE · simulasi lokal'
                                  : 'OFFLINE · simulasi lokal',
                              style: AppTypography.labelMd.copyWith(
                                color: driver.isOnlineDemo
                                    ? AppColors.success
                                    : AppColors.charcoalMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        key: const Key('driver_online_demo_switch'),
                        value: driver.isOnlineDemo,
                        onChanged: canSetOnline
                            ? (value) => driver.setOnlineDemo(value)
                            : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    canSetOnline
                        ? 'Kontrol hanya mengubah status sesi lokal. Tidak ada GPS, matching, atau koneksi produksi.'
                        : 'Selesaikan onboarding DEMO untuk membuka kontrol lokal. Status ini tidak mengaktifkan layanan sungguhan.',
                    style: AppTypography.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(bottom: AppSpacing.md),
                title: const Text('Layanan'),
                subtitle: const Text('Cakupan dan status simulasi'),
                children: [
                  const Text(
                    'Order yang tampil di aplikasi ini hanya contoh lokal. Tarif, pendapatan, dan pencocokan belum tersedia.',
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
            const SizedBox(height: AppSpacing.lg),
            const DriverSection(
              title: 'Permintaan DEMO',
              child: Text(
                'Contoh Ojek/Mobil lokal; tidak ada matching atau order sungguhan.',
              ),
            ),
            if (activeOrder case final active?) ...[
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    StatusBadge(
                      label: active.status.label,
                      icon: Icons.route_outlined,
                      tone: StatusTone.info,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text('${active.service.label} · ${active.id}'),
                    const SizedBox(height: AppSpacing.sm),
                    AppPrimaryButton(
                      key: const Key('driver_home_resume_trip'),
                      label: 'Lanjutkan layar perjalanan DEMO',
                      icon: Icons.navigation_outlined,
                      onPressed: () => context.go(
                        active.status == DriverOrderStatus.enRoute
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
              for (final offer in eligibleOffers)
                AppSecondaryButton(
                  key: Key('driver_home_open_offer_${offer.id}'),
                  label: 'Buka permintaan contoh ${offer.service.label}',
                  icon: Icons.receipt_long_outlined,
                  onPressed: () => context.go(
                    DriverRoutes.offerDetailPattern.replaceFirst(
                      ':offerId',
                      Uri.encodeComponent(offer.id),
                    ),
                  ),
                ),
            ] else
              const EmptyStateView(
                key: Key('driver_home_empty_orders'),
                title: 'Belum ada permintaan',
                description: 'Permintaan perjalanan belum tersedia di simulasi lokal.',
                icon: Icons.inbox_outlined,
              ),
            if (driver.isOnlineDemo && activeOrder == null) ...[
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
                        final offerId = driver
                            .publishDemoOfferForActiveVehicle();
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
          ],
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.name, required this.onNotifications});

  final String name;
  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.lg),
    decoration: const BoxDecoration(
      color: AppColors.navyPrimary,
      borderRadius: BorderRadius.all(Radius.circular(16)),
    ),
    child: Row(
      children: [
        AppAvatar(initials: _initials(name)),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AKUN DRIVER · SIMULASI LOKAL',
                style: AppTypography.labelMd.copyWith(
                  color: AppColors.accentTint,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                name,
                style: AppTypography.headlineMd.copyWith(
                  color: AppColors.onPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        AppIconButton(
          icon: Icons.notifications_outlined,
          semanticLabel: 'Notifikasi Driver',
          onPressed: onNotifications,
        ),
      ],
    ),
  );

  String _initials(String value) {
    final parts = value
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    return parts.take(2).map((part) => part[0]).join().toUpperCase();
  }
}

class _ReadinessRow extends StatelessWidget {
  const _ReadinessRow({required this.label, required this.complete});

  final String label;
  final bool complete;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
    child: Row(
      children: [
        Icon(
          complete ? Icons.check_circle_outline : Icons.radio_button_unchecked,
          size: 20,
          color: complete ? AppColors.success : AppColors.charcoalMuted,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(label, style: AppTypography.bodyMd)),
        Text(
          complete ? 'Siap DEMO' : 'Belum lengkap',
          style: AppTypography.bodySmall,
        ),
      ],
    ),
  );
}

class _ServiceSummary extends StatelessWidget {
  const _ServiceSummary({required this.service});

  final DriverService service;

  @override
  Widget build(BuildContext context) {
    final infoOnly =
        service == DriverService.food || service == DriverService.delivery;
    return AppCard(
      child: Row(
        children: [
          Icon(
            service == DriverService.food
                ? Icons.restaurant_outlined
                : service == DriverService.delivery
                ? Icons.inventory_2_outlined
                : Icons.directions_bike_outlined,
            color: AppColors.navyPrimary,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(service.label, style: AppTypography.titleMd),
                Text(
                  infoOnly
                      ? 'Informasi saja · aturan operasional belum ditetapkan'
                      : 'Permintaan contoh hanya tersedia dalam DEMO lokal',
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ),
          const StatusBadge(
            label: 'DEMO',
            icon: Icons.science_outlined,
            tone: StatusTone.neutral,
          ),
        ],
      ),
    );
  }
}
