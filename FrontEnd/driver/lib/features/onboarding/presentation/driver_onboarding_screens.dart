import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/driver_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_states.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../common/driver_screen_shell.dart';
import '../../driver/models/driver_models.dart';
import '../../driver/state/driver_scope.dart';

class DriverProfileDocumentsScreen extends StatefulWidget {
  const DriverProfileDocumentsScreen({super.key});

  @override
  State<DriverProfileDocumentsScreen> createState() =>
      _DriverProfileDocumentsScreenState();
}

class _DriverProfileDocumentsScreenState
    extends State<DriverProfileDocumentsScreen> {
  final _formKey = GlobalKey<FormState>();
  String _name = '';

  bool _saveProfile() {
    if (!_formKey.currentState!.validate()) return false;
    _formKey.currentState!.save();
    return DriverScope.of(context).updateDemoProfile(name: _name);
  }

  @override
  Widget build(BuildContext context) {
    final driver = DriverScope.of(context);
    final profile = driver.profile;
    if (profile == null) {
      return DriverScreenShell(
        title: 'Profil & Dokumen',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ErrorStateView(
              title: 'Profil DEMO belum tersedia',
              message: 'Selesaikan registrasi dan OTP DEMO untuk melanjutkan.',
            ),
            TextButton(
              onPressed: () => context.go(DriverRoutes.login),
              child: const Text('Kembali ke Masuk'),
            ),
          ],
        ),
      );
    }

    return DriverScreenShell(
      title: 'Profil & Dokumen',
      subtitle: 'Data profil dan status dokumen ini hanya simulasi lokal.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const GatedNoticeBanner(
              gateId: 'TD-27',
              title: 'Penyimpanan dokumen privat belum aktif',
              description: 'Tidak ada foto, nomor dokumen, atau file yang diminta maupun disimpan.',
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              key: const Key('driver_onboarding_name'),
              initialValue: profile.name,
              decoration: const InputDecoration(
                labelText: 'Nama fiktif DEMO',
                helperText: 'Gunakan nama contoh, bukan data identitas asli.',
              ),
              validator: (value) => value == null || value.trim().length < 2
                  ? 'Masukkan nama fiktif minimal 2 karakter.'
                  : null,
              onSaved: (value) => _name = value?.trim() ?? '',
            ),
            const SizedBox(height: AppSpacing.sm),
            const DriverInfoCard(
              title: 'Kontak',
              value: 'Tidak dikumpulkan pada DEMO',
              icon: Icons.contact_mail_outlined,
            ),
            const SizedBox(height: AppSpacing.lg),
            const DriverSection(
              title: 'Status dokumen simulasi',
              child: Text(
                'Pilih status contoh. Tidak ada unggahan atau pemeriksaan dokumen.',
                style: AppTypography.bodySmall,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final entry in driver.documents.entries) ...[
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(entry.key, style: AppTypography.titleMd),
                    const SizedBox(height: AppSpacing.xs),
                    DropdownButtonFormField<DriverDocumentStatus>(
                      key: Key('driver_document_status_${entry.key}'),
                      initialValue: entry.value,
                      decoration: const InputDecoration(
                        labelText: 'Status DEMO',
                      ),
                      items: DriverDocumentStatus.values
                          .map(
                            (status) => DropdownMenuItem(
                              value: status,
                              child: Text(status.label),
                            ),
                          )
                          .toList(),
                      onChanged: (status) {
                        if (status != null) {
                          driver.setDocumentStatusDemo(entry.key, status);
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            AppSecondaryButton(
              key: const Key('driver_profile_save'),
              label: 'Simpan Profil DEMO',
              onPressed: _saveProfile,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppPrimaryButton(
              key: const Key('driver_documents_continue'),
              label: 'Lanjut ke Kendaraan DEMO',
              icon: Icons.arrow_forward,
              onPressed: driver.documentsSubmitted
                  ? () {
                      if (_saveProfile()) context.push(DriverRoutes.vehicles);
                    }
                  : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            if (driver.documents.values.any(
              (status) => status == DriverDocumentStatus.changesRequested,
            ))
              const Text(
                'Ada status perlu perbaikan. Ubah status contoh menjadi menunggu untuk melanjutkan.',
                style: AppTypography.bodySmall,
              ),
          ],
        ),
      ),
    );
  }
}

class DriverVehiclesScreen extends StatefulWidget {
  const DriverVehiclesScreen({super.key});

  @override
  State<DriverVehiclesScreen> createState() => _DriverVehiclesScreenState();
}

class _DriverVehiclesScreenState extends State<DriverVehiclesScreen> {
  final _model = TextEditingController(text: 'Motor Demo');
  final _plate = TextEditingController(text: 'B DEMO 01');
  final _formKey = GlobalKey<FormState>();
  DriverService _service = DriverService.ojek;

  @override
  void dispose() {
    _model.dispose();
    _plate.dispose();
    super.dispose();
  }

  void _selectService(DriverService? service) {
    if (service == null) return;
    setState(() {
      _service = service;
      _model.text = service == DriverService.ojek ? 'Motor Demo' : 'Mobil Demo';
      _plate.text = service == DriverService.ojek ? 'B DEMO 01' : 'B DEMO 02';
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final saved = DriverScope.of(context).saveVehicle(
      brandModel: _model.text,
      plateNumber: _plate.text,
      type: _service,
    );
    if (saved) context.push(DriverRoutes.verificationStatus);
  }

  @override
  Widget build(BuildContext context) {
    final driver = DriverScope.of(context);
    return DriverScreenShell(
      title: 'Data Kendaraan',
      subtitle: 'Pilih kendaraan untuk skenario DEMO lokal.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (driver.activeVehicle case final vehicle?) ...[
            DriverInfoCard(
              title: 'Kendaraan sesi DEMO',
              value:
                  '${vehicle.type.label} · ${vehicle.brandModel} · ${vehicle.plateNumber}',
              icon: Icons.directions_car_outlined,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          const GatedNoticeBanner(
            gateId: 'TD-36',
            title: 'Eligibility kendaraan server belum aktif',
            description: 'Pilihan ini hanya lokal. Tidak ada verifikasi, approval, atau pencocokan layanan dari server.',
          ),
          const SizedBox(height: AppSpacing.md),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<DriverService>(
                  key: const Key('driver_vehicle_type'),
                  initialValue: _service,
                  decoration: const InputDecoration(
                    labelText: 'Jenis kendaraan DEMO',
                  ),
                  items: [DriverService.ojek, DriverService.mobil]
                      .map(
                        (service) => DropdownMenuItem(
                          value: service,
                          child: Text(service.label),
                        ),
                      )
                      .toList(),
                  onChanged: _selectService,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  key: const Key('driver_vehicle_model'),
                  controller: _model,
                  decoration: const InputDecoration(
                    labelText: 'Keterangan kendaraan fiktif',
                  ),
                  validator: (value) => value == null || value.trim().length < 2
                      ? 'Isi keterangan kendaraan DEMO.'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  key: const Key('driver_vehicle_plate'),
                  controller: _plate,
                  decoration: const InputDecoration(
                    labelText: 'Kode kendaraan fiktif',
                  ),
                  validator: (value) => value == null || value.trim().length < 4
                      ? 'Isi kode kendaraan DEMO.'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                AppPrimaryButton(
                  key: const Key('driver_vehicle_save'),
                  label: 'Simpan Kendaraan DEMO',
                  icon: Icons.save_outlined,
                  onPressed: driver.documentsSubmitted ? _save : null,
                ),
              ],
            ),
          ),
          if (!driver.documentsSubmitted) ...[
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Tandai semua status dokumen DEMO sebagai menunggu sebelum melanjutkan.',
              style: AppTypography.bodySmall,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          const Text(
            'Makanan dan Kirim Barang hanya informasi. Kendaraan dan eligibility layanan tersebut belum ditetapkan.',
            style: AppTypography.bodySmall,
          ),
        ],
      ),
    );
  }
}

class DriverVerificationScreen extends StatelessWidget {
  const DriverVerificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final driver = DriverScope.of(context);
    final status = driver.verificationStatus;
    final nextRoute = !driver.documentsSubmitted
        ? DriverRoutes.profileDocuments
        : driver.activeVehicle == null
        ? DriverRoutes.vehicles
        : DriverRoutes.home;
    final nextLabel = nextRoute == DriverRoutes.profileDocuments
        ? 'Lengkapi profil & dokumen DEMO'
        : nextRoute == DriverRoutes.vehicles
        ? 'Pilih kendaraan DEMO'
        : 'Buka dashboard DEMO';

    return DriverScreenShell(
      title: 'Status Verifikasi',
      subtitle:
          'Status ini hanya simulasi dan tidak diperiksa Admin atau server.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusBadge(
                  label: status.label,
                  icon: status == DriverVerificationStatus.approved
                      ? Icons.verified_outlined
                      : status == DriverVerificationStatus.rejected
                      ? Icons.error_outline
                      : Icons.hourglass_top,
                  tone: status == DriverVerificationStatus.approved
                      ? StatusTone.success
                      : status == DriverVerificationStatus.rejected
                      ? StatusTone.error
                      : StatusTone.warning,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(_statusDescription(status)),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          for (final entry in driver.documents.entries)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(_documentIcon(entry.value)),
              title: Text(entry.key),
              subtitle: Text(entry.value.label),
            ),
          const SizedBox(height: AppSpacing.md),
          DriverInfoCard(
            title: 'Kendaraan DEMO',
            value: driver.activeVehicle == null
                ? 'Belum dipilih'
                : '${driver.activeVehicle!.type.label} · ${driver.activeVehicle!.brandModel}',
            icon: Icons.directions_car_outlined,
          ),
          const SizedBox(height: AppSpacing.md),
          AppPrimaryButton(
            key: const Key('driver_verification_next'),
            label: nextLabel,
            onPressed: () => context.go(nextRoute),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: () => context.go(DriverRoutes.home),
            child: const Text('Lihat dashboard DEMO'),
          ),
        ],
      ),
    );
  }

  String _statusDescription(DriverVerificationStatus status) =>
      switch (status) {
        DriverVerificationStatus.notSubmitted => 'Lengkapi checklist profil dan kendaraan. Perubahan hanya berlaku di sesi ini.',
        DriverVerificationStatus.pending => 'Status menunggu adalah contoh lokal; tidak ada proses review yang berjalan.',
        DriverVerificationStatus.approved => 'Akun siap pakai DEMO. Status ini bukan persetujuan atau verifikasi resmi.',
        DriverVerificationStatus.rejected => 'Ada dokumen DEMO berstatus perlu perbaikan. Tidak ada dokumen nyata yang diperiksa.',
      };

  IconData _documentIcon(DriverDocumentStatus status) => switch (status) {
    DriverDocumentStatus.incomplete => Icons.radio_button_unchecked,
    DriverDocumentStatus.pending => Icons.hourglass_top,
    DriverDocumentStatus.changesRequested => Icons.error_outline,
  };
}
