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
    final history = driver.history.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return DriverScreenShell(
      title: 'Riwayat Pesanan',
      currentRoute: DriverRoutes.history,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (history.isEmpty)
            EmptyStateView(
              title: 'Belum ada riwayat pesanan DEMO',
              description: 'Hanya order selesai dari sesi aktif yang muncul di sini. Riwayat tidak tersimpan setelah logout.',
              icon: Icons.history,
              actionLabel: 'Kembali ke Beranda',
              onAction: () => context.go(DriverRoutes.home),
            )
          else
            for (final order in history) ...[
              AppCard(
                key: Key('driver_history_order_${order.id}'),
                onTap: () => context.push(
                  DriverRoutes.samplePath(DriverRoutes.historyDetailPattern)
                      .replaceFirst('order-001', order.id),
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
                        const StatusBadge(
                          label: 'Selesai (Demo)',
                          icon: Icons.check_circle_outline,
                          tone: StatusTone.success,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text('ID: ${order.id}', style: AppTypography.monoTabular),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Waktu order DEMO: ${_formatDateTime(context, order.createdAt)}',
                      style: AppTypography.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${order.pickupAddress} → ${order.destinationAddress}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const Text(
                      'Nominal tidak tersedia · pembayaran DEMO tetap PENDING',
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
    if (order == null || order.status != DriverOrderStatus.completed) {
      return DriverScreenShell(
        title: 'Detail Riwayat',
        child: ErrorStateView(
          title: 'Riwayat tidak ditemukan',
          message: 'Data order tidak ada pada sesi Driver DEMO ini.',
          onRetry: () => context.go(DriverRoutes.history),
        ),
      );
    }
    final vehicle = driver.activeVehicle;
    return DriverScreenShell(
      title: 'Detail Riwayat',
      subtitle: 'Snapshot order lokal DEMO. Nilai biaya dan komisi tidak dihitung di aplikasi.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(order.service.label, style: AppTypography.headlineSm),
                const SizedBox(height: AppSpacing.sm),
                SelectableText('ID order: ${order.id}'),
                const SizedBox(height: AppSpacing.sm),
                const StatusBadge(
                  label: 'Selesai (Demo)',
                  icon: Icons.check_circle_outline,
                  tone: StatusTone.success,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          DriverInfoCard(
            title: 'Waktu order DEMO',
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
          const GatedNoticeBanner(
            gateId: 'TD-11 / TD-14 / TD-15',
            title: 'Rincian keuangan belum tersedia',
            description: 'Tarif, status pembayaran Tunai final, komisi, dan pendapatan bersih tidak diisi tanpa aturan/data resmi.',
          ),
          const SizedBox(height: AppSpacing.md),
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
      helpText: 'Pilih tanggal DEMO',
    );
    if (selected != null && mounted) {
      setState(() {
        _selectedDate = selected;
        _period = 'Tanggal dipilih';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final driver = DriverScope.of(context);
    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    final startOfWeek = startOfToday.subtract(
      Duration(days: startOfToday.weekday - DateTime.monday),
    );
    final orders = driver.history.where((order) {
      final created = order.createdAt.toLocal();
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
    }).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final periodLabel = _selectedDate == null
        ? _period
        : MaterialLocalizations.of(context).formatMediumDate(_selectedDate!);

    return DriverScreenShell(
      title: 'Pendapatan',
      currentRoute: DriverRoutes.earnings,
      subtitle: 'Aktivitas DEMO mengikuti periode yang dipilih.',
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
          const GatedNoticeBanner(
            gateId: 'TD-11 / TD-14 / TD-15',
            title: 'Nilai finansial masih gated',
            description: 'Tarif, pembayaran terkonfirmasi, komisi, dan pendapatan bersih tidak dihitung atau ditampilkan. Daftar di bawah hanya aktivitas layanan DEMO.',
          ),
          const SizedBox(height: AppSpacing.md),
          DriverInfoCard(title: 'Periode aktivitas', value: periodLabel),
          const SizedBox(height: AppSpacing.md),
          if (orders.isEmpty)
            const EmptyStateView(
              title: 'Belum ada aktivitas selesai pada periode ini',
              description: 'Order selesai DEMO akan bersumber dari riwayat sesi. Nilai pendapatan dan komisi tetap kosong sampai aturan resmi tersedia.',
              icon: Icons.account_balance_wallet_outlined,
            )
          else ...[
            Text('Order selesai DEMO', style: AppTypography.headlineSm),
            const SizedBox(height: AppSpacing.sm),
            for (final order in orders) ...[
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
                          label: 'Selesai DEMO',
                          icon: Icons.check_circle_outline,
                          tone: StatusTone.success,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text('ID: ${order.id}', style: AppTypography.monoTabular),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Waktu order DEMO: ${_formatDateTime(context, order.createdAt)}',
                      style: AppTypography.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Nominal tidak tersedia · ${order.paymentStatus.label}',
                      style: AppTypography.bodySmall,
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
