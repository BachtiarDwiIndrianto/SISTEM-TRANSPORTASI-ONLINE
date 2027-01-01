import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/customer_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_surfaces.dart';

class UnavailableFeatureScreen extends StatelessWidget {
  const UnavailableFeatureScreen({
    super.key,
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.warmBg,
    appBar: AppBar(
      leading: const AppBackButton(fallbackRoute: CustomerRoutes.home),
      title: Text(title),
    ),
    body: StitchCanvasBackground(
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.pageMargin),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: AppCard(
                elevated: true,
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(
                      child: StatusBadge(
                        label: 'Segera hadir',
                        icon: Icons.pause_circle_outline,
                        tone: StatusTone.warning,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Belum tersedia',
                      textAlign: TextAlign.center,
                      style: AppTypography.headlineSm,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMd.copyWith(
                        color: AppColors.charcoalMuted,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppPrimaryButton(
                      label: 'Kembali ke beranda',
                      icon: Icons.home_outlined,
                      onPressed: () => context.go(CustomerRoutes.home),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
