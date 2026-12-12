import '../models/app_notification.dart';
import 'api_client.dart';

class NotificationService {
  NotificationService({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  Future<List<AppNotification>> list() async {
    final body = await _api.get('/notifications');

    return (body as List)
        .map((row) => AppNotification.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<AppNotification> show(int id) async {
    final body = await _api.get('/notifications/$id');
    return AppNotification.fromJson(body as Map<String, dynamic>);
  }

  /// Menandai satu notifikasi sudah dibaca di server.
  Future<AppNotification> markRead(int id) async {
    final body = await _api.post('/notifications/$id/read');
    return AppNotification.fromJson(body as Map<String, dynamic>);
  }
}
