import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/customer_routes.dart';
import '../../../core/state/customer_session_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../widgets/brand_mark.dart';

/// Screen 11: Pelanggan Izin Lokasi (simulated demo permission, no live GPS).
class LocationPermissionScreen extends StatelessWidget {
  const LocationPermissionScreen({super.key});

  Future<void> _handleAllowDemo(BuildContext context) async {
    final controller = CustomerSessionScope.of(context);
    await controller.allowDemoLocation();
    if (!context.mounted) return;
    context.go(CustomerRoutes.home);
  }

  Future<void> _handleSkipDemo(BuildContext context) async {
    final controller = CustomerSessionScope.of(context);
    await controller.skipDemoLocation();
    if (!context.mounted) return;
    context.go(CustomerRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final controller = CustomerSessionScope.of(context);

    return Scaffold(
      backgroundColor: AppColors.warmBg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageMargin,
                vertical: AppSpacing.section,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - (AppSpacing.section * 2),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      children: [
                        const Align(
                          alignment: Alignment.topRight,
                          child: DemoModeBadge(label: 'MODE DEMO - LOKASI'),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            color: AppColors.navySoft,
                            borderRadius: const BorderRadius.all(
                              Radius.circular(AppRadius.xl),
                            ),
                            border: Border.all(color: AppColors.warmBorder),
                          ),
                          child: const Icon(
                            Icons.location_on_outlined,
                            size: 46,
                            color: AppColors.navyPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.section),
                        const Text(
                          'Aktifkan Akses Lokasi',
                          textAlign: TextAlign.center,
                          style: AppTypography.headlineLg,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Lokasi digunakan untuk membantu menentukan titik jemput awal dan menampilkan ketersediaan layanan terdekat.',
                          textAlign: TextAlign.center,
                          style: AppTypography.bodyMd.copyWith(
                            color: AppColors.charcoalMuted,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.section),
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.verified_user_outlined,
                                    size: 20,
                                    color: AppColors.navyPrimary,
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Status Lokasi Demo Lokal',
                                          style: AppTypography.titleSm,
                                        ),
                                        const SizedBox(height: AppSpacing.xs),
                                        Text(
                                          'Mode demo tidak mengakses GPS perangkat dan tidak memperoleh lokasi real-time. Anda tetap dapat melewati langkah ini dan mengisi titik jemput manual.',
                                          style: AppTypography.bodySmall
                                              .copyWith(
                                                color: AppColors.charcoalMuted,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.section),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AppPrimaryButton(
                            key: const Key('allow_location_button'),
                            label: 'Izinkan Lokasi (Demo)',
                            isLoading: controller.isLocationLoading,
                            onPressed: () => _handleAllowDemo(context),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          AppSecondaryButton(
                            key: const Key('skip_location_button'),
                            label: 'Lewati & Isi Manual',
                            onPressed: controller.isLocationLoading
                                ? null
                                : () => _handleSkipDemo(context),
                          ),
                        ],
                      ),
                    ),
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
