import 'package:flutter/widgets.dart';

import 'delivery_controller.dart';

/// Shares the local Kirim Barang demo state with all delivery screens.
class DeliveryScope extends InheritedNotifier<DeliveryController> {
  const DeliveryScope({
    super.key,
    required DeliveryController controller,
    required super.child,
  }) : super(notifier: controller);

  static DeliveryController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<DeliveryScope>();
    assert(scope != null, 'DeliveryScope tidak ditemukan di widget tree.');
    return scope!.notifier!;
  }
}
