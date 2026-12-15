import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile_app/services/api_client.dart';
import 'package:mobile_app/services/auth_service.dart';
import 'package:mobile_app/services/token_store.dart';

class _MemoryStore implements TokenStore {
  String? token;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}

AuthService _service(
  _MemoryStore store, {
  int statusCode = 200,
  String body = '{}',
  bool offline = false,
}) {
  final client = MockClient((request) async {
    if (offline) throw Exception('offline');
    return http.Response(body, statusCode, headers: {'content-type': 'application/json'});
  });

  return AuthService(
    api: ApiClient(baseUrl: 'http://test/api', client: client),
    tokenStore: store,
  );
}

void main() {
  test('login menyimpan token dan mengembalikan sesi', () async {
    final store = _MemoryStore();
    final service = _service(
      store,
      body: jsonEncode({
        'user': {'id': 1, 'name': 'Petani', 'email': 'petani@contoh.id'},
        'token': 'token-abc',
      }),
    );

    final session = await service.login(email: 'petani@contoh.id', password: 'rahasia123');

    expect(session.token, 'token-abc');
    expect(session.email, 'petani@contoh.id');
    expect(store.token, 'token-abc');
  });

  test('pesan validasi Laravel diteruskan ke pengguna', () async {
    final service = _service(
      _MemoryStore(),
      statusCode: 422,
      body: jsonEncode({
        'message': 'Email atau kata sandi salah.',
        'errors': {
          'email': ['Email atau kata sandi salah.']
        },
      }),
    );

    await expectLater(
      service.login(email: 'salah@contoh.id', password: 'rahasia123'),
      throwsA(isA<AuthException>().having((e) => e.message, 'message', 'Email atau kata sandi salah.')),
    );
  });

  test('galat 500 dan server mati menghasilkan pesan yang bisa dibaca', () async {
    // Tanpa kode status mentah: pengguna tidak perlu melihat "500".
    await expectLater(
      _service(_MemoryStore(), statusCode: 500, body: 'error').login(email: 'a@b.id', password: 'x'),
      throwsA(isA<AuthException>().having((e) => e.message, 'message', 'Server sedang bermasalah. Coba lagi beberapa saat lagi.')),
    );

    await expectLater(
      _service(_MemoryStore(), offline: true).login(email: 'a@b.id', password: 'x'),
      throwsA(isA<AuthException>().having((e) => e.message, 'message', contains('Tidak dapat terhubung'))),
    );
  });

  test('sesi dipulihkan hanya bila token masih sah', () async {
    final store = _MemoryStore()..token = 'token-lama';
    final ok = _service(store, body: jsonEncode({'id': 1, 'name': 'Petani', 'email': 'petani@contoh.id'}));

    final session = await ok.restoreSession();
    expect(session?.email, 'petani@contoh.id');

    final store2 = _MemoryStore()..token = 'token-basi';
    final unauthorized = _service(store2, statusCode: 401, body: jsonEncode({'message': 'Unauthenticated.'}));

    expect(await unauthorized.restoreSession(), isNull);
    expect(store2.token, isNull, reason: 'token basi harus dihapus dari penyimpanan');
  });

  test('restore: 200 tanpa objek JSON bukan sesi sah dan bukan galat jaringan', () async {
    final store = _MemoryStore()..token = 'token-abc';

    await expectLater(
      _service(store, body: jsonEncode([1, 2, 3])).restoreSession(),
      throwsA(isA<AuthException>()),
    );
    expect(store.token, 'token-abc', reason: 'token tidak dihapus karena sesi tidak terbukti basi');
  });

  test('restore: server mati melempar ApiException tanpa status, bukan AuthException', () async {
    await expectLater(
      _service(_MemoryStore()..token = 'token-abc', offline: true).restoreSession(),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', isNull)),
    );
  });

  test('logout tetap membersihkan token walau server tidak bisa dihubungi', () async {
    final store = _MemoryStore()..token = 'token-abc';

    await _service(store, offline: true).logout();

    expect(store.token, isNull);
  });
}
