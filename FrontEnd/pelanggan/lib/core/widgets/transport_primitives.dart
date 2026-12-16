import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_surfaces.dart';

class ServiceCard extends StatelessWidget {
  const ServiceCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isAvailable,
    required this.onTap,
    this.gateLabel,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool isAvailable;
  final String? gateLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      backgroundColor: isAvailable ? AppColors.warmSurface : AppColors.warmWell,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Wrap keeps badge and icon on one row when they fit and moves the
          // badge to its own line on narrow grid cards instead of overflowing.
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isAvailable
                      ? AppColors.navySoft
                      : AppColors.warmSurface,
                  borderRadius: const BorderRadius.all(
                    Radius.circular(AppRadius.md),
                  ),
                ),
                child: Icon(
                  icon,
                  color: isAvailable
                      ? AppColors.navyPrimary
                      : AppColors.charcoalMuted,
                  size: 22,
                ),
              ),
              StatusBadge(
                label: isAvailable ? 'MVP' : (gateLabel ?? 'Gated'),
                icon: isAvailable
                    ? Icons.check_circle_outline
                    : Icons.lock_outline,
                tone: isAvailable ? StatusTone.success : StatusTone.warning,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(title, style: AppTypography.titleLg),
          const SizedBox(height: AppSpacing.xs),
          Text(subtitle, style: AppTypography.bodySmall),
        ],
      ),
    );
  }
}

class AppMapStubView extends StatelessWidget {
  const AppMapStubView({super.key, this.height = 180});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      // A minimum height keeps the stub map footprint consistent while the
      // explanatory copy grows on narrow screens instead of overflowing.
      constraints: BoxConstraints(minHeight: height),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.warmWell,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.warmBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const StatusBadge(
            label: 'STUB PETA - BELUM AKTIF (TD-07)',
            icon: Icons.map_outlined,
            tone: StatusTone.warning,
          ),
          Text(
            'Tampilan peta interaktif dan kalkulasi rute menunggu integrasi adapter peta TD-07 pada Tahap 1A.',
            style: AppTypography.bodySmall.copyWith(color: AppColors.charcoal),
          ),
          Text(
            'Slot atribusi peta [TD-07]',
            style: AppTypography.labelMd.copyWith(
              color: AppColors.charcoalMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class PriceSummary extends StatelessWidget {
  const PriceSummary({
    super.key,
    required this.paymentMethodLabel,
    this.backendFareLabel,
  });

  final String paymentMethodLabel;
  final String? backendFareLabel;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Ringkasan Pembayaran', style: AppTypography.titleMd),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(
                flex: 3,
                child: Text('Metode pembayaran', style: AppTypography.bodyMd),
              ),
              const SizedBox(width: AppSpacing.md),
              Flexible(
                flex: 2,
                child: Text(
                  paymentMethodLabel,
                  textAlign: TextAlign.end,
                  style: AppTypography.titleSm,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(
                flex: 3,
                child: Text('Tarif server', style: AppTypography.bodyMd),
              ),
              const SizedBox(width: AppSpacing.md),
              Flexible(
                flex: 2,
                child: Text(
                  backendFareLabel ?? 'Belum tersedia (TD-11)',
                  textAlign: TextAlign.end,
                  style: AppTypography.monoTabular.copyWith(
                    color: backendFareLabel == null
                        ? AppColors.warning
                        : AppColors.charcoal,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
