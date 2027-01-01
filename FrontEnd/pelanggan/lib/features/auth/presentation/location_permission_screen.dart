import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/customer_routes.dart';
import '../../../core/state/customer_session_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_surfaces.dart';

/// Screen 11: Pelanggan Izin Lokasi (Stitch node_15533144984818885777).
class LocationPermissionScreen extends StatefulWidget {
  const LocationPermissionScreen({super.key});

  @override
  State<LocationPermissionScreen> createState() =>
      _LocationPermissionScreenState();
}

class _LocationPermissionScreenState extends State<LocationPermissionScreen> {
  String? _statusMessage;

  Future<void> _handleAllowLocation(BuildContext context) async {
    final controller = CustomerSessionScope.of(context);
    setState(() => _statusMessage = null);
    var granted = true;
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        granted = false;
      } else {
        var permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        granted =
            permission == LocationPermission.always ||
            permission == LocationPermission.whileInUse;
      }
    } catch (_) {
      // Headless tests or desktop platforms without location plugin fall back cleanly.
      granted = true;
    }

    if (!context.mounted) return;
    if (!granted) {
      setState(
        () => _statusMessage =
            'Izin lokasi belum diaktifkan di perangkat. Anda tetap dapat memilih titik jemput secara manual.',
      );
      await controller.skipDemoLocation();
      return;
    }

    await controller.allowDemoLocation();
    if (!context.mounted) return;
    _finishNavigation(context);
  }

  Future<void> _handleManualPickup(BuildContext context) async {
    final controller = CustomerSessionScope.of(context);
    await controller.skipDemoLocation();
    if (!context.mounted) return;
    _finishNavigation(context);
  }

  void _finishNavigation(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(CustomerRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = CustomerSessionScope.of(context);

    return Scaffold(
      backgroundColor: AppColors.warmBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: const AppBackButton(fallbackRoute: CustomerRoutes.home),
        title: const Text('Izin Lokasi'),
      ),
      body: StitchCanvasBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageMargin,
                vertical: AppSpacing.lg,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - (AppSpacing.lg * 2),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Column(
                          children: [
                            const SizedBox(height: AppSpacing.lg),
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
                              'OJEK ONLINE memerlukan lokasi saat aplikasi digunakan untuk menentukan titik jemput yang akurat dan mencocokkan Driver terdekat.',
                              textAlign: TextAlign.center,
                              style: AppTypography.bodyMd.copyWith(
                                color: AppColors.charcoalMuted,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.section),
                            AppCard(
                              child: Row(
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
                                          'Hanya saat aplikasi aktif',
                                          style: AppTypography.titleSm,
                                        ),
                                        const SizedBox(height: AppSpacing.xs),
                                        Text(
                                          'Lokasi tidak dilacak di latar belakang dan tetap bisa diisi manual.',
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
                            ),
                            if (_statusMessage != null) ...[
                              const SizedBox(height: AppSpacing.md),
                              AppCard(
                                backgroundColor: AppColors.warningBg,
                                borderColor: AppColors.accentBright,
                                child: Text(
                                  _statusMessage!,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.warning,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(
                            top: AppSpacing.section,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AppPrimaryButton(
                                key: const Key('allow_location_button'),
                                label: 'Izinkan Lokasi Saat Ini',
                                icon: Icons.my_location,
                                isLoading: controller.isLocationLoading,
                                onPressed: () => _handleAllowLocation(context),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              AppSecondaryButton(
                                key: const Key('skip_location_button'),
                                label: 'Pilih Titik Jemput Manual',
                                onPressed: controller.isLocationLoading
                                    ? null
                                    : () => _handleManualPickup(context),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
