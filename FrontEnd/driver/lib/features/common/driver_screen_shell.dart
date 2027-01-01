import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/driver_bottom_nav.dart';
import '../../core/widgets/app_surfaces.dart';

class DriverScreenShell extends StatelessWidget {
  const DriverScreenShell({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.currentRoute,
    this.bottomBar,
    this.actions = const [],
    this.showBackButton = true,
    this.scroll = true,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final String? currentRoute;
  final Widget? bottomBar;
  final List<Widget> actions;
  final bool showBackButton;
  final bool scroll;

  @override
  Widget build(BuildContext context) {
    final body = scroll
        ? ListView(
            padding: const EdgeInsets.all(AppSpacing.pageMargin),
            children: [
              if (subtitle != null) ...[
                Text(
                  subtitle!,
                  style: AppTypography.bodyMd.copyWith(
                    color: AppColors.charcoalMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              child,
              const SizedBox(height: AppSpacing.lg),
            ],
          )
        : child;

    return Scaffold(
      backgroundColor: AppColors.warmBg,
      appBar: AppBar(
        backgroundColor: AppColors.warmSurface,
        surfaceTintColor: Colors.transparent,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.warmBorder),
        ),
        automaticallyImplyLeading: showBackButton,
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: actions,
      ),
      body: StitchCanvasBackground(child: SafeArea(top: false, child: body)),
      bottomNavigationBar: currentRoute == null
          ? bottomBar
          : DriverBottomNav(
              currentRoute: currentRoute!,
              onSelectRoute: (route) => context.go(route),
            ),
      bottomSheet: currentRoute == null ? bottomBar : null,
    );
  }
}

class DriverSection extends StatelessWidget {
  const DriverSection({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(title, style: AppTypography.headlineSm),
      const SizedBox(height: AppSpacing.sm),
      child,
    ],
  );
}

class DriverInfoCard extends StatelessWidget {
  const DriverInfoCard({
    super.key,
    required this.title,
    required this.value,
    this.icon,
  });

  final String title;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[
          Icon(icon, color: AppColors.navyPrimary),
          const SizedBox(width: AppSpacing.md),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.labelMd),
              const SizedBox(height: AppSpacing.xs),
              Text(value, style: AppTypography.titleMd),
            ],
          ),
        ),
      ],
    ),
  );
}
