import 'package:flutter/widgets.dart';

import 'payment_controller.dart';

class PaymentScope extends InheritedNotifier<PaymentController> {
  const PaymentScope({
    super.key,
    required PaymentController controller,
    required super.child,
  }) : super(notifier: controller);

  static PaymentController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<PaymentScope>();
    assert(scope != null, 'PaymentScope not found in widget tree.');
    return scope!.notifier!;
  }
}
