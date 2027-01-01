import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/maps/route_polyline.dart';
import '../../../core/network/api_client.dart';
import '../../../core/router/customer_routes.dart';
import '../../../core/services/api_service.dart';
import '../../../core/state/customer_session_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../core/widgets/app_states.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../core/widgets/transport_primitives.dart';
import '../../payment/presentation/backend_payment_card.dart';
import '../../payment/state/payment_scope.dart';
import 'customer_order_rating_card.dart';
import 'order_presentation.dart';

typedef PlaceSearchCall = Future<Map<String, Object?>> Function(
  String query, {
  double? latitude,
  double? longitude,
});
typedef OrderCatalogCall = Future<Map<String, Object?>> Function();
typedef CreateEstimateCall = Future<Map<String, Object?>> Function({
  required String serviceId,
  required String pickupAddress,
  required double pickupLat,
  required double pickupLng,
  required String dropoffAddress,
  required double dropoffLat,
  required double dropoffLng,
});
typedef CreateOrderCall = Future<Map<String, Object?>> Function({
  required String serviceId,
  required String estimateRef,
  required String pickupAddress,
  required double pickupLat,
  required double pickupLng,
  required String dropoffAddress,
  required double dropoffLat,
  required double dropoffLng,
  String? note,
  required String idempotencyKey,
});

bool _isValidMapCoordinate(double latitude, double longitude) =>
    latitude.isFinite &&
    longitude.isFinite &&
    latitude >= -90 &&
    latitude <= 90 &&
    longitude >= -180 &&
    longitude <= 180;

class CustomerOrderScreen extends StatefulWidget {
  const CustomerOrderScreen({
    super.key,
    this.searchPlaces,
    this.listServices,
    this.listAddresses,
    this.createEstimate,
    this.createOrder,
    this.searchDebounce = const Duration(milliseconds: 280),
    this.enableInitialDeviceLocation = true,
    this.showMapTiles = true,
    this.initialServiceCode,
    this.initialDropoffAddress,
    this.initialDropoffLat,
    this.initialDropoffLng,
  });

  final PlaceSearchCall? searchPlaces;
  final OrderCatalogCall? listServices;
  final OrderCatalogCall? listAddresses;
  final CreateEstimateCall? createEstimate;
  final CreateOrderCall? createOrder;
  final Duration searchDebounce;
  final bool enableInitialDeviceLocation;
  final bool showMapTiles;
  final String? initialServiceCode;
  final String? initialDropoffAddress;
  final double? initialDropoffLat;
  final double? initialDropoffLng;

  @override
  State<CustomerOrderScreen> createState() => _CustomerOrderScreenState();
}

class _PlaceSearchState {
  Timer? timer;
  int version = 0;
  bool searching = false;
  bool hasSearched = false;
  String activeQuery = '';
  String? error;
  List<Map<String, Object?>> suggestions = const [];

  void reset() {
    timer?.cancel();
    version++;
    searching = false;
    hasSearched = false;
    activeQuery = '';
    error = null;
    suggestions = const [];
  }
}

class _CustomerOrderScreenState extends State<CustomerOrderScreen> {
  static const Distance _distanceCalc = Distance();

  final _pickupAddress = TextEditingController();
  final _pickupLat = TextEditingController();
  final _pickupLng = TextEditingController();
  final _dropoffAddress = TextEditingController();
  final _dropoffLat = TextEditingController();
  final _dropoffLng = TextEditingController();
  final _noteController = TextEditingController();
  bool _loadingServices = true;
  bool _loadingAddresses = true;
  bool _gettingPickupLocation = false;
  bool _busy = false;
  String? _error;
  List<Map<String, Object?>> _services = const [];
  List<Map<String, Object?>> _savedAddresses = const [];
  Map<String, Object?>? _selectedService;
  Map<String, Object?>? _estimate;
  final MapController _mapController = MapController();
  final _PlaceSearchState _pickupSearch = _PlaceSearchState();
  final _PlaceSearchState _dropoffSearch = _PlaceSearchState();
  LatLng? _lastDevicePosition;
  LatLng? _pickupSearchCenter;
  String _mapTarget = 'pickup';

  PlaceSearchCall get _searchPlacesFn =>
      widget.searchPlaces ?? ApiService.instance.orders.searchPlaces;
  OrderCatalogCall get _listServicesFn =>
      widget.listServices ?? ApiService.instance.orders.listServices;
  OrderCatalogCall get _listAddressesFn =>
      widget.listAddresses ?? ApiService.instance.account.listAddresses;
  CreateEstimateCall get _createEstimateFn =>
      widget.createEstimate ?? ApiService.instance.orders.createEstimate;
  CreateOrderCall get _createOrderFn =>
      widget.createOrder ?? ApiService.instance.orders.createOrder;

  _PlaceSearchState _searchStateFor(bool pickup) =>
      pickup ? _pickupSearch : _dropoffSearch;

  LatLng? _readPoint(
    TextEditingController latitude,
    TextEditingController longitude,
  ) {
    final lat = double.tryParse(latitude.text);
    final lng = double.tryParse(longitude.text);
    if (lat == null || lng == null || !_isValidMapCoordinate(lat, lng)) {
      return null;
    }
    return LatLng(lat, lng);
  }

  List<Marker> get _bookingMarkers {
    final pickup = _readPoint(_pickupLat, _pickupLng);
    final dropoff = _readPoint(_dropoffLat, _dropoffLng);
    return [
      if (pickup != null)
        Marker(
          point: pickup,
          child: const Icon(
            Icons.location_on,
            color: AppColors.accentBright,
            size: 38,
          ),
        ),
      if (dropoff != null)
        Marker(
          point: dropoff,
          child: const Icon(
            Icons.location_on,
            color: AppColors.navyPrimary,
            size: 38,
          ),
        ),
    ];
  }

  List<Polyline> get _bookingPolylines {
    final breakdown = _estimate?['breakdown'];
    final encoded = breakdown is Map<String, Object?>
        ? breakdown['encodedPolyline']?.toString()
        : null;
    if (encoded == null || encoded.isEmpty) return const [];
    try {
      return [
        Polyline(
          points: decodeRoutePolyline(encoded),
          color: AppColors.navyPrimary,
          strokeWidth: 6,
        ),
      ];
    } on FormatException {
      return const [];
    }
  }

  void _setMapPoint(LatLng point) {
    setState(() {
      _pickupSearch.reset();
      _dropoffSearch.reset();
      if (_mapTarget == 'pickup') {
        _pickupSearchCenter = point;
        _pickupLat.text = point.latitude.toStringAsFixed(6);
        _pickupLng.text = point.longitude.toStringAsFixed(6);
        _pickupAddress.text = 'Titik dari peta';
      } else {
        _dropoffLat.text = point.latitude.toStringAsFixed(6);
        _dropoffLng.text = point.longitude.toStringAsFixed(6);
        _dropoffAddress.text = 'Titik dari peta';
      }
      _estimate = null;
      _error = null;
    });
  }

  Future<void> _focusMap(LatLng point) async {
    try {
      _mapController.move(point, 16);
    } catch (_) {
      // MapController may not be attached yet during initial build or tests.
    }
  }

  LatLng _mapCenterOrJakarta() {
    try {
      return _mapController.camera.center;
    } catch (_) {
      return const LatLng(-6.2088, 106.8456);
    }
  }

  LatLng _syncSearchCenter({required bool pickup}) {
    if (!pickup) {
      return _readPoint(_pickupLat, _pickupLng) ??
          _lastDevicePosition ??
          _pickupSearchCenter ??
          _mapCenterOrJakarta();
    }
    return _lastDevicePosition ?? _pickupSearchCenter ?? _mapCenterOrJakarta();
  }

  Future<LatLng> _searchCenter({required bool pickup}) async {
    if (!pickup) {
      return _syncSearchCenter(pickup: false);
    }
    if (_lastDevicePosition != null) return _lastDevicePosition!;
    if (_pickupSearchCenter != null) return _pickupSearchCenter!;
    if (widget.enableInitialDeviceLocation) {
      try {
        final permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.always ||
            permission == LocationPermission.whileInUse) {
          final position = await Geolocator.getLastKnownPosition();
          if (position != null &&
              _isValidMapCoordinate(position.latitude, position.longitude)) {
            _lastDevicePosition = LatLng(position.latitude, position.longitude);
            return _lastDevicePosition!;
          }
        }
      } catch (_) {
        // Fallback to map center when device location is unavailable.
      }
    }
    return _mapCenterOrJakarta();
  }

  Future<void> _prefetchDevicePosition() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return;
      final permission = await Geolocator.checkPermission();
      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        return;
      }
      final position =
          await Geolocator.getLastKnownPosition() ??
          await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.medium,
              timeLimit: Duration(seconds: 6),
            ),
          );
      if (!mounted) return;
      if (!_isValidMapCoordinate(position.latitude, position.longitude)) return;
      final point = LatLng(position.latitude, position.longitude);
      _lastDevicePosition = point;
      if (_readPoint(_pickupLat, _pickupLng) == null &&
          _readPoint(_dropoffLat, _dropoffLng) == null) {
        await _focusMap(point);
      }
    } catch (_) {
      // Ignore if location service is unavailable on this platform.
    }
  }

  int _computeDistanceMeters(LatLng origin, double lat, double lng) {
    return _distanceCalc.as(LengthUnit.Meter, origin, LatLng(lat, lng)).round();
  }

  List<Map<String, Object?>> _matchingSavedSuggestions(
    String query, {
    required LatLng center,
  }) {
    final tokens = query
        .trim()
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((token) => token.isNotEmpty)
        .toList();
    if (tokens.isEmpty || _savedAddresses.isEmpty) return const [];

    final matches = <Map<String, Object?>>[];
    for (final saved in _savedAddresses) {
      final label = saved['label']?.toString().trim() ?? '';
      final addressLine = saved['addressLine']?.toString().trim() ?? '';
      final lat = num.tryParse(saved['latitude']?.toString() ?? '')?.toDouble();
      final lng = num.tryParse(saved['longitude']?.toString() ?? '')
          ?.toDouble();
      if (addressLine.isEmpty || lat == null || lng == null) continue;
      final haystack = '$label $addressLine'.toLowerCase();
      if (!tokens.every(haystack.contains)) continue;
      matches.add({
        'name': label.isNotEmpty ? label : addressLine,
        'subtitle': label.isNotEmpty ? addressLine : '',
        'address': addressLine,
        'latitude': lat,
        'longitude': lng,
        'distanceMeters': _computeDistanceMeters(center, lat, lng),
        'isSaved': true,
      });
    }
    matches.sort(
      (a, b) => ((a['distanceMeters'] as int?) ?? 1 << 30).compareTo(
        (b['distanceMeters'] as int?) ?? 1 << 30,
      ),
    );
    return matches;
  }

  List<Map<String, Object?>> _mergeAndSortSuggestions({
    required List<Map<String, Object?>> savedMatches,
    required List<Map<String, Object?>> remoteRows,
    required LatLng center,
  }) {
    final combined = <Map<String, Object?>>[...savedMatches];
    final seenAddresses = savedMatches
        .map((item) => item['address']?.toString().trim().toLowerCase() ?? '')
        .where((addr) => addr.isNotEmpty)
        .toSet();

    for (final row in remoteRows) {
      final lat = num.tryParse(row['latitude']?.toString() ?? '')?.toDouble();
      final lng = num.tryParse(row['longitude']?.toString() ?? '')?.toDouble();
      final address = row['address']?.toString().trim() ?? '';
      if (lat == null || lng == null || address.isEmpty) continue;
      final normalized = address.toLowerCase();
      if (!seenAddresses.add(normalized)) continue;

      final providedDist = num.tryParse(row['distanceMeters']?.toString() ?? '')
          ?.round();
      final distanceMeters =
          providedDist ?? _computeDistanceMeters(center, lat, lng);
      final name = row['name']?.toString().trim();
      final subtitle = row['subtitle']?.toString().trim();

      combined.add({
        'name': (name != null && name.isNotEmpty)
            ? name
            : address.split(',').first.trim(),
        'subtitle': subtitle ?? '',
        'address': address,
        'latitude': lat,
        'longitude': lng,
        'distanceMeters': distanceMeters,
        'isSaved': false,
      });
    }

    combined.sort(
      (a, b) => ((a['distanceMeters'] as int?) ?? 1 << 30).compareTo(
        (b['distanceMeters'] as int?) ?? 1 << 30,
      ),
    );
    return combined;
  }

  void _searchLocation(
    String value, {
    required bool pickup,
    bool immediate = false,
  }) {
    final searchState = _searchStateFor(pickup);
    searchState.timer?.cancel();
    final query = value.trim();
    final version = ++searchState.version;
    if (query.length < 2) {
      setState(() {
        searchState.searching = false;
        searchState.hasSearched = false;
        searchState.activeQuery = '';
        searchState.error = null;
        searchState.suggestions = const [];
      });
      return;
    }

    final syncCenter = _syncSearchCenter(pickup: pickup);
    final savedMatches = _matchingSavedSuggestions(query, center: syncCenter);

    setState(() {
      searchState.searching = true;
      searchState.hasSearched = false;
      searchState.activeQuery = query;
      searchState.error = null;
      searchState.suggestions = savedMatches;
    });

    Future<void> executeSearch() async {
      try {
        final center = await _searchCenter(pickup: pickup);
        if (!mounted || version != searchState.version) return;
        final response = await _searchPlacesFn(
          query,
          latitude: center.latitude,
          longitude: center.longitude,
        );
        if (!mounted || version != searchState.version) return;
        final rows = response['data'];
        final remoteRows = rows is List
            ? rows.whereType<Map<String, Object?>>().toList(growable: false)
            : const <Map<String, Object?>>[];
        final refreshedSaved = _matchingSavedSuggestions(query, center: center);
        final merged = _mergeAndSortSuggestions(
          savedMatches: refreshedSaved,
          remoteRows: remoteRows,
          center: center,
        );
        setState(() {
          searchState.suggestions = merged;
          searchState.searching = false;
          searchState.hasSearched = true;
          searchState.error = null;
        });
      } on ApiException catch (error) {
        if (!mounted || version != searchState.version) return;
        setState(() {
          searchState.suggestions = savedMatches;
          searchState.searching = false;
          searchState.hasSearched = true;
          searchState.error = error.message;
        });
      } catch (_) {
        if (!mounted || version != searchState.version) return;
        setState(() {
          searchState.suggestions = savedMatches;
          searchState.searching = false;
          searchState.hasSearched = true;
          searchState.error =
              'Pencarian lokasi gagal. Periksa koneksi lalu coba lagi.';
        });
      }
    }

    if (immediate || widget.searchDebounce == Duration.zero) {
      unawaited(executeSearch());
      return;
    }

    searchState.timer = Timer(widget.searchDebounce, () {
      unawaited(executeSearch());
    });
  }

  Future<void> _selectLocation(
    Map<String, Object?> place, {
    required bool pickup,
  }) async {
    final latitude = num.tryParse(place['latitude']?.toString() ?? '')
        ?.toDouble();
    final longitude = num.tryParse(place['longitude']?.toString() ?? '')
        ?.toDouble();
    final address = place['address']?.toString();
    if (latitude == null ||
        longitude == null ||
        address == null ||
        !_isValidMapCoordinate(latitude, longitude)) {
      if (mounted) {
        setState(
          () => _error = 'Koordinat lokasi tidak valid. Pilih lokasi lain.',
        );
      }
      return;
    }
    _searchStateFor(pickup).reset();
    setState(() {
      if (pickup) {
        _pickupAddress.text = address;
        _pickupLat.text = latitude.toStringAsFixed(6);
        _pickupLng.text = longitude.toStringAsFixed(6);
        _pickupSearchCenter = LatLng(latitude, longitude);
        if (_dropoffAddress.text.trim().isEmpty) {
          _mapTarget = 'dropoff';
        }
      } else {
        _dropoffAddress.text = address;
        _dropoffLat.text = latitude.toStringAsFixed(6);
        _dropoffLng.text = longitude.toStringAsFixed(6);
      }
      _estimate = null;
      _error = null;
    });
    FocusScope.of(context).unfocus();
    await _focusMap(LatLng(latitude, longitude));
  }

  String _formatDistance(Object? metersValue) {
    final meters = num.tryParse(metersValue?.toString() ?? '')?.round();
    if (meters == null) return '';
    if (meters < 1000) return '$meters m';
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }

  String _formatRupiah(Object? value) => formatOrderRupiah(value);

  Widget _fareLine(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(label)),
        Text(value),
      ],
    ),
  );

  @override
  void initState() {
    super.initState();
    if (widget.initialDropoffAddress != null &&
        widget.initialDropoffAddress!.trim().isNotEmpty) {
      _dropoffAddress.text = widget.initialDropoffAddress!.trim();
    }
    if (widget.initialDropoffLat != null &&
        widget.initialDropoffLng != null &&
        _isValidMapCoordinate(
          widget.initialDropoffLat!,
          widget.initialDropoffLng!,
        )) {
      _dropoffLat.text = widget.initialDropoffLat!.toStringAsFixed(6);
      _dropoffLng.text = widget.initialDropoffLng!.toStringAsFixed(6);
    }
    _loadServices();
    _loadSavedAddresses();
    if (widget.enableInitialDeviceLocation) {
      unawaited(_prefetchDevicePosition());
    }
  }

  @override
  void dispose() {
    _pickupAddress.dispose();
    _pickupLat.dispose();
    _pickupLng.dispose();
    _dropoffAddress.dispose();
    _dropoffLat.dispose();
    _dropoffLng.dispose();
    _noteController.dispose();
    _pickupSearch.timer?.cancel();
    _dropoffSearch.timer?.cancel();
    super.dispose();
  }

  Future<void> _loadServices() async {
    try {
      final response = await _listServicesFn();
      final rows = response['data'];
      if (!mounted) return;
      setState(() {
        final filteredServices = rows is List
            ? rows
                  .whereType<Map<String, Object?>>()
                  .where((row) {
                    final code = row['code'];
                    return code == 'OJEK' || code == 'MOBIL';
                  })
                  .toList(growable: false)
            : const <Map<String, Object?>>[];
        _services = filteredServices;
        if (filteredServices.isEmpty) {
          _selectedService = null;
        } else {
          final preferred = widget.initialServiceCode?.toUpperCase();
          _selectedService = filteredServices.firstWhere(
            (row) => row['code']?.toString().toUpperCase() == preferred,
            orElse: () => filteredServices.first,
          );
        }
        _loadingServices = false;
      });
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _loadingServices = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Katalog layanan tidak dapat dimuat.';
          _loadingServices = false;
        });
      }
    }
  }

  Future<void> _loadSavedAddresses() async {
    try {
      final response = await _listAddressesFn();
      final rows = response['data'];
      if (!mounted) return;
      setState(() {
        _savedAddresses = rows is List
            ? rows.whereType<Map<String, Object?>>().toList(growable: false)
            : const [];
        _loadingAddresses = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingAddresses = false);
    }
  }

  Future<void> _useCurrentPickupLocation() async {
    setState(() {
      _gettingPickupLocation = true;
      _error = null;
    });
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const _PickupLocationException(
          'Aktifkan layanan lokasi perangkat lalu coba lagi.',
        );
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw const _PickupLocationException(
          'Izin lokasi belum diberikan. Anda tetap bisa mencari alamat atau mengisi koordinat manual.',
        );
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );
      if (!_isValidMapCoordinate(position.latitude, position.longitude)) {
        throw const _PickupLocationException(
          'Koordinat lokasi perangkat tidak valid. Cari alamat secara manual.',
        );
      }
      final point = LatLng(position.latitude, position.longitude);
      _pickupSearch.reset();
      setState(() {
        _lastDevicePosition = point;
        _pickupSearchCenter = point;
        _pickupLat.text = position.latitude.toStringAsFixed(6);
        _pickupLng.text = position.longitude.toStringAsFixed(6);
        _pickupAddress.text = 'Lokasi saya';
        _estimate = null;
      });
      await _focusMap(point);
    } on _PickupLocationException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on TimeoutException {
      if (mounted) {
        setState(
          () => _error =
              'Lokasi belum ditemukan. Coba lagi atau cari nama tempat.',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Lokasi perangkat tidak dapat dibaca. Anda bisa mencari alamat atau mengisi koordinat manual.',
        );
      }
    } finally {
      if (mounted) setState(() => _gettingPickupLocation = false);
    }
  }

  Widget _savedAddressPicker({
    required String label,
    required TextEditingController address,
    required TextEditingController latitude,
    required TextEditingController longitude,
    required bool pickup,
  }) {
    if (_savedAddresses.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: DropdownButtonFormField<Map<String, Object?>>(
        initialValue: null,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: _savedAddresses.map((saved) {
          final savedLabel = saved['label']?.toString() ?? 'Alamat';
          final savedLine = saved['addressLine']?.toString() ?? '';
          return DropdownMenuItem(
            value: saved,
            child: Text(
              '$savedLabel · $savedLine',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          );
        }).toList(),
        onChanged: (saved) {
          if (saved == null) return;
          _searchStateFor(pickup).reset();
          setState(() {
            address.text = saved['addressLine']?.toString() ?? '';
            latitude.text = saved['latitude']?.toString() ?? '';
            longitude.text = saved['longitude']?.toString() ?? '';
            _estimate = null;
            if (pickup) {
              _pickupSearchCenter = _readPoint(_pickupLat, _pickupLng);
            }
          });
          final point = _readPoint(latitude, longitude);
          if (point != null) unawaited(_focusMap(point));
        },
      ),
    );
  }

  String? _validateLocations() {
    if ((_pickupAddress.text.trim().length < 3) ||
        (_dropoffAddress.text.trim().length < 3)) {
      return 'Isi alamat jemput dan tujuan.';
    }
    final values = [
      double.tryParse(_pickupLat.text),
      double.tryParse(_pickupLng.text),
      double.tryParse(_dropoffLat.text),
      double.tryParse(_dropoffLng.text),
    ];
    if (values.any((value) => value == null || !value.isFinite)) {
      return 'Pilih lokasi dari saran, sentuh peta, atau isi koordinat manual.';
    }
    final lat1 = values[0]!;
    final lng1 = values[1]!;
    final lat2 = values[2]!;
    final lng2 = values[3]!;
    if (!_isValidMapCoordinate(lat1, lng1) ||
        !_isValidMapCoordinate(lat2, lng2)) {
      return 'Koordinat berada di luar rentang latitude/longitude.';
    }
    if ((lat1 - lat2).abs() < 1e-6 && (lng1 - lng2).abs() < 1e-6) {
      return 'Titik jemput dan tujuan tidak boleh sama.';
    }
    return null;
  }

  Future<void> _getEstimate() async {
    final service = _selectedService;
    final validation = _validateLocations();
    final session = CustomerSessionScope.maybeOf(context);
    if (session != null && !session.hasBackendSession) {
      setState(() {
        _error = 'Masuk dengan akun pelanggan backend untuk meminta estimasi dan membuat pesanan.';
        _estimate = null;
      });
      return;
    }
    if (validation != null || service == null) {
      setState(() => _error = validation ?? 'Pilih layanan terlebih dahulu.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _estimate = null;
    });
    try {
      final response = await _createEstimateFn(
        serviceId: service['serviceId'].toString(),
        pickupAddress: _pickupAddress.text.trim(),
        pickupLat: double.parse(_pickupLat.text),
        pickupLng: double.parse(_pickupLng.text),
        dropoffAddress: _dropoffAddress.text.trim(),
        dropoffLat: double.parse(_dropoffLat.text),
        dropoffLng: double.parse(_dropoffLng.text),
      );
      if (!mounted) return;
      setState(() => _estimate = response);
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.statusCode == 401
              ? 'Sesi masuk sudah berakhir. Masuk kembali untuk melanjutkan pesanan.'
              : error.message;
          _estimate = null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Estimasi tidak dapat dimuat dari backend.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submitOrder() async {
    final service = _selectedService;
    final estimate = _estimate;
    final estimateRef = estimate?['estimateRef']?.toString();
    final session = CustomerSessionScope.maybeOf(context);
    if (session != null && !session.hasBackendSession) {
      setState(() {
        _error = 'Masuk dengan akun pelanggan backend untuk membuat pesanan.';
      });
      return;
    }
    if (service == null || estimateRef == null || estimateRef.isEmpty) {
      setState(() => _error = 'Minta estimasi backend terlebih dahulu.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final key = 'customer-${DateTime.now().microsecondsSinceEpoch}';
      final response = await _createOrderFn(
        serviceId: service['serviceId'].toString(),
        estimateRef: estimateRef,
        pickupAddress: _pickupAddress.text.trim(),
        pickupLat: double.parse(_pickupLat.text),
        pickupLng: double.parse(_pickupLng.text),
        dropoffAddress: _dropoffAddress.text.trim(),
        dropoffLat: double.parse(_dropoffLat.text),
        dropoffLng: double.parse(_dropoffLng.text),
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
        idempotencyKey: key,
      );
      if (!mounted) return;
      final orderId = response['id']?.toString();
      if (orderId == null || orderId.isEmpty) {
        setState(() => _error = 'Backend tidak mengirim ID pesanan.');
        return;
      }
      context.go(
        CustomerRoutes.rideSearchingPattern.replaceFirst(
          ':orderId',
          Uri.encodeComponent(orderId),
        ),
      );
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.statusCode == 401
              ? 'Sesi masuk sudah berakhir. Masuk kembali untuk membuat pesanan.'
              : error.message;
        });
      }
    } catch (error, stackTrace) {
      debugPrint('Customer order submission failed: $error\n$stackTrace');
      if (mounted) {
        setState(() => _error = 'Pesanan tidak dapat dibuat di backend.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAvailable = _selectedService?['isAvailableForNewOrders'] == true;
    final pickupPoint = _readPoint(_pickupLat, _pickupLng);
    final dropoffPoint = _readPoint(_dropoffLat, _dropoffLng);

    return Scaffold(
      backgroundColor: AppColors.warmBg,
      appBar: AppBar(
        backgroundColor: AppColors.warmBg,
        leading: const AppBackButton(
          fallbackRoute: CustomerRoutes.home,
          circular: true,
        ),
        title: const Text('Pesan Ojek atau Mobil'),
      ),
      body: StitchCanvasBackground(
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.pageMargin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_loadingServices) const LinearProgressIndicator(),
                if (_services.isEmpty && !_loadingServices)
                  const EmptyStateView(
                    title: 'Layanan belum tersedia',
                    description: 'Katalog layanan belum dikirim oleh backend.',
                    icon: Icons.directions_car_outlined,
                  ),
                if (_services.isNotEmpty) ...[
                  const Text(
                    'Pilih layanan transportasi',
                    style: AppTypography.titleSm,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (final service in _services) ...[
                    _buildServiceOptionTile(service),
                    if (service != _services.last)
                      const SizedBox(height: AppSpacing.sm),
                  ],
                ],
                const SizedBox(height: AppSpacing.md),
                if (_loadingAddresses) const LinearProgressIndicator(),
                _locationSearchCard(
                  inputKey: const Key('order_pickup_input'),
                  title: 'Titik jemput',
                  hintText: 'Ketik jalan, gedung, atau tempat jemput',
                  pickup: true,
                  address: _pickupAddress,
                  latitude: _pickupLat,
                  longitude: _pickupLng,
                  point: pickupPoint,
                  searchState: _pickupSearch,
                  onUseCurrentLocation: _useCurrentPickupLocation,
                  isLocating: _gettingPickupLocation,
                ),
                const SizedBox(height: AppSpacing.md),
                _locationSearchCard(
                  inputKey: const Key('order_destination_input'),
                  title: 'Tujuan',
                  hintText: 'Ketik jalan, gedung, atau tempat tujuan',
                  pickup: false,
                  address: _dropoffAddress,
                  latitude: _dropoffLat,
                  longitude: _dropoffLng,
                  point: dropoffPoint,
                  searchState: _dropoffSearch,
                ),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  child: TextField(
                    controller: _noteController,
                    enabled: !_busy,
                    maxLines: 2,
                    minLines: 1,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Catatan untuk driver (opsional)',
                      hintText: 'Misal: tunggu di lobi selatan',
                      prefixIcon: Icon(Icons.note_alt_outlined),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: Theme(
                      data: Theme.of(context)
                          .copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        title: const Text('Koordinat manual'),
                        subtitle: Text(
                          pickupPoint != null && dropoffPoint != null
                              ? 'Koordinat jemput dan tujuan siap'
                              : 'Opsional: isi angka latitude dan longitude',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.charcoalMuted,
                          ),
                        ),
                        childrenPadding: const EdgeInsets.only(
                          bottom: AppSpacing.md,
                        ),
                        children: [
                          _coordinateRow(
                            'Koordinat jemput',
                            _pickupLat,
                            _pickupLng,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _coordinateRow(
                            'Koordinat tujuan',
                            _dropoffLat,
                            _dropoffLng,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Peta perjalanan',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    StatusBadge(
                      label: _mapTarget == 'pickup'
                          ? 'Mode: Pin jemput'
                          : 'Mode: Pin tujuan',
                      icon: Icons.push_pin_outlined,
                      tone: _mapTarget == 'pickup'
                          ? StatusTone.info
                          : StatusTone.warning,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                AppCard(
                  padding: EdgeInsets.zero,
                  radius: AppRadius.xl,
                  elevated: true,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    child: Stack(
                      children: [
                        SizedBox(
                          height: 260,
                          child: FlutterMap(
                            mapController: _mapController,
                            options: MapOptions(
                              initialCenter:
                                  pickupPoint ??
                                  _lastDevicePosition ??
                                  const LatLng(-6.2088, 106.8456),
                              initialZoom: 13,
                              minZoom: 3,
                              maxZoom: 19,
                              cameraConstraint:
                                  const CameraConstraint.containLatitude(),
                              onTap: (_, point) => _setMapPoint(point),
                            ),
                            children: [
                              if (widget.showMapTiles)
                                TileLayer(
                                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                  userAgentPackageName:
                                      'id.ojekonline.pelanggan',
                                ),
                              PolylineLayer(polylines: _bookingPolylines),
                              MarkerLayer(markers: _bookingMarkers),
                              ExpandableAttributionLayer(
                                initialExpansionDuration: Duration.zero,
                                adjacentPersistentChild: const Text(
                                  '© OSM · OSRM',
                                ),
                                expandedBuilder: (context) => ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 200,
                                  ),
                                  child: const Text(
                                    '© OpenStreetMap contributors · Rute: OSRM',
                                    softWrap: true,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_estimate != null)
                          Positioned(
                            top: 12,
                            right: 12,
                            child: Builder(
                              builder: (context) {
                                final meters = num.tryParse(
                                  _estimate?['distanceMeters']?.toString() ??
                                      '',
                                );
                                if (meters == null) {
                                  return const SizedBox.shrink();
                                }
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.warmSurface,
                                    borderRadius: AppRadius.pillBorder,
                                    border: Border.all(
                                      color: AppColors.warmBorder,
                                    ),
                                  ),
                                  child: Text(
                                    '${(meters / 1000).toStringAsFixed(1)} km',
                                    style: AppTypography.monoTabular.copyWith(
                                      color: AppColors.navyPrimary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Ketik minimal 2 huruf untuk memunculkan lokasi terdekat, atau sentuh peta untuk memasang pin ${_mapTarget == 'pickup' ? 'jemput' : 'tujuan'}.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.charcoalMuted,
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  ErrorStateView(
                    title: 'Periksa pengisian pesanan',
                    message: _error!,
                  ),
                ],
                if (_estimate != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    elevated: true,
                    radius: AppRadius.xl,
                    child: Builder(
                      builder: (context) {
                        final breakdown = _estimate?['breakdown'];
                        final fare = breakdown is Map<String, Object?>
                            ? breakdown
                            : const <String, Object?>{};
                        final meters = num.tryParse(
                          _estimate?['distanceMeters']?.toString() ?? '',
                        );
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Perkiraan tarif',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium,
                                ),
                                Text(
                                  _formatRupiah(_estimate?['fare']),
                                  style: AppTypography.headlineMd.copyWith(
                                    color: AppColors.navyPrimary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: AppSpacing.lg),
                            _fareLine(
                              'Jarak rute',
                              meters == null
                                  ? '-'
                                  : '${(meters / 1000).toStringAsFixed(1)} km',
                            ),
                            _fareLine(
                              'Biaya awal',
                              _formatRupiah(fare['baseFare']),
                            ),
                            _fareLine(
                              'Jarak termasuk',
                              '${fare['includedDistanceKm'] ?? '-'} km',
                            ),
                            _fareLine(
                              'Biaya jarak tambahan',
                              _formatRupiah(fare['distanceFare']),
                            ),
                            _fareLine(
                              'Tarif minimum',
                              _formatRupiah(fare['minimumFare']),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Total dibulatkan ke atas ke kelipatan Rp500. Pembayaran saat ini tunai.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            if (_selectedService?['code'] == 'OJEK') ...[
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                'Jarak dihitung dari rute OpenStreetMap; kondisi jalan dapat membuat rute aktual berbeda.',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                if (_estimate == null)
                  AppPrimaryButton(
                    label: 'Cek estimasi tarif',
                    icon: Icons.calculate_outlined,
                    isLoading: _busy,
                    onPressed: _busy || !isAvailable ? null : _getEstimate,
                  )
                else ...[
                  AppPrimaryButton(
                    label:
                        'Pesan ${orderServiceLabel(_selectedService?['code'])} · ${_formatRupiah(_estimate?['fare'])}',
                    icon: Icons.check_circle_outline,
                    isLoading: _busy,
                    onPressed: _busy || _estimate?['fare'] == null
                        ? null
                        : _submitOrder,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppSecondaryButton(
                    label: 'Hitung ulang tarif',
                    icon: Icons.refresh,
                    onPressed: _busy || !isAvailable ? null : _getEstimate,
                  ),
                ],
                if (!isAvailable && _selectedService != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Text(
                      _selectedService?['unavailableReason']?.toString() ?? 'Pesanan belum tersedia. Periksa konfigurasi layanan pada backend.',
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildServiceOptionTile(Map<String, Object?> service) {
    final selected =
        _selectedService?['serviceId']?.toString() ==
        service['serviceId']?.toString();
    final available = service['isAvailableForNewOrders'] == true;
    final code = service['code']?.toString() ?? '';
    final name = service['name']?.toString() ?? orderServiceLabel(code);
    final subtitle = code == 'MOBIL'
        ? 'Maks. 4 penumpang'
        : '1 penumpang · Cepat & lincah';

    return AppCard(
      backgroundColor: selected ? AppColors.navySoft : AppColors.warmSurface,
      borderColor: selected ? AppColors.navyPrimary : AppColors.warmBorder,
      borderWidth: selected ? 2 : 1,
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: _busy
          ? null
          : () => setState(() {
              _selectedService = service;
              _estimate = null;
            }),
      child: Row(
        children: [
          StitchServiceGlyph(serviceCode: code),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleMd,
                      ),
                    ),
                    if (selected) ...[
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.check_circle,
                        size: 16,
                        color: AppColors.navyPrimary,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: AppTypography.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          if (selected && _estimate?['fare'] != null)
            Text(
              _formatRupiah(_estimate?['fare']),
              style: AppTypography.titleLg.copyWith(
                color: AppColors.navyPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            )
          else
            StatusBadge(
              label: available ? 'Tersedia' : 'Belum dibuka',
              icon: available ? Icons.check_circle_outline : Icons.lock_outline,
              tone: available ? StatusTone.success : StatusTone.warning,
            ),
        ],
      ),
    );
  }

  Widget _coordinateRow(
    String label,
    TextEditingController latitude,
    TextEditingController longitude,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.labelMd),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: latitude,
                onChanged: (_) => setState(() => _estimate = null),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: const InputDecoration(labelText: 'Latitude'),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: TextField(
                controller: longitude,
                onChanged: (_) => setState(() => _estimate = null),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: const InputDecoration(labelText: 'Longitude'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _locationSearchCard({
    required Key inputKey,
    required String title,
    required String hintText,
    required bool pickup,
    required TextEditingController address,
    required TextEditingController latitude,
    required TextEditingController longitude,
    required LatLng? point,
    required _PlaceSearchState searchState,
    VoidCallback? onUseCurrentLocation,
    bool isLocating = false,
  }) {
    final targetId = pickup ? 'pickup' : 'dropoff';
    final isMapTarget = _mapTarget == targetId;
    final showPanel =
        searchState.activeQuery.length >= 2 &&
        (searchState.searching ||
            searchState.hasSearched ||
            searchState.suggestions.isNotEmpty ||
            searchState.error != null);

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                pickup ? Icons.trip_origin : Icons.place_outlined,
                size: 18,
                color: pickup ? AppColors.navyPrimary : AppColors.accent,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(title, style: AppTypography.titleMd)),
              if (point != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.successBg,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Text(
                    'Titik siap',
                    style: AppTypography.labelMd.copyWith(
                      fontSize: 12,
                      color: AppColors.success,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            key: inputKey,
            controller: address,
            textInputAction: TextInputAction.search,
            onSubmitted: (value) =>
                _searchLocation(value, pickup: pickup, immediate: true),
            onChanged: (value) {
              latitude.clear();
              longitude.clear();
              _estimate = null;
              _searchLocation(value, pickup: pickup);
            },
            decoration: InputDecoration(
              labelText: 'Alamat $title',
              hintText: hintText,
              suffixIcon: searchState.searching
                  ? const Padding(
                      padding: EdgeInsets.all(14),
                      child: SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : (address.text.isNotEmpty
                        ? IconButton(
                            tooltip: 'Hapus $title',
                            onPressed: () {
                              address.clear();
                              latitude.clear();
                              longitude.clear();
                              setState(() {
                                _estimate = null;
                                searchState.reset();
                              });
                            },
                            icon: const Icon(Icons.close),
                          )
                        : null),
            ),
          ),
          if (!showPanel)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                'Ketik minimal 2 huruf untuk langsung melihat lokasi terdekat.',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.charcoalMuted,
                ),
              ),
            ),
          if (showPanel) ...[
            const SizedBox(height: AppSpacing.sm),
            _buildSuggestionsPanel(
              pickup: pickup,
              searchState: searchState,
              onRetry: () => _searchLocation(
                address.text,
                pickup: pickup,
                immediate: true,
              ),
              onDismiss: () => setState(() => searchState.reset()),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              if (onUseCurrentLocation != null)
                SizedBox(
                  height: 44,
                  child: OutlinedButton.icon(
                    key: const Key('order_use_current_location'),
                    onPressed: isLocating ? null : onUseCurrentLocation,
                    icon: isLocating
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.my_location, size: 18),
                    label: Text(isLocating ? 'Mencari lokasi' : 'Lokasi saya'),
                  ),
                ),
              AppChip(
                label: isMapTarget ? 'Pin peta aktif' : 'Pilih di peta',
                selected: isMapTarget,
                onTap: () => setState(() => _mapTarget = targetId),
              ),
            ],
          ),
          _savedAddressPicker(
            label: 'Pilih alamat ${pickup ? 'jemput' : 'tujuan'} tersimpan',
            address: address,
            latitude: latitude,
            longitude: longitude,
            pickup: pickup,
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionsPanel({
    required bool pickup,
    required _PlaceSearchState searchState,
    required VoidCallback onRetry,
    required VoidCallback onDismiss,
  }) {
    final accentColor = pickup ? AppColors.navyPrimary : AppColors.accent;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.warmSurface,
        borderRadius: AppRadius.inputBorder,
        border: Border.all(color: AppColors.warmBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x121E242B),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: AppColors.warmWell,
            padding: const EdgeInsets.only(left: AppSpacing.md, right: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    searchState.searching
                        ? 'Mencari lokasi terdekat...'
                        : 'Lokasi terdekat untuk "${searchState.activeQuery}"',
                    style: AppTypography.labelMd.copyWith(
                      fontSize: 12,
                      color: AppColors.charcoalMuted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(44, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  onPressed: onDismiss,
                  child: const Text('Tutup'),
                ),
              ],
            ),
          ),
          if (searchState.searching && searchState.suggestions.isNotEmpty)
            const LinearProgressIndicator(minHeight: 2),
          if (searchState.searching && searchState.suggestions.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      'Mencari "${searchState.activeQuery}" di sekitar Anda...',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.charcoalMuted,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else if (searchState.error != null && searchState.suggestions.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    searchState.error!,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.onErrorBg,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(44, 44),
                    ),
                    onPressed: onRetry,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            )
          else if (searchState.hasSearched && searchState.suggestions.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  const Icon(
                    Icons.search_off,
                    size: 20,
                    color: AppColors.charcoalMuted,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Lokasi "${searchState.activeQuery}" belum ditemukan. Coba kata kunci lain atau tandai di peta.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.charcoalMuted,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else ...[
            if (searchState.error != null)
              Container(
                color: AppColors.errorBg,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        searchState.error!,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.onErrorBg,
                        ),
                      ),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(44, 44),
                      ),
                      onPressed: onRetry,
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            for (var i = 0; i < searchState.suggestions.length; i++) ...[
              if (i > 0) const Divider(height: 1, color: AppColors.warmBorder),
              _suggestionTile(
                place: searchState.suggestions[i],
                accentColor: accentColor,
                onTap: () =>
                    _selectLocation(searchState.suggestions[i], pickup: pickup),
              ),
            ],
            Container(
              color: AppColors.warmWell,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: 6,
              ),
              child: Text(
                'Diurutkan dari yang terdekat · Sumber: OpenStreetMap Photon',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 11,
                  color: AppColors.charcoalMuted,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _suggestionTile({
    required Map<String, Object?> place,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    final isSaved = place['isSaved'] == true;
    final rawName = place['name']?.toString().trim() ?? '';
    final rawAddress = place['address']?.toString().trim() ?? '';
    final rawSubtitle = place['subtitle']?.toString().trim() ?? '';
    final title = rawName.isNotEmpty ? rawName : rawAddress;
    final subtitle = rawSubtitle.isNotEmpty
        ? rawSubtitle
        : (rawAddress != title ? rawAddress : '');
    final distanceLabel = _formatDistance(place['distanceMeters']);

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                isSaved ? Icons.bookmark_outline : Icons.place_outlined,
                size: 20,
                color: accentColor,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: AppTypography.titleSm.copyWith(
                        color: AppColors.charcoal,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.charcoalMuted,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              if (distanceLabel.isNotEmpty) ...[
                const SizedBox(width: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.warmWell,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Text(
                    distanceLabel,
                    style: AppTypography.monoTabular.copyWith(
                      fontSize: 12,
                      color: AppColors.charcoal,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PickupLocationException implements Exception {
  const _PickupLocationException(this.message);
  final String message;
}

class CustomerOrdersScreen extends StatefulWidget {
  const CustomerOrdersScreen({super.key, this.listOrders, this.fetchOrders});

  final OrderCatalogCall? listOrders;
  final Future<Map<String, Object?>> Function(
    Map<String, String> filters,
    int page,
  )?
  fetchOrders;

  @override
  State<CustomerOrdersScreen> createState() => _CustomerOrdersScreenState();
}

class _CustomerOrdersScreenState extends State<CustomerOrdersScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;
  List<Map<String, Object?>> _orders = const [];
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;
  String? _selectedServiceCode;
  String? _selectedStatusGroup;
  DateTimeRange? _dateRange;
  int _total = 0;
  int _page = 1;
  int _loadSequence = 0;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _tabs.dispose();
    super.dispose();
  }

  String _dateLabel(Object? value) {
    final date = DateTime.tryParse(value?.toString() ?? '')?.toLocal();
    if (date == null) return '';
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month/${date.year} · $hour:$minute';
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Map<String, String> _queryFilters() {
    final filters = <String, String>{};
    final search = _searchController.text.trim();
    if (search.isNotEmpty) filters['search'] = search;
    if (_selectedServiceCode != null) {
      filters['serviceCode'] = _selectedServiceCode!;
    }
    if (_selectedStatusGroup != null) {
      filters['statusGroup'] = _selectedStatusGroup!;
    }
    final range = _dateRange;
    if (range != null) {
      filters['from'] = DateTime(
        range.start.year,
        range.start.month,
        range.start.day,
      ).toUtc().toIso8601String();
      filters['to'] = DateTime(
        range.end.year,
        range.end.month,
        range.end.day + 1,
      ).toUtc().toIso8601String();
    }
    return filters;
  }

  Future<void> _load({bool append = false}) async {
    final requestSequence = ++_loadSequence;
    setState(() {
      if (append) {
        _loadingMore = true;
      } else {
        _loading = true;
        _error = null;
        _page = 1;
      }
    });
    try {
      final filters = _queryFilters();
      final requestedPage = append ? _page + 1 : 1;
      final response = widget.fetchOrders != null
          ? await widget.fetchOrders!(filters, requestedPage)
          : widget.listOrders != null
          ? await widget.listOrders!()
          : await ApiService.instance.orders.listOrders(
              page: requestedPage,
              limit: 50,
              search: filters['search'],
              serviceCode: filters['serviceCode'],
              statusGroup: filters['statusGroup'],
              from: filters['from'],
              to: filters['to'],
            );
      final rows = response['data'];
      final meta = response['meta'];
      final metaMap = meta is Map<String, Object?> ? meta : const {};
      if (!mounted || requestSequence != _loadSequence) return;
      setState(() {
        final loaded = rows is List
            ? rows.whereType<Map<String, Object?>>().toList()
            : const <Map<String, Object?>>[];
        _orders = append ? [..._orders, ...loaded] : loaded;
        _page = requestedPage;
        _total =
            int.tryParse(metaMap['total']?.toString() ?? '') ?? _orders.length;
        _loading = false;
        _loadingMore = false;
      });
    } on ApiException catch (error) {
      if (mounted && requestSequence == _loadSequence) {
        setState(() {
          _error = error.message;
          _loading = false;
          _loadingMore = false;
        });
      }
    } catch (_) {
      if (mounted && requestSequence == _loadSequence) {
        setState(() {
          _error = 'Riwayat pesanan tidak dapat dimuat.';
          _loading = false;
          _loadingMore = false;
        });
      }
    }
  }

  List<Map<String, Object?>> _visibleOrders(List<Map<String, Object?>> source) {
    final search = _searchController.text.trim().toLowerCase();
    return source
        .where((order) {
          final publicId = order['publicId']?.toString().toLowerCase() ?? '';
          final id = order['id']?.toString().toLowerCase() ?? '';
          if (search.isNotEmpty && !publicId.contains(search) && id != search) {
            return false;
          }
          if (_selectedServiceCode != null &&
              order['serviceCode'] != _selectedServiceCode) {
            return false;
          }
          final status = order['status']?.toString();
          final statusMatches = switch (_selectedStatusGroup) {
            'active' => const {
              'CREATED',
              'SEARCHING',
              'ACCEPTED',
              'MERCHANT_ACCEPTED',
              'PREPARING',
              'READY_FOR_PICKUP',
              'DRIVER_ASSIGNED',
              'DRIVER_EN_ROUTE',
              'DRIVER_ARRIVED',
              'PICKED_UP',
              'IN_TRANSIT',
              'IN_TRIP',
            }.contains(status),
            'completed' => status == 'COMPLETED' || status == 'DELIVERED',
            'cancelled' => status == 'CANCELLED',
            'unsuccessful' => status == 'NO_DRIVER',
            _ => true,
          };
          if (!statusMatches) return false;
          final range = _dateRange;
          if (range != null) {
            final createdAt = DateTime.tryParse(
              order['createdAt']?.toString() ?? '',
            )?.toLocal();
            if (createdAt == null ||
                createdAt.isBefore(
                  DateTime(
                    range.start.year,
                    range.start.month,
                    range.start.day,
                  ),
                ) ||
                !createdAt.isBefore(
                  DateTime(range.end.year, range.end.month, range.end.day + 1),
                )) {
              return false;
            }
          }
          return true;
        })
        .toList(growable: false);
  }

  void _searchChanged(String _) {
    _searchDebounce?.cancel();
    setState(() {});
    _searchDebounce = Timer(const Duration(milliseconds: 350), _load);
  }

  Future<void> _chooseDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year, now.month, now.day),
      initialDateRange: _dateRange,
      helpText: 'Pilih rentang tanggal pesanan',
      saveText: 'Terapkan',
    );
    if (picked == null || !mounted) return;
    setState(() => _dateRange = picked);
    _load();
  }

  void _clearFilters() {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() {
      _selectedServiceCode = null;
      _selectedStatusGroup = null;
      _dateRange = null;
    });
    _load();
  }

  Widget _buildHistoryFilters() {
    final range = _dateRange;
    final rangeLabel = range == null
        ? 'Semua tanggal'
        : '${range.start.day}/${range.start.month}/${range.start.year} – ${range.end.day}/${range.end.month}/${range.end.year}';
    final hasFilters =
        _searchController.text.trim().isNotEmpty ||
        _selectedServiceCode != null ||
        _selectedStatusGroup != null ||
        range != null;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _searchController,
            onChanged: _searchChanged,
            maxLength: 50,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              labelText: 'Cari ID pesanan',
              hintText: 'Masukkan kode pesanan',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Hapus pencarian',
                      onPressed: () {
                        _searchController.clear();
                        _searchChanged('');
                        setState(() {});
                      },
                      icon: const Icon(Icons.close),
                    ),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String?>(
                  key: ValueKey('service-$_selectedServiceCode'),
                  initialValue: _selectedServiceCode,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Layanan',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: null, child: Text('Semua')),
                    DropdownMenuItem(value: 'OJEK', child: Text('Ojek')),
                    DropdownMenuItem(value: 'MOBIL', child: Text('Mobil')),
                    DropdownMenuItem(value: 'FOOD', child: Text('Makanan')),
                    DropdownMenuItem(
                      value: 'DELIVERY',
                      child: Text('Kirim Barang'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() => _selectedServiceCode = value);
                    _load();
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: DropdownButtonFormField<String?>(
                  key: ValueKey('status-$_selectedStatusGroup'),
                  initialValue: _selectedStatusGroup,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: null, child: Text('Semua')),
                    DropdownMenuItem(value: 'active', child: Text('Berjalan')),
                    DropdownMenuItem(
                      value: 'completed',
                      child: Text('Selesai'),
                    ),
                    DropdownMenuItem(
                      value: 'cancelled',
                      child: Text('Dibatalkan'),
                    ),
                    DropdownMenuItem(
                      value: 'unsuccessful',
                      child: Text('Tanpa Driver'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() => _selectedStatusGroup = value);
                    _load();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _chooseDateRange,
                  icon: const Icon(Icons.date_range_outlined),
                  label: Text(
                    rangeLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              if (hasFilters) ...[
                const SizedBox(width: AppSpacing.xs),
                IconButton(
                  tooltip: 'Hapus semua filter',
                  onPressed: _clearFilters,
                  icon: const Icon(Icons.filter_alt_off_outlined),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '$_total pesanan ditemukan',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.charcoalMuted,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.warmBg,
    appBar: AppBar(
      backgroundColor: AppColors.warmBg,
      automaticallyImplyLeading: false,
      title: const Text('Aktivitas'),
      actions: [
        IconButton(
          tooltip: 'Muat ulang riwayat',
          onPressed: _loading ? null : _load,
          icon: const Icon(Icons.refresh),
        ),
      ],
      bottom: TabBar(
        controller: _tabs,
        labelColor: AppColors.navyPrimary,
        unselectedLabelColor: AppColors.charcoalMuted,
        indicatorColor: AppColors.navyPrimary,
        indicatorWeight: 3,
        dividerColor: AppColors.warmBorder,
        labelStyle: AppTypography.titleSm,
        tabs: const [
          Tab(text: 'Pesanan'),
          Tab(text: 'Transaksi'),
        ],
      ),
    ),
    bottomNavigationBar: CustomerBottomNav(
      currentRoute: CustomerRoutes.activity,
      onSelectRoute: (route) => context.go(route),
    ),
    body: StitchCanvasBackground(
      child: AnimatedBuilder(
        animation: _tabs,
        builder: (context, _) {
          final isTransactionTab = _tabs.index == 1;
          final items = isTransactionTab
              ? _orders
                    .where(
                      (order) =>
                          order['amount'] != null ||
                          order['paymentStatus'] != null,
                    )
                    .toList(growable: false)
              : _visibleOrders(_orders);
          final hasHistoryFilters =
              !isTransactionTab && _queryFilters().isNotEmpty;

          return RefreshIndicator(
            color: AppColors.navyPrimary,
            onRefresh: _load,
            child: _loading
                ? ListView(
                    padding: const EdgeInsets.all(AppSpacing.pageMargin),
                    children: const [
                      LoadingStateView(message: 'Memuat riwayat pesanan...'),
                    ],
                  )
                : _error != null
                ? ListView(
                    padding: const EdgeInsets.all(AppSpacing.pageMargin),
                    children: [
                      ErrorStateView(
                        title: 'Riwayat belum termuat',
                        message: _error!,
                        onRetry: _load,
                      ),
                    ],
                  )
                : items.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(AppSpacing.pageMargin),
                    children: [
                      if (!isTransactionTab) ...[
                        _buildHistoryFilters(),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      EmptyStateView(
                        title: isTransactionTab
                            ? 'Belum ada transaksi'
                            : _orders.isEmpty && !hasHistoryFilters
                            ? 'Belum ada pesanan'
                            : 'Pesanan tidak ditemukan',
                        description: isTransactionTab
                            ? 'Transaksi pembayaran pesanan yang sudah memiliki nominal akan tampil di sini.'
                            : _orders.isEmpty && !hasHistoryFilters
                            ? 'Pesanan dari akun ini akan tampil di sini.'
                            : 'Coba ubah pencarian atau filter yang dipilih.',
                        icon: isTransactionTab
                            ? Icons.payments_outlined
                            : Icons.receipt_long_outlined,
                        actionLabel: !isTransactionTab && hasHistoryFilters
                            ? 'Hapus Filter'
                            : 'Pesan Ojek atau Mobil',
                        onAction: !isTransactionTab && hasHistoryFilters
                            ? _clearFilters
                            : () =>
                                  context.push(CustomerRoutes.rideDestination),
                      ),
                    ],
                  )
                : ListView(
                    padding: const EdgeInsets.all(AppSpacing.pageMargin),
                    children: [
                      if (!isTransactionTab) ...[
                        _buildHistoryFilters(),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      for (final order in items) ...[
                        isTransactionTab
                            ? _buildTransactionCard(context, order)
                            : _buildOrderHistoryCard(context, order),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      if (!isTransactionTab && _orders.length < _total)
                        Center(
                          child: TextButton.icon(
                            onPressed: _loadingMore
                                ? null
                                : () => _load(append: true),
                            icon: _loadingMore
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.expand_more),
                            label: Text(
                              _loadingMore
                                  ? 'Memuat...'
                                  : 'Muat pesanan lainnya',
                            ),
                          ),
                        ),
                    ],
                  ),
          );
        },
      ),
    ),
  );

  Widget _buildOrderHistoryCard(
    BuildContext context,
    Map<String, Object?> order,
  ) {
    final createdLabel = _dateLabel(order['createdAt']);
    final amountText = formatOrderRupiah(order['amount'], fallback: '');
    final driverName = order['driverName']?.toString();
    final subtitleParts = <String>[
      if (driverName != null && driverName.isNotEmpty) driverName,
      'Tunai',
    ];

    return AppCard(
      onTap: () => context.push('${CustomerRoutes.activity}/${order['id']}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              StatusBadge(
                label: orderStatusLabel(order['status']),
                icon: Icons.circle_outlined,
                tone: orderStatusTone(order['status']),
              ),
              if (createdLabel.isNotEmpty)
                Text(
                  createdLabel,
                  style: AppTypography.monoTabular.copyWith(
                    fontSize: 12,
                    color: AppColors.charcoalMuted,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${order['publicId'] ?? 'Pesanan'} · ${orderServiceLabel(order['serviceCode'])}',
                      style: AppTypography.titleMd,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitleParts.join(' · '),
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
              ),
              if (amountText.isNotEmpty)
                Text(
                  amountText,
                  style: AppTypography.titleMd.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const Divider(height: 1, color: AppColors.warmBorder),
          const SizedBox(height: AppSpacing.sm),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Lihat detail & status', style: AppTypography.bodySmall),
              Icon(Icons.chevron_right, size: 18, color: AppColors.navyPrimary),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionCard(
    BuildContext context,
    Map<String, Object?> order,
  ) {
    final amountText = formatOrderRupiah(order['amount'], fallback: 'Rp 0');
    final paymentStatus = switch (order['paymentStatus']?.toString()) {
      'PAID' => 'Berhasil',
      'PENDING' => 'Menunggu',
      'FAILED' => 'Gagal',
      'CANCELLED' => 'Dibatalkan',
      _ => 'Tercatat',
    };
    return AppCard(
      onTap: () => context.push('${CustomerRoutes.activity}/${order['id']}'),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.navySoft,
              borderRadius: BorderRadius.all(Radius.circular(AppRadius.sm)),
            ),
            child: const Icon(
              Icons.payments_outlined,
              size: 20,
              color: AppColors.navyPrimary,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tunai · ${orderServiceLabel(order['serviceCode'])}',
                  style: AppTypography.titleMd,
                ),
                const SizedBox(height: 2),
                Text(
                  '${order['publicId'] ?? 'ORD'} · $paymentStatus',
                  style: AppTypography.monoTabular.copyWith(
                    fontSize: 12,
                    color: AppColors.charcoalMuted,
                  ),
                ),
              ],
            ),
          ),
          Text(
            amountText,
            style: AppTypography.titleMd.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

typedef OrderMessagesFetchCall = Future<Map<String, Object?>> Function(
  String orderId,
);
typedef OrderMessageSendCall = Future<Map<String, Object?>> Function({
  required String orderId,
  required String body,
});
typedef OrderCancelCall = Future<Map<String, Object?>> Function({
  required String orderId,
  required String reason,
  int version,
});

class CustomerOrderDetailScreen extends StatefulWidget {
  const CustomerOrderDetailScreen({
    super.key,
    required this.orderId,
    this.screenTitle = 'Detail Pesanan',
    this.getOrder,
    this.getTracking,
    this.listMessages,
    this.sendMessage,
  });

  final String orderId;
  final String screenTitle;
  final Future<Map<String, Object?>> Function(String orderId)? getOrder;
  final Future<Map<String, Object?>> Function(String orderId)? getTracking;
  final OrderMessagesFetchCall? listMessages;
  final OrderMessageSendCall? sendMessage;

  @override
  State<CustomerOrderDetailScreen> createState() =>
      _CustomerOrderDetailScreenState();
}

class _CustomerOrderDetailScreenState extends State<CustomerOrderDetailScreen> {
  Timer? _pollTimer;
  bool _loading = true;
  String? _error;
  Map<String, Object?>? _order;
  LatLng? _driverPosition;
  int? _etaDurationSeconds;
  String? _trackingRouteProvider;
  String? _trackingRoutePolyline;

  bool _chatOpen = false;
  bool _loadingMessages = false;
  bool _sendingMessage = false;
  String? _chatError;
  List<Map<String, Object?>> _messages = const [];
  final TextEditingController _chatController = TextEditingController();

  bool _shareOpen = false;
  bool _sosOpen = false;
  bool _sosSending = false;
  DateTime? _sosSentAt;

  @override
  void initState() {
    super.initState();
    _load();
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _load(silent: true);
      _loadTracking();
      if (_chatOpen) _loadMessages(silent: true);
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _chatController.dispose();
    super.dispose();
  }

  bool _isFinalStatus(Object? status) {
    final value = status?.toString();
    return value == 'COMPLETED' ||
        value == 'DELIVERED' ||
        value == 'CANCELLED' ||
        value == 'FAILED';
  }

  bool _isCancellableStatus(Object? status) {
    final value = status?.toString();
    return value == 'CREATED' ||
        value == 'SEARCHING' ||
        value == 'ACCEPTED' ||
        value == 'DRIVER_EN_ROUTE' ||
        value == 'DRIVER_ARRIVED';
  }

  bool _isActiveRideStatus(Object? status) {
    final value = status?.toString();
    return value == 'CREATED' ||
        value == 'SEARCHING' ||
        value == 'ACCEPTED' ||
        value == 'DRIVER_EN_ROUTE' ||
        value == 'DRIVER_ARRIVED' ||
        value == 'MERCHANT_ACCEPTED' ||
        value == 'PREPARING' ||
        value == 'READY_FOR_PICKUP' ||
        value == 'DRIVER_ASSIGNED' ||
        value == 'PICKED_UP' ||
        value == 'IN_TRANSIT' ||
        value == 'IN_TRIP';
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final fetchOrder = widget.getOrder ?? ApiService.instance.orders.getOrder;
      final response = await fetchOrder(widget.orderId);
      if (mounted) {
        setState(() {
          _order = response;
          _loading = false;
          _error = null;
        });
        if (_isFinalStatus(response['status'])) {
          _pollTimer?.cancel();
        }
        await _loadTracking();
      }
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Detail pesanan tidak dapat dimuat.';
          _loading = false;
        });
      }
    }
  }

  Future<void> _loadTracking() async {
    final order = _order;
    final driverId = order?['driverId']?.toString();
    final status = order?['status']?.toString();
    if (driverId == null ||
        driverId.isEmpty ||
        status == 'COMPLETED' ||
        status == 'DELIVERED' ||
        status == 'CANCELLED' ||
        status == 'NO_DRIVER' ||
        status == 'FAILED') {
      if (_driverPosition != null && mounted) {
        setState(() => _driverPosition = null);
      }
      return;
    }
    try {
      final fetchTracking =
          widget.getTracking ?? ApiService.instance.orders.getTracking;
      final response = await fetchTracking(widget.orderId);
      final point = response['latitude'] != null ? response : response['data'];
      final tracking = point is Map<String, Object?> ? point : null;
      final route = tracking?['route'];
      final latitude = point is Map<String, Object?>
          ? num.tryParse(point['latitude']?.toString() ?? '')?.toDouble()
          : null;
      final longitude = point is Map<String, Object?>
          ? num.tryParse(point['longitude']?.toString() ?? '')?.toDouble()
          : null;
      if (mounted) {
        setState(() {
          _driverPosition =
              latitude == null ||
                  longitude == null ||
                  !_isValidMapCoordinate(latitude, longitude)
              ? null
              : LatLng(latitude, longitude);
          _etaDurationSeconds = route is Map<String, Object?>
              ? int.tryParse(route['durationSeconds']?.toString() ?? '')
              : null;
          _trackingRouteProvider = route is Map<String, Object?>
              ? route['routeProvider']?.toString()
              : null;
          _trackingRoutePolyline = route is Map<String, Object?>
              ? route['encodedPolyline']?.toString()
              : null;
        });
      }
    } catch (_) {
      // Keep order details visible when a driver has not sent a fresh location.
    }
  }

  Future<void> _loadMessages({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loadingMessages = true;
        _chatError = null;
      });
    }
    try {
      final fetch =
          widget.listMessages ?? ApiService.instance.orders.listMessages;
      final response = await fetch(widget.orderId);
      final rows = response['data'];
      if (!mounted) return;
      setState(() {
        _messages = rows is List
            ? rows.whereType<Map<String, Object?>>().toList(growable: false)
            : const [];
        _loadingMessages = false;
        _chatError = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _chatError = error.message;
        _loadingMessages = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _chatError = 'Pesan belum dapat dimuat.';
        _loadingMessages = false;
      });
    }
  }

  Future<void> _sendMessage() async {
    final text = _chatController.text.trim();
    if (text.isEmpty || _sendingMessage) return;
    setState(() {
      _sendingMessage = true;
      _chatError = null;
    });
    try {
      final send = widget.sendMessage ?? ApiService.instance.orders.sendMessage;
      await send(orderId: widget.orderId, body: text);
      if (!mounted) return;
      _chatController.clear();
      await _loadMessages(silent: true);
    } on ApiException catch (error) {
      if (mounted) setState(() => _chatError = error.message);
    } catch (_) {
      if (mounted) {
        setState(() => _chatError = 'Pesan gagal dikirim. Coba lagi.');
      }
    } finally {
      if (mounted) setState(() => _sendingMessage = false);
    }
  }

  String _etaLabel() {
    final status = _order?['status']?.toString();
    if (status == 'DRIVER_ARRIVED') return 'Driver sudah tiba di titik jemput';
    if (status == 'DELIVERED') return 'Pesanan sudah diterima';
    if (status == 'COMPLETED') return 'Tiba di tujuan';
    if (status == 'CANCELLED' || status == 'FAILED') return 'Pesanan selesai';

    if (_etaDurationSeconds != null && _etaDurationSeconds! > 0) {
      final mins = (_etaDurationSeconds! / 60).round().clamp(1, 180);
      final simulation = _trackingRouteProvider == 'osrm' ? '' : ' (simulasi)';
      return 'ETA +/- $mins mnt$simulation';
    }
    return _driverPosition != null
        ? 'Lokasi GPS aktif - ETA rute belum tersedia'
        : 'Menunggu lokasi Driver';
  }

  Future<void> _showCallDriverSheet() async {
    final driverName =
        _order?['driverName']?.toString().trim().isNotEmpty == true
        ? _order!['driverName'].toString()
        : 'Driver';
    final driverPhone = _order?['driverPhone']?.toString().trim();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.warmSurface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetBorder),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Hubungi $driverName', style: AppTypography.headlineSm),
              const SizedBox(height: AppSpacing.xs),
              Text(
                driverPhone != null && driverPhone.isNotEmpty
                    ? 'Nomor telepon Driver: $driverPhone'
                    : 'Nomor telepon langsung tidak ditampilkan untuk menjaga privasi. Gunakan Chat teks dalam aplikasi untuk menghubungi Driver.',
                style: AppTypography.bodyMd.copyWith(
                  color: AppColors.charcoalMuted,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (driverPhone != null && driverPhone.isNotEmpty)
                AppPrimaryButton(
                  label: 'Salin Nomor Telepon',
                  icon: Icons.copy,
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: driverPhone));
                    if (!sheetContext.mounted) return;
                    Navigator.of(sheetContext).pop();
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Nomor telepon Driver disalin.'),
                      ),
                    );
                  },
                )
              else
                AppPrimaryButton(
                  label: 'Buka Chat dengan Driver',
                  icon: Icons.chat_outlined,
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    if (!_chatOpen) {
                      setState(() => _chatOpen = true);
                      _loadMessages();
                    }
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _copyTripShareSummary() async {
    final publicId = _order?['publicId']?.toString() ?? widget.orderId;
    final driver = _order?['driverName']?.toString() ?? 'Driver';
    final status = orderStatusLabel(_order?['status']);
    final pickup = _pointLabel(_order?['pickup']);
    final dropoff = _pointLabel(_order?['dropoff']);
    final liveCoord = _driverPosition == null
        ? 'Belum ada koordinat langsung'
        : '${_driverPosition!.latitude.toStringAsFixed(5)}, ${_driverPosition!.longitude.toStringAsFixed(5)}';
    final summary =
        'Lacak Perjalanan OJEK ONLINE ($publicId)\n'
        'Status: $status · ${_etaLabel()}\n'
        'Driver: $driver\n'
        'Jemput: $pickup\n'
        'Tujuan: $dropoff\n'
        'Posisi terkini: $liveCoord';
    await Clipboard.setData(ClipboardData(text: summary));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Info berbagi lokasi perjalanan disalin ke papan klip.'),
      ),
    );
  }

  Future<void> _confirmSosAlert() async {
    final session = CustomerSessionScope.maybeOf(context);
    if (session?.hasBackendSession != true) {
      setState(() {
        _sosSentAt = DateTime.now();
        _sosOpen = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('SOS hanya dicatat lokal pada mode demo.'),
        ),
      );
      return;
    }
    setState(() => _sosSending = true);
    try {
      Position? position;
      try {
        position = await Geolocator.getLastKnownPosition();
      } catch (_) {
        position = null;
      }
      final result = await ApiService.instance.orders.createSosEvent(
        orderId: widget.orderId,
        latitude: position?.latitude,
        longitude: position?.longitude,
      );
      if (!mounted) return;
      setState(() {
        _sosSentAt = DateTime.now();
        _sosOpen = true;
      });
      final adminCount =
          int.tryParse(result['adminNotificationsCreated']?.toString() ?? '') ??
          0;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            adminCount > 0
                ? 'SOS tercatat; notifikasi masuk ke inbox Admin. Kanal darurat belum dikonfigurasi.'
                : 'SOS tercatat, tetapi belum ada akun Admin aktif yang menerima notifikasi.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('SOS gagal dicatat: $error')));
    } finally {
      if (mounted) setState(() => _sosSending = false);
    }
  }

  LatLng? _orderPoint(Object? value) {
    if (value is! Map<String, Object?>) return null;
    final latitude = num.tryParse(value['latitude']?.toString() ?? '')
        ?.toDouble();
    final longitude = num.tryParse(value['longitude']?.toString() ?? '')
        ?.toDouble();
    if (latitude == null ||
        longitude == null ||
        !_isValidMapCoordinate(latitude, longitude)) {
      return null;
    }
    return LatLng(latitude, longitude);
  }

  Widget _trackingMap() {
    final pickup = _orderPoint(_order?['pickup']);
    final dropoff = _orderPoint(_order?['dropoff']);
    if (pickup == null || dropoff == null) return const SizedBox.shrink();

    final markers = <Marker>[
      Marker(
        point: pickup,
        child: const Icon(
          Icons.location_on,
          color: AppColors.accentBright,
          size: 38,
        ),
      ),
      Marker(
        point: dropoff,
        child: const Icon(
          Icons.location_on,
          color: AppColors.navyPrimary,
          size: 38,
        ),
      ),
      if (_driverPosition case final driver?)
        Marker(
          point: driver,
          child: const Icon(
            Icons.directions_car,
            color: AppColors.info,
            size: 34,
          ),
        ),
    ];
    final snapshot = _order?['fareSnapshot'];
    final encoded = snapshot is Map<String, Object?>
        ? snapshot['encodedPolyline']?.toString()
        : null;
    final liveRoute = _trackingRoutePolyline;
    final displayRoute = liveRoute?.isNotEmpty == true ? liveRoute : encoded;
    final polylines = <Polyline>[];
    if (displayRoute != null && displayRoute.isNotEmpty) {
      try {
        polylines.add(
          Polyline(
            points: decodeRoutePolyline(displayRoute),
            color: AppColors.navyPrimary,
            strokeWidth: 6,
          ),
        );
      } on FormatException {
        // Markers remain usable if a route snapshot is malformed.
      }
    }
    return AppCard(
      padding: EdgeInsets.zero,
      radius: AppRadius.xl,
      elevated: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                SizedBox(
                  height: 260,
                  child: FlutterMap(
                    options: MapOptions(
                      initialCenter: _driverPosition ?? pickup,
                      initialZoom: 14,
                      minZoom: 3,
                      maxZoom: 19,
                      cameraConstraint:
                          const CameraConstraint.containLatitude(),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'id.ojekonline.pelanggan',
                      ),
                      PolylineLayer(polylines: polylines),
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
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warmSurface,
                      borderRadius: AppRadius.pillBorder,
                      border: Border.all(color: AppColors.warmBorder),
                    ),
                    child: Text(
                      _etaLabel(),
                      style: AppTypography.labelMd.copyWith(
                        color: AppColors.navyPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(
                _driverPosition == null
                    ? 'Menunggu lokasi terbaru dari driver.'
                    : 'Posisi driver dan ETA diperbarui otomatis setiap 5 detik.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDriverAndSafetySection() {
    final status = _order?['status']?.toString();
    if (!_isActiveRideStatus(status)) return const SizedBox.shrink();

    final driverName = _order?['driverName']?.toString().trim();
    final hasDriver = driverName != null && driverName.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: AppColors.navyPrimary,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      hasDriver
                          ? driverName
                                .split(RegExp(r'\s+'))
                                .where((p) => p.isNotEmpty)
                                .take(2)
                                .map((p) => p[0].toUpperCase())
                                .join()
                          : 'DR',
                      style: AppTypography.titleSm.copyWith(
                        color: AppColors.onPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hasDriver ? driverName : 'Mencari Driver Terdekat',
                          style: AppTypography.titleMd,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _etaLabel(),
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.info,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (hasDriver)
                    AppIconButton(
                      key: const Key('order_call_driver'),
                      icon: Icons.call_outlined,
                      semanticLabel: 'Telepon Driver',
                      onPressed: _showCallDriverSheet,
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  _trackingActionButton(
                    key: const Key('order_chat_toggle'),
                    icon: Icons.chat_bubble_outline,
                    label: 'Chat',
                    active: _chatOpen,
                    onTap: () {
                      setState(() => _chatOpen = !_chatOpen);
                      if (_chatOpen) _loadMessages();
                    },
                  ),
                  _trackingActionButton(
                    key: const Key('order_share_trip'),
                    icon: Icons.share_location_outlined,
                    label: 'Bagikan',
                    active: _shareOpen,
                    onTap: () => setState(() => _shareOpen = !_shareOpen),
                  ),
                  _trackingActionButton(
                    key: const Key('order_sos_button'),
                    icon: Icons.sos_outlined,
                    label: 'SOS',
                    active: _sosOpen,
                    danger: true,
                    onTap: () => setState(() => _sosOpen = !_sosOpen),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (_chatOpen) ...[
          const SizedBox(height: AppSpacing.sm),
          _buildChatPanel(),
        ],
        if (_shareOpen) ...[
          const SizedBox(height: AppSpacing.sm),
          _buildShareTripPanel(),
        ],
        if (_sosOpen) ...[
          const SizedBox(height: AppSpacing.sm),
          _buildSosPanel(),
        ],
      ],
    );
  }

  Widget _trackingActionButton({
    required Key key,
    required IconData icon,
    required String label,
    required bool active,
    required VoidCallback onTap,
    bool danger = false,
  }) {
    final fg = danger
        ? AppColors.error
        : (active ? AppColors.onPrimary : AppColors.navyPrimary);
    final bg = danger
        ? (active ? AppColors.errorBg : AppColors.warmSurface)
        : (active ? AppColors.navyPrimary : AppColors.navySoft);
    return Material(
      key: key,
      color: bg,
      borderRadius: AppRadius.pillBorder,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.pillBorder,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: AppRadius.pillBorder,
            border: Border.all(
              color: danger
                  ? AppColors.error.withValues(alpha: 0.45)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: fg),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTypography.labelMd.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChatPanel() {
    final driverName = _order?['driverName']?.toString() ?? 'Driver';
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Chat Teks · $driverName',
                  style: AppTypography.titleSm,
                ),
              ),
              IconButton(
                tooltip: 'Muat ulang pesan',
                onPressed: _loadingMessages ? null : _loadMessages,
                icon: const Icon(Icons.refresh, size: 18),
              ),
            ],
          ),
          if (_loadingMessages) const LinearProgressIndicator(minHeight: 2),
          if (_chatError != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              _chatError!,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.onErrorBg,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          if (_messages.isEmpty && !_loadingMessages)
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: const BoxDecoration(
                color: AppColors.warmWell,
                borderRadius: AppRadius.cardBorder,
              ),
              child: Text(
                'Belum ada pesan. Kirim pesan singkat untuk koordinasi penjemputan.',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.charcoalMuted,
                ),
              ),
            )
          else
            for (final msg in _messages) ...[
              Builder(
                builder: (context) {
                  final isCustomer = msg['senderRole'] == 'customer';
                  return Align(
                    alignment: isCustomer
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isCustomer
                            ? AppColors.navyPrimary
                            : AppColors.warmWell,
                        borderRadius: AppRadius.cardBorder,
                      ),
                      child: Text(
                        msg['body']?.toString() ?? '',
                        style: AppTypography.bodySmall.copyWith(
                          color: isCustomer
                              ? AppColors.onPrimary
                              : AppColors.charcoal,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('order_chat_input'),
                  controller: _chatController,
                  enabled: !_sendingMessage,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _sendMessage(),
                  decoration: const InputDecoration(
                    hintText: 'Ketik pesan teks...',
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              FilledButton(
                key: const Key('order_chat_send'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(72, 48),
                  backgroundColor: AppColors.navyPrimary,
                ),
                onPressed: _sendingMessage ? null : _sendMessage,
                child: _sendingMessage
                    ? const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.onPrimary,
                        ),
                      )
                    : const Text('Kirim'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildShareTripPanel() {
    return AppCard(
      backgroundColor: AppColors.infoBg,
      borderColor: AppColors.info.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Berbagi Lokasi Aktif', style: AppTypography.titleSm),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Tautan sementara hanya dapat dilihat oleh kontak tepercaya yang Anda pilih selama perjalanan berlangsung.',
            style: AppTypography.bodySmall.copyWith(color: AppColors.info),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppSecondaryButton(
            key: const Key('order_share_copy_button'),
            label: 'Salin Ringkasan & Lokasi Perjalanan',
            icon: Icons.copy_all_outlined,
            onPressed: _copyTripShareSummary,
          ),
        ],
      ),
    );
  }

  Widget _buildSosPanel() {
    return AppCard(
      backgroundColor: AppColors.errorBg,
      borderColor: AppColors.error,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Pusat Keamanan & SOS Dasar',
            style: AppTypography.titleSm.copyWith(color: AppColors.onErrorBg),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Peringatan dicatat pada sistem. Kanal respons manusia dan layanan darurat eksternal belum dikonfigurasi.',
            style: AppTypography.bodySmall.copyWith(color: AppColors.onErrorBg),
          ),
          if (_sosSentAt != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Peringatan SOS dicatat pada ${_dateLabel(_sosSentAt!.toIso8601String())}.',
              style: AppTypography.labelMd.copyWith(color: AppColors.onErrorBg),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              ElevatedButton.icon(
                key: const Key('order_sos_confirm'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: AppColors.onPrimary,
                  minimumSize: const Size(160, 44),
                ),
                onPressed: _sosSending ? null : _confirmSosAlert,
                icon: const Icon(Icons.emergency_outlined, size: 18),
                label: Text(
                  _sosSending ? 'Mencatat…' : 'Konfirmasi Kirim SOS',
                ),
              ),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(120, 44),
                  foregroundColor: AppColors.onErrorBg,
                  side: const BorderSide(color: AppColors.error),
                ),
                onPressed: () => context.push(CustomerRoutes.help),
                child: const Text('Buka Bantuan'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _dateLabel(Object? value) {
    final date = DateTime.tryParse(value?.toString() ?? '')?.toLocal();
    if (date == null) return 'Belum tersedia';
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month/${date.year} pukul $hour:$minute';
  }

  String _amountLabel(Object? value) =>
      formatOrderRupiah(value, fallback: 'Belum ditetapkan');

  String _paymentMethodLabel(Object? value) => switch (value?.toString()) {
    'CASH' || null || '' => 'Tunai',
    'QRIS' => 'QRIS simulasi',
    'EWALLET' => 'E-Wallet simulasi',
    'MIDTRANS' => 'QRIS (Midtrans sandbox)',
    final method => method,
  };

  String _paymentStatusLabel(Object? value) => switch (value?.toString()) {
    'PENDING' => 'Menunggu pembayaran',
    'PAID' => 'Lunas',
    'FAILED' => 'Gagal',
    'CANCELLED' => 'Dibatalkan',
    null || '' => 'Belum tersedia',
    final status => status,
  };

  Widget _detailRow(String label, String value, {IconData? icon}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18),
          const SizedBox(width: AppSpacing.sm),
        ],
        SizedBox(
          width: 104,
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(value)),
      ],
    ),
  );

  Widget _historyTimeline(Object? value) {
    final history = value is List
        ? value.whereType<Map<String, Object?>>().toList()
        : const <Map<String, Object?>>[];
    if (history.isEmpty) return const Text('Riwayat status belum tersedia.');
    return Column(
      children: history.map((entry) {
        final actor = switch (entry['actorRole']?.toString()) {
          'customer' => 'Pelanggan',
          'driver' => 'Driver',
          'admin' => 'Admin',
          _ => 'Sistem',
        };
        final note = entry['note']?.toString();
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(top: 5),
                decoration: const BoxDecoration(
                  color: AppColors.navyPrimary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      orderStatusLabel(entry['toStatus']),
                      style: AppTypography.titleSm,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_dateLabel(entry['createdAt'])} · $actor${note == null || note.isEmpty ? '' : ' · $note'}',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.charcoalMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.warmBg,
    appBar: AppBar(
      backgroundColor: AppColors.warmBg,
      leading: const AppBackButton(
        fallbackRoute: CustomerRoutes.activity,
        circular: true,
      ),
      title: Text(widget.screenTitle),
      actions: [
        IconButton(
          tooltip: 'Bantuan',
          onPressed: () => context.push(CustomerRoutes.help),
          icon: const Icon(Icons.support_agent_outlined),
        ),
        IconButton(
          tooltip: 'Muat ulang status',
          onPressed: _loading ? null : _load,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: StitchCanvasBackground(
      child: RefreshIndicator(
        color: AppColors.navyPrimary,
        onRefresh: _load,
        child: _loading && _order == null
            ? ListView(
                padding: const EdgeInsets.all(AppSpacing.pageMargin),
                children: const [
                  LoadingStateView(
                    message: 'Memuat detail dan status pesanan...',
                  ),
                ],
              )
            : _error != null && _order == null
            ? ListView(
                padding: const EdgeInsets.all(AppSpacing.pageMargin),
                children: [
                  ErrorStateView(
                    title: 'Detail pesanan belum termuat',
                    message: _error!,
                    onRetry: _load,
                  ),
                ],
              )
            : ListView(
                padding: const EdgeInsets.all(AppSpacing.pageMargin),
                children: [
                  if (_loading) const LinearProgressIndicator(),
                  if (_error != null) ...[
                    ErrorStateView(
                      title: 'Pembaruan gagal',
                      message: _error!,
                      onRetry: _load,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _order?['publicId']?.toString() ?? 'Pesanan',
                              style: AppTypography.monoTabular.copyWith(
                                color: AppColors.charcoalMuted,
                                fontSize: 12,
                              ),
                            ),
                            StatusBadge(
                              label: orderStatusLabel(_order?['status']),
                              icon: Icons.circle_outlined,
                              tone: orderStatusTone(_order?['status']),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Layanan ${orderServiceLabel(_order?['serviceCode'])}',
                              style: AppTypography.titleMd,
                            ),
                            Text(
                              _amountLabel(_order?['amount']),
                              style: AppTypography.titleLg.copyWith(
                                color: AppColors.navyPrimary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _trackingMap(),
                  if (_isActiveRideStatus(_order?['status'])) ...[
                    const SizedBox(height: AppSpacing.md),
                    _buildDriverAndSafetySection(),
                  ],
                  if (_order?['status'] == 'COMPLETED') ...[
                    const SizedBox(height: AppSpacing.md),
                    AppPrimaryButton(
                      key: const Key('order_completed_summary_button'),
                      label: 'Buka Ringkasan Perjalanan Selesai',
                      icon: Icons.check_circle_outline,
                      onPressed: () =>
                          context.push('/ride/completed/${widget.orderId}'),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Rute Perjalanan',
                          style: AppTypography.titleSm,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 4),
                              child: StitchRouteDots(height: 58),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Titik Jemput',
                                    style: AppTypography.labelMd,
                                  ),
                                  Text(
                                    _pointLabel(_order?['pickup']),
                                    style: AppTypography.bodyMd,
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  const Text(
                                    'Tujuan',
                                    style: AppTypography.labelMd,
                                  ),
                                  Text(
                                    _pointLabel(_order?['dropoff']),
                                    style: AppTypography.bodyMd,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Detail & Pembayaran',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _detailRow('Dibuat', _dateLabel(_order?['createdAt'])),
                        if ((_order?['driverName']?.toString() ?? '')
                            .isNotEmpty)
                          _detailRow(
                            'Driver',
                            _order!['driverName'].toString(),
                          ),
                        _detailRow(
                          'Pembayaran',
                          _paymentMethodLabel(_order?['paymentMethod']),
                        ),
                        _detailRow(
                          'Status bayar',
                          _paymentStatusLabel(_order?['paymentStatus']),
                        ),
                        if (_order?['amount'] == null)
                          const Padding(
                            padding: EdgeInsets.only(top: AppSpacing.xs),
                            child: Text(
                              'Nominal akan tampil setelah tarif disetujui.',
                            ),
                          ),
                        if ((_order?['note']?.toString() ?? '').isNotEmpty)
                          _detailRow('Catatan', _order!['note'].toString()),
                        const Divider(height: AppSpacing.lg),
                        Text(
                          'Riwayat status',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _historyTimeline(_order?['history']),
                        if (_order?['status'] != 'COMPLETED' &&
                            _order?['status'] != 'CANCELLED' &&
                            _order?['status'] != 'FAILED')
                          const Text(
                            'Status diperbarui otomatis setiap beberapa detik.',
                          ),
                      ],
                    ),
                  ),
                  if (_isCancellableStatus(_order?['status'])) ...[
                    const SizedBox(height: AppSpacing.md),
                    OutlinedButton.icon(
                      key: const Key('order_cancel_button'),
                      onPressed: () =>
                          context.push('/ride/cancel/${widget.orderId}'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        backgroundColor: AppColors.warmSurface,
                        side: const BorderSide(color: AppColors.error),
                        minimumSize: const Size(double.infinity, 48),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadius.pillBorder,
                        ),
                      ),
                      icon: const Icon(Icons.cancel_outlined),
                      label: const Text('Batalkan Pesanan'),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    onTap: () => context.push(CustomerRoutes.help),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.support_agent,
                          size: 20,
                          color: AppColors.navyPrimary,
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Bantuan & Laporkan Masalah Pesanan Ini',
                            style: AppTypography.titleSm,
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          color: AppColors.charcoalMuted,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    ),
  );

  String _pointLabel(Object? point) {
    if (point is Map<String, Object?>) {
      final address = point['address']?.toString().trim();
      if (address != null && address.isNotEmpty) return address;
    }
    return _coordinateLabel(point);
  }

  String _coordinateLabel(Object? point) {
    if (point is! Map<String, Object?>) return 'Belum tersedia';
    final latitude = point['latitude'];
    final longitude = point['longitude'];
    if (latitude == null || longitude == null) return 'Belum tersedia';
    return '$latitude, $longitude';
  }
}

/// Dedicated Perjalanan Selesai screen matching Stitch node_17927066051889345678.
class CustomerRideCompletedScreen extends StatefulWidget {
  const CustomerRideCompletedScreen({
    super.key,
    required this.orderId,
    this.getOrder,
  });

  final String orderId;
  final Future<Map<String, Object?>> Function(String orderId)? getOrder;

  @override
  State<CustomerRideCompletedScreen> createState() =>
      _CustomerRideCompletedScreenState();
}

class _CustomerRideCompletedScreenState
    extends State<CustomerRideCompletedScreen> {
  bool _loading = true;
  String? _error;
  Map<String, Object?>? _order;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final fetchOrder = widget.getOrder ?? ApiService.instance.orders.getOrder;
      final response = await fetchOrder(widget.orderId);
      if (!mounted) return;
      setState(() {
        _order = response;
        _loading = false;
      });
      PaymentScope.of(context).refreshBackendPayment(widget.orderId);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Ringkasan perjalanan selesai belum dapat dimuat.';
        _loading = false;
      });
    }
  }

  String _pointText(Object? point) {
    if (point is Map<String, Object?>) {
      final addr = point['address']?.toString().trim();
      if (addr != null && addr.isNotEmpty) return addr;
      if (point['latitude'] != null && point['longitude'] != null) {
        return '${point['latitude']}, ${point['longitude']}';
      }
    }
    return 'Titik perjalanan';
  }

  @override
  Widget build(BuildContext context) {
    final amount = num.tryParse(_order?['amount']?.toString() ?? '')?.round();
    final paymentStatus = _order?['paymentStatus']?.toString() ?? 'PENDING';
    final backendPayment = PaymentScope.of(context)
        .backendPaymentFor(widget.orderId);
    final paymentLoading = PaymentScope.of(context)
        .isBackendPaymentLoading(widget.orderId);
    final paymentError = PaymentScope.of(context)
        .backendPaymentError(widget.orderId);
    final isPaid = paymentStatus == 'PAID';
    final snapshot = _order?['fareSnapshot'];
    final distanceMeters = snapshot is Map<String, Object?>
        ? num.tryParse(snapshot['distanceMeters']?.toString() ?? '')?.toDouble()
        : null;

    return Scaffold(
      backgroundColor: AppColors.warmBg,
      appBar: AppBar(
        backgroundColor: AppColors.warmBg,
        leading: const AppBackButton(
          fallbackRoute: CustomerRoutes.home,
          circular: true,
        ),
        title: const Text('Perjalanan Selesai'),
      ),
      body: StitchCanvasBackground(
        child: _loading
            ? const Padding(
                padding: EdgeInsets.all(AppSpacing.pageMargin),
                child: LoadingStateView(
                  message: 'Memuat ringkasan perjalanan selesai...',
                ),
              )
            : _error != null && _order == null
            ? Padding(
                padding: const EdgeInsets.all(AppSpacing.pageMargin),
                child: ErrorStateView(
                  title: 'Ringkasan belum termuat',
                  message: _error!,
                  onRetry: _load,
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(AppSpacing.pageMargin),
                children: [
                  AppCard(
                    elevated: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: const BoxDecoration(
                            color: AppColors.successBg,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_circle,
                            size: 32,
                            color: AppColors.success,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        const Text(
                          'Perjalanan Selesai',
                          style: AppTypography.headlineMd,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Anda telah tiba di ${_pointText(_order?['dropoff'])}.',
                          textAlign: TextAlign.center,
                          style: AppTypography.bodyMd.copyWith(
                            color: AppColors.charcoalMuted,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        const Text(
                          'Total Biaya Selesai',
                          style: AppTypography.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          formatOrderRupiah(
                            amount,
                            fallback: 'Belum ditetapkan',
                          ),
                          style: AppTypography.displayMd.copyWith(
                            color: AppColors.navyPrimary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        if (distanceMeters != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            'Tarif perjalanan (${(distanceMeters / 1000).toStringAsFixed(1)} km)',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.charcoalMuted,
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          alignment: WrapAlignment.center,
                          children: [
                            const StatusBadge(
                              label: 'Layanan: SELESAI',
                              icon: Icons.check_circle_outline,
                              tone: StatusTone.success,
                            ),
                            StatusBadge(
                              label: isPaid
                                  ? 'Pembayaran: LUNAS'
                                  : 'Pembayaran: MENUNGGU',
                              icon: isPaid
                                  ? Icons.verified_outlined
                                  : Icons.schedule,
                              tone: isPaid
                                  ? StatusTone.success
                                  : StatusTone.warning,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (backendPayment != null) ...[
                    BackendPaymentCard(
                      payment: backendPayment,
                      isLoading: paymentLoading,
                      error: paymentError,
                      onRefresh: () =>
                          PaymentScope.of(context)
                              .refreshBackendPayment(widget.orderId),
                      onStartPayment: () =>
                          PaymentScope.of(context)
                              .startBackendPayment(widget.orderId),
                      onStartLocalPayment: (method) => PaymentScope.of(context)
                          .startBackendPayment(widget.orderId, method: method),
                      onLocalMockResult: (status) => PaymentScope.of(context)
                          .setLocalMockPaymentResult(widget.orderId, status),
                      onCashFallback: () =>
                          PaymentScope.of(context)
                              .chooseCashFallback(widget.orderId),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ] else if (!isPaid) ...[
                    const AppCard(child: Text('Memuat status pembayaran...')),
                    const SizedBox(height: AppSpacing.md),
                  ],

                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if ((_order?['driverName']?.toString() ?? '')
                            .isNotEmpty) ...[
                          Text(
                            'Driver: ${_order!['driverName']}',
                            style: AppTypography.titleSm,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                        ],
                        Text(
                          'Jemput: ${_pointText(_order?['pickup'])}',
                          style: AppTypography.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tujuan: ${_pointText(_order?['dropoff'])}',
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (customerCanRate(context) &&
                      _order?['status'] == 'COMPLETED') ...[
                    CustomerOrderRatingCard(orderId: widget.orderId),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  AppSecondaryButton(
                    label: 'Bantuan & Keluhan',
                    icon: Icons.support_agent_outlined,
                    onPressed: () => context.push(
                      '${CustomerRoutes.help}?orderId=${widget.orderId}',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppPrimaryButton(
                    label: 'Kembali ke Beranda',
                    icon: Icons.home_outlined,
                    onPressed: () => context.go(CustomerRoutes.home),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Konfirmasi Pembatalan screen matching Stitch node_15047142978727370663.
class CustomerRideCancelScreen extends StatefulWidget {
  const CustomerRideCancelScreen({
    super.key,
    required this.orderId,
    this.getOrder,
    this.cancelOrder,
  });

  final String orderId;
  final Future<Map<String, Object?>> Function(String orderId)? getOrder;
  final OrderCancelCall? cancelOrder;

  @override
  State<CustomerRideCancelScreen> createState() =>
      _CustomerRideCancelScreenState();
}

class _CustomerRideCancelScreenState extends State<CustomerRideCancelScreen> {
  static const List<String> _reasons = [
    'Driver terlalu lama tiba',
    'Salah menentukan titik jemput',
    'Berubah pikiran',
  ];

  bool _loading = true;
  bool _submitting = false;
  bool _cancelled = false;
  String? _error;
  String _selectedReason = _reasons.first;
  Map<String, Object?>? _order;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final fetchOrder = widget.getOrder ?? ApiService.instance.orders.getOrder;
      final response = await fetchOrder(widget.orderId);
      if (!mounted) return;
      setState(() {
        _order = response;
        _cancelled = response['status']?.toString() == 'CANCELLED';
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Detail pesanan tidak dapat dimuat.';
        _loading = false;
      });
    }
  }

  Future<void> _confirmCancel() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final version = int.tryParse(_order?['version']?.toString() ?? '');
      if (version == null || version < 1) {
        setState(() {
          _submitting = false;
          _error = 'Versi pesanan belum tersedia dari backend. Muat ulang detail pesanan.';
        });
        return;
      }
      final cancel =
          widget.cancelOrder ??
          ({
            required String orderId,
            required String reason,
            int version = 1,
          }) => ApiService.instance.orders.cancelOrder(
            orderId: orderId,
            reason: reason,
            version: version,
          );
      await cancel(
        orderId: widget.orderId,
        reason: _selectedReason,
        version: version,
      );
      if (!mounted) return;
      setState(() {
        _cancelled = true;
        _submitting = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _submitting = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Pembatalan tidak dapat diproses saat ini.';
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmBg,
      appBar: AppBar(
        backgroundColor: AppColors.warmBg,
        leading: const AppBackButton(
          fallbackRoute: CustomerRoutes.home,
          circular: true,
        ),
        title: const Text('Konfirmasi Pembatalan'),
      ),
      body: StitchCanvasBackground(
        child: _loading
            ? const Padding(
                padding: EdgeInsets.all(AppSpacing.pageMargin),
                child: LoadingStateView(message: 'Memeriksa status pesanan...'),
              )
            : ListView(
                padding: const EdgeInsets.all(AppSpacing.pageMargin),
                children: [
                  if (_cancelled) ...[
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const StatusBadge(
                            label: 'Pesanan dibatalkan',
                            icon: Icons.cancel_outlined,
                            tone: StatusTone.warning,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          const Text(
                            'Pesanan berhasil dibatalkan',
                            style: AppTypography.headlineSm,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Alasan: $_selectedReason',
                            style: AppTypography.bodyMd.copyWith(
                              color: AppColors.charcoalMuted,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          AppPrimaryButton(
                            label: 'Pesan Lagi',
                            icon: Icons.refresh,
                            onPressed: () =>
                                context.go(CustomerRoutes.rideDestination),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          AppSecondaryButton(
                            label: 'Kembali ke Beranda',
                            onPressed: () => context.go(CustomerRoutes.home),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    AppCard(
                      backgroundColor: AppColors.warningBg,
                      borderColor: AppColors.accentBright,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.cancel_outlined,
                            color: AppColors.warning,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Batalkan pesanan ini?',
                                  style: AppTypography.titleMd,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Driver sedang memproses atau menuju lokasi jemput. Tindakan pembatalan tidak dapat dikembalikan.',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.charcoal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Alasan pembatalan',
                            style: AppTypography.titleMd,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          RadioGroup<String>(
                            groupValue: _selectedReason,
                            onChanged: (value) {
                              if (value != null && !_submitting) {
                                setState(() => _selectedReason = value);
                              }
                            },
                            child: Column(
                              children: [
                                for (final reason in _reasons)
                                  RadioListTile<String>(
                                    contentPadding: EdgeInsets.zero,
                                    value: reason,
                                    title: Text(reason),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      ErrorStateView(
                        title: 'Pembatalan tertahan',
                        message: _error!,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: AppSecondaryButton(
                            key: const Key('ride_cancel_back'),
                            label: 'Kembali',
                            onPressed: _submitting
                                ? null
                                : () {
                                    if (context.canPop()) {
                                      context.pop();
                                    } else {
                                      context.go(CustomerRoutes.home);
                                    }
                                  },
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: ElevatedButton(
                            key: const Key('ride_cancel_confirm'),
                            onPressed: _submitting ? null : _confirmCancel,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.error,
                              foregroundColor: AppColors.onPrimary,
                              minimumSize: const Size(double.infinity, 48),
                              shape: const RoundedRectangleBorder(
                                borderRadius: AppRadius.pillBorder,
                              ),
                            ),
                            child: _submitting
                                ? const SizedBox.square(
                                    dimension: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.onPrimary,
                                    ),
                                  )
                                : const Text('Ya, Batalkan'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}
