import '../models/notification_preference.dart';
import 'api_client.dart';
import 'token_store.dart';

/// Preferensi notifikasi pengguna yang sedang login.
class NotificationPreferenceService {
  NotificationPreferenceService({ApiClient? api, TokenStore? store})
      : _api = api ?? ApiClient(),
        _store = store ?? SecureTokenStore();

  final ApiClient _api;
  final TokenStore _store;

  Future<NotificationPreference> get() async {
    final body = await _api.get('/notification-preferences',
        token: await _store.read());
    return NotificationPreference.fromJson(body as Map<String, dynamic>);
  }

  Future<NotificationPreference> save(NotificationPreference pref) async {
    final body = await _api.put('/notification-preferences',
        body: pref.toJson(), token: await _store.read());
    return NotificationPreference.fromJson(body as Map<String, dynamic>);
  }
}
