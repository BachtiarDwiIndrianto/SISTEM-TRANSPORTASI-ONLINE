import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/driver_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_states.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../common/driver_screen_shell.dart';
import '../../driver/models/driver_models.dart';
import '../../driver/state/driver_scope.dart';

class DriverHistoryScreen extends StatelessWidget {
  const DriverHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final driver = DriverScope.of(context);
    final isBackend = driver.hasBackendSession;
    final history = driver.history.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return DriverScreenShell(
      title: 'Riwayat Pesanan',
      currentRoute: DriverRoutes.history,
      actions: [
        if (isBackend)
          IconButton(
            tooltip: 'Muat ulang riwayat',
            onPressed: driver.isSyncing
                ? null
                : () => driver.refreshBackendDashboard(),
            icon: const Icon(Icons.refresh),
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isBackend && driver.isSyncing && history.isEmpty)
            const LoadingStateView(message: 'Memuat riwayat dari Supabase')
          else if (history.isEmpty)
            EmptyStateView(
              title: isBackend
                  ? 'Belum ada riwayat pesanan'
                  : 'Belum ada riwayat pesanan DEMO',
              description: isBackend
                  ? 'Pesanan yang telah selesai atau dibatalkan akan muncul di sini.'
                  : 'Hanya order selesai dari sesi aktif yang muncul di sini. Riwayat tidak tersimpan setelah logout.',
              icon: Icons.history,
              actionLabel: 'Kembali ke Beranda',
              onAction: () => context.go(DriverRoutes.home),
            )
          else
            for (final order in history) ...[
              AppCard(
                key: Key('driver_history_order_${order.id}'),
                onTap: () => context.push(
                  DriverRoutes.historyDetailPattern.replaceFirst(
                    ':orderId',
                    Uri.encodeComponent(order.id),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            order.service.label,
                            style: AppTypography.titleLg,
                          ),
                        ),
                        StatusBadge(
                          label: order.status.labelFor(isDemo: order.isDemo),
                          icon: order.status == DriverOrderStatus.completed
                              ? Icons.check_circle_outline
                              : Icons.cancel_outlined,
                          tone: order.status == DriverOrderStatus.completed
                              ? StatusTone.success
                              : StatusTone.neutral,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'ID: ${order.displayCode}',
                      style: AppTypography.monoTabular,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${order.isDemo ? 'Waktu order DEMO' : 'Waktu order'}: ${_formatDateTime(context, order.createdAt)}',
                      style: AppTypography.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${order.pickupAddress} -> ${order.destinationAddress}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      order.amount != null
                          ? 'Nominal: ${order.amount}'
                          : (order.isDemo
                                ? 'Nominal tidak tersedia · pembayaran DEMO tetap PENDING'
                                : 'Nominal menunggu tarif · status ${order.paymentStatus.label}'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
        ],
      ),
    );
  }
}

String _formatDateTime(BuildContext context, DateTime dateTime) {
  final local = dateTime.toLocal();
  final date = MaterialLocalizations.of(context).formatMediumDate(local);
  final time = MaterialLocalizations.of(context)
      .formatTimeOfDay(TimeOfDay.fromDateTime(local));
  return '$date · $time';
}

class DriverHistoryDetailScreen extends StatelessWidget {
  const DriverHistoryDetailScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final driver = DriverScope.of(context);
    final order = driver.orderById(orderId);
    final isValidHistory =
        order != null &&
        (order.status == DriverOrderStatus.completed ||
            order.status == DriverOrderStatus.cancelled);
    if (!isValidHistory) {
      return DriverScreenShell(
        title: 'Detail Riwayat',
        child: ErrorStateView(
          title: 'Riwayat tidak ditemukan',
          message: driver.hasBackendSession
              ? 'Data order tidak ditemukan di riwayat akun Anda.'
              : 'Data order tidak ada pada sesi Driver DEMO ini.',
          onRetry: () => context.go(DriverRoutes.history),
        ),
      );
    }
    final vehicle = driver.activeVehicle;
    return DriverScreenShell(
      title: 'Detail Riwayat',
      subtitle: order.isDemo
          ? 'Snapshot order lokal DEMO. Nilai biaya dan komisi tidak dihitung di aplikasi.'
          : 'Rincian order tersimpan di Supabase.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(order.service.label, style: AppTypography.headlineSm),
                const SizedBox(height: AppSpacing.sm),
                SelectableText('ID order: ${order.displayCode}'),
                const SizedBox(height: AppSpacing.sm),
                StatusBadge(
                  label: order.status.labelFor(isDemo: order.isDemo),
                  icon: Icons.check_circle_outline,
                  tone: order.status == DriverOrderStatus.completed
                      ? StatusTone.success
                      : StatusTone.neutral,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          DriverInfoCard(
            title: order.isDemo ? 'Waktu order DEMO' : 'Waktu order',
            value: _formatDateTime(context, order.createdAt),
            icon: Icons.schedule_outlined,
          ),
          const SizedBox(height: AppSpacing.sm),
          DriverInfoCard(
            title: 'Penjemputan',
            value: order.pickupAddress,
            icon: Icons.my_location,
          ),
          const SizedBox(height: AppSpacing.sm),
          DriverInfoCard(
            title: 'Tujuan',
            value: order.destinationAddress,
            icon: Icons.place_outlined,
          ),
          const SizedBox(height: AppSpacing.sm),
          DriverInfoCard(
            title: 'Kendaraan',
            value: vehicle == null
                ? 'Tidak tersedia'
                : '${vehicle.brandModel} · ${vehicle.plateNumber}',
            icon: Icons.directions_car_outlined,
          ),
          const SizedBox(height: AppSpacing.md),
          if (order.amount == null) ...[
            const GatedNoticeBanner(
              gateId: 'TD-11 / TD-14 / TD-15',
              title: 'Rincian keuangan belum tersedia',
              description: 'Tarif, status pembayaran Tunai final, komisi, dan pendapatan bersih tidak diisi tanpa aturan/data resmi.',
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          DriverInfoCard(
            title: 'Status pembayaran',
            value: order.paymentStatus.label,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppSecondaryButton(
            label: 'Kembali ke Riwayat',
            onPressed: () => context.go(DriverRoutes.history),
          ),
        ],
      ),
    );
  }
}

class DriverEarningsScreen extends StatefulWidget {
  const DriverEarningsScreen({super.key});

  @override
  State<DriverEarningsScreen> createState() => _DriverEarningsScreenState();
}

class _DriverEarningsScreenState extends State<DriverEarningsScreen> {
  String _period = 'Hari ini';
  DateTime? _selectedDate;

  Future<void> _chooseDate() async {
    final selected = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      initialDate: DateTime.now(),
      helpText: 'Pilih tanggal',
    );
    if (selected != null && mounted) {
      setState(() {
        _selectedDate = selected;
        _period = 'Tanggal dipilih';
      });
    }
  }

  bool _matchesPeriod(DateTime createdAt, DateTime now, DateTime startOfWeek) {
    final created = createdAt.toLocal();
    if (_selectedDate != null) {
      return created.year == _selectedDate!.year &&
          created.month == _selectedDate!.month &&
          created.day == _selectedDate!.day;
    }
    if (_period == 'Minggu ini') {
      return !created.isBefore(startOfWeek) && !created.isAfter(now);
    }
    return created.year == now.year &&
        created.month == now.month &&
        created.day == now.day;
  }

  @override
  Widget build(BuildContext context) {
    final driver = DriverScope.of(context);
    final isBackend = driver.hasBackendSession;
    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    final startOfWeek = startOfToday.subtract(
      Duration(days: startOfToday.weekday - DateTime.monday),
    );

    final backendEntries =
        driver.earnings
            .where((e) => _matchesPeriod(e.createdAt, now, startOfWeek))
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final demoOrders =
        driver.history
            .where((order) => _matchesPeriod(order.createdAt, now, startOfWeek))
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final periodLabel = _selectedDate == null
        ? _period
        : MaterialLocalizations.of(context).formatMediumDate(_selectedDate!);

    final hasItems = isBackend
        ? backendEntries.isNotEmpty
        : demoOrders.isNotEmpty;

    return DriverScreenShell(
      title: 'Pendapatan',
      currentRoute: DriverRoutes.earnings,
      subtitle: isBackend
          ? 'Data aktivitas dan catatan pendapatan dari Supabase.'
          : 'Aktivitas DEMO mengikuti periode yang dipilih.',
      actions: [
        if (isBackend)
          IconButton(
            tooltip: 'Muat ulang pendapatan',
            onPressed: driver.isSyncing
                ? null
                : () => driver.refreshBackendDashboard(),
            icon: const Icon(Icons.refresh),
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              for (final period in ['Hari ini', 'Minggu ini'])
                ChoiceChip(
                  label: Text(period),
                  selected: _selectedDate == null && _period == period,
                  onSelected: (_) => setState(() {
                    _period = period;
                    _selectedDate = null;
                  }),
                ),
              ActionChip(
                label: Text(
                  _selectedDate == null ? 'Pilih tanggal' : periodLabel,
                ),
                onPressed: _chooseDate,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (isBackend)
            const GatedNoticeBanner(
              gateId: 'TD-11 / TD-14',
              title: 'Hanya settlement terkonfirmasi yang dihitung',
              description: 'Pendapatan Driver memakai 85% tarif eligible setelah order selesai dan pembayaran berstatus lunas. Order demo dan pembayaran yang belum terkonfirmasi tidak dihitung.',
            )
          else
            const GatedNoticeBanner(
              gateId: 'TD-11 / TD-14 / TD-15',
              title: 'Nilai finansial demo tidak tersedia',
              description: 'Data demo tidak mewakili settlement. Tarif dan pendapatan hanya ditampilkan dari transaksi backend yang memenuhi syarat.',
            ),
          const SizedBox(height: AppSpacing.md),
          DriverInfoCard(title: 'Periode aktivitas', value: periodLabel),
          const SizedBox(height: AppSpacing.md),
          if (!hasItems)
            EmptyStateView(
              title: 'Belum ada aktivitas selesai pada periode ini',
              description: isBackend
                  ? 'Settlement yang memenuhi syarat akan muncul setelah perjalanan selesai dan pembayaran lunas.'
                  : 'Order selesai demo berasal dari riwayat sesi dan tidak memiliki nilai settlement.',
              icon: Icons.account_balance_wallet_outlined,
            )
          else if (isBackend) ...[
            Text('Catatan pendapatan selesai', style: AppTypography.headlineSm),
            const SizedBox(height: AppSpacing.sm),
            for (final entry in backendEntries) ...[
              AppCard(
                key: Key('driver_earnings_order_${entry.orderId}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.service.label,
                            style: AppTypography.titleMd,
                          ),
                        ),
                        StatusBadge(
                          label: entry.status == 'CONFIRMED'
                              ? 'Terkonfirmasi'
                              : 'Menunggu pembayaran',
                          icon: Icons.schedule_outlined,
                          tone: StatusTone.info,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Order ${entry.publicId} · ${_formatDateTime(context, entry.createdAt)}',
                      style: AppTypography.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      entry.status == 'CONFIRMED' && entry.amount != null
                          ? 'Pendapatan bersih: Rp ${_formatRupiah(entry.amount!)}'
                          : 'Pendapatan tampil setelah order selesai dan pembayaran lunas.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ] else ...[
            Text('Order selesai DEMO', style: AppTypography.headlineSm),
            const SizedBox(height: AppSpacing.sm),
            for (final order in demoOrders) ...[
              AppCard(
                key: Key('driver_earnings_order_${order.id}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            order.service.label,
                            style: AppTypography.titleMd,
                          ),
                        ),
                        const StatusBadge(
                          label: 'Selesai (Demo)',
                          icon: Icons.check_circle_outline,
                          tone: StatusTone.success,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'ID ${order.id} · ${_formatDateTime(context, order.createdAt)}',
                      style: AppTypography.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    const Text(
                      'Nominal settlement tidak tersedia untuk order demo.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
        ],
      ),
    );
  }
}

String _formatRupiah(double amount) {
  final rounded = amount.round().toString();
  return rounded.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');
}
