import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/customer_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_states.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../core/widgets/transport_primitives.dart';
import '../../payment/models/payment_models.dart';
import '../../promo/models/promo_models.dart';
import '../../promo/presentation/promo_entry_card.dart';
import '../models/ride_models.dart';
import '../state/ride_scope.dart';
import 'ride_widgets.dart';

/// Screen 4: Pelanggan Pilih Layanan & Konfirmasi (CUS-04).
class RideConfirmScreen extends StatefulWidget {
  const RideConfirmScreen({super.key, this.initialService});

  final RideServiceType? initialService;

  @override
  State<RideConfirmScreen> createState() => _RideConfirmScreenState();
}

class _RideConfirmScreenState extends State<RideConfirmScreen> {
  bool _initialized = false;
  RideServiceType _selectedService = RideServiceType.ojek;
  PromoQuote? _promoQuote;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final ride = RideScope.of(context);
    _selectedService = widget.initialService ?? ride.draft.service;
  }

  Future<void> _handleOrder() async {
    final ride = RideScope.of(context);
    if (ride.isSubmitting) return;

    ride.setService(_selectedService);
    final order = await ride.createOrder(
      promoDiscount: _promoQuote?.discount ?? 0,
      promoCode: _promoQuote?.promo.code,
    );
    if (!mounted || order == null) return;
    context.push('/ride/searching/${order.id}');
  }

  @override
  Widget build(BuildContext context) {
    final ride = RideScope.of(context);
    final draft = ride.draft;

    if (!draft.hasRoute) {
      return RideScreenShell(
        spec: CustomerRoutes.inventory[3],
        headline: 'Pilih Layanan & Konfirmasi',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EmptyStateView(
              title: 'Rute belum lengkap',
              description:
                  'Tentukan titik jemput dan tujuan terlebih dahulu sebelum '
                  'memilih layanan.',
              icon: Icons.route_outlined,
              actionLabel: 'Tentukan Tujuan',
              onAction: () => context.go(CustomerRoutes.rideDestination),
            ),
          ],
        ),
      );
    }

    final fare = ride.previewFare(_selectedService);
    final payable = _promoQuote?.total ?? fare.totalFare;
    final ctaLabel = 'Pesan ${_selectedService.label}';

    return RideScreenShell(
      spec: CustomerRoutes.inventory[3],
      headline: 'Pilih Layanan & Konfirmasi',
      subtitle:
          'Pilih Ojek atau Mobil. Perkiraan biaya di bawah adalah simulasi '
          'lokal, bukan tarif resmi.',
      bottomBar: AppPrimaryButton(
        key: const Key('ride_confirm_order'),
        label: '$ctaLabel · ${formatRupiah(payable)} (demo)',
        icon: Icons.check_circle_outline,
        isLoading: ride.isSubmitting,
        onPressed: ride.isSubmitting ? null : _handleOrder,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RideRouteSummary(
            pickup: draft.pickup!,
            destination: draft.destination!,
          ),
          const SizedBox(height: AppSpacing.lg),
          const AppMapStubView(height: 160),
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(title: 'Pilih layanan'),
          const SizedBox(height: AppSpacing.sm),
          RideVehicleOptionTile(
            key: const Key('ride_service_ojek'),
            service: RideServiceType.ojek,
            isSelected: _selectedService == RideServiceType.ojek,
            fare: ride.previewFare(RideServiceType.ojek),
            onTap: () {
              setState(() {
                _selectedService = RideServiceType.ojek;
                _promoQuote = null;
              });
              ride.setService(RideServiceType.ojek);
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          RideVehicleOptionTile(
            key: const Key('ride_service_mobil'),
            service: RideServiceType.mobil,
            isSelected: _selectedService == RideServiceType.mobil,
            fare: ride.previewFare(RideServiceType.mobil),
            onTap: () {
              setState(() {
                _selectedService = RideServiceType.mobil;
                _promoQuote = null;
              });
              ride.setService(RideServiceType.mobil);
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          RideFareCard(fare: fare),
          const SizedBox(height: AppSpacing.md),
          PromoEntryCard(
            service: _selectedService == RideServiceType.ojek
                ? PaymentService.ojek
                : PaymentService.mobil,
            subtotal: fare.totalFare,
            onQuoteChanged: (quote) => setState(() => _promoQuote = quote),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.payments_outlined,
                      size: 20,
                      color: AppColors.navyPrimary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    const Expanded(
                      child: Text(
                        'Metode pembayaran',
                        style: AppTypography.titleSm,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Tunai, dibayar setelah perjalanan selesai. '
                  'QRIS/E-Wallet mengikuti tahap pembayaran.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.charcoalMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                const StatusBadge(
                  label: 'Belum dibayar',
                  icon: Icons.schedule,
                  tone: StatusTone.warning,
                ),
              ],
            ),
          ),
          if (ride.error != null) ...[
            const SizedBox(height: AppSpacing.md),
            ErrorStateView(
              title: 'Pesanan belum dibuat',
              message: ride.error!,
              onRetry: ride.clearError,
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          const RideNoticeCard(
            icon: Icons.info_outline,
            title: 'Batas demo',
            message:
                'Pesanan ini hanya tersimpan di memori aplikasi. Tidak ada '
                'backend, pembayaran, atau matching Driver nyata.',
          ),
        ],
      ),
    );
  }
}
