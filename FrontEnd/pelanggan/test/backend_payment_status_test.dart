import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pelanggan/features/payment/models/payment_models.dart';
import 'package:pelanggan/features/payment/presentation/backend_payment_card.dart';

Widget _card(
  BackendPayment payment, {
  VoidCallback? onStartPayment,
  ValueChanged<String>? onStartLocalPayment,
  ValueChanged<String>? onLocalMockResult,
  VoidCallback? onCashFallback,
}) => MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: BackendPaymentCard(
            payment: payment,
            onRefresh: () {},
            onStartPayment: onStartPayment,
            onStartLocalPayment: onStartLocalPayment,
            onLocalMockResult: onLocalMockResult,
            onCashFallback: onCashFallback,
          ),
        ),
      ),
    );

void main() {
  testWidgets('menampilkan status dan tautan Midtrans dari server', (
    tester,
  ) async {
    final payment = BackendPayment.fromResponse({
      'orderId': '42',
      'method': 'MIDTRANS',
      'status': 'PENDING',
      'amount': 27500,
      'paymentUrl': 'https://example.test/pay/42',
    });

    await tester.pumpWidget(_card(payment));

    expect(find.byKey(const Key('backend_payment_status')), findsOneWidget);
    expect(find.text('Menunggu pembayaran'), findsOneWidget);
    expect(find.text('Lunas'), findsNothing);
    expect(find.byKey(const Key('backend_payment_url')), findsOneWidget);
    expect(find.text('https://example.test/pay/42'), findsOneWidget);
  });

  testWidgets('menandai lunas hanya ketika server mengirim PAID', (
    tester,
  ) async {
    final payment = BackendPayment.fromResponse({
      'orderId': '42',
      'method': 'MIDTRANS',
      'status': 'PAID',
      'amount': '27500',
      'confirmedAt': '2026-12-18T10:00:00Z',
    });

    await tester.pumpWidget(_card(payment));

    expect(find.text('Lunas'), findsOneWidget);
    expect(find.text('Menunggu pembayaran'), findsNothing);
    expect(find.byKey(const Key('backend_payment_url')), findsNothing);
  });

  testWidgets('memulai QRIS simulasi lokal setelah layanan selesai', (
    tester,
  ) async {
    final payment = BackendPayment.fromResponse({
      'orderId': '90',
      'method': 'QRIS',
      'status': 'PENDING',
      'amount': 23000,
      'orderStatus': 'COMPLETED',
      'isLocalMock': true,
      'maxAttempts': 3,
      'canStartPayment': true,
    });
    String? startedMethod;

    await tester.pumpWidget(
      _card(
        payment,
        onStartLocalPayment: (method) => startedMethod = method,
      ),
    );

    expect(find.text('QRIS belum tersedia'), findsNothing);
    expect(find.byKey(const Key('backend_start_digital_payment')),
        findsOneWidget);
    await tester.tap(find.byKey(const Key('backend_start_digital_payment')));
    expect(startedMethod, 'QRIS');
  });

  testWidgets('menampilkan hasil simulasi dan fallback Tunai dari server', (
    tester,
  ) async {
    final payment = BackendPayment.fromResponse({
      'orderId': '90',
      'method': 'EWALLET',
      'status': 'PENDING',
      'amount': 23000,
      'orderStatus': 'COMPLETED',
      'isLocalMock': true,
      'attemptCount': 1,
      'maxAttempts': 3,
      'latestAttemptStatus': 'PENDING',
      'canFallbackToCash': false,
    });
    final results = <String>[];

    await tester.pumpWidget(
      _card(
        payment,
        onLocalMockResult: (status) => results.add(status),
      ),
    );

    expect(find.text('Menunggu pembayaran'), findsOneWidget);
    expect(find.text('1 dari 3'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('local_mock_result_paid')));
    await tester.tap(find.byKey(const Key('local_mock_result_paid')));
    await tester.ensureVisible(
        find.byKey(const Key('local_mock_result_failed')));
    await tester.tap(find.byKey(const Key('local_mock_result_failed')));
    expect(results, ['PAID', 'FAILED']);
  });

  testWidgets('menampilkan tombol refund dan fallback Tunai saat dibutuhkan', (
    tester,
  ) async {
    final paid = BackendPayment.fromResponse({
      'orderId': '91',
      'method': 'QRIS',
      'status': 'PAID',
      'amount': 23000,
      'orderStatus': 'COMPLETED',
      'isLocalMock': true,
      'attemptCount': 1,
      'maxAttempts': 3,
    });
    String? refundStatus;

    await tester.pumpWidget(
      _card(paid, onLocalMockResult: (status) => refundStatus = status),
    );
    expect(find.text('Lunas'), findsOneWidget);
    await tester.tap(find.byKey(const Key('local_mock_result_refunded')));
    expect(refundStatus, 'REFUNDED');

    final failed = BackendPayment.fromResponse({
      'orderId': '92',
      'method': 'QRIS',
      'status': 'FAILED',
      'amount': 23000,
      'orderStatus': 'COMPLETED',
      'isLocalMock': true,
      'attemptCount': 3,
      'maxAttempts': 3,
      'canStartPayment': false,
      'canFallbackToCash': true,
    });
    var cashFallback = false;

    await tester.pumpWidget(
      _card(failed, onCashFallback: () => cashFallback = true),
    );
    expect(find.text('Pembayaran gagal'), findsOneWidget);
    await tester.tap(find.byKey(const Key('backend_cash_fallback')));
    expect(cashFallback, isTrue);
  });

  testWidgets('kartu simulasi tidak meluber pada layar 320px', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final payment = BackendPayment.fromResponse({
      'orderId': '90',
      'method': 'QRIS',
      'status': 'PENDING',
      'amount': 23000,
      'orderStatus': 'COMPLETED',
      'isLocalMock': true,
      'attemptCount': 1,
      'maxAttempts': 3,
      'latestAttemptStatus': 'PENDING',
      'canFallbackToCash': false,
    });

    await tester.pumpWidget(_card(payment, onLocalMockResult: (_) {}));
    await tester.ensureVisible(find.byKey(const Key('local_mock_result_paid')));
    expect(tester.takeException(), isNull);
  });
}
