import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_states.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../common/flow_screen_shell.dart';
import '../models/payment_models.dart';

/// Server-confirmed payment state for a CR001 order. It never marks an order
/// paid from local demo state.
class BackendPaymentCard extends StatelessWidget {
  const BackendPaymentCard({
    super.key,
    required this.payment,
    this.isLoading = false,
    this.error,
    this.onRefresh,
    this.onStartPayment,
    this.onStartLocalPayment,
    this.onLocalMockResult,
    this.onCashFallback,
  });

  final BackendPayment payment;
  final bool isLoading;
  final String? error;
  final VoidCallback? onRefresh;
  final VoidCallback? onStartPayment;
  final ValueChanged<String>? onStartLocalPayment;
  final ValueChanged<String>? onLocalMockResult;
  final VoidCallback? onCashFallback;

  @override
  Widget build(BuildContext context) {
    final status = payment.status.toUpperCase();
    final tone = switch (status) {
      'PAID' => StatusTone.success,
      'FAILED' || 'EXPIRED' || 'CANCELLED' => StatusTone.error,
      'REFUNDED' => StatusTone.info,
      _ => StatusTone.warning,
    };
    final mockMethodLabel =
        payment.method == 'EWALLET' ? 'E-Wallet' : 'QRIS';
    final hasLocalMockAttempt = payment.isLocalMock &&
        status == 'PENDING' &&
        payment.attemptCount > 0;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Pembayaran dari server', style: AppTypography.titleMd),
              StatusBadge(
                key: const Key('backend_payment_status'),
                label: payment.statusLabel,
                icon: status == 'PAID'
                    ? Icons.check_circle_outline
                    : Icons.schedule,
                tone: tone,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          FlowValueRow(
            label: 'Tagihan',
            value: _rupiah(payment.amount),
            emphasize: true,
          ),
          if (payment.method.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            FlowValueRow(
              label: 'Metode',
              value: payment.method == 'MIDTRANS'
                  ? _paymentMethodLabel(payment.paymentType)
                  : payment.method == 'EWALLET'
                  ? 'E-Wallet'
                  : payment.method,
            ),
          ],
          if (payment.method == 'CASH' && payment.status == 'PENDING') ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Tunai dipilih. Pembayaran dicatat setelah Driver mengonfirmasi penerimaan.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.charcoalMuted,
              ),
            ),
          ],
          if (payment.attemptCount > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            FlowValueRow(
              label: 'Percobaan pembayaran',
              value: payment.maxAttempts == null
                  ? '${payment.attemptCount}'
                  : '${payment.attemptCount} dari ${payment.maxAttempts}',
            ),
          ],
          if (payment.confirmedAt != null) ...[
            const SizedBox(height: AppSpacing.sm),
            FlowValueRow(
              label: 'Dikonfirmasi server',
              value: payment.confirmedAt.toString(),
            ),
          ],
          if (!payment.isLocalMock && payment.hasPaymentLink) ...[
            const SizedBox(height: AppSpacing.md),
            Text('Pembayaran QRIS', style: AppTypography.titleSm),
            const SizedBox(height: AppSpacing.xs),
            SelectableText(
              payment.paymentUrl!,
              key: const Key('backend_payment_url'),
              style: AppTypography.monoTabular.copyWith(fontSize: 12),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppPrimaryButton(
              key: const Key('backend_open_payment_link'),
              label: 'Lanjut ke halaman pembayaran',
              icon: Icons.open_in_new,
              onPressed: () => _openPaymentUrl(context),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppSecondaryButton(
              label: 'Salin tautan pembayaran',
              icon: Icons.copy_all_outlined,
              onPressed: () => _copyPaymentUrl(context),
            ),
            if (payment.expiresAt != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Bayar sebelum ${payment.expiresAt!.toLocal()}.',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.charcoalMuted,
                ),
              ),
            ],
          ] else if (hasLocalMockAttempt) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Percobaan $mockMethodLabel simulasi aktif. Pilih hasil pembayaran di bawah untuk melanjutkan.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.charcoalMuted,
              ),
            ),
          ] else if (status == 'PENDING' || status == 'PROCESSING') ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              payment.orderStatus != 'COMPLETED'
                  ? 'Pembayaran baru tersedia setelah layanan selesai.'
                  : !payment.digitalRetryConfigured
                  ? 'Pembayaran digital belum siap di server.'
                  : payment.attemptCount > 0 &&
                        payment.maxAttempts != null &&
                        payment.attemptCount >= payment.maxAttempts!
                  ? 'Batas percobaan pembayaran tercapai; perbarui status atau pilih fallback jika tersedia.'
                  : status == 'PROCESSING'
                  ? 'Tautan pembayaran sedang disiapkan oleh server.'
                  : 'Buat tautan QRIS untuk membayar pesanan yang sudah selesai.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.charcoalMuted,
              ),
            ),
          ] else if (status == 'FAILED' ||
              status == 'EXPIRED' ||
              status == 'CANCELLED') ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Percobaan digital ${payment.statusLabel.toLowerCase()}. Anda dapat mencoba lagi atau memilih fallback Tunai jika tersedia.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.charcoalMuted,
              ),
            ),
          ],
          if (payment.expiresAt != null &&
              payment.latestAttemptStatus == 'PENDING') ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Percobaan ini kedaluwarsa pada ${payment.expiresAt!.toLocal()}.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.charcoalMuted,
              ),
            ),
          ],
          if (payment.canStartPayment &&
              (onStartPayment != null || onStartLocalPayment != null)) ...[
            const SizedBox(height: AppSpacing.md),
            AppPrimaryButton(
              key: const Key('backend_start_digital_payment'),
              label: status == 'FAILED' ||
                      status == 'EXPIRED' ||
                      status == 'CANCELLED'
                  ? (payment.isLocalMock
                      ? 'Coba $mockMethodLabel simulasi lagi'
                      : 'Coba QRIS lagi')
                  : (payment.isLocalMock
                      ? 'Bayar dengan $mockMethodLabel simulasi'
                      : 'Bayar dengan QRIS'),
              icon: Icons.qr_code_2,
              isLoading: isLoading,
              onPressed: isLoading
                  ? null
                  : () {
                      if (payment.isLocalMock &&
                          onStartLocalPayment != null) {
                        onStartLocalPayment?.call(
                          payment.method == 'EWALLET' ? 'EWALLET' : 'QRIS',
                        );
                      } else {
                        onStartPayment?.call();
                      }
                    },
            ),
          ],
          if (payment.isLocalMock &&
              onLocalMockResult != null &&
              hasLocalMockAttempt) ...[
            const SizedBox(height: AppSpacing.md),
            Text('Hasil simulasi pembayaran', style: AppTypography.titleSm),
            const SizedBox(height: AppSpacing.xs),
            AppPrimaryButton(
              key: const Key('local_mock_result_paid'),
              label: 'Tandai lunas (PAID)',
              icon: Icons.check_circle_outline,
              isLoading: isLoading,
              onPressed: isLoading ? null : () => onLocalMockResult?.call('PAID'),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                AppSecondaryButton(
                  key: const Key('local_mock_result_failed'),
                  label: 'Gagal (FAILED)',
                  isFullWidth: false,
                  onPressed: isLoading
                      ? null
                      : () => onLocalMockResult?.call('FAILED'),
                ),
                AppSecondaryButton(
                  key: const Key('local_mock_result_expired'),
                  label: 'Kedaluwarsa (EXPIRED)',
                  isFullWidth: false,
                  onPressed: isLoading
                      ? null
                      : () => onLocalMockResult?.call('EXPIRED'),
                ),
                AppSecondaryButton(
                  key: const Key('local_mock_result_cancelled'),
                  label: 'Dibatalkan (CANCELLED)',
                  isFullWidth: false,
                  onPressed: isLoading
                      ? null
                      : () => onLocalMockResult?.call('CANCELLED'),
                ),
              ],
            ),
          ],
          if (payment.isLocalMock &&
              onLocalMockResult != null &&
              status == 'PAID') ...[
            const SizedBox(height: AppSpacing.md),
            AppSecondaryButton(
              key: const Key('local_mock_result_refunded'),
              label: 'Simulasikan refund (REFUNDED)',
              icon: Icons.replay_outlined,
              onPressed: isLoading
                  ? null
                  : () => onLocalMockResult?.call('REFUNDED'),
            ),
          ],
          if (payment.canFallbackToCash && onCashFallback != null) ...[
            const SizedBox(height: AppSpacing.sm),
            AppSecondaryButton(
              key: const Key('backend_cash_fallback'),
              label: 'Pilih pembayaran Tunai',
              icon: Icons.payments_outlined,
              onPressed: isLoading ? null : onCashFallback,
            ),
          ],
          if (error != null && error!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            ErrorStateView(
              title: 'Status pembayaran belum diperbarui',
              message: error!,
              onRetry: onRefresh,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          AppTextButton(
            label: isLoading
                ? 'Memuat status...'
                : 'Perbarui status pembayaran',
            onPressed: isLoading ? null : onRefresh,
          ),
        ],
      ),
    );
  }

  Future<void> _copyPaymentUrl(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: payment.paymentUrl ?? ''));
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Tautan pembayaran disalin.')));
  }

  Future<void> _openPaymentUrl(BuildContext context) async {
    final rawUrl = payment.paymentUrl;
    final uri = rawUrl == null ? null : Uri.tryParse(rawUrl);
    if (uri == null || !['https', 'http'].contains(uri.scheme)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tautan pembayaran tidak valid.')),
      );
      return;
    }
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Halaman pembayaran tidak dapat dibuka. Salin tautan untuk melanjutkan.',
          ),
        ),
      );
    }
  }

  String _rupiah(int amount) {
    final digits = amount.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return 'Rp${amount < 0 ? '-' : ''}$buffer';
  }

  String _paymentMethodLabel(String? type) => switch (type?.toLowerCase()) {
    'qris' || 'other_qris' => 'QRIS',
    'gopay' => 'GoPay',
    'shopeepay' => 'ShopeePay',
    'ovo' => 'OVO',
    'dana' => 'DANA',
    _ => 'QRIS',
  };
}
