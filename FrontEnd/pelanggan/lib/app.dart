import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/config/app_config.dart';
import 'core/router/app_router.dart';
import 'core/router/customer_routes.dart';
import 'core/state/customer_session_controller.dart';
import 'core/state/customer_session_scope.dart';
import 'core/theme/app_theme.dart';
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

  @override
  State<PelangganApp> createState() => _PelangganAppState();
}

class _PelangganAppState extends State<PelangganApp> {
  late final bool _ownsController = widget.sessionController == null;
  late final CustomerSessionController _sessionController =
      widget.sessionController ?? CustomerSessionController();

  late final bool _ownsRideController = widget.rideController == null;
  late final RideController _rideController =
      widget.rideController ?? RideController();

  late final bool _ownsFoodController = widget.foodController == null;
  late final FoodController _foodController =
      widget.foodController ?? FoodController();

  late final bool _ownsDeliveryController = widget.deliveryController == null;
  late final DeliveryController _deliveryController =
      widget.deliveryController ?? DeliveryController();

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
    if (_ownsController) {
      _sessionController.dispose();
    }
    if (_ownsRideController) {
      _rideController.dispose();
    }
    if (_ownsFoodController) {
      _foodController.dispose();
    }
    if (_ownsDeliveryController) {
      _deliveryController.dispose();
    }
    if (_ownsPaymentController) _paymentController.dispose();
    if (_ownsPromoController) _promoController.dispose();
    if (_ownsAccountController) _accountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
