import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/customer_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_inputs.dart';
import '../../core/widgets/app_states.dart';
import '../../core/widgets/app_surfaces.dart';
import '../../core/widgets/transport_primitives.dart';

enum FoundationViewState { ready, loading, empty, error, offline }

class CustomerFoundationScreen extends StatefulWidget {
  const CustomerFoundationScreen({
    super.key,
    required this.spec,
    this.routeParameterName,
    this.routeParam,
    this.showBottomNav = false,
  });

  final CustomerScreenSpec spec;
  final String? routeParameterName;
  final String? routeParam;
  final bool showBottomNav;

  @override
  State<CustomerFoundationScreen> createState() =>
      _CustomerFoundationScreenState();
}

class _CustomerFoundationScreenState extends State<CustomerFoundationScreen> {
  FoundationViewState _viewState = FoundationViewState.ready;

  @override
  Widget build(BuildContext context) {
    final spec = widget.spec;
    final currentPath = CustomerRoutes.samplePath(spec.path);

    return Scaffold(
      appBar: AppBar(
        title: Text(spec.name),
        actions: [
          AppIconButton(
            icon: Icons.notifications_outlined,
            semanticLabel: 'Buka notifikasi',
            onPressed: () => context.push(CustomerRoutes.notifications),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      bottomNavigationBar: widget.showBottomNav
          ? CustomerBottomNav(
              currentRoute: currentPath,
              onSelectRoute: (route) => context.go(route),
            )
          : null,
      body: Column(
        children: [
          if (_viewState == FoundationViewState.offline) const OfflineStrip(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.pageMargin),
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StatusBadge(
                        label: 'Fondasi (${spec.index}/27)',
                        icon: Icons.layers_outlined,
                        tone: spec.isGated
                            ? StatusTone.warning
                            : StatusTone.info,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(spec.name, style: AppTypography.headlineSm),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Rute: ${spec.path}',
                        style: AppTypography.monoTabular.copyWith(fontSize: 12),
                      ),
                      if (spec.nodeId != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Ref Stitch: ${spec.nodeId}',
                          style: AppTypography.bodySmall,
                        ),
                      ],
                      if (widget.routeParam != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          '${widget.routeParameterName}: ${widget.routeParam}',
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (spec.isGated) ...[
                  GatedNoticeBanner(
                    gateId: spec.gateStatus,
                    title: 'Layar dan fitur masih ditahan',
                    description: 'Implementasi operasional belum diaktifkan. Rute ini hanya menampilkan fondasi navigasi dan state layar.',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    AppChip(
                      label: 'Siap',
                      selected: _viewState == FoundationViewState.ready,
                      onTap: () => setState(
                        () => _viewState = FoundationViewState.ready,
                      ),
                    ),
                    AppChip(
                      label: 'Memuat',
                      selected: _viewState == FoundationViewState.loading,
                      onTap: () => setState(
                        () => _viewState = FoundationViewState.loading,
                      ),
                    ),
                    AppChip(
                      label: 'Kosong',
                      selected: _viewState == FoundationViewState.empty,
                      onTap: () => setState(
                        () => _viewState = FoundationViewState.empty,
                      ),
                    ),
                    AppChip(
                      label: 'Error',
                      selected: _viewState == FoundationViewState.error,
                      onTap: () => setState(
                        () => _viewState = FoundationViewState.error,
                      ),
                    ),
                    AppChip(
                      label: 'Offline',
                      selected: _viewState == FoundationViewState.offline,
                      onTap: () => setState(
                        () => _viewState = FoundationViewState.offline,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                _buildStateContent(context, spec),
                const SizedBox(height: AppSpacing.lg),
                if (spec.nextRoute != null && spec.nextLabel != null) ...[
                  AppPrimaryButton(
                    label: spec.nextLabel!,
                    onPressed: () => context.push(spec.nextRoute!),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                AppSecondaryButton(
                  label: 'Kembali ke Beranda',
                  onPressed: () => context.go(CustomerRoutes.home),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStateContent(BuildContext context, CustomerScreenSpec spec) {
    switch (_viewState) {
      case FoundationViewState.loading:
        return LoadingStateView(message: 'Memuat kerangka ${spec.name}...');
      case FoundationViewState.empty:
        return EmptyStateView(
          title: 'Belum ada data aktif',
          description: 'Layar ini berada pada tahap fondasi. Data aktual akan dihubungkan pada tahap integrasi API berikutnya.',
          actionLabel: 'Kembali ke mode siap',
          onAction: () =>
              setState(() => _viewState = FoundationViewState.ready),
        );
      case FoundationViewState.error:
        return ErrorStateView(
          title: 'Gagal memuat data layanan',
          message: 'Contoh tampilan error standar untuk pengujian ketahanan antarmuka Tahap 0.',
          requestId: 'tahap0-preview',
          onRetry: () => setState(() => _viewState = FoundationViewState.ready),
        );
      case FoundationViewState.offline:
      case FoundationViewState.ready:
        if (spec.path.startsWith('/ride/')) {
          return Column(
            children: const [
              AppMapStubView(height: 150),
              SizedBox(height: AppSpacing.md),
              PriceSummary(paymentMethodLabel: 'Tunai (Aktif MVP)'),
            ],
          );
        }
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Status Kesiapan Layar', style: AppTypography.titleMd),
              const SizedBox(height: AppSpacing.xs),
              Text(spec.gateStatus, style: AppTypography.bodyMd),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Tema Urban Prestige (Burnished Amber) dan inventaris 27 layar telah terpasang.',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.charcoalMuted,
                ),
              ),
            ],
          ),
        );
    }
  }
}
