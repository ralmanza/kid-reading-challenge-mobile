class AppConfig {
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'http://localhost:8080',
  );

  static const String apiKey = String.fromEnvironment(
    'API_KEY',
    defaultValue: 'secreta-api-key-1234567890',
  );

  static const int apiTimeoutSeconds = int.fromEnvironment(
    'API_TIMEOUT',
    defaultValue: 60,
  );

  static Duration get apiTimeout => Duration(seconds: apiTimeoutSeconds);
}
