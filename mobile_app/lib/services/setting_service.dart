import '../models/app_setting.dart';
import 'api_client.dart';

class SettingService {
  SettingService({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  Future<List<AppSetting>> list() async {
    final body = await _api.get('/settings');

    return (body as List)
        .map((row) => AppSetting.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  /// Nilai pengaturan berdasarkan key, null bila belum ada di server.
  Future<String?> valueOf(String key) async {
    try {
      final body = await _api.get('/settings/$key');
      return body is Map ? body['value']?.toString() : null;
    } on ApiException catch (error) {
      if (error.statusCode == 404) return null;
      rethrow;
    }
  }
}
