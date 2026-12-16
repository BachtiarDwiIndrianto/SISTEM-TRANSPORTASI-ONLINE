import 'package:flutter/foundation.dart';

class IntegrationStubStatus {
  const IntegrationStubStatus({
    required this.name,
    required this.gateId,
    required this.label,
  });

  final String name;
  final String gateId;
  final String label;
  bool get isActive => false;
}

class LocationServiceStub {
  const LocationServiceStub();

  static const status = IntegrationStubStatus(
    name: 'Layanan Lokasi & Peta',
    gateId: 'TD-07',
    label: '[STUB - BELUM AKTIF, MENUNGGU TD-07]',
  );

  Future<String> readStubAttribution() async => status.label;
}

class ConnectivityController extends ChangeNotifier {
  bool _isOffline = false;

  bool get isOffline => _isOffline;

  void setOffline(bool value) {
    if (_isOffline == value) return;
    _isOffline = value;
    notifyListeners();
  }

  void toggle() => setOffline(!_isOffline);
}

class AuthStorageStub {
  const AuthStorageStub();

  static const status = IntegrationStubStatus(
    name: 'Penyimpanan Sesi Aman',
    gateId: 'TD-09',
    label: '[STUB - BELUM AKTIF, MENUNGGU TAHAP 1A]',
  );
}
