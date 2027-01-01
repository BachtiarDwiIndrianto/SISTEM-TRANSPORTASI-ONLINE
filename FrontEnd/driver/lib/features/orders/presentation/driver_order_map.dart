import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/maps/route_polyline.dart';
import '../../driver/models/driver_models.dart';

class DriverOrderMap extends StatelessWidget {
  const DriverOrderMap({super.key, required this.order});

  final DriverOrder order;

  @override
  Widget build(BuildContext context) {
    final pickupLat = order.pickupLat;
    final pickupLng = order.pickupLng;
    final dropoffLat = order.dropoffLat;
    final dropoffLng = order.dropoffLng;
    if (pickupLat == null ||
        pickupLng == null ||
        dropoffLat == null ||
        dropoffLng == null ||
        !pickupLat.isFinite ||
        !pickupLng.isFinite ||
        !dropoffLat.isFinite ||
        !dropoffLng.isFinite ||
        pickupLat < -85 ||
        pickupLat > 85 ||
        dropoffLat < -85 ||
        dropoffLat > 85 ||
        pickupLng < -180 ||
        pickupLng > 180 ||
        dropoffLng < -180 ||
        dropoffLng > 180) {
      return const SizedBox.shrink();
    }

    final pickup = LatLng(pickupLat, pickupLng);
    final dropoff = LatLng(dropoffLat, dropoffLng);
    final markers = <Marker>[
      Marker(
        point: pickup,
        child: const Icon(
          Icons.location_on,
          color: Color(0xFF1687D9),
          size: 38,
        ),
      ),
      Marker(
        point: dropoff,
        child: const Icon(
          Icons.location_on,
          color: Color(0xFFE04444),
          size: 38,
        ),
      ),
    ];
    final polylines = <Polyline>[];
    final encoded = order.encodedPolyline?.trim();
    if (encoded != null && encoded.isNotEmpty) {
      try {
        final decodedPoints = decodeRoutePolyline(encoded);
        if (decodedPoints.length >= 2) {
          polylines.add(
            Polyline(
              points: decodedPoints,
              color: const Color(0xFF087F6E),
              strokeWidth: 6,
            ),
          );
        }
      } on FormatException {
        // Keep the location markers visible if the saved route is invalid.
      }
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 280,
        child: FlutterMap(
          options: MapOptions(
            initialCenter: pickup,
            initialZoom: 13,
            minZoom: 3,
            maxZoom: 19,
            cameraConstraint: const CameraConstraint.containLatitude(),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'id.ojekonline.driver',
            ),
            if (polylines.isNotEmpty) PolylineLayer(polylines: polylines),
            MarkerLayer(markers: markers),
            ExpandableAttributionLayer(
              initialExpansionDuration: Duration.zero,
              adjacentPersistentChild: const Text('© OSM · OSRM'),
              expandedBuilder: (context) => ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 200),
                child: const Text(
                  '© OpenStreetMap contributors · Rute: OSRM',
                  softWrap: true,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
