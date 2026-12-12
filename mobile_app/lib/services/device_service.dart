import '../models/device.dart';
import 'api_client.dart';

class DeviceService {
  DeviceService({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  Future<List<Device>> list() async {
    final body = await _api.get('/devices');

    return (body as List)
        .map((row) => Device.fromJson(row as Map<String, dynamic>))
        .toList();
  }
}
