import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_buttons.dart';
import 'app_surfaces.dart';

class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.radius = AppRadius.sm,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.warmWell,
        borderRadius: BorderRadius.all(Radius.circular(radius)),
      ),
    );
  }
}

class LoadingStateView extends StatelessWidget {
  const LoadingStateView({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.navyPrimary,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text(message, style: AppTypography.titleMd)),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const SkeletonBox(height: 18, width: 180),
          const SizedBox(height: AppSpacing.sm),
          const SkeletonBox(height: 14),
          const SizedBox(height: AppSpacing.sm),
          const SkeletonBox(height: 14, width: 220),
        ],
      ),
    );
  }
}

class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.title,
    required this.description,
    this.actionLabel,
    this.onAction,
    this.icon = Icons.inbox_outlined,
  });

  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 28, color: AppColors.navyPrimary),
          const SizedBox(height: AppSpacing.md),
          Text(title, style: AppTypography.headlineSm),
          const SizedBox(height: AppSpacing.xs),
          Text(
            description,
            style: AppTypography.bodyMd.copyWith(
              color: AppColors.charcoalMuted,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppSpacing.lg),
            AppSecondaryButton(
              label: actionLabel!,
              onPressed: onAction,
              isFullWidth: false,
            ),
          ],
        ],
      ),
    );
  }
}

class ErrorStateView extends StatelessWidget {
  const ErrorStateView({
    super.key,
    required this.title,
    required this.message,
    this.requestId,
    this.onRetry,
  });

  final String title;
  final String message;
  final String? requestId;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      backgroundColor: AppColors.errorBg,
      borderColor: AppColors.error,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.error_outline,
                color: AppColors.onErrorBg,
                size: 22,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.titleLg.copyWith(
                    color: AppColors.onErrorBg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            message,
            style: AppTypography.bodyMd.copyWith(color: AppColors.onErrorBg),
          ),
          if (requestId != null && requestId!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'ID Permintaan: $requestId',
              style: AppTypography.monoTabular.copyWith(
                fontSize: 12,
                color: AppColors.onErrorBg,
              ),
            ),
          ],
          if (onRetry != null) ...[
            const SizedBox(height: AppSpacing.lg),
            AppSecondaryButton(
              label: 'Coba lagi',
              onPressed: onRetry,
              isFullWidth: false,
            ),
          ],
        ],
      ),
    );
  }
}

class OfflineStrip extends StatelessWidget {
  const OfflineStrip({
    super.key,
    this.message =
        'Koneksi internet terputus. Data langsung tidak dapat dimuat.',
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        decoration: const BoxDecoration(
          color: AppColors.warningBg,
          border: Border(bottom: BorderSide(color: AppColors.warmBorder)),
        ),
        child: Row(
          children: [
            const Icon(Icons.wifi_off, color: AppColors.warning, size: 18),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: AppTypography.labelMd.copyWith(
                  color: AppColors.warning,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GatedNoticeBanner extends StatelessWidget {
  const GatedNoticeBanner({
    super.key,
    required this.gateId,
    required this.title,
    required this.description,
  });

  final String gateId;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      backgroundColor: AppColors.accentTint,
      borderColor: AppColors.accentBright,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatusBadge(
            label: 'BELUM AKTIF ($gateId)',
            icon: Icons.lock_outline,
            tone: StatusTone.warning,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            title,
            style: AppTypography.titleMd.copyWith(
              color: AppColors.accentOnTint,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            description,
            style: AppTypography.bodyMd.copyWith(color: AppColors.accentOnTint),
          ),
        ],
      ),
    );
  }
}
