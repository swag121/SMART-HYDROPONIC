import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile_app/services/api_client.dart';
import 'package:mobile_app/services/notification_service.dart';
import 'package:mobile_app/services/sensor_service.dart';
import 'package:mobile_app/services/token_store.dart';

class _MemoryTokenStore implements TokenStore {
  _MemoryTokenStore([this.value = 'token-abc']);

  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String token) async => value = token;

  @override
  Future<void> clear() async => value = null;
}

void main() {
  test('riwayat sensor dikirim dengan Bearer token', () async {
    String? sent;
    final client = MockClient((request) async {
      sent = request.headers['Authorization'];
      return http.Response('[]', 200);
    });

    await SensorService(
      api: ApiClient(baseUrl: 'http://test/api', client: client),
      tokenStore: _MemoryTokenStore(),
    ).getHistory(deviceId: 1);

    expect(sent, 'Bearer token-abc');
  });

  test('POST 202 (perintah masuk antrean) tidak dianggap gagal', () async {
    final client = MockClient((request) async {
      return http.Response('{"status":"pending"}', 202);
    });

    final body = await ApiClient(baseUrl: 'http://test/api', client: client)
        .post('/devices/1/control', body: {'command': 'pompa_on'});

    expect((body as Map)['status'], 'pending');
  });

  test('daftar notifikasi dikirim dengan Bearer token', () async {
    String? sent;
    final client = MockClient((request) async {
      sent = request.headers['Authorization'];
      return http.Response('[]', 200);
    });

    final items = await NotificationService(
      api: ApiClient(baseUrl: 'http://test/api', client: client),
      tokenStore: _MemoryTokenStore(),
    ).list();

    expect(sent, 'Bearer token-abc');
    expect(items, isEmpty);
  });

  test('mark read notifikasi tanpa sesi tidak mengirim header Authorization', () async {
    String? sent;
    final client = MockClient((request) async {
      sent = request.headers['Authorization'];
      return http.Response('{"id":1,"title":"pH","message":"m","type":"warning","read":true}', 200);
    });

    await NotificationService(
      api: ApiClient(baseUrl: 'http://test/api', client: client),
      tokenStore: _MemoryTokenStore(null),
    ).markRead(1);

    expect(sent, isNull);
  });
}
