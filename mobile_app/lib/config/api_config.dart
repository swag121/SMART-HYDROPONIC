class ApiConfig {
  /// Base URL API Laravel.
  ///
  /// Default = 10.0.2.2:8000, alias localhost host untuk emulator Android.
  /// Jalankan backend dengan `php artisan serve` (127.0.0.1:8000) lalu
  /// `flutter run`. Untuk HP fisik / jaringan lain, ganti tanpa mengubah kode:
  ///   flutter run --dart-define=API_BASE_URL=http://<IP-LAN-PC>:8000/api
  ///
  /// Jangan pakai IP LAN sebagai default: IP berubah tiap ganti jaringan dan
  /// emulator tidak selalu menjangkau IP LAN host.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api',
  );
}
