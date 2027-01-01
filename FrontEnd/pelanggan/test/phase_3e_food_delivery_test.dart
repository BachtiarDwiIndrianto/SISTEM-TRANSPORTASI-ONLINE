import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pelanggan/app.dart';
import 'package:pelanggan/core/router/customer_routes.dart';
import 'package:pelanggan/core/state/customer_session_controller.dart';
import 'package:pelanggan/core/widgets/app_buttons.dart';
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

var _pumpCounter = 0;

Future<void> _pumpApp(
  WidgetTester tester, {
  required String location,
  FoodController? food,
  DeliveryController? delivery,
  PaymentController? payment,
  bool settle = true,
}) async {
  _pumpCounter += 1;
  await tester.pumpWidget(
    PelangganApp(
      key: ValueKey(
        'phase3e-$location-${food?.hashCode}-'
        '${delivery?.hashCode}-$_pumpCounter',
      ),
      initialLocation: location,
      sessionController: _sessionController(),
      foodController: food,
      deliveryController: delivery,
      paymentController: payment,
      splashDelay: Duration.zero,
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  }
}

Future<void> _scrollToEnd(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    final scrollables = find.byType(Scrollable);
    if (scrollables.evaluate().isEmpty) return;
    await tester.drag(scrollables.first, const Offset(0, -320));
    await tester.pumpAndSettle();
  }
}

Future<FoodOrder> _seedFoodOrder(FoodController food) async {
  await food.loadMerchants();
  final menu = food.menuFor('merchant-001');
  food.addToCart(menu[0]);
  food.addToCart(menu[1]);
  food.setCheckoutAddress('Jl. Demo No. 18, Jakarta (Demo)');
  final order = await food.createOrder();
  return order!;
}

void _seedDeliveryDraft(DeliveryController delivery) {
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
}

Future<DeliveryOrder> _seedDeliveryOrder(
  DeliveryController delivery, {
  bool arrived = false,
  bool handover = false,
}) async {
  _seedDeliveryDraft(delivery);
  final order = await delivery.createOrder();
  if (arrived) {
    for (var i = 0; i < 4; i++) {
      delivery.advanceOrder(order!.id);
    }
  }
  if (handover) {
    delivery.recordHandover(order!.id);
  }
  return order!;
}

void main() {
  group('Demo food catalog', () {
    test('merchants expose consistent local menus and unique order IDs', () {
      final repository = LocalDemoFoodRepository(simulatedDelay: Duration.zero);

      expect(repository.merchants, isNotEmpty);
      expect(repository.categories, isNotEmpty);
      final merchantIds = repository.merchants.map((m) => m.id).toSet();
      expect(merchantIds, hasLength(repository.merchants.length));

      for (final merchant in repository.merchants) {
        final menu = repository.menuFor(merchant.id);
        expect(menu, isNotEmpty, reason: merchant.id);
        for (final item in menu) {
          expect(item.merchantId, merchant.id);
          expect(item.price, greaterThan(0));
          expect(item.formattedPrice, startsWith('Rp'));
        }
      }

      final first = repository.nextOrderId();
      final second = repository.nextOrderId();
      expect(first, startsWith('FD-DEMO-'));
      expect(second, startsWith('FD-DEMO-'));
      expect(first, isNot(second));
    });

    test('merchant search and category filter narrow the list', () async {
      final food = _foodController();
      await food.loadMerchants();

      expect(food.hasLoaded, isTrue);
      final total = food.merchants.length;
      expect(total, greaterThanOrEqualTo(3));

      food.setSearchQuery('kopi');
      expect(
        food.filteredMerchants,
        isNotEmpty,
        reason: 'Demo catalog should contain a coffee merchant.',
      );
      expect(
        food.filteredMerchants.every((merchant) => merchant.matches('kopi')),
        isTrue,
      );

      food.setSearchQuery('');
      food.setCategory('Nusantara');
      expect(
        food.filteredMerchants.every(
          (merchant) => merchant.category == 'Nusantara',
        ),
        isTrue,
      );

      food.setSearchQuery('tidak-ada-merchant-ini');
      expect(food.filteredMerchants, isEmpty);
    });
  });

  group('Food cart and checkout', () {
    test('cart quantities, removal, and subtotal stay consistent', () async {
      final food = _foodController();
      await food.loadMerchants();
      final menu = food.menuFor('merchant-001');

      expect(food.addToCart(menu[0]), FoodCartAddResult.added);
      expect(food.addToCart(menu[1]), FoodCartAddResult.added);
      expect(food.increment(menu[0].id), isTrue);

      expect(food.cart.itemCount, 3);
      expect(food.cart.subtotal, menu[0].price * 2 + menu[1].price);
      expect(food.cart.quantityFor(menu[0].id), 2);

      expect(food.decrement(menu[0].id), isTrue);
      expect(food.cart.quantityFor(menu[0].id), 1);
      expect(food.decrement(menu[0].id), isTrue);
      expect(food.cart.quantityFor(menu[0].id), 0);

      expect(food.removeItem(menu[1].id), isTrue);
      expect(food.cart.isEmpty, isTrue);
      expect(food.cartMerchantId, isNull);
    });

    test('cart refuses items from a second merchant', () async {
      final food = _foodController();
      await food.loadMerchants();
      final first = food.menuFor('merchant-001').first;
      final other = food.menuFor('merchant-002').first;

      expect(food.addToCart(first), FoodCartAddResult.added);
      expect(food.addToCart(other), FoodCartAddResult.otherMerchant);
      expect(food.cart.itemCount, 1);
      expect(food.cart.merchantId, 'merchant-001');
      expect(food.actionError, contains('satu merchant'));
    });

    test(
      'checkout validates address and ignores repeated submissions',
      () async {
        final food = _foodController();
        await food.loadMerchants();

        expect(await food.createOrder(), isNull);
        expect(food.actionError, isNotNull);

        final menu = food.menuFor('merchant-001');
        food.addToCart(menu[0]);

        expect(FoodValidation.address(''), isNotNull);
        expect(FoodValidation.address('abc'), isNotNull);
        expect(await food.createOrder(), isNull);
        expect(food.orders, isEmpty);

        food.setCheckoutAddress('Jl. Demo No. 18, Jakarta (Demo)');
        final first = food.createOrder();
        final second = food.createOrder();
        final results = await Future.wait([first, second]);

        expect(results.whereType<FoodOrder>(), hasLength(1));
        expect(food.orders, hasLength(1));

        final order = food.orders.single;
        expect(order.id, startsWith('FD-DEMO-'));
        expect(order.status, FoodOrderStatus.received);
        expect(order.subtotal, menu[0].price);
        expect(food.cart.isEmpty, isTrue);
      },
    );

    test('food status advances one demo step at a time', () async {
      final food = _foodController();
      final order = await _seedFoodOrder(food);

      expect(order.status, FoodOrderStatus.received);
      expect(food.advanceOrder(order.id), isTrue);
      expect(food.getOrder(order.id)!.status, FoodOrderStatus.preparing);
      expect(food.advanceOrder(order.id), isTrue);
      expect(food.getOrder(order.id)!.status, FoodOrderStatus.onTheWay);
      expect(food.advanceOrder(order.id), isTrue);
      expect(food.getOrder(order.id)!.status, FoodOrderStatus.completed);
      expect(food.advanceOrder(order.id), isFalse);
    });
  });

  group('Delivery validation and controller', () {
    test('all required delivery fields are validated', () {
      const valid = DeliveryDraft(
        pickupAddress: 'Jl. Sudirman No. 1 (Demo)',
        destinationAddress: 'Jl. Kemang Timur No. 18 (Demo)',
        recipientName: 'Rina Demo',
        recipientPhone: '081234567890',
        packageDescription: 'Dokumen dalam amplop cokelat',
        weightKg: '1',
        lengthCm: '20',
        widthCm: '15',
        heightCm: '10',
      );

      expect(DeliveryValidation.firstError(const DeliveryDraft()), isNotNull);
      expect(DeliveryValidation.pickupAddress('abc'), isNotNull);
      expect(DeliveryValidation.destinationAddress(''), isNotNull);
      expect(
        DeliveryValidation.sameLocations(
          'Jl. Sudirman No. 1',
          ' jl. sudirman no. 1 ',
        ),
        isNotNull,
      );
      expect(DeliveryValidation.recipientName(''), isNotNull);
      expect(DeliveryValidation.recipientPhone('123'), isNotNull);
      expect(DeliveryValidation.recipientPhone('0812-abc'), isNotNull);
      expect(DeliveryValidation.packageDescription('ab'), isNotNull);

      expect(DeliveryValidation.pickupAddress('Jl. Demo'), isNull);
      expect(DeliveryValidation.destinationAddress('Jl. Demo'), isNull);
      expect(DeliveryValidation.recipientName('Rina'), isNull);
      expect(DeliveryValidation.recipientPhone('081234567890'), isNull);
      expect(DeliveryValidation.recipientPhone('+62 812-3456-7890'), isNull);
      expect(DeliveryValidation.packageDescription('Dokumen demo'), isNull);
      expect(DeliveryValidation.firstError(valid), isNull);
    });

    test(
      'delivery order creation is unique and guarded from double submit',
      () async {
        final delivery = _deliveryController();
        _seedDeliveryDraft(delivery);

        final first = delivery.createOrder();
        final second = delivery.createOrder();
        final results = await Future.wait([first, second]);

        expect(results.whereType<DeliveryOrder>(), hasLength(1));
        expect(delivery.orders, hasLength(1));
        final order = delivery.orders.single;
        expect(order.id, startsWith('KR-DEMO-'));
        expect(order.status, DeliveryOrderStatus.submitted);
        expect(order.pickupAddress, contains('Sudirman'));

        _seedDeliveryDraft(delivery);
        final another = await delivery.createOrder();
        expect(another, isNotNull);
        expect(another!.id, isNot(order.id));
        expect(delivery.orders, hasLength(2));
      },
    );

    test(
      'handover proof requires arrival and cannot be recorded twice',
      () async {
        final delivery = _deliveryController();
        final order = await _seedDeliveryOrder(delivery);

        expect(delivery.recordHandover(order.id), isFalse);
        expect(delivery.getOrder(order.id)!.handover, isNull);

        for (var i = 0; i < 4; i++) {
          expect(delivery.advanceOrder(order.id), isTrue);
        }
        expect(
          delivery.getOrder(order.id)!.status,
          DeliveryOrderStatus.arrived,
        );

        expect(delivery.recordHandover(order.id), isTrue);
        final recorded = delivery.getOrder(order.id)!;
        expect(recorded.handoverStatus, DeliveryHandoverStatus.recordedDemo);
        expect(recorded.handover!.recipientName, 'Rina Demo');
        expect(recorded.handover!.photoLabel, contains('placeholder'));
        expect(recorded.handover!.formattedRecordedAt, isNotEmpty);
        expect(delivery.recordHandover(order.id), isFalse);
      },
    );
  });

  group('Phase 3E screens', () {
    testWidgets(
      'Home service cards open the official Makanan and Kirim flows',
      (tester) async {
        final food = _foodController();
        final delivery = _deliveryController();

        await _pumpApp(
          tester,
          location: CustomerRoutes.home,
          food: food,
          delivery: delivery,
        );

        await tester.scrollUntilVisible(
          find.byKey(const Key('service_card_food')),
          300,
        );
        await tester.ensureVisible(find.byKey(const Key('service_card_food')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('service_card_food')));
        await tester.pumpAndSettle();

        expect(
          find.text('Pelanggan: Makanan Daftar Merchant - OJEK ONLINE'),
          findsWidgets,
        );
        expect(find.text('Merchant demo (5)'), findsOneWidget);

        await _pumpApp(
          tester,
          location: CustomerRoutes.home,
          food: food,
          delivery: delivery,
        );
        await tester.scrollUntilVisible(
          find.byKey(const Key('service_card_delivery')),
          300,
        );
        await tester.ensureVisible(
          find.byKey(const Key('service_card_delivery')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('service_card_delivery')));
        await tester.pumpAndSettle();

        expect(
          find.text('Pelanggan: Kirim Detail Barang - OJEK ONLINE'),
          findsWidgets,
        );
        expect(find.text('Detail Barang'), findsWidgets);
      },
    );

    testWidgets('merchant list shows loading, error, and empty states', (
      tester,
    ) async {
      final loading = FoodController(
        repository: LocalDemoFoodRepository(
          simulatedDelay: const Duration(milliseconds: 300),
        ),
      );
      await _pumpApp(
        tester,
        location: CustomerRoutes.foodMerchants,
        food: loading,
        settle: false,
      );
      await tester.pump();
      expect(find.text('Memuat merchant demo...'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Merchant demo (5)'), findsOneWidget);

      final failing = _foodController();
      await failing.loadMerchants();
      await failing.loadMerchants(simulateError: true);
      await _pumpApp(
        tester,
        location: CustomerRoutes.foodMerchants,
        food: failing,
      );
      expect(find.text('Gagal memuat merchant'), findsOneWidget);
      expect(find.textContaining('Simulasi gagal memuat'), findsWidgets);

      final filtering = _foodController();
      await filtering.loadMerchants();
      filtering.setSearchQuery('tidak-ada-merchant-ini');
      await _pumpApp(
        tester,
        location: CustomerRoutes.foodMerchants,
        food: filtering,
      );
      expect(find.text('Tidak ada merchant yang cocok'), findsOneWidget);
    });

    testWidgets('menu screen adds, increments, decrements, and removes items', (
      tester,
    ) async {
      final food = _foodController();
      final menu = food.menuFor('merchant-001');

      await _pumpApp(
        tester,
        location: '/food/merchants/merchant-001',
        food: food,
      );

      expect(find.text('Menu & Keranjang'), findsWidgets);
      expect(find.text('Menu demo'), findsOneWidget);

      await tester.ensureVisible(find.byKey(Key('food_add_${menu[0].id}')));
      await tester.tap(find.byKey(Key('food_add_${menu[0].id}')));
      await tester.pumpAndSettle();
      expect(food.cart.quantityFor(menu[0].id), 1);
      expect(find.textContaining('Rp28.000'), findsWidgets);

      await tester.tap(find.byKey(Key('food_inc_${menu[0].id}')).first);
      await tester.pumpAndSettle();
      expect(food.cart.quantityFor(menu[0].id), 2);
      expect(food.cart.subtotal, menu[0].price * 2);

      await tester.tap(find.byKey(Key('food_dec_${menu[0].id}')).first);
      await tester.tap(find.byKey(Key('food_dec_${menu[0].id}')).first);
      await tester.pumpAndSettle();
      expect(food.cart.quantityFor(menu[0].id), 0);
      expect(food.cart.isEmpty, isTrue);
    });

    testWidgets('second merchant shows the one-merchant cart warning', (
      tester,
    ) async {
      final food = _foodController();
      food.addToCart(food.menuFor('merchant-001').first);

      await _pumpApp(
        tester,
        location: '/food/merchants/merchant-002',
        food: food,
      );

      expect(find.text('Keranjang berisi merchant lain'), findsOneWidget);
      expect(find.text('Kosongkan Keranjang'), findsOneWidget);
      expect(find.byKey(const Key('food_cart_checkout')), findsOneWidget);
    });

    testWidgets(
      'checkout validates then creates one local order and opens status',
      (tester) async {
        final food = _foodController();
        await food.loadMerchants();
        food.addToCart(food.menuFor('merchant-001').first);

        await _pumpApp(
          tester,
          location: CustomerRoutes.foodCheckout,
          food: food,
        );

        await tester.tap(find.byKey(const Key('food_checkout_submit')));
        await tester.pumpAndSettle();
        expect(find.text('Alamat penerima wajib diisi.'), findsOneWidget);
        expect(food.orders, isEmpty);

        await tester.enterText(
          find.byKey(const Key('food_address_input')),
          'Jl. Demo No. 18, Jakarta (Demo)',
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('food_checkout_submit')));
        await tester.tap(find.byKey(const Key('food_checkout_submit')));
        await tester.pumpAndSettle();

        expect(food.orders, hasLength(1));
        expect(find.text('Status Pesanan'), findsWidgets);
        expect(find.text('Belum dibayar (Demo)'), findsWidgets);
        expect(find.text('Lunas'), findsNothing);
      },
    );

    testWidgets('food status simulates progress without marking payment paid', (
      tester,
    ) async {
      final food = _foodController();
      final order = await _seedFoodOrder(food);

      await _pumpApp(tester, location: '/food/orders/${order.id}', food: food);

      expect(find.text('Pesanan diterima (Demo)'), findsOneWidget);
      expect(find.text('Belum dibayar (Demo)'), findsWidgets);

      for (var i = 0; i < 3; i++) {
        await tester.tap(find.byKey(const Key('food_status_advance')));
        await tester.pumpAndSettle();
      }

      expect(find.text('Pesanan selesai (Demo)'), findsOneWidget);
      expect(food.getOrder(order.id)!.status, FoodOrderStatus.completed);
      expect(find.text('Lunas'), findsNothing);
      expect(find.text('Lanjut ke Pembayaran (Demo)'), findsOneWidget);
    });

    testWidgets('food payment CTA is disabled after successful demo payment', (
      tester,
    ) async {
      final food = _foodController();
      final payment = PaymentController();
      addTearDown(food.dispose);
      addTearDown(payment.dispose);
      final order = await _seedFoodOrder(food);

      await _pumpApp(
        tester,
        location: '/food/orders/${order.id}',
        food: food,
        payment: payment,
      );
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.byKey(const Key('food_status_advance')));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.byKey(const Key('food_status_advance')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('payment_method_cash')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('payment_cash_success')));
      await tester.pumpAndSettle();
      expect(payment.statusFor(order.id), PaymentStatus.paid);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      final cta = tester.widget<AppPrimaryButton>(
        find.byKey(const Key('food_status_advance')),
      );
      expect(cta.onPressed, isNull);
      expect(find.text('Pembayaran Berhasil (Demo)'), findsOneWidget);
      expect(food.getOrder(order.id)!.status, FoodOrderStatus.completed);
    });

    testWidgets(
      'delivery handover keeps payment unavailable and never links to payment',
      (tester) async {
        final delivery = _deliveryController();
        final order = await _seedDeliveryOrder(
          delivery,
          arrived: true,
          handover: true,
        );

        await _pumpApp(
          tester,
          location: '/delivery/orders/${order.id}',
          delivery: delivery,
        );

        expect(
          find.text('Pembayaran belum tersedia. Tarif Kirim belum ditetapkan.'),
          findsOneWidget,
        );
        expect(find.text('Belum ada tagihan'), findsOneWidget);
        expect(find.text('Buka Pembayaran (Demo)'), findsNothing);
        expect(find.text('Status Pembayaran'), findsNothing);

        final action = tester.widget<AppPrimaryButton>(
          find.byKey(const Key('delivery_status_action')),
        );
        expect(action.label, 'Bukti Demo Tercatat');
        expect(action.onPressed, isNull);

        await tester.tap(find.byKey(const Key('delivery_status_action')));
        await tester.pumpAndSettle();
        expect(find.text('Status Antar'), findsWidgets);
        expect(find.text('Status Pembayaran'), findsNothing);
      },
    );

    testWidgets(
      'delivery form validates, confirms once, simulates status, and records demo proof',
      (tester) async {
        final delivery = _deliveryController();

        await _pumpApp(
          tester,
          location: CustomerRoutes.deliveryCreate,
          delivery: delivery,
        );

        await tester.tap(find.byKey(const Key('delivery_create_continue')));
        await tester.pumpAndSettle();
        expect(find.text('Alamat jemput wajib diisi.'), findsOneWidget);
        expect(delivery.orders, isEmpty);

        await tester.enterText(
          find.byKey(const Key('delivery_pickup_input')),
          'Jl. Sudirman No. 1 (Demo)',
        );
        await tester.enterText(
          find.byKey(const Key('delivery_destination_input')),
          'Jl. Kemang Timur No. 18 (Demo)',
        );
        await tester.enterText(
          find.byKey(const Key('delivery_recipient_input')),
          'Rina Demo',
        );
        await tester.enterText(
          find.byKey(const Key('delivery_phone_input')),
          '081234567890',
        );
        await tester.enterText(
          find.byKey(const Key('delivery_package_input')),
          'Dokumen dalam amplop cokelat',
        );
        await tester.enterText(
          find.byKey(const Key('delivery_weight_input')),
          '1',
        );
        await tester.enterText(
          find.byKey(const Key('delivery_length_input')),
          '20',
        );
        await tester.enterText(
          find.byKey(const Key('delivery_width_input')),
          '15',
        );
        await tester.enterText(
          find.byKey(const Key('delivery_height_input')),
          '10',
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('delivery_create_continue')));
        await tester.pumpAndSettle();
        expect(find.text('Konfirmasi Kirim'), findsWidgets);
        expect(find.text('Rina Demo'), findsWidgets);

        await tester.ensureVisible(
          find.byKey(const Key('delivery_confirm_ack')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('delivery_confirm_ack')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('delivery_confirm_submit')));
        await tester.tap(find.byKey(const Key('delivery_confirm_submit')));
        await tester.pumpAndSettle();

        expect(delivery.orders, hasLength(1));
        final order = delivery.orders.single;
        expect(find.text('Status Antar'), findsWidgets);
        expect(find.text('Belum ada tagihan'), findsWidgets);

        for (var i = 0; i < 4; i++) {
          await tester.tap(find.byKey(const Key('delivery_status_action')));
          await tester.pumpAndSettle();
        }

        expect(find.text('Tiba di tujuan (Demo)'), findsWidgets);
        expect(
          delivery.getOrder(order.id)!.status,
          DeliveryOrderStatus.arrived,
        );
        expect(find.text('Terkirim'), findsNothing);
        expect(find.text('Diterima'), findsNothing);

        await tester.tap(find.byKey(const Key('delivery_status_action')));
        await tester.pumpAndSettle();

        final updated = delivery.getOrder(order.id)!;
        expect(updated.handoverStatus, DeliveryHandoverStatus.recordedDemo);
        expect(updated.handover!.recipientName, 'Rina Demo');
        expect(find.text('Bukti demo tercatat'), findsWidgets);
        expect(find.text('Waktu bukti (Demo)'), findsOneWidget);
        expect(find.textContaining('bukti-serah-demo'), findsOneWidget);
        expect(find.text('Lunas'), findsNothing);
        expect(
          find.text('Pembayaran belum tersedia. Tarif Kirim belum ditetapkan.'),
          findsOneWidget,
        );
        expect(find.text('Buka Pembayaran (Demo)'), findsNothing);
        expect(find.text('Status Pembayaran'), findsNothing);

        final statusAction = tester.widget<AppPrimaryButton>(
          find.byKey(const Key('delivery_status_action')),
        );
        expect(statusAction.onPressed, isNull);

        await tester.tap(find.byKey(const Key('delivery_status_action')));
        await tester.pumpAndSettle();
        expect(find.text('Status Antar'), findsWidgets);
        expect(find.text('Status Pembayaran'), findsNothing);
      },
    );

    testWidgets(
      'unknown food and delivery order IDs render safe empty states',
      (tester) async {
        await _pumpApp(
          tester,
          location: '/food/orders/missing-food',
          food: _foodController(),
        );
        expect(find.text('Pesanan demo tidak ditemukan'), findsOneWidget);

        await _pumpApp(
          tester,
          location: '/delivery/orders/missing-delivery',
          delivery: _deliveryController(),
        );
        expect(find.text('Pesanan kirim demo tidak ditemukan'), findsOneWidget);
      },
    );
  });

  group('Phase 3E inventory and isolation', () {
    test('frozen 27-screen inventory keeps unique paths and indexes', () {
      final inventory = CustomerRoutes.inventory;
      expect(inventory, hasLength(27));
      expect(
        inventory.map((screen) => screen.index),
        List<int>.generate(27, (i) => i + 1),
      );
      expect(inventory.map((screen) => screen.path).toSet(), hasLength(27));
      expect(
        inventory.map((screen) => screen.routeName).toSet(),
        hasLength(27),
      );

      expect(inventory[16].path, CustomerRoutes.foodMerchants);
      expect(inventory[17].path, CustomerRoutes.foodMerchantDetailPattern);
      expect(inventory[18].path, CustomerRoutes.foodCheckout);
      expect(inventory[19].path, CustomerRoutes.foodOrderStatusPattern);
      expect(inventory[20].path, CustomerRoutes.deliveryCreate);
      expect(inventory[21].path, CustomerRoutes.deliveryConfirm);
      expect(inventory[22].path, CustomerRoutes.deliveryOrderStatusPattern);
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

  group('Phase 3E responsive layout', () {
    const viewports = [
      Size(320, 480),
      Size(320, 640),
      Size(360, 640),
      Size(400, 689),
      Size(412, 915),
    ];

    for (final size in viewports) {
      final label = '${size.width.toInt()}x${size.height.toInt()}';

      testWidgets('Makanan and Kirim screens have no overflow at $label', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final foodList = _foodController();
        await foodList.loadMerchants();
        await _pumpApp(
          tester,
          location: CustomerRoutes.foodMerchants,
          food: foodList,
          delivery: _deliveryController(),
        );
        await _scrollToEnd(tester);

        final foodMenu = _foodController();
        await _pumpApp(
          tester,
          location: '/food/merchants/merchant-001',
          food: foodMenu,
          delivery: _deliveryController(),
        );
        await _scrollToEnd(tester);

        final foodCheckout = _foodController();
        await foodCheckout.loadMerchants();
        foodCheckout.addToCart(foodCheckout.menuFor('merchant-001')[0]);
        foodCheckout.addToCart(foodCheckout.menuFor('merchant-001')[1]);
        foodCheckout.setCheckoutAddress('Jl. Demo No. 18, Jakarta (Demo)');
        await _pumpApp(
          tester,
          location: CustomerRoutes.foodCheckout,
          food: foodCheckout,
          delivery: _deliveryController(),
        );
        await _scrollToEnd(tester);

        final foodStatus = _foodController();
        final foodOrder = await _seedFoodOrder(foodStatus);
        await _pumpApp(
          tester,
          location: '/food/orders/${foodOrder.id}',
          food: foodStatus,
          delivery: _deliveryController(),
        );
        await _scrollToEnd(tester);

        await _pumpApp(
          tester,
          location: CustomerRoutes.deliveryCreate,
          food: _foodController(),
          delivery: _deliveryController(),
        );
        await _scrollToEnd(tester);

        final deliveryConfirm = _deliveryController();
        _seedDeliveryDraft(deliveryConfirm);
        await _pumpApp(
          tester,
          location: CustomerRoutes.deliveryConfirm,
          food: _foodController(),
          delivery: deliveryConfirm,
        );
        await _scrollToEnd(tester);

        final deliveryStatus = _deliveryController();
        final deliveryOrder = await _seedDeliveryOrder(
          deliveryStatus,
          arrived: true,
          handover: true,
        );
        await _pumpApp(
          tester,
          location: '/delivery/orders/${deliveryOrder.id}',
          food: _foodController(),
          delivery: deliveryStatus,
        );
        await _scrollToEnd(tester);
      });
    }
  });
}
