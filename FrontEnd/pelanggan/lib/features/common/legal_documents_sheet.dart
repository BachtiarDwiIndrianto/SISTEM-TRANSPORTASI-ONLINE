import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_buttons.dart';

enum LegalDocumentTab { terms, privacy }

Future<void> showLegalDocumentsSheet(
  BuildContext context, {
  LegalDocumentTab initialTab = LegalDocumentTab.terms,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.warmSurface,
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetBorder),
    builder: (sheetContext) => _LegalDocumentsSheet(initialTab: initialTab),
  );
}

class _LegalDocumentsSheet extends StatefulWidget {
  const _LegalDocumentsSheet({required this.initialTab});

  final LegalDocumentTab initialTab;

  @override
  State<_LegalDocumentsSheet> createState() => _LegalDocumentsSheetState();
}

class _LegalDocumentsSheetState extends State<_LegalDocumentsSheet> {
  late LegalDocumentTab _tab = widget.initialTab;

  @override
  Widget build(BuildContext context) {
    final isTerms = _tab == LegalDocumentTab.terms;
    return SafeArea(
      top: false,
      child: DraggableScrollableSheet(
        initialChildSize: 0.72,
        minChildSize: 0.48,
        maxChildSize: 0.92,
        expand: false,
        builder: (context, scrollController) => Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            AppSpacing.md,
            AppSpacing.pageMargin,
            AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.warmBorder,
                    borderRadius: AppRadius.pillBorder,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Syarat & Kebijakan Privasi',
                      style: AppTypography.headlineSm,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Tutup',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Syarat & Ketentuan'),
                      selected: isTerms,
                      onSelected: (_) =>
                          setState(() => _tab = LegalDocumentTab.terms),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Kebijakan Privasi'),
                      selected: !isTerms,
                      onSelected: (_) =>
                          setState(() => _tab = LegalDocumentTab.privacy),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  children: isTerms
                      ? const [
                          _LegalSection(
                            title: '1. Ruang Lingkup Layanan',
                            body:
                                'Aplikasi Pelanggan OJEK ONLINE menyediakan akses pemesanan perjalanan Ojek dan Mobil, serta pratinjau alur Makanan dan Kirim Barang sesuai kesiapan operasional backend.',
                          ),
                          _LegalSection(
                            title: '2. Akun & Verifikasi OTP',
                            body:
                                'Pelanggan wajib menggunakan identitas nomor HP atau email yang valid dan menjaga kerahasiaan kode OTP serta kata sandi akun.',
                          ),
                          _LegalSection(
                            title: '3. Tarif & Pembayaran',
                            body:
                                'Perkiraan dan rincian tarif resmi dihitung oleh server sebelum pemesanan dikonfirmasi. Metode pembayaran tunai dicatat setelah perjalanan selesai.',
                          ),
                          _LegalSection(
                            title: '4. Keselamatan & Bantuan',
                            body:
                                'Tombol SOS mengirimkan peringatan bantuan ke tim operasional internal dan tidak terhubung otomatis ke layanan darurat eksternal.',
                          ),
                        ]
                      : const [
                          _LegalSection(
                            title: '1. Data yang Dikumpulkan',
                            body:
                                'Kami menyimpan nama, nomor HP atau email, alamat tersimpan, dan riwayat pesanan untuk memproses perjalanan serta dukungan pelanggan.',
                          ),
                          _LegalSection(
                            title: '2. Penggunaan Lokasi',
                            body:
                                'Akses lokasi hanya digunakan saat aplikasi dibuka untuk membantu menentukan titik jemput dan menampilkan posisi Driver selama pesanan aktif.',
                          ),
                          _LegalSection(
                            title: '3. Berbagi Lokasi Perjalanan',
                            body:
                                'Tautan berbagi lokasi perjalanan bersifat sementara dan hanya dibagikan atas tindakan eksplisit pengguna.',
                          ),
                          _LegalSection(
                            title: '4. Keamanan Sesi',
                            body:
                                'Token sesi disimpan di penyimpanan aman perangkat dan dicabut otomatis saat Anda keluar dari akun atau melakukan pemulihan kata sandi.',
                          ),
                        ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppPrimaryButton(
                label: 'Saya Mengerti',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegalSection extends StatelessWidget {
  const _LegalSection({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.titleSm),
          const SizedBox(height: AppSpacing.xs),
          Text(
            body,
            style: AppTypography.bodyMd.copyWith(color: AppColors.charcoalMuted),
          ),
        ],
      ),
    );
  }
}
