import '../models/sensor_data.dart';
import '../models/sensor_threshold.dart';
import 'api_client.dart';
import 'token_store.dart';

class SensorService {
  SensorService({ApiClient? api, TokenStore? tokenStore})
      : _api = api ?? ApiClient(),
        _store = tokenStore ?? SecureTokenStore();

  final ApiClient _api;
  final TokenStore _store;

  /// Latest reading from ESP32, or null when no sensor has reported yet.
  Future<SensorData?> getLatestReading({int? deviceId}) async {
    final readings = await getHistory(deviceId: deviceId, limit: 1);
    return readings.isEmpty ? null : readings.first;
  }

  Future<List<SensorData>> getHistory({int? deviceId, int limit = 50}) async {
    final body = await _api.get('/sensor-readings', query: {
      'limit': '$limit',
      if (deviceId != null) 'device_id': '$deviceId',
    }, token: await _store.read());

    return (body as List)
        .map((row) => SensorData.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  /// Ambang batas tersimpan per perangkat, dikunci per nama sensor.
  Future<Map<String, SensorThreshold>> getThresholds(int deviceId) async {
    final body = await _api.get(
      '/devices/$deviceId/sensor-settings',
      token: await _store.read(),
    );

    return {
      for (final row in (body as List))
        (row as Map<String, dynamic>)['sensor'] as String:
            SensorThreshold.fromJson(row),
    };
  }

  /// Simpan sekaligus; `null` pada min/max berarti ambang itu dikosongkan.
  Future<void> saveThresholds(
    int deviceId,
    List<SensorThreshold> thresholds,
  ) async {
    await _api.put(
      '/devices/$deviceId/sensor-settings',
      body: {'thresholds': [for (final t in thresholds) t.toJson()]},
      token: await _store.read(),
    );
  }
}
