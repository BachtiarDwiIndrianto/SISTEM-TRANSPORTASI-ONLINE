import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_client.dart';
import '../../../core/router/customer_routes.dart';
import '../../../core/services/api_service.dart';
import '../../../core/state/customer_session_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_states.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../common/legal_documents_sheet.dart';

typedef CustomerAccountFetchCall = Future<Map<String, Object?>> Function();
typedef CustomerAwardFetchCall = Future<Map<String, Object?>> Function();
typedef CustomerWalletFetchCall = Future<Map<String, Object?>> Function();
typedef CustomerAccountUpdateNameCall = Future<Map<String, Object?>> Function({
  required String name,
});
typedef CustomerAccountCreateAddressCall =
    Future<Map<String, Object?>> Function({
      required String label,
      required String addressLine,
      double? latitude,
      double? longitude,
    });

class CustomerAccountBackendScreen extends StatefulWidget {
  const CustomerAccountBackendScreen({
    super.key,
    this.getProfile,
    this.listAddresses,
    this.getAward,
    this.getWallet,
    this.updateProfileName,
    this.createAddress,
  });

  final CustomerAccountFetchCall? getProfile;
  final CustomerAccountFetchCall? listAddresses;
  final CustomerAwardFetchCall? getAward;
  final CustomerWalletFetchCall? getWallet;
  final CustomerAccountUpdateNameCall? updateProfileName;
  final CustomerAccountCreateAddressCall? createAddress;

  @override
  State<CustomerAccountBackendScreen> createState() =>
      _CustomerAccountBackendScreenState();
}

class _CustomerAccountBackendScreenState
    extends State<CustomerAccountBackendScreen> {
  bool _loading = true;
  bool _saving = false;
  bool _addressesExpanded = true;
  String? _error;
  Map<String, Object?>? _profile;
  Map<String, Object?>? _award;
  Map<String, Object?> _wallet = const {};
  List<Map<String, Object?>> _addresses = const [];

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
      final fetchProfile =
          widget.getProfile ?? ApiService.instance.account.getProfile;
      final fetchAddresses =
          widget.listAddresses ?? ApiService.instance.account.listAddresses;
      final fetchWallet =
          widget.getWallet ?? ApiService.instance.account.getWallet;
      final results = await Future.wait([
        fetchProfile(),
        fetchAddresses(),
        fetchWallet(),
      ]);
      final rows = results[1]['data'];
      final fetchAward =
          widget.getAward ?? ApiService.instance.account.getAward;
      Map<String, Object?>? award;
      try {
        final response = await fetchAward();
        final candidate = response['award'];
        if (candidate is Map<String, Object?>) award = candidate;
      } catch (_) {
        award = null;
      }
      if (!mounted) return;
      setState(() {
        _profile = results[0];
        _addresses = rows is List
            ? rows.whereType<Map<String, Object?>>().toList()
            : const [];
        final walletData = results[2]['data'];
        _wallet = walletData is Map<String, Object?> ? walletData : const {};
        _award = award;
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
        _error = 'Profil dan alamat tidak dapat dimuat dari backend.';
        _loading = false;
      });
    }
  }

  Future<void> _editName() async {
    final controller = TextEditingController(
      text: _profile?['name']?.toString() ?? '',
    );
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.warmSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.dialogBorder,
        ),
        title: const Text('Ubah nama'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Nama lengkap'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null) return;
    if (name.length < 2) {
      setState(() => _error = 'Nama minimal 2 karakter.');
      return;
    }

    setState(() => _saving = true);
    try {
      final update =
          widget.updateProfileName ??
          ({required String name}) =>
              ApiService.instance.account.updateProfile(name: name);
      _profile = await update(name: name);
      if (mounted) setState(() {});
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _addAddress() async {
    final label = TextEditingController();
    final address = TextEditingController();
    final latitude = TextEditingController();
    final longitude = TextEditingController();
    final messenger = ScaffoldMessenger.of(context);
    final result = await showDialog<(String, String, double?, double?)>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.warmSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.dialogBorder,
        ),
        title: const Text('Simpan alamat'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: label,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Label alamat'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: address,
                textCapitalization: TextCapitalization.sentences,
                minLines: 2,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Alamat lengkap'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: latitude,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Latitude (opsional)',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: longitude,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Longitude (opsional)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final lat = double.tryParse(latitude.text.trim());
              final lng = double.tryParse(longitude.text.trim());
              final hasOneCoordinate =
                  latitude.text.trim().isNotEmpty !=
                  longitude.text.trim().isNotEmpty;
              if (label.text.trim().isEmpty ||
                  address.text.trim().isEmpty ||
                  hasOneCoordinate ||
                  (latitude.text.trim().isNotEmpty &&
                      (lat == null ||
                          lng == null ||
                          lat < -90 ||
                          lat > 90 ||
                          lng < -180 ||
                          lng > 180))) {
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Isi label dan alamat. Latitude/longitude harus valid dan berpasangan.',
                    ),
                  ),
                );
                return;
              }
              Navigator.pop(dialogContext, (
                label.text.trim(),
                address.text.trim(),
                lat,
                lng,
              ));
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    label.dispose();
    address.dispose();
    latitude.dispose();
    longitude.dispose();
    if (result == null) return;

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final createAddress =
          widget.createAddress ??
          ({
            required String label,
            required String addressLine,
            double? latitude,
            double? longitude,
          }) => ApiService.instance.account.createAddress(
            label: label,
            addressLine: addressLine,
            latitude: latitude,
            longitude: longitude,
          );
      await createAddress(
        label: result.$1,
        addressLine: result.$2,
        latitude: result.$3,
        longitude: result.$4,
      );
      await _load();
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _coordinate(Object? value) =>
      value == null ? '' : ' · ${value.toString()}';

  String _rupiah(Object? value) {
    final amount =
        (value is num ? value : num.tryParse(value?.toString() ?? '') ?? 0)
            .round();
    final digits = amount.abs().toString();
    final formatted = StringBuffer();
    for (var index = 0; index < digits.length; index++) {
      if (index > 0 && (digits.length - index) % 3 == 0) formatted.write('.');
      formatted.write(digits[index]);
    }
    return 'Rp${amount < 0 ? '-' : ''}$formatted';
  }

  String _walletDate(Object? value) {
    final text = value?.toString() ?? '';
    return text.length >= 10 ? text.substring(0, 10) : 'Tanggal tidak tersedia';
  }

  String _initialsFromName(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'PL';
    if (parts.length == 1) {
      return parts.first.length >= 2
          ? parts.first.substring(0, 2).toUpperCase()
          : parts.first.toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final name = _profile?['name']?.toString() ?? 'Pelanggan';
    final identity =
        _profile?['phone']?.toString() ??
        _profile?['email']?.toString() ??
        'Identitas akun';
    final awardTitle = _award?['title']?.toString().trim();
    return Scaffold(
      backgroundColor: AppColors.warmBg,
      appBar: AppBar(
        backgroundColor: AppColors.warmBg,
        automaticallyImplyLeading: false,
        title: const Text('Akun'),
        actions: [
          IconButton(
            tooltip: 'Notifikasi',
            onPressed: () => context.push(CustomerRoutes.notifications),
            icon: const Icon(Icons.notifications_outlined),
          ),
          IconButton(
            tooltip: 'Muat ulang akun',
            onPressed: _loading || _saving ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      bottomNavigationBar: CustomerBottomNav(
        currentRoute: CustomerRoutes.account,
        onSelectRoute: (route) => context.go(route),
      ),
      body: StitchCanvasBackground(
        child: RefreshIndicator(
          color: AppColors.navyPrimary,
          onRefresh: _load,
          child: _loading && _profile == null
              ? ListView(
                  padding: const EdgeInsets.all(AppSpacing.pageMargin),
                  children: const [
                    LoadingStateView(message: 'Memuat profil akun...'),
                  ],
                )
              : ListView(
                  padding: const EdgeInsets.all(AppSpacing.pageMargin),
                  children: [
                    if (_loading || _saving) const LinearProgressIndicator(),
                    if (_error != null) ...[
                      ErrorStateView(
                        title: 'Akun belum termuat',
                        message: _error!,
                        onRetry: _load,
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    AppCard(
                      elevated: true,
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: const BoxDecoration(
                              color: AppColors.navyPrimary,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              _initialsFromName(name),
                              style: AppTypography.titleLg.copyWith(
                                color: AppColors.onPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(name, style: AppTypography.titleLg),
                                const SizedBox(height: 2),
                                Text(
                                  identity,
                                  style: AppTypography.monoTabular.copyWith(
                                    fontSize: 12,
                                    color: AppColors.charcoalMuted,
                                  ),
                                ),
                                if (awardTitle != null &&
                                    awardTitle.isNotEmpty) ...[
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
                          const StatusBadge(
                            label: 'Aktif',
                            icon: Icons.check_circle_outline,
                            tone: StatusTone.success,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          AppIconButton(
                            icon: Icons.edit_outlined,
                            semanticLabel: 'Ubah nama',
                            onPressed: _saving ? null : _editName,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _buildWalletCard(),
                    const SizedBox(height: AppSpacing.lg),
                    AppCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          _menuTile(
                            icon: Icons.payments_outlined,
                            iconBg: AppColors.navySoft,
                            iconColor: AppColors.navyPrimary,
                            title: 'Metode Pembayaran',
                            subtitle: 'QRIS, E-Wallet simulasi, dan Tunai',
                            onTap: () => showDialog<void>(
                              context: context,
                              builder: (dialogContext) => AlertDialog(
                                backgroundColor: AppColors.warmSurface,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: AppRadius.dialogBorder,
                                ),
                                title: const Text('Metode Pembayaran'),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Metode berikut aktif untuk Ojek, Mobil, Makanan, dan Kirim. Pilih pada layar konfirmasi saat membuat pesanan; pembayaran dimulai setelah layanan selesai.',
                                      style: AppTypography.bodySmall.copyWith(
                                        color: AppColors.charcoalMuted,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    const Text('QRIS melalui Midtrans (sandbox)'),
                                    const SizedBox(height: AppSpacing.xs),
                                    const Text('QRIS simulasi (mock lokal)'),
                                    const SizedBox(height: AppSpacing.xs),
                                    const Text('E-Wallet simulasi'),
                                    const SizedBox(height: AppSpacing.xs),
                                    const Text('Tunai'),
                                  ],
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(dialogContext),
                                    child: const Text('Tutup'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Divider(height: 1, color: AppColors.warmBorder),
                          _menuTile(
                            icon: Icons.support_agent,
                            iconBg: AppColors.accentTint,
                            iconColor: AppColors.accentOnTint,
                            title: 'Bantuan & Laporkan Masalah',
                            subtitle: 'Pusat dukungan pelanggan',
                            onTap: () => context.push(CustomerRoutes.help),
                          ),
                          const Divider(height: 1, color: AppColors.warmBorder),
                          _menuTile(
                            icon: Icons.notifications_outlined,
                            iconBg: AppColors.navySoft,
                            iconColor: AppColors.navyPrimary,
                            title: 'Notifikasi',
                            subtitle: 'Pembaruan status pesanan',
                            onTap: () =>
                                context.push(CustomerRoutes.notifications),
                          ),
                          const Divider(height: 1, color: AppColors.warmBorder),
                          _menuTile(
                            icon: Icons.bookmarks_outlined,
                            iconBg: AppColors.infoBg,
                            iconColor: AppColors.info,
                            title: 'Alamat Tersimpan & Favorit',
                            subtitle: _addresses.isEmpty
                                ? 'Belum ada alamat tersimpan'
                                : '${_addresses.length} alamat tersimpan',
                            trailingIcon: _addressesExpanded
                                ? Icons.expand_less
                                : Icons.expand_more,
                            onTap: () => setState(
                              () => _addressesExpanded = !_addressesExpanded,
                            ),
                          ),
                          if (_addressesExpanded)
                            Container(
                              width: double.infinity,
                              color: AppColors.warmWell,
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (!_loading &&
                                      _error == null &&
                                      _addresses.isEmpty)
                                    const Text(
                                      'Belum ada alamat tersimpan. Tambahkan alamat untuk dipakai saat memesan.',
                                      style: AppTypography.bodySmall,
                                    ),
                                  for (final address in _addresses) ...[
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: RichText(
                                            text: TextSpan(
                                              style: AppTypography.bodySmall
                                                  .copyWith(
                                                    color:
                                                        AppColors.charcoalMuted,
                                                  ),
                                              children: [
                                                TextSpan(
                                                  text:
                                                      '${address['label'] ?? 'Alamat'}: ',
                                                  style: AppTypography.bodySmall
                                                      .copyWith(
                                                        color:
                                                            AppColors.charcoal,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                ),
                                                TextSpan(
                                                  text:
                                                      '${address['addressLine'] ?? ''}${_coordinate(address['latitude'])}${_coordinate(address['longitude'])}',
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.sm),
                                        Text(
                                          address['isFavorite'] == true
                                              ? 'Favorit'
                                              : 'Alamat',
                                          style: AppTypography.labelMd.copyWith(
                                            color: address['isFavorite'] == true
                                                ? AppColors.accent
                                                : AppColors.navyPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (address != _addresses.last)
                                      const SizedBox(height: AppSpacing.sm),
                                  ],
                                  const SizedBox(height: AppSpacing.md),
                                  AppSecondaryButton(
                                    label: 'Tambah alamat',
                                    icon: Icons.add_location_alt_outlined,
                                    onPressed: _saving ? null : _addAddress,
                                  ),
                                ],
                              ),
                            ),
                          const Divider(height: 1, color: AppColors.warmBorder),
                          _menuTile(
                            icon: Icons.description_outlined,
                            iconBg: AppColors.navySoft,
                            iconColor: AppColors.navyPrimary,
                            title: 'Syarat & Kebijakan Privasi',
                            subtitle: 'Ketentuan penggunaan layanan',
                            onTap: () => showLegalDocumentsSheet(context),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.section),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await CustomerSessionScope.logout(context);
                        if (context.mounted) context.go(CustomerRoutes.login);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        backgroundColor: AppColors.warmSurface,
                        side: const BorderSide(color: AppColors.error),
                        minimumSize: const Size(double.infinity, 48),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadius.pillBorder,
                        ),
                      ),
                      icon: const Icon(Icons.logout),
                      label: const Text('Keluar dari Akun'),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildWalletCard() {
    final transactions = _wallet['transactions'] is List
        ? (_wallet['transactions'] as List)
              .whereType<Map<String, Object?>>()
              .take(4)
              .toList()
        : const <Map<String, Object?>>[];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                color: AppColors.navyPrimary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text('Dompet simulasi', style: AppTypography.titleMd),
              ),
              Text(
                _rupiah(_wallet['balance']),
                style: AppTypography.headlineSm.copyWith(
                  color: AppColors.navyPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Saldo simulasi; belum dapat digunakan untuk membayar pesanan.',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.charcoalMuted,
            ),
          ),
          if (transactions.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            const Divider(height: 1, color: AppColors.warmBorder),
            for (final transaction in transactions)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: Icon(
                  transaction['type'] == 'PAYMENT'
                      ? Icons.south_west
                      : Icons.north_east,
                  color: transaction['type'] == 'PAYMENT'
                      ? AppColors.charcoalMuted
                      : AppColors.success,
                  size: 19,
                ),
                title: Text(switch (transaction['type']) {
                  'PAYMENT' => 'Pembayaran pesanan',
                  'REFUND' => 'Pengembalian saldo',
                  _ => 'Isi saldo',
                }),
                subtitle: Text(_walletDate(transaction['createdAt'])),
                trailing: Text(
                  '${transaction['type'] == 'PAYMENT' ? '−' : '+'}${_rupiah(transaction['amount'])}',
                  style: AppTypography.bodyMd.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _menuTile({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    IconData trailingIcon = Icons.chevron_right,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: const BorderRadius.all(
                  Radius.circular(AppRadius.sm),
                ),
              ),
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.titleMd),
                  const SizedBox(height: 2),
                  Text(subtitle, style: AppTypography.bodySmall),
                ],
              ),
            ),
            Icon(trailingIcon, size: 20, color: AppColors.charcoalMuted),
          ],
        ),
      ),
    );
  }
}
