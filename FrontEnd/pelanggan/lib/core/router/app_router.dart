import 'package:go_router/go_router.dart';

import '../state/customer_session_controller.dart';
import '../../features/account/presentation/customer_account_backend_screen.dart';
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
import '../../features/home/presentation/customer_backend_screen.dart';
import '../../features/help/presentation/help_center_screen.dart';
import '../../features/orders/presentation/customer_order_screens.dart';
import '../../features/notifications/presentation/customer_notifications_backend_screen.dart';
import '../../features/promo/presentation/promo_list_screen.dart';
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
          switch (spec.path) {
            case CustomerRoutes.splash:
              return SplashScreen(splashDelay: splashDelay);
            case CustomerRoutes.login:
              return const LoginOtpScreen();
            case CustomerRoutes.home:
              return const CustomerBackendScreen(title: 'Beranda Pelanggan');
            case CustomerRoutes.rideDestination:
            case CustomerRoutes.rideConfirm:
              return CustomerOrderScreen(
                initialServiceCode: state.uri.queryParameters['service'],
              );
            case CustomerRoutes.activity:
              return const CustomerOrdersScreen();
            case CustomerRoutes.activityDetailPattern:
            case CustomerRoutes.rideSearchingPattern:
            case CustomerRoutes.ridePickupPattern:
            case CustomerRoutes.rideInTripPattern:
              return CustomerOrderDetailScreen(
                orderId: state.pathParameters['orderId'] ?? 'unknown',
                screenTitle: switch (spec.path) {
                  CustomerRoutes.rideSearchingPattern => 'Mencari Driver',
                  CustomerRoutes.ridePickupPattern => 'Pelacakan Perjalanan',
                  CustomerRoutes.rideInTripPattern => 'Perjalanan Berlangsung',
                  _ => 'Detail Pesanan',
                },
              );
            case CustomerRoutes.rideCompletedPattern:
              return CustomerRideCompletedScreen(
                orderId: state.pathParameters['orderId'] ?? 'unknown',
              );
            case CustomerRoutes.rideCancelPattern:
              return CustomerRideCancelScreen(
                orderId: state.pathParameters['orderId'] ?? 'unknown',
              );
            case CustomerRoutes.account:
              return const CustomerAccountBackendScreen();
            case CustomerRoutes.notifications:
              return const CustomerNotificationsBackendScreen();
            case CustomerRoutes.locationPermission:
              return const LocationPermissionScreen();
            case CustomerRoutes.foodMerchants:
              return const FoodMerchantsScreen();
            case CustomerRoutes.foodMerchantDetailPattern:
              return FoodMerchantDetailScreen(
                merchantId: state.pathParameters['merchantId'] ?? '',
              );
            case CustomerRoutes.foodCheckout:
              return const FoodCheckoutScreen();
            case CustomerRoutes.foodOrderStatusPattern:
              return FoodOrderStatusScreen(
                orderId: state.pathParameters['orderId'] ?? 'unknown',
              );
            case CustomerRoutes.deliveryCreate:
              return const DeliveryCreateScreen();
            case CustomerRoutes.deliveryConfirm:
              return const DeliveryConfirmScreen();
            case CustomerRoutes.deliveryOrderStatusPattern:
              return DeliveryOrderStatusScreen(
                orderId: state.pathParameters['orderId'] ?? 'unknown',
              );
            case CustomerRoutes.promos:
              return const PromoListScreen();
            case CustomerRoutes.paymentQrisPattern:
            case CustomerRoutes.paymentEWalletPattern:
            case CustomerRoutes.paymentStatusPattern:
              return CustomerOrderDetailScreen(
                orderId: state.pathParameters['orderId'] ?? 'unknown',
                screenTitle: 'Status Pembayaran',
              );
            case CustomerRoutes.help:
              return HelpCenterScreen(
                orderId: state.uri.queryParameters['orderId'],
              );
            default:
              return CustomerBackendScreen(title: _featureTitle(spec.path));
          }
        },
      );
    }).toList(),
  );
}

String _featureTitle(String path) {
  if (path.contains('activity') || path.contains('orders')) {
    return 'Riwayat Pesanan';
  }
  if (path.contains('account')) return 'Akun Pelanggan';
  if (path.contains('notification')) return 'Notifikasi';
  if (path.contains('payment')) return 'Pembayaran';
  if (path.contains('promo')) return 'Promo';
  if (path.contains('food') || path.contains('merchant')) {
    return 'Pesan Makanan';
  }
  if (path.contains('delivery')) return 'Kirim Barang';
  if (path.contains('ride') || path.contains('trip')) return 'Perjalanan';
  if (path.contains('help')) return 'Bantuan';
  return 'Layanan Pelanggan';
}
