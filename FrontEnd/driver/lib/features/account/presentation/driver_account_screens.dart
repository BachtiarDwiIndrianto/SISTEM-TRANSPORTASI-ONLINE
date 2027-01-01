import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/driver_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_states.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../common/driver_screen_shell.dart';
import '../../driver/models/driver_models.dart';
import '../../driver/state/driver_app_controller.dart';
import '../../driver/state/driver_scope.dart';

class DriverAccountScreen extends StatelessWidget {
  const DriverAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final driver = DriverScope.of(context);
    final isBackend = driver.hasBackendSession;
    final profile = driver.profile;
    final awardTitle = driver.award?['title']?.toString().trim();
    return DriverScreenShell(
      title: 'Akun',
      currentRoute: DriverRoutes.account,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!isBackend) ...[
            const GatedNoticeBanner(
              gateId: 'DEMO',
              title: 'Profil lokal Driver DEMO',
              description: 'Informasi ini berasal dari sesi contoh dan bukan identitas atau verifikasi resmi.',
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          AppCard(
            child: Row(
              children: [
                AppAvatar(initials: profile?.name ?? 'DR', size: 52),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile?.name ?? 'Driver',
                        style: AppTypography.titleLg,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        (profile?.phone.isNotEmpty == true)
                            ? profile!.phone
                            : 'Nomor HP tidak tersedia',
                        style: AppTypography.bodySmall,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        (profile?.email.isNotEmpty == true)
                            ? profile!.email
                            : 'Email tidak tersedia',
                        style: AppTypography.bodySmall,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      StatusBadge(
                        label: driver.verificationStatus.labelFor(
                          isDemo: !isBackend,
                        ),
                        icon: Icons.verified_user_outlined,
                        tone:
                            driver.verificationStatus ==
                                DriverVerificationStatus.approved
                            ? StatusTone.success
                            : StatusTone.info,
                      ),
                      if (awardTitle != null && awardTitle.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        StatusBadge(
                          label: awardTitle,
                          icon: Icons.workspace_premium_outlined,
                          tone: StatusTone.warning,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const DriverSection(title: 'Kemitraan', child: SizedBox.shrink()),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.verified_outlined),
            title: const Text('Status verifikasi & dokumen'),
            subtitle: Text(
              driver.verificationStatus.labelFor(isDemo: !isBackend),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(DriverRoutes.verificationStatus),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.directions_car_outlined),
            title: const Text('Kendaraan saya'),
            subtitle: Text(
              driver.activeVehicle?.type.label ?? 'Belum tersedia',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(DriverRoutes.vehicles),
          ),
          if (driver.activeVehicle != null)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.badge_outlined),
              title: Text(
                isBackend
                    ? 'Rincian kendaraan aktif'
                    : 'Rincian kendaraan DEMO',
              ),
              subtitle: Text(
                '${driver.activeVehicle!.brandModel} · ${driver.activeVehicle!.plateNumber}${isBackend ? '' : ' (data contoh)'}',
              ),
            ),
          const Divider(),
          const DriverSection(
            title: 'Preferensi aplikasi',
            child: SizedBox.shrink(),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.palette_outlined),
            title: const Text('Tampilan aplikasi'),
            subtitle: const Text('Urban Prestige · Burnished Amber'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showDisplayPreference(context),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.notifications_none),
            title: Text(isBackend ? 'Notifikasi in-app' : 'Notifikasi lokal'),
            subtitle: const Text('Buka daftar in-app · push tidak aktif'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(DriverRoutes.notifications),
          ),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.info_outline),
            title: Text('Versi aplikasi'),
            subtitle: Text('1.0.0+1 · versi pubspec'),
          ),
          const Divider(),
          const DriverSection(
            title: 'Perangkat dan Bantuan',
            child: SizedBox.shrink(),
          ),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.location_disabled_outlined),
            title: Text('Izin lokasi'),
            subtitle: Text('Pengiriman koordinat manual saat sesi aktif'),
          ),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.notifications_none),
            title: Text('Izin notifikasi Android'),
            subtitle: Text('Notifikasi push eksternal belum diaktifkan'),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.help_outline),
            title: const Text('Bantuan & Keluhan'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(DriverRoutes.help),
          ),
          const SizedBox(height: AppSpacing.md),
          AppSecondaryButton(
            key: const Key('driver_logout_button'),
            label: isBackend ? 'Keluar dari Akun' : 'Keluar dari Akun DEMO',
            icon: Icons.logout,
            onPressed: () => _confirmLogout(context, isBackend: isBackend),
          ),
        ],
      ),
    );
  }

  Future<void> _showDisplayPreference(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Tampilan aplikasi'),
        content: const Text(
          'Tema Urban Prestige · Burnished Amber digunakan tetap sesuai design freeze. Tidak ada pengaturan tema atau data yang diubah.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(
    BuildContext context, {
    required bool isBackend,
  }) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          isBackend ? 'Keluar dari akun Driver?' : 'Keluar dari akun DEMO?',
        ),
        content: Text(
          isBackend
              ? 'Sesi Anda di server akan dicabut dan Anda harus masuk kembali.'
              : 'Pesanan, catatan bantuan DEMO, notifikasi, dan data sesi lokal akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Tetap Masuk'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(isBackend ? 'Keluar' : 'Keluar DEMO'),
          ),
        ],
      ),
    );
    if (shouldLogout == true && context.mounted) {
      await DriverScope.of(context).logout();
      if (!context.mounted) return;
      context.go(DriverRoutes.login);
    }
  }
}

class DriverHelpScreen extends StatefulWidget {
  const DriverHelpScreen({super.key});

  @override
  State<DriverHelpScreen> createState() => _DriverHelpScreenState();
}

class _DriverHelpScreenState extends State<DriverHelpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _messageController = TextEditingController();
  DriverDemoHelpCategory _category = DriverDemoHelpCategory.order;
  bool _supportLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_supportLoaded) return;
    final driver = DriverScope.of(context);
    if (driver.hasBackendSession) {
      _supportLoaded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) driver.loadSupportComplaints();
      });
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final driver = DriverScope.of(context);
    final isBackend = driver.hasBackendSession;
    return DriverScreenShell(
      title: 'Bantuan & Keluhan',
      subtitle: isBackend
          ? 'Kirim tiket ke antrean Admin dan pantau tindak lanjut.'
          : 'Pusat bantuan dan catatan keluhan dalam mode DEMO lokal.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const GatedNoticeBanner(
            gateId: 'TD-22',
            title: 'Saluran bantuan belum dikonfigurasi',
            description: 'Tidak ada nomor, alamat, atau petugas dukungan sungguhan yang ditampilkan.',
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Kategori bantuan', style: AppTypography.headlineSm),
          const SizedBox(height: AppSpacing.sm),
          for (final topic in const [
            (
              title: 'Pesanan',
              question: 'Bagaimana melihat status pesanan aktif?',
              answer: 'Buka Beranda untuk melihat pesanan yang sedang aktif atau penawaran masuk.',
            ),
            (
              title: 'Akun dan kendaraan',
              question: 'Di mana melihat profil dan kendaraan?',
              answer: 'Gunakan menu Akun untuk melihat profil, status verifikasi, dan kendaraan terdaftar.',
            ),
            (
              title: 'Aplikasi dan notifikasi',
              question: 'Apakah push notification dikirim ke perangkat?',
              answer: 'Notifikasi tampil di dalam aplikasi (in-app); push eksternal belum diaktifkan.',
            ),
            (
              title: 'Keselamatan',
              question: 'Apakah tombol SOS menghubungi petugas?',
              answer: 'Pada sesi backend, SOS dicatat ke antrean internal untuk ditinjau Admin. Tombol ini tidak menghubungi layanan darurat. Pada mode DEMO, catatan hanya tersimpan di aplikasi.',
            ),
          ])
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Material(
                color: Colors.transparent,
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadius.cardBorder,
                ),
                clipBehavior: Clip.antiAlias,
                child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: const EdgeInsets.only(bottom: AppSpacing.md),
                  title: Text(topic.title, style: AppTypography.titleMd),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(topic.question, style: AppTypography.labelLg),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(topic.answer, style: AppTypography.bodyMd),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            isBackend ? 'Ajukan keluhan' : 'Catatan keluhan DEMO',
            style: AppTypography.headlineSm,
          ),
          const SizedBox(height: AppSpacing.sm),
          if (isBackend)
            const GatedNoticeBanner(
              gateId: 'TD-22',
              title: 'Kanal darurat belum dikonfigurasi',
              description: 'Tiket keluhan terkirim ke antrean Admin. Layanan ini belum menjanjikan SLA atau respons darurat.',
            )
          else
            const GatedNoticeBanner(
              gateId: 'TD-21',
              title: 'Pengajuan keluhan backend belum tersedia di mode DEMO',
              description: 'Gunakan akun backend untuk mengirim tiket. Catatan pada mode DEMO hanya tersimpan lokal.',
            ),
          const SizedBox(height: AppSpacing.md),
          Form(
            key: _formKey,
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<DriverDemoHelpCategory>(
                    key: const Key('driver_help_category'),
                    initialValue: _category,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: isBackend
                          ? 'Kategori keluhan'
                          : 'Kategori catatan DEMO',
                    ),
                    items: [
                      for (final category in DriverDemoHelpCategory.values)
                        DropdownMenuItem(
                          value: category,
                          child: Text(category.label),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _category = value);
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    key: const Key('driver_help_message'),
                    controller: _messageController,
                    minLines: 3,
                    maxLines: 5,
                    maxLength: 300,
                    textInputAction: TextInputAction.newline,
                    decoration: InputDecoration(
                      labelText: isBackend ? 'Isi keluhan' : 'Catatan simulasi',
                      hintText: isBackend
                          ? 'Jelaskan kendala (10-300 karakter)'
                          : 'Jelaskan skenario contoh (10-300 karakter)',
                      alignLabelWithHint: true,
                    ),
                    validator: (value) {
                      final length = value?.trim().length ?? 0;
                      if (length < 10) return 'Isi minimal 10 karakter.';
                      if (length > 300) return 'Catatan maksimal 300 karakter.';
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  const Text(
                    'Jangan masukkan identitas, nomor kontak, alamat pribadi, atau data pelanggan.',
                    style: AppTypography.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppPrimaryButton(
                    key: const Key('driver_help_save_demo_note'),
                    label: isBackend ? 'Kirim keluhan' : 'Simpan catatan DEMO',
                    icon: isBackend ? Icons.send_outlined : Icons.save_outlined,
                    onPressed: () => _confirmSave(context, driver),
                  ),
                ],
              ),
            ),
          ),
          if (driver.demoHelpNotes.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            Text('Catatan sesi DEMO', style: AppTypography.headlineSm),
            const SizedBox(height: AppSpacing.sm),
            for (final note in driver.demoHelpNotes)
              AppCard(
                key: Key('driver_help_note_${note.id}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            note.category.label,
                            style: AppTypography.titleMd,
                          ),
                        ),
                        const StatusBadge(
                          label: 'SIMULASI LOKAL',
                          icon: Icons.science_outlined,
                          tone: StatusTone.info,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(note.message, style: AppTypography.bodyMd),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Tidak dikirim · ${_formatDemoDate(context, note.createdAt)}',
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
              ),
          ],
          if (isBackend) ...[
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: Text('Riwayat tiket', style: AppTypography.headlineSm),
                ),
                IconButton(
                  tooltip: 'Muat ulang tiket',
                  onPressed: driver.loadSupportComplaints,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            if (driver.actionError != null)
              Text(
                driver.actionError!,
                style: AppTypography.bodySmall.copyWith(color: AppColors.error),
              ),
            if (driver.supportComplaints.isEmpty)
              const AppCard(
                child: Text('Belum ada tiket keluhan dari akun ini.'),
              )
            else
              for (final ticket in driver.supportComplaints) ...[
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${ticket['category'] ?? 'Keluhan'} · ${ticket['status'] ?? 'OPEN'}',
                        style: AppTypography.titleMd,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        ticket['description']?.toString() ?? '',
                        style: AppTypography.bodyMd,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Tiket #${ticket['id'] ?? '—'}',
                        style: AppTypography.bodySmall,
                      ),
                      if ((ticket['resolutionNote']?.toString() ?? '').trim().isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Catatan tindak lanjut',
                          style: AppTypography.titleSm,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          ticket['resolutionNote'].toString(),
                          style: AppTypography.bodyMd,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
          ],
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            backgroundColor: AppColors.errorBg,
            borderColor: AppColors.error,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isBackend ? 'SOS' : 'SOS DEMO',
                  style: AppTypography.titleLg.copyWith(
                    color: AppColors.onErrorBg,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  isBackend
                      ? 'Peringatan dicatat ke sistem, tetapi belum ada kanal petugas atau layanan darurat yang dikonfigurasi.'
                      : 'Simulasi ini tidak menelepon, mengirim pesan, atau menghubungi petugas darurat.',
                  style: AppTypography.bodyMd.copyWith(
                    color: AppColors.onErrorBg,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppSecondaryButton(
                  key: const Key('driver_sos_demo'),
                  label: isBackend ? 'Catat SOS' : 'Catat simulasi SOS lokal',
                  icon: Icons.sos_outlined,
                  onPressed: () async {
                    if (isBackend) {
                      final error = await driver.recordSosBackend();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            error ?? 'SOS tercatat; kanal respons belum dikonfigurasi.',
                          ),
                        ),
                      );
                    } else {
                      driver.recordDemoSos();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Skenario SOS DEMO dicatat lokal. Tidak ada pihak yang dihubungi.',
                          ),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmSave(
    BuildContext context,
    DriverAppController driver,
  ) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final category = _category;
    final message = _messageController.text.trim();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          driver.hasBackendSession
              ? 'Kirim tiket keluhan?'
              : 'Simpan catatan DEMO?',
        ),
        content: Text(
          driver.hasBackendSession
              ? 'Tiket akan masuk ke antrean Admin. Kanal darurat dan waktu respons belum dikonfigurasi.'
              : 'Catatan hanya disimpan di memori sesi ini. Ini bukan pengajuan resmi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Kembali'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              driver.hasBackendSession ? 'Kirim tiket' : 'Konfirmasi DEMO',
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    if (driver.hasBackendSession) {
      final error = await driver.submitSupportComplaint(
        category: category.name.toUpperCase(),
        description: message,
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error ?? 'Tiket keluhan terkirim ke antrean Admin.'),
        ),
      );
      if (error == null) _messageController.clear();
      if (error == null) await driver.loadSupportComplaints();
    } else if (driver.addDemoHelpNote(category: category, message: message)) {
      _messageController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Catatan simulasi tersimpan di sesi DEMO.'),
        ),
      );
    }
  }
}

class DriverNotificationsScreen extends StatefulWidget {
  const DriverNotificationsScreen({super.key});

  @override
  State<DriverNotificationsScreen> createState() =>
      _DriverNotificationsScreenState();
}

class _DriverNotificationsScreenState extends State<DriverNotificationsScreen> {
  DriverDemoNotificationCategory? _filter;

  @override
  Widget build(BuildContext context) {
    final driver = DriverScope.of(context);
    final isBackend = driver.hasBackendSession;
    final allItems = driver.notifications;
    final items = allItems
        .where((item) => _filter == null || item.category == _filter)
        .toList();
    return DriverScreenShell(
      title: 'Notifikasi',
      subtitle: isBackend
          ? 'Daftar notifikasi akun dari database Supabase.'
          : 'Daftar in-app DEMO untuk sesi ini. Push eksternal tetap nonaktif.',
      actions: [
        if (isBackend)
          IconButton(
            tooltip: 'Muat ulang notifikasi',
            onPressed: driver.isSyncing
                ? null
                : () => driver.refreshBackendDashboard(),
            icon: const Icon(Icons.refresh),
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              FilterChip(
                label: const Text('Semua'),
                selected: _filter == null,
                onSelected: (_) => setState(() => _filter = null),
              ),
              for (final category in DriverDemoNotificationCategory.values)
                FilterChip(
                  label: Text(category.label),
                  selected: _filter == category,
                  onSelected: (_) => setState(() => _filter = category),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (allItems.isEmpty)
            EmptyStateView(
              title: isBackend
                  ? 'Belum ada notifikasi'
                  : 'Belum ada notifikasi DEMO',
              description: isBackend
                  ? 'Pembaruan akun dan pesanan dari server akan muncul di sini.'
                  : 'Kabar akun dan aktivitas lokal akan muncul setelah ada simulasi di sesi ini.',
              icon: Icons.notifications_none,
            )
          else if (items.isEmpty)
            EmptyStateView(
              title: 'Belum ada kategori ${_filter!.label}',
              description: isBackend
                  ? 'Pilih kategori lain untuk melihat notifikasi.'
                  : 'Pilih kategori lain untuk melihat notifikasi lokal DEMO.',
              icon: Icons.filter_list_off,
              actionLabel: 'Tampilkan semua',
              onAction: () => setState(() => _filter = null),
            )
          else
            for (final item in items)
              _NotificationTile(
                key: Key('driver_notification_${item.id}'),
                item: item,
                isBackend: isBackend,
                onMarkRead: item.isRead
                    ? null
                    : () => driver.markNotificationReadAsync(item.id),
                onOpen: _notificationTargetFor(item, driver) == null
                    ? null
                    : () {
                        driver.markNotificationReadAsync(item.id);
                        context.push(_notificationTargetFor(item, driver)!);
                      },
              ),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    super.key,
    required this.item,
    required this.isBackend,
    required this.onMarkRead,
    required this.onOpen,
  });

  final DriverDemoNotification item;
  final bool isBackend;
  final VoidCallback? onMarkRead;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    child: Material(
      color: Colors.transparent,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.cardBorder),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        minVerticalPadding: AppSpacing.xs,
        leading: Icon(
          item.category == DriverDemoNotificationCategory.safety
              ? Icons.health_and_safety_outlined
              : item.isRead
              ? Icons.notifications_none
              : Icons.notifications_active_outlined,
          color: item.isRead ? AppColors.charcoalMuted : AppColors.navyPrimary,
        ),
        title: Text(item.title, style: AppTypography.titleMd),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.message, style: AppTypography.bodyMd),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  StatusBadge(
                    label: item.category.label,
                    icon: Icons.label_outline,
                    tone: StatusTone.info,
                  ),
                  StatusBadge(
                    label: item.isRead
                        ? 'Sudah dibaca'
                        : (isBackend ? 'Baru' : 'Baru · DEMO'),
                    icon: item.isRead
                        ? Icons.mark_email_read_outlined
                        : Icons.mark_email_unread_outlined,
                    tone: item.isRead ? StatusTone.neutral : StatusTone.warning,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${isBackend ? '' : 'DEMO · '}${_formatDemoDate(context, item.createdAt)}',
                style: AppTypography.bodySmall,
              ),
            ],
          ),
        ),
        trailing: item.isRead
            ? null
            : AppIconButton(
                key: Key('driver_notification_read_${item.id}'),
                icon: Icons.mark_email_read_outlined,
                semanticLabel: 'Tandai ${item.category.label} sudah dibaca',
                onPressed: onMarkRead,
              ),
        onTap: onOpen,
      ),
    ),
  );
}

String? _notificationTargetFor(
  DriverDemoNotification item,
  DriverAppController driver,
) {
  final order = item.orderId == null ? null : driver.orderById(item.orderId!);
  if (order != null) {
    final pattern = switch (order.status) {
      DriverOrderStatus.offered => DriverRoutes.offerDetailPattern,
      DriverOrderStatus.accepted ||
      DriverOrderStatus.enRoute ||
      DriverOrderStatus.arrived => DriverRoutes.tripPickupPattern,
      DriverOrderStatus.inTrip => DriverRoutes.tripInTripPattern,
      DriverOrderStatus.completed ||
      DriverOrderStatus.delivered ||
      DriverOrderStatus.cancelled => DriverRoutes.historyDetailPattern,
      DriverOrderStatus.declined => null,
    };
    if (pattern == null) return null;
    final key = pattern.contains(':offerId') ? ':offerId' : ':orderId';
    return pattern.replaceFirst(key, Uri.encodeComponent(order.id));
  }
  if (item.category == DriverDemoNotificationCategory.account &&
      item.title.toLowerCase().contains('verifikasi')) {
    return DriverRoutes.verificationStatus;
  }
  return null;
}

String _formatDemoDate(BuildContext context, DateTime dateTime) {
  final local = dateTime.toLocal();
  final date = MaterialLocalizations.of(context).formatMediumDate(local);
  final time = MaterialLocalizations.of(context)
      .formatTimeOfDay(TimeOfDay.fromDateTime(local));
  return '$date · $time';
}
