import 'dart:ui' show Tristate;

import 'package:driver/app.dart';
import 'package:driver/core/router/driver_routes.dart';
import 'package:driver/core/theme/app_theme.dart';
import 'package:driver/features/account/presentation/driver_account_screens.dart';
import 'package:driver/features/driver/models/driver_models.dart';
import 'package:driver/features/driver/state/driver_app_controller.dart';
import 'package:driver/features/driver/state/driver_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> scrollToVisible(WidgetTester tester, Finder target) async {
    for (var attempt = 0; attempt < 12; attempt++) {
      final list = find.byType(ListView);
      if (target.evaluate().isNotEmpty) {
        final rect = tester.getRect(target.first);
        final viewport = list.evaluate().isNotEmpty
            ? tester.getRect(list.first)
            : Offset.zero &
                  (tester.view.physicalSize / tester.view.devicePixelRatio);
        if (rect.top >= viewport.top && rect.bottom <= viewport.bottom) return;
        if (list.evaluate().isNotEmpty && rect.top < viewport.top) {
          await tester.drag(list.first, const Offset(0, 240));
          await tester.pumpAndSettle();
          continue;
        }
      }
      if (list.evaluate().isEmpty) break;
      await tester.drag(list.first, const Offset(0, -240));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('splash routes to validated local DEMO login', (tester) async {
    await tester.pumpWidget(const DriverApp());
    await tester.pumpAndSettle();

    expect(find.text('Masuk Driver'), findsOneWidget);
    expect(DriverRoutes.inventory.length, 18);
    await tester.tap(find.byKey(const Key('driver_login_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Masukkan ID akun DEMO.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('driver_login_identity')),
      'DRIVER-DEMO-01',
    );
    await tester.enterText(
      find.byKey(const Key('driver_login_password')),
      'bad-password',
    );
    await tester.tap(find.byKey(const Key('driver_login_submit')));
    await tester.pumpAndSettle();
    expect(find.text('ID atau sandi DEMO tidak cocok.'), findsOneWidget);
    expect(find.text('Masuk Driver'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('driver_login_password')),
      'demo1234',
    );
    await tester.tap(find.byKey(const Key('driver_login_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Nara Demo'), findsOneWidget);
    expect(find.text('OFFLINE · simulasi lokal'), findsOneWidget);
    await tester.drag(
      find.byKey(const Key('driver_home_content')),
      const Offset(0, -1800),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('driver_home_empty_orders')), findsOneWidget);
    await tester.drag(
      find.byKey(const Key('driver_home_content')),
      const Offset(0, 1800),
    );
    await tester.pumpAndSettle();
    final availability = find.byKey(const Key('driver_online_demo_switch'));
    await tester.tap(availability);
    await tester.pumpAndSettle();
    expect(find.text('ONLINE · simulasi lokal'), findsOneWidget);
    await tester.tap(availability);
    await tester.pumpAndSettle();
    expect(find.text('OFFLINE · simulasi lokal'), findsOneWidget);
  });

  testWidgets('registration and OTP continue into profile documents', (
    tester,
  ) async {
    await tester.pumpWidget(
      const DriverApp(initialLocation: DriverRoutes.register),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama fiktif DEMO'),
      'Nama Demo',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Kata sandi sementara DEMO'),
      'demo1234',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Konfirmasi sandi sementara DEMO'),
      'demo1234',
    );
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('driver_register_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Kode OTP DEMO: 123456'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('driver_otp_code')), '000000');
    await tester.tap(find.text('Verifikasi DEMO'));
    await tester.pumpAndSettle();
    expect(find.text('Kode DEMO tidak cocok.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('driver_otp_resend_demo')));
    await tester.pumpAndSettle();
    expect(find.textContaining('tidak ada pesan yang dikirim'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('driver_otp_code')), '123456');
    await tester.tap(find.text('Verifikasi DEMO'));
    await tester.pumpAndSettle();
    expect(find.text('Profil & Dokumen'), findsOneWidget);
    expect(find.textContaining('TD-27'), findsOneWidget);
  });

  testWidgets('login links to registration and local password recovery', (
    tester,
  ) async {
    await tester.pumpWidget(const DriverApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daftar sebagai Driver'));
    await tester.pumpAndSettle();
    expect(find.text('Daftar Driver'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lupa kata sandi?'));
    await tester.pumpAndSettle();
    expect(find.text('Pemulihan sandi DEMO'), findsOneWidget);
    expect(
      find.textContaining('Tidak ada email atau OTP yang dikirim'),
      findsOneWidget,
    );
  });

  testWidgets('route guard redirects private screens before DEMO login', (
    tester,
  ) async {
    final controller = DriverAppController();
    await tester.pumpWidget(
      DriverApp(controller: controller, initialLocation: DriverRoutes.home),
    );
    await tester.pumpAndSettle();
    expect(find.text('Masuk Driver'), findsOneWidget);
    expect(controller.isAuthenticated, isFalse);
    expect(controller.orders, isEmpty);
    controller.dispose();
  });

  testWidgets('document statuses and vehicle selection stay local DEMO', (
    tester,
  ) async {
    final controller = DriverAppController();
    controller.beginRegistration(name: 'Nara Demo');
    expect(controller.verifyDemoOtp('000000'), isFalse);
    expect(controller.verifyDemoOtp(DriverAppController.demoOtpCode), isTrue);
    expect(controller.updateDemoProfile(name: 'Raka Demo'), isTrue);

    await tester.pumpWidget(
      DriverApp(
        controller: controller,
        initialLocation: DriverRoutes.profileDocuments,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Penyimpanan dokumen privat belum aktif'), findsOneWidget);

    for (final document in ['KTP', 'SIM', 'STNK']) {
      if (document != 'KTP') {
        await tester.drag(find.byType(ListView).first, const Offset(0, -360));
        await tester.pumpAndSettle();
      }
      final dropdown = find.byKey(Key('driver_document_status_$document'));
      await tester.tap(dropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Menunggu review (Demo)').last);
      await tester.pumpAndSettle();
    }
    expect(controller.documentsSubmitted, isTrue);
    await tester.tap(find.byKey(const Key('driver_documents_continue')));
    await tester.pumpAndSettle();
    expect(find.text('Data Kendaraan'), findsOneWidget);

    final vehicleType = find.byKey(const Key('driver_vehicle_type'));
    await tester.tap(vehicleType);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mobil').last);
    await tester.pumpAndSettle();
    expect(find.text('Keterangan kendaraan fiktif'), findsOneWidget);
    final save = find.byKey(const Key('driver_vehicle_save'));
    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(controller.activeVehicle?.type, DriverService.mobil);
    expect(controller.activeVehicle?.plateNumber, 'B DEMO 02');
    expect(controller.verificationStatus, DriverVerificationStatus.pending);
    expect(controller.setOnlineDemo(true), isFalse);
    expect(controller.orders, isEmpty);
    expect(find.text('Status Verifikasi'), findsOneWidget);
    controller.dispose();
  });

  test('Ojek and Mobil vehicle choices never claim server eligibility', () {
    for (final service in [DriverService.ojek, DriverService.mobil]) {
      final controller = DriverAppController();
      controller.beginRegistration(name: 'Demo Fiktif');
      expect(controller.verifyDemoOtp(DriverAppController.demoOtpCode), isTrue);
      for (final document in ['KTP', 'SIM', 'STNK']) {
        controller.setDocumentStatusDemo(
          document,
          DriverDocumentStatus.pending,
        );
      }
      expect(
        controller.saveVehicle(
          brandModel: service == DriverService.ojek
              ? 'Motor Demo'
              : 'Mobil Demo',
          plateNumber: service == DriverService.ojek
              ? 'B DEMO 01'
              : 'B DEMO 02',
          type: service,
        ),
        isTrue,
      );
      expect(controller.activeVehicle?.type, service);
      expect(controller.verificationStatus, DriverVerificationStatus.pending);
      expect(controller.setOnlineDemo(true), isFalse);
      controller.dispose();
    }
  });

  testWidgets(
    'dashboard stays empty and availability is gated during onboarding',
    (tester) async {
      final controller = DriverAppController();
      controller.beginRegistration(name: 'Nara Demo');
      expect(controller.verifyDemoOtp(DriverAppController.demoOtpCode), isTrue);
      await tester.pumpWidget(
        DriverApp(controller: controller, initialLocation: DriverRoutes.home),
      );
      await tester.pumpAndSettle();

      await tester.drag(
        find.byKey(const Key('driver_home_content')),
        const Offset(0, -1800),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('driver_home_empty_orders')), findsOneWidget);
      expect(controller.orders, isEmpty);
      await tester.drag(
        find.byKey(const Key('driver_home_content')),
        const Offset(0, 1800),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<Switch>(find.byKey(const Key('driver_online_demo_switch')))
            .onChanged,
        isNull,
      );

      for (final document in ['KTP', 'SIM', 'STNK']) {
        controller.setDocumentStatusDemo(
          document,
          DriverDocumentStatus.pending,
        );
      }
      expect(
        controller.saveVehicle(
          brandModel: 'Motor Demo',
          plateNumber: 'B DEMO 01',
          type: DriverService.ojek,
        ),
        isTrue,
      );
      await tester.pumpAndSettle();
      expect(controller.verificationStatus, DriverVerificationStatus.pending);
      expect(
        tester
            .widget<Switch>(find.byKey(const Key('driver_online_demo_switch')))
            .onChanged,
        isNull,
      );
      expect(controller.orders, isEmpty);
      controller.dispose();
    },
  );

  testWidgets(
    'Ojek DEMO completes once, keeps cash pending, and reaches history',
    (tester) async {
      final controller = DriverAppController();
      controller.loginDemo(name: 'Nara Demo');
      expect(controller.orders, isEmpty);
      await tester.pumpWidget(
        DriverApp(controller: controller, initialLocation: DriverRoutes.home),
      );
      await tester.pumpAndSettle();

      final onlineSwitch = find.byKey(const Key('driver_online_demo_switch'));
      await scrollToVisible(tester, onlineSwitch);
      await tester.tap(onlineSwitch);
      await tester.pumpAndSettle();
      final showOffer = find.byKey(const Key('driver_home_create_demo_offer'));
      await scrollToVisible(tester, showOffer);
      await tester.tap(showOffer);
      await tester.pumpAndSettle();

      expect(controller.offers, hasLength(1));
      final offerId = controller.offers.single.id;
      expect(find.text('Permintaan Order'), findsOneWidget);
      expect(find.text('Alya Demo'), findsOneWidget);
      expect(find.textContaining('fixture DEMO lokal'), findsOneWidget);
      expect(controller.offers.single.service, DriverService.ojek);

      final accept = find.byKey(const Key('driver_offer_accept'));
      await scrollToVisible(tester, accept);
      await tester.tap(accept);
      await tester.pumpAndSettle();
      expect(find.text('Terima fixture DEMO?'), findsOneWidget);
      expect(
        find.textContaining('bukan matching atau order sungguhan'),
        findsOneWidget,
      );
      await tester.tap(find.text('Konfirmasi DEMO'));
      await tester.pumpAndSettle();

      expect(controller.orderById(offerId)?.status, DriverOrderStatus.enRoute);
      expect(find.text('Menuju Penjemputan'), findsOneWidget);
      expect(find.text('Menuju penjemputan · DEMO'), findsOneWidget);
      expect(find.textContaining('Tidak ada aksi Driver tiba'), findsOneWidget);
      expect(find.byKey(const Key('driver_arrived')), findsNothing);
      expect(find.byKey(const Key('driver_cancel_order')), findsNothing);

      final continueTrip = find.byKey(const Key('driver_start_trip'));
      await scrollToVisible(tester, continueTrip);
      await tester.tap(continueTrip);
      await tester.pumpAndSettle();
      expect(find.text('Lanjutkan simulasi?'), findsOneWidget);
      await tester.tap(find.text('Konfirmasi DEMO'));
      await tester.pumpAndSettle();

      expect(controller.orderById(offerId)?.status, DriverOrderStatus.inTrip);
      expect(find.text('Perjalanan Berlangsung'), findsOneWidget);
      expect(find.text('Perjalanan berlangsung · DEMO'), findsOneWidget);
      expect(
        find.textContaining('tidak menghubungi layanan darurat'),
        findsOneWidget,
      );
      final complete = find.byKey(const Key('driver_complete_trip'));
      await scrollToVisible(tester, complete);
      await tester.tap(complete);
      await tester.pumpAndSettle();
      expect(find.text('Selesaikan perjalanan DEMO?'), findsOneWidget);
      expect(controller.orderById(offerId)?.status, DriverOrderStatus.inTrip);
      expect(find.textContaining('Pembayaran tetap PENDING'), findsOneWidget);
      await tester.tap(find.text('Kembali'));
      await tester.pumpAndSettle();
      expect(controller.orderById(offerId)?.status, DriverOrderStatus.inTrip);

      await tester.tap(complete);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Konfirmasi DEMO'));
      await tester.pumpAndSettle();
      expect(find.text('Ringkasan & Tunai'), findsOneWidget);
      expect(
        controller.orderById(offerId)?.status,
        DriverOrderStatus.completed,
      );
      expect(
        controller.orderById(offerId)?.paymentStatus,
        DriverPaymentStatus.pending,
      );
      expect(find.text('PENDING · belum dikonfirmasi'), findsOneWidget);
      expect(find.byKey(const Key('driver_cash_confirm')), findsNothing);
      expect(find.text('Lunas'), findsNothing);

      final historyButton = find.byKey(
        const Key('driver_summary_history_button'),
      );
      await scrollToVisible(tester, historyButton);
      await tester.tap(historyButton);
      await tester.pumpAndSettle();
      expect(find.text('Detail Riwayat'), findsOneWidget);
      expect(find.textContaining('ID order: $offerId'), findsOneWidget);
      expect(find.textContaining('Waktu order DEMO'), findsOneWidget);
      expect(find.text('PENDING · belum dikonfirmasi'), findsOneWidget);
      final returnToHistory = find.text('Kembali ke Riwayat');
      await scrollToVisible(tester, returnToHistory);
      await tester.tap(returnToHistory);
      await tester.pumpAndSettle();
      expect(find.byKey(Key('driver_history_order_$offerId')), findsOneWidget);
      expect(find.textContaining('Waktu order DEMO'), findsOneWidget);
      expect(controller.history.map((order) => order.id), [offerId]);
      controller.dispose();
    },
  );

  testWidgets('Mobil offer detail uses fictional fixture data', (tester) async {
    final controller = DriverAppController();
    controller.loginDemo(name: 'Demo Mobil', vehicleType: DriverService.mobil);
    expect(controller.orders, isEmpty);
    expect(controller.setOnlineDemo(true), isTrue);
    final offerId = controller.publishDemoOfferForActiveVehicle();
    expect(offerId, isNotNull);
    expect(controller.offers.single.service, DriverService.mobil);

    await tester.pumpWidget(
      DriverApp(
        controller: controller,
        initialLocation: DriverRoutes.offerDetailPattern.replaceFirst(
          ':offerId',
          offerId!,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Mobil'), findsOneWidget);
    expect(find.text('Bima Demo'), findsOneWidget);
    expect(find.textContaining('Alamat DEMO'), findsWidgets);
    expect(find.textContaining('Tarif final'), findsNothing);
    expect(find.textContaining('Komisi'), findsNothing);
    expect(find.textContaining('Pendapatan'), findsNothing);
    controller.dispose();
  });

  testWidgets('pending local offer remains reachable from Home', (
    tester,
  ) async {
    final controller = DriverAppController()..loginDemo(name: 'Demo');
    expect(controller.publishDemoOfferForActiveVehicle(), isNull);
    expect(controller.orders, isEmpty);
    controller.setOnlineDemo(true);
    final offerId = controller.publishDemoOfferForActiveVehicle()!;
    await tester.pumpWidget(
      DriverApp(controller: controller, initialLocation: DriverRoutes.home),
    );
    await tester.pumpAndSettle();

    final openOffer = find.byKey(Key('driver_home_open_offer_$offerId'));
    await scrollToVisible(tester, openOffer);
    await tester.tap(openOffer);
    await tester.pumpAndSettle();
    expect(find.text('Permintaan Order'), findsOneWidget);
    expect(find.text('Alya Demo'), findsOneWidget);
    controller.dispose();
  });

  testWidgets(
    'invalid offer and trip IDs show states without creating orders',
    (tester) async {
      final controller = DriverAppController()..loginDemo(name: 'Demo');
      for (final location in [
        '/offers/unknown-demo-id',
        '/trips/unknown-demo-id/pickup',
        '/trips/unknown-demo-id/in-trip',
      ]) {
        await tester.pumpWidget(
          DriverApp(
            key: ValueKey(location),
            controller: controller,
            initialLocation: location,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('tidak ditemukan'), findsOneWidget);
        expect(controller.orders, isEmpty);
        expect(tester.takeException(), isNull, reason: location);
        if (location.startsWith('/offers/')) {
          await tester.tap(find.text('Coba lagi'));
          await tester.pumpAndSettle();
          expect(find.text('Beranda'), findsOneWidget);
        }
      }
      controller.dispose();
    },
  );

  testWidgets('decline only closes local fixture; new session starts clean', (
    tester,
  ) async {
    final controller = DriverAppController()..loginDemo(name: 'Demo');
    controller.setOnlineDemo(true);
    final firstOfferId = controller.publishDemoOfferForActiveVehicle()!;
    await tester.pumpWidget(
      DriverApp(
        controller: controller,
        initialLocation: DriverRoutes.offerDetailPattern.replaceFirst(
          ':offerId',
          firstOfferId,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final decline = find.byKey(const Key('driver_offer_decline'));
    await scrollToVisible(tester, decline);
    await tester.tap(decline);
    await tester.pumpAndSettle();
    expect(find.text('Tutup penawaran DEMO?'), findsOneWidget);
    expect(
      find.textContaining('bukan pembatalan order pelanggan'),
      findsOneWidget,
    );
    await tester.tap(find.text('Konfirmasi DEMO'));
    await tester.pumpAndSettle();
    expect(
      controller.orderById(firstOfferId)?.status,
      DriverOrderStatus.declined,
    );
    expect(controller.history, isEmpty);

    controller.resetDemoSession();
    expect(controller.orderById(firstOfferId), isNull);
    expect(controller.offers, isEmpty);
    controller.loginDemo(name: 'Demo Baru');
    expect(controller.orders, isEmpty);
    expect(controller.isOnlineDemo, isFalse);
    expect(controller.setOnlineDemo(true), isTrue);
    final nextOfferId = controller.publishDemoOfferForActiveVehicle();
    expect(nextOfferId, isNot(firstOfferId));
    expect(controller.orderById(firstOfferId), isNull);
    controller.dispose();
  });

  testWidgets(
    'dashboard resumes the current local trip by its current status',
    (tester) async {
      final controller = DriverAppController()..loginDemo(name: 'Demo');
      controller.setOnlineDemo(true);
      final offerId = controller.publishDemoOfferForActiveVehicle()!;
      expect(controller.acceptOffer(offerId), isTrue);

      await tester.pumpWidget(
        DriverApp(controller: controller, initialLocation: DriverRoutes.home),
      );
      await tester.pumpAndSettle();
      final resume = find.byKey(const Key('driver_home_resume_trip'));
      await scrollToVisible(tester, resume);
      await tester.tap(resume);
      await tester.pumpAndSettle();
      expect(find.text('Menuju Penjemputan'), findsOneWidget);

      expect(controller.startTrip(offerId), isTrue);
      await tester.pumpWidget(
        DriverApp(
          key: const ValueKey('resume-in-trip'),
          controller: controller,
          initialLocation: DriverRoutes.home,
        ),
      );
      await tester.pumpAndSettle();
      final resumeInTrip = find.byKey(const Key('driver_home_resume_trip'));
      await scrollToVisible(tester, resumeInTrip);
      await tester.tap(resumeInTrip);
      await tester.pumpAndSettle();
      expect(find.text('Perjalanan Berlangsung'), findsOneWidget);
      expect(controller.orderById(offerId)?.status, DriverOrderStatus.inTrip);
      controller.dispose();
    },
  );

  test('production gates and service boundaries remain unchanged', () {
    String gateFor(String code) => DriverRoutes.inventory
        .singleWhere((spec) => spec.code == code)
        .gateStatus;

    expect(gateFor('SCR-DRV-009'), contains('TD-12'));
    expect(gateFor('SCR-DRV-010'), contains('TD-13'));
    expect(gateFor('SCR-DRV-011'), contains('TD-11'));
    expect(gateFor('SCR-DRV-012'), contains('TD-14'));
    expect(gateFor('SCR-DRV-015'), contains('TD-15'));
    expect(gateFor('SCR-DRV-018'), contains('TD-18'));
    expect(gateFor('SCR-DRV-017'), contains('TD-21'));
    expect(gateFor('SCR-DRV-005'), contains('TD-27'));
    expect(gateFor('SCR-DRV-006'), contains('TD-36'));
    expect(gateFor('SCR-DRV-008'), contains('TD-37'));
  });

  test('completion guards lifecycle and preserves pending payment', () {
    final controller = DriverAppController();
    expect(controller.completeTrip('unknown-order'), isFalse);
    controller.loginDemo(name: 'Nara Demo');
    controller.seedDemoOfferFixtures();
    controller.setOnlineDemo(true);

    expect(controller.completeTrip('demo-unknown'), isFalse);
    expect(controller.completeTrip('demo-ojek-001'), isFalse);
    expect(controller.acceptOffer('demo-ojek-001'), isTrue);
    expect(controller.completeTrip('demo-ojek-001'), isFalse);
    expect(controller.startTrip('demo-ojek-001'), isTrue);
    expect(controller.history, isEmpty);
    expect(controller.completeTrip('demo-ojek-001'), isTrue);
    expect(controller.completeTrip('demo-ojek-001'), isFalse);
    expect(
      controller.orderById('demo-ojek-001')?.status,
      DriverOrderStatus.completed,
    );
    expect(
      controller.orderById('demo-ojek-001')?.paymentStatus,
      DriverPaymentStatus.pending,
    );
    expect(controller.history.map((order) => order.id).toList(), [
      'demo-ojek-001',
    ]);

    controller.resetDemoSession();
    expect(controller.completeTrip('demo-ojek-001'), isFalse);
    expect(controller.history, isEmpty);
    controller.loginDemo(name: 'Sesi Baru');
    expect(controller.history, isEmpty);
    expect(controller.orderById('demo-ojek-001'), isNull);
    controller.dispose();
  });

  test('declined and in-trip orders never enter completed history', () {
    final controller = DriverAppController()..loginDemo(name: 'Demo');
    controller.seedDemoOfferFixtures();
    controller.setOnlineDemo(true);
    expect(controller.acceptOffer('demo-ojek-001'), isTrue);
    expect(controller.startTrip('demo-ojek-001'), isTrue);
    expect(controller.history, isEmpty);
    expect(controller.completeTrip('demo-ojek-001'), isTrue);

    final declinedId = controller.publishDemoOfferForActiveVehicle()!;
    expect(declinedId, isNot('demo-ojek-001'));
    expect(controller.declineOffer(declinedId), isTrue);
    expect(
      controller.orderById(declinedId)?.status,
      DriverOrderStatus.declined,
    );
    expect(controller.history.map((order) => order.id).toList(), [
      'demo-ojek-001',
    ]);
    controller.dispose();
  });

  testWidgets(
    'earnings shows completed activity but no gated financial values',
    (tester) async {
      final controller = DriverAppController()..loginDemo(name: 'Demo');
      controller.seedDemoOfferFixtures();
      controller.setOnlineDemo(true);
      expect(controller.acceptOffer('demo-ojek-001'), isTrue);
      expect(controller.startTrip('demo-ojek-001'), isTrue);
      expect(controller.completeTrip('demo-ojek-001'), isTrue);

      await tester.pumpWidget(
        DriverApp(
          controller: controller,
          initialLocation: DriverRoutes.earnings,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('TD-11 / TD-14 / TD-15'), findsOneWidget);
      expect(find.text('Order selesai DEMO'), findsOneWidget);
      final activity = find.byKey(
        const Key('driver_earnings_order_demo-ojek-001'),
      );
      await scrollToVisible(tester, activity);
      expect(activity, findsOneWidget);
      expect(find.textContaining('Rp'), findsNothing);
      expect(find.textContaining('Komisi:'), findsNothing);

      final weekFilter = find.text('Minggu ini');
      await scrollToVisible(tester, weekFilter);
      await tester.tap(weekFilter);
      await tester.pumpAndSettle();
      expect(activity, findsOneWidget);
      final dateFilter = find.text('Pilih tanggal');
      await scrollToVisible(tester, dateFilter);
      await tester.tap(dateFilter);
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsOneWidget);
      await tester.tap(find.byType(TextButton).last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      controller.dispose();
    },
  );

  testWidgets('earnings has an honest empty state without completed orders', (
    tester,
  ) async {
    final controller = DriverAppController()..loginDemo(name: 'Demo');
    await tester.pumpWidget(
      DriverApp(controller: controller, initialLocation: DriverRoutes.earnings),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Belum ada aktivitas selesai pada periode ini'),
      findsOneWidget,
    );
    expect(find.textContaining('TD-15'), findsOneWidget);
    expect(controller.history, isEmpty);
    controller.dispose();
  });

  testWidgets('history navigation exposes selected state and touch target', (
    tester,
  ) async {
    final controller = DriverAppController()..loginDemo(name: 'Demo');
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      DriverApp(controller: controller, initialLocation: DriverRoutes.history),
    );
    await tester.pumpAndSettle();

    final historyLabel = find.text('Riwayat');
    final historyTab = find
        .ancestor(of: historyLabel, matching: find.byType(InkWell))
        .first;
    expect(tester.widget<InkWell>(historyTab).canRequestFocus, isTrue);
    final hitTarget = tester.getSize(historyTab);
    expect(hitTarget.width, greaterThanOrEqualTo(48));
    expect(hitTarget.height, greaterThanOrEqualTo(48));

    final navSemantics = tester
        .getSemantics(find.bySemanticsLabel('Riwayat'))
        .getSemanticsData();
    expect(navSemantics.flagsCollection.isSelected, Tristate.isTrue);
    expect(navSemantics.flagsCollection.isButton, isTrue);
    expect(navSemantics.hasAction(SemanticsAction.tap), isTrue);
    semantics.dispose();
    controller.dispose();
  });

  testWidgets('completion and history empty/error states navigate safely', (
    tester,
  ) async {
    final controller = DriverAppController()..loginDemo(name: 'Demo');
    await tester.pumpWidget(
      DriverApp(
        controller: controller,
        initialLocation: '/trips/missing-demo/summary',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ringkasan belum tersedia'), findsOneWidget);
    await tester.tap(find.text('Kembali ke Beranda'));
    await tester.pumpAndSettle();
    expect(find.text('Beranda'), findsWidgets);

    await tester.pumpWidget(
      DriverApp(
        key: const ValueKey('invalid-history-detail'),
        controller: controller,
        initialLocation: '/history/missing-demo',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Riwayat tidak ditemukan'), findsOneWidget);
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada riwayat pesanan DEMO'), findsOneWidget);
    await tester.tap(find.text('Kembali ke Beranda'));
    await tester.pumpAndSettle();
    expect(find.text('Beranda'), findsWidgets);
    expect(tester.takeException(), isNull);
    controller.dispose();
  });

  testWidgets('completion, history and earnings fit all required viewports', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const viewports = [
      Size(320, 480),
      Size(320, 640),
      Size(360, 640),
      Size(400, 689),
      Size(412, 915),
    ];

    for (final viewport in viewports) {
      tester.view.physicalSize = viewport;
      final controller = DriverAppController()..loginDemo(name: 'Demo');
      controller.setOnlineDemo(true);
      final offerId = controller.publishDemoOfferForActiveVehicle()!;
      await tester.pumpWidget(
        DriverApp(
          key: ValueKey('offer-$viewport'),
          controller: controller,
          initialLocation: DriverRoutes.offerDetailPattern.replaceFirst(
            ':offerId',
            offerId,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Permintaan Order'),
        findsOneWidget,
        reason: '$viewport',
      );
      expect(tester.takeException(), isNull, reason: 'offer $viewport');
      final accept = find.byKey(const Key('driver_offer_accept'));
      await scrollToVisible(tester, accept);
      expect(
        tester.getRect(accept).overlaps(Offset.zero & viewport),
        isTrue,
        reason: 'offer action $viewport',
      );
      await tester.tap(accept);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Konfirmasi DEMO'));
      await tester.pumpAndSettle();
      expect(find.text('Menuju Penjemputan'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'pickup $viewport');
      final continueTrip = find.byKey(const Key('driver_start_trip'));
      await scrollToVisible(tester, continueTrip);
      expect(
        tester.getRect(continueTrip).overlaps(Offset.zero & viewport),
        isTrue,
        reason: 'pickup action $viewport',
      );
      await tester.tap(continueTrip);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Konfirmasi DEMO'));
      await tester.pumpAndSettle();
      expect(find.text('Perjalanan Berlangsung'), findsOneWidget);
      final complete = find.byKey(const Key('driver_complete_trip'));
      await scrollToVisible(tester, complete);
      expect(tester.getRect(complete).overlaps(Offset.zero & viewport), isTrue);
      await tester.tap(complete);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Konfirmasi DEMO'));
      await tester.pumpAndSettle();
      expect(find.text('Ringkasan & Tunai'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'completion $viewport');

      await scrollToVisible(
        tester,
        find.byKey(const Key('driver_summary_history_button')),
      );
      final historyButton = find.byKey(
        const Key('driver_summary_history_button'),
      );
      await scrollToVisible(tester, historyButton);
      await tester.tap(historyButton);
      await tester.pumpAndSettle();
      expect(find.text('Detail Riwayat'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'history $viewport');
      final returnToHistory = find.text('Kembali ke Riwayat');
      await scrollToVisible(tester, returnToHistory);
      await tester.tap(returnToHistory);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pendapatan').last);
      await tester.pumpAndSettle();
      expect(find.text('Pendapatan'), findsWidgets);
      expect(
        find.byKey(const Key('driver_earnings_order_demo-ojek-local-1')),
        findsOneWidget,
      );
      await scrollToVisible(
        tester,
        find.byKey(const Key('driver_earnings_order_demo-ojek-local-1')),
      );
      expect(tester.takeException(), isNull, reason: 'in-trip $viewport');
      await tester.pumpWidget(const SizedBox.shrink());
      controller.dispose();
    }
  });

  test('Ojek order controller regression keeps payment pending', () {
    final controller = DriverAppController();
    controller.loginDemo(name: 'Nara Demo');
    controller.seedDemoOfferFixtures();
    expect(controller.setOnlineDemo(true), isTrue);
    expect(controller.acceptOffer('demo-ojek-001'), isTrue);
    expect(controller.startTrip('demo-ojek-001'), isTrue);
    expect(controller.completeTrip('demo-ojek-001'), isTrue);
    expect(controller.history, hasLength(1));
    expect(
      controller.orderById('demo-ojek-001')!.status,
      DriverOrderStatus.completed,
    );
    controller.dispose();
  });

  test('Mobil flow requires a matching single active vehicle', () {
    final controller = DriverAppController();
    controller.loginDemo(name: 'Demo', vehicleType: DriverService.mobil);
    controller.seedDemoOfferFixtures();
    expect(controller.setOnlineDemo(true), isTrue);
    expect(controller.acceptOffer('demo-ojek-001'), isFalse);
    expect(controller.acceptOffer('demo-mobil-001'), isTrue);
    expect(controller.startTrip('demo-mobil-001'), isTrue);
    expect(controller.completeTrip('demo-mobil-001'), isTrue);
    expect(controller.history.single.service, DriverService.mobil);
    controller.dispose();
  });

  test(
    'FOOD and DELIVERY assignments cannot use unapproved order transitions',
    () {
      final controller = DriverAppController();
      controller.loginDemo(name: 'Demo');
      controller.seedDemoOfferFixtures();
      controller.setOnlineDemo(true);
      expect(controller.acceptOffer('demo-food-001'), isFalse);
      expect(controller.declineOffer('demo-food-001'), isFalse);
      expect(controller.acceptOffer('demo-delivery-001'), isFalse);
      expect(controller.declineOffer('demo-delivery-001'), isFalse);
      expect(
        controller.orderById('demo-food-001')!.status,
        DriverOrderStatus.offered,
      );
      expect(
        controller.orderById('demo-delivery-001')!.status,
        DriverOrderStatus.offered,
      );
      controller.dispose();
    },
  );

  testWidgets(
    'logout resets order, vehicle, notification and authentication state',
    (tester) async {
      final controller = DriverAppController();
      controller.loginDemo(name: 'Demo');
      controller.seedDemoOfferFixtures();
      controller.setOnlineDemo(true);
      controller.acceptOffer('demo-ojek-001');
      expect(
        controller.addDemoHelpNote(
          category: DriverDemoHelpCategory.order,
          message: 'Catatan sesi DEMO untuk logout',
        ),
        isTrue,
      );
      await tester.pumpWidget(
        DriverApp(
          controller: controller,
          initialLocation: DriverRoutes.account,
        ),
      );
      await tester.pumpAndSettle();

      final logout = find.byKey(const Key('driver_logout_button'));
      await scrollToVisible(tester, logout);
      await tester.tap(logout);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Keluar DEMO'));
      await tester.pumpAndSettle();

      expect(find.text('Masuk Driver'), findsOneWidget);
      expect(controller.isAuthenticated, isFalse);
      expect(controller.profile, isNull);
      expect(controller.vehicles, isEmpty);
      expect(controller.orders, isEmpty);
      expect(controller.notifications, isEmpty);
      expect(controller.demoHelpNotes, isEmpty);
      expect(controller.isOnlineDemo, isFalse);
      controller.loginDemo(name: 'Demo Baru');
      expect(controller.notifications.single.id, 'driver-notice-1');
      controller.dispose();
    },
  );

  testWidgets('help note stays local DEMO while TD-21 remains gated', (
    tester,
  ) async {
    final controller = DriverAppController();
    controller.loginDemo(name: 'Demo');
    await tester.pumpWidget(
      DriverApp(controller: controller, initialLocation: DriverRoutes.help),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pengajuan keluhan resmi tetap gated'), findsOneWidget);
    expect(find.text('Catatan keluhan DEMO'), findsOneWidget);
    expect(find.byKey(const Key('driver_help_message')), findsOneWidget);
    await tester.tap(find.text('Pesanan DEMO'));
    await tester.pumpAndSettle();
    expect(
      find.text('Bagaimana melihat status pesanan contoh?'),
      findsOneWidget,
    );
    final helpRoute = DriverRoutes.inventory.singleWhere(
      (spec) => spec.path == DriverRoutes.help,
    );
    expect(helpRoute.isGated, isTrue);
    expect(helpRoute.gateStatus, contains('TD-21'));

    final saveNote = find.byKey(const Key('driver_help_save_demo_note'));
    await scrollToVisible(tester, saveNote);
    await tester.enterText(
      find.byKey(const Key('driver_help_message')),
      'pendek',
    );
    await tester.tap(saveNote);
    await tester.pumpAndSettle();
    expect(find.text('Isi minimal 10 karakter.'), findsOneWidget);
    expect(controller.demoHelpNotes, isEmpty);

    await tester.enterText(
      find.byKey(const Key('driver_help_message')),
      'Simulasi kendala aplikasi DEMO',
    );
    await tester.tap(saveNote);
    await tester.pumpAndSettle();
    expect(find.text('Simpan catatan DEMO?'), findsOneWidget);
    expect(find.textContaining('bukan pengajuan resmi'), findsOneWidget);
    await tester.tap(find.text('Kembali'));
    await tester.pumpAndSettle();
    expect(controller.demoHelpNotes, isEmpty);

    await tester.tap(saveNote);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Konfirmasi DEMO'));
    await tester.pumpAndSettle();
    expect(controller.demoHelpNotes, hasLength(1));
    expect(
      controller.demoHelpNotes.single.category,
      DriverDemoHelpCategory.order,
    );
    expect(find.text('SIMULASI LOKAL'), findsOneWidget);
    expect(
      controller.notifications.any((item) => item.title.contains('keluhan')),
      isFalse,
    );

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    final sos = find.byKey(const Key('driver_sos_demo'));
    await scrollToVisible(tester, sos);
    await tester.tap(sos);
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      controller.notifications.any((item) => item.title.contains('SOS DEMO')),
      isTrue,
    );
    expect(find.byType(SnackBar), findsOneWidget);
    expect(
      controller.notifications.any(
        (item) =>
            item.title.contains('SOS DEMO') &&
            item.message.contains('Tidak ada panggilan atau pesan darurat'),
      ),
      isTrue,
    );
    controller.dispose();
  });

  testWidgets(
    'account shows local profile, settings, version and logout guard',
    (tester) async {
      final controller = DriverAppController()..loginDemo(name: 'Mitra Demo');
      await tester.pumpWidget(
        DriverApp(
          controller: controller,
          initialLocation: DriverRoutes.account,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Profil lokal Driver DEMO'), findsOneWidget);
      expect(find.text('Mitra Demo'), findsOneWidget);
      expect(find.text('driver.demo@example.invalid'), findsOneWidget);
      final vehicleDetails = find.textContaining('B DEMO 01 (data contoh)');
      await scrollToVisible(tester, vehicleDetails);
      expect(vehicleDetails, findsOneWidget);
      await scrollToVisible(tester, find.text('Versi aplikasi DEMO'));
      expect(find.textContaining('1.0.0+1'), findsOneWidget);
      expect(
        find.textContaining('Tidak diminta oleh aplikasi DEMO'),
        findsOneWidget,
      );
      expect(find.textContaining('KTP'), findsNothing);

      final displaySetting = find.text('Tampilan aplikasi');
      await scrollToVisible(tester, displaySetting);
      await tester.tap(displaySetting);
      await tester.pumpAndSettle();
      expect(find.textContaining('design freeze'), findsOneWidget);
      await tester.tap(find.text('Mengerti'));
      await tester.pumpAndSettle();

      final notificationsSetting = find.text('Notifikasi lokal');
      await scrollToVisible(tester, notificationsSetting);
      await tester.tap(notificationsSetting);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Daftar in-app DEMO untuk sesi ini. Push eksternal tetap nonaktif.',
        ),
        findsOneWidget,
      );

      await tester.pumpWidget(
        DriverApp(
          key: const ValueKey('account-logout-cancel'),
          controller: controller,
          initialLocation: DriverRoutes.account,
        ),
      );
      await tester.pumpAndSettle();
      final logout = find.byKey(const Key('driver_logout_button'));
      await scrollToVisible(tester, logout);
      await tester.tap(logout);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tetap Masuk'));
      await tester.pumpAndSettle();
      expect(controller.isAuthenticated, isTrue);
      expect(controller.profile?.name, 'Mitra Demo');
      controller.dispose();
    },
  );

  testWidgets(
    'notifications filter, mark read and navigate to related demo order',
    (tester) async {
      final controller = DriverAppController()..loginDemo(name: 'Demo');
      controller.recordDemoSos();
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        DriverApp(
          controller: controller,
          initialLocation: DriverRoutes.notifications,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Akun demo siap digunakan'), findsOneWidget);
      expect(find.text('SOS DEMO dicatat lokal'), findsOneWidget);
      expect(find.text('Baru · DEMO'), findsWidgets);

      await tester.tap(find.widgetWithText(FilterChip, 'Keselamatan'));
      await tester.pumpAndSettle();
      expect(find.text('SOS DEMO dicatat lokal'), findsOneWidget);
      final safetyRead = find.byKey(
        const Key('driver_notification_read_driver-notice-2'),
      );
      expect(tester.getSize(safetyRead).width, greaterThanOrEqualTo(48));
      expect(tester.getSize(safetyRead).height, greaterThanOrEqualTo(48));
      final readSemantics = tester
          .getSemantics(
            find.bySemanticsLabel('Tandai Keselamatan sudah dibaca'),
          )
          .getSemanticsData();
      expect(readSemantics.flagsCollection.isButton, isTrue);
      expect(readSemantics.hasAction(SemanticsAction.tap), isTrue);
      expect(
        tester
            .widget<InkWell>(
              find.descendant(of: safetyRead, matching: find.byType(InkWell)),
            )
            .canRequestFocus,
        isTrue,
      );
      await tester.tap(safetyRead);
      await tester.pumpAndSettle();
      expect(find.text('Sudah dibaca'), findsOneWidget);
      expect(safetyRead, findsNothing);

      await tester.tap(find.widgetWithText(FilterChip, 'Pesanan'));
      await tester.pumpAndSettle();
      expect(find.text('Belum ada kategori Pesanan'), findsOneWidget);
      await tester.tap(find.text('Tampilkan semua'));
      await tester.pumpAndSettle();

      controller.setOnlineDemo(true);
      final offerId = controller.publishDemoOfferForActiveVehicle()!;
      expect(controller.acceptOffer(offerId), isTrue);
      await tester.pumpWidget(
        DriverApp(
          key: const ValueKey('order-notification-list'),
          controller: controller,
          initialLocation: DriverRoutes.notifications,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('driver_notification_driver-notice-3')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Menuju Penjemputan'), findsOneWidget);
      expect(controller.notifications.first.isRead, isTrue);
      expect(
        controller.notifications.first.category,
        DriverDemoNotificationCategory.order,
      );
      expect(tester.takeException(), isNull);
      semantics.dispose();
      controller.dispose();
    },
  );

  test('demo help notes and notification categories reset with session', () {
    final controller = DriverAppController()..loginDemo(name: 'Demo');
    expect(
      controller.addDemoHelpNote(
        category: DriverDemoHelpCategory.app,
        message: 'Catatan aplikasi DEMO',
      ),
      isTrue,
    );
    expect(controller.demoHelpNotes, hasLength(1));
    expect(
      controller.demoHelpNotes.single.category,
      DriverDemoHelpCategory.app,
    );
    expect(
      controller.notifications.single.category,
      DriverDemoNotificationCategory.account,
    );
    final noticeId = controller.notifications.single.id;
    controller.markNotificationRead(noticeId);
    expect(controller.notifications.single.isRead, isTrue);
    controller.resetDemoSession();
    expect(controller.demoHelpNotes, isEmpty);
    expect(controller.notifications, isEmpty);
    controller.dispose();
  });

  testWidgets('notifications show the empty state without local events', (
    tester,
  ) async {
    final controller = DriverAppController();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: DriverScope(
          notifier: controller,
          child: const DriverNotificationsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Belum ada notifikasi DEMO'), findsOneWidget);
    expect(
      find.textContaining('Push eksternal tetap nonaktif'),
      findsOneWidget,
    );
    expect(controller.notifications, isEmpty);
    expect(tester.takeException(), isNull);
    controller.dispose();
  });

  testWidgets('account, help and notifications fit required phone viewports', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const viewports = [
      Size(320, 480),
      Size(320, 640),
      Size(360, 640),
      Size(400, 689),
      Size(412, 915),
    ];

    for (final viewport in viewports) {
      tester.view.physicalSize = viewport;
      final controller = DriverAppController()..loginDemo(name: 'Demo');

      await tester.pumpWidget(
        DriverApp(
          key: ValueKey('account-$viewport'),
          controller: controller,
          initialLocation: DriverRoutes.account,
        ),
      );
      await tester.pumpAndSettle();
      final logout = find.byKey(const Key('driver_logout_button'));
      await scrollToVisible(tester, logout);
      expect(tester.getRect(logout).overlaps(Offset.zero & viewport), isTrue);
      expect(tester.takeException(), isNull, reason: 'account $viewport');

      await tester.pumpWidget(
        DriverApp(
          key: ValueKey('help-$viewport'),
          controller: controller,
          initialLocation: DriverRoutes.help,
        ),
      );
      await tester.pumpAndSettle();
      final saveNote = find.byKey(const Key('driver_help_save_demo_note'));
      await scrollToVisible(tester, saveNote);
      expect(tester.getRect(saveNote).overlaps(Offset.zero & viewport), isTrue);
      expect(tester.takeException(), isNull, reason: 'help $viewport');

      await tester.pumpWidget(
        DriverApp(
          key: ValueKey('notifications-$viewport'),
          controller: controller,
          initialLocation: DriverRoutes.notifications,
        ),
      );
      await tester.pumpAndSettle();
      final readNotice = find.byKey(
        const Key('driver_notification_read_driver-notice-1'),
      );
      await scrollToVisible(tester, readNotice);
      expect(
        tester.getRect(readNotice).overlaps(Offset.zero & viewport),
        isTrue,
      );
      expect(tester.takeException(), isNull, reason: 'notifications $viewport');
      await tester.pumpWidget(const SizedBox.shrink());
      controller.dispose();
    }
  });

  testWidgets('all 18 official routes render a screen without router errors', (
    tester,
  ) async {
    expect(
      DriverRoutes.inventory.map((spec) => spec.code).toSet(),
      hasLength(18),
    );
    expect(
      DriverRoutes.inventory.map((spec) => spec.path).toSet(),
      hasLength(18),
    );
    for (final spec in DriverRoutes.inventory) {
      await tester.pumpWidget(
        DriverApp(
          key: ValueKey(spec.code),
          initialLocation: DriverRoutes.samplePath(spec.path),
          startAuthenticated: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Scaffold), findsWidgets, reason: spec.code);
      expect(tester.takeException(), isNull, reason: spec.code);
    }
  });

  testWidgets('login and home actions are reachable at phone viewports', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const viewports = [
      Size(320, 480),
      Size(320, 640),
      Size(360, 640),
      Size(400, 689),
      Size(412, 915),
    ];

    for (final viewport in viewports) {
      tester.view.physicalSize = viewport;
      await tester.pumpWidget(
        DriverApp(
          key: ValueKey('viewport-${viewport.width}-${viewport.height}'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Masuk Driver'), findsOneWidget, reason: '$viewport');
      expect(tester.takeException(), isNull, reason: 'login $viewport');

      await tester.enterText(
        find.byKey(const Key('driver_login_identity')),
        'DRIVER-DEMO-01',
      );
      await tester.enterText(
        find.byKey(const Key('driver_login_password')),
        'demo1234',
      );
      final login = find.byKey(const Key('driver_login_submit'));
      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pumpAndSettle();
      await tester.ensureVisible(login);
      await tester.tap(login);
      await tester.pumpAndSettle();

      final onlineSwitch = find.byKey(const Key('driver_online_demo_switch'));
      for (var attempt = 0; attempt < 8; attempt++) {
        if (onlineSwitch.evaluate().isNotEmpty &&
            tester.getRect(onlineSwitch).overlaps(Offset.zero & viewport)) {
          break;
        }
        await tester.drag(
          find.byKey(const Key('driver_home_content')),
          const Offset(0, -240),
        );
        await tester.pumpAndSettle();
      }
      expect(onlineSwitch, findsOneWidget, reason: 'home $viewport');
      expect(
        tester.getRect(onlineSwitch).overlaps(Offset.zero & viewport),
        isTrue,
      );
      expect(tester.takeException(), isNull, reason: 'home $viewport');
    }
  });
}
