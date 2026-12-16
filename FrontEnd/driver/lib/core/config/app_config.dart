class AppConfig {
  const AppConfig._();

  static const String appName = 'OJEK ONLINE Driver';
  static const String clientType = 'DRIVER_APP';

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000/api/v1',
  );

  static const String environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static const bool isMapStub = true;
  static const bool isOtpStub = true;
  static const bool isForegroundLocationStub = true;
  static const bool isDocumentStorageStub = true;
}
