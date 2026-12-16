import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_typography.dart';

/// Geometric OJEK ONLINE emblem aligned with the Stitch Design Freeze mark.
class OjekBrandMark extends StatelessWidget {
  const OjekBrandMark({super.key, this.size = 44});

  final double size;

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

/// Subtle non-intrusive badge marking Demo Mode across Customer screens.
class DemoModeBadge extends StatelessWidget {
  const DemoModeBadge({super.key, this.label = 'MODE DEMO'});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.accentTint,
        borderRadius: AppRadius.pillBorder,
        border: Border.all(color: AppColors.accentBright),
      ),
      child: Text(
        label,
        style: AppTypography.labelMd.copyWith(
          color: AppColors.accentOnTint,
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
      ),
    );
  }
}
