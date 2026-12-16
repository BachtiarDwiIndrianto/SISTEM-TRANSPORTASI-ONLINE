import 'package:go_router/go_router.dart';

import '../state/customer_session_controller.dart';
import '../../features/account/presentation/account_screen.dart';
import '../../features/account/models/account_models.dart';
import '../../features/activity/presentation/activity_detail_screen.dart';
import '../../features/activity/presentation/activity_screen.dart';
import '../../features/auth/presentation/location_permission_screen.dart';
import '../../features/auth/presentation/login_otp_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/delivery/presentation/delivery_confirm_screen.dart';
import '../../features/delivery/presentation/delivery_create_screen.dart';
import '../../features/delivery/presentation/delivery_order_status_screen.dart';
import '../../features/food/presentation/food_checkout_screen.dart';
import '../../features/food/presentation/food_merchant_detail_screen.dart';
import '../../features/food/presentation/food_merchants_screen.dart';
import '../../features/food/presentation/food_order_status_screen.dart';
import '../../features/help/presentation/help_center_screen.dart';
import '../../features/home/customer_home_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/payment/models/payment_models.dart';
import '../../features/payment/presentation/payment_screens.dart';
import '../../features/promo/presentation/promo_list_screen.dart';
import '../../features/ride/models/ride_models.dart';
import '../../features/ride/presentation/ride_cancel_screen.dart';
import '../../features/ride/presentation/ride_completed_screen.dart';
import '../../features/ride/presentation/ride_confirm_screen.dart';
import '../../features/ride/presentation/ride_destination_screen.dart';
import '../../features/ride/presentation/ride_in_trip_screen.dart';
import '../../features/ride/presentation/ride_pickup_screen.dart';
import '../../features/ride/presentation/ride_searching_screen.dart';
import 'customer_routes.dart';

GoRouter createCustomerRouter({
  required CustomerSessionController sessionController,
  String initialLocation = CustomerRoutes.splash,
  Duration splashDelay = const Duration(milliseconds: 350),
}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: sessionController,
    redirect: (context, state) {
      if (CustomerRoutes.isPublicPath(state.uri.path)) return null;
      if (sessionController.isAuthenticated) return null;
      if (sessionController.isLoggingOut) return CustomerRoutes.login;

      return Uri(
        path: CustomerRoutes.login,
        queryParameters: {'from': state.uri.toString()},
      ).toString();
    },
    routes: CustomerRoutes.inventory.map((spec) {
      return GoRoute(
        path: spec.path,
        name: spec.routeName,
        builder: (context, state) {
          final orderId = state.pathParameters['orderId'] ?? 'unknown';
          final initialService = RideServiceType.tryParse(
            state.uri.queryParameters['service'],
          );

          switch (spec.path) {
            case CustomerRoutes.splash:
              return SplashScreen(splashDelay: splashDelay);
            case CustomerRoutes.login:
              return const LoginOtpScreen();
            case CustomerRoutes.locationPermission:
              return const LocationPermissionScreen();
            case CustomerRoutes.home:
              return const CustomerHomeScreen();
            case CustomerRoutes.rideDestination:
              return RideDestinationScreen(
                initialService: initialService,
                initialAddress: state.extra is SavedAddress
                    ? state.extra! as SavedAddress
                    : null,
              );
            case CustomerRoutes.rideConfirm:
              return RideConfirmScreen(initialService: initialService);
            case CustomerRoutes.rideSearchingPattern:
              return RideSearchingScreen(orderId: orderId);
            case CustomerRoutes.ridePickupPattern:
              return RidePickupScreen(orderId: orderId);
            case CustomerRoutes.rideInTripPattern:
              return RideInTripScreen(orderId: orderId);
            case CustomerRoutes.rideCancelPattern:
              return RideCancelScreen(orderId: orderId);
            case CustomerRoutes.rideCompletedPattern:
              return RideCompletedScreen(orderId: orderId);
            case CustomerRoutes.foodMerchants:
              return const FoodMerchantsScreen();
            case CustomerRoutes.foodMerchantDetailPattern:
              return FoodMerchantDetailScreen(
                merchantId: state.pathParameters['merchantId'] ?? 'unknown',
              );
            case CustomerRoutes.foodCheckout:
              return const FoodCheckoutScreen();
            case CustomerRoutes.foodOrderStatusPattern:
              return FoodOrderStatusScreen(orderId: orderId);
            case CustomerRoutes.deliveryCreate:
              return const DeliveryCreateScreen();
            case CustomerRoutes.deliveryConfirm:
              return const DeliveryConfirmScreen();
            case CustomerRoutes.deliveryOrderStatusPattern:
              return DeliveryOrderStatusScreen(orderId: orderId);
            case CustomerRoutes.promos:
              return const PromoListScreen();
            case CustomerRoutes.activity:
              return const CustomerActivityScreen();
            case CustomerRoutes.activityDetailPattern:
              return CustomerActivityDetailScreen(orderId: orderId);
            case CustomerRoutes.account:
              return const CustomerAccountScreen();
            case CustomerRoutes.help:
              return HelpCenterScreen(
                orderId: state.uri.queryParameters['orderId'],
              );
            case CustomerRoutes.notifications:
              return const NotificationsScreen();
            case CustomerRoutes.paymentStatusPattern:
              return PaymentStatusScreen(
                orderId: orderId,
                service: PaymentServiceX.tryParse(
                  state.uri.queryParameters['service'],
                ),
                amount: int.tryParse(state.uri.queryParameters['amount'] ?? ''),
                serviceCompleted: state.uri.queryParameters['ready'] == 'true',
              );
            case CustomerRoutes.paymentQrisPattern:
              return PaymentAttemptScreen(
                orderId: orderId,
                method: PaymentMethod.qrisDemo,
              );
            case CustomerRoutes.paymentEWalletPattern:
              return PaymentAttemptScreen(
                orderId: orderId,
                method: PaymentMethod.externalWalletDemo,
              );
            default:
              throw StateError(
                'No Customer screen builder registered for ${spec.path}.',
              );
          }
        },
      );
    }).toList(),
  );
}
