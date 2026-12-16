import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../payment/models/payment_models.dart';
import '../models/promo_models.dart';
import '../state/promo_scope.dart';

class PromoEntryCard extends StatefulWidget {
  const PromoEntryCard({
    super.key,
    required this.service,
    required this.subtotal,
    required this.onQuoteChanged,
  });

  final PaymentService service;
  final int subtotal;
  final ValueChanged<PromoQuote?> onQuoteChanged;

  @override
  State<PromoEntryCard> createState() => _PromoEntryCardState();
}

class _PromoEntryCardState extends State<PromoEntryCard> {
  final _code = TextEditingController();
  PromoQuote? _quote;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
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

  void _apply() {
    final promo = PromoScope.of(context);
    final quote = promo.quote(
      code: _code.text,
      service: widget.service,
      subtotal: widget.subtotal,
      at: DateTime.now(),
    );
    setState(() {
      _quote = quote;
      _error = quote == null ? promo.lastError : null;
    });
    widget.onQuoteChanged(quote);
  }

  void _remove() {
    setState(() {
      _quote = null;
      _error = null;
      _code.clear();
    });
    widget.onQuoteChanged(null);
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Kode promo demo', style: AppTypography.titleMd),
          const SizedBox(height: AppSpacing.xs),
          const Text('Aturan diskon pada katalog ini hanya ilustrasi lokal.'),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            key: const Key('promo_code_input'),
            label: 'Kode promo',
            controller: _code,
            hintText: 'Contoh: HEMAT10',
            prefixIcon: Icons.local_offer_outlined,
            onChanged: (_) {
              if (_quote != null) _remove();
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          if (_error != null)
            Text(
              _error!,
              key: const Key('promo_error'),
              style: AppTypography.bodySmall.copyWith(color: AppColors.error),
            ),
          if (_quote != null) ...[
            Text(
              '${_quote!.promo.code} (Demo): -${_rupiah(_quote!.discount)} · '
              'Total ${_rupiah(_quote!.total)}',
              key: const Key('promo_quote'),
              style: AppTypography.titleSm.copyWith(color: AppColors.success),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppSecondaryButton(
                key: const Key('promo_apply_button'),
                label: 'Terapkan Promo Demo',
                isFullWidth: false,
                onPressed: _quote == null ? _apply : null,
              ),
              if (_quote != null)
                AppTextButton(label: 'Hapus', onPressed: _remove),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'NEEDS CLARIFICATION: minimum, kuota, stacking, dan aturan '
            'redemption resmi belum ditetapkan.',
            style: AppTypography.bodySmall.copyWith(color: AppColors.warning),
          ),
        ],
      ),
    );
  }
}
