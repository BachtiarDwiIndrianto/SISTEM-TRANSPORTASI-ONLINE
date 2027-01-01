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
import '../../payment/presentation/payment_method_selector.dart';
import '../../promo/models/promo_models.dart';
import '../../promo/presentation/promo_entry_card.dart';
import '../models/food_models.dart';
import '../state/food_controller.dart';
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
  final TextEditingController _promoCodeController = TextEditingController();
  bool _initialized = false;
  bool _submitted = false;
  bool _promoBusy = false;
  String? _promoMessage;
  bool _promoApplied = false;
  PromoQuote? _promoQuote;
  String _selectedPaymentMethod = 'QRIS';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final food = FoodScope.of(context);
    _addressController.text = food.checkoutDraft.address;
    _noteController.text = food.checkoutDraft.note;
    _promoCodeController.text = food.checkoutPromoCode ?? '';
  }

  @override
  void dispose() {
    _addressController.dispose();
    _noteController.dispose();
    _promoCodeController.dispose();
    super.dispose();
  }

  String? get _addressError {
    final value = _addressController.text;
    if (value.trim().isEmpty && !_submitted) return null;
    return FoodValidation.address(value);
  }

  bool get _canSubmit =>
      FoodValidation.address(_addressController.text) == null;

  bool get _canSubmitBackend {
    final food = FoodScope.of(context);
    return food.backendQuote != null &&
        !food.isQuoting &&
        !food.isSubmitting &&
        _canSubmit;
  }

  int? _quoteAmount(String key) {
    final value = FoodScope.of(context).backendQuote?[key];
    return value is num ? value.round() : int.tryParse(value?.toString() ?? '');
  }

  int? get _promoDiscountAmount {
    final promo = FoodScope.of(context).backendQuote?['promo'];
    if (promo is Map && promo['discountAmount'] is num) {
      return (promo['discountAmount'] as num).round();
    }
    return _quoteAmount('promoDiscount');
  }

  Future<void> _applyBackendPromo(FoodController food) async {
    setState(() {
      _promoBusy = true;
      _promoMessage = null;
    });
    if (food.checkoutPromoCode != null) await food.removeCheckoutPromo();
    final applied = await food.applyCheckoutPromo(_promoCodeController.text);
    if (!mounted) return;
    setState(() {
      _promoBusy = false;
      _promoApplied = applied;
      _promoMessage = applied
          ? 'Promo diterapkan pada estimasi server.'
          : food.quoteError ?? 'Promo belum dapat diterapkan.';
    });
  }

  Future<void> _removeBackendPromo(FoodController food) async {
    setState(() {
      _promoBusy = true;
      _promoMessage = null;
    });
    await food.removeCheckoutPromo();
    if (!mounted) return;
    _promoCodeController.clear();
    setState(() {
      _promoBusy = false;
      _promoApplied = false;
      _promoMessage = 'Promo dihapus dari estimasi.';
    });
  }

  Future<void> _submit() async {
    setState(() => _submitted = true);
    final food = FoodScope.of(context);
    if (!_canSubmit || food.isSubmitting) return;
    if (food.isBackendCatalog && !_canSubmitBackend) return;

    final order = await food.createOrder(
      discount: _promoQuote?.discount ?? 0,
      promoCode: _promoQuote?.promo.code,
      paymentMethod: _selectedPaymentMethod,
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
          title: FoodScope.of(context).isBackendCatalog
              ? 'Keranjang kosong'
              : 'Keranjang demo kosong',
          description: FoodScope.of(context).isBackendCatalog
              ? 'Pilih menu merchant terlebih dahulu sebelum membuka konfirmasi pesanan.'
              : 'Tambahkan menu demo dari merchant terlebih dahulu sebelum membuka konfirmasi pesanan.',
          icon: Icons.shopping_cart_outlined,
          actionLabel: 'Daftar Merchant',
          onAction: () => context.go(CustomerRoutes.foodMerchants),
        ),
      );
    }

    final merchant = food.findMerchant(cart.merchantId ?? '');
    final merchantName = merchant?.name ?? 'Merchant';
    final isBackend = food.isBackendCatalog;
    final promoDiscount = _promoDiscountAmount;

    return FlowScreenShell(
      spec: CustomerRoutes.inventory[18],
      headline: 'Konfirmasi Pesanan',
      subtitle: isBackend
          ? 'Periksa menu dan alamat tersimpan, lalu hitung ongkir sebelum checkout.'
          : 'Periksa item, alamat penerima, dan subtotal demo. Pesanan dibuat lokal setelah konfirmasi.',
      bottomBar: isBackend
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppSecondaryButton(
                  key: const Key('food_quote_button'),
                  label: food.isQuoting
                      ? 'Menghitung ongkir...'
                      : food.backendQuote == null
                      ? 'Hitung ongkir'
                      : 'Hitung ulang ongkir',
                  icon: Icons.calculate_outlined,
                  onPressed: food.isQuoting ? null : food.loadCheckoutEstimate,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppPrimaryButton(
                  key: const Key('food_checkout_submit'),
                  label: 'Buat Pesanan',
                  icon: Icons.payments_outlined,
                  isLoading: food.isSubmitting,
                  onPressed: _canSubmitBackend ? _submit : null,
                ),
              ],
            )
          : AppPrimaryButton(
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
              food.setCheckoutAddress(
                address.address,
                latitude: address.latitude,
                longitude: address.longitude,
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            key: const Key('food_note_input'),
            label: isBackend
                ? 'Catatan pesanan (opsional)'
                : 'Catatan pesanan (opsional, demo)',
            controller: _noteController,
            hintText: 'Contoh: tanpa sambal',
            prefixIcon: Icons.edit_note_outlined,
            onChanged: food.setCheckoutNote,
          ),
          const SizedBox(height: AppSpacing.lg),
          if (isBackend) ...[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Kode Promo', style: AppTypography.titleSm),
                  const SizedBox(height: AppSpacing.xs),
                  const Text(
                    'Server memeriksa masa berlaku, layanan, minimum, dan kuota Promo.',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppTextField(
                    key: const Key('backend_promo_code_input'),
                    label: 'Kode promo',
                    controller: _promoCodeController,
                    hintText: 'Masukkan kode yang aktif',
                    prefixIcon: Icons.local_offer_outlined,
                    onChanged: (_) {
                      if (_promoApplied) setState(() => _promoApplied = false);
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      AppSecondaryButton(
                        key: const Key('backend_promo_apply_button'),
                        label: _promoBusy ? 'Memeriksa…' : 'Terapkan Promo',
                        onPressed:
                            _promoBusy ||
                                food.isQuoting ||
                                _promoCodeController.text.trim().isEmpty ||
                                food.backendQuote == null
                            ? null
                            : () => _applyBackendPromo(food),
                      ),
                      if (food.checkoutPromoCode != null)
                        TextButton(
                          key: const Key('backend_promo_remove_button'),
                          onPressed: _promoBusy
                              ? null
                              : () => _removeBackendPromo(food),
                          child: const Text('Hapus Promo'),
                        ),
                    ],
                  ),
                  if (_promoMessage != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      _promoMessage!,
                      key: const Key('backend_promo_result'),
                      style: AppTypography.bodySmall.copyWith(
                        color: _promoApplied
                            ? AppColors.success
                            : AppColors.warning,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (!isBackend) ...[
            PromoEntryCard(
              service: PaymentService.food,
              subtotal: cart.subtotal,
              onQuoteChanged: (quote) => setState(() => _promoQuote = quote),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isBackend ? 'Rincian tagihan' : 'Ringkasan harga demo',
                  style: AppTypography.titleMd,
                ),
                const SizedBox(height: AppSpacing.md),
                if (!isBackend) ...[
                  FlowValueRow(
                    label: 'Subtotal item',
                    value: formatDemoRupiah(cart.subtotal),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                if (isBackend) ...[
                  FlowValueRow(
                    label: 'Subtotal menu (server)',
                    value: formatDemoRupiah(
                      _quoteAmount('subtotal') ?? cart.subtotal,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  FlowValueRow(
                    label: 'Ongkos kirim',
                    value: _quoteAmount('deliveryFee') == null
                        ? 'Belum dihitung'
                        : formatDemoRupiah(_quoteAmount('deliveryFee')!),
                  ),
                  if (promoDiscount != null && promoDiscount > 0) ...[
                    const SizedBox(height: AppSpacing.sm),
                    FlowValueRow(
                      label:
                          'Promo ${food.backendQuote?['promo'] is Map ? (food.backendQuote!['promo'] as Map)['code'] : ''}',
                      value: '-${formatDemoRupiah(promoDiscount)}',
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  const Divider(height: 1, color: AppColors.warmBorder),
                  const SizedBox(height: AppSpacing.sm),
                  FlowValueRow(
                    label: 'Total',
                    value: _quoteAmount('total') == null
                        ? 'Belum dapat dihitung'
                        : formatDemoRupiah(_quoteAmount('total')!),
                    emphasize: true,
                  ),
                ] else ...[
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
                    value: formatDemoRupiah(
                      _promoQuote?.total ?? cart.subtotal,
                    ),
                    emphasize: true,
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                Text(
                  isBackend
                      ? 'Subtotal berasal dari menu aktif di server. Ongkir dihitung dari jarak rute saat tombol Hitung ongkir ditekan.'
                      : 'Total demo hanya menjumlahkan item. Ongkos kirim, biaya layanan, Promo, dan pembulatan belum ditetapkan.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.warning,
                  ),
                ),
              ],
            ),
          ),
          if (isBackend && food.quoteError != null) ...[
            const SizedBox(height: AppSpacing.md),
            ErrorStateView(
              title: 'Ongkir belum tersedia',
              message: food.quoteError!,
              onRetry: food.loadCheckoutEstimate,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pembayaran', style: AppTypography.titleMd),
                const SizedBox(height: AppSpacing.xs),
                if (isBackend) ...[
                  Text(
                    'Tagihan dibuat setelah layanan selesai. QRIS, E-Wallet '
                    'simulasi, dan Tunai tersedia untuk pesanan ini.',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.charcoalMuted,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  PaymentMethodSelector(
                    keyPrefix: 'food_payment',
                    enabled: !food.isSubmitting,
                    value: _selectedPaymentMethod,
                    onChanged: (value) =>
                        setState(() => _selectedPaymentMethod = value),
                  ),
                ] else ...[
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
              ],
            ),
          ),
          if (food.actionError != null) ...[
            const SizedBox(height: AppSpacing.md),
            ErrorStateView(
              title: isBackend ? 'Checkout gagal' : 'Pesanan demo belum dibuat',
              message: food.actionError!,
              onRetry: food.clearActionError,
            ),
          ],
          if (!isBackend) ...[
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
        ],
      ),
    );
  }
}
