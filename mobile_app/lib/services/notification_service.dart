import '../models/app_notification.dart';
import 'api_client.dart';
import 'token_store.dart';

class NotificationService {
  NotificationService({ApiClient? api, TokenStore? tokenStore})
      : _api = api ?? ApiClient(),
        _store = tokenStore ?? SecureTokenStore();

  final ApiClient _api;
  final TokenStore _store;

  Future<List<AppNotification>> list() async {
    final body = await _api.get('/notifications', token: await _store.read());

    return (body as List)
        .map((row) => AppNotification.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<AppNotification> show(int id) async {
    final body = await _api.get('/notifications/$id', token: await _store.read());
    return AppNotification.fromJson(body as Map<String, dynamic>);
  }

  /// Menandai satu notifikasi sudah dibaca di server.
  Future<AppNotification> markRead(int id) async {
    final body = await _api.post('/notifications/$id/read', token: await _store.read());
    return AppNotification.fromJson(body as Map<String, dynamic>);
  }
}
