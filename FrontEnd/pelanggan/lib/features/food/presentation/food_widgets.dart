import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../models/food_models.dart';

class MerchantTile extends StatelessWidget {
  const MerchantTile({super.key, required this.merchant, required this.onTap});

  final FoodMerchant merchant;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: AppColors.accentTint,
              borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
            ),
            child: Icon(merchant.icon, color: AppColors.accentOnTint, size: 24),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(merchant.name, style: AppTypography.titleMd),
                const SizedBox(height: 2),
                Text(
                  '${merchant.category} · ${merchant.isFromBackend ? 'Katalog aktif' : 'Katalog demo'}',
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
          const SizedBox(width: AppSpacing.sm),
          const Icon(Icons.chevron_right, color: AppColors.charcoalMuted),
        ],
      ),
    );
  }
}

class MenuItemRow extends StatelessWidget {
  const MenuItemRow({
    super.key,
    required this.item,
    required this.quantity,
    required this.onAdd,
    required this.onIncrement,
    required this.onDecrement,
  });

  final FoodMenuItem item;
  final int quantity;
  final VoidCallback onAdd;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.warmWell,
                  borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
                ),
                child: Icon(item.icon, color: AppColors.navyPrimary, size: 22),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name, style: AppTypography.titleSm),
                    const SizedBox(height: 2),
                    Text(
                      item.description,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.charcoalMuted,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${item.formattedPrice}${item.isFromBackend ? '' : ' (demo)'}',
                      style: AppTypography.titleSm.copyWith(
                        color: AppColors.navyPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: Alignment.centerRight,
            child: quantity == 0
                ? AppSecondaryButton(
                    key: Key('food_add_${item.id}'),
                    label: 'Tambah',
                    icon: Icons.add,
                    isFullWidth: false,
                    height: 44,
                    onPressed: onAdd,
                  )
                : QuantityControl(
                    itemId: item.id,
                    quantity: quantity,
                    onIncrement: onIncrement,
                    onDecrement: onDecrement,
                  ),
          ),
        ],
      ),
    );
  }
}

class QuantityControl extends StatelessWidget {
  const QuantityControl({
    super.key,
    required this.itemId,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
  });

  final String itemId;
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.warmSurface,
        borderRadius: AppRadius.pillBorder,
        border: Border.all(color: AppColors.warmBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            key: Key('food_dec_$itemId'),
            tooltip: 'Kurangi jumlah',
            onPressed: onDecrement,
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            icon: const Icon(Icons.remove, size: 18),
            color: AppColors.navyPrimary,
          ),
          SizedBox(
            width: 28,
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: AppTypography.monoTabular.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            key: Key('food_inc_$itemId'),
            tooltip: 'Tambah jumlah',
            onPressed: quantity >= 99 ? null : onIncrement,
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            icon: const Icon(Icons.add, size: 18),
            color: AppColors.navyPrimary,
          ),
        ],
      ),
    );
  }
}

class CartSummaryCard extends StatelessWidget {
  const CartSummaryCard({
    super.key,
    required this.cart,
    required this.merchantName,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
    required this.onClear,
  });

  final FoodCart cart;
  final String merchantName;
  final ValueChanged<String> onIncrement;
  final ValueChanged<String> onDecrement;
  final ValueChanged<String> onRemove;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    if (cart.isEmpty) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.shopping_cart_outlined,
              color: AppColors.charcoalMuted,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text('Keranjang demo kosong', style: AppTypography.titleMd),
            const SizedBox(height: 2),
            Text(
              'Tambahkan menu demo untuk melihat subtotal dan melanjutkan '
              'konfirmasi.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.charcoalMuted,
              ),
            ),
          ],
        ),
      );
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Keranjang Demo', style: AppTypography.titleMd),
              const StatusBadge(
                label: '1 merchant',
                icon: Icons.storefront_outlined,
                tone: StatusTone.info,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            merchantName,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.charcoalMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          for (final line in cart.items) ...[
            _CartLine(
              line: line,
              onIncrement: () => onIncrement(line.item.id),
              onDecrement: () => onDecrement(line.item.id),
              onRemove: () => onRemove(line.item.id),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          const Divider(height: 1, color: AppColors.warmBorder),
          const SizedBox(height: AppSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Text('Subtotal demo', style: AppTypography.titleSm),
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                formatDemoRupiah(cart.subtotal),
                style: AppTypography.titleMd.copyWith(
                  color: AppColors.navyPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: AppTextButton(
              label: 'Kosongkan keranjang',
              onPressed: onClear,
            ),
          ),
        ],
      ),
    );
  }
}

class _CartLine extends StatelessWidget {
  const _CartLine({
    required this.line,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  final FoodCartItem line;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(line.item.name, style: AppTypography.titleSm)),
            const SizedBox(width: AppSpacing.sm),
            Text(
              formatDemoRupiah(line.lineTotal),
              style: AppTypography.titleSm.copyWith(
                color: AppColors.navyPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          '${line.item.formattedPrice}${line.item.isFromBackend ? '' : ' (demo)'} / item',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.charcoalMuted,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            QuantityControl(
              itemId: line.item.id,
              quantity: line.quantity,
              onIncrement: onIncrement,
              onDecrement: onDecrement,
            ),
            AppTextButton(
              key: Key('food_remove_${line.item.id}'),
              label: 'Hapus',
              onPressed: onRemove,
            ),
          ],
        ),
      ],
    );
  }
}

class FoodOrderTimeline extends StatelessWidget {
  const FoodOrderTimeline({super.key, required this.status});

  final FoodOrderStatus status;

  static const _steps = [
    'Diterima (Demo)',
    'Disiapkan (Demo)',
    'Menuju alamat (Demo)',
    'Selesai (Demo)',
  ];

  @override
  Widget build(BuildContext context) {
    final current = status.index;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Progres Pesanan', style: AppTypography.titleMd),
              StatusBadge(
                label: status.label,
                icon: Icons.timeline,
                tone: status.isTerminal ? StatusTone.success : StatusTone.info,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < _steps.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i == _steps.length - 1 ? 0 : AppSpacing.sm,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i < current
                          ? AppColors.success
                          : i == current
                          ? AppColors.navyPrimary
                          : AppColors.warmWell,
                      shape: BoxShape.circle,
                    ),
                    child: i < current
                        ? const Icon(
                            Icons.check,
                            size: 13,
                            color: AppColors.onPrimary,
                          )
                        : Text(
                            '${i + 1}',
                            style: AppTypography.labelMd.copyWith(
                              color: i == current
                                  ? AppColors.onPrimary
                                  : AppColors.charcoalMuted,
                              fontSize: 11,
                            ),
                          ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Text(
                        _steps[i],
                        style: AppTypography.bodySmall.copyWith(
                          color: i <= current
                              ? AppColors.charcoal
                              : AppColors.charcoalMuted,
                          fontWeight: i == current
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Status merchant dan waktu nyata masih NEEDS CLARIFICATION '
            '(CR001-TBD-10/11). Urutan ini hanya simulasi lokal.',
            style: AppTypography.bodySmall.copyWith(color: AppColors.warning),
          ),
        ],
      ),
    );
  }
}

class FoodOrderReference extends StatelessWidget {
  const FoodOrderReference({super.key, required this.order});

  final FoodOrder order;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: [
        const StatusBadge(
          label: 'Makanan',
          icon: Icons.restaurant_outlined,
          tone: StatusTone.info,
        ),
        StatusBadge(
          label: 'ID ${order.id}',
          icon: Icons.tag,
          tone: StatusTone.neutral,
        ),
      ],
    );
  }
}
