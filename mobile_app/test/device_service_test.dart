import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile_app/services/api_client.dart';
import 'package:mobile_app/services/device_service.dart';
import 'package:mobile_app/services/token_store.dart';

class _MemoryStore implements TokenStore {
  _MemoryStore([this.token]);

  final String? token;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String token) async {}

  @override
  Future<void> clear() async {}
}

/// Merekam header Authorization yang diterima server palsu.
DeviceService _service({
  required String body,
  int statusCode = 200,
  String? token = 'test-token',
  void Function(Map<String, String> headers)? onRequest,
}) {
  final client = MockClient((request) async {
    onRequest?.call(request.headers);
    return http.Response(body, statusCode);
  });

  return DeviceService(
    api: ApiClient(baseUrl: 'http://test/api', client: client),
    tokenStore: _MemoryStore(token),
  );
}

void main() {
  test('device list request carries the bearer token', () async {
    Map<String, String>? headers;
    final service = _service(body: '[]', onRequest: (h) => headers = h);

    await service.list();

    expect(headers?['Authorization'], 'Bearer test-token');
  });

  test('missing token sends no Authorization header instead of a fake one', () async {
    Map<String, String>? headers;
    final service =
        _service(body: '[]', token: null, onRequest: (h) => headers = h);

    await service.list();

    expect(headers?.containsKey('Authorization'), isFalse);
  });

  test('401 from a secured endpoint surfaces as ApiException', () async {
    final service = _service(body: '{"message":"Unauthenticated."}', statusCode: 401);

    expect(
      () => service.list(),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401)),
    );
  });

  test('devices belonging to the user are parsed', () async {
    final body = jsonEncode([
      {
        'id': 7,
        'name': 'ESP32-1',
        'type': 'hydroponic',
        'status': 'online',
        'last_seen': '2026-12-12T09:15:00.000000Z',
        'ip_address': '192.168.1.10',
      }
    ]);

    final devices = await _service(body: body).list();

    expect(devices, hasLength(1));
    expect(devices.single.id, 7);
    expect(devices.single.name, 'ESP32-1');
    expect(devices.single.isOnline, isTrue);
    expect(devices.single.ipAddress, '192.168.1.10');
  });

  test('empty list stays empty, so the screen shows its empty state', () async {
    expect(await _service(body: '[]').list(), isEmpty);
  });
}
