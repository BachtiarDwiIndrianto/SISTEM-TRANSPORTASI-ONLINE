import 'package:flutter/widgets.dart';

import 'promo_controller.dart';

class PromoScope extends InheritedNotifier<PromoController> {
  const PromoScope({
    super.key,
    required PromoController controller,
    required super.child,
  }) : super(notifier: controller);

  static PromoController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<PromoScope>();
    assert(scope != null, 'PromoScope not found in widget tree.');
    return scope!.notifier!;
  }
}
