/// Where the app looks for the iWire API.
///
/// Override at build time rather than editing this file:
///
///   flutter run --dart-define=IWIRE_API_BASE_URL=http://192.168.1.20:3000
///   flutter build ipa --dart-define=IWIRE_API_BASE_URL=https://api.iwire.example
///
/// `localhost` works from the iOS Simulator. A physical device needs the Mac's LAN IP.
class ApiConfig {
  const ApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'IWIRE_API_BASE_URL',
    defaultValue: 'http://localhost:3000',
  );

  /// When true the app renders local sample data and never touches the network. Useful for
  /// App Store screenshots and for demoing on a device with no backend reachable.
  static const bool useMockData = bool.fromEnvironment(
    'IWIRE_USE_MOCK_DATA',
    defaultValue: false,
  );

  static const Duration requestTimeout = Duration(seconds: 20);

  static String get docsUrl => '$baseUrl/docs';
}
