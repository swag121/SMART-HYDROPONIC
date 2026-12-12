import 'api_client.dart';

/// Auth belum tersedia di backend. Kelas ini sudah mengikuti bentuk respons
/// yang direncanakan (token) sehingga tinggal dipakai saat endpoint dibuat.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthService {
  AuthService({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  static const _notAvailable =
      'Fitur autentikasi belum tersedia. Endpoint login belum dibuat di server.';

  Future<String> login({required String email, required String password}) {
    return _requestToken('/auth/login', {'email': email, 'password': password});
  }

  Future<String> register({required String name, required String email, required String password}) {
    return _requestToken('/auth/register', {'name': name, 'email': email, 'password': password});
  }

  Future<String> _requestToken(String path, Map<String, String> payload) async {
    try {
      final body = await _api.post(path, body: payload);
      final token = body is Map ? body['token'] : null;

      if (token is! String || token.isEmpty) {
        throw const AuthException('Respons server tidak berisi token.');
      }

      return token;
    } on ApiException catch (error) {
      // 404 berarti endpoint auth memang belum ada (kondisi saat ini).
      if (error.statusCode == 404) {
        throw const AuthException(_notAvailable);
      }
      throw AuthException(error.message);
    }
  }
}
