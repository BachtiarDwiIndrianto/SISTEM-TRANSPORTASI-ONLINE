import 'dart:ui' show Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pelanggan/app.dart';
import 'package:pelanggan/core/router/customer_routes.dart';
import 'package:pelanggan/core/state/customer_session_controller.dart';
import 'package:pelanggan/features/auth/models/customer_profile.dart';

void main() {
  testWidgets('bottom navigation exposes selected tab and tap semantics', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final session = CustomerSessionController(
      initialProfile: const CustomerProfile(
        id: 'semantics-demo',
        name: 'Demo Customer',
        phone: 'Tidak digunakan (DEMO)',
      ),
    );
    addTearDown(session.dispose);

    await tester.pumpWidget(
      PelangganApp(
        initialLocation: CustomerRoutes.home,
        sessionController: session,
        splashDelay: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();

    final homeTab = tester
        .getSemantics(find.bySemanticsLabel('Beranda'))
        .getSemanticsData();
    expect(homeTab.flagsCollection.isButton, isTrue);
    expect(homeTab.flagsCollection.isSelected, Tristate.isTrue);
    expect(homeTab.hasAction(SemanticsAction.tap), isTrue);

    final notificationButton = tester
        .getSemantics(find.bySemanticsLabel('Notifikasi pelanggan').last)
        .getSemanticsData();
    expect(notificationButton.flagsCollection.isButton, isTrue);
    expect(notificationButton.hasAction(SemanticsAction.tap), isTrue);

    final activityTabFinder = find.bySemanticsLabel('Aktivitas');
    final activityTab = tester
        .getSemantics(activityTabFinder)
        .getSemanticsData();
    expect(activityTab.flagsCollection.isButton, isTrue);
    expect(activityTab.flagsCollection.isSelected, Tristate.isFalse);
    expect(activityTab.hasAction(SemanticsAction.tap), isTrue);

    await tester.tap(activityTabFinder);
    await tester.pumpAndSettle();

    expect(
      tester
          .getSemantics(activityTabFinder.last)
          .getSemanticsData()
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
    semantics.dispose();
  });
}
