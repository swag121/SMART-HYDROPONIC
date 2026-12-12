import '../models/sensor_data.dart';
import 'api_client.dart';

class SensorService {
  SensorService({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  /// Latest reading from ESP32, or null when no sensor has reported yet.
  Future<SensorData?> getLatestReading({int? deviceId}) async {
    final readings = await getHistory(deviceId: deviceId, limit: 1);
    return readings.isEmpty ? null : readings.first;
  }

  Future<List<SensorData>> getHistory({int? deviceId, int limit = 50}) async {
    final body = await _api.get('/sensor-readings', query: {
      'limit': '$limit',
      if (deviceId != null) 'device_id': '$deviceId',
    });

    return (body as List)
        .map((row) => SensorData.fromJson(row as Map<String, dynamic>))
        .toList();
  }
}
