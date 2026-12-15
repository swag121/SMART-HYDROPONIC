import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/dev/ui_preview_catalog.dart';
import 'package:mobile_app/screens/preview/ui_preview_gallery_screen.dart';
import 'package:mobile_app/theme/app_theme.dart';

void main() {
  group('katalog UI Preview', () {
    test('memuat seluruh 55 desain resmi tanpa duplikat', () {
      expect(previewTotal, 55);
      final names = previewCatalog.expand((g) => g.entries).map((e) => e.png);
      expect(names.toSet().length, 55);
    });

    test('status UI dan fungsi dipisah sesuai audit Auth-1', () {
      // Dikoreksi TAHAP 1: login.png & login-2.png adalah frame kosong, jadi
      // tidak lagi dihitung "selesai" (bug UI-AUTH-005).
      expect(previewCountUi(PreviewStatus.selesai), 50);
      expect(previewCountUi(PreviewStatus.sebagian), 3);
      expect(previewCountUi(PreviewStatus.belum), 2);
      expect(previewCountFungsi(PreviewStatus.selesai), 27);
      expect(previewCountFungsi(PreviewStatus.sebagian), 26);
      expect(previewCountFungsi(PreviewStatus.belum), 2);
    });

    test('UI selesai tidak diturunkan hanya karena fungsi sebagian', () {
      final tertahan = previewCatalog
          .expand((g) => g.entries)
          .where((e) =>
              e.ui == PreviewStatus.selesai &&
              e.fungsi == PreviewStatus.sebagian)
          .length;
      expect(tertahan, greaterThan(10));
    });

    test('layar yang bisa dibuka tidak berstatus belum', () {
      final aneh = previewCatalog
          .expand((g) => g.entries)
          .where((e) => e.builder != null && e.ui == PreviewStatus.belum)
          .map((e) => e.png)
          .toList();
      expect(aneh, isEmpty);
    });

    test('setiap desain selesai punya layar, kecuali navigasi', () {
      // Navigasi = chrome, bukan halaman. Detail perangkat butuh data
      // perangkat nyata sehingga hanya bisa dibuka dari Manajemen Perangkat.
      const pengecualian = {'Bottom navigation.png', 'detail perangkat.png'};
      final tanpaPembuka = previewCatalog
          .expand((g) => g.entries)
          .where((e) =>
              e.ui == PreviewStatus.selesai &&
              e.builder == null &&
              !pengecualian.contains(e.png))
          .map((e) => e.png)
          .toList();
      expect(tanpaPembuka, isEmpty);
    });

    test('setiap entri katalog menunjuk berkas PNG resmi', () {
      for (final g in previewCatalog) {
        for (final e in g.entries) {
          expect(e.png.toLowerCase().endsWith('.png'), isTrue,
              reason: '${e.title} harus menunjuk berkas PNG resmi');
        }
      }
    });
  });

  group('galeri UI Preview', () {
    testWidgets('tampil dengan ringkasan status dan semua kelompok',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: UiPreviewGalleryScreen(),
      ));
      await tester.pumpAndSettle();

      expect(find.text('UI Preview'), findsOneWidget);
      expect(
          find.text('UI: 50 selesai, 3 sebagian, 2 belum\n'
              'Fungsi: 27 selesai, 26 sebagian, 2 belum'),
          findsOneWidget);
      expect(tester.takeException(), isNull);

      // ListView membangun item secara malas, jadi hanya kelompok pertama yang
      // diperiksa di sini. Kelengkapan 55 entri diuji di grup katalog.
      expect(find.text(previewCatalog.first.name), findsWidgets);
      final barisPertama = previewCatalog.first.entries.first;
      expect(find.text(barisPertama.png), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    test('setiap layar yang bisa dibuka dapat dibangun', () {
      final entries =
          previewCatalog.expand((g) => g.entries).where((e) => e.builder != null);
      // 52: 55 desain - 2 frame kosong - 1 Bottom navigation (tanpa layar);
      // Detail Perangkat (24) kini punya layar nyata, tidak lagi placeholder.
      // sejak TAHAP 1; dialog 'Belum diimplementasikan' yang tampil.
      expect(entries.length, 52);
      for (final e in entries) {
        expect(e.builder!(), isNotNull, reason: e.png);
      }
    });

    testWidgets('setiap layar dapat dirender tanpa error', (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final e
          in previewCatalog.expand((g) => g.entries).where((x) => x.builder != null)) {
        await tester.pumpWidget(MaterialApp(theme: AppTheme.data, home: e.builder!()));
        await tester.pump(const Duration(milliseconds: 120));
        expect(tester.takeException(), isNull, reason: 'render ${e.png}');
      }
    });

    testWidgets('responsif tanpa overflow di beberapa ukuran', (tester) async {
      for (final size in const [
        Size(320, 568),
        Size(360, 800),
        Size(412, 915),
        Size(600, 960),
      ]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        await tester.pumpWidget(const MaterialApp(
          home: UiPreviewGalleryScreen(),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull,
            reason: 'overflow di ${size.width}x${size.height}');
      }
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    });

    // Audit Tahap 1: 5 lebar x 3 skala teks untuk setiap layar yang punya builder.
    testWidgets('setiap layar tanpa overflow di 5 lebar dan 3 skala teks',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const ukuran = [
        Size(320, 568),
        Size(360, 800),
        Size(393, 851),
        Size(412, 915),
        Size(600, 960),
      ];
      final gagal = <String>[];
      for (final e
          in previewCatalog.expand((g) => g.entries).where((x) => x.builder != null)) {
        for (final uk in ukuran) {
          for (final skala in const [1.0, 1.3, 1.5]) {
            tester.view.physicalSize = uk;
            await tester.pumpWidget(MaterialApp(
              theme: AppTheme.data,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(skala)),
                child: child!,
              ),
              home: e.builder!(),
            ));
            await tester.pump(const Duration(milliseconds: 120));
            final err = tester.takeException();
            if (err != null) {
              gagal.add('${e.png} @ ${uk.width.toInt()}px skala $skala: $err');
            }
          }
        }
      }
      expect(gagal, isEmpty, reason: gagal.join('\n'));
    });
  });
}
