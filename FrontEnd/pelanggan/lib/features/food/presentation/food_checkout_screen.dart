import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/customer_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../core/widgets/app_states.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../common/flow_screen_shell.dart';
import '../../common/saved_address_picker.dart';
import '../../payment/models/payment_models.dart';
import '../../promo/models/promo_models.dart';
import '../../promo/presentation/promo_entry_card.dart';
import '../models/food_models.dart';
import '../state/food_scope.dart';

/// Screen 19: Pelanggan Makanan Konfirmasi (CUS-19).
class FoodCheckoutScreen extends StatefulWidget {
  const FoodCheckoutScreen({super.key});

  @override
  State<FoodCheckoutScreen> createState() => _FoodCheckoutScreenState();
}

class _FoodCheckoutScreenState extends State<FoodCheckoutScreen> {
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  bool _initialized = false;
  bool _submitted = false;
  PromoQuote? _promoQuote;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final food = FoodScope.of(context);
    _addressController.text = food.checkoutDraft.address;
    _noteController.text = food.checkoutDraft.note;
  }

  @override
  void dispose() {
    _addressController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String? get _addressError {
    final value = _addressController.text;
    if (value.trim().isEmpty && !_submitted) return null;
    return FoodValidation.address(value);
  }

  bool get _canSubmit =>
      FoodValidation.address(_addressController.text) == null;

  Future<void> _submit() async {
    setState(() => _submitted = true);
    final food = FoodScope.of(context);
    if (!_canSubmit || food.isSubmitting) return;

    final order = await food.createOrder(
      discount: _promoQuote?.discount ?? 0,
      promoCode: _promoQuote?.promo.code,
    );
    if (!mounted || order == null) return;
    context.push('/food/orders/${order.id}');
  }

  @override
  Widget build(BuildContext context) {
    final food = FoodScope.of(context);
    final cart = food.cart;

    if (cart.isEmpty) {
      return FlowScreenShell(
        spec: CustomerRoutes.inventory[18],
        headline: 'Konfirmasi Pesanan',
        child: EmptyStateView(
          title: 'Keranjang demo kosong',
          description:
              'Tambahkan menu demo dari merchant terlebih dahulu sebelum '
              'membuka konfirmasi pesanan.',
          icon: Icons.shopping_cart_outlined,
          actionLabel: 'Daftar Merchant',
          onAction: () => context.go(CustomerRoutes.foodMerchants),
        ),
      );
    }

    final merchant = food.findMerchant(cart.merchantId ?? '');
    final merchantName = merchant?.name ?? 'Merchant demo';

    return FlowScreenShell(
      spec: CustomerRoutes.inventory[18],
      headline: 'Konfirmasi Pesanan',
      subtitle:
          'Periksa item, alamat penerima, dan subtotal demo. Pesanan dibuat '
          'secara lokal setelah aksi konfirmasi eksplisit.',
      bottomBar: AppPrimaryButton(
        key: const Key('food_checkout_submit'),
        label:
            'Buat Pesanan (Demo) · ${formatDemoRupiah(_promoQuote?.total ?? cart.subtotal)}',
        icon: Icons.check_circle_outline,
        isLoading: food.isSubmitting,
        onPressed: food.isSubmitting ? null : _submit,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Merchant demo', style: AppTypography.titleSm),
                const SizedBox(height: 2),
                Text(merchantName, style: AppTypography.titleMd),
                const SizedBox(height: AppSpacing.sm),
                for (final line in cart.items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: FlowValueRow(
                      label: '${line.quantity}x ${line.item.name}',
                      value: formatDemoRupiah(line.lineTotal),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            key: const Key('food_address_input'),
            label: 'Alamat penerima',
            controller: _addressController,
            hintText: 'Alamat pengantaran demo',
            prefixIcon: Icons.place_outlined,
            errorText: _addressError,
            onChanged: (value) {
              setState(() {});
              food.setCheckoutAddress(value);
            },
          ),
          SavedAddressPicker(
            controlKey: const Key('food_saved_address_picker'),
            buttonLabel: 'Pilih alamat pengantaran tersimpan',
            onSelected: (address) {
              setState(() => _addressController.text = address.address);
              food.setCheckoutAddress(address.address);
            },
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            key: const Key('food_note_input'),
            label: 'Catatan pesanan (opsional, demo)',
            controller: _noteController,
            hintText: 'Contoh: tanpa sambal',
            prefixIcon: Icons.edit_note_outlined,
            onChanged: food.setCheckoutNote,
          ),
          const SizedBox(height: AppSpacing.lg),
          PromoEntryCard(
            service: PaymentService.food,
            subtotal: cart.subtotal,
            onQuoteChanged: (quote) => setState(() => _promoQuote = quote),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ringkasan harga demo', style: AppTypography.titleMd),
                const SizedBox(height: AppSpacing.md),
                FlowValueRow(
                  label: 'Subtotal item',
                  value: formatDemoRupiah(cart.subtotal),
                ),
                const SizedBox(height: AppSpacing.sm),
                const FlowValueRow(
                  label: 'Ongkos kirim & biaya layanan',
                  value: 'Belum ditetapkan',
                ),
                const SizedBox(height: AppSpacing.sm),
                const Divider(height: 1, color: AppColors.warmBorder),
                const SizedBox(height: AppSpacing.sm),
                FlowValueRow(
                  label: 'Diskon promo demo',
                  value: '-${formatDemoRupiah(_promoQuote?.discount ?? 0)}',
                ),
                const SizedBox(height: AppSpacing.sm),
                FlowValueRow(
                  label: 'Total demo',
                  value: formatDemoRupiah(_promoQuote?.total ?? cart.subtotal),
                  emphasize: true,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Total demo hanya menjumlahkan item. Ongkos kirim, biaya '
                  'layanan, Promo, dan pembulatan masih NEEDS CLARIFICATION '
                  '(CR001-TBD-02).',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.warning,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pembayaran', style: AppTypography.titleMd),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Metode pembayaran Makanan belum ditetapkan '
                  '(NEEDS CLARIFICATION CR001-TBD-08). Demo ini tidak '
                  'memproses atau melunasi pembayaran.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.charcoalMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                const StatusBadge(
                  label: 'Belum dibayar',
                  icon: Icons.schedule,
                  tone: StatusTone.warning,
                ),
              ],
            ),
          ),
          if (food.actionError != null) ...[
            const SizedBox(height: AppSpacing.md),
            ErrorStateView(
              title: 'Pesanan demo belum dibuat',
              message: food.actionError!,
              onRetry: food.clearActionError,
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          const FlowNoticeCard(
            icon: Icons.science_outlined,
            title: 'Pesanan demo lokal',
            message:
                'Pesanan hanya tersimpan di memori aplikasi. Tidak ada '
                'merchant, Driver, dapur, atau pembayaran nyata yang '
                'dihubungi.',
          ),
        ],
      ),
    );
  }
}
