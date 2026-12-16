import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pelanggan/app.dart';
import 'package:pelanggan/core/router/customer_routes.dart';
import 'package:pelanggan/core/state/customer_session_controller.dart';
import 'package:pelanggan/features/auth/data/demo_auth_repository.dart';
import 'package:pelanggan/features/auth/models/customer_profile.dart';
import 'package:pelanggan/features/auth/models/demo_auth_models.dart';
import 'package:pelanggan/features/delivery/data/demo_delivery_repository.dart';
import 'package:pelanggan/features/delivery/models/delivery_models.dart';
import 'package:pelanggan/features/delivery/state/delivery_controller.dart';
import 'package:pelanggan/features/food/data/demo_food_repository.dart';
import 'package:pelanggan/features/food/models/food_models.dart';
import 'package:pelanggan/features/food/state/food_controller.dart';
import 'package:pelanggan/features/home/data/home_active_order_aggregator.dart';
import 'package:pelanggan/features/home/data/demo_home_repository.dart';
import 'package:pelanggan/features/ride/data/demo_ride_repository.dart';
import 'package:pelanggan/features/ride/models/ride_models.dart';
import 'package:pelanggan/features/ride/state/ride_controller.dart';

const _profile = CustomerProfile(
  id: 'home-orders-test',
  name: 'Home Test',
  phone: '081234567890',
);

CustomerSessionController _session() => CustomerSessionController(
  authRepository: LocalDemoAuthRepository(
    simulatedDelay: Duration.zero,
    initialAuthenticated: true,
    initialProfile: _profile,
  ),
  homeRepository: const LocalDemoHomeRepository(simulatedDelay: Duration.zero),
  initialProfile: _profile,
  initialLocationStatus: DemoLocationStatus.allowedDemo,
);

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

Future<RideOrder> _createRide(
  RideController ride, {
  RideServiceType service = RideServiceType.ojek,
}) async {
  ride.setService(service);
  ride.setPickup(
    const RideLocation(label: 'Jemput Demo', detail: 'Alamat jemput'),
  );
  ride.setDestination(
    const RideLocation(label: 'Tujuan Demo', detail: 'Alamat tujuan'),
    distanceKm: 3,
  );
  return (await ride.createOrder())!;
}

Future<FoodOrder> _createFood(FoodController food) async {
  await food.loadMerchants();
  final merchant = food.merchants.first;
  food.addToCart(food.menuFor(merchant.id).first);
  food.setCheckoutAddress('Alamat Makanan Demo No. 1');
  return (await food.createOrder())!;
}

Future<DeliveryOrder> _createDelivery(DeliveryController delivery) async {
  delivery.setPickupAddress('Alamat Jemput Demo No. 1');
  delivery.setDestinationAddress('Alamat Tujuan Demo No. 2');
  delivery.setRecipientName('Penerima Demo');
  delivery.setRecipientPhone('081234567890');
  delivery.setPackageDescription('Paket Demo');
  return (await delivery.createOrder())!;
}

Future<void> _pumpHome(
  WidgetTester tester, {
  required RideController ride,
  required FoodController food,
  required DeliveryController delivery,
}) async {
  await tester.pumpWidget(
    PelangganApp(
      initialLocation: CustomerRoutes.home,
      sessionController: _session(),
      rideController: ride,
      foodController: food,
      deliveryController: delivery,
      splashDelay: Duration.zero,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _showActiveOrders(WidgetTester tester) async {
  await tester.scrollUntilVisible(find.text('1 pesanan aktif'), 240);
}

void main() {
  for (final service in RideServiceType.values) {
    testWidgets(
      'Home displays active ${service.label} order and opens status',
      (tester) async {
        final ride = _ride();
        final food = _food();
        final delivery = _delivery();
        addTearDown(ride.dispose);
        addTearDown(food.dispose);
        addTearDown(delivery.dispose);
        final order = await _createRide(ride, service: service);

        await _pumpHome(tester, ride: ride, food: food, delivery: delivery);
        await _showActiveOrders(tester);

        expect(
          find.descendant(
            of: find.byKey(Key('home_active_order_${service.id}_${order.id}')),
            matching: find.text(service.label),
          ),
          findsOneWidget,
        );
        expect(
          find.text(RideOrderStatus.searchingDriver.label),
          findsOneWidget,
        );
        expect(
          find.byKey(Key('home_active_order_${service.id}_${order.id}')),
          findsOneWidget,
        );

        final card = find.byKey(
          Key('home_active_order_${service.id}_${order.id}'),
        );
        await tester.ensureVisible(card);
        await tester.pumpAndSettle();
        await tester.tap(card);
        await tester.pumpAndSettle();
        expect(
          find.text('Pelanggan: Mencari Driver - OJEK ONLINE'),
          findsWidgets,
        );
      },
    );
  }

  testWidgets('Home displays active Makanan order and opens its status', (
    tester,
  ) async {
    final ride = _ride();
    final food = _food();
    final delivery = _delivery();
    addTearDown(ride.dispose);
    addTearDown(food.dispose);
    addTearDown(delivery.dispose);
    final order = await _createFood(food);

    await _pumpHome(tester, ride: ride, food: food, delivery: delivery);
    await _showActiveOrders(tester);

    expect(
      find.descendant(
        of: find.byKey(Key('home_active_order_FOOD_${order.id}')),
        matching: find.text('Makanan'),
      ),
      findsOneWidget,
    );
    expect(find.text(FoodOrderStatus.received.label), findsOneWidget);
    final card = find.byKey(Key('home_active_order_FOOD_${order.id}'));
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(
      find.text('Pelanggan: Makanan Status Pesanan - OJEK ONLINE'),
      findsWidgets,
    );
  });

  testWidgets('Home displays active Kirim order and opens Status Antar', (
    tester,
  ) async {
    final ride = _ride();
    final food = _food();
    final delivery = _delivery();
    addTearDown(ride.dispose);
    addTearDown(food.dispose);
    addTearDown(delivery.dispose);
    final order = await _createDelivery(delivery);

    await _pumpHome(tester, ride: ride, food: food, delivery: delivery);
    await _showActiveOrders(tester);

    expect(
      find.descendant(
        of: find.byKey(Key('home_active_order_DELIVERY_${order.id}')),
        matching: find.text('Kirim Barang'),
      ),
      findsOneWidget,
    );
    expect(find.text(DeliveryOrderStatus.submitted.label), findsOneWidget);
    final card = find.byKey(Key('home_active_order_DELIVERY_${order.id}'));
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(
      find.text('Pelanggan: Kirim Status Antar - OJEK ONLINE'),
      findsWidgets,
    );
  });

  testWidgets('Home shows an honest empty state without a fake Ride order', (
    tester,
  ) async {
    final ride = _ride();
    final food = _food();
    final delivery = _delivery();
    addTearDown(ride.dispose);
    addTearDown(food.dispose);
    addTearDown(delivery.dispose);

    await _pumpHome(tester, ride: ride, food: food, delivery: delivery);
    await tester.scrollUntilVisible(find.text('Belum ada pesanan aktif'), 240);

    expect(find.text('Belum ada pesanan aktif'), findsOneWidget);
    expect(find.text('Pesanan Aktif (Demo)'), findsNothing);
    expect(find.text('Budi Santoso'), findsNothing);
  });

  testWidgets('Home excludes completed and cancelled orders from active list', (
    tester,
  ) async {
    final ride = _ride();
    final food = _food();
    final delivery = _delivery();
    addTearDown(ride.dispose);
    addTearDown(food.dispose);
    addTearDown(delivery.dispose);

    final completedRide = await _createRide(ride);
    await ride.searchDriver(completedRide.id);
    expect(ride.startTrip(completedRide.id), isTrue);
    expect(ride.completeOrder(completedRide.id), isTrue);

    final cancelledRide = await _createRide(
      ride,
      service: RideServiceType.mobil,
    );
    expect(ride.cancelOrder(cancelledRide.id), isTrue);

    final completedFood = await _createFood(food);
    for (var index = 0; index < 3; index++) {
      food.advanceOrder(completedFood.id);
    }

    final arrivedDelivery = await _createDelivery(delivery);
    for (var index = 0; index < 4; index++) {
      delivery.advanceOrder(arrivedDelivery.id);
    }

    await _pumpHome(tester, ride: ride, food: food, delivery: delivery);
    await tester.scrollUntilVisible(find.text('Belum ada pesanan aktif'), 240);
    expect(find.text('Belum ada pesanan aktif'), findsOneWidget);
    expect(find.text('1 pesanan aktif'), findsNothing);
    expect(find.text('2 pesanan aktif'), findsNothing);
  });

  testWidgets('Home reflects status changes from all service controllers', (
    tester,
  ) async {
    final ride = _ride();
    final food = _food();
    final delivery = _delivery();
    addTearDown(ride.dispose);
    addTearDown(food.dispose);
    addTearDown(delivery.dispose);
    final order = await _createRide(ride);
    final foodOrder = await _createFood(food);
    final deliveryOrder = await _createDelivery(delivery);

    await _pumpHome(tester, ride: ride, food: food, delivery: delivery);
    await tester.scrollUntilVisible(find.text('3 pesanan aktif'), 240);
    expect(find.text(RideOrderStatus.searchingDriver.label), findsOneWidget);
    expect(find.text(FoodOrderStatus.received.label), findsOneWidget);
    expect(find.text(DeliveryOrderStatus.submitted.label), findsOneWidget);

    await ride.searchDriver(order.id);
    food.advanceOrder(foodOrder.id);
    delivery.advanceOrder(deliveryOrder.id);
    await tester.pumpAndSettle();
    expect(find.text(RideOrderStatus.driverAssigned.label), findsOneWidget);
    expect(find.text(FoodOrderStatus.preparing.label), findsOneWidget);
    expect(
      find.text(DeliveryOrderStatus.courierAssigned.label),
      findsOneWidget,
    );
    expect(find.text(RideOrderStatus.searchingDriver.label), findsNothing);
    expect(find.text(FoodOrderStatus.received.label), findsNothing);
    expect(find.text(DeliveryOrderStatus.submitted.label), findsNothing);
  });

  testWidgets(
    'Home shows every active order and a count with Activity access',
    (tester) async {
      final ride = _ride();
      final food = _food();
      final delivery = _delivery();
      addTearDown(ride.dispose);
      addTearDown(food.dispose);
      addTearDown(delivery.dispose);
      final rideOrder = await _createRide(ride);
      final deliveryOrder = await _createDelivery(delivery);

      await _pumpHome(tester, ride: ride, food: food, delivery: delivery);
      await tester.scrollUntilVisible(find.text('2 pesanan aktif'), 240);

      expect(
        find.byKey(Key('home_active_order_OJEK_${rideOrder.id}')),
        findsOneWidget,
      );
      expect(
        find.byKey(Key('home_active_order_DELIVERY_${deliveryOrder.id}')),
        findsOneWidget,
      );
      expect(find.text('Lihat Aktivitas'), findsOneWidget);
      await tester.tap(find.text('Lihat Aktivitas'));
      await tester.pumpAndSettle();
      expect(find.text('Pelanggan: Aktivitas - OJEK ONLINE'), findsWidgets);
    },
  );

  test('Home active order inventory remains unchanged', () {
    expect(CustomerRoutes.inventory, hasLength(27));
    expect(
      CustomerRoutes.inventory.map((screen) => screen.path).toSet(),
      hasLength(27),
    );
    expect(
      CustomerRoutes.inventory.map((screen) => screen.routeName).toSet(),
      hasLength(27),
    );
  });

  test(
    'aggregator returns no active orders after logout resets controllers',
    () async {
      final ride = _ride();
      final food = _food();
      final delivery = _delivery();
      addTearDown(ride.dispose);
      addTearDown(food.dispose);
      addTearDown(delivery.dispose);
      await _createRide(ride);
      await _createFood(food);
      await _createDelivery(delivery);

      ride.resetDemoRide();
      food.resetDemoFood();
      delivery.resetDemoDelivery();

      expect(
        HomeActiveOrderAggregator.aggregate(
          rideOrders: ride.orders,
          foodOrders: food.orders,
          deliveryOrders: delivery.orders,
        ),
        isEmpty,
      );
    },
  );

  test('aggregator returns only orders with active service statuses', () async {
    final ride = _ride();
    final food = _food();
    final delivery = _delivery();
    addTearDown(ride.dispose);
    addTearDown(food.dispose);
    addTearDown(delivery.dispose);
    final rideOrder = await _createRide(ride);
    final foodOrder = await _createFood(food);
    final deliveryOrder = await _createDelivery(delivery);

    final active = HomeActiveOrderAggregator.aggregate(
      rideOrders: ride.orders,
      foodOrders: food.orders,
      deliveryOrders: delivery.orders,
    );
    expect(
      active.map((order) => order.id),
      containsAll([rideOrder.id, foodOrder.id, deliveryOrder.id]),
    );
    expect(
      active.map((order) => order.targetRoute),
      containsAll([
        '/ride/searching/${rideOrder.id}',
        '/food/orders/${foodOrder.id}',
        '/delivery/orders/${deliveryOrder.id}',
      ]),
    );
  });
}
