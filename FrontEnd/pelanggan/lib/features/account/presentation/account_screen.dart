import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/customer_routes.dart';
import '../../../core/state/customer_session_controller.dart';
import '../../../core/state/customer_session_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../auth/models/customer_profile.dart';
import '../../auth/widgets/brand_mark.dart';
import '../models/account_models.dart';
import '../state/account_controller.dart';
import '../state/account_scope.dart';

/// Screen 9: Pelanggan Akun (CUS-09).
class CustomerAccountScreen extends StatelessWidget {
  const CustomerAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = CustomerSessionScope.of(context);
    final account = CustomerAccountScope.of(context);
    final customer = session.effectiveCustomer;

    return Scaffold(
      backgroundColor: AppColors.warmBg,
      appBar: AppBar(
        title: const Text('Akun'),
        actions: [
          Badge.count(
            count: account.unreadNotificationCount,
            isLabelVisible: account.unreadNotificationCount > 0,
            backgroundColor: AppColors.accent,
            child: IconButton(
              tooltip: 'Buka notifikasi',
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () => context.push(CustomerRoutes.notifications),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      bottomNavigationBar: CustomerBottomNav(
        currentRoute: CustomerRoutes.account,
        onSelectRoute: (route) => context.go(route),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        children: [
          Text(
            CustomerRoutes.inventory[8].name,
            style: AppTypography.labelMd.copyWith(
              color: AppColors.charcoalMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _buildProfileCard(context, session, customer),
          const SizedBox(height: AppSpacing.lg),
          const _AccountDemoNotice(),
          const SizedBox(height: AppSpacing.section),
          const SectionHeader(title: 'Pengaturan akun'),
          const SizedBox(height: AppSpacing.sm),
          _buildPreferences(account),
          const SizedBox(height: AppSpacing.section),
          SectionHeader(
            title: 'Alamat tersimpan',
            actionLabel: 'Tambah',
            onAction: () => _showAddressEditor(context, account),
          ),
          const SizedBox(height: AppSpacing.sm),
          _buildAddresses(context, account),
          const SizedBox(height: AppSpacing.section),
          const SectionHeader(title: 'Tujuan favorit'),
          const SizedBox(height: AppSpacing.sm),
          _buildFavorites(context, account),
          const SizedBox(height: AppSpacing.section),
          _buildAccountMenu(context, account),
          const SizedBox(height: AppSpacing.lg),
          _buildLogout(context),
        ],
      ),
    );
  }

  Widget _buildProfileCard(
    BuildContext context,
    CustomerSessionController session,
    CustomerProfile customer,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppColors.navyPrimary,
        borderRadius: AppRadius.cardBorder,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppAvatar(initials: customer.initials, size: 52),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customer.name,
                      style: AppTypography.headlineMd.copyWith(
                        color: AppColors.onPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${customer.email.isNotEmpty ? customer.email : customer.displayPhone} · ${customer.isDemo ? 'Akun Demo' : 'Akun database'}',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.navySoft,
                      ),
                    ),
                  ],
                ),
              ),
              if (customer.isDemo) const DemoModeBadge(),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            key: const Key('account_edit_profile'),
            onPressed: () => _showProfileEditor(context, session),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.onPrimary,
              side: const BorderSide(color: AppColors.navySoft),
              minimumSize: const Size(48, 44),
              shape: const RoundedRectangleBorder(
                borderRadius: AppRadius.pillBorder,
              ),
            ),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: Text(
              customer.isDemo ? 'Ubah profil demo' : 'Ubah profil lokal',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferences(CustomerAccountController account) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            SwitchListTile(
              key: const Key('account_setting_order'),
              value: account.preferences.orderUpdates,
              onChanged: account.setOrderUpdates,
              title: const Text('Pembaruan pesanan (Demo)'),
              subtitle: const Text(
                'Preferensi lokal; tidak mengaktifkan push notification.',
              ),
            ),
            const Divider(height: 1, color: AppColors.warmBorder),
            SwitchListTile(
              key: const Key('account_setting_promo'),
              value: account.preferences.promoUpdates,
              onChanged: account.setPromoUpdates,
              title: const Text('Info promo (Demo)'),
              subtitle: const Text(
                'Hanya preferensi tampilan. Aturan promo resmi tetap TBD.',
              ),
            ),
            const Divider(height: 1, color: AppColors.warmBorder),
            SwitchListTile(
              key: const Key('account_setting_complaint'),
              value: account.preferences.complaintUpdates,
              onChanged: account.setComplaintUpdates,
              title: const Text('Pembaruan pengaduan (Demo)'),
              subtitle: const Text(
                'Membuat notifikasi lokal saat status pengaduan demo berubah.',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddresses(
    BuildContext context,
    CustomerAccountController account,
  ) {
    if (account.addresses.isEmpty) {
      return AppCard(
        backgroundColor: AppColors.warmWell,
        child: Text(
          'Belum ada alamat tersimpan. Alamat pada layar ini hanya data DEMO '
          'lokal dan tidak dikirim ke backend.',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.charcoalMuted,
          ),
        ),
      );
    }

    return Column(
      children: [
        for (final address in account.addresses) ...[
          AppCard(
            key: Key('address_${address.id}'),
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  key: Key('address_favorite_${address.id}'),
                  tooltip: address.isFavorite
                      ? 'Hapus dari tujuan favorit'
                      : 'Jadikan tujuan favorit',
                  icon: Icon(
                    address.isFavorite ? Icons.star : Icons.star_border,
                    color: address.isFavorite
                        ? AppColors.accent
                        : AppColors.charcoalMuted,
                  ),
                  onPressed: () => account.toggleFavorite(address.id),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(address.label, style: AppTypography.titleSm),
                      const SizedBox(height: 2),
                      Text(
                        address.address,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.charcoalMuted,
                        ),
                      ),
                      if (address.isFavorite) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Tujuan favorit (Demo)',
                          style: AppTypography.labelMd.copyWith(
                            color: AppColors.accentOnTint,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  key: Key('address_edit_${address.id}'),
                  tooltip: 'Ubah alamat',
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: () =>
                      _showAddressEditor(context, account, existing: address),
                ),
                IconButton(
                  key: Key('address_delete_${address.id}'),
                  tooltip: 'Hapus alamat',
                  icon: const Icon(Icons.delete_outline, size: 20),
                  onPressed: () =>
                      _confirmDeleteAddress(context, account, address),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }

  Widget _buildFavorites(
    BuildContext context,
    CustomerAccountController account,
  ) {
    final favorites = account.favoriteAddresses;
    if (favorites.isEmpty) {
      return AppCard(
        backgroundColor: AppColors.warmWell,
        child: Text(
          'Belum ada tujuan favorit. Tandai bintang pada alamat tersimpan '
          'untuk menjadikannya favorit DEMO.',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.charcoalMuted,
          ),
        ),
      );
    }

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final favorite in favorites)
          ActionChip(
            key: Key('favorite_chip_${favorite.id}'),
            avatar: const Icon(Icons.star, size: 16, color: AppColors.accent),
            label: Text(favorite.label),
            onPressed: () =>
                _showAddressEditor(context, account, existing: favorite),
          ),
      ],
    );
  }

  Widget _buildAccountMenu(
    BuildContext context,
    CustomerAccountController account,
  ) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            ListTile(
              key: const Key('account_help'),
              leading: const Icon(Icons.support_agent_outlined),
              title: const Text('Bantuan & Keluhan'),
              subtitle: const Text('Kanal belum dikonfigurasi · DEMO'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(CustomerRoutes.help),
            ),
            const Divider(height: 1, color: AppColors.warmBorder),
            ListTile(
              key: const Key('account_notifications'),
              leading: const Icon(Icons.notifications_outlined),
              title: const Text('Notifikasi'),
              subtitle: Text(
                '${account.unreadNotificationCount} belum dibaca · DEMO lokal',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(CustomerRoutes.notifications),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogout(BuildContext context) {
    return OutlinedButton.icon(
      key: const Key('account_logout'),
      onPressed: () async {
        final confirmed = await AppDialog.confirm(
          context: context,
          title: 'Keluar dari akun?',
          message:
              'Sesi demo lokal akan diakhiri. Data pesanan, alamat, dan '
              'pengaduan di memori aplikasi tidak dijamin bertahan.',
          cancelLabel: 'Batal',
          confirmLabel: 'Keluar',
        );
        if (confirmed != true || !context.mounted) return;
        await CustomerSessionScope.logout(context);
      },
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.error,
        side: const BorderSide(color: AppColors.error),
        minimumSize: const Size(48, 52),
      ),
      icon: const Icon(Icons.logout),
      label: const Text('Keluar dari akun demo'),
    );
  }

  Future<void> _showProfileEditor(
    BuildContext context,
    CustomerSessionController session,
  ) {
    return AppBottomSheet.show<void>(
      context: context,
      child: _ProfileEditorSheet(session: session),
    );
  }

  Future<void> _showAddressEditor(
    BuildContext context,
    CustomerAccountController account, {
    SavedAddress? existing,
  }) {
    return AppBottomSheet.show<void>(
      context: context,
      child: _AddressEditorSheet(account: account, existing: existing),
    );
  }

  Future<void> _confirmDeleteAddress(
    BuildContext context,
    CustomerAccountController account,
    SavedAddress address,
  ) async {
    final confirmed = await AppDialog.confirm(
      context: context,
      title: 'Hapus alamat?',
      message: '${address.label} akan dihapus dari data DEMO lokal.',
      cancelLabel: 'Batal',
      confirmLabel: 'Hapus',
    );
    if (confirmed == true) account.removeAddress(address.id);
  }
}

class _ProfileEditorSheet extends StatefulWidget {
  const _ProfileEditorSheet({required this.session});

  final CustomerSessionController session;

  @override
  State<_ProfileEditorSheet> createState() => _ProfileEditorSheetState();
}

class _ProfileEditorSheetState extends State<_ProfileEditorSheet> {
  late final TextEditingController _name = TextEditingController(
    text: widget.session.effectiveCustomer.name,
  );
  late final TextEditingController _phone = TextEditingController(
    text: widget.session.effectiveCustomer.phone,
  );
  bool _submitting = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _submitting = true);
    final success = await widget.session.updateDemoProfile(
      name: _name.text,
      phone: _phone.text,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (success) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.session.effectiveCustomer.isDemo
                  ? 'Ubah profil demo'
                  : 'Ubah profil lokal',
              style: AppTypography.headlineSm,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              widget.session.effectiveCustomer.isDemo
                  ? 'Perubahan hanya tersimpan di memori aplikasi DEMO.'
                  : 'Perubahan profil ini belum dikirim ke database.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.charcoalMuted,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Nama',
              controller: _name,
              hintText: 'Nama pelanggan',
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Nomor telepon',
              controller: _phone,
              hintText: '08xxxxxxxxxx',
              keyboardType: TextInputType.phone,
              errorText: widget.session.authError,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppPrimaryButton(
              label: 'Simpan profil',
              isLoading: _submitting,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _AddressEditorSheet extends StatefulWidget {
  const _AddressEditorSheet({required this.account, this.existing});

  final CustomerAccountController account;
  final SavedAddress? existing;

  @override
  State<_AddressEditorSheet> createState() => _AddressEditorSheetState();
}

class _AddressEditorSheetState extends State<_AddressEditorSheet> {
  late final TextEditingController _label = TextEditingController(
    text: widget.existing?.label ?? '',
  );
  late final TextEditingController _address = TextEditingController(
    text: widget.existing?.address ?? '',
  );
  late bool _favorite = widget.existing?.isFavorite ?? false;

  @override
  void dispose() {
    _label.dispose();
    _address.dispose();
    super.dispose();
  }

  void _save() {
    final success = widget.existing == null
        ? widget.account.addAddress(
            label: _label.text,
            address: _address.text,
            isFavorite: _favorite,
          )
        : widget.account.updateAddress(
            widget.existing!.id,
            label: _label.text,
            address: _address.text,
            isFavorite: _favorite,
          );
    if (!success) {
      setState(() {});
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.existing == null ? 'Tambah alamat' : 'Ubah alamat',
              style: AppTypography.headlineSm,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Field dan batas penyimpanan alamat resmi masih TBD. Data ini '
              'hanya contoh DEMO lokal.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.charcoalMuted,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Label',
              controller: _label,
              hintText: 'Rumah, Kantor, dll.',
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Alamat',
              controller: _address,
              hintText: 'Alamat lengkap (Demo)',
              maxLines: 3,
              minLines: 2,
            ),
            const SizedBox(height: AppSpacing.sm),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _favorite,
              onChanged: (value) => setState(() => _favorite = value),
              title: const Text('Jadikan tujuan favorit (Demo)'),
            ),
            if (widget.account.error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                widget.account.error!,
                style: AppTypography.bodySmall.copyWith(color: AppColors.error),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            AppPrimaryButton(
              label: widget.existing == null
                  ? 'Tambah alamat'
                  : 'Simpan alamat',
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountDemoNotice extends StatelessWidget {
  const _AccountDemoNotice();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.science_outlined, size: 16, color: AppColors.accent),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            'Profil, pengaturan, alamat, favorit, dan pengaduan pada layar ini '
            'adalah data DEMO lokal. Tidak ada API akun, push notification, '
            'atau penyimpanan permanen.',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.charcoalMuted,
            ),
          ),
        ),
      ],
    );
  }
}
