import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pelanggan/core/network/api_client.dart';
import 'package:pelanggan/core/theme/app_theme.dart';
import 'package:pelanggan/features/orders/presentation/customer_order_screens.dart';

Widget _wrapScreen(CustomerOrderScreen screen) {
  return MaterialApp(theme: AppTheme.light, home: screen);
}

Future<Map<String, Object?>> _mockServices() async => {
  'data': [
    {'serviceId': 'svc-ojek', 'code': 'OJEK', 'name': 'Ojek', 'isAvailableForNewOrders': true},
  ],
};

Future<Map<String, Object?>> _mockEmptyAddresses() async => {'data': <Object?>[]};

void main() {
  testWidgets(
    'Typing keyword in pickup and destination immediately shows nearest suggestions',
    (tester) async {
      final calls = <(String, double?, double?)>[];

      await tester.pumpWidget(
        _wrapScreen(
          CustomerOrderScreen(
            listServices: _mockServices,
            listAddresses: _mockEmptyAddresses,
            enableInitialDeviceLocation: false,
            showMapTiles: false,
            searchDebounce: const Duration(milliseconds: 50),
            searchPlaces: (query, {latitude, longitude}) async {
              calls.add((query, latitude, longitude));
              if (query.toLowerCase() == 'stasiun') {
                return {
                  'data': [
                    {
                      'name': 'Stasiun Gambir',
                      'subtitle': 'Gambir, Jakarta Pusat',
                      'address': 'Stasiun Gambir, Gambir, Jakarta Pusat',
                      'latitude': -6.176655,
                      'longitude': 106.830583,
                      'distanceMeters': 3600,
                    },
                    {
                      'name': 'Stasiun Sudirman',
                      'subtitle': 'Jalan Kendal, Menteng',
                      'address': 'Stasiun Sudirman, Jalan Kendal, Menteng',
                      'latitude': -6.202408,
                      'longitude': 106.823449,
                      'distanceMeters': 250,
                    },
                  ],
                };
              }
              return {
                'data': [
                  {
                    'name': 'Monas',
                    'subtitle': 'Gambir, Jakarta Pusat',
                    'address': 'Monas, Gambir, Jakarta Pusat',
                    'latitude': -6.175392,
                    'longitude': 106.827153,
                    'distanceMeters': 3000,
                  },
                ],
              };
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('order_pickup_input')),
        'stasiun',
      );
      await tester.pump(const Duration(milliseconds: 60));
      await tester.pumpAndSettle();

      expect(calls, hasLength(1));
      expect(calls.first.$1, 'stasiun');
      expect(find.text('Stasiun Sudirman'), findsOneWidget);
      expect(find.text('250 m'), findsOneWidget);
      expect(find.text('Stasiun Gambir'), findsOneWidget);
      expect(find.text('3.6 km'), findsOneWidget);

      // Nearest suggestion (250 m) must appear above farther suggestion (3.6 km).
      final sudirmanY = tester.getTopLeft(find.text('Stasiun Sudirman')).dy;
      final gambirY = tester.getTopLeft(find.text('Stasiun Gambir')).dy;
      expect(sudirmanY, lessThan(gambirY));

      await tester.tap(find.text('Stasiun Sudirman'));
      await tester.pumpAndSettle();

      expect(find.text('Stasiun Sudirman, Jalan Kendal, Menteng'), findsOneWidget);
      expect(find.text('Titik siap'), findsOneWidget);

      // Typing destination should bias search around selected pickup coordinates.
      await tester.enterText(
        find.byKey(const Key('order_destination_input')),
        'mo',
      );
      await tester.pump(const Duration(milliseconds: 60));
      await tester.pumpAndSettle();

      expect(calls, hasLength(2));
      expect(calls.last.$1, 'mo');
      expect(calls.last.$2, closeTo(-6.202408, 0.0001));
      expect(calls.last.$3, closeTo(106.823449, 0.0001));
      expect(find.text('Monas'), findsOneWidget);
      expect(find.text('3.0 km'), findsOneWidget);
    },
  );

  testWidgets(
    'Saved addresses matching typed keyword appear immediately alongside search states',
    (tester) async {
      final completer = Completer<Map<String, Object?>>();

      await tester.pumpWidget(
        _wrapScreen(
          CustomerOrderScreen(
            listServices: _mockServices,
            listAddresses: () async => {
              'data': [
                {
                  'label': 'Kantor Sudirman',
                  'addressLine': 'Menara BCA, Jl. MH Thamrin',
                  'latitude': -6.195,
                  'longitude': 106.823,
                },
              ],
            },
            enableInitialDeviceLocation: false,
            showMapTiles: false,
            searchDebounce: Duration.zero,
            searchPlaces: (query, {latitude, longitude}) => completer.future,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('order_pickup_input')),
        'kantor',
      );
      await tester.pump();

      // Saved match renders immediately even before remote response completes.
      expect(find.text('Kantor Sudirman'), findsOneWidget);
      expect(find.text('Menara BCA, Jl. MH Thamrin'), findsOneWidget);

      completer.complete({'data': <Object?>[]});
      await tester.pumpAndSettle();
      expect(find.text('Kantor Sudirman'), findsOneWidget);
    },
  );

  testWidgets(
    'Shows loading, empty, and retryable error states cleanly on 320px width',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      var shouldFail = true;
      await tester.pumpWidget(
        _wrapScreen(
          CustomerOrderScreen(
            listServices: _mockServices,
            listAddresses: _mockEmptyAddresses,
            enableInitialDeviceLocation: false,
            showMapTiles: false,
            searchDebounce: Duration.zero,
            searchPlaces: (query, {latitude, longitude}) async {
              if (shouldFail) {
                throw const ApiException(
                  statusCode: 502,
                  code: 'PLACE_SEARCH_UNAVAILABLE',
                  message: 'Layanan pencarian sedang sibuk.',
                );
              }
              return {'data': <Object?>[]};
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('order_pickup_input')),
        'blok',
      );
      await tester.pumpAndSettle();

      expect(find.text('Layanan pencarian sedang sibuk.'), findsOneWidget);
      expect(find.text('Coba lagi'), findsOneWidget);

      shouldFail = false;
      await tester.tap(find.text('Coba lagi'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('belum ditemukan'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
