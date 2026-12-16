import '../../../core/router/customer_routes.dart';
import '../../delivery/models/delivery_models.dart';
import '../../food/models/food_models.dart';
import '../../payment/models/payment_models.dart';
import '../../payment/state/payment_controller.dart';
import '../../ride/models/ride_models.dart';
import '../models/activity_models.dart';

/// Builds the Aktivitas and Detail projections from the existing local demo
/// controllers. No order is created, changed, or persisted here.
class ActivityAggregator {
  const ActivityAggregator._();

  static List<ActivityEntry> buildEntries({
    List<RideOrder> rideOrders = const [],
    List<FoodOrder> foodOrders = const [],
    List<DeliveryOrder> deliveryOrders = const [],
    PaymentController? payment,
  }) {
    final entries = <ActivityEntry>[
      for (final order in rideOrders) _rideEntry(order, payment),
      for (final order in foodOrders) _foodEntry(order, payment),
      for (final order in deliveryOrders) _deliveryEntry(order, payment),
    ];
    // Stable newest-first ordering: same-millisecond demo orders keep their
    // insertion order instead of an arbitrary sort result.
    final indexed = entries.asMap().entries.toList();
    indexed.sort((a, b) {
      final byDate = b.value.createdAt.compareTo(a.value.createdAt);
      return byDate != 0 ? byDate : a.key.compareTo(b.key);
    });
    return List<ActivityEntry>.unmodifiable(
      indexed.map((entry) => entry.value),
    );
  }

  static ActivityDetail? buildDetail({
    required String orderId,
    List<RideOrder> rideOrders = const [],
    List<FoodOrder> foodOrders = const [],
    List<DeliveryOrder> deliveryOrders = const [],
    PaymentController? payment,
  }) {
    for (final order in rideOrders) {
      if (order.id == orderId) return _rideDetail(order, payment);
    }
    for (final order in foodOrders) {
      if (order.id == orderId) return _foodDetail(order, payment);
    }
    for (final order in deliveryOrders) {
      if (order.id == orderId) return _deliveryDetail(order, payment);
    }
    return null;
  }

  static String _route(String pattern, String orderId) {
    return pattern.replaceFirst(':orderId', orderId);
  }

  static String? _paymentAttemptLabel(
    PaymentController? payment,
    String orderId,
  ) {
    final attempt = payment?.latestAttemptFor(orderId);
    if (attempt == null) return null;
    return '${attempt.method.label} · ${attempt.status.label}';
  }

  static String? _paymentMethodLabel(
    PaymentController? payment,
    String orderId,
  ) {
    return payment?.latestAttemptFor(orderId)?.method.label;
  }

  static String _paymentStatusLabel(
    PaymentController? payment,
    String orderId,
  ) {
    final attempt = payment?.latestAttemptFor(orderId);
    final status = attempt?.status ?? PaymentStatus.pending;
    return status.label;
  }

  static String? _trackingRouteForRide(RideOrder order) {
    return switch (order.status) {
      RideOrderStatus.searchingDriver || RideOrderStatus.driverNotFound =>
        _route(CustomerRoutes.rideSearchingPattern, order.id),
      RideOrderStatus.driverAssigned || RideOrderStatus.driverArriving =>
        _route(CustomerRoutes.ridePickupPattern, order.id),
      RideOrderStatus.inTrip => _route(
        CustomerRoutes.rideInTripPattern,
        order.id,
      ),
      RideOrderStatus.completed => _route(
        CustomerRoutes.rideCompletedPattern,
        order.id,
      ),
      _ => null,
    };
  }

  static ActivityStateGroup _rideStateGroup(RideOrderStatus status) {
    return switch (status) {
      RideOrderStatus.completed => ActivityStateGroup.completed,
      RideOrderStatus.cancelled => ActivityStateGroup.cancelled,
      RideOrderStatus.driverNotFound => ActivityStateGroup.failed,
      _ => ActivityStateGroup.active,
    };
  }

  static ActivityService _activityServiceForRide(RideServiceType service) {
    return service == RideServiceType.ojek
        ? ActivityService.ojek
        : ActivityService.mobil;
  }

  static int _rideTotal(RideOrder order) {
    final value = order.fare.totalFare - order.promoDiscount;
    return value < 0 ? 0 : value;
  }

  static ActivityEntry _rideEntry(RideOrder order, PaymentController? payment) {
    final group = _rideStateGroup(order.status);
    return ActivityEntry(
      orderId: order.id,
      service: _activityServiceForRide(order.service),
      title: order.service.label,
      subtitle: '${order.pickup.label} → ${order.destination.label}',
      statusLabel: order.status.label,
      stateGroup: group,
      createdAt: order.createdAt,
      amount: _rideTotal(order),
      paymentLabel: group == ActivityStateGroup.completed
          ? _paymentAttemptLabel(payment, order.id) ?? 'Belum dibayar (Demo)'
          : null,
      paymentStatus: payment?.latestAttemptFor(order.id)?.status,
      trackingRoute: _trackingRouteForRide(order),
    );
  }

  static ActivityDetail _rideDetail(
    RideOrder order,
    PaymentController? payment,
  ) {
    final entry = _rideEntry(order, payment);
    final total = _rideTotal(order);
    final infoRows = <ActivityDetailRow>[
      ActivityDetailRow(label: 'Layanan', value: order.service.label),
      ActivityDetailRow(
        label: 'Rute',
        value: '${order.pickup.label} → ${order.destination.label}',
      ),
      ActivityDetailRow(
        label: 'Detail rute',
        value: '${order.pickup.fullLabel} → ${order.destination.fullLabel}',
      ),
      ActivityDetailRow(
        label: 'Jarak demo',
        value: '${order.fare.formattedDistanceKm} km',
      ),
      if (order.driver != null)
        ActivityDetailRow(
          label: 'Driver demo',
          value:
              '${order.driver!.name} · ${order.driver!.vehicle} '
              '(${order.driver!.plateNumber})',
        ),
      if (order.cancelReason != null)
        ActivityDetailRow(label: 'Alasan', value: order.cancelReason!),
      ActivityDetailRow(
        label: 'Dibuat',
        value: formatActivityDateTime(order.createdAt),
      ),
    ];

    return ActivityDetail(
      entry: entry,
      infoRows: infoRows,
      amountRows: [
        ActivityAmountRow(
          label: 'Biaya dasar (Demo)',
          amount: order.fare.baseFare,
        ),
        ActivityAmountRow(
          label: 'Biaya jarak (Demo)',
          amount: order.fare.distanceFare,
        ),
        ActivityAmountRow(
          label: 'Biaya layanan (Demo)',
          amount: order.fare.platformFee,
        ),
        if (order.promoDiscount > 0)
          ActivityAmountRow(
            label: 'Diskon promo',
            amount: order.promoDiscount,
            isDiscount: true,
          ),
      ],
      totalLabel: 'Total biaya demo',
      totalAmount: total,
      note: order.fare.ruleLabel,
      paymentMethodLabel: _paymentMethodLabel(payment, order.id),
      paymentStatusLabel: _paymentStatusLabel(payment, order.id),
      canOpenPayment: order.status == RideOrderStatus.completed && total > 0,
    );
  }

  static ActivityEntry _foodEntry(FoodOrder order, PaymentController? payment) {
    final completed = order.status == FoodOrderStatus.completed;
    return ActivityEntry(
      orderId: order.id,
      service: ActivityService.food,
      title: 'Makanan',
      subtitle:
          '${order.merchantName} · ${order.itemCount} item · ${order.address}',
      statusLabel: order.status.label,
      stateGroup: completed
          ? ActivityStateGroup.completed
          : ActivityStateGroup.active,
      createdAt: order.createdAt,
      amount: order.total,
      paymentLabel: completed
          ? _paymentAttemptLabel(payment, order.id) ?? 'Belum dibayar (Demo)'
          : null,
      paymentStatus: payment?.latestAttemptFor(order.id)?.status,
      trackingRoute: _route(CustomerRoutes.foodOrderStatusPattern, order.id),
    );
  }

  static ActivityDetail _foodDetail(
    FoodOrder order,
    PaymentController? payment,
  ) {
    final entry = _foodEntry(order, payment);
    final itemLines = order.lines
        .map((line) => '${line.quantity}x ${line.name}')
        .join(', ');
    return ActivityDetail(
      entry: entry,
      infoRows: [
        ActivityDetailRow(label: 'Merchant', value: order.merchantName),
        ActivityDetailRow(label: 'Alamat antar', value: order.address),
        ActivityDetailRow(label: 'Item', value: itemLines),
        if (order.note.isNotEmpty)
          ActivityDetailRow(label: 'Catatan', value: order.note),
        ActivityDetailRow(
          label: 'Dibuat',
          value: formatActivityDateTime(order.createdAt),
        ),
      ],
      amountRows: [
        ActivityAmountRow(
          label: 'Subtotal item (Demo)',
          amount: order.subtotal,
        ),
        if (order.discount > 0)
          ActivityAmountRow(
            label: 'Diskon promo',
            amount: order.discount,
            isDiscount: true,
          ),
      ],
      totalLabel: 'Total demo (di luar ongkir)',
      totalAmount: order.total,
      note:
          'Harga menu dan biaya antar adalah data demo. Ongkir, pajak, dan aturan '
          'Makanan resmi masih NEEDS CLARIFICATION.',
      paymentMethodLabel: _paymentMethodLabel(payment, order.id),
      paymentStatusLabel: _paymentStatusLabel(payment, order.id),
      canOpenPayment:
          order.status == FoodOrderStatus.completed && order.total > 0,
    );
  }

  static ActivityEntry _deliveryEntry(
    DeliveryOrder order,
    PaymentController? payment,
  ) {
    final arrived = order.status == DeliveryOrderStatus.arrived;
    return ActivityEntry(
      orderId: order.id,
      service: ActivityService.delivery,
      title: 'Kirim Barang',
      subtitle: '${order.pickupAddress} → ${order.destinationAddress}',
      statusLabel: order.status.label,
      stateGroup: arrived
          ? ActivityStateGroup.completed
          : ActivityStateGroup.active,
      createdAt: order.createdAt,
      paymentStatus: payment?.latestAttemptFor(order.id)?.status,
      trackingRoute: _route(
        CustomerRoutes.deliveryOrderStatusPattern,
        order.id,
      ),
    );
  }

  static ActivityDetail _deliveryDetail(
    DeliveryOrder order,
    PaymentController? payment,
  ) {
    final entry = _deliveryEntry(order, payment);
    return ActivityDetail(
      entry: entry,
      infoRows: [
        ActivityDetailRow(label: 'Alamat jemput', value: order.pickupAddress),
        ActivityDetailRow(
          label: 'Alamat tujuan',
          value: order.destinationAddress,
        ),
        ActivityDetailRow(
          label: 'Penerima',
          value: '${order.recipientName} · ${order.recipientPhone}',
        ),
        ActivityDetailRow(label: 'Barang', value: order.packageDescription),
        ActivityDetailRow(
          label: 'Bukti serah',
          value: order.handover == null
              ? order.handoverStatus.label
              : '${order.handoverStatus.label} · '
                    '${order.handover!.photoLabel}',
        ),
        ActivityDetailRow(
          label: 'Dibuat',
          value: formatActivityDateTime(order.createdAt),
        ),
      ],
      note:
          'Pembayaran belum tersedia. Tarif Kirim belum ditetapkan. '
          'Semua data pada layar ini adalah simulasi lokal.',
      paymentStatusLabel:
          'Pembayaran belum tersedia. Tarif Kirim belum ditetapkan.',
    );
  }
}
