import 'package:flutter/widgets.dart';

import 'ride_controller.dart';

/// InheritedNotifier scope exposing [RideController] to ride screens and Home.
class RideScope extends InheritedNotifier<RideController> {
  const RideScope({
    super.key,
    required RideController controller,
    required super.child,
  }) : super(notifier: controller);

  static RideController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<RideScope>();
    assert(scope != null, 'RideScope not found in widget tree.');
    return scope!.notifier!;
  }

  static RideController? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<RideScope>()?.notifier;
  }
}
