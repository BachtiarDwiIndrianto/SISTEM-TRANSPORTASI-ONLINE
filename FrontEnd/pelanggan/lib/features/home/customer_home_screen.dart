import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/customer_routes.dart';
import '../../core/state/customer_session_controller.dart';
import '../../core/state/customer_session_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_inputs.dart';
import '../../core/widgets/app_states.dart';
import '../../core/widgets/app_surfaces.dart';
import '../../core/widgets/service_status_card.dart';
import '../../core/widgets/transport_primitives.dart';
import '../auth/models/customer_profile.dart';
import '../auth/models/demo_auth_models.dart';
import '../auth/widgets/brand_mark.dart';
import '../delivery/state/delivery_scope.dart';
import '../food/state/food_scope.dart';
import '../account/state/account_scope.dart';
import 'data/home_active_order_aggregator.dart';
import 'models/home_active_order.dart';
import '../ride/state/ride_scope.dart';
import 'models/home_models.dart';

/// Screen 1: Beranda Pelanggan (OJEK ONLINE Urban Prestige Demo Mode).
class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  bool _hasRequestedInitialLoad = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasRequestedInitialLoad) {
      _hasRequestedInitialLoad = true;
      final controller = CustomerSessionScope.of(context);
      if (controller.homeSnapshot == null && !controller.isHomeLoading) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          controller.loadHomeData();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = CustomerSessionScope.of(context);
    final rideController = RideScope.of(context);
    final foodController = FoodScope.of(context);
    final deliveryController = DeliveryScope.of(context);
    final customer = controller.effectiveCustomer;
    final snapshot = controller.homeSnapshot;
    final activeOrders = HomeActiveOrderAggregator.aggregate(
      rideOrders: rideController.orders,
      foodOrders: foodController.orders,
      deliveryOrders: deliveryController.orders,
    );

    return Scaffold(
      backgroundColor: AppColors.warmBg,
      bottomNavigationBar: CustomerBottomNav(
        currentRoute: CustomerRoutes.home,
        onSelectRoute: (route) => context.go(route),
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (controller.isOfflineSimulated) const OfflineStrip(),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.navyPrimary,
                onRefresh: () => controller.loadHomeData(),
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    _buildTopBrandBar(context, controller, snapshot),
                    const SizedBox(height: AppSpacing.md),
                    const ServiceStatusCard(),
                    const SizedBox(height: AppSpacing.md),
                    _buildCustomerInfoCard(context, controller, customer),
                    const SizedBox(height: AppSpacing.md),
                    _buildPickupAndSearchCard(context, snapshot),
                    const SizedBox(height: AppSpacing.lg),
                    _buildServicesSection(context, snapshot),
                    const SizedBox(height: AppSpacing.section),
                    SectionHeader(title: 'Pesanan Aktif'),
                    const SizedBox(height: AppSpacing.sm),
                    _buildActiveOrderArea(context, activeOrders),
                    const SizedBox(height: AppSpacing.section),
                    _buildPromoBanner(context, snapshot),
                    const SizedBox(height: AppSpacing.section),
                    _buildServiceInfoCard(context, snapshot),
                    if (kDebugMode) ...[
                      const SizedBox(height: AppSpacing.lg),
                      _buildDemoSimulationControls(context, controller),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBrandBar(
    BuildContext context,
    CustomerSessionController controller,
    DemoHomeSnapshot? snapshot,
  ) {
    return Row(
      children: [
        const OjekBrandMark(size: 40),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      'OJEK ONLINE',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleLg.copyWith(
                        color: AppColors.navyPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  DemoModeBadge(
                    label: controller.effectiveCustomer.isDemo ? 'DEMO' : 'DB',
                  ),
                ],
              ),
              const Text(
                'Beranda Pelanggan',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        AppIconButton(
          icon: Icons.help_outline,
          semanticLabel: 'Bantuan dan keluhan',
          onPressed: () => context.push(CustomerRoutes.help),
        ),
        const SizedBox(width: AppSpacing.xs),
        AppIconButton(
          icon: Icons.notifications_outlined,
          semanticLabel: 'Notifikasi pelanggan',
          onPressed: () => context.push(CustomerRoutes.notifications),
        ),
      ],
    );
  }

  Widget _buildCustomerInfoCard(
    BuildContext context,
    CustomerSessionController controller,
    CustomerProfile customer,
  ) {
    final locationBadgeLabel = switch (controller.locationStatus) {
      DemoLocationStatus.allowedDemo => 'Lokasi Demo Aktif (Senayan)',
      DemoLocationStatus.skippedManual => 'Lokasi Manual (Dilewati)',
      DemoLocationStatus.unknown => 'Lokasi Demo Default',
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppColors.navyPrimary,
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppAvatar(initials: customer.initials, size: 46),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo, ${customer.name}',
                  style: AppTypography.headlineMd.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${customer.email.isNotEmpty ? customer.email : customer.displayPhone} · ${customer.isDemo ? 'Akun Demo' : 'Akun database'}',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.navySoft,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                InkWell(
                  onTap: () => context.push(CustomerRoutes.locationPermission),
                  borderRadius: AppRadius.pillBorder,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.accentTint,
                      borderRadius: AppRadius.pillBorder,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          controller.locationStatus ==
                                  DemoLocationStatus.allowedDemo
                              ? Icons.location_on
                              : Icons.edit_location_alt_outlined,
                          size: 14,
                          color: AppColors.accentOnTint,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            locationBadgeLabel,
                            style: AppTypography.labelMd.copyWith(
                              color: AppColors.accentOnTint,
                              fontWeight: FontWeight.w600,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildPickupAndSearchCard(
    BuildContext context,
    DemoHomeSnapshot? snapshot,
  ) {
    final savedPlaces = CustomerAccountScope.of(context).addresses
        .where((item) {
          final label = item.label.trim().toLowerCase();
          return item.address.trim().length >= 5 &&
              (label == 'rumah' || label == 'kantor');
        })
        .toList(growable: false);
    final pickupAddress =
        snapshot?.pickupAddress ?? 'Jl. Jend. Sudirman Kav. 52-53 (Simulasi)';
    final paymentSummary =
        snapshot?.paymentSummaryLabel ?? 'Tunai · QRIS/E-Wallet (Simulasi)';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: AppColors.navySoft,
                  borderRadius: BorderRadius.all(Radius.circular(AppRadius.sm)),
                ),
                child: const Icon(
                  Icons.my_location,
                  size: 18,
                  color: AppColors.navyPrimary,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Titik jemput (Simulasi)',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.charcoalMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      pickupAddress,
                      style: AppTypography.titleMd,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              TextButton(
                onPressed: () => context.push(CustomerRoutes.rideDestination),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.navyPrimary,
                  backgroundColor: AppColors.navySoft,
                  minimumSize: const Size(48, 44),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.pillBorder,
                  ),
                ),
                child: const Text('Ubah'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppSearchBar(
            placeholder: 'Mau ke mana hari ini?',
            leadingIcon: Icons.search,
            onTap: () => context.push(CustomerRoutes.rideDestination),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final place in savedPlaces)
                AppChip(
                  key: Key('home_saved_place_${place.id}'),
                  label: place.label,
                  selected: false,
                  onTap: () => context.push(
                    CustomerRoutes.rideDestination,
                    extra: place,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1, color: AppColors.warmBorder),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              const Icon(
                Icons.payments_outlined,
                size: 18,
                color: AppColors.navyPrimary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  paymentSummary,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.charcoal,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => context.go(CustomerRoutes.account),
                style: TextButton.styleFrom(
                  minimumSize: const Size(44, 44),
                  foregroundColor: AppColors.navyPrimary,
                ),
                child: const Text('Akun'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActiveOrderArea(
    BuildContext context,
    List<HomeActiveOrder> activeOrders,
  ) {
    if (activeOrders.isEmpty) {
      return EmptyStateView(
        title: 'Belum ada pesanan aktif',
        description:
            'Pesanan Ojek, Mobil, Makanan, dan Kirim yang masih berjalan '
            'akan muncul di sini.',
        icon: Icons.route_outlined,
        actionLabel: 'Lihat Aktivitas',
        onAction: () => context.go(CustomerRoutes.activity),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            StatusBadge(
              label: '${activeOrders.length} pesanan aktif',
              icon: Icons.receipt_long_outlined,
              tone: StatusTone.info,
            ),
            AppTextButton(
              label: 'Lihat Aktivitas',
              onPressed: () => context.go(CustomerRoutes.activity),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final order in activeOrders) ...[
          AppCard(
            key: Key('home_active_order_${order.serviceId}_${order.id}'),
            borderColor: AppColors.navyPrimary,
            onTap: () => context.push(order.targetRoute),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: AppColors.navyPrimary,
                    borderRadius: BorderRadius.all(
                      Radius.circular(AppRadius.md),
                    ),
                  ),
                  child: Icon(order.icon, color: AppColors.onPrimary, size: 22),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.serviceLabel, style: AppTypography.titleMd),
                      const SizedBox(height: AppSpacing.xs),
                      StatusBadge(
                        label: order.statusLabel,
                        icon: order.icon,
                        tone: StatusTone.warning,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'ID ${order.id}',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.charcoalMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                const Icon(Icons.chevron_right, color: AppColors.navyPrimary),
              ],
            ),
          ),
          if (order != activeOrders.last) const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }

  Widget _buildServicesSection(
    BuildContext context,
    DemoHomeSnapshot? snapshot,
  ) {
    final services =
        snapshot?.services ??
        const [
          DemoServiceItem(
            id: 'OJEK',
            title: 'Ojek',
            subtitle: 'Antar jemput motor cepat',
            icon: Icons.two_wheeler,
            targetRoute: '/ride/destination?service=OJEK',
            isMvpPrimary: true,
            statusNote: 'Demo',
          ),
          DemoServiceItem(
            id: 'MOBIL',
            title: 'Mobil',
            subtitle: 'Perjalanan nyaman hingga 4 orang',
            icon: Icons.directions_car_outlined,
            targetRoute: '/ride/destination?service=MOBIL',
            isMvpPrimary: true,
            statusNote: 'Demo',
          ),
          DemoServiceItem(
            id: 'FOOD',
            title: 'Makanan',
            subtitle: 'Pesan antar kuliner mitra',
            icon: Icons.restaurant_outlined,
            targetRoute: CustomerRoutes.foodMerchants,
            isMvpPrimary: true,
            statusNote: 'Demo',
          ),
          DemoServiceItem(
            id: 'DELIVERY',
            title: 'Kirim',
            subtitle: 'Kirim Barang, paket dalam kota',
            icon: Icons.local_shipping_outlined,
            targetRoute: CustomerRoutes.deliveryCreate,
            isMvpPrimary: true,
            statusNote: 'Demo',
          ),
        ];

    final cards = services
        .map(
          (service) => ServiceCard(
            key: Key('service_card_${service.id.toLowerCase()}'),
            title: service.title,
            subtitle: service.subtitle,
            icon: service.icon,
            isAvailable: service.isMvpPrimary,
            gateLabel: service.statusNote,
            onTap: () => context.push(service.targetRoute),
          ),
        )
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Layanan Transportasi & Kurir'),
        const SizedBox(height: AppSpacing.sm),
        LayoutBuilder(
          builder: (context, constraints) {
            final twoCols = constraints.maxWidth >= 320;
            if (!twoCols) {
              return Column(
                children: cards
                    .map(
                      (card) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: card,
                      ),
                    )
                    .toList(),
              );
            }

            return Column(
              children: [
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: cards[0]),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: cards[1]),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: cards[2]),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: cards[3]),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildPromoBanner(BuildContext context, DemoHomeSnapshot? snapshot) {
    final promo =
        snapshot?.promo ??
        const DemoPromoItem(
          id: 'promo-demo-01',
          badgeLabel: 'Promo Demo',
          title: 'Informasi promo',
          description: 'Promo belum tersedia pada simulasi lokal ini.',
          actionLabel: 'Lihat Promo',
          targetRoute: CustomerRoutes.promos,
        );

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppColors.navyPrimary,
        borderRadius: AppRadius.cardBorder,
      ),
      child: Row(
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
                  decoration: const BoxDecoration(
                    color: AppColors.accentTint,
                    borderRadius: AppRadius.pillBorder,
                  ),
                  child: Text(
                    promo.badgeLabel,
                    style: AppTypography.labelMd.copyWith(
                      color: AppColors.accentOnTint,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  promo.title,
                  style: AppTypography.headlineSm.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  promo.description,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.navySoft,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                ElevatedButton(
                  key: const Key('home_promo_button'),
                  onPressed: () => context.push(promo.targetRoute),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.onPrimary,
                    elevation: 0,
                    minimumSize: const Size(120, 44),
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppRadius.pillBorder,
                    ),
                  ),
                  child: Text(promo.actionLabel),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.navySoft.withValues(alpha: 0.16),
              borderRadius: const BorderRadius.all(
                Radius.circular(AppRadius.lg),
              ),
              border: Border.all(
                color: AppColors.accentBright.withValues(alpha: 0.55),
              ),
            ),
            child: const Icon(
              Icons.local_offer_outlined,
              size: 32,
              color: AppColors.accentTint,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceInfoCard(
    BuildContext context,
    DemoHomeSnapshot? snapshot,
  ) {
    final title = snapshot?.serviceInfoTitle ?? 'Ojek Area Senayan (Demo)';
    final subtitle =
        snapshot?.serviceInfoSubtitle ??
        'Informasi layanan lokal · tanpa estimasi perjalanan';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Informasi Layanan', style: AppTypography.headlineSm),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          onTap: () => context.push(CustomerRoutes.rideDestination),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.successBg,
                  borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
                ),
                child: const Icon(
                  Icons.bolt,
                  color: AppColors.success,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTypography.titleMd),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.charcoalMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.charcoalMuted),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDemoSimulationControls(
    BuildContext context,
    CustomerSessionController controller,
  ) {
    return AppCard(
      backgroundColor: AppColors.warmWell,
      child: Material(
        color: AppColors.warmWell,
        child: ExpansionTile(
          key: const Key('home_demo_facilities'),
          tilePadding: EdgeInsets.zero,
          childrenPadding: EdgeInsets.zero,
          leading: const Icon(
            Icons.science_outlined,
            color: AppColors.navyPrimary,
          ),
          title: const Text('Fasilitas DEMO'),
          subtitle: const Text(
            'Kontrol simulasi dan inventaris layar Customer',
          ),
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: StatusBadge(
                label: 'MODE DEMO - DATA SIMULASI LOKAL',
                icon: Icons.science_outlined,
                tone: StatusTone.info,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Tahap 3C menggunakan data dummy lokal tanpa koneksi backend, SMS OTP, atau GPS perangkat.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.charcoalMuted,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                AppChip(
                  label: 'Simulasi Loading',
                  selected: controller.isHomeLoading,
                  onTap: () => controller.loadHomeData(),
                ),
                AppChip(
                  label: 'Simulasi Error',
                  selected: controller.homeError != null,
                  onTap: () => controller.loadHomeData(simulateError: true),
                ),
                AppChip(
                  label: 'Simulasi Offline',
                  selected: controller.isOfflineSimulated,
                  onTap: () => controller.setOfflineSimulated(
                    !controller.isOfflineSimulated,
                  ),
                ),
                AppChip(
                  label: 'Keluar Sesi Demo',
                  selected: false,
                  onTap: () async {
                    await CustomerSessionScope.logout(context);
                  },
                ),
                AppTextButton(
                  key: const Key('home_demo_route_directory'),
                  label: 'Daftar 27 Layar Pelanggan',
                  onPressed: () => _showRouteDirectory(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showRouteDirectory(BuildContext context) {
    // Bound the sheet to the current viewport so short browser windows and
    // compact phones scroll the list instead of overflowing the sheet column.
    final sheetHeight = (MediaQuery.sizeOf(context).height * 0.72).clamp(
      240.0,
      420.0,
    );

    return AppBottomSheet.show<void>(
      context: context,
      child: SizedBox(
        height: sheetHeight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Inventaris 27 Layar Pelanggan',
              style: AppTypography.headlineSm,
            ),
            const SizedBox(height: AppSpacing.xs),
            const Text(
              'Seluruh rute sesuai Design Freeze Google Stitch.',
              style: AppTypography.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: ListView.separated(
                key: const Key('home_demo_route_list'),
                itemCount: CustomerRoutes.inventory.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, color: AppColors.warmBorder),
                itemBuilder: (itemContext, index) {
                  final spec = CustomerRoutes.inventory[index];
                  return ListTile(
                    key: Key('demo_route_${spec.index}'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      '${spec.index}. ${spec.name}',
                      style: AppTypography.titleSm,
                    ),
                    subtitle: Text(spec.path, style: AppTypography.bodySmall),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(itemContext).pop();
                      context.push(CustomerRoutes.samplePath(spec.path));
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
