import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/driver_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_inputs.dart';
import '../../core/widgets/app_states.dart';
import '../../core/widgets/app_surfaces.dart';
import '../../core/widgets/driver_bottom_nav.dart';
import '../../core/widgets/driver_primitives.dart';

enum DriverViewState { ready, loading, empty, error, offline }

class DriverFoundationScreen extends StatefulWidget {
  const DriverFoundationScreen({
    super.key,
    required this.spec,
    this.routeParam,
    this.showBottomNav = false,
  });

  final DriverScreenSpec spec;
  final String? routeParam;
  final bool showBottomNav;

  @override
  State<DriverFoundationScreen> createState() => _DriverFoundationScreenState();
}

class _DriverFoundationScreenState extends State<DriverFoundationScreen> {
  DriverViewState _viewState = DriverViewState.ready;

  @override
  Widget build(BuildContext context) {
    final spec = widget.spec;
    final currentPath = DriverRoutes.samplePath(spec.path);

    return Scaffold(
      appBar: AppBar(
        title: Text('${spec.code} - ${spec.name}'),
        actions: [
          AppIconButton(
            icon: Icons.notifications_outlined,
            semanticLabel: 'Buka notifikasi driver',
            onPressed: () => context.push(DriverRoutes.notifications),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      bottomNavigationBar: widget.showBottomNav
          ? DriverBottomNav(
              currentRoute: currentPath,
              onSelectRoute: (route) => context.go(route),
            )
          : null,
      body: Column(
        children: [
          if (_viewState == DriverViewState.offline) const OfflineStrip(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.pageMargin),
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StatusBadge(
                        label: '${spec.code} (${spec.index}/18)',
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
                      if (widget.routeParam != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Parameter rute: ${widget.routeParam}',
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
                    title: 'Aksi finansial atau keluhan masih ditahan',
                    description: 'Komponen atau tombol terkait tetap dinonaktifkan pada Tahap 0 sampai keputusan TD terkait disetujui.',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    AppChip(
                      label: 'Siap',
                      selected: _viewState == DriverViewState.ready,
                      onTap: () =>
                          setState(() => _viewState = DriverViewState.ready),
                    ),
                    AppChip(
                      label: 'Memuat',
                      selected: _viewState == DriverViewState.loading,
                      onTap: () =>
                          setState(() => _viewState = DriverViewState.loading),
                    ),
                    AppChip(
                      label: 'Kosong',
                      selected: _viewState == DriverViewState.empty,
                      onTap: () =>
                          setState(() => _viewState = DriverViewState.empty),
                    ),
                    AppChip(
                      label: 'Error',
                      selected: _viewState == DriverViewState.error,
                      onTap: () =>
                          setState(() => _viewState = DriverViewState.error),
                    ),
                    AppChip(
                      label: 'Offline',
                      selected: _viewState == DriverViewState.offline,
                      onTap: () =>
                          setState(() => _viewState = DriverViewState.offline),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                _buildStateBody(spec),
                const SizedBox(height: AppSpacing.lg),
                if (spec.nextRoute != null && spec.nextLabel != null) ...[
                  AppPrimaryButton(
                    label: spec.nextLabel!,
                    onPressed: () => context.push(spec.nextRoute!),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                AppSecondaryButton(
                  label: 'Kembali ke Beranda Driver',
                  onPressed: () => context.go(DriverRoutes.home),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStateBody(DriverScreenSpec spec) {
    switch (_viewState) {
      case DriverViewState.loading:
        return LoadingStateView(message: 'Memuat kerangka ${spec.name}...');
      case DriverViewState.empty:
        return EmptyStateView(
          title: 'Belum ada data operasional',
          description: 'Layar ini berada pada tahap fondasi. Data perjalanan dan mitra dihubungkan pada Tahap 1B.',
          actionLabel: 'Kembali ke mode siap',
          onAction: () => setState(() => _viewState = DriverViewState.ready),
        );
      case DriverViewState.error:
        return ErrorStateView(
          title: 'Gagal memuat data mitra',
          message: 'Contoh tampilan error standar untuk pengujian ketahanan antarmuka Tahap 0.',
          requestId: 'tahap0-driver-preview',
          onRetry: () => setState(() => _viewState = DriverViewState.ready),
        );
      case DriverViewState.offline:
      case DriverViewState.ready:
        if (spec.path == DriverRoutes.profileDocuments) {
          return Column(
            children: const [
              DocumentUploadTile(
                title: 'KTP & SIM Mitra',
                statusLabel: 'Unggahan privat menunggu modul Tahap 1B',
              ),
              SizedBox(height: AppSpacing.sm),
              DocumentUploadTile(
                title: 'STNK Kendaraan',
                statusLabel: 'Unggahan privat menunggu modul Tahap 1B',
              ),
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
                'Token Urban Prestige (Burnished Amber) dan struktur navigasi 18 layar Driver telah terpasang.',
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
