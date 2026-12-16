import 'package:flutter/widgets.dart';

import 'driver_app_controller.dart';

class DriverScope extends InheritedNotifier<DriverAppController> {
  const DriverScope({required super.notifier, required super.child, super.key});

  static DriverAppController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<DriverScope>();
    assert(scope != null, 'DriverScope is missing above this context.');
    return scope!.notifier!;
  }
}
