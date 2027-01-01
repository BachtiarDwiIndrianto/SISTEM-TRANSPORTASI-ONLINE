import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/customer_routes.dart';
import '../../../core/services/api_service.dart';
import '../../../core/state/customer_session_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../account/models/account_models.dart';
import '../../account/state/account_controller.dart';
import '../../account/state/account_scope.dart';
import '../../common/flow_screen_shell.dart';

/// Screen 13: Pelanggan Bantuan & Keluhan (CUS-13).
///
/// Help articles remain informational; complaint records use the backend for
/// authenticated sessions and local state for offline demo sessions.
class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({super.key, this.orderId});

  final String? orderId;

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  late final TextEditingController _message = TextEditingController();
  ComplaintCategory _category = ComplaintCategory.order;
  String? _orderId;
  bool _showValidation = false;
  bool _sessionChecked = false;
  bool _isBackend = false;
  bool _isLoadingComplaints = false;
  bool _isSubmitting = false;
  String? _backendError;
  List<Map<String, Object?>> _backendComplaints = const [];

  @override
  void initState() {
    super.initState();
    _orderId = widget.orderId;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_sessionChecked) return;
    _sessionChecked = true;
    _isBackend =
        CustomerSessionScope.maybeOf(context)?.hasBackendSession ?? false;
    if (_isBackend) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_loadBackendComplaints());
      });
    }
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _loadBackendComplaints() async {
    setState(() => _isLoadingComplaints = true);
    try {
      final rows = await ApiService.instance.support.listComplaints();
      if (!mounted) return;
      setState(() {
        _backendComplaints = rows;
        _backendError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _backendError = error.toString());
    } finally {
      if (mounted) setState(() => _isLoadingComplaints = false);
    }
  }

  Future<void> _submit(CustomerAccountController account) async {
    if (_isBackend) {
      final description = _message.text.trim();
      if (description.length < 5) {
        setState(() {
          _showValidation = true;
          _backendError = 'Isi pengaduan minimal 5 karakter.';
        });
        return;
      }
      setState(() {
        _isSubmitting = true;
        _backendError = null;
      });
      try {
        final response = await ApiService.instance.support.submitComplaint(
          category: _category.id,
          description: description,
          orderId: _orderId,
        );
        if (!mounted) return;
        _message.clear();
        await _loadBackendComplaints();
        if (!mounted) return;
        final id = response['id']?.toString();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              id == null
                  ? 'Pengaduan terkirim.'
                  : 'Pengaduan terkirim · tiket #$id.',
            ),
          ),
        );
      } catch (error) {
        if (!mounted) return;
        setState(() => _backendError = error.toString());
      } finally {
        if (mounted) setState(() => _isSubmitting = false);
      }
      return;
    }
    final success = account.submitComplaint(
      category: _category,
      message: _message.text,
      orderId: _orderId,
    );
    setState(() => _showValidation = !success);
    if (!success) return;
    _message.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Pengaduan demo tercatat dengan status "Diterima (Demo)".',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final account = CustomerAccountScope.of(context);
    final isBackend =
        CustomerSessionScope.maybeOf(context)?.hasBackendSession ?? false;
    final spec = CustomerRoutes.inventory[12];

    return FlowScreenShell(
      spec: spec,
      headline: 'Bantuan & Keluhan',
      subtitle: isBackend
          ? 'Kirim dan pantau tiket bantuan dari akun Anda.'
          : 'Mode demo lokal; tiket tidak dikirim ke tim dukungan.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!isBackend)
            const FlowNoticeCard(
              icon: Icons.science_outlined,
              title: 'Mode DEMO lokal',
              message:
                  'Pengaduan, status penanganan, dan notifikasi pada layar ini '
                  'disimpan hanya di memori aplikasi. Tidak ada tiket yang '
                  'dikirim ke tim dukungan dan tidak ada SLA resmi.',
              tone: StatusTone.warning,
            ),
          const SizedBox(height: AppSpacing.section),
          const SectionHeader(title: 'Bantuan cepat'),
          const SizedBox(height: AppSpacing.sm),
          const _HelpTopic(
            icon: Icons.receipt_long_outlined,
            title: 'Pesanan dan riwayat',
            body:
                'Riwayat pesanan Ojek, Mobil, Makanan, dan Kirim dapat dibuka '
                'dari tab Aktivitas selama aplikasi masih berjalan. Data demo '
                'tidak bertahan setelah aplikasi ditutup.',
          ),
          const _HelpTopic(
            icon: Icons.payments_outlined,
            title: 'Pembayaran',
            body:
                'Pembayaran pada aplikasi ini adalah simulasi lokal. QRIS dan '
                'e-wallet belum terhubung ke gateway atau provider mana pun.',
          ),
          const _HelpTopic(
            icon: Icons.local_shipping_outlined,
            title: 'Kirim barang',
            body:
                'Tarif, aturan barang, dan bukti serah Kirim belum ditetapkan. '
                'Layar Kirim hanya memperagakan alur antarmuka.',
          ),
          const SizedBox(height: AppSpacing.section),
          _buildComplaintForm(account, isBackend),
          const SizedBox(height: AppSpacing.section),
          SectionHeader(
            title: 'Riwayat pengaduan',
            actionLabel: isBackend
                ? 'Muat ulang'
                : (account.complaints.isEmpty ? null : 'Bersihkan isian'),
            onAction: isBackend
                ? _loadBackendComplaints
                : account.complaints.isEmpty
                ? null
                : () {
                    _message.clear();
                    setState(() => _showValidation = false);
                  },
          ),
          const SizedBox(height: AppSpacing.sm),
          if (_backendError != null) ...[
            Text(
              _backendError!,
              style: AppTypography.bodySmall.copyWith(color: AppColors.error),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (isBackend && _isLoadingComplaints)
            const Center(child: CircularProgressIndicator())
          else if (isBackend && _backendComplaints.isEmpty)
            const AppCard(
              backgroundColor: AppColors.warmWell,
              child: Text('Belum ada tiket pengaduan untuk akun ini.'),
            )
          else if (isBackend)
            for (final complaint in _backendComplaints) ...[
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${complaint['category'] ?? 'Pengaduan'} · ${complaint['status'] ?? 'OPEN'}',
                      style: AppTypography.titleSm,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      complaint['description']?.toString() ?? '',
                      style: AppTypography.bodyMd,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Tiket #${complaint['id'] ?? '—'} · ${complaint['createdAt'] ?? ''}',
                      style: AppTypography.bodySmall,
                    ),
                    if ((complaint['resolutionNote']?.toString() ?? '').trim().isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Catatan tindak lanjut',
                        style: AppTypography.titleSm,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        complaint['resolutionNote'].toString(),
                        style: AppTypography.bodyMd,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ]
          else if (account.complaints.isEmpty)
            const AppCard(
              backgroundColor: AppColors.warmWell,
              child: Text(
                'Belum ada pengaduan demo. Formulir di atas hanya mencatat '
                'tiket lokal di perangkat ini.',
              ),
            )
          else
            for (final complaint in account.complaints) ...[
              _ComplaintCard(
                complaint: complaint,
                onAdvance: () => account.advanceComplaint(complaint.id),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          const SizedBox(height: AppSpacing.lg),
          AppSecondaryButton(
            label: 'Kembali',
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(CustomerRoutes.account);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildComplaintForm(
    CustomerAccountController account,
    bool isBackend,
  ) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isBackend ? 'Ajukan pengaduan' : 'Ajukan pengaduan (Demo)',
            style: AppTypography.titleMd,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            isBackend
                ? 'Tiket dikirim ke backend dan dapat ditinjau oleh tim Admin. Waktu penyelesaian belum dijanjikan.'
                : 'Kategori, isi, dan status penanganan di bawah adalah simulasi lokal.',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.charcoalMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Kategori', style: AppTypography.titleSm),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final category in ComplaintCategory.values)
                AppChip(
                  key: Key('complaint_category_${category.id}'),
                  label: category.label,
                  selected: _category == category,
                  onTap: () => setState(() => _category = category),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            key: const Key('complaint_message'),
            label: 'Isi pengaduan',
            controller: _message,
            hintText: isBackend
                ? 'Jelaskan kendala Anda (minimal 5 karakter)'
                : 'Jelaskan kendala demo Anda (minimal 10 karakter)',
            maxLines: 4,
            minLines: 3,
            helperText: _orderId == null
                ? 'Tidak terhubung ke pesanan tertentu'
                : '${isBackend ? 'Terkait pesanan' : 'Terkait pesanan demo'} $_orderId',
            errorText: _showValidation
                ? (account.error ?? _backendError)
                : null,
          ),
          if (_showValidation && _orderId != null) ...[
            const SizedBox(height: AppSpacing.sm),
            TextButton.icon(
              onPressed: () => setState(() => _orderId = null),
              icon: const Icon(Icons.link_off, size: 18),
              label: const Text('Lepas tautan pesanan'),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          AppPrimaryButton(
            key: const Key('complaint_submit'),
            label: _isSubmitting
                ? 'Mengirim…'
                : (isBackend ? 'Kirim pengaduan' : 'Kirim pengaduan demo'),
            icon: Icons.send_outlined,
            isLoading: _isSubmitting,
            onPressed: () => _submit(account),
          ),
        ],
      ),
    );
  }
}

class _HelpTopic extends StatelessWidget {
  const _HelpTopic({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.navyPrimary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.titleSm),
                  const SizedBox(height: 2),
                  Text(
                    body,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.charcoalMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComplaintCard extends StatelessWidget {
  const _ComplaintCard({required this.complaint, required this.onAdvance});

  final CustomerComplaint complaint;
  final VoidCallback onAdvance;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      key: Key('complaint_${complaint.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${complaint.category.label} · ${complaint.id}',
                  style: AppTypography.titleSm,
                ),
              ),
              StatusBadge(
                label: complaint.status.label,
                icon: complaint.status == ComplaintStatus.resolved
                    ? Icons.check_circle_outline
                    : Icons.schedule,
                tone: complaint.status == ComplaintStatus.resolved
                    ? StatusTone.success
                    : StatusTone.warning,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(complaint.message, style: AppTypography.bodyMd),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  complaint.orderId == null
                      ? _formatStamp(complaint.createdAt)
                      : 'Pesanan ${complaint.orderId} · '
                            '${_formatStamp(complaint.createdAt)}',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.charcoalMuted,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Salin ID pengaduan',
                icon: const Icon(Icons.copy_all_outlined, size: 18),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: complaint.id));
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('ID pengaduan demo disalin.')),
                  );
                },
              ),
            ],
          ),
          if (!complaint.status.isTerminal) ...[
            const SizedBox(height: AppSpacing.xs),
            AppTextButton(
              label: 'Simulasikan status berikutnya (Demo)',
              onPressed: onAdvance,
            ),
          ],
        ],
      ),
    );
  }

  String _formatStamp(DateTime value) {
    String two(int number) => number.toString().padLeft(2, '0');
    return '${value.day}/${value.month}/${value.year} '
        '${two(value.hour)}:${two(value.minute)}';
  }
}
