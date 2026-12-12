import '../models/schedule.dart';
import 'api_client.dart';

class ScheduleService {
  ScheduleService({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  Future<List<Schedule>> listByDevice(int deviceId) async {
    final body = await _api.get('/schedules', query: {'device_id': deviceId.toString()});
    if (body == null) return [];
    return (body as List)
        .map((row) => Schedule.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<Schedule> create(int deviceId, Map<String, dynamic> data) async {
    final body = await _api.post('/schedules', body: {
      'device_id': deviceId,
      'name': data['name'],
      'cron_expression': data['cron_expression'],
      'is_active': data['is_active'] ?? true,
    });
    if (body == null) throw Exception('Gagal membuat jadwal');
    return Schedule.fromJson(body as Map<String, dynamic>);
  }

  Future<Schedule> update(int scheduleId, Map<String, dynamic> data) async {
    final body = await _api.post('/schedules/$scheduleId', body: data);
    if (body == null) throw Exception('Gagal memperbarui jadwal');
    return Schedule.fromJson(body as Map<String, dynamic>);
  }

  Future<void> delete(int scheduleId) async {
    await _api.post('/schedules/$scheduleId/_method', body: {'_method': 'DELETE'});
  }
}