import '../models/sensor_data.dart';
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
}
