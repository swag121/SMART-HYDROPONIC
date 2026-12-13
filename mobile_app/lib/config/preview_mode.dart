/// Penjaga mode pratinjau.
///
/// Selama galeri UI Preview terbuka, [ApiClient] menolak setiap request tulis
/// (POST/PUT/DELETE) sebelum menyentuh `http.Client`. Jadi bukan sekadar
/// dialog peringatan: tidak ada byte yang keluar ke server.
///
/// Perilaku aplikasi normal tidak berubah karena penghitungnya hanya naik
/// ketika galeri dibuka, dan turun lagi saat galeri ditutup.
class PreviewMode {
  PreviewMode._();

  static int _sessions = 0;

  /// True bila minimal satu galeri pratinjau sedang terbuka.
  static bool get isActive => _sessions > 0;

  static void enter() => _sessions++;

  static void exit() {
    if (_sessions > 0) _sessions--;
  }

  /// Hanya untuk tes: pastikan status kembali normal.
  static void resetForTest() => _sessions = 0;
}
