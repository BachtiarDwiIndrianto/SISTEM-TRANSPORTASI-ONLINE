import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/customer_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_states.dart';
import '../../common/flow_screen_shell.dart';
import '../state/food_scope.dart';
import 'food_widgets.dart';

/// Screen 17: Pelanggan Makanan Daftar Merchant (CUS-17).
class FoodMerchantsScreen extends StatefulWidget {
  const FoodMerchantsScreen({super.key});

  @override
  State<FoodMerchantsScreen> createState() => _FoodMerchantsScreenState();
}

class _FoodMerchantsScreenState extends State<FoodMerchantsScreen> {
  bool _requestedInitialLoad = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requestedInitialLoad) return;
    _requestedInitialLoad = true;
    final food = FoodScope.of(context);
    if (!food.hasLoaded && !food.isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        food.loadMerchants();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final food = FoodScope.of(context);
    final visible = food.filteredMerchants;
    final isBackend = food.isBackendCatalog;

    return FlowScreenShell(
      spec: CustomerRoutes.inventory[16],
      headline: 'Makanan',
      subtitle: isBackend ? 'Merchant dan menu aktif dari katalog backend.' : 'Katalog merchant demo dengan data lokal. Tidak ada transaksi nyata.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            key: const Key('food_search_input'),
            label: 'Pencarian merchant',
            hintText: 'Nama, kategori, atau deskripsi',
            prefixIcon: Icons.search,
            onChanged: food.setSearchQuery,
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppChip(
                label: 'Semua',
                selected: food.selectedCategory == null,
                onTap: () => food.setCategory(null),
              ),
              for (final category in food.categories)
                AppChip(
                  label: category,
                  selected: food.selectedCategory == category,
                  onTap: () => food.setCategory(category),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          if (food.isLoading)
            LoadingStateView(
              message: isBackend
                  ? 'Memuat merchant...'
                  : 'Memuat merchant demo...',
            )
          else if (food.loadError != null)
            ErrorStateView(
              title: 'Gagal memuat merchant',
              message: food.loadError!,
              onRetry: () => food.loadMerchants(),
            )
          else if (visible.isEmpty)
            EmptyStateView(
              title: food.merchants.isEmpty
                  ? (isBackend
                        ? 'Belum ada merchant aktif'
                        : 'Merchant demo belum tersedia')
                  : 'Tidak ada merchant yang cocok',
              description: food.merchants.isEmpty
                  ? (isBackend
                        ? 'Admin perlu mengaktifkan merchant dan menu berharga di portal.'
                        : 'Katalog lokal belum dimuat. Muat ulang data demo untuk mencoba alur Makanan.')
                  : 'Ubah kata kunci atau filter kategori untuk melihat '
                        'merchant demo lainnya.',
              icon: Icons.storefront_outlined,
              actionLabel: food.merchants.isEmpty
                  ? 'Muat Ulang'
                  : 'Hapus Filter',
              onAction: food.merchants.isEmpty
                  ? () => food.loadMerchants()
                  : () {
                      food.setSearchQuery('');
                      food.setCategory(null);
                    },
            )
          else ...[
            Text(
              '${isBackend ? 'Merchant aktif' : 'Merchant demo'} (${visible.length})',
              style: AppTypography.headlineSm,
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final merchant in visible) ...[
              MerchantTile(
                key: Key('food_merchant_${merchant.id}'),
                merchant: merchant,
                onTap: () => context.push('/food/merchants/${merchant.id}'),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
          const SizedBox(height: AppSpacing.lg),
          FlowNoticeCard(
            icon: Icons.info_outline,
            title: isBackend ? 'Pemesanan Makanan' : 'Katalog Makanan',
            message: isBackend
                ? 'Nama merchant dan harga menu berasal dari katalog. Checkout menghitung ongkir dan menyimpan pesanan.'
                : 'Nama merchant, menu, dan harga adalah data simulasi. Tidak ada transaksi nyata.',
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppTextButton(
                label: isBackend
                    ? 'Muat ulang katalog'
                    : 'Muat ulang data demo',
                onPressed: () => food.loadMerchants(),
              ),
              if (!isBackend)
                AppTextButton(
                  label: 'Simulasi error',
                  onPressed: () => food.loadMerchants(simulateError: true),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
