import 'package:flutter/material.dart';

import '../../../core/network/api_client.dart';
import '../../../core/router/customer_routes.dart';
import '../../../core/services/api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_states.dart';
import '../../../core/widgets/app_surfaces.dart';

typedef CustomerNotificationsFetchCall =
    Future<Map<String, Object?>> Function();
typedef CustomerNotificationMarkReadCall = Future<void> Function(String id);

class CustomerNotificationsBackendScreen extends StatefulWidget {
  const CustomerNotificationsBackendScreen({
    super.key,
    this.listNotifications,
    this.markRead,
  });

  final CustomerNotificationsFetchCall? listNotifications;
  final CustomerNotificationMarkReadCall? markRead;

  @override
  State<CustomerNotificationsBackendScreen> createState() =>
      _CustomerNotificationsBackendScreenState();
}

class _CustomerNotificationsBackendScreenState
    extends State<CustomerNotificationsBackendScreen> {
  bool _loading = true;
  bool _markingAll = false;
  String? _error;
  List<Map<String, Object?>> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final fetch =
          widget.listNotifications ??
          () => ApiService.instance.notifications.listNotifications(limit: 50);
      final response = await fetch();
      final rows = response['data'];
      if (!mounted) return;
      setState(() {
        _items = rows is List
            ? rows.whereType<Map<String, Object?>>().toList()
            : const [];
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Notifikasi tidak dapat dimuat dari backend.';
        _loading = false;
      });
    }
  }

  Future<void> _markRead(int index) async {
    final item = _items[index];
    if (item['isRead'] == true) return;
    try {
      final markRead =
          widget.markRead ??
          (String id) => ApiService.instance.notifications.markRead(id);
      await markRead(item['id'].toString());
      if (!mounted) return;
      setState(() {
        _items[index] = {...item, 'isRead': true};
      });
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  Future<void> _markAllRead() async {
    if (_markingAll) return;
    final unreadItems = _items.where((item) => item['isRead'] != true).toList();
    if (unreadItems.isEmpty) return;
    setState(() => _markingAll = true);
    final markRead =
        widget.markRead ??
        (String id) => ApiService.instance.notifications.markRead(id);
    final readIds = <String>{};
    for (final item in unreadItems) {
      final id = item['id']?.toString();
      if (id == null || id.isEmpty) continue;
      try {
        await markRead(id);
        readIds.add(id);
      } on ApiException {
        continue;
      } catch (_) {
        continue;
      }
    }
    if (!mounted) return;
    setState(() {
      _items = _items
          .map(
            (item) => readIds.contains(item['id']?.toString())
                ? {...item, 'isRead': true}
                : item,
          )
          .toList(growable: false);
      _markingAll = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          readIds.length == unreadItems.length
              ? 'Semua notifikasi ditandai sudah dibaca.'
              : '${readIds.length} dari ${unreadItems.length} notifikasi ditandai sudah dibaca.',
        ),
      ),
    );
  }

  String _dateLabel(Object? value) {
    final date = DateTime.tryParse(value?.toString() ?? '')?.toLocal();
    if (date == null) return '';
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '${date.day}/${date.month}/${date.year} · $hour:$minute';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.warmBg,
    appBar: AppBar(
      backgroundColor: AppColors.warmBg,
      leading: const AppBackButton(
        fallbackRoute: CustomerRoutes.home,
        circular: true,
      ),
      title: const Text('Notifikasi'),
      actions: [
        IconButton(
          tooltip: 'Tandai semua dibaca',
          onPressed:
              _loading ||
                  _markingAll ||
                  !_items.any((item) => item['isRead'] != true)
              ? null
              : _markAllRead,
          icon: _markingAll
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.done_all),
        ),
        IconButton(
          tooltip: 'Muat ulang notifikasi',
          onPressed: _loading ? null : _load,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: StitchCanvasBackground(
      child: RefreshIndicator(
        color: AppColors.navyPrimary,
        onRefresh: _load,
        child: _loading
            ? ListView(
                padding: const EdgeInsets.all(AppSpacing.pageMargin),
                children: const [
                  LoadingStateView(message: 'Memuat notifikasi akun...'),
                ],
              )
            : _error != null
            ? ListView(
                padding: const EdgeInsets.all(AppSpacing.pageMargin),
                children: [
                  ErrorStateView(
                    title: 'Notifikasi belum termuat',
                    message: _error!,
                    onRetry: _load,
                  ),
                ],
              )
            : _items.isEmpty
            ? ListView(
                padding: const EdgeInsets.all(AppSpacing.pageMargin),
                children: const [
                  EmptyStateView(
                    title: 'Belum ada notifikasi',
                    description:
                        'Perubahan status pesanan akan muncul di sini.',
                    icon: Icons.notifications_none_outlined,
                  ),
                ],
              )
            : ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.pageMargin),
                itemCount: _items.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final item = _items[index];
                  final unread = item['isRead'] != true;
                  final dateText = _dateLabel(item['createdAt']);
                  return AppCard(
                    radius: AppRadius.xl,
                    borderWidth: unread ? 2 : 1,
                    backgroundColor: AppColors.warmSurface,
                    borderColor: unread
                        ? AppColors.navyPrimary
                        : AppColors.warmBorder,
                    onTap: () => _markRead(index),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: unread
                                ? AppColors.accentTint
                                : AppColors.warmSurface,
                            borderRadius: const BorderRadius.all(
                              Radius.circular(AppRadius.md),
                            ),
                          ),
                          child: Icon(
                            unread
                                ? Icons.mark_email_unread_outlined
                                : Icons.drafts_outlined,
                            size: 20,
                            color: unread
                                ? AppColors.accentOnTint
                                : AppColors.charcoalMuted,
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
                                      item['title']?.toString() ?? 'Notifikasi',
                                      style: AppTypography.titleMd,
                                    ),
                                  ),
                                  if (unread)
                                    const StatusBadge(
                                      label: 'Baru',
                                      icon: Icons.circle,
                                      tone: StatusTone.warning,
                                    ),
                                ],
                              ),
                              if ((item['body']?.toString() ?? '')
                                  .isNotEmpty) ...[
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  item['body'].toString(),
                                  style: AppTypography.bodyMd.copyWith(
                                    color: AppColors.charcoalMuted,
                                  ),
                                ),
                              ],
                              if (dateText.isNotEmpty) ...[
                                const SizedBox(height: AppSpacing.xs),
                                Text(dateText, style: AppTypography.bodySmall),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    ),
  );
}
