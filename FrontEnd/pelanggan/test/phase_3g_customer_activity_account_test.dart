import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pelanggan/app.dart';
import 'package:pelanggan/core/router/customer_routes.dart';
import 'package:pelanggan/core/state/customer_session_controller.dart';
import 'package:pelanggan/features/account/data/demo_account_repository.dart';
import 'package:pelanggan/features/account/models/account_models.dart';
import 'package:pelanggan/features/account/state/account_controller.dart';
import 'package:pelanggan/features/activity/data/activity_aggregator.dart';
import 'package:pelanggan/features/activity/models/activity_models.dart';
import 'package:pelanggan/features/auth/data/demo_auth_repository.dart';
import 'package:pelanggan/features/auth/models/customer_profile.dart';
import 'package:pelanggan/features/auth/models/demo_auth_models.dart';
import 'package:pelanggan/features/delivery/data/demo_delivery_repository.dart';
import 'package:pelanggan/features/delivery/models/delivery_models.dart';
import 'package:pelanggan/features/delivery/state/delivery_controller.dart';
import 'package:pelanggan/features/food/data/demo_food_repository.dart';
import 'package:pelanggan/features/food/models/food_models.dart';
import 'package:pelanggan/features/food/state/food_controller.dart';
import 'package:pelanggan/features/home/data/demo_home_repository.dart';
import 'package:pelanggan/features/payment/models/payment_models.dart';
import 'package:pelanggan/features/payment/state/payment_controller.dart';
import 'package:pelanggan/features/ride/data/demo_ride_repository.dart';
import 'package:pelanggan/features/ride/models/ride_models.dart';
import 'package:pelanggan/features/ride/state/ride_controller.dart';

const _profile = CustomerProfile(
  id: 'cust-demo-001',
  name: 'Nadia Pratama',
  phone: '081288402190',
);

final DateTime _clock = DateTime(2026, 12, 10, 9, 30);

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

CustomerAccountController _accountController() {
  return CustomerAccountController(
    repository: LocalDemoAccountRepository(clock: _clock),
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

FoodController _foodController() {
  return FoodController(
    repository: LocalDemoFoodRepository(simulatedDelay: Duration.zero),
  );
}

DeliveryController _deliveryController() {
  return DeliveryController(
    repository: LocalDemoDeliveryRepository(simulatedDelay: Duration.zero),
  );
}

Future<RideOrder> _rideOrder(
  RideController ride, {
  RideServiceType service = RideServiceType.ojek,
  bool completed = false,
  bool cancelled = false,
}) async {
  ride.setService(service);
  ride.setPickup(
    const RideLocation(label: 'Sudirman', detail: 'Titik jemput demo'),
  );
  ride.setDestination(
    const RideLocation(label: 'Kemang', detail: 'Tujuan demo'),
    distanceKm: 3.2,
  );
  final order = (await ride.createOrder())!;
  if (cancelled) {
    ride.cancelOrder(order.id);
    return ride.getOrder(order.id)!;
  }
  if (completed) {
    await ride.searchDriver(order.id);
    ride.startTrip(order.id);
    ride.completeOrder(order.id);
    return ride.getOrder(order.id)!;
  }
  return order;
}

Future<FoodOrder> _foodOrder(
  FoodController food, {
  bool completed = false,
}) async {
  await food.loadMerchants();
  final menu = food.menuFor('merchant-001');
  food.addToCart(menu[0]);
  food.addToCart(menu[1]);
  food.setCheckoutAddress('Jl. Demo No. 18, Jakarta (Demo)');
  final order = (await food.createOrder())!;
  if (completed) {
    for (var i = 0; i < 3; i++) {
      food.advanceOrder(order.id);
    }
    return food.getOrder(order.id)!;
  }
  return order;
}

Future<DeliveryOrder> _deliveryOrder(
  DeliveryController delivery, {
  bool arrived = false,
}) async {
  delivery.setPickupAddress('Jl. Sudirman No. 1 (Demo)');
  delivery.setDestinationAddress('Jl. Kemang Timur No. 18 (Demo)');
  delivery.setRecipientName('Rina Demo');
  delivery.setRecipientPhone('081234567890');
  delivery.setPackageDescription('Dokumen dalam amplop cokelat');
  delivery.setPackageMeasurements(
    weightKg: '1',
    lengthCm: '20',
    widthCm: '15',
    heightCm: '10',
  );
  final order = (await delivery.createOrder())!;
  if (arrived) {
    for (var i = 0; i < 4; i++) {
      delivery.advanceOrder(order.id);
    }
    return delivery.getOrder(order.id)!;
  }
  return order;
}

var _pumpCounter = 0;

Future<void> _pumpApp(
  WidgetTester tester, {
  required String location,
  RideController? ride,
  FoodController? food,
  DeliveryController? delivery,
  CustomerAccountController? account,
}) async {
  _pumpCounter += 1;
  await tester.pumpWidget(
    PelangganApp(
      key: ValueKey('phase3g-$location-$_pumpCounter'),
      initialLocation: location,
      sessionController: _sessionController(),
      rideController: ride,
      foodController: food,
      deliveryController: delivery,
      accountController: account,
      splashDelay: Duration.zero,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('Activity projection', () {
    test('four services map to entries sorted newest first', () async {
      final ride = _rideController();
      final food = _foodController();
      final delivery = _deliveryController();
      addTearDown(ride.dispose);
      addTearDown(food.dispose);
      addTearDown(delivery.dispose);

      await _rideOrder(ride, service: RideServiceType.ojek, completed: true);
      await _rideOrder(ride, service: RideServiceType.mobil);
      await _foodOrder(food, completed: true);
      await _deliveryOrder(delivery, arrived: true);

      final entries = ActivityAggregator.buildEntries(
        rideOrders: ride.orders,
        foodOrders: food.orders,
        deliveryOrders: delivery.orders,
      );

      expect(entries, hasLength(4));
      expect(
        entries.map((entry) => entry.service).toSet(),
        ActivityService.values.toSet(),
      );
      for (var index = 1; index < entries.length; index++) {
        expect(
          entries[index - 1].createdAt.isBefore(entries[index].createdAt),
          isFalse,
        );
      }
      final mobil = entries.firstWhere(
        (entry) => entry.service == ActivityService.mobil,
      );
      expect(mobil.stateGroup, ActivityStateGroup.active);
      expect(mobil.trackingRoute, isNotNull);
      final ojek = entries.firstWhere(
        (entry) => entry.service == ActivityService.ojek,
      );
      expect(ojek.isTransaction, isFalse);
      expect(ojek.amount, greaterThan(0));

      final payment = PaymentController();
      addTearDown(payment.dispose);
      payment.registerOrder(
        DemoPaymentOrder(
          id: ojek.orderId,
          service: PaymentService.ojek,
          serviceCompleted: true,
          amount: ojek.amount,
        ),
      );
      payment.beginAttempt(ojek.orderId, PaymentMethod.cash);
      expect(payment.simulateResult(ojek.orderId, succeeded: true), isTrue);
      final paidOjek = ActivityAggregator.buildEntries(
        rideOrders: ride.orders,
        payment: payment,
      ).singleWhere((entry) => entry.service == ActivityService.ojek);
      expect(paidOjek.isTransaction, isTrue);
    });

    test(
      'status and service filters narrow entries without dropping data',
      () async {
        final ride = _rideController();
        addTearDown(ride.dispose);

        await _rideOrder(ride, service: RideServiceType.ojek, completed: true);
        await _rideOrder(ride, service: RideServiceType.mobil, cancelled: true);
        await _rideOrder(ride, service: RideServiceType.ojek);

        final entries = ActivityAggregator.buildEntries(
          rideOrders: ride.orders,
        );

        expect(
          filterActivityEntries(entries, service: ActivityService.ojek),
          hasLength(2),
        );
        expect(
          filterActivityEntries(
            entries,
            status: ActivityStatusFilter.completed,
          ),
          hasLength(1),
        );
        expect(
          filterActivityEntries(
            entries,
            service: ActivityService.mobil,
            status: ActivityStatusFilter.cancelled,
          ),
          hasLength(1),
        );
        expect(
          filterActivityEntries(
            entries,
            service: ActivityService.delivery,
            status: ActivityStatusFilter.cancelled,
          ),
          isEmpty,
        );
      },
    );

    test('detail supports every service and unknown IDs', () async {
      final ride = _rideController();
      final food = _foodController();
      final delivery = _deliveryController();
      addTearDown(ride.dispose);
      addTearDown(food.dispose);
      addTearDown(delivery.dispose);

      final ojek = await _rideOrder(
        ride,
        service: RideServiceType.ojek,
        completed: true,
      );
      final mobil = await _rideOrder(
        ride,
        service: RideServiceType.mobil,
        completed: true,
      );
      final foodOrder = await _foodOrder(food, completed: true);
      final deliveryOrder = await _deliveryOrder(delivery, arrived: true);

      for (final id in [ojek.id, mobil.id, foodOrder.id, deliveryOrder.id]) {
        final detail = ActivityAggregator.buildDetail(
          orderId: id,
          rideOrders: ride.orders,
          foodOrders: food.orders,
          deliveryOrders: delivery.orders,
        );
        expect(detail, isNotNull, reason: id);
        expect(detail!.entry.orderId, id);
        expect(detail.infoRows, isNotEmpty);
      }

      final foodDetail = ActivityAggregator.buildDetail(
        orderId: foodOrder.id,
        foodOrders: food.orders,
      )!;
      expect(foodDetail.entry.service, ActivityService.food);
      expect(foodDetail.canOpenPayment, isTrue);
      expect(foodDetail.totalAmount, foodOrder.total);

      for (final order in [ojek, mobil]) {
        final rideDetail = ActivityAggregator.buildDetail(
          orderId: order.id,
          rideOrders: ride.orders,
        )!;
        expect(rideDetail.canOpenPayment, isTrue, reason: order.service.name);
        expect(rideDetail.totalAmount, greaterThan(0));
      }

      final deliveryDetail = ActivityAggregator.buildDetail(
        orderId: deliveryOrder.id,
        deliveryOrders: delivery.orders,
      )!;
      expect(deliveryDetail.entry.service, ActivityService.delivery);
      expect(deliveryDetail.totalAmount, isNull);
      expect(deliveryDetail.canOpenPayment, isFalse);
      expect(
        deliveryDetail.paymentStatusLabel,
        'Pembayaran belum tersedia. Tarif Kirim belum ditetapkan.',
      );
      expect(
        deliveryDetail.note,
        contains('Pembayaran belum tersedia. Tarif Kirim belum ditetapkan.'),
      );
      expect(
        deliveryDetail.infoRows.map((row) => row.label),
        containsAll(['Alamat jemput', 'Alamat tujuan', 'Penerima', 'Barang']),
      );

      expect(
        ActivityAggregator.buildDetail(
          orderId: 'missing-demo-id',
          rideOrders: ride.orders,
        ),
        isNull,
      );
    });

    test('rupiah formatter keeps demo amounts readable', () {
      expect(formatActivityRupiah(0), 'Rp0');
      expect(formatActivityRupiah(1500), 'Rp1.500');
      expect(formatActivityRupiah(1234567), 'Rp1.234.567');
    });
  });

  group('Account controller', () {
    test('address CRUD validates and toggles favorites', () {
      final account = _accountController();
      addTearDown(account.dispose);

      expect(account.addresses, hasLength(2));
      expect(account.addAddress(label: '', address: 'Jl. Demo'), isFalse);
      expect(account.error, isNotNull);
      expect(account.addAddress(label: 'Gudang', address: 'Jl. Demo'), isTrue);
      final added = account.addresses.last;
      expect(added.label, 'Gudang');
      expect(added.isDemo, isTrue);

      expect(
        account.updateAddress(
          added.id,
          label: 'Gudang Demo',
          address: 'Jl. Demo No. 9 (Demo)',
          isFavorite: true,
        ),
        isTrue,
      );
      expect(account.findAddress(added.id)!.isFavorite, isTrue);
      expect(
        account.favoriteAddresses.map((address) => address.id),
        contains(added.id),
      );

      expect(account.toggleFavorite('addr-demo-001'), isTrue);
      expect(account.findAddress('addr-demo-001')!.isFavorite, isFalse);
      expect(account.removeAddress(added.id), isTrue);
      expect(account.findAddress(added.id), isNull);
      expect(account.removeAddress('missing-address'), isFalse);
    });

    test('complaint validation, lifecycle, preferences, and notifications', () {
      final account = _accountController();
      addTearDown(account.dispose);

      expect(account.unreadNotificationCount, 1);
      expect(
        account.submitComplaint(
          category: ComplaintCategory.order,
          message: 'pendek',
        ),
        isFalse,
      );
      expect(account.error, isNotNull);

      expect(
        account.submitComplaint(
          category: ComplaintCategory.order,
          message: 'Pesanan demo tidak sesuai alur',
          orderId: 'OJK-DEMO-1',
        ),
        isTrue,
      );
      final complaint = account.complaints.first;
      expect(complaint.status, ComplaintStatus.received);
      expect(complaint.orderId, 'OJK-DEMO-1');
      expect(account.unreadNotificationCount, 2);

      expect(account.advanceComplaint(complaint.id), isTrue);
      expect(account.complaints.first.status, ComplaintStatus.processing);
      expect(account.advanceComplaint(complaint.id), isTrue);
      expect(account.complaints.first.status, ComplaintStatus.resolved);
      expect(account.advanceComplaint(complaint.id), isFalse);
      expect(account.unreadNotificationCount, 4);

      account.setComplaintUpdates(false);
      expect(
        account.submitComplaint(
          category: ComplaintCategory.payment,
          message: 'Pembayaran demo belum diperbarui',
        ),
        isTrue,
      );
      expect(account.unreadNotificationCount, 4);
      expect(account.preferences.complaintUpdates, isFalse);

      account.markAllNotificationsRead();
      expect(account.unreadNotificationCount, 0);

      account.resetDemoAccount();
      expect(account.complaints, isEmpty);
      expect(account.preferences.complaintUpdates, isTrue);
      expect(account.addresses, isEmpty);
      expect(account.favoriteAddresses, isEmpty);
      expect(account.notifications, isEmpty);
      expect(account.unreadNotificationCount, 0);
    });
  });

  group('Activity screen', () {
    testWidgets('empty Pesanan and Transaksi tabs show honest demo copy', (
      tester,
    ) async {
      await _pumpApp(tester, location: CustomerRoutes.activity);

      expect(find.text('Belum ada pesanan'), findsOneWidget);
      await tester.tap(find.text('Transaksi'));
      await tester.pumpAndSettle();
      expect(find.text('Belum ada transaksi'), findsOneWidget);
    });

    testWidgets('history renders all four services from local controllers', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(420, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final ride = _rideController();
      final food = _foodController();
      final delivery = _deliveryController();
      addTearDown(ride.dispose);
      addTearDown(food.dispose);
      addTearDown(delivery.dispose);

      await _rideOrder(ride, service: RideServiceType.ojek, completed: true);
      await _rideOrder(ride, service: RideServiceType.mobil);
      await _foodOrder(food, completed: true);
      await _deliveryOrder(delivery, arrived: true);

      await _pumpApp(
        tester,
        location: CustomerRoutes.activity,
        ride: ride,
        food: food,
        delivery: delivery,
      );

      expect(find.text('Pesanan aktif · Mobil'), findsOneWidget);
      expect(
        find.textContaining('Riwayat DEMO lokal dari empat layanan'),
        findsOneWidget,
      );
      for (final label in ['Ojek ·', 'Mobil ·', 'Makanan ·', 'Kirim ·']) {
        expect(find.textContaining(label), findsOneWidget);
      }
    });

    testWidgets('detail route shows order information and missing state', (
      tester,
    ) async {
      final ride = _rideController();
      addTearDown(ride.dispose);
      final order = await _rideOrder(
        ride,
        service: RideServiceType.ojek,
        completed: true,
      );

      await _pumpApp(
        tester,
        location: '${CustomerRoutes.activity}/${order.id}',
        ride: ride,
      );

      expect(find.text('Detail Pesanan'), findsOneWidget);
      expect(find.text(order.id), findsOneWidget);
      expect(find.text('Informasi pesanan'), findsOneWidget);
      expect(find.text('Ringkasan biaya demo'), findsOneWidget);
      expect(find.textContaining('Sudirman'), findsWidgets);

      await _pumpApp(
        tester,
        location: '${CustomerRoutes.activity}/missing-demo-id',
        ride: ride,
      );
      expect(find.text('Pesanan demo tidak ditemukan'), findsOneWidget);
    });
  });

  group('Account and support screens', () {
    testWidgets('account screen edits settings and favorites locally', (
      tester,
    ) async {
      final account = _accountController();
      addTearDown(account.dispose);
      await _pumpApp(
        tester,
        location: CustomerRoutes.account,
        account: account,
      );

      expect(find.text('Nadia Pratama'), findsOneWidget);
      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Alamat tersimpan'),
        240,
        scrollable: scrollable,
      );
      expect(find.text('Alamat tersimpan'), findsOneWidget);
      expect(find.text('Rumah'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const Key('account_setting_promo')),
        -240,
        scrollable: scrollable,
      );
      await tester.tap(find.byKey(const Key('account_setting_promo')));
      await tester.pumpAndSettle();
      expect(account.preferences.promoUpdates, isTrue);

      final favoriteButton = find.byKey(
        const Key('address_favorite_addr-demo-002'),
      );
      await tester.scrollUntilVisible(
        favoriteButton,
        240,
        scrollable: scrollable,
      );
      await tester.tap(favoriteButton);
      await tester.pumpAndSettle();
      expect(account.findAddress('addr-demo-002')!.isFavorite, isTrue);
      expect(find.text('Tujuan favorit (Demo)'), findsWidgets);
    });

    testWidgets('help form records a demo complaint and advances status', (
      tester,
    ) async {
      final account = _accountController();
      addTearDown(account.dispose);
      await _pumpApp(
        tester,
        location: '${CustomerRoutes.help}?orderId=OJK-DEMO-1',
        account: account,
      );

      expect(find.text('Bantuan & Keluhan'), findsOneWidget);
      expect(
        find.textContaining('Terkait pesanan demo OJK-DEMO-1'),
        findsOneWidget,
      );

      final field = find.descendant(
        of: find.byKey(const Key('complaint_message')),
        matching: find.byType(TextField),
      );
      await _scrollTo(tester, field);
      await tester.enterText(field, 'Driver demo tidak menemukan titik jemput');
      await tester.pumpAndSettle();

      final submit = find.byKey(const Key('complaint_submit'));
      await _scrollTo(tester, submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();

      expect(account.complaints, hasLength(1));
      expect(find.text('Diterima (Demo)'), findsOneWidget);
      expect(
        account.notifications.any(
          (notification) => notification.title == 'Pengaduan demo diterima',
        ),
        isTrue,
      );

      final advance = find.text('Simulasikan status berikutnya (Demo)');
      await _scrollTo(tester, advance);
      await tester.tap(advance);
      await tester.pumpAndSettle();
      expect(find.text('Diproses (Demo)'), findsOneWidget);
    });

    testWidgets('notifications mark read and mark all read', (tester) async {
      final account = _accountController();
      addTearDown(account.dispose);
      account.submitComplaint(
        category: ComplaintCategory.order,
        message: 'Pengaduan demo pertama',
      );
      account.submitComplaint(
        category: ComplaintCategory.payment,
        message: 'Pengaduan demo kedua',
      );
      expect(account.unreadNotificationCount, 3);

      await _pumpApp(
        tester,
        location: CustomerRoutes.notifications,
        account: account,
      );

      expect(find.textContaining('3 belum dibaca'), findsOneWidget);
      final firstComplaintNotification = account.notifications.first;
      await tester.tap(
        find.byKey(Key('notification_${firstComplaintNotification.id}')),
      );
      await tester.pumpAndSettle();
      expect(account.unreadNotificationCount, 2);

      await tester.tap(find.byKey(const Key('notifications_mark_all_read')));
      await tester.pumpAndSettle();
      expect(account.unreadNotificationCount, 0);
      expect(
        find.byKey(const Key('notifications_mark_all_read')),
        findsNothing,
      );
    });
  });

  group('Routes and responsive layout', () {
    test('inventory remains 27 unique production screens', () {
      expect(CustomerRoutes.inventory, hasLength(27));
      final paths = CustomerRoutes.inventory.map((spec) => spec.path).toSet();
      final names = CustomerRoutes.inventory.map((spec) => spec.name).toSet();
      expect(paths, hasLength(27));
      expect(names, hasLength(27));
      expect(
        CustomerRoutes.inventory.map((spec) => spec.index).toSet(),
        Set<int>.from(List<int>.generate(27, (index) => index + 1)),
      );
      expect(
        CustomerRoutes.inventory.map((spec) => spec.path),
        containsAll([
          CustomerRoutes.activity,
          CustomerRoutes.activityDetailPattern,
          CustomerRoutes.account,
          CustomerRoutes.help,
          CustomerRoutes.notifications,
        ]),
      );
    });

    testWidgets('Phase 3G screens have no overflow at 320x640', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final ride = _rideController();
      final food = _foodController();
      final delivery = _deliveryController();
      addTearDown(ride.dispose);
      addTearDown(food.dispose);
      addTearDown(delivery.dispose);

      await _rideOrder(ride, service: RideServiceType.ojek, completed: true);
      await _foodOrder(food, completed: true);
      await _deliveryOrder(delivery, arrived: true);

      for (final location in [
        CustomerRoutes.activity,
        CustomerRoutes.account,
        '${CustomerRoutes.help}?orderId=OJK-DEMO-1',
        CustomerRoutes.notifications,
      ]) {
        await _pumpApp(
          tester,
          location: location,
          ride: ride,
          food: food,
          delivery: delivery,
        );
        expect(
          find.byType(Scaffold),
          findsWidgets,
          reason: 'screenshot $location',
        );
        expect(tester.takeException(), isNull, reason: location);
      }
    });
  });
}
