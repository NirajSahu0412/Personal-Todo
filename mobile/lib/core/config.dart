class AppConfig {
  /// Backend base URL. Override at run time, for example:
  ///   flutter run --dart-define=API_BASE_URL=http://192.168.1.10:5000/api
  /// 10.0.2.2 is how the Android emulator reaches the host machine's localhost.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://192.168.0.100:5000/api',
  );
}
