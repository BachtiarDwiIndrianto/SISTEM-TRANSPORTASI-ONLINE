import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/customer_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_states.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../common/flow_screen_shell.dart';
import '../models/payment_models.dart';
import '../state/payment_scope.dart';

class PaymentStatusScreen extends StatefulWidget {
  const PaymentStatusScreen({
    super.key,
    required this.orderId,
    required this.service,
    required this.amount,
    required this.serviceCompleted,
  });

  final String orderId;
  final PaymentService? service;
  final int? amount;
  final bool serviceCompleted;

  @override
  State<PaymentStatusScreen> createState() => _PaymentStatusScreenState();
}

class _PaymentStatusScreenState extends State<PaymentStatusScreen> {
  bool _registered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_registered) return;
    _registered = true;
    final service = widget.service;
    if (service != null) {
      PaymentScope.of(context).registerOrder(
        DemoPaymentOrder(
          id: widget.orderId,
          service: service,
          serviceCompleted: widget.serviceCompleted,
          amount: widget.amount,
        ),
      );
    }
  }

  String _rupiah(int amount) {
    final digits = amount.toString();
    final result = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) result.write('.');
      result.write(digits[i]);
    }
    return 'Rp$result';
  }

  void _choose(PaymentMethod method) {
    final payment = PaymentScope.of(context);
    final attempt = payment.beginAttempt(widget.orderId, method);
    if (attempt == null) return;
    if (method == PaymentMethod.qrisDemo) {
      context.push(_route(CustomerRoutes.paymentQrisPattern));
    } else if (method == PaymentMethod.externalWalletDemo) {
      context.push(_route(CustomerRoutes.paymentEWalletPattern));
    }
  }

  String _route(String pattern) =>
      pattern.replaceAll(':orderId', Uri.encodeComponent(widget.orderId));

  @override
  Widget build(BuildContext context) {
    final payment = PaymentScope.of(context);
    final order = payment.orderFor(widget.orderId);
    final attempt = payment.latestAttemptFor(widget.orderId);
    final status = payment.statusFor(widget.orderId);

    return FlowScreenShell(
      spec: CustomerRoutes.inventory[26],
      headline: 'Status Pembayaran',
      subtitle: 'Status pembayaran demo terpisah dari status layanan.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (order == null)
            const EmptyStateView(
              title: 'Data pesanan tidak ditemukan',
              description:
                  'Buka pembayaran dari ringkasan layanan yang sudah selesai.',
              icon: Icons.receipt_long_outlined,
            )
          else ...[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${order.service.label} (Demo)',
                    style: AppTypography.titleMd,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  SelectableText('ID pesanan: ${order.id}'),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    order.amount == null
                        ? 'Jumlah pembayaran belum ditetapkan (NEEDS CLARIFICATION).'
                        : order.service == PaymentService.food
                        ? 'Subtotal item demo (di luar ongkir): ${_rupiah(order.amount!)}'
                        : 'Tagihan demo: ${_rupiah(order.amount!)}',
                    style: AppTypography.headlineSm,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  StatusBadge(
                    label: status.label,
                    icon: status == PaymentStatus.paid
                        ? Icons.check_circle_outline
                        : Icons.schedule,
                    tone: status == PaymentStatus.paid
                        ? StatusTone.success
                        : status == PaymentStatus.failed
                        ? StatusTone.error
                        : StatusTone.warning,
                  ),
                  if (attempt != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text('Metode: ${attempt.method.label}'),
                    Text('ID percobaan: ${attempt.id}'),
                    if (attempt.method != PaymentMethod.cash &&
                        attempt.status == PaymentStatus.processing)
                      Text('Batas waktu demo: ${attempt.expiresAt}'),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (payment.attemptsFor(widget.orderId).length > 1) ...[
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Riwayat percobaan demo',
                      style: AppTypography.titleSm,
                    ),
                    for (final item in payment.attemptsFor(widget.orderId))
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xs),
                        child: Text(
                          '${item.id} · ${item.method.label} · ${item.status.label}',
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            if (!order.serviceCompleted)
              const FlowNoticeCard(
                icon: Icons.lock_outline,
                title: 'Layanan belum selesai',
                message: 'Pembayaran baru dapat dimulai setelah milestone layanan demo selesai.',
                tone: StatusTone.warning,
              )
            else if (order.amount == null || order.amount! <= 0)
              const FlowNoticeCard(
                icon: Icons.info_outline,
                title: 'Nominal belum tersedia',
                message: 'Tarif layanan ini belum ditetapkan. Pembayaran tidak dapat disimulasikan dengan nominal rekaan.',
                tone: StatusTone.warning,
              )
            else if (attempt != null &&
                (status == PaymentStatus.processing ||
                    status == PaymentStatus.pending)) ...[
              if (attempt.method == PaymentMethod.cash)
                AppPrimaryButton(
                  key: const Key('payment_cash_success'),
                  label: 'Simulasikan Tunai Diterima',
                  icon: Icons.check_circle_outline,
                  onPressed: () =>
                      payment.simulateResult(widget.orderId, succeeded: true),
                ),
              const SizedBox(height: AppSpacing.sm),
              AppSecondaryButton(
                label: 'Simulasikan Gagal',
                onPressed: () =>
                    payment.simulateResult(widget.orderId, succeeded: false),
              ),
              if (status == PaymentStatus.processing)
                AppTextButton(
                  label: 'Batalkan percobaan dan ganti metode',
                  onPressed: () => payment.cancelAttempt(widget.orderId),
                ),
              if (status == PaymentStatus.pending)
                AppTextButton(
                  label: 'Ganti metode pembayaran',
                  onPressed: () => payment.cancelAttempt(widget.orderId),
                ),
            ] else if (status != PaymentStatus.paid) ...[
              Text(
                'Pilih metode pembayaran (semua simulasi lokal):',
                style: AppTypography.titleSm,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppPrimaryButton(
                key: const Key('payment_method_cash'),
                label: 'Tunai (Demo)',
                icon: Icons.payments_outlined,
                onPressed: () => _choose(PaymentMethod.cash),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppSecondaryButton(
                key: const Key('payment_method_qris'),
                label: 'QRIS simulasi (Demo)',
                icon: Icons.qr_code_2,
                onPressed: () => _choose(PaymentMethod.qrisDemo),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppSecondaryButton(
                key: const Key('payment_method_wallet'),
                label: 'E-Wallet eksternal (Demo)',
                icon: Icons.account_balance_wallet_outlined,
                onPressed: () => _choose(PaymentMethod.externalWalletDemo),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (attempt != null)
                AppTextButton(
                  label: 'Coba metode lain (Demo)',
                  onPressed: () => payment.cancelAttempt(widget.orderId),
                ),
            ] else
              const FlowNoticeCard(
                icon: Icons.check_circle_outline,
                title: 'Simulasi selesai',
                message: 'Status berhasil hanya berlaku di demo lokal dan tidak memindahkan uang.',
                tone: StatusTone.success,
              ),
            const SizedBox(height: AppSpacing.md),
            const FlowNoticeCard(
              icon: Icons.science_outlined,
              title: 'Pembayaran DEMO',
              message: 'Tidak ada uang, bank, QRIS valid, provider e-wallet, atau gateway yang digunakan. Subtotal Makanan belum termasuk ongkir/biaya layanan. Timeout digital 5 menit; jumlah retry resmi masih NEEDS CLARIFICATION.',
            ),
          ],
        ],
      ),
    );
  }
}

class PaymentAttemptScreen extends StatelessWidget {
  const PaymentAttemptScreen({
    super.key,
    required this.method,
    required this.orderId,
  });

  final PaymentMethod method;
  final String orderId;

  @override
  Widget build(BuildContext context) {
    final payment = PaymentScope.of(context);
    final order = payment.orderFor(orderId);
    final attempt = payment.latestAttemptFor(orderId);
    final isQris = method == PaymentMethod.qrisDemo;

    return FlowScreenShell(
      spec: CustomerRoutes.inventory[isQris ? 24 : 25],
      headline: isQris ? 'QRIS Demo' : 'E-Wallet Eksternal Demo',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (order == null || attempt == null || attempt.method != method)
            const EmptyStateView(
              title: 'Percobaan pembayaran tidak ditemukan',
              description: 'Mulai pembayaran dari halaman Status Pembayaran.',
              icon: Icons.payment_outlined,
            )
          else ...[
            AppCard(
              child: Column(
                children: [
                  const StatusBadge(
                    label: 'DEMO · TIDAK VALID UNTUK PEMBAYARAN',
                    icon: Icons.science_outlined,
                    tone: StatusTone.warning,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (isQris) const _DemoQrArtwork(),
                  if (!isQris) ...[
                    const Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 54,
                      color: AppColors.navyPrimary,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const Text('Provider belum ditetapkan'),
                    const Text('Tidak ada aplikasi e-wallet yang dibuka.'),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  Text('ID percobaan: ${attempt.id}'),
                  Text('Batas waktu 5 menit: ${attempt.expiresAt}'),
                  const SizedBox(height: AppSpacing.sm),
                  StatusBadge(
                    label: payment.statusFor(orderId).label,
                    icon: Icons.schedule,
                    tone: StatusTone.info,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppPrimaryButton(
              key: const Key('payment_simulate_success'),
              label: 'Simulasikan Berhasil',
              icon: Icons.check_circle_outline,
              onPressed: attempt.status == PaymentStatus.processing
                  ? () => payment.simulateResult(orderId, succeeded: true)
                  : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppSecondaryButton(
              key: const Key('payment_simulate_failure'),
              label: 'Simulasikan Gagal',
              icon: Icons.error_outline,
              onPressed: attempt.status == PaymentStatus.processing
                  ? () => payment.simulateResult(orderId, succeeded: false)
                  : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextButton(
              label: 'Kembali ke Status Pembayaran',
              onPressed: () => context.pop(),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          const FlowNoticeCard(
            icon: Icons.info_outline,
            title: 'Tidak ada transaksi sungguhan',
            message: 'Konten ini hanya demo. QR tidak dapat dipindai untuk transfer; provider eksternal belum dipilih.',
          ),
        ],
      ),
    );
  }
}

class _DemoQrArtwork extends StatelessWidget {
  const _DemoQrArtwork();

  @override
  Widget build(BuildContext context) {
    const pattern = <String>[
      '111001101',
      '100110001',
      '101011101',
      '001101010',
      '110010011',
      '010111100',
      '101000101',
      '100111001',
      '111010111',
    ];
    return Container(
      width: 188,
      height: 188,
      padding: const EdgeInsets.all(10),
      color: Colors.white,
      child: Stack(
        children: [
          GridView.count(
            crossAxisCount: 9,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (var row = 0; row < 9; row++)
                for (var col = 0; col < 9; col++)
                  Container(
                    margin: const EdgeInsets.all(1),
                    color: pattern[row][col] == '1'
                        ? AppColors.charcoal
                        : Colors.white,
                  ),
            ],
          ),
          const Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.accentTint,
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Text(
                  'DEMO',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
