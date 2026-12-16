class AppConfig {
  const AppConfig._();

  static const String appName = 'OJEK ONLINE Pelanggan';
  static const String clientType = 'CUSTOMER_APP';

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000/api/v1',
  );

  static const String environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  // Integration stubs remain inactive until TD-07 and TD-08 are approved.
  static const bool isMapStub = true;
  static const bool isOtpStub = true;
  static const bool isNotificationStub = true;
}
