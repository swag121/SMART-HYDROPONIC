import 'api_client.dart';
import 'token_store.dart';

class ProfileService {
  ProfileService({ApiClient? api, TokenStore? tokenStore})
      : _api = api ?? ApiClient(),
        _store = tokenStore ?? SecureTokenStore();

  final ApiClient _api;
  final TokenStore _store;

  Future<Map<String, dynamic>> getProfile() async {
    final token = await _store.read();
    final body = await _api.get('/profile', token: token);
    return body as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateProfile(String name) async {
    final token = await _store.read();
    final body = await _api.put('/profile', body: {'name': name}, token: token);
    return body as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updatePassword(String currentPassword, String newPassword, String newPasswordConfirmation) async {
    final token = await _store.read();
    final body = await _api.put(
      '/profile/password',
      body: {
        'current_password': currentPassword,
        'new_password': newPassword,
        'new_password_confirmation': newPasswordConfirmation,
      },
      token: token,
    );
    return body as Map<String, dynamic>;
  }
}
