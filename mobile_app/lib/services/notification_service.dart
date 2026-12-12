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
}
