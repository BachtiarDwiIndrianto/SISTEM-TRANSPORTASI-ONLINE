import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pelanggan/features/payment/presentation/payment_method_selector.dart';

void main() {
  testWidgets('menyediakan QRIS Midtrans, QRIS lokal, E-Wallet, dan Tunai', (
    tester,
  ) async {
    String selected = 'QRIS';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => PaymentMethodSelector(
              keyPrefix: 'food_payment',
              value: selected,
              onChanged: (value) => setState(() => selected = value),
            ),
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('food_payment_qris')), findsOneWidget);
    expect(find.byKey(const Key('food_payment_qris_local')), findsOneWidget);
    expect(find.byKey(const Key('food_payment_ewallet')), findsOneWidget);
    expect(find.byKey(const Key('food_payment_cash')), findsOneWidget);
    expect(find.text('QRIS simulasi (mock lokal)'), findsOneWidget);

    await tester.tap(find.byKey(const Key('food_payment_qris')));
    expect(selected, 'MIDTRANS');
    await tester.tap(find.byKey(const Key('food_payment_cash')));
    expect(selected, 'CASH');
  });

  testWidgets('tombol tidak mengubah pilihan saat submit berjalan', (
    tester,
  ) async {
    var changed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PaymentMethodSelector(
            keyPrefix: 'delivery_payment',
            enabled: false,
            value: 'QRIS',
            onChanged: (_) => changed = true,
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('delivery_payment_ewallet')));
    expect(changed, isFalse);
  });
}
