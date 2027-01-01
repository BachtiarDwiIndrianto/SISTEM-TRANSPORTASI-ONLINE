import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pelanggan/app.dart';
import 'package:pelanggan/core/router/customer_routes.dart';
import 'package:pelanggan/core/state/customer_session_controller.dart';
import 'package:pelanggan/features/auth/data/demo_auth_repository.dart';
import 'package:pelanggan/features/auth/models/customer_profile.dart';
import 'package:pelanggan/features/auth/models/demo_auth_models.dart';
import 'package:pelanggan/features/home/data/demo_home_repository.dart';
import 'package:pelanggan/features/ride/data/demo_ride_repository.dart';
import 'package:pelanggan/features/ride/models/ride_models.dart';
import 'package:pelanggan/features/ride/state/ride_controller.dart';

const _profile = CustomerProfile(
  id: 'cust-demo-001',
  name: 'Nadia Pratama',
  phone: '081288402190',
);

CustomerSessionController _sessionController() {
  return CustomerSessionController(
    authRepository: LocalDemoAuthRepository(
      simulatedDelay: Duration.zero,
      initialAuthenticated: true,
      initialProfile: _profile,
    ),
    homeRepository: const LocalDemoHomeRepository(
      simulatedDelay: Duration.zero,
    ),
    initialProfile: _profile,
    initialLocationStatus: DemoLocationStatus.allowedDemo,
  );
}

RideController _rideController() {
  return RideController(
    repository: LocalDemoRideRepository(
      simulatedDelay: Duration.zero,
      simulatedSearchDelay: Duration.zero,
    ),
  );
}

Future<void> _seedRoute(
  RideController ride, {
  RideServiceType service = RideServiceType.ojek,
}) async {
  ride.setService(service);
  ride.setPickup(
    const RideLocation(
      label: 'Jl. Jend. Sudirman Kav. 52-53',
      detail: 'Titik jemput demo',
    ),
  );
  ride.setDestination(
    const RideLocation(label: 'Kantor', detail: 'Menara Sudirman (Demo)'),
    distanceKm: 3.2,
  );
}

Future<RideOrder> _createOrder(
  RideController ride, {
  RideServiceType service = RideServiceType.ojek,
}) async {
  await _seedRoute(ride, service: service);
  final order = await ride.createOrder();
  return order!;
}

Future<RideOrder> _preparedOrder(
  RideController ride, {
  RideServiceType service = RideServiceType.ojek,
}) async {
  final created = await _createOrder(ride, service: service);
  await ride.searchDriver(created.id);
  return ride.getOrder(created.id)!;
}

Future<void> _pumpApp(
  WidgetTester tester, {
  required String location,
  required RideController ride,
}) async {
  await tester.pumpWidget(
    PelangganApp(
      key: ValueKey('phase3d-$location-${ride.hashCode}'),
      initialLocation: location,
      sessionController: _sessionController(),
      rideController: ride,
      splashDelay: Duration.zero,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('Ride location validation', () {
    test('pickup and destination rules reject empty, short, and identical', () {
      expect(RideLocationValidation.pickup(''), isNotNull);
      expect(RideLocationValidation.pickup('  '), isNotNull);
      expect(RideLocationValidation.pickup('ab'), isNotNull);
      expect(
        RideLocationValidation.pickup(
          'Titik jemput belum dipilih (isi manual)',
        ),
        isNotNull,
      );
      expect(RideLocationValidation.pickup('Jl. Sudirman'), isNull);

      expect(
        RideLocationValidation.destination('', pickup: 'Jl. Sudirman'),
        isNotNull,
      );
      expect(
        RideLocationValidation.destination('ab', pickup: 'Jl. Sudirman'),
        isNotNull,
      );
      expect(
        RideLocationValidation.destination(
          'Jl. Sudirman',
          pickup: 'Jl. Sudirman',
        ),
        isNotNull,
      );
      expect(
        RideLocationValidation.destination(
          'Menara Sudirman',
          pickup: 'Jl. Sudirman',
        ),
        isNull,
      );
    });
  });

  group('Demo fare estimate', () {
    final repository = LocalDemoRideRepository();

    test('Ojek uses the documented demo components', () {
      final fare = repository.estimateFare(
        service: RideServiceType.ojek,
        distanceKm: 3.2,
      );

      expect(fare.baseFare, 8000);
      expect(fare.distanceFare, 8000);
      expect(fare.platformFee, 1000);
      expect(fare.totalFare, 17000);
      expect(fare.formattedTotal, 'Rp17.000');
      expect(fare.ruleLabel, contains('D-25'));
      expect(fare.ruleLabel, contains('NEEDS CLARIFICATION'));
    });

    test('Mobil uses a different demo component set', () {
      final fare = repository.estimateFare(
        service: RideServiceType.mobil,
        distanceKm: 3.2,
      );

      expect(fare.baseFare, 12000);
      expect(fare.distanceFare, 12800);
      expect(fare.platformFee, 1500);
      expect(fare.totalFare, 26300);
    });
  });

  group('Ride order lifecycle', () {
    test(
      'Ojek and Mobil orders keep a consistent service type and unique ID',
      () async {
        final ride = _rideController();
        final ojek = await _createOrder(ride, service: RideServiceType.ojek);

        expect(ojek.service, RideServiceType.ojek);
        expect(ojek.id, startsWith('OJK-DEMO-'));
        expect(ojek.status, RideOrderStatus.searchingDriver);
        expect(ojek.paymentHandoffStatus, RidePaymentHandoffStatus.pending);

        await ride.cancelOrder(ojek.id);
        final mobil = await _createOrder(ride, service: RideServiceType.mobil);

        expect(mobil.service, RideServiceType.mobil);
        expect(mobil.id, startsWith('MBL-DEMO-'));
        expect(mobil.id, isNot(ojek.id));
        expect(ride.orders.length, 2);
      },
    );

    test('Double submit creates exactly one order', () async {
      final ride = _rideController();
      await _seedRoute(ride);

      final results = await Future.wait([
        ride.createOrder(),
        ride.createOrder(),
      ]);

      expect(results.whereType<RideOrder>().length, 1);
      expect(ride.orders.length, 1);
    });

    test('Driver found stores a matching demo driver', () async {
      final ride = _rideController();
      final order = await _createOrder(ride, service: RideServiceType.mobil);
      await ride.searchDriver(order.id);
      final updated = ride.getOrder(order.id)!;

      expect(updated.status, RideOrderStatus.driverAssigned);
      expect(updated.driver, isNotNull);
      expect(updated.driver!.vehicle, contains('Avanza'));
      expect(updated.driver!.isDemo, isTrue);
    });

    test(
      'Driver not found and timeout expose distinct recovery flags',
      () async {
        final ride = _rideController();
        final notFound = await _createOrder(ride);
        await ride.searchDriver(
          notFound.id,
          outcome: DemoDriverSearchOutcome.notFound,
        );
        final notFoundOrder = ride.getOrder(notFound.id)!;
        expect(notFoundOrder.status, RideOrderStatus.driverNotFound);
        expect(notFoundOrder.isDriverSearchTimedOut, isFalse);
        expect(notFoundOrder.driver, isNull);

        await ride.retrySearch(notFound.id);
        expect(
          ride.getOrder(notFound.id)!.status,
          RideOrderStatus.driverAssigned,
        );

        await ride.cancelOrder(notFound.id);
        final timedOut = await _createOrder(ride);
        await ride.searchDriver(
          timedOut.id,
          outcome: DemoDriverSearchOutcome.timedOut,
        );
        final timedOutOrder = ride.getOrder(timedOut.id)!;
        expect(timedOutOrder.status, RideOrderStatus.driverNotFound);
        expect(timedOutOrder.isDriverSearchTimedOut, isTrue);
      },
    );

    test('Trip can start and complete explicitly', () async {
      final ride = _rideController();
      final order = await _preparedOrder(ride);

      expect(ride.startTrip(order.id), isTrue);
      expect(ride.getOrder(order.id)!.status, RideOrderStatus.inTrip);

      expect(ride.completeOrder(order.id), isTrue);
      expect(ride.getOrder(order.id)!.status, RideOrderStatus.completed);
      expect(ride.completeOrder(order.id), isFalse);
    });

    test('Cancellation only applies before the trip starts', () async {
      final ride = _rideController();
      final order = await _preparedOrder(ride);

      expect(await ride.cancelOrder(order.id), isTrue);
      final cancelled = ride.getOrder(order.id)!;
      expect(cancelled.status, RideOrderStatus.cancelled);
      expect(cancelled.paymentHandoffStatus, RidePaymentHandoffStatus.pending);
      expect(ride.startTrip(order.id), isFalse);

      await ride.cancelOrder(order.id);
      final next = await _preparedOrder(ride);
      await ride.startTrip(next.id);
      expect(await ride.cancelOrder(next.id), isFalse);
      expect(ride.getOrder(next.id)!.status, RideOrderStatus.inTrip);
    });

    test('Payment handoff never claims the order is paid', () async {
      final ride = _rideController();
      final order = await _preparedOrder(ride);
      ride.startTrip(order.id);
      ride.completeOrder(order.id);

      expect(ride.markPaymentHandoff(order.id), isTrue);
      final completed = ride.getOrder(order.id)!;
      expect(
        completed.paymentHandoffStatus,
        RidePaymentHandoffStatus.handedOffToPaymentStage,
      );
      expect(
        completed.paymentHandoffStatus.label.toLowerCase(),
        isNot(contains('lunas')),
      );
      expect(completed.status, RideOrderStatus.completed);
    });

    test(
      'Home active order clears after completion while history remains',
      () async {
        final ride = _rideController();
        final order = await _preparedOrder(ride);

        expect(ride.activeOrder?.id, order.id);
        ride.startTrip(order.id);
        ride.completeOrder(order.id);

        expect(ride.activeOrder, isNull);
        expect(ride.hasOrders, isTrue);
        expect(ride.completedOrders.single.id, order.id);
      },
    );
  });

  group('Route and demo boundaries', () {
    test('Customer inventory is still the frozen 27 unique screens', () {
      expect(CustomerRoutes.inventory.length, 27);
      expect(
        CustomerRoutes.inventory.map((spec) => spec.path).toSet().length,
        27,
      );
      expect(CustomerRoutes.inventory[2].path, CustomerRoutes.rideDestination);
      expect(CustomerRoutes.inventory[3].path, CustomerRoutes.rideConfirm);
      expect(
        CustomerRoutes.inventory[4].path,
        CustomerRoutes.rideSearchingPattern,
      );
      expect(
        CustomerRoutes.inventory[5].path,
        CustomerRoutes.ridePickupPattern,
      );
      expect(
        CustomerRoutes.inventory[6].path,
        CustomerRoutes.rideCompletedPattern,
      );
      expect(
        CustomerRoutes.inventory[13].path,
        CustomerRoutes.rideCancelPattern,
      );
      expect(
        CustomerRoutes.inventory[15].path,
        CustomerRoutes.rideInTripPattern,
      );
      expect(CustomerRoutes.inventory[7].path, CustomerRoutes.activity);
    });

    test(
      'Customer API and location integrations stay in their feature layers',
      () {
        const integrationPackages = ['package:http/', 'package:geolocator/'];
        const expected = {
          'lib/core/network/api_client.dart: package:http/',
          'lib/features/auth/presentation/location_permission_screen.dart: package:geolocator/',
          'lib/features/orders/presentation/customer_order_screens.dart: package:geolocator/',
        };
        final imports = <String>{};
        final files = Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((file) => file.path.endsWith('.dart'));

        for (final file in files) {
          final content = file.readAsStringSync().toLowerCase();
          for (final package in integrationPackages) {
            if (content.contains(package)) {
              final path = file.path.replaceAll('\\', '/');
              imports.add('$path: $package');
            }
          }
        }

        expect(imports, expected);
      },
    );
  });

  group('Ride screens', () {
    testWidgets(
      'Destination validates, keeps service, and opens confirmation',
      (tester) async {
        final ride = _rideController();
        await _pumpApp(
          tester,
          location: '${CustomerRoutes.rideDestination}?service=MOBIL',
          ride: ride,
        );

        expect(find.text('Tentukan Tujuan'), findsOneWidget);
        expect(
          find.text('Pelanggan: Tentukan Tujuan - OJEK ONLINE'),
          findsOneWidget,
        );

        // Empty route keeps the continue action disabled.
        await tester.tap(find.byKey(const Key('ride_destination_continue')));
        await tester.pumpAndSettle();
        expect(find.text('Pilih Layanan & Konfirmasi'), findsNothing);

        await tester.enterText(
          find.byKey(const Key('ride_pickup_input')),
          'Jl. Jend. Sudirman Kav. 52-53',
        );
        await tester.enterText(
          find.byKey(const Key('ride_destination_input')),
          'Kantor',
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('ride_destination_continue')));
        await tester.pumpAndSettle();

        expect(find.text('Pilih Layanan & Konfirmasi'), findsWidgets);
        expect(ride.draft.service, RideServiceType.mobil);
        expect(ride.draft.pickup?.label, 'Jl. Jend. Sudirman Kav. 52-53');
        expect(ride.draft.destination?.label, 'Kantor');
      },
    );

    testWidgets('Confirm double tap creates one order and starts matching', (
      tester,
    ) async {
      final ride = _rideController();
      await _seedRoute(ride);
      await _pumpApp(tester, location: CustomerRoutes.rideConfirm, ride: ride);

      expect(find.text('Pilih Layanan & Konfirmasi'), findsWidgets);
      expect(find.textContaining('Pesan Ojek'), findsWidgets);

      await tester.tap(find.byKey(const Key('ride_confirm_order')));
      await tester.tap(find.byKey(const Key('ride_confirm_order')));
      await tester.pumpAndSettle();

      expect(ride.orders.length, 1);
      expect(ride.activeOrder, isNotNull);
      expect(
        ride.activeOrder!.status,
        anyOf(RideOrderStatus.searchingDriver, RideOrderStatus.driverAssigned),
      );
    });

    testWidgets('Searching not-found recovery has no cancel action', (
      tester,
    ) async {
      final ride = _rideController();
      final order = await _createOrder(ride);
      ride.failSearch(order.id, DemoDriverSearchOutcome.notFound);

      await _pumpApp(
        tester,
        location: '/ride/searching/${order.id}',
        ride: ride,
      );

      expect(find.text('Driver tidak ditemukan'), findsOneWidget);
      expect(find.text('Cari Driver Lagi'), findsOneWidget);
      expect(find.text('Batalkan pesanan'), findsNothing);
    });

    testWidgets(
      'Pickup, in-trip, completion, and payment handoff stay separate',
      (tester) async {
        final ride = _rideController();
        final order = await _preparedOrder(ride);

        await _pumpApp(
          tester,
          location: '/ride/pickup/${order.id}',
          ride: ride,
        );
        expect(find.text('Driver menuju titik jemput'), findsWidgets);

        await tester.tap(find.byKey(const Key('ride_pickup_start_trip')));
        await tester.pumpAndSettle();
        expect(find.text('Perjalanan Berlangsung'), findsWidgets);

        await tester.tap(find.byKey(const Key('ride_in_trip_complete')));
        await tester.pumpAndSettle();
        expect(find.text('Perjalanan Selesai'), findsWidgets);
        expect(find.text('Belum dibayar (Demo)'), findsWidgets);

        await tester.tap(find.byKey(const Key('ride_completed_payment')));
        await tester.pumpAndSettle();

        expect(
          find.text('Pelanggan: Status Pembayaran - OJEK ONLINE'),
          findsWidgets,
        );
        expect(
          ride.getOrder(order.id)!.paymentHandoffStatus,
          RidePaymentHandoffStatus.handedOffToPaymentStage,
        );
        expect(find.text('Lunas'), findsNothing);
      },
    );

    testWidgets('Cancellation requires explicit confirmation and adds no fee', (
      tester,
    ) async {
      final ride = _rideController();
      final order = await _preparedOrder(ride);

      await _pumpApp(tester, location: '/ride/cancel/${order.id}', ride: ride);

      expect(find.text('Batalkan pesanan?'), findsWidgets);
      expect(find.textContaining('D-09'), findsWidgets);

      await tester.tap(find.byKey(const Key('ride_cancel_confirm')));
      await tester.pumpAndSettle();

      expect(find.text('Pesanan dibatalkan'), findsWidgets);
      expect(ride.getOrder(order.id)!.status, RideOrderStatus.cancelled);
      expect(
        ride.getOrder(order.id)!.paymentHandoffStatus,
        RidePaymentHandoffStatus.pending,
      );
    });

    testWidgets('Phase 3D ride screens have no overflow at 320x640', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      Future<void> scrollToEnd() async {
        for (var i = 0; i < 8; i++) {
          final scrollable = find.byType(Scrollable).first;
          await tester.drag(scrollable, const Offset(0, -320));
          await tester.pumpAndSettle();
        }
      }

      final searching = _rideController();
      final searchingOrder = await _createOrder(searching);
      await _pumpApp(
        tester,
        location: '/ride/searching/${searchingOrder.id}',
        ride: searching,
      );
      searching.failSearch(searchingOrder.id, DemoDriverSearchOutcome.timedOut);
      await tester.pumpAndSettle();
      await scrollToEnd();

      final pickup = _rideController();
      final pickupOrder = await _preparedOrder(pickup);
      await _pumpApp(
        tester,
        location: '/ride/pickup/${pickupOrder.id}',
        ride: pickup,
      );
      await scrollToEnd();

      final inTrip = _rideController();
      final inTripOrder = await _preparedOrder(inTrip);
      inTrip.startTrip(inTripOrder.id);
      await _pumpApp(
        tester,
        location: '/ride/in-trip/${inTripOrder.id}',
        ride: inTrip,
      );
      await scrollToEnd();

      final completed = _rideController();
      final completedOrder = await _preparedOrder(completed);
      completed.startTrip(completedOrder.id);
      completed.completeOrder(completedOrder.id);
      await _pumpApp(
        tester,
        location: '/ride/completed/${completedOrder.id}',
        ride: completed,
      );
      await scrollToEnd();

      final cancel = _rideController();
      final cancelOrder = await _preparedOrder(cancel);
      await _pumpApp(
        tester,
        location: '/ride/cancel/${cancelOrder.id}',
        ride: cancel,
      );
      await scrollToEnd();

      final confirm = _rideController();
      await _seedRoute(confirm);
      await _pumpApp(
        tester,
        location: CustomerRoutes.rideConfirm,
        ride: confirm,
      );
      await scrollToEnd();

      final destination = _rideController();
      await _pumpApp(
        tester,
        location: '${CustomerRoutes.rideDestination}?service=OJEK',
        ride: destination,
      );
      await scrollToEnd();
    });
  });
}
