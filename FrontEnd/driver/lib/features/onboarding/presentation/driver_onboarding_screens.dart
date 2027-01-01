import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';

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

  Future<bool> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return false;
    _formKey.currentState!.save();
    final driver = DriverScope.of(context);
    if (driver.hasBackendSession) {
      final err = await driver.updateProfileBackend(name: _name);
      if (!mounted) return false;
      if (err != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(err)));
        return false;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            driver.isLocalSimulation
                ? 'Profil diperbarui di backend lokal.'
                : 'Profil berhasil diperbarui di server.',
          ),
        ),
      );
      return true;
    }
    return driver.updateDemoProfile(name: _name);
  }

  Future<void> _submitDocumentDialog(String docType) async {
    final driver = DriverScope.of(context);
    if (driver.isLocalSimulation) {
      final error = await driver.submitFixtureDocumentBackend(
        documentType: docType,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error ?? 'Berkas contoh $docType dikirim untuk ditinjau.',
          ),
        ),
      );
      return;
    }
    final selectedFiles = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (selectedFiles.isEmpty || !mounted) return;
    final file = selectedFiles.first;
    final fileSize = await file.length();
    if (!mounted || fileSize == null) return;
    final fileBytes = await file.readAsBytes();
    if (!mounted) return;
    if (fileBytes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Berkas tidak dapat dibaca. Pilih berkas lain.'),
        ),
      );
      return;
    }
    if (fileSize > 5 * 1024 * 1024) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ukuran berkas maksimal 5 MB.')),
      );
      return;
    }
    if (!mounted) return;
    final err = await DriverScope.of(context).submitDocumentBackend(
      documentType: docType,
      fileBytes: fileBytes,
      mimeType: switch (file.extension?.toLowerCase()) {
        'jpg' || 'jpeg' => 'image/jpeg',
        'png' => 'image/png',
        'pdf' => 'application/pdf',
        _ => '',
      },
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(err ?? 'Dokumen $docType dikirim untuk verifikasi.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final driver = DriverScope.of(context);
    final profile = driver.profile;
    final isBackend = driver.hasBackendSession;
    if (profile == null) {
      return DriverScreenShell(
        title: 'Profil & Dokumen',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ErrorStateView(
              title: 'Profil belum tersedia',
              message: 'Masuk terlebih dahulu untuk melihat profil Anda.',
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
      subtitle: driver.isLocalSimulation
          ? 'Kirim berkas contoh lokal untuk meninjau alur pemeriksaan dokumen.'
          : isBackend
          ? 'Kelola profil dan unggah dokumen identitas mitra Anda.'
          : 'Data profil dan status dokumen ini hanya simulasi lokal.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (driver.isLocalSimulation) ...[
              const GatedNoticeBanner(
                gateId: 'TD-27',
                title: 'Berkas contoh lokal',
                description: 'Tombol dokumen membuat fixture teks di backend. Jangan pilih atau kirim KTP, SIM, atau STNK sungguhan.',
              ),
              const SizedBox(height: AppSpacing.md),
            ] else if (!isBackend) ...[
              const GatedNoticeBanner(
                gateId: 'DEMO-LOCAL',
                title: 'Unggah dokumen tidak tersedia di mode demo',
                description: 'Masuk dengan sesi backend untuk mengunggah berkas privat ke proses verifikasi.',
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            TextFormField(
              key: const Key('driver_onboarding_name'),
              initialValue: profile.name,
              decoration: InputDecoration(
                labelText: isBackend ? 'Nama lengkap' : 'Nama fiktif DEMO',
                helperText: driver.isLocalSimulation
                    ? 'Disimpan di backend lokal selama proses berjalan.'
                    : isBackend
                    ? 'Disimpan ke tabel users di Supabase.'
                    : 'Gunakan nama contoh, bukan data identitas asli.',
              ),
              validator: (value) => value == null || value.trim().length < 2
                  ? 'Masukkan nama minimal 2 karakter.'
                  : null,
              onSaved: (value) => _name = value?.trim() ?? '',
            ),
            const SizedBox(height: AppSpacing.sm),
            DriverInfoCard(
              title: 'Kontak',
              value: isBackend
                  ? [
                      if (profile.phone.isNotEmpty) profile.phone,
                      if (profile.email.isNotEmpty) profile.email,
                    ].join(' | ')
                  : 'Tidak dikumpulkan pada DEMO',
              icon: Icons.contact_mail_outlined,
            ),
            const SizedBox(height: AppSpacing.lg),
            DriverSection(
              title: isBackend ? 'Dokumen mitra' : 'Status dokumen lokal',
              child: Text(
                driver.isLocalSimulation
                    ? 'Kirim fixture berlabel untuk KTP, SIM, dan STNK. Admin hanya melihat berkas contoh yang dibuat backend.'
                    : isBackend
                    ? 'Unggah foto atau PDF KTP, SIM, dan STNK. Berkas disimpan privat dan hanya tersedia bagi Admin verifikasi.'
                    : 'Pilih status contoh. Tidak ada unggahan atau pemeriksaan dokumen.',
                style: AppTypography.bodySmall,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final entry in driver.documents.entries) ...[
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(entry.key, style: AppTypography.titleMd),
                        ),
                        if (isBackend)
                          StatusBadge(
                            label: entry.value.labelFor(isDemo: false),
                            icon: entry.value == DriverDocumentStatus.approved
                                ? Icons.verified_outlined
                                : Icons.description_outlined,
                            tone: entry.value == DriverDocumentStatus.approved
                                ? StatusTone.success
                                : entry.value ==
                                      DriverDocumentStatus.changesRequested
                                ? StatusTone.error
                                : StatusTone.info,
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    if (isBackend) ...[
                      if (driver.documentNotes[entry.key] != null &&
                          driver.documentNotes[entry.key]!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                          child: Text(
                            'Catatan: ${driver.documentNotes[entry.key]}',
                            style: AppTypography.bodySmall,
                          ),
                        ),
                      AppSecondaryButton(
                        key: Key('driver_document_upload_${entry.key}'),
                        label: entry.value == DriverDocumentStatus.incomplete
                            ? 'Pilih & kirim berkas ${entry.key}'
                            : 'Ganti berkas ${entry.key}',
                        icon: Icons.upload_file_outlined,
                        onPressed: driver.isBusy
                            ? null
                            : () => _submitDocumentDialog(entry.key),
                      ),
                    ] else
                      DropdownButtonFormField<DriverDocumentStatus>(
                        key: Key('driver_document_status_${entry.key}'),
                        initialValue: entry.value,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Status DEMO',
                        ),
                        items: DriverDocumentStatus.values
                            .where(
                              (status) =>
                                  status != DriverDocumentStatus.approved,
                            )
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
              label: isBackend ? 'Simpan Profil' : 'Simpan Profil DEMO',
              onPressed: driver.isBusy ? null : () => _saveProfile(),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppPrimaryButton(
              key: const Key('driver_documents_continue'),
              label: isBackend
                  ? 'Lanjut ke Kendaraan'
                  : 'Lanjut ke Kendaraan DEMO',
              icon: Icons.arrow_forward,
              isLoading: driver.isBusy,
              onPressed: (isBackend || driver.documentsSubmitted)
                  ? () async {
                      if (await _saveProfile() && context.mounted) {
                        context.push(DriverRoutes.vehicles);
                      }
                    }
                  : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            if (!isBackend &&
                driver.documents.values.any(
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
  final _model = TextEditingController();
  final _plate = TextEditingController();
  final _stnk = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  DriverService _service = DriverService.ojek;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final driver = DriverScope.of(context);
      if (!driver.hasBackendSession && _model.text.isEmpty) {
        _model.text = 'Motor Demo';
        _plate.text = 'B DEMO 01';
      }
    });
  }

  @override
  void dispose() {
    _model.dispose();
    _plate.dispose();
    _stnk.dispose();
    super.dispose();
  }

  void _selectService(DriverService? service) {
    if (service == null) return;
    setState(() {
      _service = service;
      if (!DriverScope.of(context).hasBackendSession) {
        _model.text = service == DriverService.ojek
            ? 'Motor Demo'
            : 'Mobil Demo';
        _plate.text = service == DriverService.ojek ? 'B DEMO 01' : 'B DEMO 02';
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final driver = DriverScope.of(context);
    if (driver.hasBackendSession) {
      final err = await driver.saveVehicleBackend(
        brandModel: _model.text,
        plateNumber: _plate.text,
        stnkNumber: _stnk.text,
        type: _service,
      );
      if (!mounted) return;
      if (err != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(err)));
        return;
      }
      _model.clear();
      _plate.clear();
      _stnk.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kendaraan berhasil disimpan ke Supabase.'),
        ),
      );
      context.push(DriverRoutes.verificationStatus);
      return;
    }

    final saved = driver.saveVehicle(
      brandModel: _model.text,
      plateNumber: _plate.text,
      type: _service,
    );
    if (saved) context.push(DriverRoutes.verificationStatus);
  }

  @override
  Widget build(BuildContext context) {
    final driver = DriverScope.of(context);
    final isBackend = driver.hasBackendSession;
    return DriverScreenShell(
      title: 'Data Kendaraan',
      subtitle: isBackend
          ? 'Daftarkan kendaraan operasional yang terhubung ke akun Anda.'
          : 'Pilih kendaraan untuk skenario DEMO lokal.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final vehicle in driver.vehicles) ...[
            DriverInfoCard(
              title: isBackend
                  ? 'Kendaraan terdaftar (${vehicle.type.label})'
                  : 'Kendaraan sesi DEMO',
              value:
                  '${vehicle.brandModel} · ${vehicle.plateNumber}${vehicle.stnkNumber.isNotEmpty ? ' · STNK ${vehicle.stnkNumber}' : ''}',
              icon: Icons.directions_car_outlined,
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (!isBackend) ...[
            const GatedNoticeBanner(
              gateId: 'TD-36',
              title: 'Eligibility kendaraan server belum aktif',
              description: 'Pilihan ini hanya lokal. Tidak ada verifikasi, approval, atau pencocokan layanan dari server.',
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<DriverService>(
                  key: const Key('driver_vehicle_type'),
                  initialValue: _service,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: isBackend
                        ? 'Jenis layanan kendaraan'
                        : 'Jenis kendaraan DEMO',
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
                  decoration: InputDecoration(
                    labelText: isBackend
                        ? 'Merek & model kendaraan'
                        : 'Keterangan kendaraan fiktif',
                    hintText: isBackend ? 'Contoh: Honda Beat Street' : null,
                  ),
                  validator: (value) => value == null || value.trim().length < 2
                      ? 'Isi keterangan kendaraan minimal 2 karakter.'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  key: const Key('driver_vehicle_plate'),
                  controller: _plate,
                  decoration: InputDecoration(
                    labelText: isBackend
                        ? 'Nomor polisi'
                        : 'Kode kendaraan fiktif',
                    hintText: isBackend ? 'Contoh: B 4512 KJM' : null,
                  ),
                  validator: (value) => value == null || value.trim().length < 4
                      ? 'Isi nomor polisi minimal 4 karakter.'
                      : null,
                ),
                if (isBackend) ...[
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    key: const Key('driver_vehicle_stnk'),
                    controller: _stnk,
                    decoration: const InputDecoration(
                      labelText: 'Nomor STNK',
                      hintText: 'Contoh: STNK-123456',
                    ),
                    validator: (value) =>
                        value == null || value.trim().length < 4
                        ? 'Isi nomor STNK minimal 4 karakter.'
                        : null,
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                AppPrimaryButton(
                  key: const Key('driver_vehicle_save'),
                  label: isBackend
                      ? 'Simpan Kendaraan'
                      : 'Simpan Kendaraan DEMO',
                  icon: Icons.save_outlined,
                  isLoading: driver.isBusy,
                  onPressed: (isBackend || driver.documentsSubmitted)
                      ? _save
                      : null,
                ),
              ],
            ),
          ),
          if (!isBackend && !driver.documentsSubmitted) ...[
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
    final isBackend = driver.hasBackendSession;
    final status = driver.verificationStatus;
    final nextRoute = !driver.documentsSubmitted
        ? DriverRoutes.profileDocuments
        : driver.activeVehicle == null
        ? DriverRoutes.vehicles
        : DriverRoutes.home;
    final nextLabel = nextRoute == DriverRoutes.profileDocuments
        ? (isBackend
              ? 'Lengkapi profil & dokumen'
              : 'Lengkapi profil & dokumen DEMO')
        : nextRoute == DriverRoutes.vehicles
        ? (isBackend ? 'Tambah kendaraan' : 'Pilih kendaraan DEMO')
        : (isBackend ? 'Buka beranda Driver' : 'Buka dashboard DEMO');

    return DriverScreenShell(
      title: 'Status Verifikasi',
      subtitle: isBackend
          ? 'Status verifikasi mitra langsung dari database Supabase.'
          : 'Status ini hanya simulasi dan tidak diperiksa Admin atau server.',
      actions: [
        if (isBackend)
          IconButton(
            tooltip: 'Muat ulang status',
            onPressed: driver.isSyncing
                ? null
                : () => driver.refreshBackendDashboard(),
            icon: const Icon(Icons.refresh),
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusBadge(
                  label: status.labelFor(isDemo: !isBackend),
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
                Text(_statusDescription(status, isBackend: isBackend)),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          for (final entry in driver.documents.entries)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(_documentIcon(entry.value)),
              title: Text(entry.key),
              subtitle: Text(entry.value.labelFor(isDemo: !isBackend)),
            ),
          const SizedBox(height: AppSpacing.md),
          DriverInfoCard(
            title: isBackend ? 'Kendaraan terdaftar' : 'Kendaraan DEMO',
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
            child: Text(
              isBackend ? 'Lihat beranda Driver' : 'Lihat dashboard DEMO',
            ),
          ),
        ],
      ),
    );
  }

  String _statusDescription(
    DriverVerificationStatus status, {
    required bool isBackend,
  }) {
    if (isBackend) {
      return switch (status) {
        DriverVerificationStatus.notSubmitted =>
          'Lengkapi dokumen dan kendaraan Anda agar dapat diverifikasi admin.',
        DriverVerificationStatus.pending => 'Akun dan dokumen Anda sedang menunggu tinjauan admin sebelum dapat berstatus ONLINE.',
        DriverVerificationStatus.approved => 'Akun mitra Anda sudah disetujui. Anda dapat mengaktifkan mode ONLINE dan menerima pesanan.',
        DriverVerificationStatus.rejected => 'Terdapat dokumen yang perlu diperbaiki. Perbarui dokumen Anda lalu tunggu verifikasi ulang.',
      };
    }
    return switch (status) {
      DriverVerificationStatus.notSubmitted => 'Lengkapi checklist profil dan kendaraan. Perubahan hanya berlaku di sesi ini.',
      DriverVerificationStatus.pending => 'Status menunggu adalah contoh lokal; tidak ada proses review yang berjalan.',
      DriverVerificationStatus.approved => 'Akun siap pakai DEMO. Status ini bukan persetujuan atau verifikasi resmi.',
      DriverVerificationStatus.rejected => 'Ada dokumen DEMO berstatus perlu perbaikan. Tidak ada dokumen nyata yang diperiksa.',
    };
  }

  IconData _documentIcon(DriverDocumentStatus status) => switch (status) {
    DriverDocumentStatus.incomplete => Icons.radio_button_unchecked,
    DriverDocumentStatus.pending => Icons.hourglass_top,
    DriverDocumentStatus.approved => Icons.verified_outlined,
    DriverDocumentStatus.changesRequested => Icons.error_outline,
  };
}
