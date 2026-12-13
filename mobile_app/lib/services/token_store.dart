import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Penyimpanan token. Implementasi produksi memakai Keystore/Keychain lewat
/// flutter_secure_storage; test memakai implementasi in-memory.
abstract class TokenStore {
  Future<String?> read();
  Future<void> write(String token);
  Future<void> clear();
}

class SecureTokenStore implements TokenStore {
  SecureTokenStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'smart_hydroponic_token';
  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> write(String token) => _storage.write(key: _key, value: token);

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

/// Email terakhir yang diingat di perangkat ini ("Ingat saya" pada Login).
/// Best-effort: kegagalan penyimpanan diabaikan, bukan kegagalan login.
class RememberedEmailStore {
  RememberedEmailStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'smart_hydroponic_last_email';
  final FlutterSecureStorage _storage;

  Future<String?> read() async {
    try {
      return await _storage.read(key: _key);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(String email) async {
    try {
      await _storage.write(key: _key, value: email);
    } catch (_) {}
  }

  Future<void> clear() async {
    try {
      await _storage.delete(key: _key);
    } catch (_) {}
  }
}
