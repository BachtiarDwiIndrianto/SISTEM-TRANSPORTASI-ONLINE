import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/customer_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_surfaces.dart';
import '../account/state/account_controller.dart';
import '../account/models/account_models.dart';
import '../account/state/account_scope.dart';

class SavedAddressPicker extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final account = CustomerAccountScope.of(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        key:
            controlKey ??
            Key(
              favoriteOnly ? 'favorite_address_picker' : 'saved_address_picker',
            ),
        onPressed: () => _showAddresses(context, account),
        icon: Icon(favoriteOnly ? Icons.star_outline : Icons.bookmark_outline),
        label: Text(buttonLabel),
      ),
    );
  }

  Future<void> _showAddresses(
    BuildContext pickerContext,
    CustomerAccountController account,
  ) async {
    await showModalBottomSheet<void>(
      context: pickerContext,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: AnimatedBuilder(
          animation: account,
          builder: (sheetBuildContext, _) {
            final addresses = account.addresses
                .where((item) => item.address.trim().length >= 5)
                .where((item) => !favoriteOnly || item.isFavorite)
                .toList(growable: false);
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
                      favoriteOnly ? 'Tujuan favorit' : 'Alamat tersimpan',
                      style: Theme.of(sheetBuildContext).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (addresses.isEmpty) ...[
                      AppCard(
                        child: Text(
                          favoriteOnly
                              ? 'Belum ada tujuan favorit.'
                              : 'Belum ada alamat tersimpan.',
                        ),
                      ),
                      TextButton(
                        key: const Key('saved_address_manage_account'),
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                          pickerContext.go(CustomerRoutes.account);
                        },
                        child: const Text('Kelola alamat di Akun'),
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
                            onSelected(item);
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
