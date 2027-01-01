import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pelanggan/app.dart';
import 'package:pelanggan/core/router/customer_routes.dart';
import 'package:pelanggan/core/state/customer_session_controller.dart';
import 'package:pelanggan/features/account/data/demo_account_repository.dart';
import 'package:pelanggan/features/account/models/account_models.dart';
import 'package:pelanggan/features/account/state/account_controller.dart';
import 'package:pelanggan/features/auth/data/demo_auth_repository.dart';
import 'package:pelanggan/features/auth/models/customer_profile.dart';
import 'package:pelanggan/features/auth/models/demo_auth_models.dart';
import 'package:pelanggan/features/delivery/data/demo_delivery_repository.dart';
import 'package:pelanggan/features/delivery/state/delivery_controller.dart';
import 'package:pelanggan/features/food/data/demo_food_repository.dart';
import 'package:pelanggan/features/food/state/food_controller.dart';
import 'package:pelanggan/features/home/data/demo_home_repository.dart';
import 'package:pelanggan/features/home/data/home_active_order_aggregator.dart';
import 'package:pelanggan/features/payment/models/payment_models.dart';
import 'package:pelanggan/features/payment/state/payment_controller.dart';
import 'package:pelanggan/features/promo/state/promo_controller.dart';
import 'package:pelanggan/features/ride/data/demo_ride_repository.dart';
import 'package:pelanggan/features/ride/models/ride_models.dart';
import 'package:pelanggan/features/ride/state/ride_controller.dart';

const _profile = CustomerProfile(
  id: 'customer-session-test',
  name: 'Session Test',
  phone: '081234567890',
);

CustomerSessionController _session({bool authenticated = false}) {
  return CustomerSessionController(
    authRepository: LocalDemoAuthRepository(
      simulatedDelay: Duration.zero,
      initialAuthenticated: authenticated,
      initialProfile: authenticated ? _profile : null,
    ),
    homeRepository: const LocalDemoHomeRepository(
      simulatedDelay: Duration.zero,
    ),
    initialProfile: authenticated ? _profile : null,
    restoreBackendSession: () async => null,
  );
}

RideController _ride() => RideController(
  repository: LocalDemoRideRepository(
    simulatedDelay: Duration.zero,
    simulatedSearchDelay: Duration.zero,
  ),
);

FoodController _food() => FoodController(
  repository: LocalDemoFoodRepository(simulatedDelay: Duration.zero),
);

DeliveryController _delivery() => DeliveryController(
  repository: LocalDemoDeliveryRepository(simulatedDelay: Duration.zero),
);

CustomerAccountController _account() => CustomerAccountController(
  repository: LocalDemoAccountRepository(clock: DateTime(2026, 12, 10, 9)),
);

Future<void> _signIn(WidgetTester tester) async {
  await tester.enterText(
    find.byKey(const Key('login_phone_input')),
    LocalDemoAuthRepository.defaultDemoPhone,
  );
  await tester.ensureVisible(find.byKey(const Key('login_submit_button')));
  await tester.tap(find.byKey(const Key('login_submit_button')));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Gunakan Kode 123456'));
  await tester.tap(find.text('Gunakan Kode 123456'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.byKey(const Key('otp_verify_button')));
  await tester.tap(find.byKey(const Key('otp_verify_button')));
  await tester.pumpAndSettle();
}

void main() {
  test('all inventory routes are either public or session-protected', () {
    final publicPaths = CustomerRoutes.inventory
        .where((spec) => CustomerRoutes.isPublicPath(spec.path))
        .map((spec) => spec.path)
        .toSet();

    expect(publicPaths, {CustomerRoutes.splash, CustomerRoutes.login});
    for (final spec in CustomerRoutes.inventory) {
      if (CustomerRoutes.isPublicPath(spec.path)) continue;
      expect(
        CustomerRoutes.isProtectedLocation(
          CustomerRoutes.samplePath(spec.path),
        ),
        isTrue,
        reason: spec.path,
      );
    }
    expect(CustomerRoutes.isProtectedLocation(CustomerRoutes.login), isFalse);
    expect(CustomerRoutes.isProtectedLocation(CustomerRoutes.splash), isFalse);
    expect(
      CustomerRoutes.isProtectedLocation('https://example.com/home'),
      isFalse,
    );

    final inventory = CustomerRoutes.inventory;
    expect(inventory, hasLength(27));
    expect(inventory.map((spec) => spec.path).toSet(), hasLength(27));
    expect(inventory.map((spec) => spec.routeName).toSet(), hasLength(27));
  });

  testWidgets('protected deep link opens Login then restores destination', (
    tester,
  ) async {
    final session = _session();
    await tester.pumpWidget(
      PelangganApp(
        initialLocation: '${CustomerRoutes.account}?tab=profile',
        sessionController: session,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke OJEK ONLINE'), findsOneWidget);
    await _signIn(tester);

    expect(session.isAuthenticated, isTrue);
    expect(find.text('Pelanggan: Akun - OJEK ONLINE'), findsWidgets);
  });

  testWidgets('public Login and Splash remain reachable without a session', (
    tester,
  ) async {
    final session = _session();
    await tester.pumpWidget(
      PelangganApp(
        initialLocation: CustomerRoutes.login,
        sessionController: session,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Masuk ke OJEK ONLINE'), findsOneWidget);

    await tester.pumpWidget(
      PelangganApp(
        key: const ValueKey('public-splash'),
        initialLocation: CustomerRoutes.splash,
        sessionController: session,
        splashDelay: const Duration(seconds: 2),
      ),
    );
    await tester.pump();
    expect(find.text('OJEK ONLINE'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Masuk ke OJEK ONLINE'), findsOneWidget);
  });

  testWidgets('logout clears all session-owned demo state before next login', (
    tester,
  ) async {
    final session = _session(authenticated: true);
    final ride = _ride();
    final food = _food();
    final delivery = _delivery();
    final payment = PaymentController();
    final promo = PromoController();
    final account = _account();
    addTearDown(session.dispose);
    addTearDown(ride.dispose);
    addTearDown(food.dispose);
    addTearDown(delivery.dispose);
    addTearDown(payment.dispose);
    addTearDown(promo.dispose);
    addTearDown(account.dispose);

    ride.setPickup(const RideLocation(label: 'Jemput', detail: 'Alamat demo'));
    ride.setDestination(
      const RideLocation(label: 'Tujuan', detail: 'Alamat demo'),
      distanceKm: 3,
    );
    final ojekOrder = await ride.createOrder();
    expect(ojekOrder, isNotNull);
    await ride.searchDriver(ojekOrder!.id);
    expect(ride.startTrip(ojekOrder.id), isTrue);
    expect(ride.completeOrder(ojekOrder.id), isTrue);
    ride.setService(RideServiceType.mobil);
    expect(await ride.createOrder(), isNotNull);
    expect(ride.orders, hasLength(2));

    await food.loadMerchants();
    final merchant = food.merchants.first;
    food.addToCart(food.menuFor(merchant.id).first);
    food.setCheckoutAddress('Alamat Makanan Demo No. 1');
    expect(await food.createOrder(), isNotNull);

    delivery.setPickupAddress('Alamat Jemput Kirim Demo No. 1');
    delivery.setDestinationAddress('Alamat Tujuan Kirim Demo No. 2');
    delivery.setRecipientName('Penerima Demo');
    delivery.setRecipientPhone('081234567890');
    delivery.setPackageDescription('Dokumen Demo');
    expect(await delivery.createOrder(), isNotNull);

    payment.registerOrder(
      const DemoPaymentOrder(
        id: 'payment-session-test',
        service: PaymentService.ojek,
        serviceCompleted: true,
        amount: 20000,
      ),
    );
    expect(
      payment.beginAttempt('payment-session-test', PaymentMethod.qrisDemo),
      isNotNull,
    );
    expect(payment.statusFor('payment-session-test'), PaymentStatus.processing);

    expect(
      promo.apply(
        orderId: 'promo-session-test',
        code: 'HEMAT10',
        service: PaymentService.ojek,
        subtotal: 40000,
        at: DateTime(2026, 12, 10, 9),
      ),
      isNotNull,
    );

    expect(
      account.addAddress(
        label: 'Gudang',
        address: 'Jalan Demo No. 9',
        isFavorite: true,
      ),
      isTrue,
    );
    expect(account.toggleFavorite(account.addresses.first.id), isTrue);
    expect(
      account.submitComplaint(
        category: ComplaintCategory.order,
        message: 'Pesanan demo perlu ditinjau',
      ),
      isTrue,
    );
    expect(account.advanceComplaint(account.complaints.first.id), isTrue);
    account.markAllNotificationsRead();
    expect(account.complaints, isNotEmpty);
    expect(account.notifications, isNotEmpty);
    expect(
      account.notifications.every((notification) => notification.isRead),
      isTrue,
    );

    session.setOfflineSimulated(true);
    await session.loadHomeData();
    expect(session.homeSnapshot, isNotNull);

    await tester.pumpWidget(
      PelangganApp(
        initialLocation: CustomerRoutes.account,
        sessionController: session,
        rideController: ride,
        foodController: food,
        deliveryController: delivery,
        paymentController: payment,
        promoController: promo,
        accountController: account,
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Keluar dari akun demo'), 300);
    await tester.tap(find.byKey(const Key('account_logout')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar').last);
    await tester.pumpAndSettle();

    expect(session.isAuthenticated, isFalse);
    expect(session.currentCustomer, isNull);
    expect(session.homeSnapshot, isNull);
    expect(session.homeError, isNull);
    expect(session.isHomeLoading, isFalse);
    expect(session.locationStatus, DemoLocationStatus.unknown);
    expect(session.isOfflineSimulated, isFalse);
    expect(ride.orders, isEmpty);
    expect(ride.draft.hasRoute, isFalse);
    expect(food.orders, isEmpty);
    expect(food.cart.isEmpty, isTrue);
    expect(food.merchants, isEmpty);
    expect(delivery.orders, isEmpty);
    expect(payment.orderFor('payment-session-test'), isNull);
    expect(payment.attemptsFor('payment-session-test'), isEmpty);
    expect(promo.quoteFor('promo-session-test'), isNull);
    expect(account.addresses, isEmpty);
    expect(account.favoriteAddresses, isEmpty);
    expect(account.complaints, isEmpty);
    expect(account.notifications, isEmpty);
    expect(account.unreadNotificationCount, 0);
    expect(
      HomeActiveOrderAggregator.aggregate(
        rideOrders: ride.orders,
        foodOrders: food.orders,
        deliveryOrders: delivery.orders,
      ),
      isEmpty,
    );
    expect(find.text('Masuk ke OJEK ONLINE'), findsOneWidget);

    await _signIn(tester);
    expect(session.isAuthenticated, isTrue);
    expect(ride.orders, isEmpty);
    expect(food.orders, isEmpty);
    expect(delivery.orders, isEmpty);
    expect(payment.attemptsFor('payment-session-test'), isEmpty);
    expect(account.addresses, isEmpty);
    expect(account.complaints, isEmpty);
    expect(account.notifications, isEmpty);
  });

  testWidgets('authenticated session can open a protected route directly', (
    tester,
  ) async {
    await tester.pumpWidget(
      PelangganApp(
        initialLocation: CustomerRoutes.notifications,
        sessionController: _session(authenticated: true),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pelanggan: Notifikasi - OJEK ONLINE'), findsWidgets);
    expect(find.text('Masuk ke OJEK ONLINE'), findsNothing);
  });
}
