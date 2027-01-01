import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pelanggan/app.dart';
import 'package:pelanggan/core/router/customer_routes.dart';
import 'package:pelanggan/core/state/customer_session_controller.dart';
import 'package:pelanggan/features/account/state/account_controller.dart';
import 'package:pelanggan/features/auth/data/demo_auth_repository.dart';
import 'package:pelanggan/features/auth/models/customer_profile.dart';
import 'package:pelanggan/features/auth/models/demo_auth_models.dart';
import 'package:pelanggan/features/delivery/data/demo_delivery_repository.dart';
import 'package:pelanggan/features/delivery/state/delivery_controller.dart';
import 'package:pelanggan/features/food/data/demo_food_repository.dart';
import 'package:pelanggan/features/food/state/food_controller.dart';
import 'package:pelanggan/features/home/data/demo_home_repository.dart';
import 'package:pelanggan/features/ride/data/demo_ride_repository.dart';
import 'package:pelanggan/features/ride/models/ride_models.dart';
import 'package:pelanggan/features/ride/state/ride_controller.dart';

const _profile = CustomerProfile(
  id: 'saved-address-test',
  name: 'Alamat Test',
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
  initialLocationStatus: DemoLocationStatus.skippedManual,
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

Future<void> _pump(
  WidgetTester tester, {
  required String route,
  CustomerAccountController? account,
  RideController? ride,
  FoodController? food,
  DeliveryController? delivery,
}) async {
  await tester.pumpWidget(
    PelangganApp(
      initialLocation: route,
      sessionController: _session(),
      accountController: account,
      rideController: ride,
      foodController: food,
      deliveryController: delivery,
      splashDelay: Duration.zero,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _chooseAddress(
  WidgetTester tester, {
  required String pickerKey,
  required String addressId,
}) async {
  final picker = find.byKey(Key(pickerKey));
  await tester.ensureVisible(picker);
  await tester.tap(picker);
  await tester.pumpAndSettle();
  final option = find.byKey(Key('saved_address_option_$addressId'));
  await tester.ensureVisible(option);
  await tester.tap(option);
  await tester.pumpAndSettle();
}

void main() {
  for (final service in RideServiceType.values) {
    testWidgets('${service.label} uses saved pickup and favorite destination', (
      tester,
    ) async {
      final account = CustomerAccountController();
      final ride = _ride();
      addTearDown(account.dispose);
      addTearDown(ride.dispose);
      await _pump(
        tester,
        route: '${CustomerRoutes.rideDestination}?service=${service.id}',
        account: account,
        ride: ride,
      );

      expect(find.byKey(const Key('favorite_address_picker')), findsOneWidget);
      expect(
        account.addAddress(
          label: 'Studio',
          address: 'Jalan Studio No. 45, Jakarta',
          isFavorite: true,
        ),
        isTrue,
      );
      await tester.pump();
      await _chooseAddress(
        tester,
        pickerKey: 'ride_saved_pickup_picker',
        addressId: 'addr-demo-001',
      );
      await _chooseAddress(
        tester,
        pickerKey: 'favorite_address_picker',
        addressId: account.addresses.last.id,
      );
      await tester.ensureVisible(
        find.byKey(const Key('ride_destination_continue')),
      );
      await tester.tap(find.byKey(const Key('ride_destination_continue')));
      await tester.pumpAndSettle();

      expect(ride.draft.service, service);
      expect(ride.draft.pickup?.label, account.addresses.first.address);
      expect(ride.draft.pickup?.detail, 'Rumah');
      expect(ride.draft.destination?.label, account.addresses.last.address);
      expect(ride.draft.destination?.detail, 'Studio');
    });
  }

  testWidgets('account edits and removals update an open ride address picker', (
    tester,
  ) async {
    final account = CustomerAccountController();
    addTearDown(account.dispose);
    await _pump(
      tester,
      route: CustomerRoutes.rideDestination,
      account: account,
    );
    expect(account.toggleFavorite('addr-demo-002'), isTrue);
    await tester.pump();
    await _chooseAddress(
      tester,
      pickerKey: 'favorite_address_picker',
      addressId: 'addr-demo-002',
    );
    expect(
      find.text(account.findAddress('addr-demo-002')!.address),
      findsOneWidget,
    );
    expect(account.toggleFavorite('addr-demo-002'), isTrue);
    await tester.pump();
    await tester.tap(find.byKey(const Key('favorite_address_picker')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('saved_address_option_addr-demo-002')),
      findsNothing,
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    final added = account.addresses.first;
    expect(
      account.addAddress(label: 'Gudang', address: 'Gudang No. 8, Jakarta'),
      isTrue,
    );
    await tester.pump();
    await _chooseAddress(
      tester,
      pickerKey: 'ride_saved_destination_picker',
      addressId: account.addresses.last.id,
    );
    expect(find.text('Gudang No. 8, Jakarta'), findsOneWidget);

    expect(
      account.updateAddress(
        account.addresses.last.id,
        label: 'Gudang Baru',
        address: 'Gudang Baru No. 18, Jakarta',
        isFavorite: false,
      ),
      isTrue,
    );
    await tester.pump();
    await _chooseAddress(
      tester,
      pickerKey: 'ride_saved_destination_picker',
      addressId: account.addresses.last.id,
    );
    expect(find.text('Gudang Baru No. 18, Jakarta'), findsOneWidget);

    final removedId = account.addresses.last.id;
    expect(account.removeAddress(removedId), isTrue);
    await tester.pump();
    await tester.tap(find.byKey(const Key('ride_saved_destination_picker')));
    await tester.pumpAndSettle();
    expect(find.byKey(Key('saved_address_option_$removedId')), findsNothing);
    expect(account.findAddress(added.id), isNotNull);
  });

  testWidgets('empty saved-address picker links to account management', (
    tester,
  ) async {
    final account = CustomerAccountController();
    for (final item in account.addresses.toList()) {
      account.removeAddress(item.id);
    }
    addTearDown(account.dispose);
    await _pump(
      tester,
      route: CustomerRoutes.rideDestination,
      account: account,
    );
    await tester.tap(find.byKey(const Key('ride_saved_destination_picker')));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada alamat tersimpan.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('saved_address_manage_account')));
    await tester.pumpAndSettle();
    expect(find.text('Akun'), findsWidgets);
  });

  testWidgets(
    'Home Rumah shortcut uses Account address and fills ride target',
    (tester) async {
      final account = CustomerAccountController();
      addTearDown(account.dispose);
      await _pump(tester, route: CustomerRoutes.home, account: account);
      final home = account.addresses.first;
      await tester.scrollUntilVisible(
        find.byKey(Key('home_saved_place_${home.id}')),
        220,
      );
      expect(find.byKey(Key('home_saved_place_${home.id}')), findsOneWidget);

      expect(
        account.updateAddress(
          home.id,
          label: 'Rumah',
          address: 'Alamat Rumah Baru No. 99, Jakarta',
          isFavorite: true,
        ),
        isTrue,
      );
      await tester.pump();
      await tester.tap(find.byKey(Key('home_saved_place_${home.id}')));
      await tester.pumpAndSettle();
      final updatedField = tester.widget<TextField>(
        find.descendant(
          of: find.byKey(const Key('ride_destination_input')),
          matching: find.byType(TextField),
        ),
      );
      expect(
        updatedField.controller!.text,
        'Alamat Rumah Baru No. 99, Jakarta',
      );
    },
  );

  testWidgets('Home Kantor shortcut fills the saved office address', (
    tester,
  ) async {
    final account = CustomerAccountController();
    addTearDown(account.dispose);
    final office = account.addresses.last;
    await _pump(tester, route: CustomerRoutes.home, account: account);
    await tester.scrollUntilVisible(
      find.byKey(Key('home_saved_place_${office.id}')),
      220,
    );
    await tester.tap(find.byKey(Key('home_saved_place_${office.id}')));
    await tester.pumpAndSettle();
    final officeField = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(const Key('ride_destination_input')),
        matching: find.byType(TextField),
      ),
    );
    expect(officeField.controller!.text, office.address);
  });

  testWidgets('Home hides Rumah and Kantor shortcuts without valid addresses', (
    tester,
  ) async {
    final account = CustomerAccountController();
    addTearDown(account.dispose);
    final home = account.addresses.first;
    final office = account.addresses.last;
    await _pump(tester, route: CustomerRoutes.home, account: account);
    await tester.scrollUntilVisible(
      find.byKey(Key('home_saved_place_${home.id}')),
      220,
    );
    expect(account.removeAddress(home.id), isTrue);
    expect(account.removeAddress(office.id), isTrue);
    await tester.pump();
    expect(find.byKey(Key('home_saved_place_${home.id}')), findsNothing);
    expect(find.byKey(Key('home_saved_place_${office.id}')), findsNothing);
  });

  testWidgets('food checkout selects a saved delivery address', (tester) async {
    final account = CustomerAccountController();
    final food = _food();
    addTearDown(account.dispose);
    addTearDown(food.dispose);
    await food.loadMerchants();
    final merchant = food.merchants.first;
    food.addToCart(food.menuFor(merchant.id).first);
    await _pump(
      tester,
      route: CustomerRoutes.foodCheckout,
      account: account,
      food: food,
    );
    await _chooseAddress(
      tester,
      pickerKey: 'food_saved_address_picker',
      addressId: 'addr-demo-001',
    );
    expect(food.checkoutDraft.address, account.addresses.first.address);
  });

  testWidgets('delivery chooses saved pickup and destination separately', (
    tester,
  ) async {
    final account = CustomerAccountController();
    final delivery = _delivery();
    addTearDown(account.dispose);
    addTearDown(delivery.dispose);
    await _pump(
      tester,
      route: CustomerRoutes.deliveryCreate,
      account: account,
      delivery: delivery,
    );
    await _chooseAddress(
      tester,
      pickerKey: 'delivery_saved_pickup_picker',
      addressId: 'addr-demo-001',
    );
    await _chooseAddress(
      tester,
      pickerKey: 'delivery_saved_destination_picker',
      addressId: 'addr-demo-002',
    );
    expect(delivery.draft.pickupAddress, account.addresses.first.address);
    expect(delivery.draft.destinationAddress, account.addresses.last.address);
  });

  test('confirmed orders keep address snapshots after Account edits', () async {
    final account = CustomerAccountController();
    final saved = account.addresses.first;
    final original = saved.address;
    final ride = _ride();
    final food = _food();
    final delivery = _delivery();
    addTearDown(account.dispose);
    addTearDown(ride.dispose);
    addTearDown(food.dispose);
    addTearDown(delivery.dispose);

    ride.setPickup(RideLocation(label: original, detail: saved.label));
    ride.setDestination(
      const RideLocation(label: 'Tujuan lain', detail: 'Demo'),
      distanceKm: 3,
    );
    final rideOrder = (await ride.createOrder())!;

    await food.loadMerchants();
    final merchant = food.merchants.first;
    food.addToCart(food.menuFor(merchant.id).first);
    food.setCheckoutAddress(original);
    final foodOrder = (await food.createOrder())!;

    delivery.setPickupAddress(original);
    delivery.setDestinationAddress('Tujuan Kirim No. 2, Jakarta');
    delivery.setRecipientName('Penerima Demo');
    delivery.setRecipientPhone('081234567890');
    delivery.setPackageDescription('Dokumen demo');
    delivery.setPackageMeasurements(
      weightKg: '1',
      lengthCm: '20',
      widthCm: '15',
      heightCm: '10',
    );
    final deliveryOrder = (await delivery.createOrder())!;

    expect(
      account.updateAddress(
        saved.id,
        label: saved.label,
        address: 'Alamat yang diedit No. 77, Jakarta',
        isFavorite: saved.isFavorite,
      ),
      isTrue,
    );
    expect(ride.getOrder(rideOrder.id)!.pickup.label, original);
    expect(food.getOrder(foodOrder.id)!.address, original);
    expect(delivery.getOrder(deliveryOrder.id)!.pickupAddress, original);
  });

  test('official customer screen inventory remains 27 unique screens', () {
    expect(CustomerRoutes.inventory, hasLength(27));
    expect(
      CustomerRoutes.inventory.map((screen) => screen.path).toSet(),
      hasLength(27),
    );
  });
}
