import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'dart:math' as math;

import '../../../core/router/customer_routes.dart';
import '../../../core/network/api_client.dart';
import '../../../core/services/api_service.dart';
import '../../../core/state/customer_session_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../core/widgets/app_states.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../account/models/account_models.dart';
import '../data/demo_ride_repository.dart';
import '../models/ride_models.dart';
import '../state/ride_scope.dart';
import 'ride_widgets.dart';
import '../../common/saved_address_picker.dart';

/// Screen 3: Pelanggan Tentukan Tujuan (CUS-03).
class RideDestinationScreen extends StatefulWidget {
  const RideDestinationScreen({
    super.key,
    this.initialService,
    this.initialAddress,
  });

  final RideServiceType? initialService;
  final SavedAddress? initialAddress;

  @override
  State<RideDestinationScreen> createState() => _RideDestinationScreenState();
}

class _RideDestinationScreenState extends State<RideDestinationScreen> {
  final TextEditingController _pickupController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();

  bool _initialized = false;
  bool _submitted = false;
  bool _showSuggestions = false;
  bool _isSearching = false;
  bool _searchError = false;
  bool _pickupSearching = false;
  int _searchToken = 0;
  String _query = '';
  RideDestinationOption? _selectedOption;
  RideLocation? _selectedPickup;
  RideLocation? _selectedDestination;
  List<Map<String, Object?>> _pickupPlaces = const [];
  List<Map<String, Object?>> _destinationPlaces = const [];
  RideServiceType? _pendingInitialService;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final ride = RideScope.of(context);
    _pendingInitialService = widget.initialService;

    final draftPickup = ride.draft.pickup;
    final defaultPickup = draftPickup?.label ?? '';
    _selectedPickup = draftPickup;
    _selectedDestination = ride.draft.destination;

    _pickupController.text = defaultPickup;
    _destinationController.text = ride.draft.destination?.label ?? '';
    final initialAddress = widget.initialAddress;
    if (initialAddress != null && initialAddress.address.trim().length >= 5) {
      _destinationController.text = initialAddress.address;
      if (initialAddress.latitude != null && initialAddress.longitude != null) {
        _selectedDestination = RideLocation(
          label: initialAddress.address,
          detail: initialAddress.label,
          latitude: initialAddress.latitude,
          longitude: initialAddress.longitude,
        );
      }
    }
    _selectedOption = _optionForLabel(_destinationController.text);
    _query = _destinationController.text;
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  RideDestinationOption? _optionForLabel(String label) {
    final normalized = label.trim().toLowerCase();
    for (final option in RideScope.of(context).destinationOptions) {
      if (option.label.toLowerCase() == normalized) return option;
    }
    return null;
  }

  String? get _pickupError {
    final value = _pickupController.text;
    if (value.trim().isEmpty && !_submitted) return null;
    return RideLocationValidation.pickup(value);
  }

  String? get _destinationError {
    final value = _destinationController.text;
    if (value.trim().isEmpty && !_submitted) return null;
    return RideLocationValidation.destination(
      value,
      pickup: _pickupController.text,
    );
  }

  bool get _isBackendSession =>
      CustomerSessionScope.maybeOf(context)?.hasBackendSession ?? false;

  bool get _canContinue =>
      RideLocationValidation.pickup(_pickupController.text) == null &&
      RideLocationValidation.destination(
            _destinationController.text,
            pickup: _pickupController.text,
          ) ==
          null &&
      (!_isBackendSession ||
          (_selectedPickup?.latitude != null &&
              _selectedPickup?.longitude != null &&
              _selectedDestination?.latitude != null &&
              _selectedDestination?.longitude != null));

  List<RideDestinationOption> get _filteredOptions {
    final options = RideScope.of(context).destinationOptions;
    if (_query.trim().isEmpty) return options;
    return options.where((option) => option.matches(_query)).toList();
  }

  Future<void> _runSearch(String query) async {
    final token = ++_searchToken;
    setState(() {
      _query = query;
      _showSuggestions = true;
      _isSearching = true;
      _searchError = false;
    });

    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted || token != _searchToken) return;
    if (!_isBackendSession || query.trim().length < 2) {
      setState(() => _isSearching = false);
      return;
    }
    try {
      final response = await ApiService.instance.orders.searchPlaces(query);
      if (!mounted || token != _searchToken) return;
      final rows = response['data'];
      setState(() {
        _destinationPlaces = rows is List
            ? rows
                  .whereType<Map>()
                  .map((row) => Map<String, Object?>.from(row))
                  .toList()
            : const [];
        _isSearching = false;
        _searchError = false;
      });
    } on ApiException {
      if (mounted && token == _searchToken) {
        setState(() {
          _isSearching = false;
          _searchError = true;
        });
      }
    }
  }

  void _handleDestinationChanged(String value) {
    _selectedOption = null;
    _selectedDestination = null;
    _runSearch(value);
  }

  Future<void> _searchPickup(String query) async {
    final token = ++_searchToken;
    _selectedPickup = null;
    if (!_isBackendSession || query.trim().length < 2) {
      setState(() => _pickupPlaces = const []);
      return;
    }
    setState(() => _pickupSearching = true);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted || token != _searchToken) return;
    try {
      final response = await ApiService.instance.orders.searchPlaces(query);
      if (!mounted || token != _searchToken) return;
      final rows = response['data'];
      setState(() {
        _pickupPlaces = rows is List
            ? rows
                  .whereType<Map>()
                  .map((row) => Map<String, Object?>.from(row))
                  .toList()
            : const [];
        _pickupSearching = false;
      });
    } on ApiException {
      if (mounted && token == _searchToken) {
        setState(() {
          _pickupSearching = false;
          _searchError = true;
        });
      }
    }
  }

  RideLocation? _locationFromPlace(Map<String, Object?> place) {
    final latitude = double.tryParse(place['latitude']?.toString() ?? '');
    final longitude = double.tryParse(place['longitude']?.toString() ?? '');
    final address = place['address']?.toString().trim() ?? '';
    if (latitude == null ||
        longitude == null ||
        address.isEmpty ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      return null;
    }
    return RideLocation(
      label: address,
      detail: place['subtitle']?.toString() ?? '',
      latitude: latitude,
      longitude: longitude,
    );
  }

  void _selectPlace(Map<String, Object?> place, {required bool pickup}) {
    final location = _locationFromPlace(place);
    if (location == null) return;
    setState(() {
      if (pickup) {
        _selectedPickup = location;
        _pickupController.text = location.label;
        _pickupPlaces = const [];
      } else {
        _selectedDestination = location;
        _destinationController.text = location.label;
        _destinationPlaces = const [];
        _showSuggestions = false;
      }
    });
  }

  void _selectPickupAddress(SavedAddress address) {
    setState(() {
      _pickupController.text = address.address;
      _selectedPickup = RideLocation(
        label: address.address,
        detail: address.label,
        latitude: address.latitude,
        longitude: address.longitude,
      );
    });
  }

  void _selectSavedDestination(SavedAddress address) {
    _searchToken += 1;
    setState(() {
      _selectedDestination = RideLocation(
        label: address.address,
        detail: address.label,
        latitude: address.latitude,
        longitude: address.longitude,
      );
      _selectedOption = null;
      _destinationController.text = address.address;
      _query = address.address;
      _showSuggestions = false;
      _isSearching = false;
    });
  }

  void _selectOption(RideDestinationOption option) {
    _searchToken += 1;
    setState(() {
      _selectedOption = option;
      _destinationController.text = option.label;
      _query = option.label;
      _showSuggestions = false;
      _isSearching = false;
      _searchError = false;
    });
  }

  void _handleContinue() {
    setState(() => _submitted = true);
    if (!_canContinue) return;

    final ride = RideScope.of(context);
    if (_pendingInitialService != null) {
      ride.setService(_pendingInitialService!);
      _pendingInitialService = null;
    }

    final pickupText = _pickupController.text.trim();
    final destinationText = _destinationController.text.trim();
    final pickup = _selectedPickup;
    final destination = _selectedDestination;
    if (_isBackendSession && (pickup == null || destination == null)) return;
    final pickupLocation =
        pickup ?? RideLocation(label: pickupText, detail: '');
    final destinationLocation =
        destination ??
        RideLocation(
          label: destinationText,
          detail: _selectedOption?.detail ?? 'Lokasi pilihan',
        );
    final distanceKm = _distanceKm(pickupLocation, destinationLocation);

    ride.setPickup(pickupLocation);
    ride.setDestination(destinationLocation, distanceKm: distanceKm);

    context.push(CustomerRoutes.rideConfirm);
  }

  double _distanceKm(RideLocation from, RideLocation to) {
    if (from.latitude == null ||
        from.longitude == null ||
        to.latitude == null ||
        to.longitude == null) {
      return 0;
    }
    const radius = 6371.0;
    final dLat = (to.latitude! - from.latitude!) * math.pi / 180;
    final dLng = (to.longitude! - from.longitude!) * math.pi / 180;
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(from.latitude! * math.pi / 180) *
            math.cos(to.latitude! * math.pi / 180) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    return radius * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  @override
  Widget build(BuildContext context) {
    final ride = RideScope.of(context);
    final filtered = _filteredOptions;

    return RideScreenShell(
      spec: CustomerRoutes.inventory[2],
      headline: 'Tentukan Tujuan',
      subtitle:
          'Pilih titik jemput dan tujuan demo. Pencarian memakai data lokal, '
          'bukan peta atau GPS asli.',
      bottomBar: AppPrimaryButton(
        key: const Key('ride_destination_continue'),
        label: 'Lanjut ke Pilih Layanan',
        icon: Icons.arrow_forward,
        onPressed: _canContinue ? _handleContinue : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            key: const Key('ride_pickup_input'),
            label: 'Titik jemput',
            controller: _pickupController,
            hintText: 'Alamat atau nama tempat jemput',
            prefixIcon: Icons.my_location,
            errorText: _pickupError,
              onChanged: (value) {
              setState(() {
                _selectedPickup = null;
              });
              _searchPickup(value);
            },
          ),
          SavedAddressPicker(
            controlKey: const Key('ride_saved_pickup_picker'),
            onSelected: _selectPickupAddress,
          ),
          if (_pickupPlaces.isNotEmpty || _pickupSearching) ...[
            const SizedBox(height: AppSpacing.sm),
            if (_pickupSearching)
              const LoadingStateView(message: 'Mencari alamat jemput…')
            else
              for (final place in _pickupPlaces)
                _placeResult(place, pickup: true),
          ],
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            key: const Key('ride_destination_input'),
            label: 'Tujuan',
            controller: _destinationController,
            hintText: 'Mau ke mana?',
            prefixIcon: Icons.place_outlined,
            errorText: _destinationError,
            onChanged: _handleDestinationChanged,
          ),
          SavedAddressPicker(
            controlKey: const Key('ride_saved_destination_picker'),
            onSelected: _selectSavedDestination,
          ),
          if (_destinationPlaces.isNotEmpty || _isSearching) ...[
            const SizedBox(height: AppSpacing.sm),
            if (_isSearching)
              const LoadingStateView(message: 'Mencari tujuan…')
            else
              for (final place in _destinationPlaces)
                _placeResult(place, pickup: false),
          ],
          SavedAddressPicker(
            controlKey: const Key('favorite_address_picker'),
            favoriteOnly: true,
            buttonLabel: 'Pilih tujuan favorit',
            onSelected: _selectSavedDestination,
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              if (!_isBackendSession)
                for (final option in ride.destinationOptions)
                  AppChip(
                    label: option.label,
                    selected: _selectedOption?.label == option.label,
                    onTap: () => _selectOption(option),
                  ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          if (_showSuggestions) ...[
            SectionHeader(
              title: _isBackendSession
                  ? 'Hasil pencarian tempat'
                  : 'Pilihan tujuan',
              actionLabel: 'Tutup',
              onAction: () => setState(() => _showSuggestions = false),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (_isSearching)
              const LoadingStateView(message: 'Mencari tujuan…')
            else if (_searchError)
              ErrorStateView(
                title: 'Pencarian tempat gagal',
                message: 'Alamat belum dapat dicari. Periksa koneksi lalu coba lagi.',
                onRetry: () => _runSearch(_destinationController.text),
              )
            else if (_isBackendSession && _destinationPlaces.isEmpty)
              const EmptyStateView(
                title: 'Tempat tidak ditemukan',
                description: 'Coba nama jalan atau tempat yang lebih lengkap.',
                icon: Icons.search_off,
              )
            else if (!_isBackendSession && filtered.isEmpty)
              EmptyStateView(
                title: 'Tujuan tidak ditemukan',
                description: 'Masukkan nama tempat lain untuk mencari.',
                icon: Icons.search_off,
                actionLabel: 'Coba lagi',
                onAction: () => _runSearch(_destinationController.text),
              )
            else if (!_isBackendSession)
              Column(
                children: [
                  for (final option in filtered) ...[
                    AppCard(
                      onTap: () => _selectOption(option),
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.place_outlined,
                            size: 20,
                            color: AppColors.navyPrimary,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  option.label,
                                  style: AppTypography.titleSm,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  option.detail,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.charcoalMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            '${option.distanceKm.toStringAsFixed(1)} km',
                            style: AppTypography.monoTabular.copyWith(
                              fontSize: 12,
                              color: AppColors.charcoalMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                ],
              ),
          ] else
            Align(
              alignment: Alignment.centerLeft,
              child: AppTextButton(
                label: _isBackendSession ? 'Cari tujuan' : 'Tampilkan pilihan',
                onPressed: () => _runSearch(_destinationController.text),
              ),
            ),
          const SizedBox(height: AppSpacing.lg),
          if (_isBackendSession && !_canContinue)
            const RideNoticeCard(
              icon: Icons.info_outline,
              title: 'Pilih hasil alamat',
              message: 'Pilih titik jemput dan tujuan dari hasil pencarian agar rute dan tarif memakai koordinat yang benar.',
            ),
        ],
      ),
    );
  }

  Widget _placeResult(Map<String, Object?> place, {required bool pickup}) {
    final name =
        place['name']?.toString() ?? place['address']?.toString() ?? 'Lokasi';
    final subtitle =
        place['subtitle']?.toString() ?? place['address']?.toString() ?? '';
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        onTap: () => _selectPlace(place, pickup: pickup),
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            const Icon(Icons.place_outlined, color: AppColors.navyPrimary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: AppTypography.titleSm),
                  Text(
                    subtitle,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.charcoalMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
