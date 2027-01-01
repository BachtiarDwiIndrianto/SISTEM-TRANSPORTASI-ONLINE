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
import '../../../core/widgets/transport_primitives.dart';
import '../../auth/widgets/brand_mark.dart';
import '../../orders/presentation/order_presentation.dart';

typedef CustomerHomeFetchCall = Future<Map<String, Object?>> Function();
typedef CustomerHomeSaveAddressCall = Future<Map<String, Object?>> Function({
  required String label,
  required String addressLine,
  double? latitude,
  double? longitude,
});

class CustomerBackendScreen extends StatefulWidget {
  const CustomerBackendScreen({
    super.key,
    required this.title,
    this.listServices,
    this.listOrders,
    this.listAddresses,
    this.createAddress,
  });

  final String title;
  final CustomerHomeFetchCall? listServices;
  final CustomerHomeFetchCall? listOrders;
  final CustomerHomeFetchCall? listAddresses;
  final CustomerHomeSaveAddressCall? createAddress;

  @override
  State<CustomerBackendScreen> createState() => _CustomerBackendScreenState();
}

class _CustomerBackendScreenState extends State<CustomerBackendScreen> {
  bool _loading = true;
  bool _savingAddress = false;
  String? _serviceError;
  String? _ordersError;
  Object? _services;
  Object? _orders;
  List<Map<String, Object?>> _savedAddresses = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _serviceError = null;
      _ordersError = null;
    });
    final fetchServices =
        widget.listServices ?? ApiService.instance.orders.listServices;
    final fetchOrders =
        widget.listOrders ??
        () => ApiService.instance.orders.listOrders(limit: 10);
    final shouldFetchAddresses =
        widget.listAddresses != null ||
        (widget.listServices == null && widget.listOrders == null);
    final fetchAddresses =
        widget.listAddresses ?? ApiService.instance.account.listAddresses;

    final results = await Future.wait([
      _fetch(fetchServices),
      _fetch(fetchOrders),
      if (shouldFetchAddresses)
        _fetch(fetchAddresses)
      else
        Future.value((null, null)),
    ]);
    if (!mounted) return;
    setState(() {
      _services = results[0].$1;
      _serviceError = results[0].$2;
      _orders = results[1].$1;
      _ordersError = results[1].$2;
      if (results[2].$1 != null) {
        _savedAddresses = _rowsFrom(results[2].$1);
      }
      _loading = false;
    });
  }

  Future<(Object?, String?)> _fetch(
    Future<Map<String, Object?>> Function() call,
  ) async {
    try {
      return (await call(), null);
    } on ApiException catch (e) {
      return (null, e.message);
    } catch (_) {
      return (null, 'Backend tidak dapat dijangkau.');
    }
  }

  List<Map<String, Object?>> _rowsFrom(Object? payload) {
    if (payload is List) {
      return payload.whereType<Map<String, Object?>>().toList();
    }
    if (payload is Map<String, Object?>) {
      final rows = payload['data'];
      if (rows is List) {
        return rows.whereType<Map<String, Object?>>().toList();
      }
    }
    return const [];
  }

  bool _isActiveStatus(Object? status) {
    final s = status?.toString();
    return s != 'COMPLETED' && s != 'CANCELLED' && s != 'FAILED';
  }

  String _serviceSubtitle(Object? code) => switch (code?.toString()) {
    'OJEK' => 'Cepat & lincah',
    'MOBIL' => 'Nyaman & luas',
    'FOOD' => 'Antar kuliner',
    'DELIVERY' => 'Paket dalam kota',
    _ => 'Layanan resmi',
  };

  String _serviceTargetRoute(Object? code) => switch (code?.toString()) {
    'FOOD' => CustomerRoutes.foodMerchants,
    'DELIVERY' => CustomerRoutes.deliveryCreate,
    final serviceCode =>
      '${CustomerRoutes.rideDestination}?service=${Uri.encodeComponent(serviceCode ?? 'OJEK')}',
  };

  @override
  Widget build(BuildContext context) {
    final session = CustomerSessionScope.of(context);
    final customer = session.effectiveCustomer;
    final serviceRows = _serviceError == null
        ? _rowsFrom(_services)
        : const <Map<String, Object?>>[];
    final orderRows = _rowsFrom(_orders);
    final activeOrders = orderRows
        .where((row) => _isActiveStatus(row['status']))
        .toList(growable: false);
    final hasAnyAvailableService = serviceRows.any(
      (row) => row['isAvailableForNewOrders'] == true,
    );

    return Scaffold(
      backgroundColor: AppColors.warmBg,
      bottomNavigationBar: CustomerBottomNav(
        currentRoute: CustomerRoutes.home,
        onSelectRoute: (route) => context.go(route),
      ),
      body: StitchCanvasBackground(
        child: SafeArea(
          child: RefreshIndicator(
            color: AppColors.navyPrimary,
            onRefresh: _load,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.lg,
                AppSpacing.pageMargin,
                AppSpacing.section,
              ),
              children: [
                _buildStitchHeader(context),
                const SizedBox(height: AppSpacing.lg),
                _buildGreeting(customer.name),
                const SizedBox(height: AppSpacing.lg),
                _buildPickupAndSearchCard(context),
                const SizedBox(height: AppSpacing.lg),
                _buildActiveOrderSection(context, activeOrders, orderRows),
                const SizedBox(height: AppSpacing.section),
                _buildServicesGridSection(context, serviceRows),
                if (!_loading &&
                    _serviceError == null &&
                    serviceRows.isNotEmpty &&
                    !hasAnyAvailableService) ...[
                  const SizedBox(height: AppSpacing.md),
                  const AppCard(
                    backgroundColor: AppColors.warningBg,
                    borderColor: AppColors.accentBright,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: AppColors.warning,
                          size: 20,
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Tarif Ojek dan Mobil masih menunggu persetujuan. Pesanan baru belum dapat dibuat.',
                            style: AppTypography.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.section),
                _buildNavyFeatureBanner(context),
                if (orderRows.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.section),
                  SectionHeader(
                    title: 'Riwayat Terbaru',
                    actionLabel: 'Semua',
                    onAction: () => context.go(CustomerRoutes.activity),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (final row in orderRows.take(3)) ...[
                    _buildOrderCard(context, row, highlightActive: false),
                    if (row != orderRows.take(3).last)
                      const SizedBox(height: AppSpacing.sm),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStitchHeader(BuildContext context) {
    final session = CustomerSessionScope.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const OjekBrandMark(size: 36),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'OJEK ONLINE',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.titleLg.copyWith(
                      color: AppColors.navyPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Text(
                    'Mobilitas Kota',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            _AreaChip(
              key: const Key('home_active_area_chip'),
              label: session.activeAreaLabel,
              onTap: () => _openAreaSelector(context),
            ),
            const SizedBox(width: AppSpacing.xs),
            AppIconButton(
              icon: Icons.help_outline,
              semanticLabel: 'Bantuan dan keluhan',
              onPressed: () => context.push(CustomerRoutes.help),
            ),
            const SizedBox(width: AppSpacing.xs),
            AppIconButton(
              icon: Icons.notifications_outlined,
              semanticLabel: 'Notifikasi pelanggan',
              onPressed: () => context.push(CustomerRoutes.notifications),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _openAreaSelector(BuildContext context) async {
    final session = CustomerSessionScope.of(context);
    final areas = <String>{
      'Senayan',
      'Sudirman',
      'Kemang',
      'Kuningan',
      for (final saved in _savedAddresses)
        if ((saved['label']?.toString().trim() ?? '').isNotEmpty)
          saved['label'].toString().trim(),
    }.toList(growable: false);

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.warmSurface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetBorder),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Pilih Area Aktif', style: AppTypography.headlineSm),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Pilih area cepat atau kelola izin lokasi perangkat untuk menentukan titik jemput.',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.charcoalMuted,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final area in areas)
                    ChoiceChip(
                      label: Text(area),
                      selected: session.activeAreaLabel == area,
                      onSelected: (_) {
                        session.setActiveAreaLabel(area);
                        Navigator.of(sheetContext).pop();
                      },
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              AppPrimaryButton(
                label: 'Atur Izin Lokasi GPS',
                icon: Icons.my_location,
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  context.push(CustomerRoutes.locationPermission);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Map<String, Object?>? _findSavedByLabel(String targetLabel) {
    final lower = targetLabel.toLowerCase();
    for (final row in _savedAddresses) {
      final label = row['label']?.toString().trim().toLowerCase() ?? '';
      if (label == lower) return row;
    }
    return null;
  }

  void _openRideWithSavedOrPrompt(BuildContext context, String label) {
    final saved = _findSavedByLabel(label);
    if (saved == null) {
      _openSavePlaceDialog(context, presetLabel: label);
      return;
    }
    final address = saved['addressLine']?.toString().trim() ?? '';
    final lat = saved['latitude']?.toString();
    final lng = saved['longitude']?.toString();
    final params = <String, String>{
      if (address.isNotEmpty) 'dropoffAddress': address,
      if (lat != null && lat.isNotEmpty) 'dropoffLat': lat,
      if (lng != null && lng.isNotEmpty) 'dropoffLng': lng,
    };
    context.push(
      Uri(
        path: CustomerRoutes.rideDestination,
        queryParameters: params.isEmpty ? null : params,
      ).toString(),
    );
  }

  Future<void> _openSavePlaceDialog(
    BuildContext context, {
    String? presetLabel,
  }) async {
    final labelController = TextEditingController(text: presetLabel ?? '');
    final addressController = TextEditingController();
    final messenger = ScaffoldMessenger.of(context);
    final result = await showDialog<(String, String)>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.warmSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.dialogBorder,
        ),
        title: Text(
          presetLabel == null ? 'Simpan Tempat' : 'Simpan Alamat $presetLabel',
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const Key('home_save_place_label'),
                controller: labelController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Label tempat',
                  hintText: 'Contoh: Rumah atau Kantor',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                key: const Key('home_save_place_address'),
                controller: addressController,
                textCapitalization: TextCapitalization.sentences,
                minLines: 2,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Alamat lengkap',
                  hintText: 'Masukkan nama jalan atau gedung',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            key: const Key('home_save_place_submit'),
            onPressed: () {
              if (labelController.text.trim().isEmpty ||
                  addressController.text.trim().isEmpty) {
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Isi label dan alamat tempat terlebih dahulu.',
                    ),
                  ),
                );
                return;
              }
              Navigator.of(dialogContext).pop((
                labelController.text.trim(),
                addressController.text.trim(),
              ));
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    labelController.dispose();
    addressController.dispose();
    if (result == null || !mounted) return;

    setState(() => _savingAddress = true);
    try {
      final saveCall =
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
      await saveCall(label: result.$1, addressLine: result.$2);
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Tempat "${result.$1}" berhasil disimpan.')),
      );
      await _load();
    } on ApiException catch (error) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan tempat ke server.')),
      );
    } finally {
      if (mounted) setState(() => _savingAddress = false);
    }
  }

  Widget _buildGreeting(String name) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Halo, $name',
          style: AppTypography.headlineLg.copyWith(
            fontSize: 22,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Perjalanan harian lebih terencana dan nyaman.',
          style: AppTypography.bodySmall.copyWith(
            fontSize: 13,
            color: AppColors.charcoalMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildPickupAndSearchCard(BuildContext context) {
    return AppCard(
      elevated: true,
      radius: AppRadius.xl,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: AppColors.navySoft,
                  borderRadius: BorderRadius.all(Radius.circular(AppRadius.sm)),
                ),
                child: const Icon(
                  Icons.my_location,
                  size: 18,
                  color: AppColors.navyPrimary,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Titik jemput',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.charcoalMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Pilih titik jemput & tujuan Anda',
                      style: AppTypography.titleMd,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              TextButton(
                onPressed: () => context.push(CustomerRoutes.rideDestination),
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.navySoft,
                  foregroundColor: AppColors.navyPrimary,
                  minimumSize: const Size(48, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.pillBorder,
                  ),
                ),
                child: Text(
                  'Ubah',
                  style: AppTypography.labelMd.copyWith(
                    color: AppColors.navyPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Material(
            color: AppColors.warmWell,
            borderRadius: AppRadius.pillBorder,
            child: InkWell(
              onTap: () => context.push(CustomerRoutes.rideDestination),
              borderRadius: AppRadius.pillBorder,
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
                decoration: BoxDecoration(
                  borderRadius: AppRadius.pillBorder,
                  border: Border.all(color: AppColors.warmBorder),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search,
                      size: 20,
                      color: AppColors.navyPrimary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Mau ke mana hari ini?',
                        style: AppTypography.bodyMd.copyWith(
                          color: AppColors.charcoalMuted,
                        ),
                      ),
                    ),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: AppColors.accent,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_forward,
                        size: 18,
                        color: AppColors.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              _quickChip(
                key: const Key('home_shortcut_rumah'),
                icon: Icons.home_outlined,
                label: 'Rumah',
                onTap: () => _openRideWithSavedOrPrompt(context, 'Rumah'),
              ),
              _quickChip(
                key: const Key('home_shortcut_kantor'),
                icon: Icons.work_outline,
                label: 'Kantor',
                onTap: () => _openRideWithSavedOrPrompt(context, 'Kantor'),
              ),
              _quickChip(
                key: const Key('home_shortcut_simpan'),
                icon: Icons.add_location_alt_outlined,
                label: _savingAddress ? 'Menyimpan…' : 'Simpan Tempat',
                onTap: _savingAddress
                    ? null
                    : () => _openSavePlaceDialog(context),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1, color: AppColors.warmBorder),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              const Icon(
                Icons.payments_outlined,
                size: 18,
                color: AppColors.navyPrimary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.charcoalMuted,
                    ),
                    children: [
                      const TextSpan(text: 'Metode Pembayaran: '),
                      TextSpan(
                        text: 'Tunai',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.charcoal,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              TextButton(
                onPressed: () => context.go(CustomerRoutes.account),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.navyPrimary,
                  minimumSize: const Size(48, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Lihat'),
                    SizedBox(width: 2),
                    Icon(Icons.chevron_right, size: 16),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _quickChip({
    Key? key,
    required IconData icon,
    required String label,
    required VoidCallback? onTap,
  }) {
    return Material(
      key: key,
      color: AppColors.warmBg,
      borderRadius: AppRadius.pillBorder,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.pillBorder,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: AppRadius.pillBorder,
            border: Border.all(color: AppColors.warmBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: AppColors.navyPrimary),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.charcoal,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveOrderSection(
    BuildContext context,
    List<Map<String, Object?>> activeOrders,
    List<Map<String, Object?>> allOrders,
  ) {
    if (_loading && _orders == null) {
      return const LoadingStateView(message: 'Memeriksa pesanan aktif...');
    }
    if (_ordersError != null) {
      return ErrorStateView(
        title: 'Pesanan belum termuat',
        message: _ordersError!,
        onRetry: _load,
      );
    }
    if (activeOrders.isEmpty) {
      return AppCard(
        radius: AppRadius.xl,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: AppColors.warmWell,
                borderRadius: BorderRadius.all(Radius.circular(AppRadius.sm)),
              ),
              child: const Icon(
                Icons.route_outlined,
                size: 18,
                color: AppColors.charcoalMuted,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                allOrders.isEmpty
                    ? 'Belum ada pesanan. Pilih layanan di bawah untuk memulai.'
                    : 'Belum ada pesanan aktif saat ini.',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.charcoalMuted,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final row in activeOrders) ...[
          _buildOrderCard(context, row, highlightActive: true),
          if (row != activeOrders.last) const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }

  Widget _buildOrderCard(
    BuildContext context,
    Map<String, Object?> row, {
    required bool highlightActive,
  }) {
    final orderId = row['id']?.toString();
    final status = row['status'];
    final serviceCode = row['serviceCode']?.toString() ?? '';
    return AppCard(
      elevated: highlightActive,
      radius: AppRadius.xl,
      borderColor: highlightActive
          ? AppColors.navyPrimary
          : AppColors.warmBorder,
      borderWidth: highlightActive ? 2 : 1,
      onTap: orderId == null
          ? null
          : () => context.push('${CustomerRoutes.activity}/$orderId'),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: highlightActive
                  ? AppColors.navyPrimary
                  : AppColors.navySoft,
              borderRadius: const BorderRadius.all(
                Radius.circular(AppRadius.md),
              ),
            ),
            child: Icon(
              orderServiceIcon(serviceCode),
              color: highlightActive
                  ? AppColors.onPrimary
                  : AppColors.navyPrimary,
              size: 22,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusBadge(
                  label: highlightActive
                      ? 'Pesanan Aktif · ${orderStatusLabel(status)}'
                      : orderStatusLabel(status),
                  icon: Icons.circle,
                  tone: highlightActive
                      ? StatusTone.warning
                      : orderStatusTone(status),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${row['publicId'] ?? 'Pesanan'} · ${orderServiceLabel(serviceCode)}',
                  style: AppTypography.titleMd,
                ),
              ],
            ),
          ),
          if (orderId != null)
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: AppColors.navySoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chevron_right,
                size: 20,
                color: AppColors.navyPrimary,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildServicesGridSection(
    BuildContext context,
    List<Map<String, Object?>> rows,
  ) {
    if (_loading && _services == null) {
      return const LoadingStateView(message: 'Memuat layanan utama...');
    }
    if (rows.isEmpty) {
      if (_serviceError != null) {
        return ErrorStateView(
          title: 'Layanan belum termuat',
          message: _serviceError!,
          onRetry: _load,
        );
      }
      return const EmptyStateView(
        title: 'Belum ada layanan',
        description: 'Daftar layanan belum dikirim oleh server.',
        icon: Icons.directions_car_outlined,
      );
    }

    final pairs = <List<Map<String, Object?>>>[];
    for (var i = 0; i < rows.length; i += 2) {
      pairs.add(rows.sublist(i, (i + 2).clamp(0, rows.length)));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('Layanan Utama', style: AppTypography.headlineSm),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text('${rows.length} layanan', style: AppTypography.bodySmall),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        for (final pair in pairs) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _buildStitchServiceTile(context, pair[0])),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: pair.length > 1
                      ? _buildStitchServiceTile(context, pair[1])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
          if (pair != pairs.last) const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }

  Widget _buildStitchServiceTile(
    BuildContext context,
    Map<String, Object?> row,
  ) {
    final code = row['code']?.toString() ?? '';
    final name = row['name']?.toString() ?? orderServiceLabel(code);
    final available = row['isAvailableForNewOrders'] == true;
    final targetRoute = _serviceTargetRoute(code);

    return AppCard(
      key: Key('service_card_${code.toLowerCase()}'),
      radius: AppRadius.xl,
      padding: const EdgeInsets.all(AppSpacing.md),
      backgroundColor: available ? AppColors.warmSurface : AppColors.warmWell,
      onTap: available ? () => context.push(targetRoute) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              StitchServiceGlyph(serviceCode: code),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleMd,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _serviceSubtitle(code),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          StatusBadge(
            label: available ? 'Tersedia' : 'Belum dibuka',
            icon: available ? Icons.check_circle_outline : Icons.lock_outline,
            tone: available ? StatusTone.success : StatusTone.warning,
          ),
        ],
      ),
    );
  }

  Widget _buildNavyFeatureBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppColors.navyPrimary,
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.xl)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.accentTint,
                    borderRadius: AppRadius.pillBorder,
                  ),
                  child: Text(
                    'Promo Pelanggan',
                    style: AppTypography.labelMd.copyWith(
                      color: AppColors.accentOnTint,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Hemat s.d. Rp 10.000',
                  style: AppTypography.headlineSm.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Untuk perjalanan Ojek & Mobil hari ini.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.navySoft,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                ElevatedButton(
                  key: const Key('home_promo_banner_cta'),
                  onPressed: () => context.push(CustomerRoutes.promos),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.onPrimary,
                    elevation: 0,
                    minimumSize: const Size(120, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppRadius.pillBorder,
                    ),
                  ),
                  child: const Text('Lihat Promo'),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.all(
                Radius.circular(AppRadius.lg),
              ),
              border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
            ),
            child: const Icon(
              Icons.local_offer_outlined,
              size: 36,
              color: AppColors.accentTint,
            ),
          ),
        ],
      ),
    );
  }
}

class _AreaChip extends StatelessWidget {
  const _AreaChip({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.navySoft,
      borderRadius: AppRadius.pillBorder,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.pillBorder,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44, maxWidth: 132),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.location_on,
                size: 16,
                color: AppColors.navyPrimary,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelMd.copyWith(
                    color: AppColors.navyPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
