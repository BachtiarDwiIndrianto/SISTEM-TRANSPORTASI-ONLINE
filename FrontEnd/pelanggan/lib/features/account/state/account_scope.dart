import 'package:flutter/widgets.dart';

import 'account_controller.dart';

class CustomerAccountScope
    extends InheritedNotifier<CustomerAccountController> {
  const CustomerAccountScope({
    super.key,
    required CustomerAccountController controller,
    required super.child,
  }) : super(notifier: controller);

  static CustomerAccountController of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<CustomerAccountScope>();
    assert(scope != null, 'CustomerAccountScope not found in widget tree.');
    return scope!.notifier!;
  }
}
