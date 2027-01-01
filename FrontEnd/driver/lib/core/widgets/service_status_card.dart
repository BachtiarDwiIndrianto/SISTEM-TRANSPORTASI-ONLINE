import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../network/api_client.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_surfaces.dart';

class ServiceStatusCard extends StatefulWidget {
  const ServiceStatusCard({super.key});

  @override
  State<ServiceStatusCard> createState() => _ServiceStatusCardState();
}

class _ServiceStatusCardState extends State<ServiceStatusCard> {
  Map<String, Object?>? _readiness;
  bool _loading = true;
  String? _error;
  String _gpsStatus = 'Belum diperiksa';

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final client = ApiClient();
    try {
      final status = await client.getStatus('/ready');
      if (mounted) setState(() => _readiness = status);
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _readiness = null;
          _error = error.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _readiness = null;
          _error = 'Status backend tidak dapat dimuat.';
        });
      }
    } finally {
      await client.close();
    }

    try {
      final gpsStatus = await _readGpsStatus();
      if (mounted) setState(() => _gpsStatus = gpsStatus);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<String> _readGpsStatus() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return 'GPS mati';
      final permission = await Geolocator.checkPermission();
      return switch (permission) {
        LocationPermission.always || LocationPermission.whileInUse => 'Siap',
        LocationPermission.denied => 'Izin belum diberikan',
        LocationPermission.deniedForever => 'Izin diblokir',
        LocationPermission.unableToDetermine => 'Tidak diketahui',
      };
    } catch (_) {
      return 'Tidak tersedia';
    }
  }

  Map<String, Object?> _map(Object? value) =>
      value is Map<String, Object?> ? value : const <String, Object?>{};

  Map<String, Object?> _provider(String name) {
    final checks = _map(_readiness?['checks']);
    final integrations = _map(checks['integrations']);
    final providers = integrations['providers'];
    if (providers is! List) return const <String, Object?>{};
    for (final item in providers) {
      final provider = _map(item);
      if (provider['name'] == name) return provider;
    }
    return const <String, Object?>{};
  }

  String _providerLabel(String name) {
    final provider = _provider(name);
    if (provider.isEmpty) return 'Status tidak tersedia';
    if (provider['isStub'] == true) return 'Mode demo';
    if (provider['active'] == true) {
      final label = provider['provider']?.toString();
      return label == null ? 'Aktif' : '$label dikonfigurasi';
    }
    return 'Belum aktif';
  }

  @override
  Widget build(BuildContext context) {
    final checks = _map(_readiness?['checks']);
    final database = _map(checks['database']);
    final backendConnected = _readiness != null;
    final databaseActive = database['active'] == true;
    final gpsReady = _gpsStatus == 'Siap';

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.health_and_safety_outlined, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text('Status layanan', style: AppTypography.titleSm),
              ),
              if (_loading)
                const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                IconButton(
                  tooltip: 'Periksa ulang layanan',
                  onPressed: _refresh,
                  icon: const Icon(Icons.refresh),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          _StatusRow(
            label: 'Backend',
            value: _loading && _readiness == null
                ? 'Memeriksa…'
                : backendConnected
                ? 'Terhubung'
                : 'Tidak terhubung',
            healthy: backendConnected,
          ),
          _StatusRow(
            label: 'Database',
            value: _loading && _readiness == null
                ? 'Memeriksa…'
                : databaseActive
                ? 'Aktif'
                : 'Tidak aktif',
            healthy: databaseActive,
          ),
          _StatusRow(
            label: 'OTP',
            value: _providerLabel('otp'),
            healthy: _provider('otp')['active'] == true,
            informational: _provider('otp')['isStub'] == true,
          ),
          _StatusRow(
            label: 'Peta / rute',
            value: _providerLabel('maps'),
            healthy: _provider('maps')['active'] == true,
            informational: _provider('maps')['isStub'] == true,
          ),
          _StatusRow(
            label: 'GPS perangkat',
            value: _loading ? 'Memeriksa…' : _gpsStatus,
            healthy: gpsReady,
            informational: _gpsStatus == 'Izin belum diberikan',
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              _error!,
              style: AppTypography.bodySmall.copyWith(color: AppColors.error),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Peta dan rute menunjukkan konfigurasi backend; keterjangkauan layanan diperiksa saat dipakai.',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.charcoalMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.label,
    required this.value,
    required this.healthy,
    this.informational = false,
  });

  final String label;
  final String value;
  final bool healthy;
  final bool informational;

  @override
  Widget build(BuildContext context) {
    final color = healthy
        ? AppColors.success
        : informational
        ? AppColors.info
        : AppColors.warning;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(
            healthy ? Icons.check_circle : Icons.info_outline,
            size: 16,
            color: color,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(label, style: AppTypography.bodySmall)),
          Text(
            value,
            style: AppTypography.bodySmall.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
