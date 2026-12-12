class ApiConfig {
  /// 10.0.2.2 adalah localhost mesin host saat diakses dari Android emulator.
  /// Untuk HP fisik: flutter run --dart-define=API_BASE_URL=http://IP-LAN-PC:8000/api
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api',
  );
}
