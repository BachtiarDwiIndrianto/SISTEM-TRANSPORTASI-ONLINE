import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/customer_routes.dart';
import '../../core/services/api_service.dart';
import '../../core/state/customer_session_scope.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_surfaces.dart';
import '../../core/network/api_client.dart';
import '../account/state/account_controller.dart';
import '../account/models/account_models.dart';
import '../account/state/account_scope.dart';

class SavedAddressPicker extends StatefulWidget {
  const SavedAddressPicker({
    super.key,
    required this.onSelected,
    this.favoriteOnly = false,
    this.buttonLabel = 'Pilih alamat tersimpan',
    this.controlKey,
  });

  final ValueChanged<SavedAddress> onSelected;
  final bool favoriteOnly;
  final String buttonLabel;
  final Key? controlKey;

  @override
  State<SavedAddressPicker> createState() => _SavedAddressPickerState();
}

class _SavedAddressPickerState extends State<SavedAddressPicker> {
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    final account = CustomerAccountScope.of(context);
    final isBackend = CustomerSessionScope.maybeOf(context)?.hasBackendSession ?? false;
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        key:
            widget.controlKey ??
            Key(
              widget.favoriteOnly ? 'favorite_address_picker' : 'saved_address_picker',
            ),
        onPressed: _loading ? null : () => _showAddresses(context, account, isBackend),
        icon: _loading
            ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : Icon(widget.favoriteOnly ? Icons.star_outline : Icons.bookmark_outline),
        label: Text(_loading ? 'Memuat alamat…' : widget.buttonLabel),
      ),
    );
  }

  Future<void> _showAddresses(
    BuildContext pickerContext,
    CustomerAccountController account,
    bool isBackend,
  ) async {
    if (isBackend) {
      setState(() => _loading = true);
      try {
        final response = await ApiService.instance.account.listAddresses();
        final raw = response['data'];
        final addresses = raw is List
            ? raw.whereType<Map>().map((row) {
                final item = Map<String, Object?>.from(row);
                final lat = _asDouble(item['latitude']);
                final lng = _asDouble(item['longitude']);
                return SavedAddress(
                  id: item['id']?.toString() ?? '',
                  label: item['label']?.toString() ?? 'Alamat',
                  address: item['addressLine']?.toString() ?? '',
                  isFavorite: item['isFavorite'] == true,
                  isDemo: false,
                  latitude: lat,
                  longitude: lng,
                );
              }).where((item) => item.id.isNotEmpty && item.address.trim().length >= 5).toList()
            : <SavedAddress>[];
        if (!mounted || !pickerContext.mounted) return;
        await _showAddressList(pickerContext, addresses.where((item) => item.latitude != null && item.longitude != null).toList());
      } on ApiException catch (error) {
        if (pickerContext.mounted) _showLoadError(pickerContext, error.message, account, isBackend);
      } catch (_) {
        if (pickerContext.mounted) _showLoadError(pickerContext, 'Alamat dari akun tidak dapat dimuat.', account, isBackend);
      } finally {
        if (mounted) setState(() => _loading = false);
      }
      return;
    }
    await _showAddressList(pickerContext, account.addresses
        .where((item) => item.address.trim().length >= 5)
        .where((item) => !widget.favoriteOnly || item.isFavorite)
        .toList(growable: false));
  }

  double? _asDouble(Object? value) => value is num ? value.toDouble() : double.tryParse(value?.toString() ?? '');

  void _showLoadError(BuildContext context, String message, CustomerAccountController account, bool isBackend) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$message Coba muat ulang.'),
        action: SnackBarAction(label: 'Ulangi', onPressed: () => _showAddresses(context, account, isBackend)),
      ),
    );
  }

  Future<void> _showAddressList(BuildContext pickerContext, List<SavedAddress> addresses) async {
    await showModalBottomSheet<void>(
      context: pickerContext,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: AnimatedBuilder(
          animation: CustomerAccountScope.of(pickerContext),
          builder: (sheetBuildContext, _) {
            return ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(sheetBuildContext).height * 0.72,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      widget.favoriteOnly ? 'Tujuan favorit' : 'Alamat tersimpan',
                      style: Theme.of(sheetBuildContext).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (addresses.isEmpty) ...[
                      AppCard(
                        child: Text(
                          'Belum ada alamat tersimpan dengan koordinat. Tambahkan alamat melalui Akun dan isi latitude serta longitude.',
                        ),
                      ),
                      TextButton(
                        key: const Key('saved_address_manage_account'),
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                          pickerContext.go(CustomerRoutes.account);
                        },
                        child: const Text('Buka Akun'),
                      ),
                    ] else ...[
                      for (final item in addresses)
                        ListTile(
                          key: Key('saved_address_option_${item.id}'),
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            item.isFavorite ? Icons.star : Icons.place_outlined,
                          ),
                          title: Text(item.label),
                          subtitle: Text(item.address),
                          onTap: () {
                            Navigator.of(sheetContext).pop();
                            widget.onSelected(item);
                          },
                        ),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
