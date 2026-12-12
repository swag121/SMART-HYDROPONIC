import '../models/device.dart';
import 'api_client.dart';
import 'token_store.dart';

class DeviceService {
  DeviceService({ApiClient? api, TokenStore? tokenStore})
      : _api = api ?? ApiClient(),
        _store = tokenStore ?? SecureTokenStore();

  final ApiClient _api;
  final TokenStore _store;

  Future<List<Device>> list() async {
    final body = await _api.get('/devices', token: await _store.read());

    return (body as List)
        .map((row) => Device.fromJson(row as Map<String, dynamic>))
        .toList();
  }
}
