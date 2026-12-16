import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pelanggan/app.dart';
import 'package:pelanggan/core/router/customer_routes.dart';
import 'package:pelanggan/core/theme/app_colors.dart';
import 'package:pelanggan/core/theme/app_theme.dart';
import 'package:pelanggan/core/state/customer_session_controller.dart';
import 'package:pelanggan/features/auth/models/customer_profile.dart';

CustomerSessionController _signedInSession() => CustomerSessionController(
  initialProfile: const CustomerProfile(
    id: 'cust-test',
    name: 'Test Customer',
    phone: '081234567890',
  ),
);

void main() {
  test('Customer inventory matches the 27-screen Matrix Final', () {
    final inventory = CustomerRoutes.inventory;
    final paths = inventory.map((screen) => screen.path).toSet();
    final routeNames = inventory.map((screen) => screen.routeName).toSet();

    expect(inventory, hasLength(27));
    expect(
      inventory.map((screen) => screen.index),
      List<int>.generate(27, (i) => i + 1),
    );
    expect(paths, hasLength(27));
    expect(routeNames, hasLength(27));
    expect(inventory[24].path, CustomerRoutes.paymentQrisPattern);
    expect(inventory[25].path, CustomerRoutes.paymentEWalletPattern);
    expect(inventory[26].path, CustomerRoutes.paymentStatusPattern);
  });

  testWidgets('Home navigation and theme use Urban Prestige tokens', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      PelangganApp(
        initialLocation: CustomerRoutes.home,
        sessionController: _signedInSession(),
        splashDelay: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Beranda Pelanggan'), findsOneWidget);
    expect(find.text('Ojek'), findsOneWidget);
    expect(find.text('Mobil'), findsOneWidget);
    expect(find.text('Makanan'), findsOneWidget);
    expect(find.text('Kirim'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('home_demo_facilities')),
      300,
    );
    await tester.tap(find.byKey(const Key('home_demo_facilities')));
    await tester.pumpAndSettle();
    final directoryButton = find.byKey(const Key('home_demo_route_directory'));
    await tester.ensureVisible(directoryButton);
    expect(directoryButton, findsOneWidget);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.colorScheme.primary, AppColors.navyPrimary);
    expect(app.theme?.colorScheme.secondary, AppColors.accent);
    expect(app.theme?.scaffoldBackgroundColor, AppColors.warmBg);
    expect(AppTheme.light.colorScheme.brightness, Brightness.light);

    await tester.tap(find.text('Aktivitas'));
    await tester.pumpAndSettle();
    expect(find.text('Pelanggan: Aktivitas - OJEK ONLINE'), findsWidgets);
  });

  testWidgets('Payment routes render the official demo screens', (
    WidgetTester tester,
  ) async {
    final paymentRoutes = [
      (
        '/payment/qris/order-qris-42',
        'Pelanggan: Pembayaran QRIS - OJEK ONLINE',
        'Percobaan pembayaran tidak ditemukan',
      ),
      (
        '/payment/e-wallet/order-wallet-42',
        'Pelanggan: Pilih & Otorisasi E-Wallet - OJEK ONLINE',
        'Percobaan pembayaran tidak ditemukan',
      ),
      (
        '/payment/status/order-status-42',
        'Pelanggan: Status Pembayaran - OJEK ONLINE',
        'Data pesanan tidak ditemukan',
      ),
    ];

    for (final (location, title, emptyMessage) in paymentRoutes) {
      await tester.pumpWidget(
        PelangganApp(
          key: ValueKey(location),
          initialLocation: location,
          sessionController: _signedInSession(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(title), findsWidgets);
      expect(find.text(emptyMessage), findsOneWidget);
    }
  });

  testWidgets('Merchant route opens the official menu screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      PelangganApp(
        initialLocation: '/food/merchants/merchant-42',
        sessionController: _signedInSession(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Pelanggan: Makanan Menu & Keranjang - OJEK ONLINE'),
      findsWidgets,
    );
    expect(find.text('Merchant demo tidak ditemukan'), findsOneWidget);
  });
}
