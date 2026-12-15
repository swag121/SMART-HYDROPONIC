import 'api_client.dart';
import 'token_store.dart';

class AuthSession {
  const AuthSession({required this.token, required this.name, required this.email});

  final String token;
  final String name;
  final String email;
}

/// Kesalahan autentikasi yang pesannya siap ditampilkan ke pengguna.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthService {
  AuthService({ApiClient? api, TokenStore? tokenStore})
      : _api = api ?? ApiClient(),
        _store = tokenStore ?? SecureTokenStore();

  final ApiClient _api;
  final TokenStore _store;

  Future<AuthSession> login({required String email, required String password}) {
    return _authenticate('/auth/login', {'email': email, 'password': password});
  }

  Future<AuthSession> register({
    required String name,
    required String email,
    required String password,
  }) {
    return _authenticate('/auth/register', {'name': name, 'email': email, 'password': password});
  }

  /// Dipakai saat aplikasi dibuka: token lokal divalidasi ke server.
  /// Mengembalikan null bila token tidak ada atau sudah tidak berlaku.
  Future<AuthSession?> restoreSession() async {
    final token = await _store.read();
    if (token == null || token.isEmpty) return null;

    try {
      final raw = await _api.get('/auth/me', token: token);
      if (raw is! Map) {
        // 200 tapi bukan JSON objek (mis. halaman galat proxy): bukan sesi sah,
        // dan bukan pula kegagalan jaringan.
        throw const AuthException('Respons server saat memeriksa sesi tidak dikenali.');
      }
      final body = raw as Map<String, dynamic>;
      return AuthSession(
        token: token,
        name: body['name'] as String? ?? '',
        email: body['email'] as String? ?? '',
      );
    } on ApiException catch (error) {
      if (error.statusCode == 401 || error.statusCode == 403) {
        await _store.clear();
        return null;
      }
      rethrow;
    }
  }

  /// Logout di server, lalu token lokal selalu dibersihkan.
  Future<void> logout() async {
    final token = await _store.read();

    if (token != null && token.isNotEmpty) {
      try {
        await _api.post('/auth/logout', token: token);
      } on ApiException {
        // Token lokal tetap dibersihkan walau server tidak bisa dihubungi.
      }
    }

    await _store.clear();
  }

  Future<AuthSession> _authenticate(String path, Map<String, String> payload) async {
    try {
      final body = await _api.post(path, body: payload) as Map<String, dynamic>;
      final token = body['token'];

      if (token is! String || token.isEmpty) {
        throw const AuthException('Respons server tidak berisi token.');
      }

      final user = body['user'] is Map ? body['user'] as Map : const {};

      await _store.write(token);

      return AuthSession(
        token: token,
        name: user['name'] as String? ?? '',
        email: user['email'] as String? ?? payload['email'] ?? '',
      );
    } on ApiException catch (error) {
      throw AuthException(_messageFor(error));
    }
  }

  String _messageFor(ApiException error) {
    final body = error.body;

    if (body is Map) {
      final errors = body['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) return first.first.toString();
        if (first is String && first.isNotEmpty) return first;
      }
      final message = body['message'];
      if (message is String && message.isNotEmpty) return message;
    }

    switch (error.statusCode) {
      case 401:
      case 403:
        return 'Email atau kata sandi salah.';
      case 422:
        return 'Data yang dikirim belum valid.';
      case 429:
        return 'Terlalu banyak percobaan. Coba lagi beberapa saat lagi.';
      case null:
        return 'Tidak dapat terhubung ke server.';
      default:
        // Jangan bocorkan detail teknis server ke pengguna.
        return 'Server sedang bermasalah. Coba lagi beberapa saat lagi.';
    }
  }
}
