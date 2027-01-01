import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.backgroundColor = AppColors.warmSurface,
    this.borderColor = AppColors.warmBorder,
    this.borderWidth = 1,
    this.elevated = false,
    this.radius = AppRadius.lg,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color backgroundColor;
  final Color borderColor;
  final double borderWidth;
  final bool elevated;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.all(Radius.circular(radius));
    final content = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: borderRadius,
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: elevated
            ? const [
                BoxShadow(
                  color: Color(0x14162B4D),
                  blurRadius: 20,
                  offset: Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: child,
    );

    if (onTap == null) return content;

    return Material(
      color: Colors.transparent,
      borderRadius: borderRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: content,
      ),
    );
  }
}

/// Warm Urban Prestige canvas background matching Stitch's `.canvas-atmosphere`.
class StitchCanvasBackground extends StatelessWidget {
  const StitchCanvasBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _StitchAtmospherePainter(),
      child: child,
    );
  }
}

class _StitchAtmospherePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = AppColors.warmBg,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Geometric OJEK ONLINE emblem aligned with Stitch Master Design System.
class OjekBrandMark extends StatelessWidget {
  const OjekBrandMark({super.key, this.size = 44, this.elevated = false});

  final double size;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.navyPrimary,
        borderRadius: BorderRadius.all(
          Radius.circular(size >= 64 ? AppRadius.xl : AppRadius.md),
        ),
        boxShadow: elevated
            ? const [
                BoxShadow(
                  color: Color(0x2E162B4D),
                  blurRadius: 32,
                  offset: Offset(0, 12),
                ),
              ]
            : null,
      ),
      child: CustomPaint(painter: _BrandChevronPainter()),
    );
  }
}

class _BrandChevronPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final whitePaint = Paint()
      ..color = AppColors.onPrimary
      ..style = PaintingStyle.fill;

    final amberPaint = Paint()
      ..color = AppColors.accentBright
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(w * 0.21, h * 0.71)
      ..lineTo(w * 0.50, h * 0.17)
      ..lineTo(w * 0.79, h * 0.71)
      ..lineTo(w * 0.63, h * 0.71)
      ..lineTo(w * 0.50, h * 0.45)
      ..lineTo(w * 0.37, h * 0.71)
      ..close();

    canvas.drawPath(path, whitePaint);
    canvas.drawCircle(Offset(w * 0.50, h * 0.73), w * 0.105, amberPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(title, style: AppTypography.headlineSm)),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.accent,
              minimumSize: const Size(48, 48),
            ),
            child: Text(
              actionLabel!,
              style: AppTypography.titleSm.copyWith(color: AppColors.accent),
            ),
          ),
      ],
    );
  }
}

class AppAvatar extends StatelessWidget {
  const AppAvatar({super.key, required this.initials, this.size = 44});

  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) {
    final display = initials.trim().isEmpty
        ? '?'
        : initials
              .trim()
              .substring(0, initials.trim().length >= 2 ? 2 : 1)
              .toUpperCase();

    return Semantics(
      label: 'Avatar $display',
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppColors.navySoft,
          shape: BoxShape.circle,
        ),
        child: Text(
          display,
          style: AppTypography.titleMd.copyWith(color: AppColors.navyPrimary),
        ),
      ),
    );
  }
}

enum StatusTone { neutral, info, success, warning, error }

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.icon,
    this.tone = StatusTone.neutral,
  });

  final String label;
  final IconData icon;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      StatusTone.neutral => (AppColors.warmWell, AppColors.charcoal),
      StatusTone.info => (AppColors.infoBg, AppColors.info),
      StatusTone.success => (AppColors.successBg, AppColors.success),
      StatusTone.warning => (AppColors.warningBg, AppColors.warning),
      StatusTone.error => (AppColors.errorBg, AppColors.onErrorBg),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.sm)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: AppTypography.labelMd.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AppBottomSheet {
  const AppBottomSheet._();

  static Future<T?> show<T>({
    required BuildContext context,
    required Widget child,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      backgroundColor: AppColors.warmSurface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetBorder),
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageMargin,
              AppSpacing.md,
              AppSpacing.pageMargin,
              AppSpacing.section,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: const BoxDecoration(
                    color: AppColors.warmBorder,
                    borderRadius: AppRadius.pillBorder,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                child,
              ],
            ),
          ),
        );
      },
    );
  }
}
