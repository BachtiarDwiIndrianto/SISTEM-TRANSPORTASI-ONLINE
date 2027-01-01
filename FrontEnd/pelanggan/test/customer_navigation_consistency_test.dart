import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pelanggan/app.dart';
import 'package:pelanggan/core/network/api_client.dart';
import 'package:pelanggan/core/router/customer_routes.dart';
import 'package:pelanggan/core/state/customer_session_controller.dart';
import 'package:pelanggan/core/state/customer_session_scope.dart';
import 'package:pelanggan/core/theme/app_theme.dart';
import 'package:pelanggan/core/widgets/app_bottom_nav.dart';
import 'package:pelanggan/core/widgets/app_buttons.dart';
import 'package:pelanggan/features/account/presentation/customer_account_backend_screen.dart';
import 'package:pelanggan/features/auth/models/customer_profile.dart';
import 'package:pelanggan/features/common/unavailable_feature_screen.dart';
import 'package:pelanggan/features/home/presentation/customer_backend_screen.dart';
import 'package:pelanggan/features/notifications/presentation/customer_notifications_backend_screen.dart';
import 'package:pelanggan/features/orders/presentation/customer_order_screens.dart';

CustomerSessionController _signedInSession() => CustomerSessionController(
  initialProfile: const CustomerProfile(
    id: 'cust-nav-01',
    name: 'Siti Rahma',
    phone: '081234567890',
    email: 'siti@example.com',
  ),
);

Widget _buildRouterApp({
  Key? key,
  required CustomerSessionController session,
  String initialLocation = CustomerRoutes.home,
  bool servicesAvailable = false,
  List<Map<String, Object?>> orders = const [],
  List<Map<String, Object?>> notifications = const [],
  List<Map<String, Object?>> addresses = const [],
  bool failNotifications = false,
  Map<String, Object?>? award,
}) {
  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: CustomerRoutes.home,
        builder: (_, _) => CustomerBackendScreen(
          title: 'Beranda Pelanggan',
          listServices: () async => {
            'data': [
              {
                'serviceId': '1',
                'code': 'OJEK',
                'name': 'Ojek',
                'isAvailableForNewOrders': servicesAvailable,
              },
              {
                'serviceId': '2',
                'code': 'MOBIL',
                'name': 'Mobil',
                'isAvailableForNewOrders': servicesAvailable,
              },
            ],
          },
          listOrders: () async => {'data': orders},
        ),
      ),
      GoRoute(
        path: CustomerRoutes.activity,
        builder: (_, _) =>
            CustomerOrdersScreen(listOrders: () async => {'data': orders}),
      ),
      GoRoute(
        path: CustomerRoutes.activityDetailPattern,
        builder: (_, state) => CustomerOrderDetailScreen(
          orderId: state.pathParameters['orderId'] ?? '1',
          getOrder: (orderId) async => {
            'id': orderId,
            'publicId': 'ORD-001',
            'serviceCode': 'OJEK',
            'status': 'COMPLETED',
            'paymentMethod': 'CASH',
            'paymentStatus': 'PAID',
            'amount': 15000,
            'history': <Object?>[],
          },
          getTracking: (_) async => <String, Object?>{},
        ),
      ),
      GoRoute(
        path: CustomerRoutes.account,
        builder: (_, _) => CustomerAccountBackendScreen(
          getProfile: () async => {
            'name': 'Siti Rahma',
            'phone': '081234567890',
          },
          listAddresses: () async => {'data': addresses},
          getWallet: () async => {'balance': 0, 'transactions': const []},
          getAward: () async => {
            'award': award,
            'reason': award == null ? 'SPK_NOT_READY' : null,
          },
        ),
      ),
      GoRoute(
        path: CustomerRoutes.notifications,
        builder: (_, _) => CustomerNotificationsBackendScreen(
          listNotifications: () async {
            if (failNotifications) {
              throw const ApiException(
                statusCode: 503,
                code: 'NOTIF_DOWN',
                message: 'Server notifikasi sibuk.',
              );
            }
            return {'data': notifications};
          },
        ),
      ),
      GoRoute(
        path: CustomerRoutes.rideDestination,
        builder: (_, _) => CustomerOrderScreen(
          listServices: () async => {
            'data': [
              {
                'serviceId': '1',
                'code': 'OJEK',
                'name': 'Ojek',
                'isAvailableForNewOrders': servicesAvailable,
              },
            ],
          },
          listAddresses: () async => {'data': addresses},
          enableInitialDeviceLocation: false,
          showMapTiles: false,
        ),
      ),
      GoRoute(
        path: CustomerRoutes.foodMerchants,
        builder: (_, _) => const UnavailableFeatureScreen(
          title: 'Pesan Makanan',
          message: 'Layanan Makanan belum dibuka.',
        ),
      ),
    ],
  );

  return CustomerSessionScope(
    key: key,
    controller: session,
    onLogout: session.logoutDemo,
    child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
  );
}

void main() {
  testWidgets(
    'Primary tabs keep CustomerBottomNav visible and navigate without dead ends',
    (tester) async {
      final session = _signedInSession();
      addTearDown(session.dispose);

      await tester.pumpWidget(
        _buildRouterApp(
          session: session,
          servicesAvailable: true,
          orders: const [
            {
              'id': '101',
              'publicId': 'ORD-101',
              'serviceCode': 'OJEK',
              'status': 'COMPLETED',
              'createdAt': '2026-12-17T10:00:00.000Z',
            },
          ],
          addresses: const [
            {
              'label': 'Rumah',
              'addressLine': 'Jl. Melati No. 10',
              'isFavorite': true,
            },
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CustomerBottomNav), findsOneWidget);
      expect(find.text('Halo, Siti Rahma'), findsOneWidget);
      expect(find.text('Tersedia'), findsNWidgets(2));
      expect(
        find.textContaining('Tarif Ojek dan Mobil masih menunggu persetujuan'),
        findsNothing,
      );

      // Push notifications from Home and pop back cleanly via AppBackButton.
      await tester.scrollUntilVisible(
        find.bySemanticsLabel('Notifikasi pelanggan'),
        -200,
      );
      await tester.tap(find.bySemanticsLabel('Notifikasi pelanggan'));
      await tester.pumpAndSettle();
      expect(find.text('Notifikasi'), findsOneWidget);
      expect(find.text('Belum ada notifikasi'), findsOneWidget);
      expect(find.byType(AppBackButton), findsOneWidget);

      await tester.tap(find.byType(AppBackButton));
      await tester.pumpAndSettle();
      expect(find.text('Halo, Siti Rahma'), findsOneWidget);

      // Switch to Aktivitas via BottomNav, open order detail, and return.
      await tester.tap(find.text('Aktivitas'));
      await tester.pumpAndSettle();
      expect(find.byType(CustomerBottomNav), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Aktivitas'),
        ),
        findsOneWidget,
      );
      expect(find.text('ORD-101 · Ojek'), findsOneWidget);

      await tester.tap(find.text('ORD-101 · Ojek'));
      await tester.pumpAndSettle();
      expect(find.text('Detail Pesanan'), findsOneWidget);
      expect(find.byType(AppBackButton), findsOneWidget);

      await tester.tap(find.byType(AppBackButton));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Aktivitas'),
        ),
        findsOneWidget,
      );

      // Switch to Akun via BottomNav.
      await tester.tap(find.text('Akun'));
      await tester.pumpAndSettle();
      expect(find.byType(CustomerBottomNav), findsOneWidget);
      expect(find.text('Siti Rahma'), findsOneWidget);

      // Return to Beranda via BottomNav.
      await tester.tap(find.text('Beranda'));
      await tester.pumpAndSettle();
      expect(find.text('Halo, Siti Rahma'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Direct deep link to sub-pages provides working AppBackButton fallback',
    (tester) async {
      final session = _signedInSession();
      addTearDown(session.dispose);

      // Deep link straight to order detail without prior stack -> falls back to Aktivitas.
      await tester.pumpWidget(
        _buildRouterApp(
          session: session,
          initialLocation: '${CustomerRoutes.activity}/42',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Detail Pesanan'), findsOneWidget);

      await tester.tap(find.byType(AppBackButton));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Aktivitas'),
        ),
        findsOneWidget,
      );
      expect(find.byType(CustomerBottomNav), findsOneWidget);

      // Deep link straight to order creation -> falls back to Beranda.
      await tester.pumpWidget(
        _buildRouterApp(
          key: const ValueKey('deep-link-ride'),
          session: session,
          initialLocation: CustomerRoutes.rideDestination,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Pesan Ojek atau Mobil'), findsOneWidget);
      expect(find.text('Cek estimasi tarif'), findsOneWidget);

      await tester.tap(find.byType(AppBackButton));
      await tester.pumpAndSettle();
      expect(find.text('Halo, Siti Rahma'), findsOneWidget);
    },
  );

  testWidgets(
    'Pending tariff banner shows only when services are unavailable, and error/empty states render cleanly at 320px',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final session = _signedInSession();
      addTearDown(session.dispose);

      await tester.pumpWidget(
        _buildRouterApp(
          session: session,
          servicesAvailable: false,
          failNotifications: true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.textContaining('Tarif Ojek dan Mobil masih menunggu persetujuan'),
        200,
      );
      expect(
        find.textContaining('Tarif Ojek dan Mobil masih menunggu persetujuan'),
        findsOneWidget,
      );
      final emptyOrders = find.textContaining('Belum ada pesanan.');
      await tester.scrollUntilVisible(emptyOrders, 200);
      expect(emptyOrders, findsOneWidget);

      await tester.scrollUntilVisible(
        find.bySemanticsLabel('Notifikasi pelanggan'),
        -200,
      );
      await tester.tap(find.bySemanticsLabel('Notifikasi pelanggan'));
      await tester.pumpAndSettle();
      expect(find.text('Notifikasi belum termuat'), findsOneWidget);
      expect(find.text('Server notifikasi sibuk.'), findsOneWidget);
      expect(find.text('Coba lagi'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'PelangganApp food route opens the local demo and returns to Beranda',
    (tester) async {
      final session = _signedInSession();
      addTearDown(session.dispose);

      await tester.pumpWidget(
        PelangganApp(
          initialLocation: CustomerRoutes.foodMerchants,
          sessionController: session,
          splashDelay: Duration.zero,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Makanan'), findsOneWidget);
      expect(find.textContaining('Katalog merchant demo'), findsOneWidget);
      expect(find.byTooltip('Kembali'), findsOneWidget);
      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();
      expect(find.text('Halo, Siti Rahma'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'SPK award badge fails closed and appears only for a top-ranked award',
    (tester) async {
      final session = _signedInSession();
      addTearDown(session.dispose);

      await tester.pumpWidget(
        _buildRouterApp(
          session: session,
          initialLocation: CustomerRoutes.account,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pelanggan Terbaik'), findsNothing);
      expect(find.text('Driver Terbaik'), findsNothing);

      final awardedSession = _signedInSession();
      addTearDown(awardedSession.dispose);
      await tester.pumpWidget(
        _buildRouterApp(
          key: const ValueKey('awarded-profile'),
          session: awardedSession,
          initialLocation: CustomerRoutes.account,
          award: const {'title': 'Pelanggan Terbaik', 'rank': 1},
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pelanggan Terbaik'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
