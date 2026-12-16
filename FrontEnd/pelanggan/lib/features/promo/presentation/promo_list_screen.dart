import 'package:flutter/material.dart';

import '../../../core/router/customer_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../common/flow_screen_shell.dart';
import '../../payment/models/payment_models.dart';
import '../state/promo_scope.dart';

class PromoListScreen extends StatefulWidget {
  const PromoListScreen({super.key});

  @override
  State<PromoListScreen> createState() => _PromoListScreenState();
}

class _PromoListScreenState extends State<PromoListScreen> {
  final _subtotalController = TextEditingController();
  PaymentService _service = PaymentService.ojek;
  String _code = '';
  String? _result;
  bool _valid = false;

  @override
  void dispose() {
    _subtotalController.dispose();
    super.dispose();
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

  void _validate() {
    final promo = PromoScope.of(context);
    final subtotal = int.tryParse(_subtotalController.text) ?? 0;
    final quote = promo.quote(
      code: _code,
      service: _service,
      subtotal: subtotal,
      at: DateTime.now(),
    );
    setState(() {
      _valid = quote != null;
      _result = quote == null
          ? promo.lastError
          : 'Simulasi: subtotal ${_rupiah(quote.subtotal)}, diskon '
                '${_rupiah(quote.discount)}, total ${_rupiah(quote.total)}.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final promos = PromoScope.of(context).promos;
    return FlowScreenShell(
      spec: CustomerRoutes.inventory[23],
      headline: 'Promo Demo',
      subtitle: 'Promo tersedia sebagai contoh lokal. Eligibility dan redemption resmi masih NEEDS CLARIFICATION.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final promo in promos) ...[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const StatusBadge(
                    label: 'PROMO DEMO',
                    icon: Icons.local_offer_outlined,
                    tone: StatusTone.info,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(promo.title, style: AppTypography.titleMd),
                  Text('Kode: ${promo.code}', style: AppTypography.headlineSm),
                  const SizedBox(height: AppSpacing.xs),
                  Text(promo.description),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Cakupan: ${promo.services.map((s) => s.label).join(', ')}',
                  ),
                  Text(
                    'Masa berlaku simulasi sampai ${promo.validUntil.toLocal().toString().split(' ').first}',
                  ),
                  Text(
                    'Diskon ilustrasi ${promo.discountPercent}%, maksimum ${promo.formattedMaximum}.',
                  ),
                  Text(
                    promo.minimumSubtotal == null
                        ? 'Minimum transaksi: belum ditetapkan.'
                        : 'Minimum transaksi demo: ${_rupiah(promo.minimumSubtotal!)}.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Periksa promo (Simulasi)', style: AppTypography.titleMd),
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<PaymentService>(
                  initialValue: _service,
                  decoration: const InputDecoration(labelText: 'Layanan'),
                  items: [
                    for (final service in PaymentService.values)
                      DropdownMenuItem(
                        value: service,
                        child: Text(service.label),
                      ),
                  ],
                  onChanged: (value) => setState(() {
                    _service = value ?? _service;
                    _result = null;
                  }),
                ),
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  label: 'Kode promo',
                  hintText: 'HEMAT10',
                  prefixIcon: Icons.confirmation_number_outlined,
                  onChanged: (value) => _code = value,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  label: 'Subtotal demo (angka)',
                  keyboardType: TextInputType.number,
                  controller: _subtotalController,
                  prefixIcon: Icons.payments_outlined,
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton(
                  key: const Key('promo_validate_button'),
                  onPressed: _validate,
                  child: const Text('Validasi & Hitung Demo'),
                ),
                if (_result != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    _result!,
                    key: const Key('promo_validation_result'),
                    style: AppTypography.bodyMd.copyWith(
                      color: _valid ? AppColors.success : AppColors.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const FlowNoticeCard(
            icon: Icons.info_outline,
            title: 'Kalkulasi contoh',
            message: 'Persentase, batas, dan masa berlaku ditetapkan hanya untuk demonstrasi aplikasi, bukan aturan promo bisnis. Minimum transaksi tidak ditentukan. Promo Kirim tidak dapat dihitung sampai tarif Kirim ditetapkan.',
            tone: StatusTone.warning,
          ),
        ],
      ),
    );
  }
}
