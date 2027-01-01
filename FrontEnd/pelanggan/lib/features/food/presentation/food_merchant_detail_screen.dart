import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/customer_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_states.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../common/flow_screen_shell.dart';
import '../models/food_models.dart';
import '../state/food_scope.dart';
import 'food_widgets.dart';

/// Screen 18: Pelanggan Makanan Menu & Keranjang (CUS-18).
class FoodMerchantDetailScreen extends StatefulWidget {
  const FoodMerchantDetailScreen({super.key, required this.merchantId});

  final String merchantId;

  @override
  @override
  State<FoodMerchantDetailScreen> createState() =>
      _FoodMerchantDetailScreenState();
}

class _FoodMerchantDetailScreenState extends State<FoodMerchantDetailScreen> {
  bool _requestedMenu = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requestedMenu) return;
    _requestedMenu = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) FoodScope.of(context).loadMenu(widget.merchantId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final food = FoodScope.of(context);
    final merchant = food.findMerchant(widget.merchantId);
    final isBackend = food.isBackendCatalog;

    if (merchant == null) {
      return FlowScreenShell(
        spec: CustomerRoutes.inventory[17],
        headline: 'Menu & Keranjang',
        child: EmptyStateView(
          title: 'Merchant tidak ditemukan',
          description:
              'ID merchant ini tidak ada di katalog demo lokal. Kembali ke '
              'daftar merchant untuk memilih merchant lain.',
          icon: Icons.storefront_outlined,
          actionLabel: 'Daftar Merchant',
          onAction: () => context.go(CustomerRoutes.foodMerchants),
        ),
      );
    }

    final menu = food.menuFor(merchant.id);
    final cart = food.cart;
    final cartBelongsToMerchant =
        cart.isEmpty || cart.merchantId == merchant.id;
    final canCheckout = !cart.isEmpty && cartBelongsToMerchant;

    return FlowScreenShell(
      spec: CustomerRoutes.inventory[17],
      headline: 'Menu & Keranjang',
      subtitle: isBackend
          ? 'Menu dan harga diambil dari katalog merchant aktif.'
          : 'Pilih menu demo dan atur jumlah. Data hanya simulasi.',
      bottomBar: AppPrimaryButton(
        key: const Key('food_cart_checkout'),
        label: isBackend
            ? 'Lanjut ke Konfirmasi'
            : canCheckout
            ? 'Lanjut ke Konfirmasi · ${formatDemoRupiah(cart.subtotal)}'
            : 'Lanjut ke Konfirmasi',
        icon: Icons.arrow_forward,
        onPressed: canCheckout
            ? () => context.push(CustomerRoutes.foodCheckout)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: AppColors.accentTint,
                    borderRadius: BorderRadius.all(
                      Radius.circular(AppRadius.md),
                    ),
                  ),
                  child: Icon(
                    merchant.icon,
                    color: AppColors.accentOnTint,
                    size: 24,
                  ),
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
                          Text(merchant.name, style: AppTypography.titleMd),
                          StatusBadge(
                            label: isBackend
                                ? 'MERCHANT AKTIF'
                                : 'MERCHANT DEMO',
                            icon: isBackend
                                ? Icons.storefront_outlined
                                : Icons.science_outlined,
                            tone: isBackend
                                ? StatusTone.success
                                : StatusTone.info,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        merchant.category,
                        style: AppTypography.labelMd.copyWith(
                          color: AppColors.accent,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        merchant.description,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.charcoalMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (!cartBelongsToMerchant) ...[
            FlowNoticeCard(
              icon: Icons.warning_amber_outlined,
              title: 'Keranjang berisi merchant lain',
              message:
                  'Keranjang demo hanya boleh berisi item dari satu merchant. '
                  'Kosongkan keranjang untuk mulai memesan dari '
                  '${merchant.name}.',
              tone: StatusTone.warning,
            ),
            const SizedBox(height: AppSpacing.md),
            AppSecondaryButton(
              label: 'Kosongkan Keranjang',
              onPressed: food.clearCart,
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          Text(
            isBackend ? 'Menu tersedia' : 'Menu demo',
            style: AppTypography.headlineSm,
          ),
          const SizedBox(height: AppSpacing.sm),
          if (food.isMenuLoading(merchant.id))
            const LoadingStateView(message: 'Memuat menu merchant...')
          else if (food.menuError(merchant.id) != null)
            ErrorStateView(
              title: 'Menu tidak dapat dimuat',
              message: food.menuError(merchant.id)!,
            )
          else if (menu.isEmpty)
            EmptyStateView(
              title: isBackend
                  ? 'Menu belum tersedia'
                  : 'Menu demo belum tersedia',
              description: isBackend
                  ? 'Merchant belum memasang menu aktif dengan harga.'
                  : 'Merchant demo ini belum memiliki menu lokal.',
              icon: Icons.menu_book_outlined,
            )
          else
            for (final item in menu) ...[
              MenuItemRow(
                key: Key('food_menu_${item.id}'),
                item: item,
                quantity: cart.quantityFor(item.id),
                onAdd: () => food.addToCart(item),
                onIncrement: () => food.increment(item.id),
                onDecrement: () => food.decrement(item.id),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          const SizedBox(height: AppSpacing.md),
          CartSummaryCard(
            cart: cart,
            merchantName: cartBelongsToMerchant
                ? merchant.name
                : food.findMerchant(cart.merchantId ?? '')?.name ??
                      'Merchant demo lain',
            onIncrement: food.increment,
            onDecrement: food.decrement,
            onRemove: food.removeItem,
            onClear: food.clearCart,
          ),
          if (food.actionError != null) ...[
            const SizedBox(height: AppSpacing.md),
            ErrorStateView(
              title: isBackend
                  ? 'Keranjang tidak dapat diperbarui'
                  : 'Keranjang demo',
              message: food.actionError!,
              onRetry: food.clearActionError,
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          FlowNoticeCard(
            icon: Icons.info_outline,
            title: isBackend ? 'Pemesanan Makanan' : 'Katalog Makanan',
            message: isBackend
                ? 'Harga menu dan ongkir dihitung server. Pesanan dikirim ke sistem.'
                : 'Keranjang dan subtotal hanya tersimpan di memori aplikasi.',
          ),
        ],
      ),
    );
  }
}
