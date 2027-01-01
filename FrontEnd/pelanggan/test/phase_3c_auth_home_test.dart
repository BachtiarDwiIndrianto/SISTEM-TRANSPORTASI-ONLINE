import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pelanggan/app.dart';
import 'package:pelanggan/core/router/customer_routes.dart';
import 'package:pelanggan/core/state/customer_session_controller.dart';
import 'package:pelanggan/features/auth/data/demo_auth_repository.dart';
import 'package:pelanggan/features/auth/models/customer_profile.dart';
import 'package:pelanggan/features/auth/models/demo_auth_models.dart';
import 'package:pelanggan/features/home/data/demo_home_repository.dart';

CustomerSessionController _createFastController({
  CustomerProfile? initialProfile,
  DemoLocationStatus initialLocationStatus = DemoLocationStatus.unknown,
}) {
  return CustomerSessionController(
    authRepository: LocalDemoAuthRepository(
      simulatedDelay: Duration.zero,
      initialAuthenticated: initialProfile != null,
      initialProfile: initialProfile,
    ),
    homeRepository: const LocalDemoHomeRepository(
      simulatedDelay: Duration.zero,
    ),
    initialProfile: initialProfile,
    initialLocationStatus: initialLocationStatus,
    restoreBackendSession: () async => null,
  );
}

void main() {
  testWidgets(
    'Splash checks unauthenticated demo session and routes to Login',
    (WidgetTester tester) async {
      final controller = _createFastController();
      await tester.pumpWidget(
        PelangganApp(
          sessionController: controller,
          splashDelay: const Duration(milliseconds: 20),
        ),
      );

      expect(find.text('OJEK ONLINE'), findsOneWidget);
      expect(find.text('Menyiapkan aplikasi...'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      expect(find.text('Masuk ke OJEK ONLINE'), findsOneWidget);
    },
  );

  testWidgets('Splash checks authenticated demo session and routes to Home', (
    WidgetTester tester,
  ) async {
    final controller = _createFastController(
      initialProfile: const CustomerProfile(
        id: 'cust-demo-001',
        name: 'Rani Wijaya',
        phone: '081234567890',
      ),
      initialLocationStatus: DemoLocationStatus.allowedDemo,
    );

    await tester.pumpWidget(
      PelangganApp(
        sessionController: controller,
        splashDelay: const Duration(milliseconds: 20),
      ),
    );

    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();

    expect(find.text('Beranda Pelanggan'), findsOneWidget);
    expect(find.text('Halo, Rani Wijaya'), findsOneWidget);
  });

  testWidgets('Login validates empty and invalid phone numbers', (
    WidgetTester tester,
  ) async {
    final controller = _createFastController();
    await tester.pumpWidget(
      PelangganApp(
        initialLocation: CustomerRoutes.login,
        sessionController: controller,
      ),
    );
    await tester.pumpAndSettle();

    // Empty phone validation
    await tester.ensureVisible(find.byKey(const Key('login_submit_button')));
    await tester.tap(find.byKey(const Key('login_submit_button')));
    await tester.pumpAndSettle();
    expect(find.text('Nomor telepon wajib diisi.'), findsOneWidget);

    // Invalid format phone validation
    await tester.enterText(find.byKey(const Key('login_phone_input')), '12345');
    await tester.ensureVisible(find.byKey(const Key('login_submit_button')));
    await tester.tap(find.byKey(const Key('login_submit_button')));
    await tester.pumpAndSettle();
    expect(
      find.text('Gunakan nomor HP Indonesia yang diawali 08 atau +628.'),
      findsOneWidget,
    );

    // Valid phone transitions to OTP verification step
    await tester.enterText(
      find.byKey(const Key('login_phone_input')),
      '081234567890',
    );
    await tester.ensureVisible(find.byKey(const Key('login_submit_button')));
    await tester.tap(find.byKey(const Key('login_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Masukkan Kode Verifikasi'), findsOneWidget);
    expect(
      find.textContaining('Tidak ada SMS atau WhatsApp yang dikirim'),
      findsOneWidget,
    );
  });

  testWidgets(
    'OTP handles wrong code error and succeeds with demo code 123456',
    (WidgetTester tester) async {
      final controller = _createFastController();
      await tester.pumpWidget(
        PelangganApp(
          initialLocation: CustomerRoutes.login,
          sessionController: controller,
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('login_phone_input')),
        '081288402190',
      );
      await tester.ensureVisible(find.byKey(const Key('login_submit_button')));
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      // Wrong OTP
      await tester.enterText(find.byKey(const Key('otp_digit_0')), '000000');
      await tester.ensureVisible(find.byKey(const Key('otp_verify_button')));
      await tester.tap(find.byKey(const Key('otp_verify_button')));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Kode OTP salah. Gunakan kode demo 123456 untuk melanjutkan.',
        ),
        findsOneWidget,
      );

      // Correct OTP
      await tester.enterText(find.byKey(const Key('otp_digit_0')), '123456');
      await tester.ensureVisible(find.byKey(const Key('otp_verify_button')));
      await tester.tap(find.byKey(const Key('otp_verify_button')));
      await tester.pumpAndSettle();

      expect(find.text('Aktifkan Akses Lokasi'), findsOneWidget);
    },
  );

  testWidgets('Demo location permission supports allow and skip paths', (
    WidgetTester tester,
  ) async {
    // Allow path
    final allowController = _createFastController(
      initialProfile: const CustomerProfile(
        id: 'cust-demo-001',
        name: 'Nadia Pratama',
        phone: '081288402190',
      ),
    );
    await tester.pumpWidget(
      PelangganApp(
        initialLocation: CustomerRoutes.locationPermission,
        sessionController: allowController,
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('allow_location_button')));
    await tester.tap(find.byKey(const Key('allow_location_button')));
    await tester.pumpAndSettle();

    expect(find.text('Beranda Pelanggan'), findsOneWidget);
    expect(find.text('Lokasi Demo Aktif (Senayan)'), findsOneWidget);
    expect(
      find.text('Jl. Jend. Sudirman Kav. 52-53 (Simulasi)'),
      findsOneWidget,
    );

    // Skip path
    final skipController = _createFastController(
      initialProfile: const CustomerProfile(
        id: 'cust-demo-001',
        name: 'Nadia Pratama',
        phone: '081288402190',
      ),
    );
    await tester.pumpWidget(
      PelangganApp(
        key: const ValueKey('skip-flow'),
        initialLocation: CustomerRoutes.locationPermission,
        sessionController: skipController,
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('skip_location_button')));
    await tester.tap(find.byKey(const Key('skip_location_button')));
    await tester.pumpAndSettle();

    expect(find.text('Beranda Pelanggan'), findsOneWidget);
    expect(find.text('Lokasi Manual (Dilewati)'), findsOneWidget);
    expect(
      find.text('Titik jemput belum dipilih (isi manual)'),
      findsOneWidget,
    );
  });

  testWidgets(
    'End-to-end Login -> OTP -> Location -> Home -> Aktivitas -> Akun preserves Customer state',
    (WidgetTester tester) async {
      final controller = _createFastController();
      await tester.pumpWidget(
        PelangganApp(
          sessionController: controller,
          splashDelay: const Duration(milliseconds: 20),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      // Login with custom demo customer details
      await tester.enterText(
        find.byKey(const Key('login_phone_input')),
        '081299887766',
      );
      await tester.enterText(
        find.byKey(const Key('login_name_input')),
        'Bima Sakti',
      );
      await tester.ensureVisible(find.byKey(const Key('login_submit_button')));
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      // Verify OTP
      await tester.enterText(find.byKey(const Key('otp_digit_0')), '123456');
      await tester.ensureVisible(find.byKey(const Key('otp_verify_button')));
      await tester.tap(find.byKey(const Key('otp_verify_button')));
      await tester.pumpAndSettle();

      // Allow demo location
      await tester.ensureVisible(
        find.byKey(const Key('allow_location_button')),
      );
      await tester.tap(find.byKey(const Key('allow_location_button')));
      await tester.pumpAndSettle();

      // Verify Home content, 4 services, honest empty order state, and promo
      expect(find.text('Halo, Bima Sakti'), findsOneWidget);
      expect(find.text('0812-9988-7766 · Akun Demo'), findsOneWidget);
      expect(find.text('Ojek'), findsOneWidget);
      expect(find.text('Mobil'), findsOneWidget);
      expect(find.text('Makanan'), findsOneWidget);
      expect(find.text('Kirim'), findsOneWidget);
      expect(find.text('Kirim Barang, paket dalam kota'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Belum ada pesanan aktif'),
        250,
      );
      expect(find.text('Belum ada pesanan aktif'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Simulasi potongan hingga Rp10.000'),
        250,
      );
      expect(find.text('Simulasi potongan hingga Rp10.000'), findsOneWidget);

      // Navigate to Aktivitas
      await tester.tap(find.text('Aktivitas'));
      await tester.pumpAndSettle();
      expect(find.text('Pelanggan: Aktivitas - OJEK ONLINE'), findsWidgets);

      // Navigate to Akun
      await tester.tap(find.text('Akun'));
      await tester.pumpAndSettle();
      expect(find.text('Pelanggan: Akun - OJEK ONLINE'), findsWidgets);

      // Return to Beranda and confirm Customer state stayed consistent
      await tester.tap(find.text('Beranda'));
      await tester.pumpAndSettle();
      expect(find.text('Halo, Bima Sakti'), findsOneWidget);
      expect(find.text('0812-9988-7766 · Akun Demo'), findsOneWidget);
    },
  );

  testWidgets('All four service cards navigate to official routes', (
    WidgetTester tester,
  ) async {
    final serviceExpectations = <(String, String)>[
      ('service_card_ojek', 'Pelanggan: Tentukan Tujuan - OJEK ONLINE'),
      ('service_card_mobil', 'Pelanggan: Tentukan Tujuan - OJEK ONLINE'),
      ('service_card_food', 'Pelanggan: Makanan Daftar Merchant - OJEK ONLINE'),
      ('service_card_delivery', 'Pelanggan: Kirim Detail Barang - OJEK ONLINE'),
    ];

    for (final (keyName, expectedTitle) in serviceExpectations) {
      final controller = _createFastController(
        initialProfile: const CustomerProfile(
          id: 'cust-demo-001',
          name: 'Nadia Pratama',
          phone: '081288402190',
        ),
        initialLocationStatus: DemoLocationStatus.allowedDemo,
      );

      await tester.pumpWidget(
        PelangganApp(
          key: ValueKey('app_$keyName'),
          initialLocation: CustomerRoutes.home,
          sessionController: controller,
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(Key(keyName)),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.byKey(Key(keyName)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key(keyName)));
      await tester.pumpAndSettle();

      expect(find.text(expectedTitle), findsWidgets);
    }
  });

  testWidgets(
    'Phase 3C screens render cleanly on compact 320x640 Android width',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final authController = _createFastController();
      await tester.pumpWidget(
        PelangganApp(
          key: const ValueKey('compact-login'),
          initialLocation: CustomerRoutes.login,
          sessionController: authController,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Masuk ke OJEK ONLINE'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('login_phone_input')),
        '081288402190',
      );
      await tester.ensureVisible(find.byKey(const Key('login_submit_button')));
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();
      expect(find.text('Masukkan Kode Verifikasi'), findsOneWidget);

      final locationController = _createFastController(
        initialProfile: const CustomerProfile(
          id: 'cust-demo-001',
          name: 'Nadia Pratama',
          phone: '081288402190',
        ),
      );
      await tester.pumpWidget(
        PelangganApp(
          key: const ValueKey('compact-location'),
          initialLocation: CustomerRoutes.locationPermission,
          sessionController: locationController,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Aktifkan Akses Lokasi'), findsOneWidget);

      final homeController = _createFastController(
        initialProfile: const CustomerProfile(
          id: 'cust-demo-001',
          name: 'Nadia Pratama',
          phone: '081288402190',
        ),
        initialLocationStatus: DemoLocationStatus.allowedDemo,
      );

      await tester.pumpWidget(
        PelangganApp(
          key: const ValueKey('compact-home'),
          initialLocation: CustomerRoutes.home,
          sessionController: homeController,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Beranda Pelanggan'), findsOneWidget);
    },
  );
}
