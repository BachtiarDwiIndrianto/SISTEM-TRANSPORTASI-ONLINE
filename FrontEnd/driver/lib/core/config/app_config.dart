class AppConfig {
  const AppConfig._();

  static const String appName = 'OJEK ONLINE Driver';
  static const String clientType = 'DRIVER_APP';

  /// URL backend Express yang terhubung ke Supabase.
  /// Nilai dikirim lewat --dart-define-from-file=dart_defines.json.
  /// Default localhost untuk desktop/web; emulator Android pakai 10.0.2.2, device fisik pakai IP LAN.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000/api/v1',
  );

  static const String environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static bool get isDevelopment => environment == 'development';

  /// Stub provider — semua masih 'stub' sampai integrasi nyata diaktifkan.
  static const String _mapProvider = String.fromEnvironment(
    'MAP_PROVIDER',
    defaultValue: 'stub',
  );
  static const String _otpProvider = String.fromEnvironment(
    'OTP_PROVIDER',
    defaultValue: 'stub',
  );
  static const String _foregroundGpsMode = String.fromEnvironment(
    'FOREGROUND_GPS_MODE',
    defaultValue: 'stub',
  );

  static bool get isMapStub => _mapProvider == 'stub';
  static bool get isOtpStub => _otpProvider == 'stub';
  static bool get isForegroundLocationStub => _foregroundGpsMode == 'stub';
  static bool get isDocumentStorageStub => true;
}
