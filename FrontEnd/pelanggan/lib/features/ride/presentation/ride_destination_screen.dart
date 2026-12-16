import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/customer_routes.dart';
import '../../../core/state/customer_session_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../core/widgets/app_states.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../auth/models/demo_auth_models.dart';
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
  int _searchToken = 0;
  String _query = '';
  RideDestinationOption? _selectedOption;
  RideServiceType? _pendingInitialService;
  SavedAddress? _pickupSavedAddress;
  SavedAddress? _destinationSavedAddress;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final ride = RideScope.of(context);
    final session = CustomerSessionScope.of(context);
    _pendingInitialService = widget.initialService;

    final draftPickup = ride.draft.pickup;
    final locationAllowed =
        session.locationStatus == DemoLocationStatus.allowedDemo;
    final defaultPickup =
        draftPickup?.label ??
        (locationAllowed ? 'Jl. Jend. Sudirman Kav. 52-53 (Simulasi)' : '');

    _pickupController.text = defaultPickup;
    _destinationController.text = ride.draft.destination?.label ?? '';
    final initialAddress = widget.initialAddress;
    if (initialAddress != null && initialAddress.address.trim().length >= 5) {
      _destinationSavedAddress = initialAddress;
      _destinationController.text = initialAddress.address;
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

  bool get _canContinue =>
      RideLocationValidation.pickup(_pickupController.text) == null &&
      RideLocationValidation.destination(
            _destinationController.text,
            pickup: _pickupController.text,
          ) ==
          null;

  List<RideDestinationOption> get _filteredOptions {
    final options = RideScope.of(context).destinationOptions;
    if (_query.trim().isEmpty) return options;
    return options.where((option) => option.matches(_query)).toList();
  }

  Future<void> _runSearch(String query) async {
    final ride = RideScope.of(context);
    final token = ++_searchToken;
    setState(() {
      _query = query;
      _showSuggestions = true;
      _isSearching = true;
      _searchError = false;
    });

    if (ride.searchDelay > Duration.zero) {
      await Future<void>.delayed(ride.searchDelay);
    }
    if (!mounted || token != _searchToken) return;
    setState(() => _isSearching = false);
  }

  void _handleDestinationChanged(String value) {
    _selectedOption = null;
    _destinationSavedAddress = null;
    _runSearch(value);
  }

  void _selectPickupAddress(SavedAddress address) {
    setState(() {
      _pickupSavedAddress = address;
      _pickupController.text = address.address;
    });
  }

  void _selectSavedDestination(SavedAddress address) {
    _searchToken += 1;
    setState(() {
      _destinationSavedAddress = address;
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

  void _useManualDestination() {
    _searchToken += 1;
    setState(() {
      _selectedOption = null;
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
    final destinationDetail =
        _selectedOption?.detail ??
        _destinationSavedAddress?.label ??
        'Tujuan manual (Demo)';
    final distanceKm = _selectedOption?.distanceKm ?? 5.0;

    ride.setPickup(
      RideLocation(
        label: pickupText,
        detail: _pickupSavedAddress?.label ?? 'Titik jemput demo',
      ),
    );
    ride.setDestination(
      RideLocation(label: destinationText, detail: destinationDetail),
      distanceKm: distanceKm,
    );

    context.push(CustomerRoutes.rideConfirm);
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
            onChanged: (_) => setState(() => _pickupSavedAddress = null),
          ),
          SavedAddressPicker(
            controlKey: const Key('ride_saved_pickup_picker'),
            onSelected: _selectPickupAddress,
          ),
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
              title: 'Hasil pencarian demo',
              actionLabel: 'Tutup',
              onAction: () => setState(() => _showSuggestions = false),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (_isSearching)
              const LoadingStateView(message: 'Mencari tujuan demo...')
            else if (_searchError)
              ErrorStateView(
                title: 'Pencarian demo gagal',
                message:
                    'Simulasi kegagalan pencarian lokal. Tidak ada koneksi '
                    'eksternal yang dipakai.',
                onRetry: () => _runSearch(_destinationController.text),
              )
            else if (filtered.isEmpty)
              EmptyStateView(
                title: 'Tujuan demo tidak ditemukan',
                description:
                    'Tidak ada data tujuan demo yang cocok. Anda tetap dapat '
                    'memakai teks tujuan manual.',
                icon: Icons.search_off,
                actionLabel: 'Gunakan tujuan manual',
                onAction: _useManualDestination,
              )
            else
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
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AppTextButton(
                      label: 'Simulasi error pencarian',
                      onPressed: () => setState(() {
                        _isSearching = false;
                        _searchError = true;
                      }),
                    ),
                  ),
                ],
              ),
          ] else
            Align(
              alignment: Alignment.centerLeft,
              child: AppTextButton(
                label: 'Tampilkan tujuan demo',
                onPressed: () => _runSearch(_destinationController.text),
              ),
            ),
          const SizedBox(height: AppSpacing.lg),
          const RideNoticeCard(
            icon: Icons.info_outline,
            title: 'Data lokasi demo',
            message:
                'Titik jemput dan tujuan memakai data lokal. Peta, GPS, dan '
                'routing asli belum terhubung (TD-07).',
          ),
        ],
      ),
    );
  }
}
