import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/state/customer_session_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../widgets/brand_mark.dart';

/// Screen 10: Pelanggan Splash Screen (OJEK ONLINE Urban Prestige).
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.splashDelay = const Duration(milliseconds: 350),
  });

  final Duration splashDelay;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _hasStartedBootstrap = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasStartedBootstrap) {
      _hasStartedBootstrap = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _bootstrapDemoSession();
      });
    }
  }

  Future<void> _bootstrapDemoSession() async {
    final controller = CustomerSessionScope.of(context);
    final results = await Future.wait<dynamic>([
      controller.checkInitialSession(),
      if (widget.splashDelay > Duration.zero)
        Future<void>.delayed(widget.splashDelay),
    ]);

    if (!mounted) return;
    final targetRoute = results.first as String;
    context.go(targetRoute);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmBg,
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.warmBg,
          gradient: RadialGradient(
            center: const Alignment(0.0, -0.18),
            radius: 0.95,
            colors: [
              AppColors.navySoft.withValues(alpha: 0.72),
              AppColors.warmBg,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMargin,
              vertical: AppSpacing.section,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Align(
                  alignment: Alignment.topRight,
                  child: DemoModeBadge(),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const OjekBrandMark(size: 84),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'OJEK ONLINE',
                      textAlign: TextAlign.center,
                      style: AppTypography.displayMd.copyWith(
                        color: AppColors.navyPrimary,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Mobilitas Kota: Ojek, Mobil, Makanan & Kirim',
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMd.copyWith(
                        color: AppColors.charcoalMuted,
                      ),
                    ),
                  ],
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 148,
                      child: ClipRRect(
                        borderRadius: AppRadius.pillBorder,
                        child: const LinearProgressIndicator(
                          minHeight: 6,
                          backgroundColor: AppColors.warmBorder,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.accent,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Memeriksa sesi demo...',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.charcoalMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
