import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_surfaces.dart';

class ServiceCard extends StatelessWidget {
  const ServiceCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isAvailable,
    required this.onTap,
    this.gateLabel,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool isAvailable;
  final String? gateLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      backgroundColor: isAvailable ? AppColors.warmSurface : AppColors.warmWell,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Wrap keeps badge and icon on one row when they fit and moves the
          // badge to its own line on narrow grid cards instead of overflowing.
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isAvailable
                      ? AppColors.navySoft
                      : AppColors.warmSurface,
                  borderRadius: const BorderRadius.all(
                    Radius.circular(AppRadius.md),
                  ),
                ),
                child: Icon(
                  icon,
                  color: isAvailable
                      ? AppColors.navyPrimary
                      : AppColors.charcoalMuted,
                  size: 22,
                ),
              ),
              StatusBadge(
                label: isAvailable ? 'MVP' : (gateLabel ?? 'Gated'),
                icon: isAvailable
                    ? Icons.check_circle_outline
                    : Icons.lock_outline,
                tone: isAvailable ? StatusTone.success : StatusTone.warning,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(title, style: AppTypography.titleLg),
          const SizedBox(height: AppSpacing.xs),
          Text(subtitle, style: AppTypography.bodySmall),
        ],
      ),
    );
  }
}

class AppMapStubView extends StatelessWidget {
  const AppMapStubView({super.key, this.height = 180});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      // A minimum height keeps the stub map footprint consistent while the
      // explanatory copy grows on narrow screens instead of overflowing.
      constraints: BoxConstraints(minHeight: height),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.warmWell,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.warmBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const StatusBadge(
            label: 'STUB PETA - BELUM AKTIF (TD-07)',
            icon: Icons.map_outlined,
            tone: StatusTone.warning,
          ),
          Text(
            'Tampilan peta interaktif dan kalkulasi rute menunggu integrasi adapter peta TD-07 pada Tahap 1A.',
            style: AppTypography.bodySmall.copyWith(color: AppColors.charcoal),
          ),
          Text(
            'Slot atribusi peta [TD-07]',
            style: AppTypography.labelMd.copyWith(
              color: AppColors.charcoalMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class PriceSummary extends StatelessWidget {
  const PriceSummary({
    super.key,
    required this.paymentMethodLabel,
    this.backendFareLabel,
  });

  final String paymentMethodLabel;
  final String? backendFareLabel;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Ringkasan Pembayaran', style: AppTypography.titleMd),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(
                flex: 3,
                child: Text('Metode pembayaran', style: AppTypography.bodyMd),
              ),
              const SizedBox(width: AppSpacing.md),
              Flexible(
                flex: 2,
                child: Text(
                  paymentMethodLabel,
                  textAlign: TextAlign.end,
                  style: AppTypography.titleSm,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(
                flex: 3,
                child: Text('Tarif server', style: AppTypography.bodyMd),
              ),
              const SizedBox(width: AppSpacing.md),
              Flexible(
                flex: 2,
                child: Text(
                  backendFareLabel ?? 'Belum tersedia (TD-11)',
                  textAlign: TextAlign.end,
                  style: AppTypography.monoTabular.copyWith(
                    color: backendFareLabel == null
                        ? AppColors.warning
                        : AppColors.charcoal,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Vertical route connector (amber pickup dot -> line -> navy destination square)
/// matching Stitch's Tentukan Tujuan and Detail Pesanan screens.
class StitchRouteDots extends StatelessWidget {
  const StitchRouteDots({super.key, this.height = 64});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 14,
      height: height,
      child: Column(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: const BoxDecoration(
              color: AppColors.accentBright,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Container(
              width: 2,
              margin: const EdgeInsets.symmetric(vertical: 4),
              color: AppColors.warmBorder,
            ),
          ),
          Container(
            width: 12,
            height: 12,
            decoration: const BoxDecoration(
              color: AppColors.navyPrimary,
              borderRadius: BorderRadius.all(Radius.circular(3)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Two-tone custom vector service glyph matching Stitch Beranda Pelanggan.
class StitchServiceGlyph extends StatelessWidget {
  const StitchServiceGlyph({super.key, required this.serviceCode});

  final String serviceCode;

  @override
  Widget build(BuildContext context) {
    final normalized = serviceCode.toUpperCase();
    final bgColor = switch (normalized) {
      'OJEK' => AppColors.navySoft,
      'MOBIL' || 'FOOD' => AppColors.accentTint,
      'DELIVERY' => AppColors.infoBg,
      _ => AppColors.navySoft,
    };

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.md)),
      ),
      alignment: Alignment.center,
      child: SizedBox(
        width: 28,
        height: 28,
        child: CustomPaint(painter: _StitchServiceGlyphPainter(normalized)),
      ),
    );
  }
}

class _StitchServiceGlyphPainter extends CustomPainter {
  _StitchServiceGlyphPainter(this.code);

  final String code;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 28.0;
    final navyStroke = Paint()
      ..color = AppColors.navyPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final amberStroke = Paint()
      ..color = AppColors.accentBright
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final navyFill = Paint()..color = AppColors.navyPrimary;
    final whiteFill = Paint()..color = AppColors.warmSurface;
    final amberFill = Paint()..color = AppColors.accentBright;

    switch (code) {
      case 'OJEK':
        canvas.drawCircle(Offset(7.5 * s, 20 * s), 3.2 * s, whiteFill);
        canvas.drawCircle(Offset(7.5 * s, 20 * s), 3.2 * s, navyStroke);
        canvas.drawCircle(Offset(20.5 * s, 20 * s), 3.2 * s, whiteFill);
        canvas.drawCircle(Offset(20.5 * s, 20 * s), 3.2 * s, navyStroke);
        final frame = Path()
          ..moveTo(7.5 * s, 20 * s)
          ..lineTo(11 * s, 12.5 * s)
          ..lineTo(16.5 * s, 12.5 * s)
          ..lineTo(20.5 * s, 20 * s);
        canvas.drawPath(frame, navyStroke);
        final seat = Path()
          ..moveTo(10.5 * s, 12.5 * s)
          ..lineTo(9 * s, 9 * s)
          ..lineTo(13 * s, 9 * s);
        canvas.drawPath(seat, amberStroke);
        final handle = Path()
          ..moveTo(16.5 * s, 12.5 * s)
          ..lineTo(18 * s, 8.5 * s)
          ..lineTo(20.5 * s, 8.5 * s);
        canvas.drawPath(handle, navyStroke);
        canvas.drawCircle(Offset(21 * s, 11 * s), 1.5 * s, amberFill);
      case 'MOBIL':
        final body = Path()
          ..moveTo(5 * s, 15.5 * s)
          ..lineTo(7.2 * s, 10.2 * s)
          ..quadraticBezierTo(7.8 * s, 8.5 * s, 9.6 * s, 8.5 * s)
          ..lineTo(18.4 * s, 8.5 * s)
          ..quadraticBezierTo(20.2 * s, 8.5 * s, 20.8 * s, 10.2 * s)
          ..lineTo(23 * s, 15.5 * s)
          ..lineTo(23 * s, 19.5 * s)
          ..lineTo(19.5 * s, 19.5 * s)
          ..lineTo(19.5 * s, 18.5 * s)
          ..lineTo(8.5 * s, 18.5 * s)
          ..lineTo(8.5 * s, 19.5 * s)
          ..lineTo(5 * s, 19.5 * s)
          ..close();
        canvas.drawPath(body, navyFill);
        final window = Path()
          ..moveTo(8.5 * s, 14 * s)
          ..lineTo(9.9 * s, 10.4 * s)
          ..lineTo(18.1 * s, 10.4 * s)
          ..lineTo(19.5 * s, 14 * s)
          ..close();
        canvas.drawPath(window, Paint()..color = AppColors.accentTint);
        canvas.drawCircle(Offset(8.5 * s, 16.5 * s), 1.3 * s, amberFill);
        canvas.drawCircle(Offset(19.5 * s, 16.5 * s), 1.3 * s, amberFill);
      case 'FOOD':
        final cloche = Path()
          ..moveTo(6 * s, 18.5 * s)
          ..arcToPoint(
            Offset(22 * s, 18.5 * s),
            radius: Radius.circular(8 * s),
          )
          ..close();
        canvas.drawPath(cloche, Paint()..color = AppColors.accentOnTint);
        canvas.drawCircle(Offset(14 * s, 8.5 * s), 1.5 * s, amberFill);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(4.5 * s, 19.5 * s, 19 * s, 2.2 * s),
            Radius.circular(1.1 * s),
          ),
          navyFill,
        );
      default:
        final box = Path()
          ..moveTo(14 * s, 5.5 * s)
          ..lineTo(22 * s, 9.5 * s)
          ..lineTo(22 * s, 18.5 * s)
          ..lineTo(14 * s, 22.5 * s)
          ..lineTo(6 * s, 18.5 * s)
          ..lineTo(6 * s, 9.5 * s)
          ..close();
        final infoStroke = Paint()
          ..color = AppColors.info
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8 * s
          ..strokeJoin = StrokeJoin.round;
        canvas.drawPath(box, whiteFill);
        canvas.drawPath(box, infoStroke);
        canvas.drawLine(Offset(6 * s, 9.5 * s), Offset(14 * s, 13.5 * s), infoStroke);
        canvas.drawLine(Offset(22 * s, 9.5 * s), Offset(14 * s, 13.5 * s), infoStroke);
        canvas.drawLine(Offset(14 * s, 13.5 * s), Offset(14 * s, 22.5 * s), infoStroke);
        canvas.drawLine(Offset(10.2 * s, 7.4 * s), Offset(18.2 * s, 11.4 * s), amberStroke);
    }
  }

  @override
  bool shouldRepaint(covariant _StitchServiceGlyphPainter oldDelegate) =>
      oldDelegate.code != code;
}
