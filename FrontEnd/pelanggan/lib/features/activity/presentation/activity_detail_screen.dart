import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/customer_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_states.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../common/flow_screen_shell.dart';
import '../../delivery/state/delivery_scope.dart';
import '../../food/state/food_scope.dart';
import '../../payment/models/payment_models.dart';
import '../../payment/state/payment_scope.dart';
import '../../ride/state/ride_scope.dart';
import '../data/activity_aggregator.dart';
import '../models/activity_models.dart';

/// Screen 12: Pelanggan Detail Pesanan & Transaksi (CUS-12).
class CustomerActivityDetailScreen extends StatelessWidget {
  const CustomerActivityDetailScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final detail = ActivityAggregator.buildDetail(
      orderId: orderId,
      rideOrders: RideScope.of(context).orders,
      foodOrders: FoodScope.of(context).orders,
      deliveryOrders: DeliveryScope.of(context).orders,
      payment: PaymentScope.of(context),
    );
    final spec = CustomerRoutes.inventory[11];

    return FlowScreenShell(
      spec: spec,
      headline: 'Detail Pesanan',
      subtitle: 'Pesanan demo: $orderId',
      child: detail == null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ErrorStateView(
                  title: 'Pesanan demo tidak ditemukan',
                  message:
                      'ID pesanan ini tidak ada pada state lokal aplikasi. '
                      'Pesanan demo tidak bertahan setelah aplikasi ditutup.',
                  requestId: orderId,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppSecondaryButton(
                  label: 'Kembali ke Aktivitas',
                  onPressed: () => context.go(CustomerRoutes.activity),
                ),
              ],
            )
          : _DetailContent(detail: detail),
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({required this.detail});

  final ActivityDetail detail;

  Future<void> _copyOrderId(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: detail.entry.orderId));
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('ID pesanan demo disalin.')));
  }

  @override
  Widget build(BuildContext context) {
    final entry = detail.entry;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                      color: AppColors.navyPrimary,
                      borderRadius: BorderRadius.all(Radius.circular(14)),
                    ),
                    child: Icon(entry.service.icon, color: AppColors.onPrimary),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${entry.service.label} · ${entry.formattedDate}',
                          style: AppTypography.headlineSm,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        StatusBadge(
                          label: entry.statusLabel,
                          icon: Icons.circle,
                          tone: switch (entry.stateGroup) {
                            ActivityStateGroup.active => StatusTone.warning,
                            ActivityStateGroup.completed => StatusTone.success,
                            ActivityStateGroup.cancelled => StatusTone.neutral,
                            ActivityStateGroup.failed => StatusTone.error,
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      entry.orderId,
                      style: AppTypography.monoTabular.copyWith(fontSize: 12),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Salin ID pesanan',
                    icon: const Icon(Icons.copy_all_outlined, size: 20),
                    onPressed: () => _copyOrderId(context),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _DetailSection(
          title: 'Informasi pesanan',
          children: [
            for (var index = 0; index < detail.infoRows.length; index++) ...[
              if (index > 0)
                const Divider(
                  height: AppSpacing.lg,
                  color: AppColors.warmBorder,
                ),
              FlowValueRow(
                label: detail.infoRows[index].label,
                value: detail.infoRows[index].value,
              ),
            ],
          ],
        ),
        if (detail.amountRows.isNotEmpty || detail.totalAmount != null) ...[
          const SizedBox(height: AppSpacing.lg),
          _DetailSection(
            title: 'Ringkasan biaya demo',
            children: [
              for (final row in detail.amountRows) ...[
                FlowValueRow(label: row.label, value: row.formattedAmount),
                const SizedBox(height: AppSpacing.sm),
              ],
              if (detail.totalAmount != null) ...[
                const Divider(
                  height: AppSpacing.lg,
                  color: AppColors.warmBorder,
                ),
                FlowValueRow(
                  label: detail.totalLabel ?? 'Total demo',
                  value: formatActivityRupiah(detail.totalAmount!),
                  emphasize: true,
                ),
              ],
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        _DetailSection(
          title: 'Status pembayaran',
          children: [
            FlowValueRow(
              label: 'Metode',
              value: detail.paymentMethodLabel ?? 'Belum dipilih',
            ),
            const SizedBox(height: AppSpacing.sm),
            FlowValueRow(
              label: 'Status',
              value: detail.paymentStatusLabel ?? 'Belum dibayar (Demo)',
            ),
            if (detail.canOpenPayment) ...[
              const SizedBox(height: AppSpacing.md),
              AppSecondaryButton(
                label: 'Buka Status Pembayaran (Demo)',
                icon: Icons.payments_outlined,
                onPressed: () => _openPayment(context),
              ),
            ],
          ],
        ),
        if (detail.note != null) ...[
          const SizedBox(height: AppSpacing.lg),
          FlowNoticeCard(
            icon: Icons.science_outlined,
            title: 'Batas data demo',
            message: detail.note!,
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        AppPrimaryButton(
          label: 'Ajukan Pengaduan (Demo)',
          icon: Icons.support_agent_outlined,
          onPressed: () => context.push(
            '${CustomerRoutes.help}?orderId=${Uri.encodeComponent(entry.orderId)}',
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppSecondaryButton(
          label: 'Kembali ke Aktivitas',
          onPressed: () => context.go(CustomerRoutes.activity),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextButton(
          label: 'Buka Bantuan & Keluhan',
          onPressed: () => context.push(CustomerRoutes.help),
        ),
      ],
    );
  }

  void _openPayment(BuildContext context) {
    final service = PaymentServiceX.tryParse(detail.entry.service.id);
    final amount = detail.totalAmount;
    if (service == null || amount == null || amount <= 0) return;
    final path = CustomerRoutes.paymentStatusPattern.replaceFirst(
      ':orderId',
      detail.entry.orderId,
    );
    context.push('$path?service=${service.id}&amount=$amount&ready=true');
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.titleMd),
          const SizedBox(height: AppSpacing.md),
          ...children,
        ],
      ),
    );
  }
}
