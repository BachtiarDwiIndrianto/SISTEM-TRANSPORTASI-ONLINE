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
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _lengthController = TextEditingController();
  final TextEditingController _widthController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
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
    _weightController.text = delivery.draft.weightKg;
    _lengthController.text = delivery.draft.lengthCm;
    _widthController.text = delivery.draft.widthCm;
    _heightController.text = delivery.draft.heightCm;
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _destinationController.dispose();
    _recipientController.dispose();
    _phoneController.dispose();
    _packageController.dispose();
    _weightController.dispose();
    _lengthController.dispose();
    _widthController.dispose();
    _heightController.dispose();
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
    final checkoutHeld = delivery.checkoutHeld;

    return FlowScreenShell(
      spec: CustomerRoutes.inventory[20],
      headline: 'Detail Barang',
      subtitle: checkoutHeld
          ? 'Lengkapi data draft pengiriman. Draft belum dikirim sampai tarif disetujui.'
          : 'Isi titik jemput, tujuan, penerima, kontak, dan detail barang untuk simulasi lokal.',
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
            hintText: checkoutHeld
                ? 'Alamat titik jemput'
                : 'Contoh: Jl. Sudirman No. 1 (Demo)',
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
              delivery.setPickupAddress(
                address.address,
                latitude: address.latitude,
                longitude: address.longitude,
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            key: const Key('delivery_destination_input'),
            label: 'Alamat tujuan',
            controller: _destinationController,
            hintText: checkoutHeld
                ? 'Alamat tujuan'
                : 'Contoh: Jl. Kemang Timur No. 18 (Demo)',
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
              delivery.setDestinationAddress(
                address.address,
                latitude: address.latitude,
                longitude: address.longitude,
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            key: const Key('delivery_recipient_input'),
            label: 'Nama penerima',
            controller: _recipientController,
            hintText: checkoutHeld ? 'Nama penerima' : 'Nama penerima demo',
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
            helperText: checkoutHeld
                ? 'Wajib untuk koordinasi dan bukti serah-terima setelah checkout aktif.'
                : 'Nomor demo; tidak dipakai untuk SMS atau WhatsApp.',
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
            helperText: 'Barang ilegal, berbahaya, uang tunai, hewan hidup, serta barang rapuh/bernilai tinggi tidak diterima.',
            onChanged: (value) {
              setState(() {});
              delivery.setPackageDescription(value);
            },
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            key: const Key('delivery_weight_input'),
            label: 'Berat paket (kg)',
            controller: _weightController,
            hintText: 'Maksimal 5 kg',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            errorText: _error(
              DeliveryValidation.packageWeight,
              _weightController.text,
            ),
            onChanged: (value) {
              setState(() {});
              delivery.setPackageMeasurements(weightKg: value);
            },
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Dimensi paket (cm)', style: AppTypography.titleSm),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            key: const Key('delivery_length_input'),
            label: 'Panjang',
            controller: _lengthController,
            hintText: 'Maksimal 40 cm',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (value) {
              setState(() {});
              delivery.setPackageMeasurements(lengthCm: value);
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            key: const Key('delivery_width_input'),
            label: 'Lebar',
            controller: _widthController,
            hintText: 'Maksimal 30 cm',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (value) {
              setState(() {});
              delivery.setPackageMeasurements(widthCm: value);
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            key: const Key('delivery_height_input'),
            label: 'Tinggi',
            controller: _heightController,
            hintText: 'Maksimal 30 cm',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            errorText: _submitted
                ? DeliveryValidation.packageDimensions(
                    _lengthController.text,
                    _widthController.text,
                    _heightController.text,
                  )
                : null,
            onChanged: (value) {
              setState(() {});
              delivery.setPackageMeasurements(heightCm: value);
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
          FlowNoticeCard(
            icon: Icons.science_outlined,
            title: checkoutHeld ? 'Batas paket pilot' : 'Form demo lokal',
            message: checkoutHeld
                ? 'Maksimal 5 kg dan 40 × 30 × 30 cm. Draft belum dikirim; alamat belum divalidasi ke peta.'
                : 'Tidak ada pencarian alamat, peta, atau GPS. Alamat yang diketik tidak divalidasi ke lokasi nyata.',
          ),
          const SizedBox(height: AppSpacing.md),
          if (checkoutHeld)
            Text(
              'Checkout menunggu route provider, pembayaran, dan aturan layanan yang berlaku.',
              style: AppTypography.bodySmall.copyWith(color: AppColors.warning),
            ),
        ],
      ),
    );
  }
}
