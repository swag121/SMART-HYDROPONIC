// Audit Tahap 1: buka setiap entri UI Preview di emulator, ambil screenshot,
// lalu tekan tombol kembali sistem untuk membuktikan navigasi balik ke galeri.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:mobile_app/dev/ui_preview_catalog.dart';
import 'package:mobile_app/screens/preview/ui_preview_gallery_screen.dart';

String _slug(String png) => png
    .replaceAll('.png', '')
    .replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_')
    .toLowerCase();

class _PopCounter extends NavigatorObserver {
  int pops = 0;

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => pops++;
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final only = const String.fromEnvironment('ONLY');

  testWidgets('audit 55 layar', (tester) async {
    await binding.convertFlutterSurfaceToImage();
    final pops = _PopCounter();
    await tester.pumpWidget(MaterialApp(
      home: const UiPreviewGalleryScreen(),
      navigatorObservers: [pops],
    ));
    await tester.pumpAndSettle();

    final entries = previewCatalog.expand((g) => g.entries).toList();
    final log = <String>[];

    for (var i = 0; i < entries.length; i++) {
      final entry = entries[i];
      final nomor = (i + 1).toString().padLeft(2, '0');
      if (only.isNotEmpty && !only.split(',').contains(nomor)) continue;
      final label = find.text(entry.png);
      // Gulir galeri sampai baris ini terlihat.
      await tester.scrollUntilVisible(
        label,
        220,
        scrollable: find.byType(Scrollable).first,
        maxScrolls: 200,
      );
      await tester.pumpAndSettle();
      await tester.tap(label);
      await tester.pumpAndSettle(const Duration(milliseconds: 900));
      await tester.pump(const Duration(milliseconds: 900));
      await binding.takeScreenshot('${nomor}_${_slug(entry.png)}');

      // Tombol kembali sistem harus menutup layar dan kembali ke galeri.
      final before = pops.pops;
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle(const Duration(milliseconds: 400));
      final dipped = pops.pops - before;
      log.add('$nomor|${entry.png}|builder=${entry.builder != null}|pop=$dipped');
      expect(dipped, 1, reason: 'kembali sistem harus menutup $nomor ${entry.png}');
    }

    // ignore: avoid_print
    print('AUDIT_LOG\n${log.length} layar diperiksa, semua pop=1\nAUDIT_END');
  });
}
