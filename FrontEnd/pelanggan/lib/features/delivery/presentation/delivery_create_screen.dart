import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/customer_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../core/widgets/app_states.dart';
import '../../common/flow_screen_shell.dart';
import '../../common/saved_address_picker.dart';
import '../models/delivery_models.dart';
import '../state/delivery_scope.dart';

/// Screen 21: Pelanggan Kirim Detail Barang (CUS-21).
class DeliveryCreateScreen extends StatefulWidget {
  const DeliveryCreateScreen({super.key});

  @override
  State<DeliveryCreateScreen> createState() => _DeliveryCreateScreenState();
}

class _DeliveryCreateScreenState extends State<DeliveryCreateScreen> {
  final TextEditingController _pickupController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();
  final TextEditingController _recipientController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _packageController = TextEditingController();
  bool _initialized = false;
  bool _submitted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final delivery = DeliveryScope.of(context);
    _pickupController.text = delivery.draft.pickupAddress;
    _destinationController.text = delivery.draft.destinationAddress;
    _recipientController.text = delivery.draft.recipientName;
    _phoneController.text = delivery.draft.recipientPhone;
    _packageController.text = delivery.draft.packageDescription;
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _destinationController.dispose();
    _recipientController.dispose();
    _phoneController.dispose();
    _packageController.dispose();
    super.dispose();
  }

  String? _error(String? Function(String) validator, String value) {
    if (value.trim().isEmpty) {
      return _submitted ? validator(value) : null;
    }
    return validator(value);
  }

  bool get _isValid =>
      DeliveryValidation.firstError(DeliveryScope.of(context).draft) == null;

  void _continue() {
    setState(() => _submitted = true);
    if (!_isValid) return;
    context.push(CustomerRoutes.deliveryConfirm);
  }

  @override
  Widget build(BuildContext context) {
    final delivery = DeliveryScope.of(context);

    return FlowScreenShell(
      spec: CustomerRoutes.inventory[20],
      headline: 'Detail Barang',
      subtitle:
          'Isi titik jemput, tujuan, penerima, kontak, dan detail barang. '
          'Semua data hanya untuk simulasi lokal.',
      bottomBar: AppPrimaryButton(
        key: const Key('delivery_create_continue'),
        label: 'Lanjut ke Konfirmasi',
        icon: Icons.arrow_forward,
        onPressed: _continue,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            key: const Key('delivery_pickup_input'),
            label: 'Alamat jemput',
            controller: _pickupController,
            hintText: 'Contoh: Jl. Sudirman No. 1 (Demo)',
            prefixIcon: Icons.my_location,
            errorText: _error(
              DeliveryValidation.pickupAddress,
              _pickupController.text,
            ),
            onChanged: (value) {
              setState(() {});
              delivery.setPickupAddress(value);
            },
          ),
          SavedAddressPicker(
            controlKey: const Key('delivery_saved_pickup_picker'),
            buttonLabel: 'Pilih alamat jemput tersimpan',
            onSelected: (address) {
              setState(() => _pickupController.text = address.address);
              delivery.setPickupAddress(address.address);
            },
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            key: const Key('delivery_destination_input'),
            label: 'Alamat tujuan',
            controller: _destinationController,
            hintText: 'Contoh: Jl. Kemang Timur No. 18 (Demo)',
            prefixIcon: Icons.place_outlined,
            errorText: _error(
              DeliveryValidation.destinationAddress,
              _destinationController.text,
            ),
            onChanged: (value) {
              setState(() {});
              delivery.setDestinationAddress(value);
            },
          ),
          SavedAddressPicker(
            controlKey: const Key('delivery_saved_destination_picker'),
            buttonLabel: 'Pilih alamat tujuan tersimpan',
            onSelected: (address) {
              setState(() => _destinationController.text = address.address);
              delivery.setDestinationAddress(address.address);
            },
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            key: const Key('delivery_recipient_input'),
            label: 'Nama penerima',
            controller: _recipientController,
            hintText: 'Nama penerima demo',
            prefixIcon: Icons.person_outline,
            errorText: _error(
              DeliveryValidation.recipientName,
              _recipientController.text,
            ),
            onChanged: (value) {
              setState(() {});
              delivery.setRecipientName(value);
            },
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            key: const Key('delivery_phone_input'),
            label: 'Nomor kontak penerima',
            controller: _phoneController,
            hintText: 'Contoh: 081234567890',
            prefixIcon: Icons.call_outlined,
            keyboardType: TextInputType.phone,
            errorText: _error(
              DeliveryValidation.recipientPhone,
              _phoneController.text,
            ),
            helperText: 'Nomor demo; tidak dipakai untuk SMS atau WhatsApp.',
            onChanged: (value) {
              setState(() {});
              delivery.setRecipientPhone(value);
            },
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            key: const Key('delivery_package_input'),
            label: 'Detail barang',
            controller: _packageController,
            hintText: 'Contoh: Dokumen dalam amplop cokelat',
            prefixIcon: Icons.inventory_2_outlined,
            errorText: _error(
              DeliveryValidation.packageDescription,
              _packageController.text,
            ),
            helperText:
                'Batas ukuran, berat, dan jenis barang masih NEEDS '
                'CLARIFICATION (CR001-TBD).',
            onChanged: (value) {
              setState(() {});
              delivery.setPackageDescription(value);
            },
          ),
          if (_submitted && !_isValid) ...[
            const SizedBox(height: AppSpacing.md),
            const ErrorStateView(
              title: 'Data kiriman belum lengkap',
              message:
                  'Lengkapi kolom bertanda kesalahan sebelum melanjutkan ke '
                  'konfirmasi demo.',
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          const FlowNoticeCard(
            icon: Icons.science_outlined,
            title: 'Form demo lokal',
            message:
                'Tidak ada pencarian alamat, peta, atau GPS. Alamat yang '
                'diketik tidak divalidasi ke lokasi nyata.',
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Aturan barang, kendaraan, biaya, pembatalan, dan refund belum '
            'ditetapkan (NEEDS CLARIFICATION). Form ini tidak mengarang '
            'kebijakan tersebut.',
            style: AppTypography.bodySmall.copyWith(color: AppColors.warning),
          ),
        ],
      ),
    );
  }
}
