import 'package:latlong2/latlong.dart';

List<LatLng> decodeRoutePolyline(String encoded) {
  final points = <LatLng>[];
  var index = 0;
  var latitude = 0;
  var longitude = 0;

  while (index < encoded.length) {
    final latitudeResult = _decodeComponent(encoded, index);
    latitude += latitudeResult.value;
    index = latitudeResult.nextIndex;

    final longitudeResult = _decodeComponent(encoded, index);
    longitude += longitudeResult.value;
    index = longitudeResult.nextIndex;

    final latitudeDegrees = latitude / 1e5;
    final longitudeDegrees = longitude / 1e5;
    if (!latitudeDegrees.isFinite ||
        !longitudeDegrees.isFinite ||
        latitudeDegrees < -90 ||
        latitudeDegrees > 90 ||
        longitudeDegrees < -180 ||
        longitudeDegrees > 180) {
      throw const FormatException(
        'Encoded polyline berisi koordinat di luar rentang peta.',
      );
    }
    points.add(LatLng(latitudeDegrees, longitudeDegrees));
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

  final delta = (result & 1) == 1 ? ~(result >> 1) : result >> 1;
  return (value: delta, nextIndex: index);
}
