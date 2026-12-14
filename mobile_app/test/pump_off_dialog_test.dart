import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/models/device.dart';
import 'package:mobile_app/screens/tabs/kontrol_tab_screen.dart';
import 'package:mobile_app/services/api_client.dart';
import 'package:mobile_app/services/device_service.dart';
import 'package:mobile_app/services/token_store.dart';
import 'package:mobile_app/widgets/design_kit.dart';

/// Mencatat perintah yang benar-benar dikirim; tidak menyentuh jaringan.
class _SpyApi extends ApiClient {
  final List<Map<String, Object?>> posts = [];

  @override
  Future<dynamic> post(String path, {Object? body, String? token}) async {
    posts.add({'path': path, 'body': body, 'token': token});
    return {'message': 'ok'};
  }
}

class _FakeTokenStore implements TokenStore {
  @override
  Future<String?> read() async => 'token-uji';

  @override
  Future<void> write(String token) async {}

  @override
  Future<void> clear() async {}
}

class _FakeDeviceService extends DeviceService {
  @override
  Future<List<Device>> list() async => const [
        Device(id: 9, name: 'ESP32-Kebun', type: 'hydroponic', status: 'online'),
      ];
}

Future<void> _buka(WidgetTester tester, _SpyApi api) async {
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: KontrolTabScreen(
        deviceService: _FakeDeviceService(),
        apiClient: api,
        tokenStore: _FakeTokenStore(),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('mematikan pompa minta konfirmasi dulu', (tester) async {
    final api = _SpyApi();
    await _buka(tester, api);

    // Nyalakan dulu: sakelar mencerminkan perintah terakhir yang dikirim.
    await tester.tap(find.byType(DSwitch).first);
    await tester.pumpAndSettle();
    expect(api.posts.length, 1);
    expect(api.posts.single['body'], {'command': 'pompa_on'});
    // 202 = antrean; UI tidak boleh mengklaim relay sudah berubah.
    expect(find.textContaining('Menunggu konfirmasi perangkat'), findsWidgets);
    expect(find.textContaining('belum tentu berubah'), findsWidgets);

    // Mematikan: dialog muncul, belum ada perintah baru.
    await tester.tap(find.byType(DSwitch).first);
    await tester.pumpAndSettle();
    expect(find.text('Matikan Pompa Air?'), findsOneWidget);
    expect(api.posts.length, 1);

    // Batal: tidak ada perintah yang dikirim.
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Matikan Pompa Air?'), findsNothing);
    expect(api.posts.length, 1);
  });

  testWidgets('konfirmasi mengirim pompa_off dengan token', (tester) async {
    final api = _SpyApi();
    await _buka(tester, api);

    await tester.tap(find.byType(DSwitch).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DSwitch).first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ya, Matikan'));
    await tester.pumpAndSettle();

    expect(api.posts.length, 2);
    expect(api.posts.last['path'], '/devices/9/control');
    expect(api.posts.last['body'], {'command': 'pompa_off'});
    expect(api.posts.last['token'], 'token-uji');
  });
}
