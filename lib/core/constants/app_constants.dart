class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Nemile';
  static const String appVersion = '1.0.0';

  // API
  static const String baseUrl = 'https://api.nemile.com/v1';
  static const int connectTimeout = 30000; // ms
  static const int receiveTimeout = 30000; // ms
  static const int sendTimeout = 30000; // ms

  // Pagination
  static const int defaultPageSize = 20;

  // Roles
  static const String roleCaller = 'caller';
  static const String roleHost = 'host';

  // Agora
  static const String agoraAppId = 'PASTE_YOUR_AGORA_APP_ID_HERE';
}
