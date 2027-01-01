import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/config/app_config.dart';
import 'core/network/api_client.dart';
import 'core/router/app_router.dart';
import 'core/router/customer_routes.dart';
import 'core/state/customer_session_controller.dart';
import 'core/state/customer_session_scope.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_radius.dart';
import 'core/theme/app_spacing.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_typography.dart';
import 'features/account/state/account_controller.dart';
import 'features/account/state/account_scope.dart';
import 'features/delivery/state/delivery_controller.dart';
import 'features/delivery/state/delivery_scope.dart';
import 'features/food/state/food_controller.dart';
import 'features/food/state/food_scope.dart';
import 'features/payment/state/payment_controller.dart';
import 'features/payment/state/payment_scope.dart';
import 'features/promo/state/promo_controller.dart';
import 'features/promo/state/promo_scope.dart';
import 'features/ride/state/ride_controller.dart';
import 'features/ride/state/ride_scope.dart';

class PelangganApp extends StatefulWidget {
  const PelangganApp({
    super.key,
    this.initialLocation,
    this.sessionController,
    this.rideController,
    this.foodController,
    this.deliveryController,
    this.paymentController,
    this.promoController,
    this.accountController,
    this.splashDelay = const Duration(milliseconds: 350),
    this.showReadinessScreen = false,
  });

  final String? initialLocation;
  final CustomerSessionController? sessionController;
  final RideController? rideController;
  final FoodController? foodController;
  final DeliveryController? deliveryController;
  final PaymentController? paymentController;
  final PromoController? promoController;
  final CustomerAccountController? accountController;
  final Duration splashDelay;
  final bool showReadinessScreen;

  @override
  State<PelangganApp> createState() => _PelangganAppState();
}

class _PelangganAppState extends State<PelangganApp> {
  late final bool _ownsSessionController = widget.sessionController == null;
  late final CustomerSessionController _sessionController =
      widget.sessionController ?? CustomerSessionController();
  late final bool _ownsRideController = widget.rideController == null;
  late final RideController _rideController =
      widget.rideController ??
      RideController(
        isBackendSession: () => _sessionController.hasBackendSession,
      );
  late final bool _ownsFoodController = widget.foodController == null;
  late final FoodController _foodController =
      widget.foodController ??
      FoodController(
        hasBackendSession: () => _sessionController.hasBackendSession,
      );
  late final bool _ownsDeliveryController = widget.deliveryController == null;
  late final DeliveryController _deliveryController =
      widget.deliveryController ??
      DeliveryController(
        hasBackendSession: () => _sessionController.hasBackendSession,
      );
  late final bool _ownsPaymentController = widget.paymentController == null;
  late final PaymentController _paymentController =
      widget.paymentController ?? PaymentController();
  late final bool _ownsPromoController = widget.promoController == null;
  late final PromoController _promoController =
      widget.promoController ?? PromoController();
  late final bool _ownsAccountController = widget.accountController == null;
  late final CustomerAccountController _accountController =
      widget.accountController ?? CustomerAccountController();
  late final GoRouter _router = createCustomerRouter(
    sessionController: _sessionController,
    initialLocation: widget.initialLocation ?? CustomerRoutes.splash,
    splashDelay: widget.splashDelay,
  );

  Future<void> _logoutDemo() async {
    _rideController.resetDemoRide();
    _foodController.resetDemoFood();
    _deliveryController.resetDemoDelivery();
    _paymentController.resetDemoPayment();
    _promoController.resetDemoPromo();
    _accountController.resetDemoAccount();
    await _sessionController.logoutDemo();
  }

  @override
  void dispose() {
    _router.dispose();
    if (_ownsSessionController) _sessionController.dispose();
    if (_ownsRideController) _rideController.dispose();
    if (_ownsFoodController) _foodController.dispose();
    if (_ownsDeliveryController) _deliveryController.dispose();
    if (_ownsPaymentController) _paymentController.dispose();
    if (_ownsPromoController) _promoController.dispose();
    if (_ownsAccountController) _accountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.showReadinessScreen) {
      return MaterialApp(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const _ServiceReadinessScreen(
          title: 'Aplikasi Pelanggan',
          services: 'Masuk, pemesanan, perjalanan, dan pembayaran',
        ),
      );
    }

    return CustomerSessionScope(
      controller: _sessionController,
      onLogout: _logoutDemo,
      child: RideScope(
        controller: _rideController,
        child: FoodScope(
          controller: _foodController,
          child: DeliveryScope(
            controller: _deliveryController,
            child: PaymentScope(
              controller: _paymentController,
              child: PromoScope(
                controller: _promoController,
                child: CustomerAccountScope(
                  controller: _accountController,
                  child: MaterialApp.router(
                    title: AppConfig.appName,
                    debugShowCheckedModeBanner: false,
                    theme: AppTheme.light,
                    routerConfig: _router,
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

class _ServiceReadinessScreen extends StatefulWidget {
  const _ServiceReadinessScreen({required this.title, required this.services});

  final String title;
  final String services;

  @override
  State<_ServiceReadinessScreen> createState() =>
      _ServiceReadinessScreenState();
}

class _ServiceReadinessScreenState extends State<_ServiceReadinessScreen> {
  bool _checking = false;
  String _status = 'Belum terhubung ke layanan backend.';

  Future<void> _checkBackend() async {
    setState(() {
      _checking = true;
      _status = 'Memeriksa koneksi…';
    });
    final client = ApiClient();
    try {
      await client.get('/ready');
      if (mounted) {
        setState(
          () => _status =
              'Backend siap. Fitur aplikasi menunggu penyambungan alur API.',
        );
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _status = error.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _status = 'Backend belum dapat dijangkau. Periksa alamat server dan koneksi.',
        );
      }
    } finally {
      await client.close();
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.directions_bike,
                      size: 36,
                      color: AppColors.navyPrimary,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(widget.title, style: AppTypography.headlineMd),
                    const SizedBox(height: AppSpacing.md),
                    const Text(
                      'Aplikasi berhasil dibuka. Layanan akun dan transaksi '
                      'belum aktif karena API/backend belum siap.',
                      style: AppTypography.bodyMd,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.warmWell,
                        borderRadius: AppRadius.cardBorder,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Fitur menunggu: ${widget.services}',
                            style: AppTypography.labelMd,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(_status, style: AppTypography.bodySmall),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _checking ? null : _checkBackend,
                        icon: _checking
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.wifi_tethering),
                        label: Text(
                          _checking ? 'Memeriksa' : 'Periksa koneksi',
                        ),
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
  );
}
