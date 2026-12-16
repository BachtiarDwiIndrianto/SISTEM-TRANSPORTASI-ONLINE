import 'package:flutter/widgets.dart';

import 'customer_session_controller.dart';

/// InheritedNotifier scope exposing [CustomerSessionController] to feature screens.
class CustomerSessionScope
    extends InheritedNotifier<CustomerSessionController> {
  const CustomerSessionScope({
    super.key,
    required CustomerSessionController controller,
    required this.onLogout,
    required super.child,
  }) : super(notifier: controller);

  final Future<void> Function() onLogout;

  static CustomerSessionController of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<CustomerSessionScope>();
    assert(scope != null, 'CustomerSessionScope not found in widget tree.');
    return scope!.notifier!;
  }

  static CustomerSessionController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<CustomerSessionScope>()
        ?.notifier;
  }

  static Future<void> logout(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<CustomerSessionScope>();
    assert(scope != null, 'CustomerSessionScope not found in widget tree.');
    return scope!.onLogout();
  }
}
