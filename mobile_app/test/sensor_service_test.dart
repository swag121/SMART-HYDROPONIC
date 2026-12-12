import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile_app/services/api_client.dart';
import 'package:mobile_app/services/sensor_service.dart';
import 'package:mobile_app/services/token_store.dart';

class _MemoryStore implements TokenStore {
  @override
  Future<String?> read() async => 'test-token';

  @override
  Future<void> write(String token) async {}

  @override
  Future<void> clear() async {}
}

SensorService _serviceReturning(String body, {int statusCode = 200}) {
  final client = MockClient((_) async => http.Response(body, statusCode));
  return SensorService(
    api: ApiClient(baseUrl: 'http://test/api', client: client),
    tokenStore: _MemoryStore(),
  );
}

void main() {
  test('empty database yields no reading, so the UI shows --', () async {
    final service = _serviceReturning('[]');

    expect(await service.getLatestReading(), isNull);
    expect(await service.getHistory(), isEmpty);
  });

  test('decimal strings from Laravel are parsed into doubles', () async {
    final body = jsonEncode([
      {
        'ph_value': '6.42',
        'tds_value': '780.50',
        'temperature': '27.30',
        'recorded_at': '2026-12-12T09:15:00.000000Z',
      }
    ]);

    final reading = await _serviceReturning(body).getLatestReading();

    expect(reading!.ph, 6.42);
    expect(reading.tds, 780.5);
    expect(reading.waterTemp, 27.3);
    expect(reading.airTemp, isNull);
  });

  test('server error surfaces as a readable message', () async {
    final service = _serviceReturning('Server Error', statusCode: 500);

    expect(
      () => service.getLatestReading(),
      throwsA(isA<ApiException>().having((e) => e.message, 'message', contains('500'))),
    );
  });
}
