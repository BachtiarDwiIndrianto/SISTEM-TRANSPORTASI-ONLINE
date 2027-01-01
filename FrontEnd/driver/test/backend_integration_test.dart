import 'dart:convert';

import 'package:driver/app.dart';
import 'package:driver/core/network/api_client.dart';
import 'package:driver/core/router/driver_routes.dart';
import 'package:driver/core/services/api_service.dart';
import 'package:driver/features/driver/models/driver_models.dart';
import 'package:driver/features/driver/state/driver_app_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('DriverAppController syncs auth, onboarding, availability, offer, trip, history, earnings and notifications with backend', () async {
    String availability = 'OFFLINE';
    String orderStatus = 'CREATED';
    int orderVersion = 1;
    bool offerAccepted = false;
    bool notificationRead = false;
    final recordedLocations = <Map<String, Object?>>[];
    final submittedDocs = <String>[];
    final createdVehicles = <Map<String, Object?>>[];

    final mockClient = MockClient((request) async {
      final path = request.url.path;
      expect(request.headers['X-Client-Type'], 'DRIVER_APP');

      if (request.method == 'POST' && path.endsWith('/auth/sessions')) {
        return http.Response(
          jsonEncode({
            'data': {
              'accessToken': 'jwt-driver-123',
              'refreshToken': 'ref-driver-123',
              'user': {
                'id': '76ded398-5b7f-4c23-b7d6-719a25c14ae0',
                'name': 'Raka Wijaya',
                'phone': '081311223344',
                'email': 'raka.driver@example.com',
                'role': 'driver',
                'driverVerificationStatus': 'APPROVED',
              },
            },
          }),
          200,
        );
      }

      expect(request.headers['Authorization'], 'Bearer jwt-driver-123');

      if (request.method == 'GET' && path.endsWith('/drivers/me')) {
        return http.Response(
          jsonEncode({
            'data': {
              'public_id': '76ded398-5b7f-4c23-b7d6-719a25c14ae0',
              'name': 'Raka Wijaya',
              'phone': '081311223344',
              'email': 'raka.driver@example.com',
              'driver': {
                'id': '1',
                'verification_status': 'APPROVED',
                'availability_status': availability,
                'vehicle_count': 1 + createdVehicles.length,
              },
            },
          }),
          200,
        );
      }

      if (request.method == 'GET' &&
          path.endsWith('/drivers/me/verification')) {
        return http.Response(
          jsonEncode({
            'data': {
              'driverId': '1',
              'verificationStatus': 'APPROVED',
              'documents': [
                {
                  'documentType': 'KTP',
                  'status': 'APPROVED',
                  'reviewNote': null,
                },
                {
                  'documentType': 'SIM',
                  'status': 'APPROVED',
                  'reviewNote': null,
                },
                {
                  'documentType': 'STNK',
                  'status': 'APPROVED',
                  'reviewNote': null,
                },
              ],
            },
          }),
          200,
        );
      }

      if (request.method == 'POST' && path.endsWith('/drivers/me/documents')) {
        final body = jsonDecode(request.body) as Map<String, Object?>;
        submittedDocs.add(body['documentType']!.toString());
        return http.Response(
          jsonEncode({
            'data': {
              'driverId': '1',
              'documentType': body['documentType'],
              'status': 'PENDING',
            },
          }),
          201,
        );
      }

      if (request.method == 'GET' && path.endsWith('/drivers/me/vehicles')) {
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id': '10',
                'vehicleType': 'MOTOR',
                'brandModel': 'Honda Beat Street',
                'plateNumber': 'B 4512 KJM',
                'stnkNumber': 'STNK-OJEK-001',
                'isPrimary': true,
              },
              ...createdVehicles,
            ],
          }),
          200,
        );
      }

      if (request.method == 'POST' && path.endsWith('/drivers/me/vehicles')) {
        final body = jsonDecode(request.body) as Map<String, Object?>;
        createdVehicles.add({
          'id': '11',
          'vehicleType': body['vehicleType'],
          'brandModel': body['brandModel'],
          'plateNumber': body['plateNumber'],
          'stnkNumber': body['stnkNumber'],
          'isPrimary': false,
        });
        return http.Response(
          jsonEncode({
            'data': {'vehicleId': '11'},
          }),
          201,
        );
      }

      if (request.method == 'PATCH' &&
          path.endsWith('/drivers/me/availability')) {
        final body = jsonDecode(request.body) as Map<String, Object?>;
        availability = body['availabilityStatus']!.toString();
        return http.Response(
          jsonEncode({
            'data': {'driverId': '1', 'availabilityStatus': availability},
          }),
          200,
        );
      }

      if (request.method == 'PUT' && path.endsWith('/drivers/me/location')) {
        final body = jsonDecode(request.body) as Map<String, Object?>;
        recordedLocations.add(body);
        return http.Response(
          jsonEncode({
            'data': {'recorded': true, 'driverId': '1'},
          }),
          200,
        );
      }

      if (request.method == 'GET' && path.endsWith('/drivers/me/offers')) {
        return http.Response(
          jsonEncode({
            'data': offerAccepted
                ? []
                : [
                    {
                      'offerId': '501',
                      'orderId': '9001',
                      'publicId': 'OJ-TEST1234',
                      'serviceCode': 'OJEK',
                      'customerName': 'Nadia Pratama',
                      'note': 'Depan gerbang',
                      'pickup': {
                        'latitude': '-7.6701000',
                        'longitude': '109.6543000',
                      },
                      'dropoff': {
                        'latitude': '-7.6685000',
                        'longitude': '109.6512000',
                      },
                      'createdAt': '2026-12-16T10:00:00.000Z',
                    },
                  ],
          }),
          200,
        );
      }

      if (request.method == 'POST' && path.endsWith('/orders/9001/accept')) {
        offerAccepted = true;
        orderStatus = 'ACCEPTED';
        orderVersion = 2;
        return http.Response(
          jsonEncode({
            'data': {'orderId': '9001', 'status': 'ACCEPTED', 'version': 2},
          }),
          200,
        );
      }

      if (request.method == 'POST' && path.endsWith('/orders/9001/events')) {
        final body = jsonDecode(request.body) as Map<String, Object?>;
        final event = body['event'];
        if (event == 'START_PICKUP') {
          orderStatus = 'DRIVER_EN_ROUTE';
        } else if (event == 'DRIVER_ARRIVED') {
          orderStatus = 'DRIVER_ARRIVED';
        } else if (event == 'START_TRIP') {
          orderStatus = 'IN_TRIP';
        } else if (event == 'COMPLETE_TRIP') {
          orderStatus = 'COMPLETED';
        }
        orderVersion += 1;
        return http.Response(
          jsonEncode({
            'data': {
              'orderId': '9001',
              'status': orderStatus,
              'version': orderVersion,
            },
          }),
          200,
        );
      }

      if (request.method == 'GET' && path.endsWith('/orders/9001')) {
        return http.Response(
          jsonEncode({
            'data': {
              'id': '9001',
              'publicId': 'OJ-TEST1234',
              'serviceCode': 'OJEK',
              'status': orderStatus,
              'version': orderVersion,
              'paymentStatus': 'PENDING',
              'paymentMethod': 'CASH',
              'customerName': 'Nadia Pratama',
              'note': 'Depan gerbang',
              'pickup': {'latitude': -7.6701, 'longitude': 109.6543},
              'dropoff': {'latitude': -7.6685, 'longitude': 109.6512},
              'createdAt': '2026-12-16T10:00:00.000Z',
            },
          }),
          200,
        );
      }

      if (request.method == 'GET' && path.endsWith('/orders')) {
        return http.Response(
          jsonEncode({
            'data': offerAccepted
                ? [
                    {
                      'id': '9001',
                      'publicId': 'OJ-TEST1234',
                      'serviceCode': 'OJEK',
                      'status': orderStatus,
                      'version': orderVersion,
                      'paymentStatus': 'PENDING',
                      'paymentMethod': 'CASH',
                      'customerName': 'Nadia Pratama',
                      'pickup': {'latitude': -7.6701, 'longitude': 109.6543},
                      'dropoff': {'latitude': -7.6685, 'longitude': 109.6512},
                      'createdAt': '2026-12-16T10:00:00.000Z',
                    },
                  ]
                : [],
          }),
          200,
        );
      }

      if (request.method == 'GET' && path.endsWith('/drivers/me/earnings')) {
        return http.Response(
          jsonEncode({
            'data': orderStatus == 'COMPLETED'
                ? [
                    {
                      'id': '77',
                      'orderId': '9001',
                      'publicId': 'OJ-TEST1234',
                      'serviceCode': 'OJEK',
                      'amount': null,
                      'status': 'PENDING_RULE',
                      'createdAt': '2026-12-16T10:20:00.000Z',
                    },
                  ]
                : [],
          }),
          200,
        );
      }

      if (request.method == 'GET' && path.endsWith('/notifications')) {
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id': '301',
                'type': 'DRIVER_APPROVED',
                'title': 'Akun mitra terverifikasi',
                'body': 'Siap menerima pesanan.',
                'isRead': notificationRead,
                'createdAt': '2026-12-16T09:00:00.000Z',
              },
            ],
          }),
          200,
        );
      }

      if (request.method == 'PATCH' && path.endsWith('/notifications/301')) {
        notificationRead = true;
        return http.Response(
          jsonEncode({
            'data': {'id': '301', 'isRead': true},
          }),
          200,
        );
      }

      if (request.method == 'DELETE' &&
          path.endsWith('/auth/sessions/current')) {
        return http.Response(
          jsonEncode({
            'data': {'revoked': true},
          }),
          200,
        );
      }

      if (request.method == 'GET' && path.endsWith('/awards/me')) {
        return http.Response(
          jsonEncode({
            'data': {'award': null, 'reason': 'SPK_NOT_READY'},
          }),
          200,
        );
      }

      return http.Response(
        jsonEncode({
          'error': {'code': 'NOT_FOUND', 'message': 'Unhandled $path'},
        }),
        404,
      );
    });

    final apiService = ApiService(
      client: ApiClient(
        client: mockClient,
        baseUrl: 'http://localhost:3000/api/v1',
      ),
    );
    final controller = DriverAppController(apiService: apiService);

    final loginErr = await controller.loginWithBackend(
      identity: 'raka.driver@example.com',
      password: 'password123',
    );
    expect(loginErr, isNull);
    expect(controller.hasBackendSession, isTrue);
    expect(controller.profile?.name, 'Raka Wijaya');
    expect(controller.profile?.isDemo, isFalse);
    expect(controller.verificationStatus, DriverVerificationStatus.approved);
    expect(controller.award, isNull);
    expect(controller.vehicles, hasLength(1));
    expect(controller.activeVehicle?.plateNumber, 'B 4512 KJM');
    expect(controller.notifications, hasLength(1));

    expect(
      await controller.submitDocumentBackend(
        documentType: 'KTP',
        fileBytes: '%PDF-1.4 test'.codeUnits,
        mimeType: 'application/pdf',
      ),
      isNull,
    );
    expect(submittedDocs, ['KTP']);

    expect(
      await controller.saveVehicleBackend(
        brandModel: 'Yamaha NMAX',
        plateNumber: 'B 9999 ABC',
        stnkNumber: 'STNK-9999',
        type: DriverService.ojek,
      ),
      isNull,
    );
    expect(controller.vehicles, hasLength(2));

    expect(await controller.setAvailabilityAsync(true), isNull);
    expect(controller.isOnlineDemo, isTrue);
    expect(controller.offers, hasLength(1));
    expect(controller.offers.single.publicId, 'OJ-TEST1234');
    expect(controller.offers.single.customerName, 'Nadia Pratama');

    expect(await controller.acceptOfferAsync('9001'), isNull);
    expect(controller.activeOrder?.status, DriverOrderStatus.accepted);
    expect(controller.activeOrder?.version, 2);

    expect(
      await controller.sendLocationAsync(
        lat: -7.6701,
        lng: 109.6543,
        orderId: '9001',
      ),
      isNull,
    );
    expect(recordedLocations, hasLength(1));

    expect(await controller.startPickupAsync('9001'), isNull);
    expect(controller.activeOrder?.status, DriverOrderStatus.enRoute);

    expect(await controller.markArrivedAsync('9001'), isNull);
    expect(controller.activeOrder?.status, DriverOrderStatus.arrived);

    expect(await controller.startTripAsync('9001'), isNull);
    expect(controller.activeOrder?.status, DriverOrderStatus.inTrip);

    expect(await controller.completeTripAsync('9001'), isNull);
    expect(controller.activeOrder, isNull);
    expect(controller.history, hasLength(1));
    expect(controller.earnings, hasLength(1));
    expect(controller.earnings.single.publicId, 'OJ-TEST1234');
    expect(controller.earnings.single.status, 'PENDING_RULE');

    await controller.markNotificationReadAsync('301');
    expect(notificationRead, isTrue);
    expect(controller.unreadNotificationCount, 0);

    await controller.logout();
    expect(controller.isAuthenticated, isFalse);
    expect(controller.hasBackendSession, isFalse);
    controller.dispose();
  });

  testWidgets(
    'Backend connected Home renders Supabase driver profile and offers',
    (tester) async {
      final mockClient = MockClient((request) async {
        final path = request.url.path;
        if (request.method == 'POST' && path.endsWith('/auth/sessions')) {
          return http.Response(
            jsonEncode({
              'data': {
                'accessToken': 'jwt-ui-1',
                'user': {
                  'id': 'drv-1',
                  'name': 'Raka Wijaya',
                  'phone': '081311223344',
                  'email': 'raka.driver@example.com',
                  'role': 'driver',
                  'driverVerificationStatus': 'APPROVED',
                },
              },
            }),
            200,
          );
        }
        if (path.endsWith('/drivers/me')) {
          return http.Response(
            jsonEncode({
              'data': {
                'public_id': 'drv-1',
                'name': 'Raka Wijaya',
                'phone': '081311223344',
                'email': 'raka.driver@example.com',
                'driver': {
                  'id': '1',
                  'verification_status': 'APPROVED',
                  'availability_status': 'ONLINE',
                  'vehicle_count': 1,
                },
              },
            }),
            200,
          );
        }
        if (path.endsWith('/drivers/me/verification')) {
          return http.Response(
            jsonEncode({
              'data': {
                'driverId': '1',
                'verificationStatus': 'APPROVED',
                'documents': [
                  {'documentType': 'KTP', 'status': 'APPROVED'},
                  {'documentType': 'SIM', 'status': 'APPROVED'},
                  {'documentType': 'STNK', 'status': 'APPROVED'},
                ],
              },
            }),
            200,
          );
        }
        if (path.endsWith('/drivers/me/vehicles')) {
          return http.Response(
            jsonEncode({
              'data': [
                {
                  'id': '10',
                  'vehicleType': 'MOTOR',
                  'brandModel': 'Honda Beat Street',
                  'plateNumber': 'B 4512 KJM',
                  'stnkNumber': 'STNK-OJEK-001',
                  'isPrimary': true,
                },
              ],
            }),
            200,
          );
        }
        if (path.endsWith('/drivers/me/offers')) {
          return http.Response(
            jsonEncode({
              'data': [
                {
                  'offerId': '501',
                  'orderId': '9001',
                  'publicId': 'OJ-UI-9001',
                  'serviceCode': 'OJEK',
                  'customerName': 'Nadia Pratama',
                  'pickup': {'latitude': -7.6701, 'longitude': 109.6543},
                  'dropoff': {'latitude': -7.6685, 'longitude': 109.6512},
                  'createdAt': '2026-12-16T10:00:00.000Z',
                },
              ],
            }),
            200,
          );
        }
        return http.Response(jsonEncode({'data': []}), 200);
      });

      final controller = DriverAppController(
        apiService: ApiService(
          client: ApiClient(
            client: mockClient,
            baseUrl: 'http://localhost:3000/api/v1',
          ),
        ),
      );
      await controller.loginWithBackend(
        identity: 'raka.driver@example.com',
        password: 'password123',
      );

      await tester.pumpWidget(
        DriverApp(controller: controller, initialLocation: DriverRoutes.home),
      );
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Halo, Raka Wijaya'), findsOneWidget);
      expect(
        find.textContaining('ONLINE · siap menerima pesanan'),
        findsOneWidget,
      );

      await tester.drag(
        find.byKey(const Key('driver_home_content')),
        const Offset(0, -400),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(controller.offers, hasLength(1));
      final offerButton = find.text('Buka tawaran Ojek (OJ-UI-9001)');
      await tester.scrollUntilVisible(
        offerButton,
        200,
        scrollable: find.byKey(const Key('driver_home_content')),
      );
      expect(offerButton, findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      controller.dispose();
    },
  );
}
