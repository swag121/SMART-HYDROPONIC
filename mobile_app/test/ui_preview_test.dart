import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/dev/ui_preview_catalog.dart';
import 'package:mobile_app/screens/preview/ui_preview_gallery_screen.dart';

void main() {
  group('katalog UI Preview', () {
    test('memuat seluruh 55 desain resmi tanpa duplikat', () {
      expect(previewTotal, 55);
      final names = previewCatalog.expand((g) => g.entries).map((e) => e.png);
      expect(names.toSet().length, 55);
    });

    test('status sesuai tracker induk', () {
      expect(previewCount(PreviewStatus.selesai), 31);
      expect(previewCount(PreviewStatus.sebagian), 9);
      expect(previewCount(PreviewStatus.belum), 15);
    });

    test('layar yang bisa dibuka tidak berstatus belum', () {
      final aneh = previewCatalog
          .expand((g) => g.entries)
          .where((e) => e.builder != null && e.status == PreviewStatus.belum)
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
              e.status == PreviewStatus.selesai &&
              e.builder == null &&
              !pengecualian.contains(e.png))
          .map((e) => e.png)
          .toList();
      expect(tanpaPembuka, isEmpty);
    });

    test('setiap desain belum diimplementasikan menyebut berkas PNG', () {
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
      expect(find.text('31 selesai, 9 sebagian, 15 belum'), findsOneWidget);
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

    testWidgets('desain yang belum selesai menjelaskan statusnya',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: UiPreviewGalleryScreen(),
      ));
      await tester.pumpAndSettle();

      final belum = previewCatalog
          .expand((g) => g.entries)
          .firstWhere((e) => e.status == PreviewStatus.belum);
      await tester.scrollUntilVisible(find.text(belum.title), 300);
      await tester.tap(find.text(belum.title).first);
      await tester.pumpAndSettle();

      expect(find.textContaining('Belum diimplementasikan'), findsOneWidget);
      expect(find.textContaining(belum.png), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    test('setiap layar yang bisa dibuka dapat dibangun', () {
      final entries =
          previewCatalog.expand((g) => g.entries).where((e) => e.builder != null);
      expect(entries.length, 36);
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
        await tester.pumpWidget(MaterialApp(home: e.builder!()));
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
  });
}
