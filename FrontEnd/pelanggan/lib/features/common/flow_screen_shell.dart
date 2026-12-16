import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/customer_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_surfaces.dart';

/// Shared shell for the Phase 3E Makanan and Kirim screens. It mirrors the
/// Phase 3D ride shell so every official screen keeps its frozen inventory name
/// visible without adding routes.
class FlowScreenShell extends StatelessWidget {
  const FlowScreenShell({
    super.key,
    required this.spec,
    required this.headline,
    required this.child,
    this.subtitle,
    this.actions,
    this.bottomBar,
  });

  final CustomerScreenSpec spec;
  final String headline;
  final String? subtitle;
  final Widget child;
  final List<Widget>? actions;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmBg,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Kembali',
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(CustomerRoutes.home);
            }
          },
        ),
        title: Text(headline, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: actions,
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageMargin,
                  AppSpacing.lg,
                  AppSpacing.pageMargin,
                  AppSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      spec.name,
                      style: AppTypography.labelMd.copyWith(
                        color: AppColors.charcoalMuted,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    if (subtitle != null) ...[
                      Text(
                        subtitle!,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.charcoalMuted,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    child,
                  ],
                ),
              ),
            ),
            if (bottomBar != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageMargin,
                  AppSpacing.md,
                  AppSpacing.pageMargin,
                  AppSpacing.lg,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.warmSurface,
                  border: Border(top: BorderSide(color: AppColors.warmBorder)),
                ),
                child: SafeArea(top: false, child: bottomBar!),
              ),
          ],
        ),
      ),
    );
  }
}

/// Status card used by the Makanan and Kirim demo screens.
class FlowNoticeCard extends StatelessWidget {
  const FlowNoticeCard({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.tone = StatusTone.info,
  });

  final IconData icon;
  final String title;
  final String message;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final color = switch (tone) {
      StatusTone.success => AppColors.success,
      StatusTone.warning => AppColors.warning,
      StatusTone.error => AppColors.onErrorBg,
      _ => AppColors.info,
    };
    final background = switch (tone) {
      StatusTone.success => AppColors.successBg,
      StatusTone.warning => AppColors.warningBg,
      StatusTone.error => AppColors.errorBg,
      _ => AppColors.infoBg,
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.titleSm.copyWith(color: color),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: AppTypography.bodySmall.copyWith(color: color),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact row used by both flows to show a label and a value without
/// overflowing on 320 px viewports.
class FlowValueRow extends StatelessWidget {
  const FlowValueRow({
    super.key,
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          flex: 3,
          child: Text(
            label,
            style: emphasize ? AppTypography.titleSm : AppTypography.bodyMd,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Flexible(
          flex: 2,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: emphasize
                ? AppTypography.titleMd.copyWith(color: AppColors.navyPrimary)
                : AppTypography.monoTabular,
          ),
        ),
      ],
    );
  }
}
