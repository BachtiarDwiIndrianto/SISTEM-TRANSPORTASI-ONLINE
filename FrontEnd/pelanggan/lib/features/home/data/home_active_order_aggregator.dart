import 'package:flutter/material.dart';

import '../../../core/router/customer_routes.dart';
import '../../delivery/models/delivery_models.dart';
import '../../food/models/food_models.dart';
import '../../ride/models/ride_models.dart';
import '../models/home_active_order.dart';

class HomeActiveOrderAggregator {
  const HomeActiveOrderAggregator._();

  static List<HomeActiveOrder> aggregate({
    required Iterable<RideOrder> rideOrders,
    required Iterable<FoodOrder> foodOrders,
    required Iterable<DeliveryOrder> deliveryOrders,
  }) {
    final activeOrders = <HomeActiveOrder>[];

    for (final order in rideOrders) {
      if (!order.status.isActive) continue;
      final route = _rideRoute(order);
      if (route == null) continue;
      final isOjek = order.service == RideServiceType.ojek;
      activeOrders.add(
        HomeActiveOrder(
          id: order.id,
          serviceId: isOjek ? 'OJEK' : 'MOBIL',
          serviceLabel: isOjek ? 'Ojek' : 'Mobil',
          statusLabel: order.status.label,
          icon: order.service.icon,
          createdAt: order.createdAt,
          targetRoute: route,
        ),
      );
    }

    for (final order in foodOrders) {
      if (order.status.isTerminal) continue;
      activeOrders.add(
        HomeActiveOrder(
          id: order.id,
          serviceId: 'FOOD',
          serviceLabel: 'Makanan',
          statusLabel: order.status.label,
          icon: Icons.restaurant_outlined,
          createdAt: order.createdAt,
          targetRoute: _orderRoute(
            CustomerRoutes.foodOrderStatusPattern,
            order.id,
          ),
        ),
      );
    }

    for (final order in deliveryOrders) {
      if (order.status.isTerminal) continue;
      activeOrders.add(
        HomeActiveOrder(
          id: order.id,
          serviceId: 'DELIVERY',
          serviceLabel: 'Kirim Barang',
          statusLabel: order.status.label,
          icon: Icons.local_shipping_outlined,
          createdAt: order.createdAt,
          targetRoute: _orderRoute(
            CustomerRoutes.deliveryOrderStatusPattern,
            order.id,
          ),
        ),
      );
    }

    activeOrders.sort((left, right) {
      final byCreatedAt = right.createdAt.compareTo(left.createdAt);
      if (byCreatedAt != 0) return byCreatedAt;
      final byService = left.serviceId.compareTo(right.serviceId);
      return byService != 0 ? byService : left.id.compareTo(right.id);
    });
    return List<HomeActiveOrder>.unmodifiable(activeOrders);
  }

  static String? _rideRoute(RideOrder order) {
    final pattern = switch (order.status) {
      RideOrderStatus.searchingDriver => CustomerRoutes.rideSearchingPattern,
      RideOrderStatus.driverAssigned ||
      RideOrderStatus.driverArriving => CustomerRoutes.ridePickupPattern,
      RideOrderStatus.inTrip => CustomerRoutes.rideInTripPattern,
      _ => null,
    };
    return pattern == null ? null : _orderRoute(pattern, order.id);
  }

  static String _orderRoute(String pattern, String orderId) =>
      pattern.replaceFirst(':orderId', Uri.encodeComponent(orderId));
}
