import 'package:flutter/material.dart';

/// Official service card metadata displayed on Customer Home.
class DemoServiceItem {
  const DemoServiceItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.targetRoute,
    required this.isMvpPrimary,
    required this.statusNote,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final String targetRoute;
  final bool isMvpPrimary;
  final String statusNote;
}

/// Demo promo card displayed on Customer Home.
class DemoPromoItem {
  const DemoPromoItem({
    required this.id,
    required this.badgeLabel,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.targetRoute,
  });

  final String id;
  final String badgeLabel;
  final String title;
  final String description;
  final String actionLabel;
  final String targetRoute;
}

/// Aggregated snapshot loaded for Customer Home in Demo Mode.
class DemoHomeSnapshot {
  const DemoHomeSnapshot({
    required this.areaLabel,
    required this.pickupAddress,
    required this.paymentSummaryLabel,
    required this.services,
    required this.promo,
    required this.serviceInfoTitle,
    required this.serviceInfoSubtitle,
    required this.serviceInfoStatus,
  });

  final String areaLabel;
  final String pickupAddress;
  final String paymentSummaryLabel;
  final List<DemoServiceItem> services;
  final DemoPromoItem promo;
  final String serviceInfoTitle;
  final String serviceInfoSubtitle;
  final String serviceInfoStatus;
}
