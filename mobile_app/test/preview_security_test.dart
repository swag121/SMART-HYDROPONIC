import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile_app/config/preview_mode.dart';
import 'package:mobile_app/screens/preview/ui_preview_gallery_screen.dart';
import 'package:mobile_app/services/api_client.dart';

/// Bukti bahwa UI Preview tidak bisa menulis ke API: bukan dialog, tapi
/// penolakan di lapisan klien sebelum request dibuat.
void main() {
  final dikirim = <String>[];

  ApiClient klien() {
    dikirim.clear();
    return ApiClient(
      baseUrl: 'http://127.0.0.1:8000/api',
      client: MockClient((request) async {
        dikirim.add('${request.method} ${request.url.path}');
        return http.Response('{"ok":true}', 200);
      }),
    );
  }

  setUp(PreviewMode.resetForTest);
  tearDown(PreviewMode.resetForTest);

  group('blokir tulis saat mode pratinjau', () {
    test('POST, PUT, DELETE ditolak tanpa satu pun request keluar', () async {
      PreviewMode.enter();
      final api = klien();

      await expectLater(
        api.post('/devices/1/control', body: {'command': 'pump_on'}),
        throwsA(isA<PreviewWriteBlocked>()),
      );
      await expectLater(
        api.put('/schedules/1', body: {'is_active': true}),
        throwsA(isA<PreviewWriteBlocked>()),
      );
      await expectLater(
        api.delete('/devices/1'),
        throwsA(isA<PreviewWriteBlocked>()),
      );

      expect(dikirim, isEmpty, reason: 'tidak boleh ada request ke server');
    });

    test('pesan blokir menyebut metode dan path, bukan galat jaringan',
        () async {
      PreviewMode.enter();
      final api = klien();
      try {
        await api.post('/schedules', body: const {});
        fail('POST seharusnya diblokir');
      } on PreviewWriteBlocked catch (e) {
        expect(e.message, contains('Mode pratinjau'));
        expect(e.message, contains('POST /schedules'));
        expect(e.statusCode, isNull);
      }
      expect(dikirim, isEmpty);
    });

    test('baca (GET) tetap berjalan', () async {
      PreviewMode.enter();
      final api = klien();
      final hasil = await api.get('/devices') as Map<String, dynamic>;
      expect(hasil['ok'], isTrue);
      expect(dikirim, ['GET /api/devices']);
    });

    test('setelah galeri ditutup, POST kembali normal', () async {
      PreviewMode.enter();
      PreviewMode.exit();
      final api = klien();
      await api.post('/schedules', body: const {});
      expect(dikirim, ['POST /api/schedules']);
    });

    test('dua galeri bersamaan tidak memulihkan lebih awal', () {
      PreviewMode.enter();
      PreviewMode.enter();
      PreviewMode.exit();
      expect(PreviewMode.isActive, isTrue);
      PreviewMode.exit();
      expect(PreviewMode.isActive, isFalse);
    });
  });

  group('galeri mengaktifkan penjaga', () {
    testWidgets('aktif saat galeri terbuka, mati saat ditutup', (tester) async {
      expect(PreviewMode.isActive, isFalse);

      await tester.pumpWidget(const MaterialApp(
        home: UiPreviewGalleryScreen(),
      ));
      await tester.pumpAndSettle();
      expect(PreviewMode.isActive, isTrue);

      // Ganti seluruh pohon: galeri di-dispose.
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      await tester.pumpAndSettle();
      expect(PreviewMode.isActive, isFalse);
    });

    testWidgets('layar yang dibuka dari galeri tetap tidak bisa menulis',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: UiPreviewGalleryScreen(),
      ));
      await tester.pumpAndSettle();

      final api = klien();
      await expectLater(
        api.post('/devices', body: const {}),
        throwsA(isA<PreviewWriteBlocked>()),
      );
      expect(dikirim, isEmpty);
      expect(PreviewMode.isActive, isTrue);
    });
  });
}
