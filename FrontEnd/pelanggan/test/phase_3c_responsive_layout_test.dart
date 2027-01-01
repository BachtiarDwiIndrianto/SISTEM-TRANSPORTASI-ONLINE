import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pelanggan/app.dart';
import 'package:pelanggan/core/router/customer_routes.dart';
import 'package:pelanggan/core/state/customer_session_controller.dart';
import 'package:pelanggan/features/auth/data/demo_auth_repository.dart';
import 'package:pelanggan/features/auth/models/customer_profile.dart';
import 'package:pelanggan/features/auth/models/demo_auth_models.dart';
import 'package:pelanggan/features/home/data/demo_home_repository.dart';

const _demoprofile = CustomerProfile(
  id: 'cust-demo-001',
  name: 'Nadia Pratama Kusumawardhani',
  phone: '081288402190',
);

CustomerSessionController _controller({bool authenticated = true}) {
  return CustomerSessionController(
    authRepository: LocalDemoAuthRepository(
      simulatedDelay: Duration.zero,
      initialAuthenticated: authenticated,
      initialProfile: authenticated ? _demoprofile : null,
    ),
    homeRepository: const LocalDemoHomeRepository(
      simulatedDelay: Duration.zero,
    ),
    initialProfile: authenticated ? _demoprofile : null,
    initialLocationStatus: DemoLocationStatus.allowedDemo,
    restoreBackendSession: () async => null,
  );
}

Future<void> _pumpApp(
  WidgetTester tester, {
  required String location,
  CustomerSessionController? controller,
  bool authenticated = true,
  Duration splashDelay = Duration.zero,
  bool settle = true,
}) async {
  await tester.pumpWidget(
    PelangganApp(
      key: ValueKey('responsive-$location-${controller?.hashCode}'),
      initialLocation: location,
      sessionController:
          controller ?? _controller(authenticated: authenticated),
      splashDelay: splashDelay,
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  }
}

/// Drags the first visible scrollable to its end so every nested section is
/// laid out at least once. RenderFlex overflows reported during those passes
/// fail the test through the default FlutterError handler.
Future<void> _scrollToEnd(
  WidgetTester tester, {
  bool lastScrollable = false,
}) async {
  for (var i = 0; i < 9; i++) {
    final scrollables = find.byType(Scrollable);
    if (scrollables.evaluate().isEmpty) return;
    final target = lastScrollable ? scrollables.last : scrollables.first;
    await tester.drag(target, const Offset(0, -360));
    await tester.pumpAndSettle();
  }
}

const _viewports = [
  Size(320, 640),
  Size(400, 689),
  Size(412, 915),
  Size(360, 640),
  Size(320, 480),
];

void main() {
  for (final size in _viewports) {
    final label = '${size.width.toInt()}x${size.height.toInt()}';

    testWidgets('Customer App has no RenderFlex overflow at $label', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Splash renders before session routing moves the app forward.
      await _pumpApp(
        tester,
        location: CustomerRoutes.splash,
        splashDelay: const Duration(milliseconds: 40),
        controller: _controller(authenticated: false),
        settle: false,
      );
      await tester.pump();
      expect(find.text('Menyiapkan aplikasi...'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 80));
      await tester.pumpAndSettle();

      // Every screen in the frozen 27-screen inventory, including the
      // placeholder routes that render the map stub and price summary.
      for (final spec in CustomerRoutes.inventory) {
        if (spec.path == CustomerRoutes.splash) continue;
        await _pumpApp(
          tester,
          location: CustomerRoutes.samplePath(spec.path),
          controller: _controller(
            authenticated: spec.path != CustomerRoutes.login,
          ),
        );
        await _scrollToEnd(tester);
      }

      // Beranda interaction states: empty order, offline strip, loading, error.
      final homeController = _controller();
      await _pumpApp(
        tester,
        location: CustomerRoutes.home,
        controller: homeController,
      );
      homeController.setOfflineSimulated(true);
      await tester.pumpAndSettle();
      await _scrollToEnd(tester);

      homeController.loadHomeData();
      await tester.pumpAndSettle();
      await _scrollToEnd(tester);

      homeController.loadHomeData(simulateError: true);
      await tester.pumpAndSettle();
      await _scrollToEnd(tester);

      // Route directory sheet uses a viewport-bounded height and a scrolling list.
      await _pumpApp(tester, location: CustomerRoutes.home);
      final demoFacilities = find.byKey(const Key('home_demo_facilities'));
      await tester.scrollUntilVisible(demoFacilities, 300);
      await tester.tap(find.text('Fasilitas DEMO'));
      await tester.pumpAndSettle();
      final directoryButton = find.byKey(
        const Key('home_demo_route_directory'),
      );
      for (var i = 0; i < 8; i++) {
        final rect = tester.getRect(directoryButton);
        if (rect.top >= 0 && rect.bottom <= size.height) break;
        await tester.drag(find.byType(ListView).first, const Offset(0, -220));
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(directoryButton);
      expect(directoryButton, findsOneWidget);
      await tester.tap(directoryButton);
      await tester.pumpAndSettle();
      expect(find.text('Inventaris 27 Layar Pelanggan'), findsOneWidget);
      final targetRoute = CustomerRoutes.inventory.firstWhere(
        (spec) => spec.path == CustomerRoutes.home,
      );
      final target = find.byKey(Key('demo_route_${targetRoute.index}'));
      expect(target, findsOneWidget);
      await tester.tap(target);
      await tester.pumpAndSettle();
      expect(find.text('Beranda Pelanggan'), findsOneWidget);

      // Login phone step, inline validation, OTP step, and OTP error state.
      await _pumpApp(
        tester,
        location: CustomerRoutes.login,
        controller: _controller(authenticated: false),
      );
      await tester.ensureVisible(find.byKey(const Key('login_submit_button')));
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();
      await _scrollToEnd(tester);

      await tester.enterText(
        find.byKey(const Key('login_phone_input')),
        '081288402190',
      );
      await tester.ensureVisible(find.byKey(const Key('login_submit_button')));
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();
      await _scrollToEnd(tester);

      await tester.enterText(find.byKey(const Key('otp_digit_0')), '000000');
      await tester.ensureVisible(find.byKey(const Key('otp_verify_button')));
      await tester.tap(find.byKey(const Key('otp_verify_button')));
      await tester.pumpAndSettle();
      await _scrollToEnd(tester);
    });
  }
}
