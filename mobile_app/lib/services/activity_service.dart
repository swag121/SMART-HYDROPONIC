import '../models/activity_log.dart';
import 'api_client.dart';
import 'token_store.dart';

/// Riwayat aktivitas perangkat dari tabel `device_status_logs`.
/// Endpoint ini sudah ada (GET /api/device-status-logs, maks 100 baris).
class ActivityService {
  ActivityService({ApiClient? api, TokenStore? tokenStore})
      : _api = api ?? ApiClient(),
        _store = tokenStore ?? SecureTokenStore();

  final ApiClient _api;
  final TokenStore _store;

  Future<List<ActivityLog>> list({int? deviceId}) async {
    final body = await _api.get(
      '/device-status-logs',
      query: {if (deviceId != null) 'device_id': '$deviceId'},
      token: await _store.read(),
    );
    return (body as List)
        .map((row) => ActivityLog.fromJson(row as Map<String, dynamic>))
        .toList();
  }
}
