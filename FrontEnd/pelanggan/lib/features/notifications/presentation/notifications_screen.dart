import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/customer_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../account/models/account_models.dart';
import '../../account/state/account_scope.dart';
import '../../common/flow_screen_shell.dart';

/// Screen 15: Pelanggan Notifikasi (CUS-15).
///
/// Notifikasi ini dibuat dan dibaca hanya di memori aplikasi DEMO. Tidak ada
/// push token, FCM, atau kanal notifikasi resmi yang terhubung.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final account = CustomerAccountScope.of(context);
    final notifications = account.notifications;
    final spec = CustomerRoutes.inventory[14];

    return FlowScreenShell(
      spec: spec,
      headline: 'Notifikasi',
      subtitle: '${account.unreadNotificationCount} belum dibaca · DEMO lokal',
      actions: [
        if (account.unreadNotificationCount > 0)
          TextButton(
            key: const Key('notifications_mark_all_read'),
            onPressed: account.markAllNotificationsRead,
            child: const Text('Tandai dibaca'),
          ),
        const SizedBox(width: AppSpacing.sm),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const FlowNoticeCard(
            icon: Icons.science_outlined,
            title: 'Notifikasi DEMO lokal',
            message:
                'Daftar ini dibuat di perangkat melalui preferensi pengaduan '
                'demo. Tidak ada push notification, email, atau SMS yang '
                'dikirim, dan daftar tidak bertahan setelah aplikasi ditutup.',
            tone: StatusTone.info,
          ),
          const SizedBox(height: AppSpacing.lg),
          if (notifications.isEmpty)
            const AppCard(
              backgroundColor: AppColors.warmWell,
              child: Text(
                'Belum ada notifikasi demo.',
                style: AppTypography.bodyMd,
              ),
            )
          else
            for (final notification in notifications) ...[
              _NotificationCard(
                notification: notification,
                onTap: () => account.markNotificationRead(notification.id),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          const SizedBox(height: AppSpacing.lg),
          AppSecondaryButton(
            label: 'Kembali',
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(CustomerRoutes.activity);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.notification, required this.onTap});

  final CustomerNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isUnread = !notification.isRead;
    return AppCard(
      key: Key('notification_${notification.id}'),
      backgroundColor: isUnread ? AppColors.warmSurface : AppColors.warmWell,
      borderColor: isUnread ? AppColors.accent : AppColors.warmBorder,
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.navySoft,
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            child: Icon(
              notification.category.icon,
              color: AppColors.navyPrimary,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        notification.title,
                        style: AppTypography.titleSm.copyWith(
                          fontWeight: isUnread
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                    if (isUnread)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  notification.message,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.charcoalMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${notification.category.label} · '
                  '${_formatStamp(notification.createdAt)}',
                  style: AppTypography.labelMd.copyWith(
                    color: AppColors.charcoalMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatStamp(DateTime value) {
    String two(int number) => number.toString().padLeft(2, '0');
    return '${value.day}/${value.month}/${value.year} '
        '${two(value.hour)}:${two(value.minute)}';
  }
}
