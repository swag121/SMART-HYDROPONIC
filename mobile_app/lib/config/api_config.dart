class ApiConfig {
  /// Base URL API Laravel untuk jaringan lokal (LAN).
  ///
  /// Default = IP LAN laptop, jadi APK hasil build biasa bisa login dari HP
  /// fisik **dan** emulator: emulator juga menjangkau IP LAN host. Saat laptop
  /// pindah jaringan, ganti tanpa mengubah kode:
  ///   flutter run --dart-define=API_BASE_URL=http://<IP-LAN-PC>:8000/api
  ///
  /// 10.0.2.2 hanya alias localhost untuk emulator, tidak bisa dipakai HP fisik.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.10.7.46:8000/api',
  );
}
