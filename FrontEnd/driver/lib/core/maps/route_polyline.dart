import 'package:latlong2/latlong.dart';

List<LatLng> decodeRoutePolyline(String encoded) {
  final points = <LatLng>[];
  var index = 0;
  var latitude = 0;
  var longitude = 0;
  while (index < encoded.length) {
    final lat = _decodeComponent(encoded, index);
    latitude += lat.value;
    index = lat.nextIndex;
    final lng = _decodeComponent(encoded, index);
    longitude += lng.value;
    index = lng.nextIndex;
    final latValue = latitude / 1e5;
    final lngValue = longitude / 1e5;
    if (!latValue.isFinite ||
        !lngValue.isFinite ||
        latValue < -90 ||
        latValue > 90 ||
        lngValue < -180 ||
        lngValue > 180) {
      throw const FormatException('Koordinat polyline di luar rentang valid.');
    }
    points.add(LatLng(latValue, lngValue));
  }
  return points;
}

({int value, int nextIndex}) _decodeComponent(String encoded, int start) {
  var result = 0;
  var shift = 0;
  var index = start;
  var chunk = 0;
  do {
    if (index >= encoded.length) {
      throw const FormatException('Encoded polyline berakhir terlalu awal.');
    }
    chunk = encoded.codeUnitAt(index++) - 63;
    if (chunk < 0 || chunk > 0x3f) {
      throw const FormatException('Encoded polyline tidak valid.');
    }
    result |= (chunk & 0x1f) << shift;
    shift += 5;
  } while (chunk >= 0x20);
  return (
    value: (result & 1) == 1 ? ~(result >> 1) : result >> 1,
    nextIndex: index,
  );
}
