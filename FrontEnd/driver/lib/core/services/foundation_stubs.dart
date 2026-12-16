class DriverIntegrationStub {
  const DriverIntegrationStub({
    required this.name,
    required this.gateId,
    required this.label,
  });

  final String name;
  final String gateId;
  final String label;
  bool get isActive => false;
}

class DriverStubs {
  const DriverStubs._();

  static const mapStub = DriverIntegrationStub(
    name: 'Adapter Peta & Rute',
    gateId: 'TD-07',
    label: '[STUB - BELUM AKTIF, MENUNGGU TD-07]',
  );

  static const foregroundGpsStub = DriverIntegrationStub(
    name: 'Foreground Location Service Guard',
    gateId: 'TD-37',
    label: '[STUB - BELUM AKTIF, MENUNGGU TD-37]',
  );

  static const documentStorageStub = DriverIntegrationStub(
    name: 'Unggah Dokumen Mitra Privat',
    gateId: 'TD-27',
    label: '[STUB - BELUM AKTIF, MENUNGGU TD-27]',
  );
}
