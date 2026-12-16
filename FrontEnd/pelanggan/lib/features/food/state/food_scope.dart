import 'package:flutter/widgets.dart';

import 'food_controller.dart';

/// Shares the local Makanan demo state with all food screens.
class FoodScope extends InheritedNotifier<FoodController> {
  const FoodScope({
    super.key,
    required FoodController controller,
    required super.child,
  }) : super(notifier: controller);

  static FoodController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<FoodScope>();
    assert(scope != null, 'FoodScope tidak ditemukan di widget tree.');
    return scope!.notifier!;
  }
}
