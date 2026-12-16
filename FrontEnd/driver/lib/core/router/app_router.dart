import 'package:go_router/go_router.dart';

import '../../features/account/presentation/driver_account_screens.dart';
import '../../features/auth/presentation/driver_auth_screens.dart';
import '../../features/driver/state/driver_app_controller.dart';
import '../../features/history/presentation/driver_history_screens.dart';
import '../../features/home/driver_home_screen.dart';
import '../../features/onboarding/presentation/driver_onboarding_screens.dart';
import '../../features/orders/presentation/driver_order_screens.dart';
import 'driver_routes.dart';

GoRouter createDriverRouter({
  required DriverAppController controller,
  String initialLocation = DriverRoutes.splash,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: controller,
    redirect: (context, state) {
      final path = state.uri.path;
      final isPublic =
          path == DriverRoutes.splash ||
          path == DriverRoutes.login ||
          path == DriverRoutes.register ||
          path == DriverRoutes.otp;
      if (!controller.isAuthenticated && !isPublic) {
        return Uri(
          path: DriverRoutes.login,
          queryParameters: {'from': state.uri.toString()},
        ).toString();
      }
      if (controller.isAuthenticated &&
          (path == DriverRoutes.login ||
              path == DriverRoutes.register ||
              path == DriverRoutes.otp ||
              path == DriverRoutes.splash)) {
        return DriverRoutes.home;
      }
      return null;
    },
    routes: DriverRoutes.inventory.map((spec) {
      return GoRoute(
        path: spec.path,
        name: spec.code,
        builder: (context, state) {
          final param =
              state.pathParameters['orderId'] ??
              state.pathParameters['offerId'];
          return switch (spec.path) {
            DriverRoutes.splash => const DriverSplashScreen(),
            DriverRoutes.login => const DriverLoginScreen(),
            DriverRoutes.register => const DriverRegistrationScreen(),
            DriverRoutes.otp => const DriverOtpScreen(),
            DriverRoutes.profileDocuments =>
              const DriverProfileDocumentsScreen(),
            DriverRoutes.vehicles => const DriverVehiclesScreen(),
            DriverRoutes.verificationStatus => const DriverVerificationScreen(),
            DriverRoutes.home => const DriverHomeScreen(),
            DriverRoutes.offerDetailPattern => DriverOfferScreen(
              offerId: state.pathParameters['offerId'] ?? 'unknown',
            ),
            DriverRoutes.tripPickupPattern => DriverPickupScreen(
              orderId: param ?? 'unknown',
            ),
            DriverRoutes.tripInTripPattern => DriverInTripScreen(
              orderId: param ?? 'unknown',
            ),
            DriverRoutes.tripSummaryPattern => DriverTripSummaryScreen(
              orderId: param ?? 'unknown',
            ),
            DriverRoutes.history => const DriverHistoryScreen(),
            DriverRoutes.historyDetailPattern => DriverHistoryDetailScreen(
              orderId: param ?? 'unknown',
            ),
            DriverRoutes.earnings => const DriverEarningsScreen(),
            DriverRoutes.account => const DriverAccountScreen(),
            DriverRoutes.help => const DriverHelpScreen(),
            DriverRoutes.notifications => const DriverNotificationsScreen(),
            _ => throw StateError(
              'No screen builder registered for ${spec.path}.',
            ),
          };
        },
      );
    }).toList(),
  );
}
