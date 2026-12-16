import 'package:flutter/material.dart';

class HomeActiveOrder {
  const HomeActiveOrder({
    required this.id,
    required this.serviceId,
    required this.serviceLabel,
    required this.statusLabel,
    required this.icon,
    required this.createdAt,
    required this.targetRoute,
  });

  final String id;
  final String serviceId;
  final String serviceLabel;
  final String statusLabel;
  final IconData icon;
  final DateTime createdAt;
  final String targetRoute;
}
