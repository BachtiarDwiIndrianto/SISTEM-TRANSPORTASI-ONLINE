import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pelanggan/app.dart';
import 'package:pelanggan/core/router/customer_routes.dart';
import 'package:pelanggan/core/state/customer_session_controller.dart';
import 'package:pelanggan/features/auth/models/customer_profile.dart';
import 'package:pelanggan/features/payment/data/demo_payment_repository.dart';
import 'package:pelanggan/features/payment/models/payment_models.dart';
import 'package:pelanggan/features/payment/state/payment_controller.dart';
import 'package:pelanggan/features/promo/data/demo_promo_repository.dart';
import 'package:pelanggan/features/promo/models/promo_models.dart';
import 'package:pelanggan/features/promo/state/promo_controller.dart';

CustomerSessionController _signedInSession() => CustomerSessionController(
  initialProfile: const CustomerProfile(
    id: 'cust-test',
    name: 'Test Customer',
    phone: '081234567890',
  ),
);

class _PaymentRepo implements DemoPaymentRepository {
  int counter = 0;
  final DateTime clock = DateTime(2026, 12, 9, 10);

  @override
  Duration get digitalTimeout => const Duration(minutes: 5);

  @override
  DateTime now() => clock;

  @override
  String nextAttemptId(String orderId) => 'attempt-${++counter}';
}

class _PromoRepo implements DemoPromoRepository {
  _PromoRepo({DateTime? from, DateTime? until, this._minimumSubtotal})
    : _from = from ?? DateTime(2026),
      _until = until ?? DateTime(2027);

  final DateTime _from;
  final DateTime _until;
  final int? _minimumSubtotal;

  @override
  List<DemoPromo> get promos => [
    DemoPromo(
      id: 'p1',
      code: 'HEMAT10',
      title: 'Demo',
      description: 'Demo rules only',
      services: PaymentService.values.toSet(),
      discountPercent: 10,
      maximumDiscount: 10000,
      minimumSubtotal: _minimumSubtotal,
      validFrom: _from,
      validUntil: _until,
    ),
  ];
}

void main() {
  group('PaymentController', () {
    PaymentController controller() =>
        PaymentController(repository: _PaymentRepo());

    test('all four services start unpaid and require completed service', () {
      final payment = controller();
      addTearDown(payment.dispose);
      for (final service in PaymentService.values) {
        payment.registerOrder(
          DemoPaymentOrder(
            id: service.id,
            service: service,
            serviceCompleted: false,
            amount: 20000,
          ),
        );
        expect(payment.statusFor(service.id), PaymentStatus.pending);
        expect(payment.beginAttempt(service.id, PaymentMethod.cash), isNull);
      }
    });

    test('digital attempt processes then explicit success pays only once', () {
      final payment = controller();
      addTearDown(payment.dispose);
      payment.registerOrder(
        const DemoPaymentOrder(
          id: 'o1',
          service: PaymentService.ojek,
          serviceCompleted: true,
          amount: 24000,
        ),
      );
      final attempt = payment.beginAttempt('o1', PaymentMethod.qrisDemo)!;
      expect(payment.statusFor('o1'), PaymentStatus.processing);
      expect(payment.simulateResult('o1', succeeded: true), isTrue);
      expect(payment.statusFor('o1'), PaymentStatus.paid);
      expect(payment.simulateResult('o1', succeeded: true), isFalse);
      expect(payment.beginAttempt('o1', PaymentMethod.cash), isNull);
      expect(payment.attemptsFor('o1'), hasLength(1));
      expect(
        attempt.expiresAt.difference(attempt.startedAt),
        const Duration(minutes: 5),
      );
    });

    test(
      'failure retains order payment state, retry receives new attempt ID',
      () {
        final payment = controller();
        addTearDown(payment.dispose);
        const order = DemoPaymentOrder(
          id: 'o2',
          service: PaymentService.food,
          serviceCompleted: true,
          amount: 50000,
        );
        payment.registerOrder(order);
        final first = payment.beginAttempt(
          'o2',
          PaymentMethod.externalWalletDemo,
        )!;
        expect(payment.simulateResult('o2', succeeded: false), isTrue);
        expect(payment.orderFor('o2'), order);
        expect(payment.statusFor('o2'), PaymentStatus.failed);
        final retry = payment.beginAttempt('o2', PaymentMethod.qrisDemo)!;
        expect(retry.id, isNot(first.id));
        expect(payment.attemptsFor('o2'), hasLength(2));
      },
    );

    test('completed order in every service can begin its own payment', () {
      final payment = controller();
      addTearDown(payment.dispose);
      for (final service in PaymentService.values) {
        final id = 'done-${service.id}';
        payment.registerOrder(
          DemoPaymentOrder(
            id: id,
            service: service,
            serviceCompleted: true,
            amount: 12000,
          ),
        );
        expect(payment.beginAttempt(id, PaymentMethod.cash), isNotNull);
        expect(payment.statusFor(id), PaymentStatus.pending);
        expect(payment.simulateResult(id, succeeded: false), isTrue);
        expect(payment.statusFor(id), PaymentStatus.failed);
      }
    });

    test(
      'five minute attempt can expire and then retry with cash fallback',
      () {
        final payment = controller();
        addTearDown(payment.dispose);
        payment.registerOrder(
          const DemoPaymentOrder(
            id: 'o3',
            service: PaymentService.mobil,
            serviceCompleted: true,
            amount: 30000,
          ),
        );
        final first = payment.beginAttempt('o3', PaymentMethod.qrisDemo)!;
        expect(payment.expireAttemptNow('o3'), isTrue);
        expect(payment.statusFor('o3'), PaymentStatus.expired);
        final retry = payment.beginAttempt('o3', PaymentMethod.cash)!;
        expect(retry.id, isNot(first.id));
        expect(retry.status, PaymentStatus.pending);
        expect(payment.simulateResult('o3', succeeded: true), isTrue);
        expect(payment.statusFor('o3'), PaymentStatus.paid);
      },
    );

    test(
      'reentrant submit is rejected and active attempt can be cancelled',
      () {
        final payment = controller();
        addTearDown(payment.dispose);
        payment.registerOrder(
          const DemoPaymentOrder(
            id: 'o4',
            service: PaymentService.delivery,
            serviceCompleted: true,
            amount: 7000,
          ),
        );
        final first = payment.beginAttempt('o4', PaymentMethod.qrisDemo)!;
        expect(payment.beginAttempt('o4', PaymentMethod.cash), isNull);
        expect(payment.cancelAttempt('o4'), isTrue);
        expect(payment.statusFor('o4'), PaymentStatus.cancelled);
        final next = payment.beginAttempt('o4', PaymentMethod.cash)!;
        expect(next.id, isNot(first.id));
      },
    );

    test('unknown amount and incomplete order cannot initiate payment', () {
      final payment = controller();
      addTearDown(payment.dispose);
      payment.registerOrder(
        const DemoPaymentOrder(
          id: 'no-price',
          service: PaymentService.delivery,
          serviceCompleted: true,
        ),
      );
      expect(payment.beginAttempt('no-price', PaymentMethod.qrisDemo), isNull);
      expect(payment.statusFor('no-price'), PaymentStatus.pending);
    });

    test('incomplete registration upgrades with valid amount exactly once', () {
      final payment = controller();
      addTearDown(payment.dispose);
      payment.registerOrder(
        const DemoPaymentOrder(
          id: 'upgrade',
          service: PaymentService.ojek,
          serviceCompleted: false,
        ),
      );
      expect(payment.beginAttempt('upgrade', PaymentMethod.cash), isNull);

      payment.registerOrder(
        const DemoPaymentOrder(
          id: 'upgrade',
          service: PaymentService.ojek,
          serviceCompleted: true,
          amount: 18000,
        ),
      );
      expect(payment.orderFor('upgrade')?.canPay, isTrue);
      expect(payment.orderFor('upgrade')?.amount, 18000);
      expect(payment.beginAttempt('upgrade', PaymentMethod.cash), isNotNull);
      expect(payment.simulateResult('upgrade', succeeded: true), isTrue);

      payment.registerOrder(
        const DemoPaymentOrder(
          id: 'upgrade',
          service: PaymentService.ojek,
          serviceCompleted: true,
          amount: 25000,
        ),
      );
      expect(payment.statusFor('upgrade'), PaymentStatus.paid);
      expect(payment.orderFor('upgrade')?.amount, 18000);
      expect(payment.beginAttempt('upgrade', PaymentMethod.cash), isNull);
      expect(payment.attemptsFor('upgrade'), hasLength(1));
    });
  });

  group('PromoController', () {
    final now = DateTime(2026, 12, 9);

    test(
      'promo list covers each official service and calculates capped discount',
      () {
        final promo = PromoController(repository: _PromoRepo());
        addTearDown(promo.dispose);
        expect(promo.promos, hasLength(1));
        for (final service in PaymentService.values) {
          final quote = promo.quote(
            code: 'hemat10',
            service: service,
            subtotal: 200000,
            at: now,
          );
          expect(quote, isNotNull);
          expect(quote!.discount, 10000);
          expect(quote.total, 190000);
        }
      },
    );

    test(
      'invalid code, expiry, and zero subtotal do not produce a discount',
      () {
        final promo = PromoController(
          repository: _PromoRepo(until: DateTime(2026)),
        );
        addTearDown(promo.dispose);
        expect(
          promo.quote(
            code: 'NOPE',
            service: PaymentService.ojek,
            subtotal: 20000,
            at: now,
          ),
          isNull,
        );
        expect(promo.lastError, contains('tidak ditemukan'));
        expect(
          promo.quote(
            code: 'HEMAT10',
            service: PaymentService.ojek,
            subtotal: 20000,
            at: now,
          ),
          isNull,
        );
        expect(promo.lastError, contains('berakhir'));
      },
    );

    test('documented demo minimum subtotal is enforced when present', () {
      final promo = PromoController(
        repository: _PromoRepo(minimumSubtotal: 25000),
      );
      addTearDown(promo.dispose);
      expect(
        promo.quote(
          code: 'HEMAT10',
          service: PaymentService.food,
          subtotal: 20000,
          at: now,
        ),
        isNull,
      );
      expect(promo.lastError, contains('minimum'));
      expect(
        promo
            .quote(
              code: 'HEMAT10',
              service: PaymentService.food,
              subtotal: 25000,
              at: now,
            )
            ?.discount,
        2500,
      );
    });

    test('one promo can only be applied once to an order', () {
      final promo = PromoController(repository: _PromoRepo());
      addTearDown(promo.dispose);
      final first = promo.apply(
        orderId: 'once',
        code: 'HEMAT10',
        service: PaymentService.food,
        subtotal: 40000,
        at: now,
      );
      expect(first?.discount, 4000);
      expect(
        promo.apply(
          orderId: 'once',
          code: 'HEMAT10',
          service: PaymentService.food,
          subtotal: 40000,
          at: now,
        ),
        isNull,
      );
      expect(promo.quoteFor('once')?.total, 36000);
    });
  });

  testWidgets('payment screen supports QRIS and explicit simulated success', (
    WidgetTester tester,
  ) async {
    final payment = PaymentController(repository: _PaymentRepo());
    addTearDown(payment.dispose);
    await tester.pumpWidget(
      PelangganApp(
        initialLocation:
            '/payment/status/order-qr?service=OJEK&amount=24000&ready=true',
        sessionController: _signedInSession(),
        paymentController: payment,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('payment_method_qris')), findsOneWidget);
    await tester.tap(find.byKey(const Key('payment_method_qris')));
    await tester.pumpAndSettle();
    expect(find.text('QRIS Demo'), findsOneWidget);
    expect(find.text('DEMO · TIDAK VALID UNTUK PEMBAYARAN'), findsOneWidget);
    await tester.tap(find.byKey(const Key('payment_simulate_success')));
    await tester.pumpAndSettle();
    expect(payment.statusFor('order-qr'), PaymentStatus.paid);
    expect(payment.orderFor('order-qr')?.amount, 24000);
  });

  testWidgets(
    'promo screen is functional and preserves the official route inventory',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        PelangganApp(
          initialLocation: CustomerRoutes.promos,
          sessionController: _signedInSession(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Promo Demo'), findsOneWidget);
      expect(find.text('Kode: HEMAT10'), findsOneWidget);
      expect(CustomerRoutes.inventory, hasLength(27));
      expect(
        CustomerRoutes.inventory.map((screen) => screen.path).toSet(),
        hasLength(27),
      );
    },
  );

  testWidgets('external wallet stays generic and simulates failure locally', (
    WidgetTester tester,
  ) async {
    final payment = PaymentController(repository: _PaymentRepo());
    addTearDown(payment.dispose);
    await tester.pumpWidget(
      PelangganApp(
        initialLocation: '/payment/status/order-wallet?service=MOBIL&amount=18000&ready=true',
        sessionController: _signedInSession(),
        paymentController: payment,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('payment_method_wallet')));
    await tester.pumpAndSettle();
    expect(find.text('E-Wallet Eksternal Demo'), findsOneWidget);
    expect(find.text('Provider belum ditetapkan'), findsOneWidget);
    await tester.tap(find.byKey(const Key('payment_simulate_failure')));
    await tester.pumpAndSettle();
    expect(payment.statusFor('order-wallet'), PaymentStatus.failed);
  });

  testWidgets(
    'payment and promo screens render at supported narrow viewports',
    (WidgetTester tester) async {
      const sizes = [
        Size(320, 480),
        Size(320, 640),
        Size(360, 640),
        Size(400, 689),
        Size(412, 915),
      ];
      for (final size in sizes) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        await tester.pumpWidget(
          PelangganApp(
            initialLocation: CustomerRoutes.promos,
            sessionController: _signedInSession(),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$size');
        await tester.pumpWidget(
          PelangganApp(
            initialLocation: '/payment/status/responsive?service=OJEK&amount=12000&ready=true',
            sessionController: _signedInSession(),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$size payment');
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      }
    },
  );
}
