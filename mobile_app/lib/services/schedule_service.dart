import '../models/schedule.dart';
import 'api_client.dart';
import 'token_store.dart';

class ScheduleService {
  ScheduleService({ApiClient? api, TokenStore? tokenStore})
      : _api = api ?? ApiClient(),
        _store = tokenStore ?? SecureTokenStore();

  final ApiClient _api;
  final TokenStore _store;

  /// Semua jadwal milik pengguna (backend memfilter lewat kepemilikan device).
  Future<List<Schedule>> list() async {
    final body = await _api.get('/schedules', token: await _store.read());
    if (body == null) return [];
    return (body as List)
        .map((row) => Schedule.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<List<Schedule>> listByDevice(int deviceId) async {
    final all = await list();
    return all.where((s) => s.deviceId == deviceId).toList();
  }

  Future<Schedule> create(int deviceId, Map<String, dynamic> data) async {
    final body = await _api.post('/schedules', token: await _store.read(), body: {
      'device_id': deviceId,
      'name': data['name'],
      'cron_expression': data['cron_expression'],
      if (data['duration_minutes'] != null)
        'duration_minutes': data['duration_minutes'],
      'is_active': data['is_active'] ?? true,
    });
    if (body == null) throw Exception('Gagal membuat jadwal');
    return Schedule.fromJson(body as Map<String, dynamic>);
  }

  Future<Schedule> update(int scheduleId, Map<String, dynamic> data) async {
    final body = await _api.put('/schedules/$scheduleId',
        token: await _store.read(), body: data);
    if (body == null) throw Exception('Gagal memperbarui jadwal');
    return Schedule.fromJson(body as Map<String, dynamic>);
  }

  Future<void> delete(int scheduleId) async {
    await _api.delete('/schedules/$scheduleId', token: await _store.read());
  }
}