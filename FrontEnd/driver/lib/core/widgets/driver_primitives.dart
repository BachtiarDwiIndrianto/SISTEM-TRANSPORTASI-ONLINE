import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_surfaces.dart';

class AvailabilityStatusCard extends StatelessWidget {
  const AvailabilityStatusCard({
    super.key,
    required this.verificationStatusLabel,
    required this.isOnlineAllowed,
  });

  final String verificationStatusLabel;
  final bool isOnlineAllowed;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      backgroundColor: AppColors.warmWell,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const StatusBadge(
                label: 'OFFLINE (DEFAULT)',
                icon: Icons.power_settings_new,
                tone: StatusTone.neutral,
              ),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: StatusBadge(
                  label: verificationStatusLabel,
                  icon: Icons.verified_user_outlined,
                  tone: StatusTone.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Text('Kesiapan Terima Order', style: AppTypography.titleLg),
          const SizedBox(height: AppSpacing.xs),
          Text(
            isOnlineAllowed ? 'Akun mitra siap mengaktifkan mode Online.' : 'Mode Online terkunci sampai status mitra APPROVED dan aturan TD-36/TD-37 aktif.',
            style: AppTypography.bodySmall.copyWith(color: AppColors.charcoal),
          ),
        ],
      ),
    );
  }
}

class DocumentUploadTile extends StatelessWidget {
  const DocumentUploadTile({
    super.key,
    required this.title,
    required this.statusLabel,
  });

  final String title;
  final String statusLabel;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          const Icon(Icons.description_outlined, color: AppColors.navyPrimary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.titleMd),
                const SizedBox(height: 2),
                Text(statusLabel, style: AppTypography.bodySmall),
              ],
            ),
          ),
          const StatusBadge(
            label: 'Berkas privat',
            icon: Icons.lock_outline,
            tone: StatusTone.success,
          ),
        ],
      ),
    );
  }
}
