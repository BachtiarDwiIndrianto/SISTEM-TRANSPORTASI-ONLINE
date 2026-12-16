import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/customer_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../models/ride_models.dart';

/// Shared shell for the seven Phase 3D ride screens.
class RideScreenShell extends StatelessWidget {
  const RideScreenShell({
    super.key,
    required this.spec,
    required this.headline,
    required this.child,
    this.subtitle,
    this.actions,
    this.bottomBar,
  });

  final CustomerScreenSpec spec;
  final String headline;
  final String? subtitle;
  final Widget child;
  final List<Widget>? actions;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmBg,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Kembali',
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(CustomerRoutes.home);
            }
          },
        ),
        title: Text(headline, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: actions,
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageMargin,
                  AppSpacing.lg,
                  AppSpacing.pageMargin,
                  AppSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Official inventory name is kept visible so the demo maps
                    // each screen back to the frozen 27-screen list.
                    Text(
                      spec.name,
                      style: AppTypography.labelMd.copyWith(
                        color: AppColors.charcoalMuted,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    if (subtitle != null) ...[
                      Text(
                        subtitle!,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.charcoalMuted,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    child,
                  ],
                ),
              ),
            ),
            if (bottomBar != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageMargin,
                  AppSpacing.md,
                  AppSpacing.pageMargin,
                  AppSpacing.lg,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.warmSurface,
                  border: Border(top: BorderSide(color: AppColors.warmBorder)),
                ),
                child: SafeArea(top: false, child: bottomBar!),
              ),
          ],
        ),
      ),
    );
  }
}

class RideStatusStepper extends StatelessWidget {
  const RideStatusStepper({super.key, required this.status});

  final RideOrderStatus status;

  static const _steps = [
    'Mencari Driver',
    'Driver ditemukan',
    'Menuju titik jemput',
    'Dalam perjalanan',
    'Selesai',
  ];

  int get _currentIndex => switch (status) {
    RideOrderStatus.searchingDriver => 0,
    RideOrderStatus.driverAssigned => 1,
    RideOrderStatus.driverArriving => 2,
    RideOrderStatus.inTrip => 3,
    RideOrderStatus.completed => 4,
    _ => -1,
  };

  @override
  Widget build(BuildContext context) {
    final current = _currentIndex;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Progres Pesanan', style: AppTypography.titleMd),
              StatusBadge(
                label: status.label,
                icon: Icons.timeline,
                tone: status == RideOrderStatus.completed
                    ? StatusTone.success
                    : status.isActive
                    ? StatusTone.info
                    : StatusTone.warning,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < _steps.length; i++)
            _StepperRow(
              label: _steps[i],
              index: i,
              currentIndex: current,
              isLast: i == _steps.length - 1,
            ),
        ],
      ),
    );
  }
}

class _StepperRow extends StatelessWidget {
  const _StepperRow({
    required this.label,
    required this.index,
    required this.currentIndex,
    required this.isLast,
  });

  final String label;
  final int index;
  final int currentIndex;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final isDone = index < currentIndex;
    final isCurrent = index == currentIndex;
    final circleColor = isDone
        ? AppColors.success
        : isCurrent
        ? AppColors.navyPrimary
        : AppColors.warmWell;
    final iconColor = isDone || isCurrent
        ? AppColors.onPrimary
        : AppColors.charcoalMuted;

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: circleColor,
                  shape: BoxShape.circle,
                ),
                child: isDone
                    ? Icon(Icons.check, size: 13, color: iconColor)
                    : Text(
                        '${index + 1}',
                        style: AppTypography.labelMd.copyWith(
                          color: iconColor,
                          fontSize: 11,
                        ),
                      ),
              ),
              if (!isLast)
                Container(
                  width: 2,
                  height: 14,
                  color: isDone ? AppColors.success : AppColors.warmBorder,
                ),
            ],
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Text(
                label,
                style: AppTypography.bodySmall.copyWith(
                  color: isCurrent || isDone
                      ? AppColors.charcoal
                      : AppColors.charcoalMuted,
                  fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RideRouteSummary extends StatelessWidget {
  const RideRouteSummary({
    super.key,
    required this.pickup,
    required this.destination,
  });

  final RideLocation pickup;
  final RideLocation destination;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _RouteRow(
            icon: Icons.my_location,
            color: AppColors.success,
            label: 'Titik jemput (Demo)',
            value: pickup.fullLabel,
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1, color: AppColors.warmBorder),
          const SizedBox(height: AppSpacing.md),
          _RouteRow(
            icon: Icons.place_outlined,
            color: AppColors.accent,
            label: 'Tujuan (Demo)',
            value: destination.fullLabel,
          ),
        ],
      ),
    );
  }
}

class _RouteRow extends StatelessWidget {
  const _RouteRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTypography.labelMd.copyWith(
                  color: AppColors.charcoalMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(value, style: AppTypography.titleSm),
            ],
          ),
        ),
      ],
    );
  }
}

class RideDriverCard extends StatelessWidget {
  const RideDriverCard({super.key, required this.driver});

  final RideDriver driver;

  @override
  Widget build(BuildContext context) {
    final initials = driver.name
        .split(' ')
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0])
        .join();

    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppAvatar(initials: initials, size: 48),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(driver.name, style: AppTypography.titleMd),
                    if (driver.isDemo)
                      const StatusBadge(
                        label: 'DRIVER DEMO',
                        icon: Icons.science_outlined,
                        tone: StatusTone.info,
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${driver.vehicle} · ${driver.plateNumber}',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.charcoalMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Rating ${driver.ratingLabel}',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.charcoalMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class RideFareCard extends StatelessWidget {
  const RideFareCard({
    super.key,
    required this.fare,
    this.totalLabel = 'Perkiraan biaya',
  });

  final RideFareEstimate fare;
  final String totalLabel;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(totalLabel, style: AppTypography.titleMd),
              const StatusBadge(
                label: 'ESTIMASI DEMO',
                icon: Icons.science_outlined,
                tone: StatusTone.warning,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _FareRow(
            label: 'Jarak (demo)',
            value: '${fare.formattedDistanceKm} km',
          ),
          const SizedBox(height: AppSpacing.sm),
          _FareRow(label: 'Tarif dasar (demo)', value: fare.formattedBase),
          const SizedBox(height: AppSpacing.sm),
          _FareRow(label: 'Tarif jarak (demo)', value: fare.formattedDistance),
          const SizedBox(height: AppSpacing.sm),
          _FareRow(
            label: 'Biaya platform (demo)',
            value: fare.formattedPlatformFee,
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1, color: AppColors.warmBorder),
          const SizedBox(height: AppSpacing.md),
          _FareRow(
            label: 'Total demo',
            value: fare.formattedTotal,
            emphasize: true,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            fare.ruleLabel,
            style: AppTypography.bodySmall.copyWith(color: AppColors.warning),
          ),
        ],
      ),
    );
  }
}

class _FareRow extends StatelessWidget {
  const _FareRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          flex: 3,
          child: Text(
            label,
            style: emphasize ? AppTypography.titleSm : AppTypography.bodyMd,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Flexible(
          flex: 2,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: emphasize
                ? AppTypography.titleMd.copyWith(color: AppColors.navyPrimary)
                : AppTypography.monoTabular,
          ),
        ),
      ],
    );
  }
}

class RideVehicleOptionTile extends StatelessWidget {
  const RideVehicleOptionTile({
    super.key,
    required this.service,
    required this.isSelected,
    required this.fare,
    required this.onTap,
  });

  final RideServiceType service;
  final bool isSelected;
  final RideFareEstimate fare;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      borderColor: isSelected ? AppColors.navyPrimary : AppColors.warmBorder,
      backgroundColor: isSelected ? AppColors.navySoft : AppColors.warmSurface,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isSelected ? AppColors.navyPrimary : AppColors.warmWell,
              borderRadius: const BorderRadius.all(
                Radius.circular(AppRadius.md),
              ),
            ),
            child: Icon(
              service.icon,
              color: isSelected ? AppColors.onPrimary : AppColors.charcoalMuted,
              size: 22,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(service.label, style: AppTypography.titleMd),
                    ),
                    if (isSelected)
                      const Icon(
                        Icons.check_circle,
                        size: 18,
                        color: AppColors.navyPrimary,
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  service.shortDescription,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.charcoalMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${fare.formattedTotal} (demo)',
                  style: AppTypography.titleSm.copyWith(
                    color: AppColors.navyPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class RideNoticeCard extends StatelessWidget {
  const RideNoticeCard({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.tone = StatusTone.info,
  });

  final IconData icon;
  final String title;
  final String message;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final color = switch (tone) {
      StatusTone.success => AppColors.success,
      StatusTone.warning => AppColors.warning,
      StatusTone.error => AppColors.onErrorBg,
      _ => AppColors.info,
    };
    final background = switch (tone) {
      StatusTone.success => AppColors.successBg,
      StatusTone.warning => AppColors.warningBg,
      StatusTone.error => AppColors.errorBg,
      _ => AppColors.infoBg,
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.titleSm.copyWith(color: color),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: AppTypography.bodySmall.copyWith(color: color),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class RideOrderReference extends StatelessWidget {
  const RideOrderReference({super.key, required this.order});

  final RideOrder order;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: [
        StatusBadge(
          label: order.service.label,
          icon: order.service.icon,
          tone: StatusTone.info,
        ),
        StatusBadge(
          label: 'ID ${order.id}',
          icon: Icons.tag,
          tone: StatusTone.neutral,
        ),
      ],
    );
  }
}
