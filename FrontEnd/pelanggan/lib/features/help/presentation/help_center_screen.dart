import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/customer_routes.dart';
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
/// The help articles are static demo copy. The complaint form records a local
/// DEMO ticket only: there is no support backend, SLA, or official channel yet.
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

  @override
  void initState() {
    super.initState();
    _orderId = widget.orderId;
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  void _submit(CustomerAccountController account) {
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
    final spec = CustomerRoutes.inventory[12];

    return FlowScreenShell(
      spec: spec,
      headline: 'Bantuan & Keluhan',
      subtitle: 'Kanal resmi dan SLA masih belum ditetapkan',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
          _buildComplaintForm(account),
          const SizedBox(height: AppSpacing.section),
          SectionHeader(
            title: 'Riwayat pengaduan',
            actionLabel: account.complaints.isEmpty ? null : 'Bersihkan isian',
            onAction: account.complaints.isEmpty
                ? null
                : () {
                    _message.clear();
                    setState(() => _showValidation = false);
                  },
          ),
          const SizedBox(height: AppSpacing.sm),
          if (account.complaints.isEmpty)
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

  Widget _buildComplaintForm(CustomerAccountController account) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Ajukan pengaduan (Demo)', style: AppTypography.titleMd),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Kategori, isi, dan status penanganan di bawah adalah simulasi. '
            'Aturan pengaduan resmi masih NEEDS CLARIFICATION.',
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
            hintText: 'Jelaskan kendala demo Anda (minimal 10 karakter)',
            maxLines: 4,
            minLines: 3,
            helperText: _orderId == null
                ? 'Tidak terhubung ke pesanan tertentu'
                : 'Terkait pesanan demo $_orderId',
            errorText: _showValidation ? account.error : null,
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
            label: 'Kirim pengaduan demo',
            icon: Icons.send_outlined,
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
