import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/customer_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../core/widgets/app_states.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../account/state/account_scope.dart';
import '../../delivery/state/delivery_scope.dart';
import '../../food/state/food_scope.dart';
import '../../payment/state/payment_scope.dart';
import '../../ride/state/ride_scope.dart';
import '../data/activity_aggregator.dart';
import '../models/activity_models.dart';

/// Screen 8: Pelanggan Aktivitas (CUS-08).
class CustomerActivityScreen extends StatefulWidget {
  const CustomerActivityScreen({super.key});

  @override
  State<CustomerActivityScreen> createState() => _CustomerActivityScreenState();
}

class _CustomerActivityScreenState extends State<CustomerActivityScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);

  ActivityService? _serviceFilter;
  ActivityStatusFilter _statusFilter = ActivityStatusFilter.all;

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _resetFilters() {
    setState(() {
      _serviceFilter = null;
      _statusFilter = ActivityStatusFilter.all;
    });
  }

  ActivityEntry? _firstActiveEntry(List<ActivityEntry> entries) {
    for (final entry in entries) {
      if (entry.stateGroup == ActivityStateGroup.active) return entry;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final account = CustomerAccountScope.of(context);
    final entries = ActivityAggregator.buildEntries(
      rideOrders: RideScope.of(context).orders,
      foodOrders: FoodScope.of(context).orders,
      deliveryOrders: DeliveryScope.of(context).orders,
      payment: PaymentScope.of(context),
    );
    final visible = filterActivityEntries(
      entries,
      service: _serviceFilter,
      status: _statusFilter,
    );
    final activeEntry = _firstActiveEntry(entries);

    return Scaffold(
      backgroundColor: AppColors.warmBg,
      appBar: AppBar(
        title: const Text('Aktivitas'),
        actions: [
          Badge.count(
            count: account.unreadNotificationCount,
            isLabelVisible: account.unreadNotificationCount > 0,
            backgroundColor: AppColors.accent,
            child: IconButton(
              tooltip: 'Buka notifikasi',
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () => context.push(CustomerRoutes.notifications),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        bottom: TabBar(
          controller: _tabs,
          labelColor: AppColors.navyPrimary,
          unselectedLabelColor: AppColors.charcoalMuted,
          indicatorColor: AppColors.navyPrimary,
          indicatorWeight: 3,
          dividerColor: AppColors.warmBorder,
          labelStyle: AppTypography.titleSm,
          tabs: const [
            Tab(text: 'Pesanan'),
            Tab(text: 'Transaksi'),
          ],
        ),
      ),
      bottomNavigationBar: CustomerBottomNav(
        currentRoute: CustomerRoutes.activity,
        onSelectRoute: (route) => context.go(route),
      ),
      body: AnimatedBuilder(
        animation: _tabs,
        builder: (context, _) {
          final isTransactionTab = _tabs.index == 1;
          final tabEntries = isTransactionTab
              ? visible.where((entry) => entry.isTransaction).toList()
              : visible;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageMargin,
                  AppSpacing.md,
                  AppSpacing.pageMargin,
                  0,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    CustomerRoutes.inventory[7].name,
                    style: AppTypography.labelMd.copyWith(
                      color: AppColors.charcoalMuted,
                    ),
                  ),
                ),
              ),
              if (activeEntry != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageMargin,
                    AppSpacing.md,
                    AppSpacing.pageMargin,
                    0,
                  ),
                  child: _ActiveOrderBanner(entry: activeEntry),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageMargin,
                  AppSpacing.md,
                  AppSpacing.pageMargin,
                  0,
                ),
                child: _buildFilters(),
              ),
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.navyPrimary,
                  onRefresh: () async {
                    // Data demo berada di memori controller; tarik untuk
                    // menyegarkan proyeksi tanpa memanggil backend.
                    await Future<void>.delayed(Duration.zero);
                    if (mounted) setState(() {});
                  },
                  child: tabEntries.isEmpty
                      ? ListView(
                          padding: const EdgeInsets.all(AppSpacing.pageMargin),
                          children: [
                            _buildEmptyState(
                              hasAnyEntries: entries.isNotEmpty,
                              isTransactionTab: isTransactionTab,
                            ),
                          ],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.pageMargin,
                            AppSpacing.md,
                            AppSpacing.pageMargin,
                            AppSpacing.section,
                          ),
                          itemCount: tabEntries.length + 1,
                          separatorBuilder: (_, index) => SizedBox(
                            height: index == 0 ? AppSpacing.md : AppSpacing.sm,
                          ),
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return const _ActivityDemoNotice();
                            }
                            final entry = tabEntries[index - 1];
                            return _ActivityEntryCard(
                              key: Key('activity_entry_${entry.orderId}'),
                              entry: entry,
                              showAmount: isTransactionTab,
                            );
                          },
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilters() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              AppChip(
                label: 'Semua layanan',
                selected: _serviceFilter == null,
                onTap: () => setState(() => _serviceFilter = null),
              ),
              for (final service in ActivityService.values) ...[
                const SizedBox(width: AppSpacing.sm),
                AppChip(
                  label: service.shortLabel,
                  selected: _serviceFilter == service,
                  onTap: () => setState(() => _serviceFilter = service),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final filter in ActivityStatusFilter.values) ...[
                if (filter != ActivityStatusFilter.all)
                  const SizedBox(width: AppSpacing.sm),
                AppChip(
                  label: filter.label,
                  selected: _statusFilter == filter,
                  onTap: () => setState(() => _statusFilter = filter),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState({
    required bool hasAnyEntries,
    required bool isTransactionTab,
  }) {
    if (hasAnyEntries &&
        (_serviceFilter != null || _statusFilter != ActivityStatusFilter.all)) {
      return EmptyStateView(
        title: 'Tidak ada data yang cocok',
        description:
            'Kombinasi filter layanan dan status ini belum memiliki data demo. '
            'Reset filter untuk melihat seluruh riwayat.',
        icon: Icons.filter_alt_off_outlined,
        actionLabel: 'Reset filter',
        onAction: _resetFilters,
      );
    }

    return EmptyStateView(
      title: isTransactionTab ? 'Belum ada transaksi' : 'Belum ada pesanan',
      description: isTransactionTab
          ? 'Pembayaran demo yang berhasil muncul di sini. Pesanan yang selesai '
                'tetapi belum dibayar tetap ada di tab Pesanan.'
          : 'Pesanan Ojek, Mobil, Makanan, dan Kirim yang dibuat di perangkat '
                'ini akan tampil di sini sebagai riwayat DEMO lokal.',
      icon: isTransactionTab
          ? Icons.receipt_long_outlined
          : Icons.route_outlined,
      actionLabel: 'Buka Beranda',
      onAction: () => context.go(CustomerRoutes.home),
    );
  }
}

class _ActivityDemoNotice extends StatelessWidget {
  const _ActivityDemoNotice();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.science_outlined, size: 16, color: AppColors.accent),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            'Riwayat DEMO lokal dari empat layanan. Data tidak bertahan '
            'setelah aplikasi ditutup dan bukan riwayat transaksi resmi.',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.charcoalMuted,
            ),
          ),
        ),
      ],
    );
  }
}

class _ActiveOrderBanner extends StatelessWidget {
  const _ActiveOrderBanner({required this.entry});

  final ActivityEntry entry;

  @override
  Widget build(BuildContext context) {
    final target = entry.trackingRoute;
    return AppCard(
      borderColor: AppColors.navyPrimary,
      backgroundColor: AppColors.navySoft,
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: target == null ? null : () => context.push(target),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.navyPrimary,
              borderRadius: BorderRadius.all(Radius.circular(AppRadius.sm)),
            ),
            child: Icon(
              entry.service.icon,
              color: AppColors.onPrimary,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pesanan aktif · ${entry.service.label}',
                  style: AppTypography.titleSm,
                ),
                const SizedBox(height: 2),
                Text(
                  entry.statusLabel,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.charcoalMuted,
                  ),
                ),
              ],
            ),
          ),
          if (target != null)
            const Icon(Icons.chevron_right, color: AppColors.navyPrimary),
        ],
      ),
    );
  }
}

class _ActivityEntryCard extends StatelessWidget {
  const _ActivityEntryCard({
    super.key,
    required this.entry,
    required this.showAmount,
  });

  final ActivityEntry entry;
  final bool showAmount;

  StatusTone get _tone => switch (entry.stateGroup) {
    ActivityStateGroup.active => StatusTone.warning,
    ActivityStateGroup.completed => StatusTone.success,
    ActivityStateGroup.cancelled => StatusTone.neutral,
    ActivityStateGroup.failed => StatusTone.error,
  };

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => context.push(entry.detailRoute),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.navySoft,
              borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
            ),
            child: Icon(entry.service.icon, color: AppColors.navyPrimary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(entry.displayTitle, style: AppTypography.titleSm),
                    StatusBadge(
                      label: entry.statusLabel,
                      icon: Icons.circle,
                      tone: _tone,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  entry.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.charcoalMuted,
                  ),
                ),
                if (showAmount) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          entry.paymentLabel ?? 'Belum dibayar (Demo)',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.charcoalMuted,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        entry.amount == null
                            ? 'Tarif belum tersedia'
                            : formatActivityRupiah(entry.amount!),
                        style: AppTypography.titleSm.copyWith(
                          color: AppColors.navyPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          const Icon(Icons.chevron_right, color: AppColors.charcoalMuted),
        ],
      ),
    );
  }
}
