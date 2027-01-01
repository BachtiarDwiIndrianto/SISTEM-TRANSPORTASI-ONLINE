import 'package:driver/features/driver/models/driver_models.dart';
import 'package:driver/features/orders/presentation/driver_order_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('DriverOrderMap with empty polyline and phone width', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final order = DriverOrder(
      id: '1',
      publicId: 'ORD-2026-001',
      service: DriverService.ojek,
      status: DriverOrderStatus.enRoute,
      customerName: 'Budi',
      pickupAddress: 'Jl. Pemuda, Kebumen',
      destinationAddress: 'Stasiun Kebumen',
      createdAt: DateTime(2026, 12, 24, 9, 0),
      pickupLat: -7.670,
      pickupLng: 109.654,
      dropoffLat: -7.656,
      dropoffLng: 109.634,
      encodedPolyline: '',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DriverOrderMap(order: order),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    // Tap attribution toggle if present
    final infoBtn = find.byType(IconButton);
    if (infoBtn.evaluate().isNotEmpty) {
      await tester.tap(infoBtn.first);
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(find.byType(DriverOrderMap), findsOneWidget);
  });
}
